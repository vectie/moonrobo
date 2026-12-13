///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  put,
  lookup,
  truthy,
  number,
  same,
  obj,
  merge,
  sequence,
  fallback,
  then_value,
  wait,
  promise,
  wrap_async,
}

///|
let api_bindings : V = obj([])

///|
fn e1_live_pose(path : V, replay_path : V, policy_path : V) -> V {
  let install : V = v((server : V) => {
    fn route(url : V, read : V) -> V {
      call(prop(server, "middlewares"), "use", [
        url,
        v((req : V, res : V) => {
          promise(() => {
            @host.checked(() => {
              call(res, "setHeader", [v("Cache-Control"), v("no-store")])
            })
            |> ignore
            @host.checked(() => {
              call(res, "setHeader", [v("Content-Type"), v("application/json")])
            })
            |> ignore
            @host.checked(() => {
              call(res, "setHeader", [
                v("Cross-Origin-Resource-Policy"),
                v("same-origin"),
              ])
            })
            |> ignore
            let local_value : V = @host.checked(() => {
              call(
                sequence([v("127.0.0.1"), v("::1"), v("::ffff:127.0.0.1")]),
                "includes",
                [prop(prop(req, "socket"), "remoteAddress")],
              )
            })
            let site : V = lookup(prop(req, "headers"), v("sec-fetch-site"))
            if truthy(
                @host.checked(() => {
                  fallback(
                    fallback(v(!same(prop(req, "method"), v("GET"))), () => {
                      v(!truthy(local_value))
                    }),
                    () => {
                      then_value(site, () => {
                        v(
                          !truthy(
                            call(
                              sequence([v("same-origin"), v("none")]),
                              "includes",
                              [site],
                            ),
                          ),
                        )
                      })
                    },
                  )
                }),
              ) {
              @host.checked(() => put(res, "statusCode", v(403))) |> ignore
              return @host.checked(() => call(res, "end", [v("{}")]))
            }
            let attempted = wrap_async(() => {
              return call(res, "end", [wait(() => invoke(read, []))])
            })
            match attempted {
              Ok(value) => return value
              Err(thrown) => {
                ignore(thrown)
                @host.checked(() => put(res, "statusCode", v(503))) |> ignore
                return @host.checked(() => {
                  call(res, "end", [v("{\"live\":false}")])
                })
              }
            }
          })
        }),
      ])
      |> ignore
      undef()
    }
    route(
      v("/__e1_pose"),
      v(() => {
        promise(() => {
          if truthy(v(!truthy(path))) {
            return @host.reject(invoke(global_value("Error"), []))
          }
          if truthy(
              v(
                number(call(global_value("Date"), "now", [])) -
                number(
                  prop(
                    wait(() => {
                      invoke(prop(prop(api_bindings, "dependency_0"), "stat"), [
                        path,
                      ])
                    }),
                    "mtimeMs",
                  ),
                ) >
                1200.0,
              ),
            ) {
            return @host.reject(invoke(global_value("Error"), []))
          }
          return @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
              path,
              v("utf8"),
            ])
          })
        })
      }),
    )
    |> ignore
    route(
      v("/__e1_shadow"),
      v(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
          invoke(prop(prop(api_bindings, "dependency_1"), "join"), [
            invoke(prop(prop(api_bindings, "dependency_1"), "dirname"), [path]),
            v("shadow-poses.json"),
          ]),
          v("utf8"),
        ])
      }),
    )
    |> ignore
    route(
      v("/__e1_replay"),
      v(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
          replay_path,
          v("utf8"),
        ])
      }),
    )
    |> ignore
    route(
      v("/__e1_policy"),
      v(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
          policy_path,
          v("utf8"),
        ])
      }),
    )
    |> ignore
    undef()
  })
  return obj([
    ("name", v("read-only-e1-pose")),
    ("configureServer", install),
    ("configurePreviewServer", install),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("e1LivePose", v(e1_live_pose))])
}
