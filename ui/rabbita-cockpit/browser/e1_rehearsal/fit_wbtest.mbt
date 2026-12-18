///|
test "one-click reach from edited frames reduces both arm errors and preserves the other joints" {
  let (scene, names, row) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  let original = row.copy()
  let edits = {
    "waist_yaw_joint": 0.25,
    "l_arm_elbow_pitch_joint": -0.25,
    "r_arm_elbow_pitch_joint": -0.35,
  }
  let before = edits.copy()
  for left in [true, false] {
    let arm = if left { "l_arm_" } else { "r_arm_" }
    let goal = edits.copy()
    goal[arm + "shoulder_pitch_joint"] = -0.5
    goal[arm + "elbow_pitch_joint"] = -1.0
    let target = rig.preview(row, goal, left).unwrap().point
    let start = rig.preview(row, edits, left).unwrap()
    let fitted = rig.fit(row, edits, left, target)
    let finish = rig.preview(row, fitted, left).unwrap()
    assert_true(start.point.sub(target).length() > 0.1)
    assert_true(finish.point.sub(target).length() < 0.002)
    for i, name in names {
      if !name.has_prefix(arm) {
        assert_eq(finish.row[7 + i], start.row[7 + i])
      }
    }
    assert_eq(rig.fit(row, edits, left, start.point), edits)
    assert_eq(edits, before)
    assert_eq(row, original)
  }
}

///|
test "an unreachable goal returns a bounded improving pose with a visible residual" {
  let (scene, names, row) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  let target = @geo.vec3(4, 0, 2)
  for left in [true, false] {
    let original = rig.preview(row, {}, left).unwrap().point
    let fitted = rig.fit(row, {}, left, target)
    let after = rig.preview(row, fitted, left).unwrap().point
    let residual = after.sub(target).length()
    assert_true(residual < original.sub(target).length())
    assert_true(residual > 2.0)
    for name, angle in fitted {
      let (lo, hi) = rig.limits(name).unwrap()
      assert_true(angle >= lo && angle <= hi)
    }
    let again = rig.fit(row, fitted, left, target)
    let next = rig.preview(row, again, left).unwrap().point
    assert_true(next.sub(target).length() <= residual)
  }
}

///|
test "fitting a mark from the bundled lift reduces the miss after seeking" {
  let (scene, names, _) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  let bytes = read_rig_mesh("public/e1/assets/panel-7000/7k-lift.f32")
  fn frame(index : Int32) -> Array[Double] {
    Array::makei(30, col => {
      Float::reinterpret_from_uint(
        bytes.unsafe_read_uint32_le((index * 30 + col) * 4),
      ).to_double()
    })
  }
  for (left, peak) in [(true, 433), (false, 476)] {
    let mark = rig.preview(frame(peak), {}, left).unwrap().point
    let row = frame(peak - 10)
    let before = rig.preview(row, {}, left).unwrap().point
    let fitted = rig.fit(row, {}, left, mark)
    let after = rig.preview(row, fitted, left).unwrap().point
    assert_true(after.sub(mark).length() < before.sub(mark).length())
  }
}
