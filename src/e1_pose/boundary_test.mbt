///|
test "arm preparation distinguishes SDK travel, absolute reach and relative fold" {
  let q = Array::make(23, 0.0)
  q[1] = -0.08
  q[3] = 0.00019073486328125
  q[12] = 0.025
  q[14] = q[3]
  q[22] = -0.17
  assert_eq(@e1_pose.nearest_pose_rad(q)[3], q[3])
  let ready = @e1_pose.left_arm_ready_rad(q)
  for i, angle in ready {
    assert_eq(angle, if i is (1 | 3 | 12) { 0.0 } else { q[i] })
  }
  assert_eq(@e1_pose.left_arm_ready_rad(ready), ready)
  let rad = @e1_pose.RAD_PER_DEG
  q[3] = -128 * rad
  assert_eq(@e1_pose.left_arm_ready_rad(q)[3], q[3])
  assert_eq(@e1_pose.left_arm_ready_rad(q, fold_deg=5)[3], -125 * rad)
}

///|
test "nearest endpoint in either direction, inclusive bounds and exact interior" {
  let rad = @e1_pose.RAD_PER_DEG
  let limits_deg = { 1: (-5.0, 100.0) }
  for
    (before, after) in [
      (-7.0, -5.0),
      (-5.0, -5.0),
      (30.0, 30.0),
      (100.0, 100.0),
      (102.0, 100.0),
    ] {
    let measured = Array::make(@e1_pose.JOINT_COUNT, 0.0)
    measured[1] = before * rad
    measured[3] = 0.00019073123
    let bounded = @e1_pose.nearest_pose_rad(measured, limits_deg~)
    assert_eq(bounded[1], after * rad)
    assert_eq(measured[1], before * rad)
    assert_eq(bounded[3], measured[3])
    assert_eq(@e1_pose.nearest_pose_rad(bounded, limits_deg~), bounded)
  }
}

///|
test "SDK bounds change only outliers including both shoulders and a knee" {
  let measured = Array::make(@e1_pose.JOINT_COUNT, 0.0)
  measured[1] = -0.1
  measured[12] = 0.07
  measured[8] = 2.7
  measured[20] = -0.0345612
  let bounded = @e1_pose.nearest_pose_rad(measured)
  for id, angle in bounded {
    assert_eq(
      angle,
      match id {
        1 | 12 => 0.0
        8 => 135.0 * @e1_pose.RAD_PER_DEG
        _ => measured[id]
      },
    )
  }
  assert_true(@e1_pose.sdk_travel_deg(23) is None)
}

///|
test "reject a reversed interval, reserved motor or incomplete pose" {
  let measured = Array::make(@e1_pose.JOINT_COUNT, 0.0)
  assert_true(
    (Some(@e1_pose.nearest_pose_rad(measured, limits_deg={ 1: (5.0, -5.0) })) catch {
      _ => None
    })
    is None,
  )
  assert_true(
    (Some(@e1_pose.nearest_pose_rad(measured, limits_deg={ 23: (0.0, 1.0) })) catch {
      _ => None
    })
    is None,
  )
  assert_true(
    (Some(@e1_pose.nearest_pose_rad(measured[:22])) catch { _ => None }) is None,
  )
}
