///|
fn range_packet(seq : Int32, left : Double, right : Double) -> @ankle.Packet {
  let q = Array::make(24, 0.0)
  q[1] = left * @ankle.RAD
  q[12] = right * @ankle.RAD
  q[23] = 12.5
  let ns = 1000000000L + seq.to_int64() * 3000000L
  {
    seq,
    source_ns: ns,
    arrival_ns: ns,
    q,
    qd: Array::make(24, 0.0),
    error: Array::make(24, 0),
  }
}

///|
test "wait for both shoulders then qualify the actual returned pose" {
  let recovery = RangeRecovery::new()
  let initial = range_packet(0, -5.366, 2.131)
  let original = initial.q.copy()
  assert_true(recovery.observe(initial, 1000L, 1000L) is AwaitRange)
  assert_eq(initial.q, original)
  assert_true(
    recovery.first_request
    is Some(
      {
        "phase": "await-range",
        "changes": [
          { "slot": 1, "to_deg": 0, .. },
          { "slot": 12, "to_deg": 0, .. },
        ],
        "motor_targets_sent": 0,
        ..
      },
    ),
  )
  let partial = range_packet(1, 0.0, 0.25)
  assert_true(recovery.observe(partial, 1003L, 1000L) is AwaitRange)
  assert_eq(recovery.pending, [12])
  let restored = range_packet(2, 0.2, 0.0)
  restored.q[8] = 0.17451
  guard recovery.observe(restored, 1006L, 1000L) is BeginStationary(first) else {
    fail("expected a fresh stationary window")
  }
  assert_eq(first.seq, 2)
  assert_eq(first.q, restored.q)
  assert_eq(first.q[8], 0.17451)
  assert_eq(first.q[1], 0.2 * @ankle.RAD)
  let detector = @ankle.Detector::new(first, confirm_isolated=true)
  assert_true(detector.observe(first) is Use)
  assert_eq(detector.baseline.arrival_ns, restored.arrival_ns)
}

///|
test "a shoulder correction cannot hide positive left elbow feedback" {
  let recovery = RangeRecovery::new(fold_deg=5)
  let initial = range_packet(0, -4.623, 1.475)
  initial.q[3] = 0.00019073486328125
  let before = initial.q.copy()
  assert_true(recovery.observe(initial, 1000L, 1000L) is AwaitRange)
  assert_eq(recovery.pending, [1, 3, 12])
  assert_eq(initial.q, before)
  let partial = range_packet(1, 0, 0)
  partial.q[3] = initial.q[3]
  assert_true(recovery.observe(partial, 1003L, 1000L) is AwaitRange)
  assert_eq(recovery.pending, [3])
  let returned = range_packet(2, 0, 0)
  assert_true(recovery.observe(returned, 1006L, 1000L) is BeginStationary(_))
}

///|
test "in-range opening including exact endpoints skips recovery" {
  let recovery = RangeRecovery::new()
  let p = range_packet(0, 0.0, -135.0)
  guard recovery.observe(p, 1000L, 1000L) is BeginStationary(first) else {
    fail("valid opening held back")
  }
  assert_eq(first.q, p.q)
  assert_true(recovery.first_request is None)
}

///|
test "recovery checks all physical joints and ignores reserved status slot" {
  let recovery = RangeRecovery::new()
  let p = range_packet(0, 0.0, 0.0)
  p.q[8] = -0.01
  p.q[22] = 1.9
  assert_true(recovery.observe(p, 1000L, 1000L) is AwaitRange)
  assert_eq(recovery.pending, [8, 22])
  assert_true(
    recovery.observe(range_packet(1, 0, 0), 1003L, 1000L) is BeginStationary(_),
  )
}

///|
test "a stale, repeated, faulty or late packet cannot start qualification" {
  for scenario in ["stale", "repeat", "fault", "late"] {
    let recovery = RangeRecovery::new()
    let opening = range_packet(0, -5, 2)
    assert_true(recovery.observe(opening, 1000L, 1000L) is AwaitRange)
    let next = range_packet(if scenario == "repeat" { 0 } else { 1 }, 0, 0)
    if scenario == "fault" {
      next.error[1] = 1
    }
    let now = match scenario {
      "stale" => 1044L
      "late" => 11001L
      _ => 1003L
    }
    try recovery.observe(next, now, 1000L) catch {
      _ => ()
    } noraise {
      _ => fail("accepted \{scenario} recovery")
    }
  }
}
