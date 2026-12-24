///|
test "LookAtHand checks following during the lift and stops on the fifth outlying ankle frame" {
  let target = Array::make(23, 0.0)
  target[10] = 0.03478893695216914
  target[21] = -0.023525054355950092
  let normal = target.copy()
  normal[10] = 0.03070237951637425
  let left_spike = normal.copy()
  left_spike[10] = -0.17261791229248047
  let right_spike = normal.copy()
  right_spike[21] -= 6.028827259228699 * @pose.RAD_PER_DEG

  let recovery_feedback = left_spike.copy()
  recovery_feedback[8] = 0.2
  assert_eq(
    look_left_following(target, recovery_feedback, (0, 0), lift_started=false),
    (0, 0),
  )

  let mut left = (0, 0)
  for count in 1..<=4 {
    left = look_left_following(target, left_spike, left, lift_started=true)
    assert_eq(left, (count, 0))
  }
  assert_eq(
    look_left_following(target, normal, left, lift_started=true),
    (0, 0),
  )
  let right = look_left_following(target, right_spike, left, lift_started=true)
  assert_eq(right, (0, 1))
  assert_eq(
    look_left_following(target, normal, right, lift_started=true),
    (0, 0),
  )

  let stopped = try {
    ignore(look_left_following(target, left_spike, left, lift_started=true))
    false
  } catch {
    err => err.to_string().contains("E1 following error at slot 10")
  }
  assert_true(stopped)
  let other_joint_stopped = try {
    ignore(
      look_left_following(target, recovery_feedback, (0, 0), lift_started=true),
    )
    false
  } catch {
    err => err.to_string().contains("E1 following error at slot 8")
  }
  assert_true(other_joint_stopped)
}
