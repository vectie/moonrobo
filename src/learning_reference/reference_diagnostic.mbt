///|
// Only a required case can rule out a checkpoint. Check the whole schedule
// before allowing an early exit, including the cases that might never run.
fn validate_frozen_schedule(
  quality : Json,
  references : Array[Json],
  dt : Double,
) -> Unit raise {
  guard json_field(quality, "format") ==
    Json("moonrobo.g1-reference-quality.v1") &&
    json_field(quality, "physical_execution_allowed") == Json(false) &&
    json_number(json_field(quality, "dt_s")) == dt &&
    dt > 0.0 else {
    fail("expected the frozen reference target and checkpoint cadence")
  }
  let limits = json_fields(json_field(quality, "maximum_per_trial"))
  for
    name in [
      "joint_rmse_rad", "body_position_rmse_m", "root_position_rmse_m", "root_orientation_rmse_rad",
    ] {
    guard limits.get(name) is Some(limit) && json_number(limit) >= 0.0 else {
      fail("missing or invalid frozen tracking threshold " + name)
    }
  }
  let ids = json_array(json_field(quality, "reference_ids"))
  let origins = json_array(json_field(quality, "origins_s"))
  guard !origins.is_empty() &&
    !ids.is_empty() &&
    ids.length() == references.length() else {
    fail("reference coverage differs from the frozen target")
  }
  let clips : Map[String, Bool] = Map([])
  for i, clip in references {
    let id = json_text(json_field(clip, "id"))
    guard ids[i] == Json(id) &&
      !clips.contains(id) &&
      json_field(clip, "split") == Json("train") &&
      json_field(json_field(clip, "case"), "id") == Json(id) else {
      fail("reference clip differs from the required schedule")
    }
    clips[id] = true
    let steps = json_integer(json_field(clip, "steps"))
    let seen : Map[Int32, Bool] = Map([])
    for value in origins {
      let seconds = json_number(value)
      let step = @math.round(seconds / dt).to_int()
      guard step >= 0 &&
        step < steps &&
        (seconds - step.to_double() * dt).abs() < 1.0e-9 &&
        !seen.contains(step) else {
        fail("invalid or duplicate reference origin")
      }
      seen[step] = true
    }
  }
}

///|
fn frozen_decision(evaluation : Json) -> Json raise {
  let quality = json_field(evaluation, "quality")
  let count = json_integer(json_field(quality, "trials"))
  let expected = json_integer(json_field(quality, "expected_trials"))
  let failures = json_array(json_field(quality, "failures"))
  let records = json_array(json_field(evaluation, "records"))
  guard count > 0 && count <= expected && records.length() == count else {
    fail("reference coverage and archived replay count disagree")
  }
  let first = match failures {
    [failure, ..] => {
      let id = json_field(failure, "episode_id")
      for record in records {
        if json_field(record, "episode_id") == id {
          break ({ "failure": failure, "replay": record } : Json)
        }
      } nobreak {
        fail("missing failed reference replay")
      }
    }
    [] => {
      guard count == expected &&
        json_boolean(json_field(quality, "coverage_complete")) &&
        json_boolean(json_field(quality, "quality_passed")) else {
        fail("incomplete diagnostic has no decisive failure")
      }
      Json::null()
    }
  }
  {
    "build_profile": reference_build_profile,
    "status": if failures.is_empty() {
      "target-met"
    } else {
      "target-missed"
    },
    "evaluated_trials": count,
    "unevaluated_trials": expected - count,
    "first_failure": first,
    "release_qualified": false,
    "physical_execution_allowed": false,
  }
}

///|
/// Replay a frozen actor in the original reference order. Only this diagnostic
/// may omit cells after a failure. It never trains or submits a study result.
pub async fn run_frozen_reference(
  checkpoint : String,
  quality_path : String,
  references_path : String,
  runtime : @physics.Runtime,
  output : String,
  full~ : Bool,
) -> Json {
  let started = @async.now()
  guard !@fs.exists(output) else {
    fail("choose a new diagnostic output directory")
  }
  let actor_sha = source_digest(checkpoint)
  let (actor, metadata) = load_reference_actor(
    checkpoint,
    expected_sha256=actor_sha,
  )
  let quality_sha = json_text(json_field(metadata.provenance, "quality_sha256"))
  let quality = @artifacts.load_json(quality_path, expected_sha256=quality_sha)
  let manifest_sha = json_text(
    json_field(metadata.provenance, "reference_manifest_sha256"),
  )
  guard json_field(quality, "reference_manifest_sha256") == Json(manifest_sha) else {
    fail("checkpoint, target and reference manifest disagree")
  }
  let manifest = @artifacts.load_json(
    references_path + "/manifest.json",
    expected_sha256=manifest_sha,
  )
  let loaded = runtime.model_identity()
  ignore(recorded_model(manifest, loaded))
  let clips = json_array(json_field(manifest, "clips"))
  let layout = json_field(manifest, "layout")
  let dt = metadata.dt_s
  guard loaded is Some(identity) &&
    json_field(identity, "scene_sha256") == json_field(manifest, "scene_sha256") &&
    Json(runtime.version()) == json_field(manifest, "physics_version") &&
    Json(runtime.joint_names()) == json_field(layout, "joint_names") &&
    dt == json_number(json_field(layout, "dt_s")) else {
    fail(
      "simulation model, joint map or clock differs from the reference manifest",
    )
  }
  validate_frozen_schedule(quality, clips, dt)
  // The target and the complete manifest are pinned above. Verify and
  // decompress each clip only if its turn comes.
  let sources : Array[async () -> ReferenceArchive] = clips.map(clip => {
    () => {
      let archive = load_reference_clip(references_path, layout, clip)
      guard archive.arrays.get("source_setpoint") is Some(controls) &&
        controls.shape is [steps, _] &&
        Json(steps) == json_field(clip, "steps") else {
        fail("reference length differs from manifest")
      }
      archive
    }
  })
  let geometry = kinematics_from_spec(metadata.kinematics)
  @fs.mkdir(output)
  let ready = @async.now()
  let evaluation = evaluate_reference_policy(
    runtime,
    sources,
    actor,
    geometry,
    quality,
    output,
    "frozen",
    dt,
    stop_after_failure=!full,
  )
  let decision = frozen_decision(evaluation)
  let report : Json = {
    "format": "moonrobo.g1-reference-diagnostic.v1",
    "mode": if full {
      "full"
    } else {
      "first-failure"
    },
    "checkpoint_sha256": actor_sha,
    "reference_manifest_sha256": manifest_sha,
    "quality_sha256": quality_sha,
    "quality_target": quality,
    "setup_seconds": (ready - started).to_double() / 1000.0,
    "evaluation_seconds": (@async.now() - ready).to_double() / 1000.0,
    "decision": decision,
    "evaluation": evaluation,
    "release_qualified": false,
    "physical_execution_allowed": false,
  }
  ignore(@artifacts.save_json(output + "/report.json", report))
  decision
}
