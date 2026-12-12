///|
pub async fn Runtime::open_reference(
  library : String,
  scene : String,
) -> Runtime {
  guard library == "moonphys" else { fail("Expected MoonPhys") }
  let xml = @utf8.decode(@fs.read_file(scene).binary())
  Runtime::from_scene(xml, scene_path=scene)
}

///|
/// Identity records only inputs loaded by this runtime.
pub fn Runtime::model_identity(self : Runtime) -> Json? {
  Some(try! @json.parse(self.backend.identity))
}
