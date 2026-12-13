///|
using @bridge {
  type V,
  txt,
  attr,
  assign,
  call,
  get,
  invoke,
  dependency,
  built,
  op,
  iterator,
  step,
  dict,
  fields,
  sequence,
  flag,
  same,
  obj_none,
  int,
  repr_value,
}

///|
/// The standard library parser reads compiler exports as syntax. No input
/// module is imported, compiled to bytecode, or executed.
fn parse(source : String) -> V raise {
  call(dependency("ast"), "parse", [txt(source)])
}

///|
fn unparse(node : V) -> String raise {
  repr_value(call(dependency("ast"), "unparse", [node]))
}

///|
fn kind(node : V) -> String raise {
  repr_value(attr(invoke(built("type"), [node]), "__name__"))
}

///|
fn values(obj : V) -> Array[V] raise {
  let out = []
  let iter = iterator(obj)
  while step(iter) is Some(item) {
    out.push(item)
  }
  out
}

///|
fn walk(node : V) -> Array[V] raise {
  values(call(dependency("ast"), "walk", [node]))
}

///|
fn read(path : String) -> String raise {
  repr_value(
    call(call(dependency("pathlib"), "Path", [txt(path)]), "read_text", []),
  )
}

///|
fn literal_none(node : V) -> Bool raise {
  kind(node) == "Constant" && same(attr(node, "value"), obj_none())
}

///|
fn rename_inputs(tree : V, mapping : Map[String, String]) -> Unit raise {
  for node in walk(tree) {
    if kind(node) == "Name" &&
      mapping.get(repr_value(attr(node, "id"))) is Some(id) {
      assign(node, "id", txt(id))
    }
  }
}

///|
fn expressions(source : String, aligned : Bool) -> Map[String, String] raise {
  let tree = parse(source)
  if aligned {
    rename_inputs(tree, {
      "primals_6": "primals_8",
      "primals_7": "primals_9",
      "primals_10": "primals_12",
      "primals_11": "primals_13",
      "primals_14": "primals_16",
      "primals_15": "primals_17",
      "primals_19": "primals_5",
      "primals_21": "primals_20",
    })
  }
  let result = Map([])
  for node in walk(tree) {
    let target = match kind(node) {
      "Assign" => {
        guard values(attr(node, "targets")) is [target] else { continue }
        target
      }
      "AnnAssign" => attr(node, "target")
      _ => continue
    }
    let value = attr(node, "value")
    if kind(target) == "Name" && kind(value) == "Call" {
      result[repr_value(attr(target, "id"))] = unparse(value)
    }
  }
  result
}

///|
fn compiled_fx_detail(native : String, smc : String) -> Json raise {
  let a = expressions(native, true)
  let b = expressions(smc, false)
  let mut matched = 0
  let mismatches : Array[Json] = []
  let only_native = []
  for k, v in a {
    match b.get(k) {
      None => only_native.push(k)
      Some(other) =>
        if other == v {
          matched += 1
        } else {
          mismatches.push({
            "node": Json(k),
            "native": Json(v),
            "smc": Json(other),
          })
        }
    }
  }
  let only_smc = b.keys().filter(k => !a.contains(k)).to_array()
  {
    "scope": "name-aligned raw FX expressions; not equivalence proof",
    "native_nodes": Json(a.length()),
    "smc_nodes": Json(b.length()),
    "same_expressions": Json(matched),
    "mismatches": Json(mismatches),
    "only_native": Json(only_native),
    "only_smc": Json(only_smc),
  }
}

///|
fn equations(source : String, aligned : Bool) -> Map[String, Json] raise {
  let out = Map([])
  for node in walk(parse(source)) {
    if kind(node) != "FunctionDef" ||
      repr_value(attr(node, "name")) != "forward" {
      continue
    }
    for statement in values(attr(node, "body")) {
      match kind(statement) {
        "Assign" | "AnnAssign" => {
          let value = attr(statement, "value")
          if literal_none(value) {
            continue
          }
          let target = if kind(statement) == "Assign" {
            get(attr(statement, "targets"), int(0L))
          } else {
            attr(statement, "target")
          }
          let key = repr_value(attr(target, "id"))
          if aligned {
            rename_inputs(value, {
              "primals_16": "primals_47",
              "primals_27": "primals_2",
              "primals_35": "primals_51",
              "primals_38": "primals_34",
              "primals_39": "primals_35",
              "primals_42": "primals_38",
              "primals_43": "primals_39",
              "primals_46": "primals_42",
              "primals_47": "primals_43",
              "primals_50": "primals_53",
            })
          }
          out[key] = Json(unparse(value))
        }
        "Return" => {
          let items = []
          for value in values(attr(attr(statement, "value"), "elts")) {
            if !literal_none(value) {
              items.push(unparse(value))
            }
          }
          out["RETURN"] = Json(items)
        }
        _ => fail("Unsupported FX statement: " + kind(statement))
      }
    }
    guard out.contains("RETURN") else { fail("missing FX return tuple") }
    return out
  }
  fail("missing forward function")
}

///|
fn actor_fx_diff(original : String, native : String) -> Json raise {
  let a = equations(original, true)
  let b = equations(native, false)
  let keys = a.keys().to_array() +
    b.keys().filter(k => !a.contains(k)).to_array()
  keys.sort()
  let differences : Array[Json] = []
  for key in keys {
    if a.get(key) != b.get(key) {
      differences.push({
        "node": Json(key),
        "original": a.get(key).unwrap_or(Json::null()),
        "native": b.get(key).unwrap_or(Json::null()),
      })
    }
  }
  {
    "comparison": "original post-grad FX vs retained native pre-padding backward",
    "original_nodes": Json(a.length() - 1),
    "native_nodes": Json(b.length() - 1),
    "differences": Json(differences),
  }
}
