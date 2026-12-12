///|
/// Keep historical checkpoint descriptors readable. The native model has
/// no shared library. Its training revision explicitly pins the engine.
const Moonphys_version = "moonphys.articulation.v1"

///|
fn qualified_runtime(
  validation : Json,
  library : String,
  folder : String,
) -> Bool raise {
  guard library == "moonphys" else { fail("E1 requires MoonPhys") }
  let rt = @sim.Runtime::open(library, folder + "/scene.xml")
  let identity : Json = json_field(validation, "model_identity")
  (json_field(validation, "physics_version") : String) == Moonphys_version &&
  rt.version() == Moonphys_version &&
  rt.model_identity() == Some(identity)
}

///|
fn record_physics(fields : Map[String, Json], library : String) -> Unit raise {
  guard library == "moonphys" else { fail("E1 requires MoonPhys") }
  fields["physics_version"] = Json(Moonphys_version)
  fields["mujoco_library_sha256"] = Json::null()
}

///|
async fn vendor_kinematics(library : String, file : String) -> @sim.Runtime {
  guard library == "moonphys" else { fail("E1 requires MoonPhys") }
  @sim.Runtime::inspect_description(@utf8.decode(read_bounded(file, 4194304L)))
}
