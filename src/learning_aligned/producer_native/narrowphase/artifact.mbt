///|
/// Explicit native compilation of the finite primitive subset. This neither
/// initializes models nor executes contacts; original source files are passive
/// identity inputs and are retained as nonexecuting evidence snapshots.
pub async fn compile_specialization(config : CompileConfig) -> Json {
  let lowered = lower(config.request)
  guard !config.output.is_empty() && !@fs.exists(config.output) else {
    raise Unsupported::Invalid("fresh output directory required")
  }
  let kind = match config.kind {
    "ptx" => @compiler.ImageKind::Ptx
    "cubin" => @compiler.ImageKind::Cubin
    _ => raise Unsupported::Invalid("kind must be ptx or cubin")
  }
  let options = compile_options(config.options, config.kind)
  let root = @fs.realpath(config.mujoco_warp_root) + "/mujoco_warp/_src/"
  let native = @fs.realpath(config.warp_native)
  let nvrtc = @fs.realpath(config.nvrtc_library)
  let files = [
    "collision_primitive.py", "collision_primitive_core.py", "collision_core.py",
    "math.py", "types.py", "collision_driver.py",
  ]
  let sources : Map[String, Bytes] = Map([])
  let evidence : Array[Json] = []
  let definitions : Array[Json] = []
  for file in files {
    let bytes = @fs.read_file(root + file).binary()
    let sha = @artifacts.sha256(bytes)
    guard sha == source_sha(file) else {
      raise Unsupported::Invalid(
        "MuJoCo-Warp 3.15 narrowphase source differs: " + file,
      )
    }
    sources[file] = bytes
    evidence.push({
      "file": Json(file),
      "sha256": Json(sha),
      "snapshot": Json("upstream/" + file + ".source"),
    })
    let text = @utf8.decode(bytes)
    for name in definitions_for(file) {
      definitions.push({
        "file": Json(file),
        "function": Json(name),
        "definition_sha256": Json(
          @artifacts.sha256(@utf8.encode(definition(text, name))),
        ),
      })
    }
  }
  let paths : Array[String] = []
  header_paths(native, "", paths)
  let headers : Array[@compiler.Header] = []
  let header_bytes : Map[String, Bytes] = Map([])
  let header_inventory : Array[Json] = []
  let mut total = 0
  for name in paths {
    let bytes = @fs.read_file(native + "/" + name).binary()
    guard bytes.length() <= 33554432 && total <= 134217728 - bytes.length() else {
      raise Unsupported::Invalid("native header inventory too large")
    }
    total += bytes.length()
    headers.push({ include_name: name, source: @utf8.decode(bytes), })
    header_bytes[name] = bytes
    header_inventory.push({
      "include_name": Json(name),
      "path": Json("headers/" + name),
      "sha256": Json(@artifacts.sha256(bytes)),
    })
  }
  for
    (name, sha) in [
      (
        "builtin.h", "9a8c44dda8453dcee2308ec016a648da43bc77d41427c7694b6555a1f810d7bf",
      ),
      (
        "array.h", "f85ab644afcf70be5b9feb6097fd9ffe4dfe22d5f88948c511609dac60b2d07a",
      ),
    ] {
    guard header_bytes.get(name) is Some(bytes) &&
      @artifacts.sha256(bytes) == sha else {
      raise Unsupported::Invalid(
        "genuine Warp 1.17 ABI header differs: " + name,
      )
    }
  }
  let compiler_sha = @artifacts.sha256(@fs.read_file(nvrtc).binary())
  let compiler = @compiler.Compiler::open(nvrtc)
  let compiled = compiler.compile({
    source: lowered.source,
    program_name: "moonrobo-native-primitive-contacts.cu",
    headers,
    options,
    kind,
  })
  let image = "module." + config.kind
  let manifest : Json = {
    "format": "moonrobo-native-primitive-contact-module-v1",
    "producer": "moonbit-typed-mujoco-warp-primitive-subset",
    "mujoco_warp_version": "3.15.0",
    "warp_version": "1.17.0",
    "request": Json(config.request),
    "source": { "path": "contacts.cu", "sha256": Json(lowered.source_sha256) },
    "specialization_sha256": Json(lowered.specialization_sha256),
    "entry": Json(lowered.entry),
    "upstream_files": Json(evidence),
    "upstream_definitions": Json(definitions),
    "headers": Json(header_inventory),
    "abi_headers_attested": ["array.h", "builtin.h"],
    "other_header_bytes_observed_and_snapshotted": true,
    "external_include_bytes_attested": false,
    "compiler": {
      "path": Json(nvrtc),
      "sha256": Json(compiler_sha),
      "version": Json(compiled.version),
      "options": Json(options),
      "transitive_native_dependencies_attested": false,
    },
    "image": {
      "path": Json(image),
      "kind": Json(config.kind),
      "sha256": Json(@artifacts.sha256(compiled.image)),
    },
    "log": {
      "path": "compile.log",
      "sha256": Json(@artifacts.sha256(@utf8.encode(compiled.log))),
    },
    "constant_bindings": {
      "mjMINVAL": 1.0e-15,
      "mjMINMU": 1.0e-5,
      "CONSTRAINT": 1,
      "SENSOR": 2,
    },
    "launch_abi": "warp-1.17-64bit-launch-bounds-array-by-value",
    "launch_coord_mult": 1,
    "launch_policy": {
      "block_dim": 256,
      "forward_smem": 0,
      "backward_smem": 0,
      "grid_stride": true,
      "coord_mult": 1,
    },
    "native_contact_material_mixing": true,
    "native_contact_write": true,
    "rejected_counters": ["unsupported_pair", "invalid_candidate_or_overflow"],
    "require_rejected_counters_zero_before_publish": true,
    "require_contact_counter_within_capacity_before_publish": true,
    "mandatory_host_view_validation": "validate_bindings(request, actual_owned_buffer_views)",
    "native_descriptor_shape_gates_generated": true,
    "raw_unvalidated_descriptor_launch_supported": false,
    "unsupported_pair_fallback": false,
    "generated_adjoint": false,
    "warp_meta_generated": false,
    "mesh_gjk_epa_hfield_sdf_generated": false,
    "full_narrowphase_closure": false,
    "full_collision_closure": false,
    "full_solver_closure": false,
    "complete_timestep_generated": false,
    "runtime_equivalence_verified": false,
  }
  @fs.mkdir(config.output, recursive=true)
  let folder = config.output + "/"
  @fs.write_file(folder + "contacts.cu", lowered.source, create_mode=CreateNew)
  @fs.write_file(folder + image, compiled.image, create_mode=CreateNew)
  @fs.write_file(folder + "compile.log", compiled.log, create_mode=CreateNew)
  for name in paths {
    write_nested(folder + "headers/", name, header_bytes[name])
  }
  for file in files {
    write_nested(folder + "upstream/", file + ".source", sources[file])
  }
  @fs.write_file(
    folder + "manifest.json",
    manifest.stringify(indent=2),
    create_mode=CreateNew,
  )
  manifest
}
