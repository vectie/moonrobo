///|
/// Exercise the actual G1 scene and a synthetic stationary clip. The separate
/// comparator regressions use their original simulator and real CSV inputs.
async test "MoonPhys G1 checkpoint restores the exact next aligned transition" {
  @async.with_task_group() <| group => {
    let root = @fs.tmpdir(prefix="moonrobo-moonphys-v2-")
    group.add_defer(() => @fs.rmdir(root, recursive=true))
    let path = "ui/rabbita-cockpit/public/heldout/g1-model/scene.xml"
    let scene = if @fs.exists(path) { path } else { "../../../" + path }
    let rt = @native_physics.Runtime::open("moonphys", scene)
    let row = Array::make(36, 0.0)
    row[2] = 0.79
    row[6] = 1
    let clip : @aligned.MotionClip = {
      name: "stand",
      sha256: "fixture",
      rows: Array::make(128, row),
    }
    let motion = @aligned.MotionLibrary::new([clip], kinematics(rt))
    let env = physics_test_env("moonphys", scene, motion, count=1)
    env.reset(frames=[0])
    let actions = [Array::make(29, 0.05)]
    ignore(env.step(actions))
    let legacy = env.snapshot()
    let saved = env.write_snapshot_v2(root)
    assert_eq(saved.format, "moonrobo.aligned.moonphys-stream.v2")
    let expected = env.step(actions)
    assert_true(env.restore_v2(root, saved))
    assert_eq(Json(env.snapshot()), Json(legacy))
    assert_eq(Json(env.step(actions)), Json(expected))
  }
}
