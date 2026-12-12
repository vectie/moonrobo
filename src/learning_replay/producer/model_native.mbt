///|
pub async fn export_model(
  runtime : @physics.Runtime,
  library : String,
  scene : String,
  asset_directory : String,
) -> @replay.Model {
  guard library == "moonphys" else { fail("Replay requires a MoonPhys scene") }
  export_moonphys(runtime, scene, asset_directory)
}

///|
/// Capture a full world-space frame after the caller has advanced or restored
/// its runtime. This function itself does not step, reset, or alter MoonPhys.
pub fn capture_frame(
  runtime : @physics.Runtime,
  time_s : Double,
) -> @replay.PoseFrame raise {
  let bodies : Array[@replay.BodyPose] = []
  for i in 0..<runtime.body_count() {
    bodies.push({
      body_id: i.to_string(),
      position: runtime.body_world_pos(i),
      quaternion_wxyz: runtime.body_world_quat(i),
    })
  }
  { time_s, bodies, }
}
