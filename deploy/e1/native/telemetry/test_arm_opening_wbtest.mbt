///|
fn arm_pair() -> (V, V) raise {
  let motors = sequence([])
  for id in 0..<24 {
    let record = fields([
      ("motor_id", int(id.to_int64())),
      ("error", int(0L)),
      ("pos", real(if id == 23 { 90.0 } else { 0.0 })),
    ])
    ignore(call(motors, "append", [record]))
  }
  let stamp = txt("1798116487033591950")
  let input = arm_feedback(stamp, motors)
  let q = get(input, txt("measured_rad_sdk_order"))
  let reference = fields([
    ("kind", txt("arm-reference")),
    ("phase", txt("hold")),
    ("source_ns", stamp),
    ("positions_rad_sdk_order", call(q, "copy", [])),
  ])
  (input, reference)
}

///|
test "arm opening binds to 23 physical positions and the original status timestamp" {
  boot()
  let (input, reference) = arm_pair()
  let report = arm_opening_result(input, reference, int(40000000L))
  assert_true(truth(get(report, txt("fresh"))))
  let stale = arm_opening_result(input, reference, int(40000001L))
  assert_false(truth(get(stale, txt("fresh"))))
  for fault in ["stamp", "position", "phase", "reserved"] {
    let (measurement, row) = arm_pair()
    let q = get(row, txt("positions_rad_sdk_order"))
    match fault {
      "stamp" => set(row, txt("source_ns"), txt("1798116487033591951"))
      "position" => set(q, int(9L), real(0.01))
      "phase" => set(row, txt("phase"), txt("return"))
      _ => ignore(call(q, "append", [real(0.0)]))
    }
    let rejected = try {
      ignore(arm_opening_result(measurement, row, int(3000000L)))
      false
    } catch {
      @bridge.Dependency(_) => true
      err => raise err
    }
    assert_true(rejected)
  }
}

///|
test "The link preserves both roll offsets and positive elbow pitch without a local pose policy" {
  boot()
  let (input, reference) = arm_pair()
  for (id, pos) in [(1L, -0.09289), (3L, 0.00019073486328125), (12L, 0.02575)] {
    set(get(input, txt("measured_rad_sdk_order")), int(id), real(pos))
    set(get(reference, txt("positions_rad_sdk_order")), int(id), real(pos))
  }
  let report = arm_opening_result(input, reference, int(2300000L))
  assert_true(truth(get(report, txt("fresh"))))
  assert_true(truth(get(report, txt("matched"))))
  assert_true(same(get(report, txt("reference")), reference))
  for key in ["outside_slots", "opening_accepted", "passed"] {
    assert_false(truth(op("contains", [report, txt(key)])))
  }
}

///|
test "a telemetry-only installation has no commissioning or angle classifier route" {
  for cmd in ["january_transport", "inspect-opening", "robot_fixture", "hold"] {
    let rejected = try {
      ignore(request(["link", cmd]))
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
  }
}
