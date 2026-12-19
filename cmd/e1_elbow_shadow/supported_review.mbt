///|
/// Compare absolute SDK limits separately from motion relative to the
/// observed stance. Never replace an observed position with an endpoint.
fn sdk_stance_review(
  baseline : @ankle.Packet,
  minimum : Array[Double],
  maximum : Array[Double],
  peak : Double,
) -> Json {
  let outside : Array[Json] = []
  for i in 0..<23 {
    let (lo, hi) = @elbow.sdk_travel_deg(i).unwrap()
    let fold = if i == @elbow.ELBOW_SLOT { peak } else { 0.0 }
    let reference_min = baseline.q[i] + fold
    if minimum[i] < lo * @ankle.RAD ||
      maximum[i] > hi * @ankle.RAD ||
      reference_min < lo * @ankle.RAD {
      outside.push({
        "slot": Json(i),
        "sdk_deg": Json([lo, hi]),
        "observed_deg": Json([minimum[i] / @ankle.RAD, maximum[i] / @ankle.RAD]),
        "reference_deg": Json([
          reference_min / @ankle.RAD,
          baseline.q[i] / @ankle.RAD,
        ]),
      })
    }
  }
  {
    "baseline_rad_sdk_order": Json(baseline.q[:23].to_owned()),
    "within_sdk_ranges": Json(outside.is_empty()),
    "outside_sdk_ranges": Json(outside),
  }
}

///|
/// Review a measured stance in recorded time. This is an offline
/// comparison only. No commissioning receipt or target stream is produced.
fn review_supported(
  settings : @elbow.SupportedElbowSettings,
  packets : Array[@ankle.Packet],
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
  let mut minimum : Array[Double] = []
  let mut maximum : Array[Double] = []
  let slot = @elbow.ELBOW_SLOT
  let duration = (settings.hold_ms +
  settings.motion_ms +
  settings.return_hold_ms).to_int64()
  for p in packets {
    match detector.observe(p) {
      Stop(reason, motor) => fail("packet \{p.seq}, slot \{motor}, \{reason}")
      Wait => continue
      Use => ()
    }
    // Use each leg's SDK range, including the right knee. A historical
    // out-of-range exception applies only in its own commissioning path.
    for i in 0..<23 {
      if @elbow.leg_slot(i) && !@elbow.leg_position_in_range(i, p.q[i]) {
        fail("packet \{p.seq}, leg outside SDK range at slot \{i}")
      }
    }
    if owner is None {
      if (p.q[slot] - first.q[slot]).abs() > @ankle.RAD {
        fail("elbow moving during baseline")
      }
      if p.arrival_ns - first.arrival_ns < 1000000000L {
        continue
      }
      baseline = p
      minimum = baseline.q[:23].to_owned()
      maximum = minimum.copy()
      detector = detector.begin_hold(
        leg_tolerance_rad=settings.feedback.maximum_error_rad,
        stationary_tolerance_rad=settings.stationary_tolerance_deg * @ankle.RAD,
      )
      owner = Some(@elbow.SupportedElbowTrial::new(settings, status_sample(p)))
    }
    guard owner is Some(trial) else { fail("missing trial") }
    let now = p.arrival_ns / 1000000L
    for i in 0..<23 {
      minimum[i] = minimum[i].min(p.q[i])
      maximum[i] = maximum[i].max(p.q[i])
      if @elbow.leg_slot(i) {
        max_leg_drift = max_leg_drift.max((p.q[i] - baseline.q[i]).abs())
      }
    }
    max_elbow_drift = max_elbow_drift.max((p.q[slot] - baseline.q[slot]).abs())
    if trial.elapsed_ms(now) >= duration {
      guard trial.reference_frame() == @elbow.FRAMES - 1 && last == 0.0 else {
        fail("incomplete supported reference return")
      }
      return {
        "format": "moonrobo.e1-supported-replay.v1",
        "published": false,
        "power_qualified": false,
        "physical_handback_verified": false,
        "tracking": "unexecuted, recorded feedback only",
        "baseline_sequence": Json(baseline.seq),
        "stance": sdk_stance_review(baseline, minimum, maximum, peak),
        "end_sequence": Json(p.seq),
        "baseline_knees_deg": Json([
          baseline.q[8] / @ankle.RAD,
          baseline.q[19] / @ankle.RAD,
        ]),
        "baseline_left_elbow_deg": baseline.q[slot] / @ankle.RAD,
        "max_accepted_leg_drift_deg": max_leg_drift / @ankle.RAD,
        "max_observed_elbow_drift_deg": max_elbow_drift / @ankle.RAD,
        "cleared_ankle_samples_during_trial": Json(
          detector.left_events + detector.right_only_events,
        ),
        "replay_ticks": Json(ticks),
        "reference_peak_offset_deg": peak / @ankle.RAD,
        "reference_final_offset_deg": last / @ankle.RAD,
      }
    }
    if last_tick is Some(previous) && now - previous < 10L {
      continue
    }
    let frame = trial.next(status_sample(p), now, shadow=true)
    for i in 0..<23 {
      if i != slot && frame[i].position != baseline.q[i] {
        fail("non-elbow target changed at slot \{i}")
      }
    }
    last = frame[slot].position - baseline.q[slot]
    peak = peak.min(last)
    last_tick = Some(now)
    ticks += 1
  }
  fail("recording ended before supported replay completed")
}
