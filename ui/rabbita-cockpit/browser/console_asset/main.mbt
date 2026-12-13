///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  make,
  truthy,
  same,
  combine,
  obj,
  merge,
  sequence,
  optional_method,
  optional_lookup,
  throw_value,
  wrap_exception,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let repo : Ref[V] = Ref(undef())

///|
let file_name : Ref[V] = Ref(undef())

///|
fn robot_console_asset() -> V {
  fn build() -> V {
    let directory : V = invoke(
      prop(prop(api_bindings, "dependency_1"), "mkdtempSync"),
      [
        invoke(prop(prop(api_bindings, "dependency_3"), "join"), [
          invoke(prop(prop(api_bindings, "dependency_2"), "tmpdir"), []),
          v("moonrobo-console-"),
        ]),
      ],
    )
    let output : V = invoke(prop(prop(api_bindings, "dependency_3"), "join"), [
      directory,
      file_name.val,
    ])
    let attempted = wrap_exception(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "execFileSync"), [
        v("moon"),
        sequence([
          v("run"),
          v("--target"),
          v("native"),
          v("scripts/package_robot_console_sim.mbtx"),
          v("--"),
          output,
        ]),
        obj([("cwd", repo.val), ("stdio", v("inherit"))]),
      ])
      |> ignore
      return invoke(prop(prop(api_bindings, "dependency_1"), "readFileSync"), [
        output,
        v("utf8"),
      ])
    })
    invoke(prop(prop(api_bindings, "dependency_1"), "rmSync"), [
      directory,
      obj([("recursive", v(true)), ("force", v(true))]),
    ])
    |> ignore
    match attempted {
      Ok(value) => return value
      Err(thrown) => return throw_value(thrown)
    }
  }
  return obj([
    ("name", v("moonrobo-console")),
    (
      "configureServer",
      v((server : V) => {
        let route : V = combine(
          prop(prop(server, "config"), "base"),
          file_name.val,
        )
        call(prop(server, "middlewares"), "use", [
          v((request : V, response : V, next : V) => {
            if truthy(
                v(
                  !same(
                    optional_lookup(
                      optional_method(prop(request, "url"), "split", [
                        v("?"),
                        v(1),
                      ]),
                      v(0),
                    ),
                    route,
                  ),
                ),
              ) {
              return invoke(next, [])
            }
            let attempted = wrap_exception(() => {
              let source : V = build()
              call(response, "setHeader", [
                v("Content-Type"),
                v("text/html; charset=utf-8"),
              ])
              |> ignore
              call(response, "setHeader", [v("Cache-Control"), v("no-store")])
              |> ignore
              call(response, "end", [source]) |> ignore
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                invoke(next, [error_value]) |> ignore
              }
            }
            undef()
          }),
        ])
        |> ignore
        undef()
      }),
    ),
    (
      "generateBundle",
      invoke(v(@host.bound_method), [
        v((receiver : V) => {
          call(receiver, "emitFile", [
            obj([
              ("type", v("asset")),
              ("fileName", file_name.val),
              ("source", build()),
            ]),
          ])
          |> ignore
          undef()
        }),
      ]),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  repo.val = invoke(prop(prop(api_bindings, "dependency_4"), "fileURLToPath"), [
    make(global_value("URL"), [
      v("../../"),
      prop(prop(api_bindings, "meta"), "url"),
    ]),
  ])
  file_name.val = v("robot-console-sim.html")
  obj([("robotConsoleAsset", v(robot_console_asset))])
}
