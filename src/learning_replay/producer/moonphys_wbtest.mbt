///|
async test "export and capture G1 on a sealed MoonPhys model" {
  @async.with_task_group() <| group => {
    let root = @fs.tmpdir(prefix="moonrobo-view-")
    group.add_defer(() => @fs.rmdir(root, recursive=true))
    let path = "ui/rabbita-cockpit/public/heldout/g1-model/scene.xml"
    let scene = if @fs.exists(path) { path } else { "../../../" + path }
    let runtime = @physics.Runtime::open("moonphys", scene)
    let model = export_model(runtime, "moonphys", scene, root + "/assets")
    assert_true(model.id.has_prefix("moonphys-"))
    assert_eq(model.bodies.length(), runtime.body_count())
    assert_true(model.visuals.length() >= 35)
    assert_eq(@fs.readdir(root + "/assets").length(), 35)
    let frame = capture_frame(runtime, 0.0)
    assert_eq(frame.bodies.length(), model.bodies.length())
    assert_eq(frame.bodies[1].position, runtime.body_world_pos(1))
  }
}
