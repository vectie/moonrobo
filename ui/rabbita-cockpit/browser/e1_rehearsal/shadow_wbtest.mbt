///|
test "the virtual board and calibrated depth use different optical frames" {
  let board = practice_plane()
  let point = board.lift(170, 290).unwrap()
  assert_true(point.sub(@geo.vec3(0.35, 0.2093, 0.0793)).length() < 1.0e-9)
  assert_true(board.lift(-1, 0) is None)
  assert_true(board.lift(640, 0) is None)
  assert_true(board.lift(0, 480) is None)
  let depth = Array::make(640 * 480, 0)
  depth[290 * 640 + 170] = 500
  let input : RegisteredDepth = {
    camera_us: "90210",
    pose_us: "90210",
    stationary: true,
    fx: 250,
    fy: 500,
    cx: 120,
    cy: 270,
    origin_m: [0.1, 0.2, 0.3],
    optical_to_base_xyzw: [0, 0, 1, 0],
    support_z_m: 0,
    aligned_mm: depth,
  }
  let image = registered_plane(input, "90210").unwrap()
  assert_true(
    image.lift(170, 290).unwrap().sub(@geo.vec3(0, 0.18, 0.8)).length() < 1.0e-9,
  )
  assert_true(image.lift(171, 290) is None)
  assert_true(registered_plane(input, "90211") is None)
  assert_true(registered_plane({ ..input, pose_us: "90100", }, "90210") is None)
  assert_true(
    registered_plane({ ..input, stationary: false, }, "90210") is None,
  )
  assert_true(
    registered_plane({ ..input, aligned_mm: [500], }, "90210") is None,
  )
  assert_true(registered_plane({ ..input, fx: 0, }, "90210") is None)
  assert_true(
    registered_plane({ ..input, optical_to_base_xyzw: [0, 0, 0, 0], }, "90210")
    is None,
  )
}

///|
test "both arms return to the exact measured row with all other joints fixed" {
  let (scene, names, row) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  let original = row.copy()
  for (left, u) in [(true, 170), (false, 469)] {
    let plane = practice_plane()
    let point = plane.lift(u, 290).unwrap()
    let path = rig.shadow(row, left, point, plane.support_z_m).unwrap()
    assert_true(path.miss < 0.002)
    assert_true(path.clearance > 0)
    assert_eq(path.sample(0).row, original)
    assert_eq(path.sample(40).row, original)
    assert_true(path.sample(20).point.sub(path.target).length() < 0.002)
    assert_true(
      (path.sample(15).point.sub(path.target).length() - 0.05).abs() < 0.003,
    )
    let prefix = if left { "l_arm_" } else { "r_arm_" }
    for step in 0..<21 {
      let pose = path.sample(step).row
      assert_eq(pose, path.sample(40 - step).row)
      assert_eq(pose[:7].to_owned(), original[:7].to_owned())
      for i, name in names {
        if name.has_prefix(prefix) {
          let (lo, hi) = rig.limits(name).unwrap()
          assert_true(lo <= pose[7 + i] && pose[7 + i] <= hi)
        } else {
          assert_eq(pose[7 + i], original[7 + i])
        }
      }
    }
    let raised = rig.shadow(row, left, point, 0.2).unwrap()
    assert_true(raised.clearance < 0)
    assert_true((path.clearance - raised.clearance - 0.55).abs() < 1.0e-9)
  }
  assert_eq(row, original)
}

///|
test "the measured base rotation is applied once and distant points retain a miss" {
  let (scene, names, row) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  let goal = @geo.vec3(0.35, 0.21, 0.08)
  let path = rig.shadow(row, true, goal, -0.35).unwrap()
  row[0] = 1.0
  row[5] = 1
  row[6] = 0
  let rotated = rig.shadow(row, true, goal, -0.35).unwrap()
  assert_true(
    rotated.target.sub(@geo.vec3(0.65, -0.21, 0.93)).length() < 1.0e-9,
  )
  assert_true((path.miss - rotated.miss).abs() < 1.0e-8)
  let far = rig.shadow(row, true, @geo.vec3(4, 0, 0), -0.35).unwrap()
  assert_true(far.miss > 3)
}
