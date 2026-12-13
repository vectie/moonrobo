///|
/// Capture only forward-pass saves. The retained tensors remain the exact
/// objects PyTorch unpacks when evaluating the original backward graph.
fn capture(forward : () -> V) -> (V, Array[V]) {
  let saved = []
  let pack = callback(fn(args) {
    let t = args.at(0)
    saved.push(t)
    t
  })
  let unpack = callback(args => args.at(0))
  let ctx = lib("torch.autograd.graph", "saved_tensors_hooks").call([
    pack, unpack,
  ])
  ignore(enter(ctx))
  defer leave(ctx)
  let outputs = forward()
  (outputs, saved)
}

///|
fn inputs(source : V) -> Array[String] {
  let ast = library("ast")
  let tree = ast.m("parse", [source])
  for node in ast.m("walk", [tree]).array() {
    if lib("builtins", "isinstance").call([node, ast.a("FunctionDef")]).yes() &&
      node.a("name").text() == "forward" {
      return node
        .a("args")
        .a("args")
        .array()
        .map(a => a.a("arg").text())
        .filter(name => name != "self")
    }
  }
  check(false, "FX graph contains no forward entry")
  []
}

///|
fn paired_name(name : String) -> String {
  match name {
    "primals_6" => "primals_8"
    "primals_7" => "primals_9"
    "primals_10" => "primals_12"
    "primals_11" => "primals_13"
    "primals_14" => "primals_16"
    "primals_15" => "primals_17"
    "primals_19" => "primals_5"
    "primals_21" => "primals_20"
    _ => name
  }
}

///|
fn compare(name : String, left : V, right : V) -> V {
  let a = left.z("detach").z("double")
  let b = right.z("detach").z("double")
  let d = a.m("sub", [b])
  let threshold = b.z("abs").m("mul", [dbl(2.0e-4)]).m("add", [dbl(2.0e-6)])
  dict({
    "name": str(name),
    "max_abs": d.z("abs").z("max").z("item"),
    "violations": d.z("abs").m("gt", [threshold]).z("sum").z("item"),
    "relative_l2": (d.z("norm") / b.z("norm").m("clamp_min", [dbl(1.0e-30)])).z(
      "item",
    ),
    "unequal": a.m("ne", [b]).z("sum").z("item"),
  })
}

///|
fn saved_rows(
  rows : Array[V],
  native : Array[V],
  saved : Array[V],
  control_names : Array[String],
  native_names : Array[String],
) -> Unit {
  check(
    saved.length() == control_names.length() &&
    native.length() == saved.length() &&
    native_names.length() == native.length(),
    "FX saved tensor count mismatch",
  )
  let lookup : Map[String, V] = Map([])
  for i, name in control_names {
    lookup[name] = saved[i]
  }
  for i, name in native_names {
    let other = lookup.get(paired_name(name))
    guard other is Some(control) else {
      check(false, "Missing control tensor " + name)
      return
    }
    let value = native[i]
    let row = compare("saved-" + name, value, control)
    for (label, tensor) in [("native", value), ("control", control)] {
      row.put(str(label + "_stride"), full(tensor.z("stride")))
      row.put(
        str(label + "_alignment"),
        n((ffi_long(tensor.z("data_ptr")) % 256L).to_int()),
      )
    }
    rows.push(row)
  }
}
