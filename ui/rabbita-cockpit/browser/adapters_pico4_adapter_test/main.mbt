///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  make,
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let neutral : Ref[V] = Ref(undef())

///|
let quaternion : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    neutral.val = invoke(
      prop(prop(api_bindings, "dependency_4"), "testOrientation"),
      [v(0), v(0)],
    )
    quaternion.val = v((arg_0 : V) => {
      let group_278 : V = arg_0
      let x : V = prop(group_278, "x")
      let y : V = prop(group_278, "y")
      let z : V = prop(group_278, "z")
      let w : V = prop(group_278, "w")
      sequence([x, y, z, w])
    })
    invoke(prop(prop(api_bindings, "dependency_2"), "default"), [
      v("PICO head rotation uses the E1 pan and tilt signs and bounds"),
      v(() => {
        for
          element_401 in entries(
            sequence([
              sequence([v(45), v(0), sequence([v(30), v(0)])]),
              sequence([v(-45.0), v(0), sequence([v(-30.0), v(0)])]),
              sequence([v(0), v(45), sequence([v(0), v(30)])]),
              sequence([v(0), v(-45.0), sequence([v(0), v(-30.0)])]),
              sequence([v(18), v(-14.0), sequence([v(18), v(-14.0)])]),
            ]),
          ) {
          let group_401 : V = element_401
          let yaw : V = opt(group_401, "0")
          let pitch : V = opt(group_401, "1")
          let expected : V = opt(group_401, "2")
          let angles : V = invoke(
            prop(prop(api_bindings, "dependency_4"), "headTarget"),
            [
              invoke(quaternion.val, [neutral.val]),
              invoke(quaternion.val, [
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "testOrientation"),
                  [yaw, pitch],
                ),
              ]),
            ],
          )
          call(angles, "forEach", [
            v((angle : V, axis : V) => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  number(
                    call(global_value("Math"), "abs", [
                      v(number(angle) - number(lookup(expected, axis))),
                    ]),
                  ) <
                  1.0e-9,
                ),
              ])
            }),
          ])
          |> ignore
        }
        let angled : V = invoke(quaternion.val, [
          invoke(prop(prop(api_bindings, "dependency_4"), "testOrientation"), [
            v(15),
            v(-17.0),
          ]),
        ])
        for
          angle in entries(
            invoke(prop(prop(api_bindings, "dependency_4"), "headTarget"), [
              angled,
              call(angled, "map", [v((component : V) => v(-number(component)))]),
            ]),
          ) {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(number(call(global_value("Math"), "abs", [angle])) < 1.0e-9),
          ])
          |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_2"), "default"), [
      v(
        "preview requires release before engagement, holds on interruption and never catches up",
      ),
      v(() => {
        let neck : V = make(
          prop(prop(api_bindings, "dependency_4"), "NeckPreview"),
          [],
        )
        let right : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "testOrientation"),
          [v(30), v(0)],
        )
        call(neck, "update", [v(0), right, v(true)]) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(neck, "active"),
          v(false),
        ])
        |> ignore
        call(neck, "update", [v(10), neutral.val, v(false)]) |> ignore
        call(neck, "update", [v(20), neutral.val, v(true)]) |> ignore
        call(neck, "update", [v(69), right, v(true)]) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(neck, "position"),
          sequence([v(0), v(0)]),
        ])
        |> ignore
        call(neck, "update", [v(70), right, v(true)]) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(neck, "position"),
          sequence([v(1), v(0)]),
        ])
        |> ignore
        call(neck, "update", [v(210), right, v(true)]) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(neck, "position"),
          sequence([v(2), v(0)]),
        ])
        |> ignore
        call(neck, "update", [v(361), right, v(true)]) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(neck, "active"),
          v(false),
        ])
        |> ignore
        call(neck, "update", [v(400), right, v(true)]) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(neck, "target"),
          sequence([v(2), v(0)]),
        ])
        |> ignore
        call(neck, "update", [v(410), right, v(false)]) |> ignore
        call(neck, "update", [v(420), right, v(true)]) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(neck, "target"),
          sequence([v(2), v(0)]),
        ])
        |> ignore
        call(neck, "update", [v(470), absent, v(true)]) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(neck, "active"),
          v(false),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_2"), "default"), [
      v("adapter exposes only its assets and the read-only camera routes"),
      v((t : V) => {
        promise(() => {
          let requests : V = sequence([])
          let server : V = @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "createAdapter"), [
              obj([
                (
                  "fetchCamera",
                  v((url : V) => {
                    promise(() => {
                      @host.checked(() => {
                        call(requests, "push", [prop(url, "pathname")])
                      })
                      |> ignore
                      return @host.checked(() => {
                        if truthy(v(same(prop(url, "pathname"), v("/status")))) {
                          make(global_value("Response"), [
                            v("{\"live\":true}"),
                            obj([("status", v(200))]),
                          ])
                        } else {
                          make(global_value("Response"), [
                            absent,
                            obj([("status", v(503))]),
                          ])
                        }
                      })
                    })
                  }),
                ),
              ]),
            ])
          })
          @host.checked(() => call(server, "listen", [v(0), v("127.0.0.1")]))
          |> ignore
          @host.checked(() => {
            call(t, "after", [v(() => call(server, "close", []))])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "once"), [
              server,
              v("listening"),
            ])
          })
          |> ignore
          let base : V = @host.checked(() => {
            v(
              "http://127.0.0.1:" +
              string(prop(call(server, "address", []), "port")),
            )
          })
          let page : V = wait(() => invoke(global_value("fetch"), [base]))
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            wait(() => call(page, "text", [])),
            make(global_value("RegExp"), [v("PICO 4 adapter"), v("")]),
          ])
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              call(prop(page, "headers"), "get", [v("permissions-policy")]),
              v("xr-spatial-tracking=(self)"),
            ])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              wait(() => {
                invoke(global_value("fetch"), [combine(base, v("/app.mjs"))])
              }),
              "status",
            ),
            v(200),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              wait(() => {
                invoke(global_value("fetch"), [
                  combine(base, v("/snapshot.jpg")),
                ])
              }),
              "status",
            ),
            v(503),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              {
                let pending_item = call(
                  wait(() => {
                    invoke(global_value("fetch"), [combine(base, v("/status"))])
                  }),
                  "json",
                  [],
                )
                wait(() => pending_item)
              },
              obj([("live", v(true))]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              wait(() => {
                invoke(global_value("fetch"), [
                  combine(base, v("/execute")),
                  obj([("method", v("POST")), ("body", v("{}"))]),
                ])
              }),
              "status",
            ),
            v(405),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              wait(() => {
                invoke(global_value("fetch"), [combine(base, v("/execute"))])
              }),
              "status",
            ),
            v(404),
          ])
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [requests, sequence([v("/snapshot.jpg"), v("/status")])],
            )
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    obj([])
  })
}
