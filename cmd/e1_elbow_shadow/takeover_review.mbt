///|
/// Same field names as the recorded MoonRobo target. A proposal can be
/// compared as a hypothesis. It cannot establish factory ownership.
#derive(FromJson)
priv struct RecordedCommand {
  motor_id : Int32
  pos : Double
  vel : Double
  tau : Double
  kp : Double
  kd : Double
}

///|
#derive(FromJson)
priv struct TransferSource {
  telemetry_source_ns : String
  motors : Array[RecordedCommand]
}

///|
fn TransferSource::commands(
  self : TransferSource,
  seed : @elbow.Sample,
) -> Array[@low.MotorCommand] raise {
  guard self.telemetry_source_ns == seed.source_ns.to_string() else {
    fail("outgoing control reference belongs to a different sample")
  }
  self.motors.mapi((i, m) => {
    guard m.motor_id == i else { fail("outgoing motor order mismatch") }
    { position: m.pos, velocity: m.vel, torque: m.tau, kp: m.kp, kd: m.kd, }
  })
}

///|
/// Evaluate the change of control law at one fixed state. No plant model
/// is implied. Changes in measured posture are evaluated independently.
fn transfer_comparison(
  seed : @elbow.Sample,
  source : TransferSource,
  duration_ms : Int32,
) -> Json raise {
  let active = source.commands(seed)
  let path = HoldTransfer::new(seed, active[:], duration_ms)
  let plain = seed.stand_candidate()
  let mut plain_peak = 0.0
  let mut matched_peak = 0.0
  let mut left_roll_step = 0.0
  for tick in 0..<=(duration_ms / @elbow.DT_MS) {
    let frame = path.at((tick * @elbow.DT_MS).to_int64() * 1000000L)
    for i in 0..<23 {
      let m = seed.motors[i]
      let before = modeled_effort(active[i], m.position, m.velocity)
      if tick == 0 {
        let jump = modeled_effort(plain[i], m.position, m.velocity) - before
        plain_peak = plain_peak.max(jump.abs())
        if i == 1 {
          left_roll_step = jump
        }
      }
      guard frame[i].position == m.position else { fail("hold target moved") }
      let effort = modeled_effort(frame[i], m.position, m.velocity)
      matched_peak = matched_peak.max((effort - before).abs())
    }
  }
  {
    "basis": "supplied outgoing PD law at fixed measured state",
    "position_only_peak_step_nm": plain_peak,
    "position_only_left_roll_step_nm": left_roll_step,
    "transfer_peak_difference_nm": matched_peak,
  }
}

///|
fn review_takeover(
  settings : @elbow.SupportedElbowSettings,
  packets : ArrayView[@ankle.Packet],
  source : TransferSource?,
) -> Json raise {
  guard packets.get(0) is Some(initial) else { fail("missing initial packet") }
  let seed = status_sample(initial)
  let owner = @elbow.SupportedHoldFeedback::new(settings, seed)
  let stance = @ankle.SupportedStance::for_reference(initial, 0.0)
  // Validate at full rate. Sampling first loses the packet that confirms
  // recovery from an isolated ankle glitch.
  let mut detector = @ankle.Detector::new(initial, confirm_isolated=true)
  let mut next = initial.source_ns
  let mut peak = 0.0
  let mut count = 0
  for index, packet in packets {
    match detector.observe(packet) {
      Stop(reason, motor) =>
        fail("packet \{packet.seq}, slot \{motor}, \{reason}")
      Wait => continue
      Use => ()
    }
    packet.validate_sdk_legs()
    if index == 0 {
      detector = detector.begin_hold(
        leg_tolerance_rad=settings.feedback.maximum_error_rad,
        stationary_tolerance_rad=settings.stationary_tolerance_deg * @ankle.RAD,
      )
    }
    stance.observe(packet)
    for slot in 0..<23 {
      peak = peak.max((packet.q[slot] - initial.q[slot]).abs())
    }
    if packet.source_ns < next {
      continue
    }
    let sample = status_sample(packet)
    let targets = owner.next(sample, sample.receipt_ms)
    for slot in 0..<23 {
      guard targets[slot].position == initial.q[slot] else {
        fail("hold reference changed at slot \{slot}")
      }
    }
    guard targets[23].position == 0.0 && targets[23].kp == 0.0 else {
      fail("reserved slot used for position control")
    }
    count += 1
    let elapsed = packet.source_ns - initial.source_ns
    if elapsed >= settings.hold_ms.to_int64() * 1000000L {
      let comparison = match source {
        None => Json::null()
        Some(commands) => transfer_comparison(seed, commands, settings.hold_ms)
      }
      return {
        "format": "moonrobo.e1-takeover-replay.v1",
        "published": false,
        "physical_hold_verified": false,
        "power_qualified": false,
        "baseline_sequence": Json(initial.seq),
        "end_sequence": Json(packet.seq),
        "elapsed_ms": elapsed.to_double() / 1000000,
        "fixed_position_targets": 23,
        "hold_samples": Json(count),
        "cleared_ankle_samples": Json(
          detector.left_events + detector.right_only_events,
        ),
        "peak_measured_change_deg": peak / @ankle.RAD,
        "stance": stance.report(),
        "outgoing_command_supplied": Json(source is Some(_)),
        "modeled_transfer": comparison,
      }
    }
    next += @elbow.DT_MS.to_int64() * 1000000L
  }
  fail("recording ended during the hold")
}
