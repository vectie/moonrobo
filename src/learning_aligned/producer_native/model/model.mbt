///|
/// Offline model inspection. A sealed descriptor references its source scene.
pub struct CompiledModel {
  descriptor : Json
  receipt : Json
}

///|
pub async fn prepare_model(source_mjcf : String) -> CompiledModel {
  let source = explicit_file(source_mjcf)
  let runtime = @physics.Runtime::open_reference("moonphys", source)
  guard runtime.model_identity() is Some(identity) &&
    identity is { "scene_sha256": String(scene_hash), .. } &&
    file_sha(source) == scene_hash else {
    fail("scene changed during preparation")
  }
  let (nq, nv, na, nu) = runtime.dimensions()
  let descriptor : Json = {
    "format": "moonrobo.moonphys-model.v1",
    "model_identity": identity,
    "physics_profile": runtime.physics_profile(),
    "dimensions": { "qpos": nq, "qvel": nv, "activations": na, "actions": nu },
    "bodies": Json(
      Array::makei(runtime.body_count(), i => runtime.body_name(i)),
    ),
    "joints": Json(runtime.joint_names()),
    "default_state": Json(runtime.state()),
    "control_bounds": Json(runtime.control_bounds()),
  }
  let receipt : Json = {
    "format": "moonrobo.moonphys-model-receipt.v1",
    "backend": runtime.version(),
    "source_mjcf": source,
    "source_mjcf_sha256": scene_hash,
    "descriptor_sha256": @artifacts.sha256(@utf8.encode(descriptor.stringify())),
    "simulation_executed": false,
    "physical_equivalence_verified": false,
  }
  { descriptor, receipt, }
}
