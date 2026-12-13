///|
fn setting(key : String, fallback : String) -> String {
  @env.get_env_var(key).unwrap_or(fallback)
}

///|
fn required(key : String) -> String {
  let value = setting(key, "")
  check(!value.is_empty(), "Missing " + key)
  value
}

///|
fn write_result(output : V, result : V) -> Unit {
  let stream = output.file("result.json").m("open", [str("x")])
  defer stream.run("close", [])
  ignore(lib("json", "dump").call([result, stream], kw={ "indent": n(2) }))
}

///|
fn initialize() -> Unit {
  let path = setting("MOONROBO_TRIAL_LIBPYTHON", "libpython3.so")
  let program = setting("MOONROBO_TRIAL_PYTHON", "python")
  check(
    ffi_init(@utf8.encode(path + "\u0000"), @utf8.encode(program + "\u0000")),
    "Shared CPython is required for GPU comparison providers",
  )
}

///|
fn main {
  guard @env.args() is [_, mode] &&
    ["saved", "padding", "precision", "cpu-check"].contains(mode) else {
    abort("Expected saved, padding, precision or cpu-check")
  }
  initialize()
  match mode {
    "saved" => geometry(false)
    "padding" => geometry(true)
    "precision" => precision()
    _ => cpu_check()
  }
}

///|
/// Exercise the actual PyTorch hook and graph inspection without creating
/// a CUDA context, reading a checkpoint or opening a remote connection.
fn cpu_check() -> Unit {
  let a = torch("tensor").call([ls([dbl(1.0), dbl(2.0)])], kw={
    "requires_grad": bit(true),
    "device": str("cpu"),
  })
  let (output, saved) = capture(() => a.m("mul", [a]))
  check(saved.length() == 2, "Expected two captured inputs")
  let rows = []
  saved_rows(rows, [a, a], saved, ["primals_8", "primals_9"], [
    "primals_6", "primals_7",
  ])
  check(
    rows[0].k("unequal").int() == 0 && rows[1].k("violations").int() == 0,
    "Saved tensor pairing",
  )
  let diff = compare("different", a, output)
  check(
    diff.k("unequal").int() == 1 && diff.k("violations").int() == 1,
    "Numerical differences",
  )
  output.z("sum").run("backward", [])
  check(a.a("grad").z("tolist").text() == "[2.0, 4.0]", "Backward hook")
  let graph = lib("torch.fx", "symbolic_trace").call([
    lib("torch.nn", "Identity").call([]),
  ])
  check(inputs(graph.a("code")).length() == 1, "FX parameter discovery")
  let args = [a.z("detach")]
  let spec = dict({ "shape": ls([n(2)]), "stride": ls([n(2)]) })
  align_inputs(args, [spec])
  check(
    args[0].z("stride").at(0).int() == 2 && args[0].m("equal", [a]).yes(),
    "Exported input strides",
  )
  let fn_ref = lib("torch.nn.functional", "relu")
  let networks = lib("types", "SimpleNamespace").call([], kw={
    "run_mlp": fn_ref,
  })
  compile_mlp(networks)
  check(
    lib("operator", "is_not").call([networks.a("run_mlp"), fn_ref]).yes() &&
    lib("builtins", "callable").call([networks.a("run_mlp")]).yes(),
    "Precision graph compilation selection",
  )
  println(
    "CPU saved-tensor hooks, backward pass, FX names, strides, MLP selection and comparison metrics verified.",
  )
}
