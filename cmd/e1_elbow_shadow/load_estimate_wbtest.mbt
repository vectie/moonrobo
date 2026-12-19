///|
fn load_fixture(i : Int32, torque : Double) -> LoadReading {
  let q = Array::make(24, 0.0)
  let qd = Array::make(24, 0.0)
  let tau = Array::make(24, 0.0)
  q[1] = if i == 5 { -0.08 } else { -0.09 }
  qd[1] = 0.02
  tau[1] = torque
  tau[23] = 90
  let stamp = 1000000000L + i.to_int64() * 200000000L
  {
    status: {
      seq: i,
      source_ns: stamp,
      arrival_ns: stamp,
      q,
      qd,
      error: Array::make(24, 0),
    },
    tau,
  }
}

///|
test "estimate uses the measured pose and speed and separates ambiguous torque zeros" {
  // The first record is outside the open left edge of the one-second window.
  let history = [100.0, 1, 0, 0, 3, 0].mapi(load_fixture)
  guard estimate_load(history[:])
    is {
      "samples": Number(5, ..),
      "published": False,
      "power_qualified": False,
      "factory_command_identified": False,
      "joints": Array(joints),
      ..
    } else {
    fail("expected diagnostic report")
  }
  assert_eq(joints.length(), 23)
  assert_true(joints[0] is { "nonzero_only": Null, .. })
  guard joints[1]
    is {
      "all_reports_median_nm": Number(0, ..),
      "nonzero_samples": Number(2, ..),
      "nonzero_only": {
        "median_nm": Number(2, ..),
        "median_effort_change_nm": Number(delta, ..),
        "static_shift_deg": Number(shift, ..),
        ..
      },
      ..
    } else {
    fail("missing conditional estimate")
  }
  assert_true((delta - (50.0 * 0.01 - 5.0 * 0.02 - 2)).abs() < 1.0e-10)
  assert_true((shift + 2.0 / 50.0 / @ankle.RAD).abs() < 1.0e-10)
}

///|
test "gaps before the window have no effect and gaps inside it are reported" {
  let data = [load_fixture(0, 1), load_fixture(7, 3), load_fixture(8, 4)]
  assert_eq(estimate_load(data[:]), estimate_load(data[1:]))
  data.push(load_fixture(10, 1))
  try estimate_load(data[:]) catch {
    _ => ()
  } noraise {
    _ => fail("incomplete history accepted")
  }
}

///|
test "load comparison uses the measured shift and only the difference in static predictions" {
  let prior = [load_fixture(1, 7.5), load_fixture(2, 0)]
  guard estimate_load(prior[:]) is { "joints": Array(before), .. } else {
    fail("missing prior")
  }
  let baseline : HoldHistory = {
    sequence: 2,
    before,
    offset_deg: Array::make(23, -5.32),
  }
  let current = [load_fixture(3, 2.5)]
  let report = estimate_load(current[:])
  guard baseline.compare(report)
    is {
      "published": False,
      "power_qualified": False,
      "sequence": Number(3, ..),
      "prior_sequence": Number(2, ..),
      "joints": Array(joints),
      ..
    } else {
    fail("missing comparison")
  }
  assert_eq(joints.length(), 23)
  assert_true(joints[0] is { "load_adjusted_prediction_deg": Null, .. })
  guard joints[1] is { "load_adjusted_prediction_deg": Number(value, ..), .. } else {
    fail("missing estimate")
  }
  assert_true((value - (-5.32 + 5.0 / 50.0 / @ankle.RAD)).abs() < 1.0e-10)
  assert_true(report is { "format": "moonrobo.e1-static-load-estimate.v1", .. })
  guard baseline.compare(estimate_load(prior[:]))
    is { "joints": Array(same), .. } else {
    fail("missing comparison")
  }
  assert_true(
    same[1] is { "load_adjusted_prediction_deg": Number(-5.32, ..), .. },
  )
}
