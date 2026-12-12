///|
/// Model evidence belongs to an evaluation in the sealed study. The reference
/// manifest describes the teacher and cannot fill in an actor's missing model.
fn reference_models(report : Json, source : Json, seed : Int32) -> Json {
  let models : Map[String, Json] = Map([])
  guard report is { "candidate": candidate, "baseline": baseline, .. } else {
    return Json(models)
  }
  let bind = (side : String, compact : Json, groups : Array[Json]) => {
    if groups is [group] && evaluation_model(compact, group) is Some(model) {
      models[side] = model
    }
  }
  if report is { "training": { "method": String(method_name), .. }, .. } &&
    source is { "runs": Array(runs), .. } {
    let selected = (key : String) => {
      runs.filter(run => {
        run is { "seed": Number(value, ..), "method": String(name), .. } &&
        value == seed.to_double() &&
        name == key
      })
    }
    bind("candidate", candidate, selected(method_name))
    let other = match source {
      { "config": { "reused_baseline_method": String(name), .. }, .. } => name
      _ => "prefix-only"
    }
    if method_name != other {
      bind("baseline", baseline, selected(other))
    } else if source is { "initial": initial, .. } {
      bind("baseline", baseline, [initial])
    }
  } else if report is { "source_study_sha256": String(_), .. } &&
    source is { "evaluations": Array(evaluations), "baseline": prior, .. } {
    bind(
      "candidate",
      candidate,
      evaluations.filter(item => {
        item is { "label": String(label), .. } && label == "seed-\{seed}"
      }),
    )
    bind("baseline", baseline, [prior])
  }
  Json(models)
}

///|
fn evaluation_model(compact : Json, group : Json) -> Json? {
  guard compact is { "model_identity": identity, "trials": Array(rows), .. } &&
    group is { "model_identity": recorded, "trials": Array(trials), .. } &&
    recorded == identity &&
    !trials.is_empty() &&
    trials.length() == rows.length() &&
    identity
    is {
      "format": String("moonrobo.mjcf-inputs.v1"),
      "scene": String(scene),
      "scene_sha256": String(scene_sha),
      "mujoco_version": String(version),
      "body_sha256": String(digest),
      "files": Array(files),
      ..
    } &&
    version.trim() != "" &&
    replay_digest_is_valid(digest) &&
    @data.text_checksum(Json(files).stringify()) == "sha256:" + digest else {
    return None
  }
  let mut previous = ""
  let mut found = false
  for file in files {
    guard file is [String(path), String(hash)] &&
      path > previous &&
      replay_digest_is_valid(hash) else {
      return None
    }
    previous = path
    if path == scene && hash == scene_sha {
      found = true
    }
  }
  guard found else { return None }
  for i, trial in trials {
    guard trial is { "episode_id": String(id), .. } &&
      id != "" &&
      rows[i] is { "episode_id": String(row_id), .. } &&
      row_id == id else {
      return None
    }
  }
  Some({
    "body_sha256": Json(digest),
    "scene_sha256": Json(scene_sha),
    "simulator_version": Json("MuJoCo " + version),
  })
}
