///|
test "body axes bind SDK motor IDs and T1 logical slots to the same roles" {
  let e1 = @body_control.e1()
  let ids : Map[String, Int32] = @json.from_json(
    @json.parse(@fs.read_file_to_string("deploy/e1/e1-joints.json")),
  )
  assert_eq(e1.joints.length(), 23)
  for i, j in e1.joints {
    assert_eq(ids.get(j.model_name), Some(i))
    assert_eq(e1.index(j.name), Some(i))
  }
  let t1 = @body_control.t1()
  assert_eq(t1.joints.length(), 28)
  assert_eq(t1.grippers.length(), 2)
  assert_eq(t1.index("waist_yaw"), Some(6))
  assert_eq(t1.index("waist_roll"), Some(13))
  assert_eq(t1.index("left_shoulder_roll"), Some(15))
  assert_eq(t1.index("right_shoulder_roll"), Some(22))
  assert_eq(t1.index("right_wrist_yaw"), Some(27))
  assert_eq(e1.index("right_wrist_yaw"), None)
  for j in e1.joints {
    assert_true(t1.index(j.name) is Some(_))
  }
}

///|
test "optical axes are right handed and project in meters at the specified FOV" {
  let root = @geo.transform3(@geo.identity_basis3(), @geo.vec3(0, 0, 0))
  let t1 = @body_control.t1()
  assert_eq(t1.cameras.length(), 3)
  let front = t1.cameras[0].at(root)
  assert_eq(front.eye, @geo.vec3(0.0615, 0, 0.048))
  assert_eq(front.fov_deg().0.round(), 80.0)
  assert_eq(front.fov_deg().1.round(), 64.0)
  for mount in [..t1.cameras, @body_control.e1_front()] {
    let c = mount.at(root)
    assert_true(c.right.cross(c.down).sub(c.forward).length() < 1.0e-12)
    let center = c.eye.add(c.forward)
    guard c.pixel(center) is Some((u, v)) else { fail("center missing") }
    assert_true((u - c.cx).abs() < 1.0e-9 && (v - c.cy).abs() < 1.0e-9)
    assert_true(c.in_frame(center))
    assert_true(!c.in_frame(center.add(c.right)))
    assert_true(!c.in_frame(c.eye.sub(c.forward)))
  }
}
