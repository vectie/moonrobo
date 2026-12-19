///|
/// Review a measured stance in recorded time. This is an offline
/// comparison only. No commissioning receipt or target stream is produced.
fn review_supported(
  settings : @elbow.SupportedElbowSettings,
  packets : Array[@ankle.Packet],
  hold90~ : Bool = false,
) -> Json raise {
  settings.validate()
  guard packets.get(0) is Some(first) else { fail("empty status recording") }
  let mut detector = @ankle.Detector::new(first, confirm_isolated=true)
  let mut baseline = first
  let mut owner : @elbow.SupportedElbowTrial? = None
  let mut last_tick = None
  let mut ticks = 0
  let mut peak = 0.0
  let mut last = 0.0
  let mut max_leg_drift = 0.0
  let mut max_elbow_drift = 0.0
  let mut max_leg_bias = 0.0
  let mut stance = @ankle.SupportedStance::new(first, settings)
  let slot = @elbow.ELBOW_SLOT
  let duration = if hold90 {
    settings.hold_ms
  } else {
    settings.hold_ms + settings.motion_ms + settings.return_hold_ms
  }
  for index, p in packets {
    match detector.observe(p) {
      Stop(reason, motor) => fail("packet \{p.seq}, slot \{motor}, \{reason}")
      Wait => continue
      Use => ()
    }
    p.validate_sdk_legs()
    if owner is None {
      if (p.q[slot] - first.q[slot]).abs() > @ankle.RAD {
        fail("elbow moving during baseline")
      }
      if p.arrival_ns - first.arrival_ns < 1000000000L {
        continue
      }
      baseline = p
      stance = if hold90 {
        @ankle.SupportedStance::for_reference(baseline, 0.0)
      } else {
        @ankle.SupportedStance::new(baseline, settings)
      }
      detector = detector.begin_hold(
        leg_tolerance_rad=settings.feedback.maximum_error_rad,
        stationary_tolerance_rad=settings.stationary_tolerance_deg * @ankle.RAD,
      )
      owner = Some(@elbow.SupportedElbowTrial::new(settings, status_sample(p)))
    }
    guard owner is Some(trial) else { fail("missing trial") }
    let now = p.arrival_ns / 1000000L
    stance.observe(p)
    for i in 0..<23 {
      if @elbow.leg_slot(i) {
        max_leg_drift = max_leg_drift.max((p.q[i] - baseline.q[i]).abs())
      }
    }
    max_elbow_drift = max_elbow_drift.max((p.q[slot] - baseline.q[slot]).abs())
    if trial.elapsed_ms(now) >= duration.to_int64() {
      let expected = if hold90 { -1 } else { @elbow.FRAMES - 1 }
      guard trial.reference_frame() == expected && last == 0.0 else {
        fail("incomplete supported reference return")
      }
      let result : Json = {
        "format": if hold90 {
          "moonrobo.e1-hold-replay.v1"
        } else {
          "moonrobo.e1-supported-replay.v1"
        },
        "published": false,
        "power_qualified": false,
        "physical_handback_verified": false,
        "tracking": "unexecuted, recorded feedback only",
        "baseline_sequence": Json(baseline.seq),
        "stance": stance.report(),
        "end_sequence": Json(p.seq),
        "elapsed_ms": Json(trial.elapsed_ms(now).to_int()),
        "baseline_knees_deg": Json([
          baseline.q[8] / @ankle.RAD,
          baseline.q[19] / @ankle.RAD,
        ]),
        "baseline_left_elbow_deg": baseline.q[slot] / @ankle.RAD,
        "max_accepted_leg_drift_deg": max_leg_drift / @ankle.RAD,
        "max_calculated_leg_bias_nm": max_leg_bias,
        "max_observed_elbow_drift_deg": max_elbow_drift / @ankle.RAD,
        "cleared_ankle_samples_during_trial": Json(
          detector.left_events + detector.right_only_events,
        ),
        "replay_ticks": Json(ticks),
        "reference_peak_offset_deg": peak / @ankle.RAD,
        "reference_final_offset_deg": last / @ankle.RAD,
      }
      if hold90 {
        return review_slow_fold(result, baseline, detector, packets[index:])
      }
      return result
    }
    if last_tick is Some(previous) && now - previous < 10L {
      continue
    }
    // During a stationary hold the recorded elbow can be checked against
    // its actual start. A simulated fold has no such measured following.
    let frame = trial.next(status_sample(p), now, shadow=!hold90)
    for i in 0..<23 {
      if (hold90 || i != slot) && frame[i].position != baseline.q[i] {
        fail("fixed target changed at slot \{i}")
      }
      if @elbow.leg_slot(i) {
        max_leg_bias = max_leg_bias.max(frame[i].torque.abs())
      }
    }
    last = frame[slot].position - baseline.q[slot]
    peak = peak.min(last)
    last_tick = Some(now)
    ticks += 1
  }
  fail("recording ended before supported replay completed")
}
