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
  put,
  number,
  same,
  obj,
  merge,
  default_value,
  wait,
  promise,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "live endpoint serves local fresh GET only and stops serving stale telemetry",
      ),
      v(() => {
        promise(() => {
          let dir : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
              invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
                invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
                v("e1-live-test-"),
              ]),
            ])
          })
          let attempted = wrap_async(() => {
            let file : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
                dir,
                v("latest.json"),
              ])
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                file,
                v("{\"source_ns\":\"123\"}"),
              ])
            })
            |> ignore
            let routes : V = @host.checked(() => make(global_value("Map"), []))
            @host.checked(() => {
              call(
                invoke(prop(prop(api_bindings, "dependency_5"), "e1LivePose"), [
                  file,
                ]),
                "configureServer",
                [
                  obj([
                    (
                      "middlewares",
                      obj([
                        (
                          "use",
                          v((path : V, handler : V) => {
                            call(routes, "set", [path, handler])
                          }),
                        ),
                      ]),
                    ),
                  ]),
                ],
              )
            })
            |> ignore
            let call_value : V = v((arg_0 : V) => {
              promise(() => {
                let overrides : V = default_value(arg_0, () => obj([]))
                let req : V = merge([
                  obj([
                    ("method", v("GET")),
                    ("socket", obj([("remoteAddress", v("127.0.0.1"))])),
                    ("headers", obj([])),
                  ]),
                  overrides,
                  obj([]),
                ])
                let res : V = @host.checked(() => {
                  obj([
                    ("statusCode", v(200)),
                    ("setHeader", v(() => undef())),
                    (
                      "end",
                      invoke(v(@host.bound_method), [
                        v((receiver : V, body : V) => {
                          put(receiver, "body", body) |> ignore
                          undef()
                        }),
                      ]),
                    ),
                  ])
                })
                wait(() => {
                  invoke(call(routes, "get", [v("/__e1_pose")]), [req, res])
                })
                |> ignore
                return res
              })
            })
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(wait(() => invoke(call_value, [])), "body"),
              v("{\"source_ns\":\"123\"}"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                wait(() => invoke(call_value, [obj([("method", v("POST"))])])),
                "statusCode",
              ),
              v(403),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(call_value, [
                    obj([("socket", obj([("remoteAddress", v("192.0.2.1"))]))]),
                  ])
                }),
                "statusCode",
              ),
              v(403),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(call_value, [
                    obj([
                      ("headers", obj([("sec-fetch-site", v("cross-site"))])),
                    ]),
                  ])
                }),
                "statusCode",
              ),
              v(403),
            ])
            |> ignore
            let old : V = @host.checked(() => {
              make(global_value("Date"), [
                v(number(call(global_value("Date"), "now", [])) - 5000.0),
              ])
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "utimes"), [
                file, old, old,
              ])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(wait(() => invoke(call_value, [])), "statusCode"),
              v(503),
            ])
            |> ignore
            fallthrough
          })
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
              dir,
              obj([("recursive", v(true)), ("force", v(true))]),
            ])
          })
          |> ignore
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => return @host.reject(thrown)
          }
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "recorded replay stays available without a live feed and only accepts local GET",
      ),
      v(() => {
        promise(() => {
          let dir : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
              invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
                invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
                v("e1-replay-test-"),
              ]),
            ])
          })
          let attempted = wrap_async(() => {
            let replay : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
                dir,
                v("gesture.json"),
              ])
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                replay,
                v("{\"published\":false,\"frames\":[]}"),
              ])
            })
            |> ignore
            let routes : V = @host.checked(() => make(global_value("Map"), []))
            @host.checked(() => {
              call(
                invoke(prop(prop(api_bindings, "dependency_5"), "e1LivePose"), [
                  undef(),
                  replay,
                  replay,
                ]),
                "configureServer",
                [
                  obj([
                    (
                      "middlewares",
                      obj([
                        (
                          "use",
                          v((path : V, handler : V) => {
                            call(routes, "set", [path, handler])
                          }),
                        ),
                      ]),
                    ),
                  ]),
                ],
              )
            })
            |> ignore
            let call_value : V = v((path : V, arg_1 : V) => {
              promise(() => {
                let overrides : V = default_value(arg_1, () => obj([]))
                let req : V = merge([
                  obj([
                    ("method", v("GET")),
                    ("socket", obj([("remoteAddress", v("127.0.0.1"))])),
                    ("headers", obj([])),
                  ]),
                  overrides,
                  obj([]),
                ])
                let res : V = @host.checked(() => {
                  obj([
                    ("statusCode", v(200)),
                    ("setHeader", v(() => undef())),
                    (
                      "end",
                      invoke(v(@host.bound_method), [
                        v((receiver : V, body : V) => {
                          put(receiver, "body", body) |> ignore
                          undef()
                        }),
                      ]),
                    ),
                  ])
                })
                wait(() => invoke(call(routes, "get", [path]), [req, res]))
                |> ignore
                return res
              })
            })
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(wait(() => invoke(call_value, [v("/__e1_replay")])), "body"),
              v("{\"published\":false,\"frames\":[]}"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                wait(() => invoke(call_value, [v("/__e1_pose")])),
                "statusCode",
              ),
              v(503),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(wait(() => invoke(call_value, [v("/__e1_policy")])), "body"),
              v("{\"published\":false,\"frames\":[]}"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(call_value, [
                    v("/__e1_policy"),
                    obj([("method", v("POST"))]),
                  ])
                }),
                "statusCode",
              ),
              v(403),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(call_value, [
                    v("/__e1_replay"),
                    obj([("method", v("POST"))]),
                  ])
                }),
                "statusCode",
              ),
              v(403),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(call_value, [
                    v("/__e1_replay"),
                    obj([
                      ("headers", obj([("sec-fetch-site", v("cross-site"))])),
                    ]),
                  ])
                }),
                "statusCode",
              ),
              v(403),
            ])
            |> ignore
            fallthrough
          })
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
              dir,
              obj([("recursive", v(true)), ("force", v(true))]),
            ])
          })
          |> ignore
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => return @host.reject(thrown)
          }
          undef()
        })
      }),
    ])
    |> ignore
    obj([])
  })
}
