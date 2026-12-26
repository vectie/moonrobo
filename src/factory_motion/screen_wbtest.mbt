///|
fn standard(platform : String, wrist_mm~ : Int32 = 0) -> Scenario {
  {
    id: "sample",
    platform,
    layout: "standard",
    wrist_mm,
    yaw_deg: 60,
    pick_mm: [260, 300, 800],
    place_mm: [400, 150, 800],
  }
}

///|
fn example(c : Scenario) -> Job {
  {
    schema: "moonsuite.factory.job.v1",
    factory_id: "factory-01",
    product_id: "t2-compute",
    revision: "rev-n",
    board_mm: [122, 111.5, 1.6],
    payload_kg: 1,
    cases: [c],
  }
}

///|
test "two workpieces, four platforms, both wrists and tray positions" {
  for
    (platform, wrist) in [
      ("manual", 0),
      ("fixed-arm", 0),
      ("dedicated", 0),
      ("t1", 110),
      ("t1", 66),
    ] {
    let c = standard(platform, wrist_mm=wrist)
    let job = example(c)
    let console = {
      ..job,
      product_id: "robot-console",
      revision: "r01",
      board_mm: [84.0, 63, 1.6],
    }
    let shifted = { ..c, pick_mm: [285.0, 285, 800], }
    let near = {
      ..c,
      pick_mm: [200.0, 270, 800],
      place_mm: [340.0, 110, 800],
      layout: "near",
      yaw_deg: 30.0,
    }
    let recovered = { ..near, pick_mm: [225.0, 255, 800], }
    for product in [job, console] {
      for pose in [c, shifted, near, recovered] {
        let report = evaluate_case(product, pose)
        if product.revision == "rev-n" && pose.pick_mm == shifted.pick_mm {
          guard report
            is {
              "reason": "station_interference",
              "feasible": false,
              "limiting_pair": "tray/inspection",
              "clearance_mm": Number(gap, ..),
              "cycle_s": 0,
              "samples_reached": 0,
              ..
            } else {
            fail(report.stringify())
          }
          assert_true((gap + 12).abs() < 1.0e-8)
        } else {
          guard report
            is {
              "reason": "screen_pass",
              "feasible": true,
              "clearance_mm": Number(gap, ..),
              "cycle_s": Number(cycle, ..),
              "samples_reached": 49,
              "input": input,
              ..
            } else {
            fail(report.stringify())
          }
          assert_true(input == @json.to_json(pose))
          assert_true(gap > 1.7 && gap <= 2.01 && cycle > 2 && cycle < 6)
          if platform == "t1" {
            guard report is { "min_joint_margin_deg": Number(margin, ..), .. } else {
              fail("margin")
            }
            if wrist == 66 && pose.pick_mm != shifted.pick_mm {
              assert_true(margin > 12)
            } else {
              assert_true(margin.abs() < 1.0e-8)
            }
          }
        }
      }
    }
  }
}

///|
test "a missing pickup proof blocks every populated transfer" {
  for platform in ["manual", "dedicated", "fixed-arm", "t1"] {
    let c = standard(platform, wrist_mm=if platform == "t1" { 66 } else { 0 })
    let data = @json.to_json(example(c))
    guard data is Object(fields) else { fail("job") }
    fields["population"] = "populated"
    assert_true(
      evaluate(data)
      is {
        "measured": false,
        "released": false,
        "cases": [
          {
            "reason": "pickup_unverified",
            "feasible": false,
            "peak_applicable": false,
            "cycle_s": 0,
            "samples_reached": 0,
            ..
          },
        ],
        ..
      },
    )
  }
}

///|
test "overload, travel, tool obstruction and joint limits fail independently" {
  for platform in ["manual", "dedicated", "fixed-arm", "t1"] {
    let c = standard(platform, wrist_mm=if platform == "t1" { 110 } else { 0 })
    let job = example(c)
    assert_true(
      evaluate_case({ ..job, payload_kg: 5.0, }, c)
      is { "reason": "load_limit", "cycle_s": 0, "feasible": false, .. },
    )
  }
  let c = standard("dedicated")
  let job = example(c)
  assert_true(
    evaluate_case(job, { ..c, pick_mm: [260.0, 300, 920], })
    is { "reason": "travel", "cycle_s": 0, .. },
  )
  let fixed = standard("fixed-arm")
  assert_true(
    evaluate_case(job, { ..fixed, pick_mm: [260.0, 300, 1100], })
    is { "reason": "reach", .. },
  )
  let hardware = [hardware("probe", 245, 275, 290, 310, 852, 863)]
  let blocked = baseline(job, c, transfer(c), hardware, 1)
  assert_eq(blocked.reason, "collision")
  assert_eq(blocked.gap.pair, "quill/probe")
  let result = trial(1)
  assert_true(scara(@geo.vec3(0.075, 0.025, 0.8), 0, 1, result, 1, []) is None)
  assert_eq(result.reason, "joint_limit")
  assert_false(result.time(0, 0.1, [rad(16)], [0.0], [2.2]))
}

///|
test "R04 left neutral geometry and incremental gravity moment" {
  let arm = left_arm(110)
  let pose = forward(arm, Array::make(7, 0.0))
  assert_true(
    pose.joints[6].sub(@geo.vec3(0.06, 0.266, 0.620)).length() < 1.0e-9,
  )
  let loaded = loaded_torque(arm, pose, 1)
  let empty = loaded_torque(arm, pose, 0)
  assert_true((loaded[0] - empty[0] - 0.125 * 9.80665).abs() < 1.0e-8)
  assert_true((loaded[5] - empty[5] - 0.065 * 9.80665).abs() < 1.0e-8)
  let c = standard("t1", wrist_mm=110)
  let motion = evaluate_t1(
    110,
    transfer(c),
    @geo.yaw_basis3(rad(60)),
    1,
    [],
    None,
  )
  assert_eq(motion.reason, "screen_pass")
  assert_eq(motion.reached, 49)
  assert_eq(motion.joint_peaks.length(), 7)
  assert_eq(motion.corner_deg.length(), 4)
  assert_true(motion.error_mm <= 0.25 && motion.error_deg <= 0.15)
  assert_true(motion.ratio > 0 && motion.ratio < 1)
  for q in motion.corner_deg {
    for i, angle in q {
      assert_true(
        rad(angle) + 1.0e-9 >= arm.lower[i] &&
        rad(angle) - 1.0e-9 <= arm.upper[i],
      )
    }
  }
}

///|
test "archive replay agrees with the historical URDF, not the R04 shoulder" {
  let expected = @geo.vec3(
    0.39949628134343995,
    0.1501939324478713,
    1.1 - 0.29946297793806564,
  )
  assert_true(original_tip().sub(expected).length() < 1.0e-9)
  for wrist in [110, 66] {
    let arm = left_arm(wrist)
    let replay = forward(arm, historical()[2])
    assert_true(replay.tip.sub(expected).length() > 0.1)
    let (pitch, yaw) = compare_limits(arm)
    assert_eq(pitch, if wrist == 110 { 634 } else { 0 })
    assert_eq(yaw, 0)
  }
  assert_true(
    side_grasp()
    is {
      "archived_samples": 1601,
      "replanned_samples": 33,
      "candidates": [
        { "replan_reason": "ik_no_solution", .. },
        { "replan_reason": "ik_no_solution", .. },
      ],
      ..
    },
  )
}

///|
fn rejects(data : Json) -> Bool {
  let _ = decode(data) catch { _ => return true }
  false
}

///|
test "inconsistent revisions, dimensions, duplicate cases and extra input fail" {
  let c = standard("t1", wrist_mm=66)
  let job = example(c)
  for
    bad in [
      { ..job, schema: "bad", },
      { ..job, revision: "r01", },
      { ..job, board_mm: [122.0, 111.5, 1.61], },
      { ..job, payload_kg: 0.0, },
      { ..job, cases: [], },
      { ..job, cases: [c, c], },
      { ..job, cases: [{ ..c, platform: "manual", }], },
      { ..job, cases: [{ ..c, wrist_mm: 65, }], },
      { ..job, cases: [{ ..c, yaw_deg: 181.0, }], },
      { ..job, cases: [{ ..c, pick_mm: [0.0], }], },
    ] {
    assert_true(rejects(@json.to_json(bad)))
  }
  let data = @json.to_json(job)
  assert_false(rejects(data))
  guard data is Object(fields) else { fail("job") }
  fields["population"] = "unknown"
  assert_true(rejects(data))
  fields["population"] = "bare"
  assert_false(rejects(data))
  fields["released"] = true
  assert_true(rejects(data))
}
