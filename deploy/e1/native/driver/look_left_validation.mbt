///|
#derive(FromJson)
priv struct LeftReference {
  elapsed_ms : Int32
  lift_ms : Int32
  lift_end_rad : Array[Double]
  feedback_rad : Array[Double]
}

///|
#derive(FromJson)
priv struct LeftMotor {
  pos : Double
}

///|
fn left_reference(row : V) -> LeftReference raise {
  @json.from_json(
    @json.parse(
      @bridge.repr_value(
        call(dependency("json"), "dumps", [get(row, txt("look_left"))]),
      ),
    ),
  )
}

///|
fn left_motor_positions(motors : V) -> Array[LeftMotor] raise {
  @json.from_json(
    @json.parse(@bridge.repr_value(call(dependency("json"), "dumps", [motors]))),
  )
}

///|
// Reconstruct the two position segments independently from the opening
// and the chosen lift endpoint. An outlying opening can only stay fixed
// during hold, then travel inward to its nearest bound.
fn validate_left_reference(
  row : V,
  motors : V,
  baseline : V,
  previous : V,
) -> Unit raise {
  let reference = left_reference(row)
  let first = !truth(previous)
  let opening = left_motor_positions(if first { motors } else { baseline })
  let target = left_motor_positions(motors)
  let elapsed = reference.elapsed_ms
  let lift_ms = reference.lift_ms
  guard target.length() == 24 &&
    target[23].pos == 0.0 &&
    reference.lift_end_rad.length() == 23 &&
    reference.feedback_rad.length() == 23 &&
    reference.feedback_rad.all(x => x.is_finite()) &&
    elapsed >= 0 &&
    (lift_ms == 3000 || lift_ms == 13000) &&
    elapsed <= lift_ms + 15000 else {
    fail("invalid LookAtHand reference")
  }
  if first {
    guard elapsed == 0 else {
      fail("LookAtHand must start with the measured hold")
    }
  } else {
    let last = left_reference(previous)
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
    let ready = start.clamp(min=lo, max=hi)
    let raised = reference.lift_end_rad[slot]
    guard !first || start == reference.feedback_rad[slot] else {
      fail("opening target differs from E1 telemetry at slot \{slot}")
    }
    guard raised >= lo &&
      raised <= hi &&
      (slot is (0 | 2 | 3 | 4) || raised == ready) else {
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
