///|
/// Limit metadata to the literal grammar produced by the compiler. Calls,
/// expressions and names in a signature or a size hint fail closed.
fn metadata(node : V) -> V raise {
  match kind(node) {
    "Constant" => attr(node, "value")
    "Dict" => {
      let keys = values(attr(node, "keys"))
      let vals = values(attr(node, "values"))
      let pairs = []
      for i, key in keys {
        pairs.push((metadata(key), metadata(vals[i])))
      }
      dict(pairs)
    }
    "Tuple" | "List" => {
      let items = []
      for el in values(attr(node, "elts")) {
        items.push(metadata(el))
      }
      sequence(FixedArray::from_array(items))
    }
    "UnaryOp" => {
      guard kind(attr(node, "op")) == "USub" else {
        fail("unknown metadata operator")
      }
      op("neg", [metadata(attr(node, "operand"))])
    }
    _ => fail("non-literal compiler metadata")
  }
}

///|
fn canonical(node : V) -> String raise {
  repr_value(
    call(
      dependency("json"),
      "dumps",
      [metadata(node)],
      kw=fields([("sort_keys", flag(true))]),
    ),
  )
}

///|
fn digest(data : V) -> String raise {
  repr_value(
    call(call(dependency("hashlib"), "sha256", [data]), "hexdigest", []),
  )
}

///|
fn keywords(node : V) -> Map[String, V] raise {
  let out = Map([])
  for named in values(attr(node, "keywords")) {
    out[repr_value(attr(named, "arg"))] = attr(named, "value")
  }
  out
}

///|
fn signature(meta : V) -> String raise {
  let vals = values(attr(meta, "values"))
  for i, key in values(attr(meta, "keys")) {
    if repr_value(metadata(key)) == "signature" {
      return canonical(vals[i])
    }
  }
  fail("missing kernel signature")
}

///|
fn contract(source : String) -> (String, String) raise {
  let functions = []
  for n in values(attr(parse(source), "body")) {
    if kind(n) == "FunctionDef" {
      functions.push(n)
    }
  }
  guard functions is [decl] else {
    fail("expected exactly one kernel function")
  }
  for decorator in values(attr(decl, "decorator_list")) {
    if kind(decorator) != "Call" {
      continue
    }
    let args = keywords(decorator)
    guard args.get("triton_meta") is Some(meta) &&
      args.get("size_hints") is Some(hints) else {
      fail("incomplete kernel decorator")
    }
    assign(decl, "name", txt("reference_kernel"))
    assign(decl, "decorator_list", sequence([]))
    let body = repr_value(
      call(
        dependency("ast"),
        "dump",
        [decl],
        kw=fields([("include_attributes", flag(false))]),
      ),
    )
    return (
      digest(call(txt(body + signature(meta)), "encode", [])),
      canonical(hints),
    )
  }
  fail("missing kernel decorator")
}

///|
fn sources(source : String) -> Map[String, String] raise {
  let tree = parse(source)
  let out = Map([])
  for node in walk(tree) {
    if kind(node) == "Call" &&
      unparse(attr(node, "func")) == "async_compile.triton" {
      guard values(attr(node, "args")) is [name, code, ..] else {
        fail("expected kernel name and source")
      }
      out[repr_value(metadata(name))] = repr_value(metadata(code))
    }
  }
  if !out.is_empty() {
    return out
  }
  for node in values(attr(tree, "body")) {
    if kind(node) != "FunctionDef" {
      continue
    }
    for decorator in values(attr(node, "decorator_list")) {
      if kind(decorator) == "Call" &&
        keywords(decorator).contains("triton_meta") {
        out[repr_value(attr(node, "name"))] = unparse(node)
        break
      }
    }
  }
  out
}

///|
fn actor_reward_contract_audit(runs : String) -> Json raise {
  let original = read(
    runs +
    "/hotspot-shared-original-actor-fx-b/compile-debug/torchinductor/model__2_backward_9.3/output_code.py",
  )
  let old = Map([])
  for name, code in sources(original) {
    old[name] = contract(code)
  }
  let root = runs + "/hotspot-shared-training-smc-gate-t"
  let paths = Map([])
  let dir = call(dependency("pathlib"), "Path", [txt(root + "/inductor-cache")])
  for file in values(call(dir, "rglob", [txt("*.py")])) {
    paths[digest(call(file, "read_bytes", []))] = file
  }
  guard @json.parse(
      read(runs + "/hotspot-mlp-actor-reward-reference-b/backward-choices.json"),
    )
    is { "smc_loaded_kernels": Object(choices), .. } else {
    fail("missing kernel choices")
  }
  guard @json.parse(read(root + "/result.json"))
    is { "launched": Array(launched), .. } else {
    fail("missing launch inventory")
  }
  let cache = Map([])
  let rows = []
  let matched = []
  let matched_names = Map([])
  for entry in launched {
    guard entry is { "kernel": String(name), .. } else {
      fail("missing kernel name")
    }
    guard old.get(name) is Some(previous) else { continue }
    guard entry is { "module_sha256": String(hash), "configs": actual, .. } &&
      paths.get(hash) is Some(file) &&
      choices.get(name) is Some({ "configs": prior, .. }) else {
      fail("unverified module or missing choices for " + name)
    }
    if !cache.contains(hash) {
      let raw = call(file, "read_bytes", [])
      guard digest(raw) == hash else { fail("kernel changed during audit") }
      cache[hash] = sources(repr_value(call(raw, "decode", [])))
    }
    guard cache[hash].get(name) is Some(code) else {
      fail("kernel name absent from verified module")
    }
    let current = contract(code)
    let row : Json = {
      "name": Json(name),
      "file": Json(repr_value(file)),
      "body_equal": Json(current.0 == previous.0),
      "hints_equal": Json(current.1 == previous.1),
      "old_config": prior,
      "actual_config": actual,
      "original_hints": Json(previous.1),
      "actual_hints": Json(current.1),
    }
    rows.push(row)
    if previous == current {
      matched.push(row)
      matched_names[name] = true
    }
  }
  let absent = old
    .keys()
    .filter(name => !matched_names.contains(name))
    .to_array()
  absent.sort()
  {
    "matched": Json(matched),
    "unmatched_original_names": Json(absent),
    "candidates": Json(rows),
  }
}
