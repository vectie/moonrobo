///|
fn arm_pair() -> (V, V) raise {
  let motors = get(test_drum_transport_row(), txt("motors"))
  for index in 0..<24 {
    set(get(motors, int(index.to_int64())), txt("error"), int(0L))
  }
  set(get(motors, int(23L)), txt("pos"), real(90.0))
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
  let testcase = call(dependency("unittest"), "TestCase", [])
  for fault in ["stamp", "position", "phase", "reserved"] {
    let (measurement, row) = arm_pair()
    let q = get(row, txt("positions_rad_sdk_order"))
    match fault {
      "stamp" => set(row, txt("source_ns"), txt("1798116487033591951"))
      "position" => set(q, int(9L), real(0.01))
      "phase" => set(row, txt("phase"), txt("return"))
      _ => ignore(call(q, "append", [real(0.0)]))
    }
    under(call(testcase, "assertRaises", [built("AssertionError")]), _ => {
      ignore(arm_opening_result(measurement, row, int(3000000L)))
    })
  }
}

///|
test "Atlas preserves both roll offsets and positive elbow pitch without a local pose policy" {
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
