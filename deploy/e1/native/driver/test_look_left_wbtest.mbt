///|
fn left_rows(q : Array[Double]) -> V raise {
  sequence(FixedArray::makei(q.length(), i => fields([("pos", real(q[i]))])))
}

///|
fn hand_meta(
  ms : Int64,
  raised : Array[Double],
  feedback : Array[Double],
  right~ : Bool = false,
) -> V raise {
  fields([
    (
      if right {
        "look_right"
      } else {
        "look_left"
      },
      fields([
        ("elapsed_ms", int(ms)),
        ("lift_ms", int(if right { 3000L } else { 13000L })),
        (
          "lift_end_rad",
          sequence(FixedArray::makei(raised.length(), i => real(raised[i]))),
        ),
        (
          "feedback_rad",
          sequence(FixedArray::makei(feedback.length(), i => real(feedback[i]))),
        ),
      ]),
    ),
  ])
}

///|
test "look-left keeps an in-range elbow fixed through recovery and limits the lift to its arm" {
  @telemetry.boot()
  let initial = Array::make(24, 0.0)
  initial[1] = -0.08
  initial[3] = 0.001
  initial[12] = 0.02
  let end = initial[:23].to_owned()
  end[1] = 0.0
  end[3] = -0.8
  end[12] = 0.0
  let sample = initial[:23].to_owned()
  let baseline = left_rows(initial)
  let opening = hand_meta(0L, end, sample)
  validate_hand_reference(
    opening,
    baseline,
    obj_none(),
    obj_none(),
    right=false,
  )
  let midpoint = initial.copy()
  midpoint[1] = -0.04
  midpoint[12] = 0.01
  let previous = hand_meta(7980L, end, sample)
  let transfer = hand_meta(8000L, end, sample)
  validate_hand_reference(
    transfer,
    left_rows(midpoint),
    baseline,
    previous,
    right=false,
  )
  midpoint[3] = 0.0
  let rejected = try {
    validate_hand_reference(
      transfer,
      left_rows(midpoint),
      baseline,
      previous,
      right=false,
    )
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}

///|
test "look-right raises only the right arm and holds both measured shoulder rolls" {
  @telemetry.boot()
  let initial = Array::make(24, 0.0)
  initial[1] = -0.14
  initial[12] = 0.065
  initial[13] = 0.03
  let sample = initial[:23].to_owned()
  let end = sample.copy()
  end[11] = -0.6
  end[13] = 0.4
  end[14] = -1.5
  end[15] = -1.0
  let baseline = left_rows(initial)
  validate_hand_reference(
    hand_meta(0L, end, sample, right=true),
    baseline,
    obj_none(),
    obj_none(),
    right=true,
  )
  let midpoint = initial.mapi((i, x) => {
    if i < 23 {
      (x + end[i]) * 0.5
    } else {
      x
    }
  })
  let previous = hand_meta(10480L, end, sample, right=true)
  let row = hand_meta(10500L, end, sample, right=true)
  validate_hand_reference(
    row,
    left_rows(midpoint),
    baseline,
    previous,
    right=true,
  )
  midpoint[12] = 0.0
  let rejected = try {
    validate_hand_reference(
      row,
      left_rows(midpoint),
      baseline,
      previous,
      right=true,
    )
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}
