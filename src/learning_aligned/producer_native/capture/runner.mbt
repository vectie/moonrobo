///|
priv struct Recorded {
  operations : UInt32
  results : Map[String, Bytes]
}

///|
/// This synchronous scope owns all native resources. No filesystem coroutine
/// can yield between opening the thread-bound writer and closing its handles.
fn record(
  config : CaptureConfig,
  prepared : Prepared,
  output : String,
) -> Recorded raise {
  let context = @dispatch.Context::create(
    prepared.dispatch_plugin,
    prepared.warp_library,
    config.device_ordinal,
  )
  defer context.close()
  guard context.architecture() == config.architecture else {
    fail(
      "kernel capture: actual CUDA architecture differs from explicit compiled target",
    )
  }
  let owned : Array[@dispatch.Buffer] = []
  defer (for buffer in owned {
    buffer.close()
  })
  let buffers : Map[String, @dispatch.Buffer] = Map([])
  for source in prepared.buffers {
    let buffer = context.allocate(source.bytes.length().to_uint64())
    owned.push(buffer)
    buffer.write(source.bytes)
    buffers[source.input.name] = buffer
  }
  let module_hash = prepared.specialization.specialization_sha256
  let kernel = context.load_kernel(
    output + "/kernel_modules/module." + prepared.image_kind,
    "moonrobo_concrete_" + module_hash,
    module_hash,
    prepared.entry.key,
    prepared.entry.forward,
    kernel_dim=prepared.entry.launch_shape.length(),
    block_dim=256,
  )
  defer kernel.close()
  let arguments : Array[@dispatch.Argument] = prepared.arguments.map(fn(
    argument,
  ) {
    match argument {
      Array(array, width) =>
        @dispatch.Argument::array(
          buffers[array.buffer],
          array.shape,
          array.byte_strides,
          width.reinterpret_as_uint(),
          offset=array.offset_bytes,
        )
      Integer(value) => @dispatch.Argument::int32(value)
      Boolean(value) => @dispatch.Argument::boolean(value)
    }
  })
  let writer = @warp.Writer::create(
    prepared.writer_plugin,
    prepared.warp_library,
    context=context.pointer(),
    stream=context.stream(),
    arch=config.architecture,
  )
  defer (writer.close() catch { _ => () })
  guard writer.version() == "1.17.0" else {
    fail("kernel capture: actual Warp version differs from pinned ABI")
  }
  // APIC recording executes the CUDA launch. Snapshot *before* begin so replay
  // starts from the exact original inputs instead of applying an update twice.
  for source in prepared.buffers {
    let buffer = buffers[source.input.name]
    let pointer = buffer.pointer()
    let bytes = buffer.size()
    let region = writer.register_region(pointer, bytes, element_size=1U)
    writer.snapshot_region(region, pointer, bytes, element_size=1U)
    writer.register_binding(source.input.name, region)
  }
  writer.begin()
  {
    errdefer (writer.end() catch { _ => () })
    kernel.launch(
      prepared.entry.launch_shape,
      arguments,
      capture_state=writer.state_pointer(),
    )
  }
  writer.end()
  let operations = writer.operation_count()
  guard operations > 0U else {
    fail("kernel capture: actual APIC recording contains no operations")
  }
  context.synchronize()
  writer.save(output + "/kernel.wrp")
  let results : Map[String, Bytes] = Map([])
  for source in prepared.buffers {
    results[source.input.name] = buffers[source.input.name].read(
      source.bytes.length(),
    )
  }
  { operations, results, }
}

///|
/// Explicitly execute and serialize one real ported concrete kernel. This
/// command neither compiles code nor creates a complete G1 physics bundle.
pub async fn capture(config : CaptureConfig) -> Json {
  let prepared = prepare(config)
  @fs.mkdir(config.output, recursive=true)
  let output = @fs.realpath(config.output)
  @fs.mkdir(output + "/kernel_modules")
  @fs.write_file(
    output + "/kernel_modules/module." + prepared.image_kind,
    prepared.image,
    create_mode=CreateNew,
  )
  @fs.write_file(
    output + "/kernels.cu",
    prepared.specialization.source,
    create_mode=CreateNew,
  )
  @fs.write_file(
    output + "/compiled-manifest.json",
    prepared.manifest_bytes,
    create_mode=CreateNew,
  )
  @fs.write_file(output + "/NOTICE", prepared.notice, create_mode=CreateNew)
  @fs.write_file(
    output + "/request.json",
    Json(config).stringify(indent=2),
    create_mode=CreateNew,
  )
  @fs.mkdir(output + "/inputs")
  @fs.mkdir(output + "/observed")
  let inputs : Array[Json] = []
  // File names use stable sequence numbers, never untrusted buffer names.
  for index, source in prepared.buffers {
    let path = "inputs/" + index.to_string() + ".bin"
    @fs.write_file(output + "/" + path, source.bytes, create_mode=CreateNew)
    inputs.push({
      "name": Json(source.input.name),
      "path": Json(path),
      "scalar_type": Json(source.input.scalar_type),
      "bytes": Json(source.bytes.length()),
      "sha256": Json(source.input.sha256),
    })
  }
  let plugin_identities : Array[Json] = []
  for
    (role, path) in [
      ("dispatch", prepared.dispatch_plugin),
      ("writer", prepared.writer_plugin),
      ("warp", prepared.warp_library),
    ] {
    plugin_identities.push({
      "role": Json(role),
      "path": Json(path),
      "sha256": Json(@artifacts.sha256(@fs.read_file(path).binary())),
    })
  }
  let recorded = record(config, prepared, output)
  let observed : Array[Json] = []
  for index, source in prepared.buffers {
    let path = "observed/" + index.to_string() + ".bin"
    let bytes = recorded.results[source.input.name]
    @fs.write_file(output + "/" + path, bytes, create_mode=CreateNew)
    observed.push({
      "name": Json(source.input.name),
      "path": Json(path),
      "bytes": Json(bytes.length()),
      "sha256": Json(@artifacts.sha256(bytes)),
    })
  }
  let graph = @fs.read_file(output + "/kernel.wrp").binary()
  let receipt : Json = {
    "format": "moonrobo-concrete-kernel-apic-capture-v1",
    "producer": "moonbit-native-concrete-kernel-capture",
    "kernel_key": Json(prepared.entry.key),
    "entry": Json(prepared.entry),
    "specialization_sha256": Json(prepared.specialization.specialization_sha256),
    "source_sha256": Json(prepared.specialization.source_sha256),
    "compiled_manifest_sha256": Json(config.compiled_manifest_sha256),
    "notice_sha256": Json(@artifacts.sha256(prepared.notice)),
    "image": {
      "path": Json("kernel_modules/module." + prepared.image_kind),
      "sha256": Json(prepared.image_sha256),
    },
    "graph": {
      "path": "kernel.wrp",
      "sha256": Json(@artifacts.sha256(graph)),
      "operations": Json(recorded.operations),
    },
    "libraries": Json(plugin_identities),
    "initial_buffers": Json(inputs),
    "observed_after_capture": Json(observed),
    "arguments": Json(config.arguments),
    "snapshot_timing": "actual-owned-initial-bytes-before-first-launch",
    "cuda_device_ordinal": Json(config.device_ordinal),
    "cuda_architecture": Json(config.architecture),
    "warp_version": "1.17.0",
    "apic_capture_recorded": true,
    "capture_executes_kernel": true,
    "kernel_replayed_after_capture": false,
    "warp_meta_generated": false,
    "full_aligned_bundle": false,
    "full_g1_solver_closure": false,
    "runtime_equivalence_verified": false,
    "runtime_replay_validated": false,
    "compiler_invoked": false,
    "python_interpreter_initialized": false,
    "physics_solver_initialized": false,
    "transitive_native_dependencies_attested": false,
  }
  @fs.write_file(
    output + "/manifest.json",
    receipt.stringify(indent=2),
    create_mode=CreateNew,
  )
  receipt
}
