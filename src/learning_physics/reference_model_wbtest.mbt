///|
async test "reference seal covers the included body and only its referenced meshes" {
  @async.with_task_group() <| group => {
    let root = @fs.tmpdir(prefix="moonrobo-mjcf-")
    group.add_defer(() => @fs.rmdir(root, recursive=true))
    let scene = root + "/scene.xml"
    @fs.mkdir(root + "/assets")
    @fs.write_file(
      scene,
      @utf8.encode("<mujoco><include file='robot.xml'/></mujoco>"),
      create_mode=CreateNew,
    )
    let robot =
      #|<mujoco><compiler meshdir="assets"/>
      #|<asset><mesh file="part.STL"/></asset>
      #|<worldbody><body mass="3.813"/></worldbody></mujoco>
    let load = async fn() {
      guard reference_inputs(scene) is Some((_, _, manifest)) &&
        manifest
        is {
          "body_sha256": String(body),
          "scene_sha256": String(scene_sha),
          "files": Array(items),
          ..
        } else {
        fail("missing reference identity")
      }
      assert_eq(items.length(), 3)
      (body, scene_sha)
    }
    @fs.write_file(
      root + "/robot.xml",
      @utf8.encode(robot),
      create_mode=CreateNew,
    )
    @fs.write_file(root + "/assets/part.STL", b"one", create_mode=CreateNew)
    let first = load()
    @fs.write_file(root + "/assets/unused.STL", b"two", create_mode=CreateNew)
    assert_eq(load(), first)
    @fs.write_file(
      root + "/robot.xml",
      @utf8.encode(robot.replace_all(old="3.813", new="12.345")),
      create_mode=CreateOrTruncate,
    )
    let changed = load()
    assert_not_eq(changed.0, first.0)
    assert_eq(changed.1, first.1)
    @fs.write_file(
      root + "/assets/part.STL",
      b"two",
      create_mode=CreateOrTruncate,
    )
    assert_not_eq(load().0, changed.0)
    @fs.write_file(
      scene,
      @utf8.encode("<mujoco><include file='../robot.xml'/></mujoco>"),
      create_mode=CreateOrTruncate,
    )
    assert_true(reference_inputs(scene) is None)
  }
}

///|
async test "reference inputs compile in MuJoCo and stay bound to the loaded runtime" {
  // Headerless host builds can still exercise the pure manifest checks.
  guard @env.get_env_var("MOONROBO_MUJOCO_LIBRARY") is Some(library) &&
    @env.get_env_var("MOONROBO_G1_SCENE") is Some(scene) else {
    return
  }
  let loaded_model = Runtime::open_reference(library, scene)
  let ordinary = Runtime::open(library, scene)
  assert_eq(loaded_model.dimensions(), ordinary.dimensions())
  assert_eq(loaded_model.joint_names(), ordinary.joint_names())
  assert_true(ordinary.model_identity() is None)
  guard loaded_model.model_identity()
    is Some(
      {
        "mujoco_version": String(version),
        "files": Array(files),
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
  guard @env.get_env_var("MOONROBO_MUJOCO_LIBRARY") is Some(library) else {
    return
  }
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
