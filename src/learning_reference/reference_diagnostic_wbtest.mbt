///|
fn diagnostic_target() -> Json {
  {
    "format": "moonrobo.g1-reference-quality.v1",
    "scope": "fixture",
    "reference_ids": ["stand"],
    "origins_s": [0, 10, 20],
    "dt_s": 0.02,
    "maximum_per_trial": {
      "joint_rmse_rad": 0.03,
      "body_position_rmse_m": 0.05,
      "root_position_rmse_m": 0.05,
      "root_orientation_rmse_rad": 0.1,
    },
    "physical_execution_allowed": false,
  }
}

///|
async fn diagnostic_example(
  fall~ : Int32 = -1,
  outside_limit~ : Int32 = -1,
  full~ : Bool = false,
) -> (Json, Array[Int32]) {
  let target = diagnostic_target()
  let trials : Array[Json] = []
  let records : Array[Json] = []
  let calls : Array[Int32] = []
  let proceed = evaluate_origins(
    [0, 500, 1000],
    trials,
    json_fields(json_field(target, "maximum_per_trial")),
    stop_after_failure=!full,
    origin => {
      calls.push(origin)
      let seconds = 30.0 - origin.to_double() * 0.02
      let id = "stand-\{origin}"
      records.push({ "episode_id": id, "file": id + ".npz" })
      {
        "case_id": "stand",
        "episode_id": id,
        "reference_start_step": origin,
        "failed": fall == origin,
        "simulated_seconds": if fall == origin {
          1.0
        } else {
          seconds
        },
        "requested_seconds": seconds,
        "joint_rmse_rad": if outside_limit == origin {
          0.031
        } else {
          0.03
        },
        "body_position_rmse_m": 0.01,
        "root_position_rmse_m": 0.01,
        "root_orientation_rmse_rad": 0.01,
      }
    },
  )
  let quality = assess_tracking_quality(trials, target)
  assert_eq(
    proceed,
    full || json_boolean(json_field(quality, "quality_passed")),
  )
  let decision = frozen_decision({ "quality": quality, "records": records })
  assert_eq(json_field(decision, "physical_execution_allowed"), Json(false))
  assert_eq(
    json_field(decision, "build_profile"),
    Json(reference_build_profile),
  )
  assert_eq(json_field(decision, "release_qualified"), Json(false))
  (decision, calls)
}

///|
async test "a fall stops the optional diagnostic after its first replay" {
  let (result, calls) = diagnostic_example(fall=0)
  assert_eq(calls, [0])
  assert_true(
    result
    is {
      "status": "target-missed",
      "unevaluated_trials": 2,
      "first_failure": {
        "replay": { "file": "stand-0.npz", .. },
        "failure": { "reasons": ["incomplete-trajectory"], .. },
        ..
      },
      ..
    },
  )
}

///|
async test "one passing origin cannot hide a later completed trial outside limits" {
  let (result, calls) = diagnostic_example(outside_limit=500)
  assert_eq(calls, [0, 500])
  assert_true(
    result
    is {
      "status": "target-missed",
      "unevaluated_trials": 1,
      "first_failure": {
        "replay": { "file": "stand-500.npz", .. },
        "failure": { "reasons": ["joint_rmse_rad"], .. },
        ..
      },
      ..
    },
  )
}

///|
async test "a positive result requires the full reference schedule" {
  let (result, calls) = diagnostic_example()
  assert_eq(calls, [0, 500, 1000])
  assert_true(
    result
    is {
      "status": "target-met",
      "unevaluated_trials": 0,
      "first_failure": Null,
      ..
    },
  )
  let partial = assess_tracking_quality([], diagnostic_target())
  assert_true(
    (Some(frozen_decision({ "quality": partial, "records": [] })) catch {
      _ => None
    })
    is None,
  )
}

///|
async test "full mode retains follow-up trials and the first failing replay" {
  let (result, calls) = diagnostic_example(fall=0, outside_limit=500, full=true)
  assert_eq(calls, [0, 500, 1000])
  assert_true(
    result
    is {
      "status": "target-missed",
      "unevaluated_trials": 0,
      "first_failure": { "replay": { "file": "stand-0.npz", .. }, .. },
      ..
    },
  )
}

///|
test "frozen evaluation validates coverage before skipping any trials" {
  let reference : Json = {
    "id": "stand",
    "case": { "id": "stand" },
    "steps": 1500,
    "split": "train",
  }
  validate_frozen_schedule(diagnostic_target(), [reference], 0.02)
  for origins in [[0, 10, 10], [0, 10, 30]] {
    let target = json_fields(diagnostic_target())
    target["origins_s"] = Json(origins)
    assert_true(
      (Some(validate_frozen_schedule(Json(target), [reference], 0.02)) catch {
        _ => None
      })
      is None,
    )
  }
}
