///|
fn left_rows(q : Array[Double]) -> V raise {
  sequence(FixedArray::makei(q.length(), i => fields([("pos", real(q[i]))])))
}

///|
fn left_meta(
  ms : Int64,
  raised : Array[Double],
  feedback : Array[Double],
) -> V raise {
  fields([
    (
      "look_left",
      fields([
        ("elapsed_ms", int(ms)),
        ("lift_ms", int(13000L)),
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
  let opening = left_meta(0L, end, sample)
  validate_left_reference(opening, baseline, obj_none(), obj_none())
  let midpoint = initial.copy()
  midpoint[1] = -0.04
  midpoint[12] = 0.01
  let previous = left_meta(7980L, end, sample)
  let transfer = left_meta(8000L, end, sample)
  validate_left_reference(transfer, left_rows(midpoint), baseline, previous)
  midpoint[3] = 0.0
  let rejected = try {
    validate_left_reference(transfer, left_rows(midpoint), baseline, previous)
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}
