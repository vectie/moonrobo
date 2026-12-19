///|
#module("node:fs")
extern "js" fn read_rig_asset(path : String, encoding : String) -> String = "readFileSync"

///|
#module("node:fs")
extern "js" fn read_rig_mesh(path : String) -> Bytes = "readFileSync"

///|
fn rig_fixture() -> (String, Array[String], Array[Double]) {
  let root = "public/e1/assets/"
  let manifest = @host.call(@host.global_value("JSON"), "parse", [
    @host.v(read_rig_asset(root + "manifest.json", "utf8")),
  ])
  let robot = @host.prop(manifest, "robot")
  let names = @host.entries(@host.prop(robot, "joints"))
  let row = [0.0, 0, 0.85, 0, 0, 0, 1]
  for x in @host.entries(@host.prop(robot, "default_q")) {
    row.push(@host.number(x))
  }
  (
    read_rig_asset(root + "scene.xml", "utf8"),
    Array::makei(names.length(), i => @host.string(names[i])),
    row,
  )
}

///|
test "copying signed roll into a whole-body preview preserves the reading exactly" {
  let (scene, names, row) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  let left = "l_arm_shoulder_roll_joint"
  let right = "r_arm_shoulder_roll_joint"
  let l = 7 + names.search(left).unwrap()
  let r = 7 + names.search(right).unwrap()
  // Both suspended elbow runs on November 19, followed by the current pose.
  for
    (a, b) in [
      (-0.07877445220947266, 0.10242652893066406),
      (-0.10242652893066406, 0.12340736389160156),
      (-0.08182621002197266, 0.058556556701660156),
    ] {
    row[l] = a
    row[r] = b
    let edits = Map([(left, a), (right, b)])
    assert_eq(rig.preview(row, edits, true).unwrap().row, row)
    edits[left] = -2.0
    let changed = rig.preview(row, edits, true).unwrap().row
    assert_eq(changed[l], rig.limits(left).unwrap().0)
    assert_eq(changed[r], b)
  }
}

///|
test "rehearsal reads E1 hinge limits and edits only the selected upper-body joints" {
  let (scene, names, row) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  assert_eq(names.filter(name => rig.limits(name) is Some(_)).length(), 11)
  assert_eq(rig.limits("l_arm_elbow_pitch_joint"), Some((-2.44, 0)))
  assert_eq(rig.limits("waist_yaw_joint"), Some((-1.57, 1.57)))
  assert_true(rig.limits("r_leg_knee_joint") is None)
  let original = row.copy()
  let result = rig
    .preview(
      row,
      {
        "l_arm_elbow_pitch_joint": -3,
        "r_arm_elbow_pitch_joint": 0.3,
        "waist_yaw_joint": 2,
      },
      true,
    )
    .unwrap()
  assert_eq(row, original)
  let expected = original.copy()
  expected[7 + names.search("l_arm_elbow_pitch_joint").unwrap()] = -2.44
  expected[7 + names.search("r_arm_elbow_pitch_joint").unwrap()] = 0
  expected[7 + names.search("waist_yaw_joint").unwrap()] = 1.57
  assert_eq(result.row, expected)
  assert_true(rig.preview(row, { "r_leg_knee_joint": 0.4 }, false) is None)
}

///|
test "E1 forearm proxy follows one elbow and rotates with the replay XYZW root" {
  let (scene, names, row) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  let edit = { "l_arm_elbow_pitch_joint": -@math.PI / 2 }
  let left = rig.preview(row, {}, true).unwrap().point
  let right = rig.preview(row, {}, false).unwrap().point
  let bent = rig.preview(row, edit, true).unwrap().point
  assert_true(left.y > 0 && right.y < 0)
  assert_true(bent.x > left.x + 0.3)
  assert_eq(rig.preview(row, edit, false).unwrap().point, right)
  // A half-turn about world Z with a translated root.
  row[0] = 0.75
  row[5] = 1
  row[6] = 0
  let turned = rig.preview(row, edit, true).unwrap().point
  let expected = @geo.vec3(0.75 - bent.x, -bent.y, bent.z)
  assert_true(turned.sub(expected).length() < 1.0e-9)
}

///|
test "reach proxies track the distal mesh vertices of both shipped forearms" {
  let (xml, names, row) = rig_fixture()
  let rig = load_rig(xml, names).unwrap()
  let scene = @tree.load(xml)
  let q = scene.initial.q.copy()
  for i in 7..<row.length() {
    q[i] = row[i]
  }
  let motion = scene.tree.forward({ q, v: scene.initial.v, })
  for side in ["l", "r"] {
    let link = side + "_arm_elbow_yaw_link"
    let name = link + ".STL"
    let file = "public/e1/assets/meshes/" + name + ".mesh"
    let (vertices, _) = @tree.triangles(read_rig_mesh(file), true)
    let z = vertices.fold(init=0.0, (a, p) => a.min(p.z))
    // Include the second 2 mm grid plane despite float32 rounding.
    let distal = vertices.filter(p => p.z <= z + 0.002001)
    let center = distal
      .fold(init=@geo.vec3(0, 0, 0), (a, p) => a.add(p))
      .scale(1.0 / distal.length().to_double())
    guard scene.collision_meshes.filter(v => v.mesh == name) is [mesh] else {
      fail("expected a single E1 forearm mesh")
    }
    assert_eq(scene.bodies[mesh.body], link)
    let tip = motion.frames[mesh.body].pose
      .compose(mesh.placement)
      .transform_point(center)
    let reach = rig.preview(row, {}, side == "l").unwrap().point
    assert_true(reach.sub(tip).length() < 0.001)
  }
}

///|
test "rehearsal follows named recording columns and rejects mismatched profiles" {
  let (scene, names, row) = rig_fixture()
  let edit = { "r_arm_shoulder_pitch_joint": -0.6 }
  let expected = load_rig(scene, names)
    .unwrap()
    .preview(row, edit, false)
    .unwrap()
  names.rev_in_place()
  let reversed = row[7:].to_owned()
  reversed.rev_in_place()
  let other = row[:7].to_owned()
  other.append(reversed)
  let rig = load_rig(scene, names).unwrap()
  let got = rig.preview(other, edit, false).unwrap()
  assert_eq(expected.point, got.point)
  assert_eq(
    got.row[7 + names.search("r_arm_shoulder_pitch_joint").unwrap()],
    -0.6,
  )
  assert_true(rig.preview(reversed, edit, false) is None)
  names[0] = names[1]
  assert_true(load_rig(scene, names) is None)
}
