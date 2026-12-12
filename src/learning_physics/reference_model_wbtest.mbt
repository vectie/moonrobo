///|
test "reference models require bounded local includes" {
  try
    Runtime::from_scene("<mujoco><include file='../robot.xml'/></mujoco>")
  catch {
    Invalid(_) => ()
  } noraise {
    _ => fail("path traversal accepted")
  }
}

///|
async test "reference inputs stay bound to the loaded MoonPhys runtime" {
  let library = "moonphys"
  let path = "ui/rabbita-cockpit/public/heldout/g1-model/scene.xml"
  let scene = if @fs.exists(path) { path } else { "../../" + path }
  let loaded_model = Runtime::open_reference(library, scene)
  let ordinary = Runtime::open(library, scene)
  assert_eq(loaded_model.dimensions(), ordinary.dimensions())
  assert_eq(loaded_model.joint_names(), ordinary.joint_names())
  assert_eq(ordinary.model_identity(), loaded_model.model_identity())
  guard loaded_model.model_identity()
    is Some(
      {
        "physics_version": String(version),
        "collision_meshes": Array(files),
        "scene_sha256": String(digest),
        ..
      },
    ) else {
    fail("missing native G1 identity")
  }
  assert_eq(digest, @artifacts.sha256(@fs.read_file(scene).binary()))
  assert_eq(version, loaded_model.version())
  assert_true(files.length() > 2)
}

///|
async test "changing only an included mass changes the loaded physics and leaves an open runtime intact" {
  let library = "moonphys"
  @async.with_task_group() <| group => {
    let root = @fs.tmpdir(prefix="moonrobo-physics-")
    group.add_defer(() => @fs.rmdir(root, recursive=true))
    let scene = root + "/scene.xml"
    @fs.write_file(
      scene,
      @utf8.encode("<mujoco><include file='robot.xml'/></mujoco>"),
      create_mode=CreateNew,
    )
    let load = async fn(mass : Double) {
      let robot =
        $|<mujoco><worldbody><body><freejoint/>
        $|<geom type="sphere" size=".1" mass="\{mass}"/>
        $|<body><joint name="joint"/><geom type="sphere" size=".03"/></body>
        $|</body></worldbody><actuator><position joint="joint" kp="10"/></actuator></mujoco>
      @fs.write_file(
        root + "/robot.xml",
        @utf8.encode(robot),
        create_mode=CreateOrTruncate,
      )
      Runtime::open_reference(library, scene)
    }
    let before = load(3.813)
    let original = before.model_identity()
    let after = load(12.345)
    assert_eq(before.body_mass(1), 3.813)
    assert_eq(after.body_mass(1), 12.345)
    assert_eq(before.joint_names(), after.joint_names())
    assert_true(original is Some(_))
    assert_true(before.model_identity() == original)
    assert_true(
      after.model_identity() is Some(_) && after.model_identity() != original,
    )
  }
}
