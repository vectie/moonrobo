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
  truthy,
  number,
  same,
  obj,
  merge,
  sequence,
  fallback,
  then_value,
  default_value,
  wait,
  promise,
  throw_value,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let exec : Ref[V] = Ref(undef())

///|
fn e1_training_status(arg_0 : V) -> V {
  let options : V = default_value(arg_0, () => obj([]))
  let mut cache : V = undef()
  let mut pending : V = undef()
  let host : V = fallback(
    prop(prop(global_value("process"), "env"), "MOONROBO_E1_SSH_HOST"),
    () => prop(options, "host"),
  )
  let socket : V = fallback(
    prop(prop(global_value("process"), "env"), "MOONROBO_E1_SSH_SOCKET"),
    () => prop(options, "socket"),
  )
  fn attach(server : V) -> V {
    call(prop(server, "middlewares"), "use", [
      v("/__e1/status"),
      v((_req : V, res : V) => {
        promise(() => {
          @host.checked(() => {
            call(res, "setHeader", [v("Cache-Control"), v("no-store")])
          })
          |> ignore
          @host.checked(() => {
            call(res, "setHeader", [
              v("Content-Type"),
              v("application/json; charset=utf-8"),
            ])
          })
          |> ignore
          if truthy(
              fallback(
                fallback(v(!truthy(host)), () => {
                  v(!same(host, v("wlc004s@192.168.2.179")))
                }),
                () => v(!truthy(socket)),
              ),
            ) {
            @host.checked(() => put(res, "statusCode", v(503))) |> ignore
            return @host.checked(() => {
              call(res, "end", [
                call(global_value("JSON"), "stringify", [
                  obj([("error", v("Live bridge not configured"))]),
                ]),
              ])
            })
          }
          if truthy(
              @host.checked(() => {
                then_value(v(!truthy(pending)), () => {
                  fallback(v(!truthy(cache)), () => {
                    v(
                      number(call(global_value("Date"), "now", [])) -
                      number(prop(cache, "at")) >
                      30000.0,
                    )
                  })
                })
              }),
            ) {
            @host.checked(() => {
              pending = call(
                call(
                  invoke(exec.val, [
                    v("ssh"),
                    sequence([
                      v("-S"),
                      socket,
                      v("-o"),
                      v("BatchMode=yes"),
                      v("-o"),
                      v("ConnectTimeout=5"),
                      v("-J"),
                      v("lunanexa-access"),
                      host,
                      v(
                        "MOON_HOME=/home/wlc004s/moonrobo/toolchain PATH=/home/wlc004s/moonrobo/toolchain/bin:/usr/bin:/bin moon run /home/wlc004s/moonrobo/private/e1-native-20261110/e1_showcase_status.mbtx",
                      ),
                    ]),
                    obj([
                      ("timeout", v(20000)),
                      ("maxBuffer", v(3.0 * 1024.0 * 1024.0)),
                    ]),
                  ]),
                  "then",
                  [
                    v((arg_0 : V) => {
                      let group_1343 : V = arg_0
                      let stdout : V = prop(group_1343, "stdout")
                      let data : V = call(global_value("JSON"), "parse", [
                        stdout,
                      ])
                      if truthy(
                          fallback(
                            v(
                              !same(
                                prop(data, "format"),
                                v("moonrobo.e1-showcase-status.v1"),
                              ),
                            ),
                            () => {
                              v(
                                !truthy(
                                  call(global_value("Number"), "isInteger", [
                                    prop(data, "iteration"),
                                  ]),
                                ),
                              )
                            },
                          ),
                        ) {
                        return throw_value(
                          invoke(global_value("Error"), [
                            v("Invalid Spark status"),
                          ]),
                        )
                      }
                      ({
                        cache = obj([
                          ("at", call(global_value("Date"), "now", [])),
                          ("data", data),
                        ])
                        cache
                      })
                      |> ignore
                      undef()
                    }),
                  ],
                ),
                "finally",
                [
                  v(() => {
                    ({
                      pending = absent
                      pending
                    })
                    |> ignore
                    undef()
                  }),
                ],
              )
              pending
            })
            |> ignore
          }
          let attempted = wrap_async(() => {
            if truthy(pending) {
              wait(() => pending) |> ignore
            }
            @host.checked(() => {
              call(res, "end", [
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    prop(cache, "data"),
                    obj([("delivery", v("live"))]),
                  ]),
                ]),
              ])
            })
            |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              ignore(thrown)
              @host.checked(() => put(res, "statusCode", v(503))) |> ignore
              @host.checked(() => {
                call(res, "end", [
                  call(global_value("JSON"), "stringify", [
                    obj([("error", v("Spark status unavailable"))]),
                  ]),
                ])
              })
              |> ignore
            }
          }
          undef()
        })
      }),
    ])
    |> ignore
    undef()
  }
  return obj([
    ("name", v("e1-training-status")),
    ("configureServer", v(attach)),
    ("configurePreviewServer", v(attach)),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  exec.val = invoke(prop(prop(api_bindings, "dependency_1"), "promisify"), [
    prop(prop(api_bindings, "dependency_0"), "execFile"),
  ])
  obj([("e1TrainingStatus", v(e1_training_status))])
}
