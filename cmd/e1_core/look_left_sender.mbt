///|
#derive(FromJson)
priv struct LookLeftFeedback {
  source_ns : Int64
  arrival_ns : Int64
  q : Array[Double]
  error : Array[Int32]
}

///|
#derive(FromJson)
priv struct LookLeftStatus {
  motor_ids : Array[Int32]
  packet : LookLeftFeedback
}

///|
const FOLLOWING_STOP_FRAMES : Int32 = 5

///|
// Count every received frame against the last target during the lift.
// Each motor has its own count so a recovery clears only that motor.
fn look_left_following(
  target : ArrayView[Double],
  measured : ArrayView[Double],
  streaks : FixedArray[Int32],
  lift_started~ : Bool,
) -> Bool raise {
  if !lift_started {
    return true
  }
  let mut ready = true
  for slot, angle in target {
    if (measured[slot] - angle).abs() <= 5.0 * @pose.RAD_PER_DEG {
      streaks[slot] = 0
    } else {
      streaks[slot] += 1
      guard streaks[slot] < FOLLOWING_STOP_FRAMES else {
        fail("E1 following error at slot \{slot} for \{streaks[slot]} frames")
      }
      ready = false
    }
  }
  ready
}

///|
// The coordinator forwards the independent packet capture here. Saved
// reference files do not supply the timing or feedback for a live run.
fn send_hand_references(xml : String, right~ : Bool) -> Unit raise {
  let rig = @hand.SdkRig::load(xml)
  let stage = if right { "look-right" } else { "look-left" }
  let metadata = if right { "look_right" } else { "look_left" }
  let buffer = FixedArray::make(16384, b'\x00')
  let mut task : (Int64, Int64, @body.Motion)? = None
  let mut last_source = 0L
  let mut next_reference = 0L
  let mut sequence = 0
  let mut last_target : Array[Double]? = None
  let following_streaks = FixedArray::make(@pose.JOINT_COUNT, 0)
  let mut lift_started = false
  let mut end_sent = false
  for ;; {
    let length = read_line(buffer)
    guard length > 0 else { fail("end of E1 motor feedback") }
    let line = @utf8.decode(Bytes::from_array(buffer[:length]))
    let state : LookLeftStatus = @json.from_json(@json.parse(line))
    let packet = state.packet
    let monotonic = monotonic_ms()
    let wall_ms = @env.now().reinterpret_as_int64()
    let received_ms = packet.arrival_ns / 1000000L
    let age_ms = wall_ms - received_ms
    guard monotonic >= 0L &&
      age_ms >= 0L &&
      age_ms <= 40L &&
      packet.source_ns > last_source &&
      state.motor_ids.length() == 24 &&
      packet.q.length() == 24 &&
      packet.error.length() == 24 else {
      fail("stale or incomplete E1 motor feedback")
    }
    for slot in 0..<@pose.JOINT_COUNT {
      guard state.motor_ids[slot] == slot &&
        packet.error[slot] == 0 &&
        packet.q[slot].is_finite() else {
        fail("invalid E1 motor feedback at slot \{slot}")
      }
    }
    last_source = packet.source_ns
    if last_target is Some(target) &&
      !look_left_following(target, packet.q, following_streaks, lift_started~) {
      continue
    }
    if monotonic < next_reference {
      continue
    }
    if end_sent {
      log_event({ "kind": "stop", "reason": "stage complete" })
      return
    }
    let (start, lift_ms, motion) = match task {
      Some(active) => active
      None => {
        let (lift, motion) = if right {
          @control.right_hand_lift(rig, packet.q[:23])
        } else {
          @control.nearest_left_hand(rig, packet.q[:23])
        }
        let active = (monotonic, lift, motion)
        task = Some(active)
        active
      }
    }
    // Drop queued input rather than emitting a catch-up burst. Timestamp
    // the target at production, and keep the original packet receipt time.
    let elapsed = (monotonic - start).min(motion.duration_ms)
    let target = (motion.at_ms)(elapsed)
    let motors : Array[Json] = Array::makei(24, slot => {
      "motor_id": Json(slot),
      "pos": Json(if slot < 23 { target[slot] } else { 0.0 }),
      "vel": 0.0,
      "tau": 0.0,
      "kp": if slot < 23 {
        50.0
      } else {
        0.0
      },
      "kd": if slot is (9 | 10 | 20 | 21) {
        1.0
      } else {
        5.0
      },
    })
    let event : Map[String, Json] = {
      "kind": "target",
      "stage": Json(stage),
      "profile": "suspended",
      "sequence": Json(sequence),
      "action": 11,
      "axes": [0, 0],
      "receipt_ms": Json(@env.now().to_string()),
      "telemetry_receipt_ms": Json(received_ms.to_string()),
      "telemetry_source_ns": Json(packet.source_ns.to_string()),
      "motors": Json(motors),
    }
    event[metadata] = {
      "elapsed_ms": Json(elapsed.to_int()),
      "lift_ms": Json(lift_ms.to_int()),
      "lift_end_rad": Json((motion.at_ms)(motion.duration_ms)),
      "feedback_rad": Json(packet.q[:23].to_owned()),
    }
    log_event(Json(event))
    sequence += 1
    lift_started = elapsed > lift_ms
    last_target = Some(target)
    end_sent = elapsed == motion.duration_ms
    next_reference = monotonic + 20L
  }
}
