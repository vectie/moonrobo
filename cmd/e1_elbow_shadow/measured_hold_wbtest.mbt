///|
/// Match a private D455 pose to its full-rate status packet, then replay
/// recorded feedback through the numeric hold only. No sender is involved.
async test "the camera pose and whole-body hold share one measured reference" {
  guard @env.get_env_var("MOONROBO_LOOK_FEEDBACK") is Some(recording) else {
    return
  }
  guard @env.get_env_var("MOONROBO_LOOK_FRAME") is Some(path) &&
    @fs.read_file(path).json()
    is {
      "pose": { "source_ns": String(stamp), "names": raw_names, "q": raw_q, .. },
      ..
    } else {
    fail("expected a paired MOONROBO_LOOK_FRAME")
  }
  let slots : Map[String, Int32] = @json.from_json(
    @fs.read_file("deploy/e1/e1-joints.json").json(),
  )
  let names : Array[String] = @json.from_json(raw_names)
  let q : Array[Double] = @json.from_json(raw_q)
  assert_eq(names.length(), 23)
  assert_eq(q.length(), 23)
  let packets = recorded_packets(recording)
  guard packets.search_by(p => p.source_ns.to_string() == stamp) is Some(i) else {
    fail("no matching SDK packet for D455 pose")
  }
  let initial = packets[i]
  let seen = Array::make(23, false)
  for j, name in names {
    let slot = slots[name]
    assert_false(seen[slot])
    seen[slot] = true
    assert_eq(initial.q[slot], q[j])
  }
  let settings : @elbow.SupportedElbowSettings = @json.from_json(
    @fs.read_file("deploy/e1/supported-elbow-5deg.json").json(),
  )
  // Validate consecutive full-rate packets before sampling the hold.
  // Decimating first loses the packet that confirms an isolated ankle glitch.
  let mut detector = @ankle.Detector::new(initial, confirm_isolated=true)
  assert_true(detector.observe(initial) is Use)
  initial.validate_sdk_legs()
  detector = detector.begin_hold(
    leg_tolerance_rad=settings.feedback.maximum_error_rad,
    stationary_tolerance_rad=settings.stationary_tolerance_deg * @ankle.RAD,
  )
  let owner = @elbow.SupportedHoldFeedback::new(
    settings,
    status_sample(initial),
  )
  let mut next = initial.source_ns
  let mut peak = 0.0
  let mut count = 0
  for index, packet in packets[i:] {
    if index > 0 {
      match detector.observe(packet) {
        Stop(reason, motor) =>
          fail("packet \{packet.seq}, slot \{motor}, \{reason}")
        Wait => continue
        Use => ()
      }
      packet.validate_sdk_legs()
    }
    if packet.source_ns < next {
      continue
    }
    let sample = status_sample(packet)
    let targets = owner.next(sample, sample.receipt_ms)
    for slot in 0..<23 {
      assert_eq(targets[slot].position, initial.q[slot])
      peak = peak.max((packet.q[slot] - initial.q[slot]).abs())
    }
    assert_eq(targets[23].position, 0.0)
    assert_eq(targets[23].kp, 0.0)
    count += 1
    if packet.source_ns - initial.source_ns >=
      settings.hold_ms.to_int64() * 1000000L {
      let recovered = detector.left_events + detector.right_only_events
      println(
        "D455 pose matches packet \{initial.seq}, \{count} hold samples, \{recovered} recovered ankle samples, peak measured change \{peak / @ankle.RAD} degrees",
      )
      return
    }
    next += 20000000L
  }
  fail("recording ended during the hold")
}
