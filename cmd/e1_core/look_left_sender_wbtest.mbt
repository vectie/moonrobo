///|
test "every E1 motor uses the fifth consecutive outlying frame during the lift" {
  let target = Array::make(@pose.JOINT_COUNT, 0.0)
  let feedback = target.copy()
  feedback[8] = 0.2
  feedback[10] = -0.17261791229248047
  let streaks = FixedArray::make(@pose.JOINT_COUNT, 0)

  for _ in 0..<5 {
    assert_true(
      look_left_following(target, feedback, streaks, lift_started=false),
    )
  }
  assert_eq([streaks[8], streaks[10]], [0, 0])

  for count in 1..<=4 {
    assert_false(
      look_left_following(target, feedback, streaks, lift_started=true),
    )
    assert_eq([streaks[8], streaks[10]], [count, count])
  }
  feedback[8] = 0.0
  feedback[10] = 0.0
  assert_true(look_left_following(target, feedback, streaks, lift_started=true))
  assert_eq([streaks[8], streaks[10]], [0, 0])

  for slot in [8, 10, 22] {
    feedback[slot] = 0.2
    for _ in 0..<4 {
      assert_false(
        look_left_following(target, feedback, streaks, lift_started=true),
      )
    }
    let stopped = try {
      ignore(look_left_following(target, feedback, streaks, lift_started=true))
      false
    } catch {
      err =>
        err
        .to_string()
        .contains("E1 following error at slot \{slot} for 5 frames")
    }
    assert_true(stopped)
    feedback[slot] = 0.0
    assert_true(
      look_left_following(target, feedback, streaks, lift_started=true),
    )
  }
}
