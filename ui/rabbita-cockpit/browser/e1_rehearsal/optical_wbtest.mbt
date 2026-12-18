///|
/// Reproduce the room capture without committing images or assigning a
/// physical camera mount. This hypothetical base exists only in this test.
test "recorded room pixels and measured pose with a simulated base below the D455" {
  let root = @host.text(global_value("process"), "env.MOONROBO_E1_RGBD")
  guard root != "" else { return }
  fn load(path : String) -> V {
    call(global_value("JSON"), "parse", [v(read_rig_asset(path, "utf8"))])
  }
  let (scene, names, _) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  let lens = prop(load(root + "/depth/profile.json"), "color")
  let frame = load(root + "/media/imports/82.json")
  let stamp = @host.text(frame, "camera_us")
  let floor = load(root + "/floor-82.json")
  assert_eq(@host.text(floor, "camera_us"), stamp)
  let row = measured_row(names, prop(frame, "pose")).unwrap()[:].to_owned()
  let raw = read_rig_mesh(root + "/depth/" + stamp + ".z16")
  assert_eq(raw.length(), 640 * 480 * 2)
  let optical : TargetPlane = {
    fx: scalar(lens, "fx"),
    fy: scalar(lens, "fy"),
    cx: scalar(lens, "cx"),
    cy: scalar(lens, "cy"),
    optical_to_base: None,
    support_z_m: 0,
    depth: Some(
      Array::makei(640 * 480, i => {
        raw[2 * i].to_int() + (raw[2 * i + 1].to_int() << 8)
      }),
    ),
  }
  let n = prop(floor, "optical_up")
  let up = @geo.vec3(scalar(n, "0"), scalar(n, "1"), scalar(n, "2"))
  let forward = @geo.normalized_axis(@geo.vec3(0, 0, 1).sub(up.scale(up.z)))
  let left = up.cross(forward)
  // Assume horizontal optical heading = scene +X and zero XY offset.
  // The rehearsal's nominal root height is 0.85 m. Undo its measured
  // orientation once because Rig::shadow reapplies it when rendering.
  let inverse = @art.orientation(row[6], -row[3], -row[4], -row[5])
  for
    (name, u, y, mm) in [
      ("shelf", 37, 222, 902),
      ("chair", 382, 216, 3551),
      ("planter", 277, 204, 4621),
    ] {
    let p = optical.lift(u, y).unwrap()
    assert_true((1000.0 * p.z - mm.to_double()).abs() < 0.01)
    let delta = @geo.vec3(
      forward.dot(p),
      left.dot(p),
      up.dot(p) + scalar(floor, "height_m") - row[2],
    )
    let goal = inverse.mul_vec3(delta)
    for arm in [true, false] {
      let path = rig.shadow(row, arm, goal, -row[2]).unwrap()
      let side = if arm { "left" } else { "right" }
      println("simulated base \{name} \{side} miss \{path.miss} m")
      assert_true(path.miss > 0.002)
      assert_eq(path.sample(40).row, row)
      assert_true(
        path.target.sub(delta.add(@geo.vec3(0, 0, row[2]))).length() < 1.0e-8,
      )
    }
  }
}
