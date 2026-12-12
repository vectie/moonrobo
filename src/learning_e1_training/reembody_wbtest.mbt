///|
test "24-axis E1 keeps waist roll and shifts both arm mappings" {
  let robot = profile(joints=24)
  assert_eq(robot.joints[13], "waist_roll_joint")
  assert_eq(robot.joints[14], "l_arm_shoulder_pitch_joint")
  assert_eq(robot.joints[19], "r_arm_shoulder_pitch_joint")
  let q = robot.default_q.copy()
  q[13] = 0.25
  let v = Array::makei(24, i => i.to_double())
  let input = robot.observation(q, v, v, [0.0, 0.0, 0.0], [0.0, 0.0, -1.0], [
    1.0, 0.0, 0.0, 1.0, 0.0, 0.0,
  ])
  assert_eq(input[13], 0.25)
  assert_eq(input[42], 13.0)
  assert_eq(input[77], 13.0)
  assert_eq(input[24:29].to_owned(), Array::make(5, 0.0))
  assert_eq(input[53:58].to_owned(), Array::make(5, 0.0))
  assert_eq(input[88:93].to_owned(), Array::make(5, 0.0))
  let masked = robot.project(Array::make(29, 1.0))
  assert_eq(masked[13], 1.0)
  assert_eq(masked[24:].to_owned(), Array::make(5, 0.0))
}
