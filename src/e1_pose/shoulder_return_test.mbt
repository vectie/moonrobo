///|
test "both rolls reach zero together over 10 seconds, other 21 positions stay exact" {
  let initial = Array::makei(@e1_pose.JOINT_COUNT, i => i.to_double() * 0.00123)
  initial[1] = -0.09365177154541016
  initial[12] = 0.037194252014160156
  let path = @e1_pose.ShoulderReturn::new(initial)
  assert_eq(path.at_ms(0L), initial)
  let mut previous = initial
  for tick in 1..<=500 {
    let pose = path.at_ms(tick.to_int64() * 20L)
    for i, angle in pose {
      if i == 1 || i == 12 {
        assert_true((angle - previous[i] + initial[i] / 500.0).abs() < 1.0e-15)
      } else {
        assert_eq(angle, initial[i])
      }
    }
    previous = pose
  }
  assert_eq(previous[1], 0.0)
  assert_eq(previous[12], 0.0)
  assert_eq(path.at_ms(11000L), previous)
}

///|
test "a late tick uses absolute elapsed time and cannot move the starting pose" {
  let reading = Array::make(@e1_pose.JOINT_COUNT, 0.0)
  reading[1] = 0.25
  reading[3] = -0.123
  let path = @e1_pose.ShoulderReturn::new(reading)
  reading[1] = 0.75
  let first = path.at_ms(-1L)
  assert_eq(first[1], 0.25)
  first[3] = 1.0
  assert_eq(path.at_ms(5000L)[1], 0.125)
  let late = path.at_ms(9137L)
  assert_eq(late[1], 0.25 * 0.0863)
  assert_eq(late[3], -0.123)
  assert_eq(late[12], 0.0)
}
