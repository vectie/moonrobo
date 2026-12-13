///|
/// Compile only the shared MLP when requested. Every timing row exercises
/// the original probe's reset, model update, optimizer and comparison.
fn precision() -> Unit {
  let provider = library("shared_smc_probe_bf16_original")
  let phase = required("MOONROBO_SHARED_MODE")
  let mode = setting("MOONROBO_SHARED_OBSERVER", "off")
  check(
    ["world", "actor"].contains(phase) &&
    ["off", "events", "ranges", "aten"].contains(mode),
    "Invalid precision trial",
  )
  let output = path_of(required("MOONROBO_SHARED_OUTPUT"))
  check(
    !output.file("result.json").z("exists").yes(),
    "A fresh output is required",
  )
  let compiled = setting("SHARED_SMC_COMPILED", "1") == "1"
  let mlp = setting("SHARED_ONLY_MLP", "0") == "1"
  check(!mlp || !compiled, "Overlapping compiler controls")
  let probe = provider.m("SharedProbe", [
    str(required("MOONROBO_SHARED_INPUT")),
    bit(compiled),
  ])
  if mlp {
    compile_mlp(provider.a("networks"))
  }
  if phase == "actor" {
    probe.run("prepare_actor", [])
  }
  let count = match setting("MOONROBO_SHARED_REPETITIONS", "13") {
    "1" => 1
    "13" => 13
    _ => 0
  }
  let replay = setting("SHARED_REPLAY_NATIVE_GRADIENTS", "0") == "1"
  check(
    count != 0 && (!replay || (phase == "world" && count == 1)),
    "Invalid trial repetitions",
  )
  let baseline = str(required("SHARED_NATIVE_BASELINE"))
  let gpu = torch("cuda")
  let mut metrics = nil()
  let rows = []
  for iteration in 0..<(if replay { 0 } else { count }) {
    probe.run("reset", [])
    gpu.run("synchronize", [])
    require_free(gpu)
    let observing = mode != "off" && iteration >= 3
    let drain = mode == "aten" &&
      iteration == 3 &&
      setting("SHARED_CAPTURE_BACKWARD_DRAIN", "0") == "1"
    let meter = provider.m(
      "Meter",
      [str(if observing { mode } else { "off" })],
      kw={ "drain_backward": bit(drain) },
    )
    let observer = if mode == "aten" && observing {
      torch("autograd")
      .a("profiler")
      .m("emit_nvtx", [], kw={ "record_shapes": bit(false) })
    } else {
      lib("contextlib", "nullcontext").call([])
    }
    let clock = lib("time", "perf_counter_ns")
    let update = probe.a(
      if phase == "world" {
        "world_update"
      } else {
        "actor_update"
      },
    )
    let capture = observing && iteration == 3
    ignore(enter(observer))
    if capture {
      gpu.a("nvtx").run("range_push", [str("shared.compute.capture")])
    }
    let start = ffi_long(clock.call([]))
    metrics = update.call([meter])
    let submitted = ffi_long(clock.call([]))
    gpu.run("synchronize", [])
    let drained = ffi_long(clock.call([]))
    if capture {
      gpu.a("nvtx").run("range_pop", [])
    }
    leave(observer)
    let ms = fn(delta : Int64) { dbl(delta.to_double() / 1.0e6) }
    rows.push(
      dict({
        "iteration": n(iteration),
        "steady": bit(iteration >= 3),
        "metrics": metrics,
        "observer_active": bit(observing),
        "host_call_ms": ms(submitted - start),
        "drain_ms": ms(drained - submitted),
        "wall_ms": ms(drained - start),
        "profile": meter.z("report"),
        "capture_backward_drained": meter.a("capture_drained"),
      }),
    )
    ignore(
      lib("builtins", "print").call(
        [str("SHARED_ROW"), n(iteration), ms(drained - start)],
        kw={ "flush": bit(true) },
      ),
    )
  }
  if replay {
    metrics = probe.m("replay_world_adam", [baseline])
  }
  let comparison = probe.m("compare", [baseline, metrics])
  let result = dict({
    "schema": str("moonrobo.shared-compute-result.v1"),
    "implementation": str("smc"),
    "phase": str(phase),
    "observer": str(mode),
    "amp": probe.a("amp"),
    "actor_chunk": probe.a("chunk"),
    "original_policy_ast": bit(probe.a("chunk").int() == 4096),
    "compiled": probe.a("compiled"),
    "compiled_mlp_only": bit(mlp),
    "rows": ls(rows),
    "numerical_comparison": comparison,
    "synthetic_controlled_inputs": bit(!probe.a("trained").yes()),
    "source_checkpoint": probe.a("fixture").m("get", [str("source_checkpoint")]),
    "host_call_includes_implicit_waits": bit(true),
    "identical_native_gradient_adam_replay": bit(replay),
    "forward_and_backward_executed": bit(!replay),
    "rotation_control": probe.a("rotation_control"),
    "layernorm_control": probe.a("layernorm_control"),
    "same_initial_state_each_repeat": bit(true),
    "includes_sampling_or_upload": bit(false),
    "allocated_peak": gpu.z("max_memory_allocated"),
    "reserved_peak": gpu.z("max_memory_reserved"),
    "cuda_free_bytes": gpu.z("mem_get_info").at(0),
  })
  write_result(output, result)
  require_free(gpu)
  check(
    comparison.k("passed").yes(),
    "Fixed cross-language numerical limits failed. Evidence retained.",
  )
}

///|
fn require_free(gpu : V) -> Unit {
  check(
    ffi_long(gpu.z("mem_get_info").at(0)) > 16L * 1024L * 1024L * 1024L,
    "CUDA memory guard",
  )
}

///|
fn compile_mlp(networks : V) -> Unit {
  networks.set("run_mlp", torch("compile").call([networks.a("run_mlp")]))
}
