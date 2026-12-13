///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  make,
  lookup,
  truthy,
  string,
  obj,
  merge,
  fallback,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let mode : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
let build_root : Ref[V] = Ref(undef())

///|
let source : Ref[V] = Ref(undef())

///|
let target : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  mode.val = fallback(lookup(prop(global_value("process"), "argv"), v(2)), () => {
    v("release")
  })
  root.val = call(global_value("process"), "cwd", [])
  build_root.val = call(
    prop(prop(api_bindings, "dependency_1"), "default"),
    "join",
    [root.val, v("_build")],
  )
  source.val = call(
    prop(prop(api_bindings, "dependency_1"), "default"),
    "join",
    [build_root.val, v("js"), mode.val, v("build"), v("all_pkgs.json")],
  )
  target.val = call(
    prop(prop(api_bindings, "dependency_1"), "default"),
    "join",
    [build_root.val, v("packages.json")],
  )
  if truthy(
      v(
        !truthy(
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "existsSync",
            [source.val],
          ),
        ),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Missing Rabbita package metadata: " + string(source.val)),
      ]),
    )
  }
  call(prop(prop(api_bindings, "dependency_0"), "default"), "copyFileSync", [
    source.val,
    target.val,
  ])
  |> ignore
  obj([])
}
