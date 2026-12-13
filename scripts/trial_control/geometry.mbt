///|
let runs = "/workspace/moonrobo/runs/"

///|
fn compilation(padding : Bool, code : V, root : V, out : V) -> V {
  let replay = library("compiler_reference_contract_f")
  let args = [
    code,
    root.file("choices.json"),
    out.file("replay-decisions.json"),
  ]
  if padding {
    let cache = code
      .a("parents")
      .at(3)
      .file(
        "inductor-cache/cache/f92a497d48fc1e801d19741fe9400d6fec3acb29f7fe6611804a20fa1dda1c24",
      )
    replay.m("reference_compilation", [cache, ..args])
  } else {
    replay.m("frozen_original_compilation", args)
  }
}

///|
fn names_before_cotangents(path : V) -> Array[String] {
  let names = inputs(path.z("read_text"))
  check(names.length() >= 6, "Missing upstream gradient arguments")
  names[:names.length() - 6].to_owned()
}

///|
fn checked_memory() -> V {
  let gpu = torch("cuda")
  gpu.run("synchronize", [])
  let free = gpu.z("mem_get_info").at(0)
  let peak = gpu.z("max_memory_reserved")
  check(
    ffi_long(free) > 16L * 1024L * 1024L * 1024L &&
    ffi_long(peak) < 32L * 1024L * 1024L * 1024L,
    "CUDA memory guard",
  )
  dict({
    "allocated_peak": gpu.z("max_memory_allocated"),
    "reserved_peak": peak,
    "free": free,
  })
}

///|
fn launched_kernels() -> V {
  let rows = []
  for
    unit in lib("torch._inductor.codecache", "PyCodeCache").a("modules").array() {
    for pair in lib("builtins", "vars").call([unit]).z("items").array() {
      let launchers = lib("builtins", "getattr").call([
        pair.at(1),
        str("launchers"),
        nil(),
      ])
      if launchers.yes() {
        let file = lib("pathlib", "Path").call([unit.a("__file__")])
        let digest = lib("hashlib", "sha256")
          .call([file.z("read_bytes")])
          .z("hexdigest")
        rows.push(
          dict({
            "module_sha256": digest,
            "kernel": pair.at(0),
            "configs": ls(launchers.array().map(x => str(x.a("config").text()))),
          }),
        )
      }
    }
  }
  ls(rows)
}

///|
fn compare_gradients(
  rows : Array[V],
  prefix : String,
  model : Pair,
  native : V,
  control : V,
) -> Unit {
  for i, index in model.meta.k("gradient_indices").array() {
    rows.push(compare(prefix + index.text(), native.at(i), control.at(i)))
  }
}

///|
/// Use the original provider's AOTI pairs, matched fixture and corrected
/// geometry context. Hold all six output cotangents fixed between routes.
fn geometry(padding : Bool) -> Unit {
  let provider = library("shared_smc_probe_bf16_original")
  let out = path_of(required("MOONROBO_SHARED_OUTPUT"))
  let cfg = library("torch._inductor.config")
  cfg.a("trace").set("enabled", bit(true))
  cfg.a("trace").set("debug_dir", str(out.file("compile-debug").text()))
  cfg.set("fx_graph_cache", bit(false))
  let root = path_of(runs + "hotspot-mlp-geometry-world-backward-export-a")
  let src = path_of(
    runs +
    "hotspot-mlp-geometry-world-boundary-capture-a/compile-debug/torchinductor/model__0_backward_7.3",
  )
  let compiler = compilation(padding, src.file("output_code.py"), root, out)
  ignore(enter(compiler))
  defer leave(compiler)
  let revised = lib("geometry_math_revision", "corrected_smc_geometry").call([
    provider.a("networks"),
    provider.a("mdp_module"),
    library("supermimic.rotations"),
  ])
  ignore(enter(revised))
  defer leave(revised)
  let probe = provider.m(
    "SharedProbe",
    [path_of(required("MOONROBO_SHARED_INPUT"))],
    kw={ "compiled": bit(true) },
  )
  torch("backends").a("cuda").a("matmul").set("allow_tf32", bit(false))
  let roll = Pair::open(root.file("rollout"))
  let err = Pair::open(root.file("error"))
  let wm = probe.a("wm")
  let batch = probe.a("world")
  let initial = [batch.k("s"), batch.k("actions"), batch.k("xi")]
  let args = initial.copy()
  args.append(wm.z("parameters").array())
  for name in ["in_norm", "out_norm"] {
    args.push(wm.a(name).a("mean"))
    args.push(wm.a(name).a("var"))
  }
  let native = roll.forward(args)
  let rows = []
  let forward = fn() { probe.m("rollout", initial) }
  let control = if padding {
    forward()
  } else {
    let (outputs, saved) = capture(forward)
    saved_rows(
      rows,
      native.get(slice(Some(6), None)).array(),
      saved,
      names_before_cotangents(src.file("fx_graph_readable.py")),
      names_before_cotangents(root.file("rollout/backward.fx.txt")),
    )
    outputs
  }
  for i, name in ["p", "r", "v", "w", "q", "qd"] {
    rows.push(compare("rollout-" + name, native.at(i), control.at(i)))
  }
  let state = tuple(
    Array::makei(6, i => native.at(i).z("detach").z("requires_grad_")),
  )
  let next = batch.k("s1")
  let mask = batch.k("mask")
  let native_error = err.forward(
    [
      ..state.array(),
      next,
      mask,
      wm.a("out_norm").a("var"),
      probe.a("ctx").k("ERR_FLOOR"),
    ],
  )
  let error = probe.m("err", [state, next, mask])
  let loss = error.at(0)
  let last = mask.get(tuple([slice(None, None), n(-1)]))
  let metric = error.at(1).z("detach").m("mul", [last]).z("sum") /
    last.z("sum").m("clamp_min", [n(1)])
  rows.push(
    compare(
      "same-state-loss-and-metric",
      native_error.at(0),
      torch("stack").call([tuple([loss, metric])]),
    ),
  )
  let upstream = torch("autograd").m("grad", [loss, state])
  let seed = torch("tensor").call([ls([dbl(1.0), dbl(0.0)])], kw={
    "device": str("cuda"),
  })
  let direct = err.backward(native_error, ls([seed]))
  compare_gradients(rows, "error-vjp-", err, direct, upstream)
  let native_grads = roll.backward(native, upstream)
  let control_grads = torch("autograd").m("grad", [
    control,
    full(wm.z("parameters")),
    upstream,
  ])
  compare_gradients(
    rows, "same-upstream-parameter-vjp-", roll, native_grads, control_grads,
  )
  let memory = checked_memory()
  let result = dict({
    "diagnostic_only": bit(true),
    "comparisons": ls(rows),
    "memory": memory,
    "launched": launched_kernels(),
    "original_smc_unchanged": bit(true),
  })
  write_result(out, result)
}
