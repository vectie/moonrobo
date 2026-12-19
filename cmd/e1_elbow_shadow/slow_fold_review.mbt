///|
/// Replay the independent suspended elbow90 path only after reviewing the
/// supported hold. The two owners have distinct feedback laws. No proposal
/// crosses the boundary. Both paths see the same original signed baseline.
fn review_slow_fold(
  hold_report : Json,
  baseline : @ankle.Packet,
  detector : @ankle.Detector,
  packets : ArrayView[@ankle.Packet],
) -> Json raise {
  let clip = @elbow.Clip::slow_fold_return()
  let hold = status_sample(baseline).stand_candidate()
  let measured = Branch::new(clip, hold, simulate_elbow=false, suspended=true)
  let tracking = Branch::new(clip, hold, simulate_elbow=true, suspended=true)
  let stance = @ankle.SupportedStance::for_reference(baseline, peak_deg(clip))
  let start = packets[0]
  let mut last = start
  let mut ticks = 0
  let mut max_elbow_change = 0.0
  let mut reason = "recording ended during slow fold"
  for i, p in packets {
    last = p
    // The hold has already accepted the boundary packet.
    if i > 0 {
      match detector.observe(p) {
        Stop(why, slot) => {
          reason = "\{why} at slot \{slot}"
          break
        }
        Wait => continue
        Use => ()
      }
    }
    p.validate_sdk_legs()
    stance.observe(p)
    max_elbow_change = max_elbow_change.max(
      (p.q[@elbow.ELBOW_SLOT] - baseline.q[@elbow.ELBOW_SLOT]).abs(),
    )
    let due = start.arrival_ns + (ticks * clip.step_ms).to_int64() * 1000000L
    if p.arrival_ns < due {
      continue
    }
    let now = p.arrival_ns / 1000000L
    measured.record(p, now, clip, hold)
    tracking.record(p, now, clip, hold)
    ticks += 1
    if ticks == clip.offset_degrees.length() ||
      (measured.stop is Some(_) && tracking.stop is Some(_)) {
      break
    }
  }
  // An incomplete recording must never look like a completed fold.
  if ticks < clip.offset_degrees.length() {
    measured.stop_at(reason, last.seq)
    tracking.stop_at(reason, last.seq)
  }
  {
    "format": "moonrobo.e1-hold90-replay.v1",
    "published": false,
    "power_qualified": false,
    "physical_hold_verified": false,
    "physical_stop_verified": false,
    "physical_handback_verified": false,
    "supported_hold": hold_report,
    "slow_fold": {
      "first_sequence": Json(start.seq),
      "last_sequence": Json(last.seq),
      "reference_duration_ms": Json(duration_ms(clip)),
      "observed_duration_ms": Json(
        ((last.arrival_ns - start.arrival_ns) / 1000000L).to_int(),
      ),
      "reference_peak_deg": peak_deg(clip),
      "stance": stance.report(),
      "max_observed_elbow_change_deg": max_elbow_change / @ankle.RAD,
      "recorded_feedback": measured.report(),
      "simulated_elbow_feedback": tracking.report(),
    },
  }
}
