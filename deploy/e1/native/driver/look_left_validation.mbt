///|
#derive(FromJson)
priv struct HandReference {
  elapsed_ms : Int32
  lift_ms : Int32
  lift_end_rad : Array[Double]
  feedback_rad : Array[Double]
}

///|
#derive(FromJson)
priv struct HandMotor {
  pos : Double
}

///|
fn hand_reference(row : V, right~ : Bool) -> HandReference raise {
  let field = if right { "look_right" } else { "look_left" }
  @json.from_json(
    @json.parse(
      @bridge.repr_value(
        call(dependency("json"), "dumps", [get(row, txt(field))]),
      ),
    ),
  )
}

///|
fn hand_motor_positions(motors : V) -> Array[HandMotor] raise {
  @json.from_json(
    @json.parse(@bridge.repr_value(call(dependency("json"), "dumps", [motors]))),
  )
}

///|
// Reconstruct the reference from the measured opening and lift endpoint.
// The right-hand stage keeps the opening for all axes outside its lift.
fn validate_hand_reference(
  row : V,
  motors : V,
  baseline : V,
  previous : V,
  right~ : Bool,
) -> Unit raise {
  let reference = hand_reference(row, right~)
  let first = !truth(previous)
  let opening = hand_motor_positions(if first { motors } else { baseline })
  let target = hand_motor_positions(motors)
  let elapsed = reference.elapsed_ms
  let lift_ms = reference.lift_ms
  guard target.length() == 24 &&
    target[23].pos == 0.0 &&
    reference.lift_end_rad.length() == 23 &&
    reference.feedback_rad.length() == 23 &&
    reference.feedback_rad.all(x => x.is_finite()) &&
    elapsed >= 0 &&
    (lift_ms == 3000 || (!right && lift_ms == 13000)) &&
    elapsed <= lift_ms + 15000 else {
    fail("invalid LookAtHand reference")
  }
  if first {
    guard elapsed == 0 else {
      fail("LookAtHand must start with the measured hold")
    }
  } else {
    let last = hand_reference(previous, right~)
    guard elapsed > last.elapsed_ms &&
      elapsed - last.elapsed_ms <= 40 &&
      lift_ms == last.lift_ms &&
      reference.lift_end_rad == last.lift_end_rad else {
      fail("LookAtHand timeline or lift endpoint changed")
    }
  }
  let rad = 0.017453292519943295
  let recovery = (elapsed - 3000).to_double() / 10000.0
  let lift = (elapsed - lift_ms).to_double() / 15000.0
  let mut needs_recovery = false
  for slot, (low_deg, high_deg) in supported_sdk_travel() {
    let lo = low_deg * rad
    let hi = high_deg * rad
    let start = opening[slot].pos
    let ready = if right { start } else { start.clamp(min=lo, max=hi) }
    let raised = reference.lift_end_rad[slot]
    let lift_axis = if right {
      slot is (11 | 13 | 14 | 15)
    } else {
      slot is (0 | 2 | 3 | 4)
    }
    guard !first || start == reference.feedback_rad[slot] else {
      fail("opening target differs from E1 telemetry at slot \{slot}")
    }
    guard (lift_axis || raised == ready) &&
      ((right && !lift_axis) || (raised >= lo && raised <= hi)) else {
      fail("LookAtHand target outside its joint scope at slot \{slot}")
    }
    needs_recovery = needs_recovery || start != ready
    let expected = if elapsed <= 3000 {
      start
    } else if elapsed < lift_ms {
      start + (ready - start) * recovery
    } else {
      ready + lift * lift * (3.0 - 2.0 * lift) * (raised - ready)
    }
    guard (target[slot].pos - expected).abs() <= 1.0e-10 else {
      fail("LookAtHand target differs from its timeline at slot \{slot}")
    }
  }
  guard needs_recovery == (lift_ms == 13000) else {
    fail("LookAtHand recovery duration does not match the opening")
  }
}
