///|
#derive(Debug, FromJson, ToJson)
pub(all) struct Config {
  source_mjcf : String
  qpos : Array[Double]
  contact_capacity : Int32
  output : String
}

///|
async fn explicit_file(path : String) -> String {
  guard !path.is_empty() && !path.contains("\u{0}") else {
    fail("explicit NUL-free collision file path required")
  }
  let path = @fs.realpath(path)
  guard @fs.kind(path) is Regular else {
    fail("native collision input must be a regular file")
  }
  path
}

///|
async fn file_sha(path : String) -> String {
  @artifacts.sha256(@fs.read_file(path).binary())
}

///|
/// Inspect world-space contacts on the supplied pose without stepping.
pub async fn run(config : Config) -> Json {
  guard !config.output.is_empty() && !@fs.exists(config.output) else {
    fail("fresh native collision output directory required")
  }
  guard config.contact_capacity >= 0 else { fail("negative contact capacity") }
  let source = explicit_file(config.source_mjcf)
  let runtime = @physics.Runtime::open_reference("moonphys", source)
  let (nq, nv, na, _) = runtime.dimensions()
  guard config.qpos.length() == nq else {
    fail("qpos length differs from MoonPhys model")
  }
  let norm = config.qpos[3:7].fold(init=0.0, (sum, v) => sum + v * v)
  guard (norm - 1.0).abs() < 1.0e-6 else {
    fail("root quaternion must have unit length")
  }
  let state = config.qpos.copy()
  state.append(Array::make(nv + na, 0.0))
  runtime.set_state(state)
  let contacts = runtime.collision_contacts()
  guard contacts.length() <= config.contact_capacity else {
    fail("contact capacity exceeded")
  }
  guard runtime.model_identity() is Some(identity) &&
    identity is { "scene_sha256": String(hash), .. } &&
    hash == file_sha(source) else {
    fail("scene changed during collision query")
  }
  let input = Json(config.qpos).stringify(indent=2)
  let output : Json = {
    "format": "moonrobo.moonphys-contacts.v1",
    "contacts": Json(
      contacts.map(c => {
        "body_a": Json(c.body_a),
        "body_b": Json(c.body_b),
        "point": Json(c.point),
        "normal_a_to_b": Json(c.normal_a_to_b),
        "distance": Json(c.distance),
      }),
    ),
  }
  let output = output.stringify(indent=2)
  let receipt : Json = {
    "format": "moonrobo.moonphys-collision-receipt.v1",
    "backend": runtime.version(),
    "inputs": {
      "source_mjcf": Json(source),
      "model_identity": identity,
      "qpos": {
        "path": "input-qpos.json",
        "sha256": Json(@artifacts.sha256(@utf8.encode(input))),
      },
    },
    "contacts": {
      "path": "contacts.json",
      "sha256": Json(@artifacts.sha256(@utf8.encode(output))),
    },
    "contact_capacity": Json(config.contact_capacity),
    "input_kind": "moonphys-mjcf",
    "model_compilation_executed": true,
    "python_initialized": false,
    "gpu_initialized": false,
    "newton_backend_replaced": false,
    "warp_capture_generated": false,
    "cross_solver_equivalence_verified": false,
    "transitive_native_dependencies_attested": false,
  }
  @fs.mkdir(config.output, recursive=true)
  let folder = config.output + "/"
  @fs.write_file(folder + "input-qpos.json", input, create_mode=CreateNew)
  @fs.write_file(folder + "contacts.json", output, create_mode=CreateNew)
  @fs.write_file(
    folder + "receipt.json",
    receipt.stringify(indent=2),
    create_mode=CreateNew,
  )
  receipt
}
