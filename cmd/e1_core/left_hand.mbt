///|
fn angle_changes(q : Array[Double], end : Array[Double]) -> Json {
  let changes : Array[Json] = []
  for id, angle in q {
    if angle != end[id] {
      changes.push({
        "slot": Json(id),
        "from_deg": Json(angle / @pose.RAD_PER_DEG),
        "to_deg": Json(end[id] / @pose.RAD_PER_DEG),
      })
    }
  }
  Json(changes)
}

///|
fn ready_changes(q : Array[Double]) -> Json raise {
  angle_changes(q, @pose.left_arm_ready_rad(q))
}

///|
// The one-tick software joint model uses a deterministic 20 ms clock.
// Return a measurement summary, never a motor record or a hold receipt.
fn left_hand_bench(rig : @hand.SdkRig, opening : Array[Double]) -> Json raise {
  let session = @control.left_hand_session(
    rig,
    0L,
    opening,
    settle_ms=500L,
    band_rad=0.0001,
  )
  let ready = @pose.ShoulderReturn::for_left_hand(opening).at_ms(
    @pose.SHOULDER_RETURN_MS,
  )
  let mut feedback = opening.copy()
  let mut lift : Int64? = None
  let mut entry : Int64? = None
  let mut peak = Json::null()
  let mut held = 0
  for tick in 1..<=2200 {
    let ms = tick.to_int64() * 20L
    let before = session.phase()
    match session.tick(ms, feedback) {
      Reference(q) => {
        if before == Confirm && session.phase() == Track {
          lift = Some(ms)
        }
        if lift is Some(origin) {
          for i, angle in q {
            guard i is (0 | 2 | 3 | 4) || angle == ready[i] else {
              fail("lift changed a held axis")
            }
          }
          let projection = measured_left_hand(rig, feedback)
          let visible = projection is { "in_frame": True, .. }
          if visible && entry is None {
            entry = Some(ms - origin)
          }
          // Feedback reflects the previous tick's reference.
          let age = ms - origin - 20L
          if age >= 15000L && age < 16000L {
            guard visible else { fail("lost projected hand at the top") }
            held += 1
            peak = projection
          }
        }
        feedback = q
      }
      Release(Completed) => {
        guard lift is Some(start_ms) &&
          entry is Some(entry_ms) &&
          feedback == ready &&
          held == 50 &&
          session.released() is Finished(Completed) else {
          fail("incomplete left hand cycle")
        }
        return {
          "kind": "result",
          "board": "software",
          "scenario": "look-left",
          "physical_output": false,
          "boundary": ready_changes(opening),
          "zero_return": angle_changes(opening, ready),
          "lift_start_ms": Json(start_ms.to_int()),
          "first_in_frame_ms_from_lift": Json(entry_ms.to_int()),
          "projected_dwell_samples": Json(held),
          "peak": peak,
          "returned_to_ready": true,
          "software_released": true,
          "elapsed_ms": Json(ms.to_int()),
        }
      }
      _ => fail("unexpected left hand session outcome")
    }
  }
  fail("left hand bench did not complete")
}

///|
// Sample the board's software timeline. No feedback is synthesized or
// sent to the status reader. Only the opening comes from the robot.
fn nearest_left_report(
  rig : @hand.SdkRig,
  opening : Array[Double],
  frame : Json,
) -> Json raise {
  let (lift_ms, motion) = @control.nearest_left_hand(rig, opening)
  let ready = (motion.at_ms)(lift_ms)
  let mut first_in_frame = Json::null()
  let mut peak = Json::null()
  let mut ms = 0L
  while ms <= motion.duration_ms {
    let row = (motion.at_ms)(ms)
    if ms >= lift_ms {
      peak = measured_left_hand(rig, row)
      if first_in_frame is Null && peak is { "in_frame": True, .. } {
        first_in_frame = Json(ms.to_int())
      }
    }
    ms += 20L
  }
  {
    "kind": "result",
    "scenario": "look-left",
    "board": "software",
    "physical_output": false,
    "source_ns": match frame {
      { "source_ns": String(stamp), .. } => Json(stamp)
      _ => Json::null()
    },
    "recovery": "nearest",
    "hold_ms": 3000,
    "recovery_ms": Json(lift_ms.to_int() - 3000),
    "boundary": angle_changes(opening, ready),
    "lift_start_ms": Json(lift_ms.to_int()),
    "first_projected_in_frame_ms": first_in_frame,
    "peak": peak,
    "elapsed_ms": Json(motion.duration_ms.to_int()),
  }
}

///|
// Positions are sampled from the same task as the board bench. A source
// timestamp identifies the opening only. It is not live per-tick feedback.
fn write_left_references(xml : String, snapshot : String) -> Unit raise {
  let receipt = @json.parse(snapshot)
  guard receipt is { "source_ns": String(stamp), .. } else {
    fail("expected a timestamped E1 opening receipt")
  }
  let q = @sdk_e1.measured_pose_rad(receipt)
  let rig = @hand.SdkRig::load(xml)
  let (lift_ms, motion) = @control.nearest_left_hand(rig, q)
  for elapsed_ms = 0L
      elapsed_ms <= motion.duration_ms
      elapsed_ms = elapsed_ms + 20L {
    log_event({
      "kind": "look-left-reference",
      "opening_source_ns": Json(stamp),
      "elapsed_ms": Json(elapsed_ms.to_int()),
      "phase": if elapsed_ms < 3000L {
        "hold"
      } else if elapsed_ms < lift_ms {
        "return"
      } else {
        "lift"
      },
      "positions_rad_sdk_order": Json((motion.at_ms)(elapsed_ms)),
    })
  }
}
