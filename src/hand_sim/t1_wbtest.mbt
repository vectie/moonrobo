///|
fn fixture() -> T1 raise {
  T1::load(
    @fs.read_file_to_string("examples/vectie-t1/model/upper-body-r01.urdf"),
    @json.parse(@fs.read_file_to_string("examples/vectie-t1/model/pose.json")),
  )
}

///|
test "R01 two arm chains and three optical frames with independent moving wrists" {
  let rig = fixture()
  assert_eq(rig.model.link_count, 17)
  assert_eq(rig.model.joint_count, 16)
  assert_eq(rig.limits.length(), 14)
  let start = @body.Kinematics::cameras(rig, rig.start).unwrap()
  for left in [true, false] {
    guard rig.body.look_at_hand(rig, rig.start, left) is Some(path) else {
      fail("T1 failed to center left=\{left}")
    }
    let top = @body.Kinematics::cameras(rig, path.end.row).unwrap()
    let moving = if left { 1 } else { 2 }
    assert_eq(top[0].eye, start[0].eye)
    assert_eq(top[3 - moving].eye, start[3 - moving].eye)
    assert_true(top[moving].eye.sub(start[moving].eye).length() > 0.05)
    assert_eq(path.pose(rig, path.last()).unwrap().row, rig.start)
    for i, j in rig.body.joints {
      if rig.limits.get(j.name) is Some((lo, hi)) {
        assert_true(path.end.row[i] >= lo && path.end.row[i] <= hi)
      }
      if i < 14 || j.name.has_suffix("_roll") {
        assert_eq(path.end.row[i], rig.start[i])
      }
    }
  }
}
