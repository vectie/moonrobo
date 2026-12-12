///|
fn model_record(asset : String, episode : String) -> Json {
  let digest = (text : String) => @data.text_checksum(text)[7:].to_owned()
  let scene = digest("scene")
  let files : Json = [
    ["body.xml", Json(digest(asset))],
    ["scene.xml", Json(scene)],
  ]
  {
    "label": "seed-1",
    "method": "prefix-only",
    "seed": 1,
    "trials": [{ "episode_id": Json(episode) }],
    "model_identity": {
      "format": "moonrobo.mjcf-inputs.v1",
      "scene": "scene.xml",
      "scene_sha256": Json(scene),
      "mujoco_version": "3.3.7",
      "body_sha256": Json(digest(files.stringify())),
      "files": files,
    },
  }
}

///|
test "independent candidate and baseline model seals require the corresponding run and seed" {
  let first = model_record("first", "baseline")
  let second = model_record("second", "trained")
  let source : Json = { "initial": first, "runs": [second] }
  let report : Json = {
    "training": { "method": "prefix-only" },
    "candidate": second,
    "baseline": first,
  }
  guard reference_models(report, source, 1)
    is {
      "candidate": { "body_sha256": String(current), .. },
      "baseline": { "body_sha256": String(prior), .. },
      ..
    } else {
    fail("two independent model records expected")
  }
  assert_not_eq(current, prior)
  let wrong_seed = reference_models(report, source, 0)
  assert_false(wrong_seed is { "candidate": _, .. })
  assert_true(wrong_seed is { "baseline": _, .. })
  let legacy : Json = { "runs": [second], "initial": { "trials": [] } }
  assert_false(reference_models(report, legacy, 1) is { "baseline": _, .. })
  let duplicate : Json = { "runs": [second, second], "initial": first }
  assert_false(reference_models(report, duplicate, 1) is { "candidate": _, .. })
}

///|
test "initialization model cannot be supplied by a different episode or a changed manifest" {
  let example = model_record("body", "trained")
  let prior = model_record("body", "baseline")
  let source : Json = { "evaluations": [example], "baseline": prior }
  let report : Json = {
    "source_study_sha256": "study",
    "candidate": example,
    "baseline": prior,
  }
  assert_true(
    reference_models(report, source, 1)
    is {
      "candidate": { "body_sha256": String(a), .. },
      "baseline": { "body_sha256": String(b), .. },
      ..
    } &&
    a == b,
  )
  assert_true(evaluation_model(example, prior) is None)
  assert_true(
    evaluation_model(example, model_record("changed", "trained")) is None,
  )
  guard example is { "model_identity": Object(fields), .. } else {
    fail("missing model fixture")
  }
  fields["files"] = []
  assert_true(evaluation_model(example, example) is None)
}
