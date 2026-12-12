///|
async test "MoonPhys E1 admission binds the native model and never fabricates an external hash" {
  let path = "ui/rabbita-cockpit/public/e1/assets"
  let folder = if @fs.exists(path + "/scene.xml") {
    path
  } else {
    "../../" + path
  }
  let scene = folder + "/scene.xml"
  let rt = @sim.Runtime::open("moonphys", scene)
  let fields : Map[String, Json] = Map([])
  record_physics(fields, "moonphys")
  assert_eq(fields["mujoco_library_sha256"], Json::null())
  fields["model_identity"] = rt.model_identity().unwrap()
  assert_true(qualified_runtime(Json(fields), "moonphys", folder))
  fields["physics_version"] = Json("unrelated")
  assert_false(qualified_runtime(Json(fields), "moonphys", folder))
  fields["physics_version"] = Json(rt.version())
  fields["model_identity"] = Json::null()
  assert_false(qualified_runtime(Json(fields), "moonphys", folder))
  let skeleton = vendor_kinematics("moonphys", scene)
  assert_eq(skeleton.dimensions(), rt.dimensions())
  assert_true(skeleton.physics_profile() is { "stepping": False, .. })
}
