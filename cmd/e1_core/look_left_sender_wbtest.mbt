///|
test "LookAtHand stops on the fifth consecutive outlying frame from one ankle" {
  let target = Array::make(23, 0.0)
  target[10] = 0.03478893695216914
  target[21] = -0.023525054355950092
  let normal = target.copy()
  normal[10] = 0.03070237951637425
  let left_spike = normal.copy()
  left_spike[10] = -0.17261791229248047
  let right_spike = normal.copy()
  right_spike[21] -= 6.028827259228699 * @pose.RAD_PER_DEG

  let mut left = (0, 0)
  for count in 1..<=4 {
    left = ankle_roll_streak(target, left_spike, left)
    assert_eq(left, (count, 0))
  }
  assert_eq(ankle_roll_streak(target, normal, left), (0, 0))
  let right = ankle_roll_streak(target, right_spike, left)
  assert_eq(right, (0, 1))
  assert_eq(ankle_roll_streak(target, normal, right), (0, 0))

  let stopped = try {
    ignore(ankle_roll_streak(target, left_spike, left))
    false
  } catch {
    err => err.to_string().contains("E1 following error at slot 10")
  }
  assert_true(stopped)
}
