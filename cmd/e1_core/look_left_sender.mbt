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
const ANKLE_ROLL_STOP_FRAMES : Int32 = 5

///|
// During the lift, allow up to four outlying
// packets per ankle and clear that ankle's streak on recovery.
fn look_left_following(
  target : ArrayView[Double],
  measured : ArrayView[Double],
  previous : (Int32, Int32),
  lift_started~ : Bool,
) -> (Int32, Int32) raise {
  if !lift_started {
    return (0, 0)
  }
  let mut left = 0
  let mut right = 0
  for slot, angle in target {
    if (measured[slot] - angle).abs() > 5.0 * @pose.RAD_PER_DEG {
      match slot {
        10 if previous.0 + 1 < ANKLE_ROLL_STOP_FRAMES => left = previous.0 + 1
        21 if previous.1 + 1 < ANKLE_ROLL_STOP_FRAMES => right = previous.1 + 1
        _ => fail("E1 following error at slot \{slot}")
      }
    }
  }
  (left, right)
}

///|
// The coordinator forwards the independent packet capture here. Saved
// reference files do not supply the timing or feedback for a live run.
fn send_left_references(xml : String) -> Unit raise {
  let rig = @hand.SdkRig::load(xml)
  let buffer = FixedArray::make(16384, b'\x00')
  let mut task : (Int64, Int64, @body.Motion)? = None
  let mut last_source = 0L
  let mut next_reference = 0L
  let mut sequence = 0
  let mut last_target : Array[Double]? = None
  let mut pending_rolls = (0, 0)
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
    if monotonic < next_reference {
      continue
    }
    if last_target is Some(target) {
      pending_rolls = look_left_following(
        target,
        packet.q,
        pending_rolls,
        lift_started~,
      )
      if pending_rolls != (0, 0) {
        continue
      }
    }
    if end_sent {
      log_event({ "kind": "stop", "reason": "stage complete" })
      return
    }
    let (start, lift_ms, motion) = match task {
      Some(active) => active
      None => {
        let (lift, motion) = @control.nearest_left_hand(rig, packet.q[:23])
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
    log_event({
      "kind": "target",
      "stage": "look-left",
      "profile": "suspended",
      "sequence": Json(sequence),
      "action": 11,
      "axes": [0, 0],
      "receipt_ms": Json(@env.now().to_string()),
      "telemetry_receipt_ms": Json(received_ms.to_string()),
      "telemetry_source_ns": Json(packet.source_ns.to_string()),
      "look_left": {
        "elapsed_ms": Json(elapsed.to_int()),
        "lift_ms": Json(lift_ms.to_int()),
        "lift_end_rad": Json((motion.at_ms)(motion.duration_ms)),
        "feedback_rad": Json(packet.q[:23].to_owned()),
      },
      "motors": Json(motors),
    })
    sequence += 1
    lift_started = elapsed > lift_ms
    last_target = Some(target)
    end_sent = elapsed == motion.duration_ms
    next_reference = monotonic + 20L
  }
}
