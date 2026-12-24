///|
// Source time identifies one E1 measurement. Only the ELF monotonic clock
// advances the task. A request to release is not a handback receipt.
priv struct ArmReturn {
  mut session : @body.Session?
  mut last_ns : Int64
}

///|
fn ArmReturn::new() -> ArmReturn {
  { session: None, last_ns: 0L, }
}

///|
fn ArmReturn::advance(
  self : ArmReturn,
  event : Json,
  now : Int64,
) -> Json raise {
  if event is { "kind": "prepare", .. } && self.session is None {
    return { "kind": "prepared" }
  }
  if event is { "kind": "stop", .. } {
    if self.session is Some(owner) {
      ignore(owner.stop())
    }
    return { "kind": "release", "reason": "stopped" }
  }
  let (stamp, q) = measurement(event, "arm-feedback")
  let source_ns = @string.parse_int64(stamp)
  guard now >= 0L && source_ns > self.last_ns else {
    fail("expected advancing E1 feedback")
  }
  self.last_ns = source_ns
  let owner = match self.session {
    None => {
      let session = @control.arm_return_session(
        now,
        q,
        settle_ms=500L,
        band_rad=0.0001,
      )
      self.session = Some(session)
      // At acquisition the reference is the measured vector, never a
      // projected or zeroed substitute. Report planned changes separately.
      return {
        "kind": "arm-reference",
        "phase": "hold",
        "source_ns": Json(stamp),
        "positions_rad_sdk_order": Json(q),
        "sdk_differences": angle_changes(q, @pose.nearest_pose_rad(q)),
        "zero_return": angle_changes(
          q,
          @pose.ShoulderReturn::for_left_hand(q).at_ms(@pose.SHOULDER_RETURN_MS),
        ),
      }
    }
    Some(active) => active
  }
  match owner.tick(now, q) {
    Reference(row) => {
      let phase : String = match owner.phase() {
        Hold => "hold"
        Track => "return"
        Confirm => "confirm"
        _ => fail("unexpected phase after release")
      }
      {
        "kind": "arm-reference",
        "source_ns": Json(stamp),
        "phase": Json(phase),
        "positions_rad_sdk_order": Json(row),
      }
    }
    Release(outcome) =>
      {
        "kind": "release",
        "source_ns": Json(stamp),
        "reason": match outcome {
          Completed => "confirmed"
          FeedbackLost => "feedback-lost"
          Stopped => "stopped"
        },
      }
    Finished(_) => fail("release already acknowledged")
  }
}

///|
fn run_arm_return() -> Unit raise {
  let task = ArmReturn::new()
  let buffer = FixedArray::make(16384, b'\x00')
  log_event({ "kind": "arm-ready" })
  for ;; {
    let len = read_line(buffer)
    if len == 0 {
      log_event({ "kind": "release", "reason": "feedback-lost" })
      return
    }
    guard len > 0 else { fail("incomplete E1 feedback line") }
    let event = @json.parse(@utf8.decode(Bytes::from_array(buffer[:len])))
    let response = task.advance(event, monotonic_ms())
    log_event(response)
    if response is { "kind": "release", .. } {
      return
    }
  }
}
