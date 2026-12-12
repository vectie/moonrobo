///|
fn packaged(file : String) -> @learning_physics.Runtime raise {
  let path = "ui/rabbita-cockpit/public/" + file
  let actual = if @io.path_exists(path) { path } else { "../../" + path }
  @learning_physics.Runtime::open("moonphys", actual)
}

///|
test "MoonPhys integrates the shipped G1 scene without an external library" {
  let sim = packaged("heldout/g1-model/scene.xml")
  assert_eq(sim.version(), "moonphys.articulation.v1")
  assert_eq(sim.dimensions(), (36, 35, 0, 29))
  assert_eq(sim.control_substeps(0.02), 4)
  assert_eq(sim.joint_names().length(), 29)
  assert_eq(sim.body_name(1), "pelvis")
  assert_eq(sim.body_joint_ids(1), [0])
  assert_eq(sim.joint_type(0), 0)
  assert_eq(sim.body_name(8), "left_ankle_roll_link")
  assert_eq(sim.joint_type(1), 3)
  assert_eq(sim.body_parent(2), 1)
  let x = sim.state()
  x[2] = 2.0
  sim.set_state(x)
  let target = Array::make(29, 0.0)
  let snapshot = sim.integration()
  sim.save()
  let y = sim.step(target, 4)
  assert_true((y[38] + 0.1962).abs() < 1.0e-10)
  assert_true((y[2] - 1.9975475).abs() < 1.0e-10)
  sim.restore()
  assert_eq(sim.integration(), snapshot)
  assert_eq(sim.step(target, 4), y)
  sim.set_integration(snapshot)
  assert_eq(sim.step(target, 4), y)
  assert_eq(sim.point_jacobian([0, 0, 2], 1)[2][2], 1)
  assert_eq(sim.observation(target).length(), 93)
  assert_eq(sim.actuator_force().length(), 29)
  assert_true(sim.qfrc_bias()[2] > 200)
  assert_true(sim.subtree_com(0)[2] > 1.5)
  assert_true(sim.body_floor_distance(8) > 1.0)
  assert_true(
    sim.physics_profile() is { "engine": "moonphys.articulation.v1", .. },
  )
  assert_true(
    sim.physics_profile() is { "mesh_colliders": 24, "packed_meshes": 24, .. },
  )
  let sibling = sim.new_instance()
  assert_eq(sibling.model_identity(), sim.model_identity())
  assert_true(sibling.state() != sim.state())
  let start = sibling.state()
  start[2] = 0.79
  start[36] = 0.2
  sibling.set_state(start)
  let rest = sibling.step(target, 80)
  assert_true((rest[2] - 0.7868799249642877).abs() < 1.0e-7)
  assert_true((rest[0] - 0.08266321333121084).abs() < 1.0e-7)
  assert_true(sibling.body_floor_distance(8).abs() < 0.001)
  let bad = sim.integration()
  bad[1] = 1
  try sim.set_integration(bad) catch {
    _ => ()
  } noraise {
    _ => fail("invalid integration marker")
  }
  assert_eq(sim.state(), y)
  let zero = sim.state()
  for i in 3..<7 {
    zero[i] = 0
  }
  try sim.set_state(zero) catch {
    _ => ()
  } noraise {
    _ => fail("zero orientation")
  }
  assert_eq(sim.state(), y)
}

///|
test "MoonPhys E1 body, site, box metadata and deterministic rollout" {
  let sim = packaged("e1/assets/scene.xml")
  assert_eq(sim.dimensions(), (30, 29, 0, 23))
  assert_eq(sim.site_name(0), "imu")
  assert_eq(sim.site_world_pos(0), [0.0, 0.0, 0.85])
  assert_eq(sim.body_box(7).1, [0.1, 0.0325, 0.013])
  let case : @learning_physics.Case = {
    id: "standing",
    family: "test",
    split: "test",
    keyframe: "default",
    motion: "stand",
    friction: 1,
  }
  let (episode, trial) = sim.rollout(case, 1, "position", 0.2, 0.02, () => 0.0)
  assert_eq(trial.steps, 10)
  assert_false(trial.failed)
  let dataset = sim.dataset([episode], "fixture", dt=0.02)
  assert_true(dataset is { "model_ref": "moonphys:fixture", .. })
  let (_, trial2) = sim.rollout(case, 1, "position", 0.2, 0.02, () => 0.0)
  assert_eq(trial.to_json(), trial2.to_json())
}

///|
test "MoonPhys denies scene plugins and unresolved includes" {
  try
    @learning_physics.Runtime::from_scene(
      "<mujoco><include file='x.xml'/></mujoco>",
    )
  catch {
    _ => ()
  } noraise {
    _ => fail("unexpected scene include")
  }
}

///|
test "inspect original Noetix assembly URDF alongside packaged E1 without inventing motor effort" {
  let file = "examples/noetix-e1/e1_asm_251028/urdf/e1_asm.urdf"
  let path = if @io.path_exists(file) { file } else { "../../" + file }
  let xml = @io.read_file_to_string(path)
  let cad = @learning_physics.Runtime::inspect_description(xml) catch {
    Invalid(message) => fail(message)
  }
  assert_eq(cad.dimensions(), (31, 30, 0, 24))
  assert_true(cad.physics_profile() is { "stepping": False, .. })
  try cad.step(Array::make(24, 0.0), 1) catch {
    _ => ()
  } noraise {
    _ => fail("inspection model stepped")
  }
  let scene = packaged("e1/assets/scene.xml")
  let x = cad.state()
  x[2] = scene.root_height()
  cad.set_state(x)
  let ids : Map[String, Int32] = Map([])
  for i in 1..<cad.body_count() {
    ids[cad.body_name(i)] = i
  }
  for i in 1..<scene.body_count() {
    let name = scene.body_name(i)
    guard ids.get(name) is Some(j) else { fail("unknown E1 body " + name) }
    let p = scene.body_world_pos(i)
    let q = cad.body_world_pos(j)
    for k in 0..<3 {
      assert_true((p[k] - q[k]).abs() < 0.005)
    }
  }
}

///|
test "a suspended E1 holds its root while joint drives remain active" {
  let file = "ui/rabbita-cockpit/public/e1/assets/scene.xml"
  let file = if @io.path_exists(file) { file } else { "../../" + file }
  let xml = @io.read_file_to_string(file)
  let suspended = xml.replace_all(
    old="</mujoco>",
    new="<equality><weld body1=\"base_link\"/></equality></mujoco>",
  )
  let rt = @learning_physics.Runtime::from_scene(suspended, scene_path=file)
  assert_true(rt.physics_profile() is { "fixed_root": True, .. })
  let initial = rt.state()
  let action = Array::make(23, 0.0)
  action[0] = 0.1
  for _ in 0..<20 {
    ignore(rt.step(action, 4))
  }
  let final_state = rt.state()
  assert_eq(initial[:7].to_owned(), final_state[:7].to_owned())
  assert_eq(final_state[30:36].to_owned(), Array::make(6, 0.0))
  assert_true((initial[7] - final_state[7]).abs() > 1.0e-5)
  let other = rt.new_instance()
  let invalid = other.state()
  invalid[2] += 0.01
  try other.set_state(invalid) catch {
    _ => ()
  } noraise {
    _ => fail("accepted a displaced weld")
  }
  for
    unsupported in [
      "body1=\"nonroot\"", "body1=\"base_link\" solref=\"0.01 1\"",
    ] {
    let bad = suspended.replace_all(old="body1=\"base_link\"", new=unsupported)
    try @learning_physics.Runtime::from_scene(bad, scene_path=file) catch {
      _ => ()
    } noraise {
      _ => fail("unsupported weld accepted")
    }
  }
}
