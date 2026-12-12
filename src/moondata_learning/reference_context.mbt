///|
/// Leave older physics reports readable even if the parent evidence is
/// missing. Never substitute a candidate's declaration for a baseline.
fn reference_context(
  root : String,
  experiment : LearningExperiment,
  report : Json,
  seed : Int32,
) -> Json? {
  guard report is { "tracking_quality_target": target, .. } else { return None }
  let context = read_reference_context(root, experiment, report, target, seed) catch {
    _ => { "status": "unavailable" }
  }
  Some(context)
}

///|
fn read_reference_context(
  root : String,
  experiment : LearningExperiment,
  report : Json,
  target : Json,
  seed : Int32,
) -> Json raise {
  let registered = fn(path : String, kind : String) -> @data.DataRef raise {
    guard experiment.payloads.filter(p => p.relative_path == path) is [entry] &&
      entry.data_ref.kind == kind else {
      fail("missing or ambiguous reference payload")
    }
    entry.data_ref
  }
  let manifest = registered(
    "collection/reference/manifest.json", "learning-reference-manifest",
  )
  let study = registered(
    "policy/reference-study.json", "learning-reference-study",
  )
  let source = read_payload_json(root, study)
  guard target is { "reference_manifest_sha256": String(digest), .. } &&
    manifest.checksum == "sha256:" + digest &&
    source is { "reference_manifest_sha256": String(parent), .. } &&
    parent == digest else {
    fail("reference manifest does not match the report and study")
  }
  if report is { "training": training, .. } {
    guard training is { "source_study_sha256": String(bound), .. } &&
      study.checksum == "sha256:" + bound else {
      fail("physics report refers to another study")
    }
  } else if report is { "source_study_sha256": bound, .. } &&
    !(bound is String(hash) && study.checksum == "sha256:" + hash) {
    fail("initialization physics refers to another study")
  }
  guard read_payload_json(root, manifest)
    is {
      "format": String("moonrobo.g1-full-body-reference.v1"),
      "scene_sha256": String(scene),
      "mujoco_version": String(version),
      "layout": {
        "joint_names": Array(names),
        "q_indices": Array(q),
        "v_indices": Array(v),
        "dt_s": Number(dt, ..),
        ..
      },
      "clips": Array(clips),
      ..
    } &&
    !names.is_empty() &&
    names.length() == q.length() &&
    names.length() == v.length() &&
    finite(dt) &&
    dt > 0.0 &&
    replay_digest_is_valid(scene) &&
    version.trim() != "" else {
    fail("incomplete reference metadata")
  }
  let training : Array[String] = []
  let hashes : Map[String, String] = Map([])
  for clip in clips {
    guard clip
      is {
        "id": String(id),
        "split": String(split),
        "sha256": String(hash),
        ..
      } &&
      id.trim() != "" &&
      !hashes.contains(id) &&
      replay_digest_is_valid(hash) else {
      fail("missing clip identity")
    }
    hashes[id] = hash
    if split == "train" {
      training.push(id)
    }
  }
  // The ordered joint map is independent of the manifest and scene hashes.
  let mapping : Json = [Json(names), Json(q), Json(v)]
  {
    "status": "bound",
    "study_sha256": Json(study.checksum),
    "reference_manifest_sha256": Json(manifest.checksum),
    "scene_sha256": Json(scene),
    "models": reference_models(report, source, seed),
    "simulator_version": Json("MuJoCo " + version),
    "joints_sha256": Json(@data.text_checksum(mapping.stringify())),
    "dt_s": Json(dt),
    "clip_hashes": Json(hashes),
    "training_ids": Json(training),
  }
}
