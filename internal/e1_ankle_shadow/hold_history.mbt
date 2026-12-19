///|
/// Estimate displacement across a withheld reading using the two endpoints
/// on the robot clock. The suspect packet contributes neither q nor qd.
/// Only the recorded hold reviewer collects this comparison.
fn settling_recovery(before : Packet, after : Packet, slot : Int32) -> Json? {
  let dt = (after.source_ns - before.source_ns).to_double() / 1.0e9
  let observed = after.q[slot] - before.q[slot]
  let expected = (before.qd[slot] + after.qd[slot]) * 0.5 * dt
  let residual = observed - expected
  guard observed * before.qd[slot] > 0 &&
    observed * after.qd[slot] > 0 &&
    residual.abs() <= 0.1 * RAD else {
    return None
  }
  Some({
    "slot": Json(slot),
    "before_seq": Json(before.seq),
    "after_seq": Json(after.seq),
    "elapsed_ms": dt * 1000,
    "observed_deg": observed / RAD,
    "expected_deg": expected / RAD,
    "residual_deg": residual / RAD,
  })
}

///|
/// A completed recorded window, with original measurements and no live
/// detector or motor targets. Evaluate continuity before downsampling.
pub struct HoldHistory {
  samples : Array[Packet]
  cleared : Int32
  settling : Array[Json]
}

///|
pub fn review_hold_history(
  settings : @elbow.SupportedElbowSettings,
  packets : ArrayView[Packet],
) -> HoldHistory raise {
  guard packets.get(0) is Some(initial) else { fail("missing initial packet") }
  let mut detector = Detector::new(initial, confirm_isolated=true)
  let samples = []
  let settling : Array[Json] = []
  for index, packet in packets {
    let confirmed = settling.length()
    match detector.check_packet(packet, Some(settling)) {
      Stop(reason, motor) => {
        let stop = "packet \{packet.seq}, slot \{motor}, \{reason}"
        // A later stop must not hide which earlier event was explained.
        // Do not attribute a partially checked multi-axis recovery.
        if confirmed > 0 {
          let last = settling[confirmed - 1]
          fail("\{stop}. Previous recorded recovery \{last.stringify()}")
        }
        fail(stop)
      }
      Wait => continue
      Use => ()
    }
    packet.validate_sdk_legs()
    if index == 0 {
      detector = detector.begin_hold(
        leg_tolerance_rad=settings.feedback.maximum_error_rad,
        stationary_tolerance_rad=settings.stationary_tolerance_deg * RAD,
      )
    }
    samples.push(packet)
    if packet.source_ns - initial.source_ns >=
      settings.hold_ms.to_int64() * 1000000L {
      return {
        samples,
        cleared: detector.left_events + detector.right_only_events,
        settling,
      }
    }
  }
  fail("recording ended during the hold")
}
