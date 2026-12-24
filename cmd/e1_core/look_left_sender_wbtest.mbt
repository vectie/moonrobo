///|
test "LookAtHand skips an isolated ankle roll packet and stops for sustained error" {
  let target = Array::make(23, 0.0)
  target[10] = 0.03478893695216914
  target[21] = -0.023525054355950092
  let normal = target.copy()
  normal[10] = 0.03070237951637425
  let left_spike = normal.copy()
  left_spike[10] = -0.17261791229248047
  let right_spike = normal.copy()
  right_spike[21] -= 6.028827259228699 * @pose.RAD_PER_DEG

  let left = provisional_ankle_rolls(target, left_spike, [])
  assert_eq(left, [10])
  assert_eq(provisional_ankle_rolls(target, normal, left), [])
  let right = provisional_ankle_rolls(target, right_spike, left)
  assert_eq(right, [21])
  assert_eq(provisional_ankle_rolls(target, normal, right), [])

  let stopped = try {
    ignore(provisional_ankle_rolls(target, left_spike, left))
    false
  } catch {
    err => err.to_string().contains("E1 following error at slot 10")
  }
  assert_true(stopped)
}
