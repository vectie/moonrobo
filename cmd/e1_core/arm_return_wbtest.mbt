///|
fn arm_packet(ms : Int64, q : Array[Double]) -> Json {
  {
    "kind": "arm-feedback",
    "source_ns": Json((1798116487033591950L + ms * 1000000L).to_string()),
    "measured_rad_sdk_order": Json(q),
  }
}

///|
test "ELF returns the signed opening, separates SDK and requested changes, and stops on demand" {
  let q = opening_arm()
  let task = ArmReturn::new()
  assert_eq(task.advance({ "kind": "prepare" }, 0L), { "kind": "prepared" })
  assert_true(task.session is None)
  let first = task.advance(arm_packet(0L, q), 6000L)
  guard first
    is {
      "kind": "arm-reference",
      "phase": "hold",
      "source_ns": "1798116487033591950",
      "sdk_differences": [{ "slot": 1, .. }, { "slot": 12, .. }],
      "zero_return": [{ "slot": 1, .. }, { "slot": 3, .. }, { "slot": 12, .. }],
      "positions_rad_sdk_order": positions,
      ..
    } else {
    fail(first.stringify())
  }
  assert_eq(positions, Json(q))
  assert_true(
    task.advance({ "kind": "stop" }, 6020L)
    is { "kind": "release", "reason": "stopped", .. },
  )
  assert_true(
    task.advance(arm_packet(40L, q), 6040L)
    is { "kind": "release", "reason": "stopped", .. },
  )
}

///|
test "wire session uses elapsed ELF time and waits for a measured endpoint" {
  let q = Array::make(23, 0.0)
  q[1] = 0.04
  q[3] = -0.08
  q[12] = -0.02
  q[8] = 0.15
  let task = ArmReturn::new()
  ignore(task.advance(arm_packet(0L, q), 100L))
  ignore(task.advance(arm_packet(500L, q), 600L))
  guard task.advance(arm_packet(5490L, q), 5600L)
    is { "phase": "return", "positions_rad_sdk_order": mid, .. } else {
    fail("no halfway reference")
  }
  let halfway : Array[Double] = @json.from_json(mid)
  assert_eq([halfway[1], halfway[3], halfway[12], halfway[8]], [
    0.02, -0.04, -0.01, 0.15,
  ])
  for t in [10500L, 11000L] {
    assert_true(
      task.advance(arm_packet(t, q), t + 100L) is { "phase": "confirm", .. },
    )
  }
  let end = q.copy()
  for i in [1, 3, 12] {
    end[i] = 0
  }
  ignore(task.advance(arm_packet(11100L, end), 11200L))
  assert_true(
    task.advance(arm_packet(11600L, end), 11700L)
    is { "kind": "release", "reason": "confirmed", .. },
  )
}
