///|
let restart_host_reserve : Int64 = 16L * 1073741824L

///|
let restart_reference_file = "readbacks.f64le"

///|
#derive(ToJson, FromJson)
struct RestartReference {
  format : String
  identity : Json
  operations : Array[String]
  worlds : Array[Int32]
  widths : Array[Array[Int32]]
  checkpoint : @gpu.UnionCheckpoint
  readbacks : @checkpoint_stream.BlobDescriptor
}

///|
// Local journal data is intentionally not routed through read_json_hashed.
async fn read_restart_json(path : String, maximum : Int64) -> Json {
  let file = @fs.open(path, mode=ReadOnly)
  defer file.close()
  let size = file.size()
  guard file.kind() is Regular &&
    size > 0L &&
    size <= maximum &&
    size <= 67108864L else {
    fail("restart metadata must be a bounded regular file")
  }
  let bytes = file.read_exactly_at(size.to_int(), position=0L)
  guard file.size() == size else { fail("restart metadata changed size") }
  @json.parse(@utf8.decode(bytes))
}

///|
fn restart_execute(native : @gpu.NativeBatch, op : Operation) -> Unit raise {
  let adapter = native.adapter()
  match op.kind {
    "step" => (adapter.step_substeps)(op.targets, 4, 0.005)
    "context" => (adapter.apply_context)(op.ids, op.context, op.ground_mu)
    "reset" =>
      (adapter.write_resets)(op.ids, op.states71.map(@aligned.unflatten_state))
    "refresh" => native.refresh()
    _ => fail("unknown APIC restart operation")
  }
  (adapter.synchronize)()
}

///|
async fn restart_observe(
  native : @gpu.NativeBatch,
  tape : Tape,
) -> RestartPoint {
  require_physical_host_reserve(restart_host_reserve)
  let worlds = tape.worlds()
  let observed = if tape.num_envs == 2 {
    native.audit_readback()
  } else {
    native.audit_readback_selected(worlds)
  }
  restart_pack(observed, worlds.length())
}

///|
async fn restart_write_json(path : String, value : Json) -> Unit {
  @fs.write_file(
    path,
    @utf8.encode(value.stringify(indent=2) + "\n"),
    create_mode=CreateNew,
    sync=Full,
  )
}

///|
async fn restart_run_prefix(
  native : @gpu.NativeBatch,
  tape : Tape,
  cut : Int32,
) -> Unit {
  for op in tape.operations[:cut + 1] {
    require_physical_host_reserve(restart_host_reserve)
    restart_execute(native, op)
  }
}

///|
async fn restart_run_suffix(
  native : @gpu.NativeBatch,
  tape : Tape,
  cut : Int32,
) -> Array[RestartPoint] {
  let points = [restart_observe(native, tape)]
  for op in tape.operations[cut + 1:] {
    restart_execute(native, op)
    points.push(restart_observe(native, tape))
  }
  points
}

///|
async fn restart_capture(
  native : @gpu.NativeBatch,
  tape : Tape,
  cut : Int32,
  journal : String,
  operations : Array[String],
) -> Unit {
  @fs.mkdir(journal, permission=0o700)
  restart_run_prefix(native, tape, cut)
  let checkpoint = native.write_union_checkpoint(journal)
  let points = restart_run_suffix(native, tape, cut)
  let widths = points[0].widths
  let width = points[0].values.length()
  let state_values = widths[0].fold(init=0, (a, b) => a + b)
  guard points.all(p => p.widths == widths && p.values.length() == width) &&
    points[0].values[:state_values].to_owned() !=
    points[1].values[:state_values].to_owned() else {
    fail(
      "uninterrupted APIC reference changed layout or did not move in the next step",
    )
  }
  let readbacks = @checkpoint_stream.write_f64le(
    journal,
    restart_reference_file,
    [points.length(), width],
    (offset, len) => {
      Array::makei(len, i => {
        let j = offset.to_int() + i
        points[j / width].values[j % width]
      })
    },
    local_only=true,
  )
  let saved : RestartReference = {
    format: "moonrobo.apic-restart-reference.v1",
    identity: native.identity(),
    operations,
    worlds: tape.worlds(),
    widths,
    checkpoint,
    readbacks,
  }
  restart_write_json(journal + "/reference.json", Json(saved))
}

///|
async fn restart_compare(
  native : @gpu.NativeBatch,
  tape : Tape,
  cut : Int32,
  journal : String,
  operations : Array[String],
  restore : Bool,
) -> Array[RestartComparison] {
  let saved : RestartReference = @json.from_json(
    read_restart_json(journal + "/reference.json", 4194304L),
  )
  guard saved.format == "moonrobo.apic-restart-reference.v1" &&
    saved.identity == native.identity() &&
    saved.operations == operations &&
    saved.worlds == tape.worlds() else {
    fail(
      "restart reference does not belong to the selected APIC runtime or tape",
    )
  }
  // Establish actual readback shape from the new runtime, not the journal.
  let layout = restart_observe(native, tape)
  let width = layout.values.length()
  guard saved.widths == layout.widths else {
    fail("restart reference layout differs")
  }
  @aligned.checkpoint_blob(
    saved.readbacks,
    restart_reference_file,
    "f64le",
    [operations.length(), width],
    local_only=true,
  )
  let reference = Array::make(operations.length() * width, 0.0)
  @checkpoint_stream.read_f64le(
    journal,
    saved.readbacks,
    (offset, chunk) => {
      for i, value in chunk {
        guard finite(value) else { fail("nonfinite APIC restart reference") }
        reference[offset.to_int() + i] = value
      }
    },
    local_only=true,
  )
  if restore {
    native.restore_union_checkpoint(journal, saved.checkpoint)
  } else {
    restart_run_prefix(native, tape, cut)
  }
  let actual = restart_run_suffix(native, tape, cut)
  Array::makei(actual.length(), i => {
    restart_compare_point(
      operations[i],
      reference[i * width:(i + 1) * width],
      actual[i],
      saved.widths,
    )
  })
}

///|
async fn restart_command(args : Array[String]) -> Unit {
  let mode = args[1]
  let journal = required(args, "--journal")
  let output = required(args, "--output")
  guard !@fs.exists(output) else { fail("restart audit output must be fresh") }
  let adapter = required(args, "--adapter")
  let manifest_path = required(args, "--manifest")
  let asset_label = required(args, "--asset-sha256")
  let manifest_label = required(args, "--manifest-sha256")
  let self_collisions = requested_self_collisions(args)
  let profile = requested_capacity(args)
  let count = @string.parse_int(option(args, "--num-envs").unwrap_or("2"))
  let device_id = @string.parse_int(option(args, "--device").unwrap_or("0"))
  let seconds = @string.parse_int(
    option(args, "--timeout-seconds").unwrap_or("180"),
  )
  guard watchdog(seconds) else { fail("audit watchdog must be 5..600 seconds") }
  defer ignore(watchdog(0))
  let report : Json = try {
    require_physical_host_reserve(restart_host_reserve)
    let manifest = read_restart_json(
      manifest_path,
      audit_capacity(profile).manifest_bytes,
    )
    let plan = preflight(
      args,
      count,
      profile,
      parsed_manifest=manifest,
      physical_host_reserve=restart_host_reserve,
    )
    let tape = if count == 2 {
      default_tape()
    } else {
      selected_tape(count, capacity_profile=profile)
    }
    tape.validate(capacity_profile=profile)
    let cut = restart_cut_index(tape)
    let operations = ["checkpoint-after-" + restart_cut]
    operations.append([ for op in tape.operations[cut + 1:] => op.id ])
    // Keep the normal one-time APIC artifact admission. The restart data and
    // in-memory tape do not use any payload digest.
    let native = @gpu.load(
      adapter,
      manifest_path,
      asset_label,
      self_collisions~,
      device_id~,
      expected_manifest_sha256=manifest_label,
      capacity_profile=profile,
    )
    defer native.close()
    guard native.adapter().num_envs == count &&
      native.supports_union_checkpoint() else {
      fail(
        "APIC restart requires the selected world count and optional checkpoint ABI",
      )
    }
    let comparisons = if mode == "restart-capture" {
      restart_capture(native, tape, cut, journal, operations)
      []
    } else {
      restart_compare(
        native,
        tape,
        cut,
        journal,
        operations,
        mode == "restart-compare",
      )
    }
    {
      "format": "moonrobo.apic-restart-audit.v1",
      "success": Json(comparisons.all(c => c.differing == 0)),
      "mode": mode,
      "world_count": Json(count),
      "observed_worlds": Json(tape.worlds()),
      "budget": Json(plan),
      "operations": Json(operations),
      "comparisons": Json(comparisons),
      "training_executed": false,
    }
  } catch {
    error =>
      {
        "format": "moonrobo.apic-restart-audit.v1",
        "success": false,
        "mode": mode,
        "error": error.to_string(),
        "training_executed": false,
      }
  }
  restart_write_json(output, report)
  println(report.stringify())
  guard report is { "success": true, .. } else {
    fail("APIC continuation audit failed; see preserved report")
  }
}
