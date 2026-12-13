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
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let chromium : Ref[V] = Ref(undef())

///|
let ui : Ref[V] = Ref(undef())

///|
let models : Ref[V] = Ref(undef())

///|
let origin : Ref[V] = Ref(undef())

///|
let browser : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    chromium.val = prop(
      invoke(
        invoke(prop(prop(api_bindings, "dependency_2"), "createRequire"), [
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        [
          fallback(
            prop(prop(global_value("process"), "env"), "PLAYWRIGHT_MODULE"),
            () => v("playwright"),
          ),
        ],
      ),
      "chromium",
    )
    ui.val = make(global_value("URL"), [
      v("../"),
      prop(prop(api_bindings, "meta"), "url"),
    ])
    models.val = if truthy(
        prop(prop(global_value("process"), "env"), "G1_DESCRIPTION"),
      ) {
      invoke(prop(prop(api_bindings, "dependency_3"), "pathToFileURL"), [
        combine(
          prop(prop(global_value("process"), "env"), "G1_DESCRIPTION"),
          v("/"),
        ),
      ])
    } else {
      make(global_value("URL"), [
        v("../../target/learning/g1-aligned-data/g1_description/"),
        ui.val,
      ])
    }
    origin.val = v("https://cockpit.invalid")
    browser.val = wait(() => {
      call(chromium.val, "launch", [
        obj([
          ("channel", v("chrome")),
          ("args", sequence([v("--enable-unsafe-swiftshader")])),
        ]),
      ])
    })
    let attempted = wrap_async(() => {
      for rig in entries(sequence([v("e1"), v("g1"), v("editor")])) {
        let errors : V = sequence([])
        let page : V = wait(() => {
          call(browser.val, "newPage", [
            obj([
              ("viewport", obj([("width", v(800)), ("height", v(560))])),
              ("serviceWorkers", v("block")),
            ]),
          ])
        })
        let probe_file = invoke(
          prop(prop(api_bindings, "dependency_3"), "fileURLToPath"),
          [
            make(global_value("URL"), [
              v("./rend-probes.generated.js"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
          ],
        )
        ignore(
          wait(() => call(page, "addInitScript", [obj([("path", probe_file)])])),
        )
        call(page, "on", [
          v("pageerror"),
          v((e : V) => call(errors, "push", [prop(e, "stack")])),
        ])
        |> ignore
        call(page, "on", [
          v("console"),
          v((m : V) => {
            if truthy(
                fallback(v(same(call(m, "type", []), v("error"))), () => {
                  call(
                    make(global_value("RegExp"), [
                      v("GL_INVALID|WebGL: INVALID|GL_OUT_OF_MEMORY"),
                      v(""),
                    ]),
                    "test",
                    [call(m, "text", [])],
                  )
                }),
              ) {
              call(errors, "push", [call(m, "text", [])]) |> ignore
            }
            undef()
          }),
        ])
        |> ignore
        ({
          let pending_item = call(page, "route", [
            v("**/*"),
            v((route : V) => {
              promise(() => {
                let url : V = @host.checked(() => {
                  make(global_value("URL"), [
                    call(call(route, "request", []), "url", []),
                  ])
                })
                if truthy(v(!same(prop(url, "origin"), origin.val))) {
                  return @host.checked(() => call(route, "abort", []))
                }
                if truthy(v(same(prop(url, "pathname"), v("/g1/check.html")))) {
                  return @host.checked(() => {
                    call(route, "fulfill", [
                      obj([
                        ("contentType", v("text/html")),
                        (
                          "body",
                          v(
                            "<!doctype html><canvas style=\"width:780px;height:520px\"></canvas>",
                          ),
                        ),
                      ]),
                    ])
                  })
                }
                let base : V = @host.checked(() => {
                  if truthy(
                      call(prop(url, "pathname"), "startsWith", [v("/meshes/")]),
                    ) {
                    models.val
                  } else {
                    ui.val
                  }
                })
                let file : V = @host.checked(() => {
                  make(global_value("URL"), [
                    combine(v("."), prop(url, "pathname")),
                    base,
                  ])
                })
                if truthy(
                    @host.checked(() => {
                      v(
                        !truthy(
                          call(prop(file, "href"), "startsWith", [
                            prop(base, "href"),
                          ]),
                        ),
                      )
                    }),
                  ) {
                  return @host.checked(() => call(route, "abort", []))
                }
                let attempted = wrap_async(() => {
                  let body : V = wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "readFile"),
                      [file],
                    )
                  })
                  let content_type : V = @host.checked(() => {
                    if truthy(
                        call(
                          make(global_value("RegExp"), [v("\\.m?js$"), v("")]),
                          "test",
                          [prop(file, "pathname")],
                        ),
                      ) {
                      v("text/javascript")
                    } else if truthy(
                        call(prop(file, "pathname"), "endsWith", [v(".html")]),
                      ) {
                      v("text/html")
                    } else {
                      v("application/octet-stream")
                    }
                  })
                  return @host.checked(() => {
                    call(route, "fulfill", [
                      obj([("contentType", content_type), ("body", body)]),
                    ])
                  })
                })
                match attempted {
                  Ok(value) => return value
                  Err(thrown) => {
                    ignore(thrown)
                    @host.checked(() => {
                      call(errors, "push", [
                        combine(v("Asset missing "), prop(url, "pathname")),
                      ])
                    })
                    |> ignore
                    return @host.checked(() => {
                      call(route, "fulfill", [obj([("status", v(404))])])
                    })
                  }
                }
              })
            }),
          ])
          wait(() => pending_item)
        })
        |> ignore
        if truthy(v(same(rig, v("editor")))) {
          wait(() => {
            call(page, "goto", [combine(origin.val, v("/g1/check.html"))])
          })
          |> ignore
          ({
            let pending_item = call(page, "evaluate", [
              prop(api_bindings, "moonrobo_rend_probe_0"),
            ])
            wait(() => pending_item)
          })
          |> ignore
          let drag : V = v((x : V, y : V, dx : V, dy : V) => {
            promise(() => {
              wait(() => call(prop(page, "mouse"), "move", [x, y])) |> ignore
              wait(() => call(prop(page, "mouse"), "down", [])) |> ignore
              wait(() => {
                call(prop(page, "mouse"), "move", [
                  combine(x, dx),
                  combine(y, dy),
                  obj([("steps", v(5))]),
                ])
              })
              |> ignore
              wait(() => call(prop(page, "mouse"), "up", [])) |> ignore
              wait(() => {
                call(page, "evaluate", [
                  prop(api_bindings, "moonrobo_rend_probe_1"),
                ])
              })
              |> ignore
              return @host.checked(() => {
                call(page, "evaluate", [
                  prop(api_bindings, "moonrobo_rend_probe_2"),
                ])
              })
            })
          })
          let move_result : V = wait(() => {
            invoke(drag, [v(431), v(268), v(36), v(0)])
          })
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(move_result, "phase"),
            v("preview"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(scalar(prop(prop(move_result, "local"), "xyz"), "x") > 0.0),
          ])
          |> ignore
          wait(() => {
            call(
              call(page, "getByRole", [
                v("button"),
                obj([("name", v("Revert"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            wait(() => {
              call(page, "evaluate", [
                prop(api_bindings, "moonrobo_rend_probe_3"),
              ])
            }),
            v(0),
          ])
          |> ignore
          wait(() => {
            call(
              call(page, "getByRole", [
                v("button"),
                obj([("name", v("Rotate"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(page, "evaluate", [prop(api_bindings, "moonrobo_rend_probe_4")])
          })
          |> ignore
          let rotate : V = wait(() => {
            invoke(drag, [v(441), v(225), v(14), v(14)])
          })
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(rotate, "mode"),
            v("rotate"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(rotate, "phase"),
            v("preview"),
          ])
          |> ignore
          wait(() => {
            call(
              call(page, "getByRole", [v("button"), obj([("name", v("Apply"))])]),
              "click",
              [],
            )
          })
          |> ignore
          let result_value : V = wait(() => {
            call(page, "evaluate", [prop(api_bindings, "moonrobo_rend_probe_5")])
          })
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "nodeId"),
            v("visual:test:0"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(
              call(global_value("Object"), "values", [
                prop(prop(result_value, "local"), "rpy"),
              ]),
              "some",
              [
                v((v_value : V) => {
                  v(number(call(global_value("Math"), "abs", [v_value])) > 0.1)
                }),
              ],
            ),
          ])
          |> ignore
          call(global_value("console"), "log", [
            v("URDF local translation, revert and rotation"),
            prop(result_value, "local"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            wait(() => {
              call(page, "evaluate", [
                prop(api_bindings, "moonrobo_rend_probe_6"),
              ])
            }),
            v(0),
          ])
          |> ignore
        } else if truthy(v(same(rig, v("e1")))) {
          wait(() => {
            call(page, "goto", [
              combine(origin.val, v("/e1/moonrend-test.html")),
            ])
          })
          |> ignore
          wait(() => {
            call(page, "waitForFunction", [
              prop(api_bindings, "moonrobo_rend_probe_7"),
            ])
          })
          |> ignore
          let result_value : V = wait(() => {
            call(call(page, "locator", [v("output")]), "textContent", [])
          })
          call(global_value("console"), "log", [v("E1"), result_value])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            result_value,
            make(global_value("RegExp"), [v("^Passed"), v("")]),
          ])
          |> ignore
        } else {
          wait(() => {
            call(page, "goto", [combine(origin.val, v("/g1/check.html"))])
          })
          |> ignore
          let result_value : V = {
            let pending_item = call(page, "evaluate", [
              prop(api_bindings, "moonrobo_rend_probe_8"),
            ])
            wait(() => pending_item)
          }
          call(global_value("console"), "log", [v("G1"), result_value])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "gl"),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "meshes"),
            v(35),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            then_value(
              then_value(
                then_value(v(number(prop(result_value, "colors")) > 100.0), () => {
                  v(number(prop(result_value, "solo")) > 10000.0)
                }),
                () => {
                  v(
                    number(prop(result_value, "ghost")) >
                    number(prop(result_value, "solo")),
                  )
                },
              ),
              () => {
                v(
                  number(prop(result_value, "all")) >
                  number(prop(result_value, "solo")),
                )
              },
            ),
          ])
          |> ignore
        }
        if truthy(
            then_value(
              prop(prop(global_value("process"), "env"), "MOONREND_IMAGES"),
              () => v(!same(rig, v("editor"))),
            ),
          ) {
          wait(() => {
            call(page, "screenshot", [
              obj([
                (
                  "path",
                  combine(
                    combine(
                      combine(
                        prop(
                          prop(global_value("process"), "env"),
                          "MOONREND_IMAGES",
                        ),
                        v("/"),
                      ),
                      rig,
                    ),
                    v(".png"),
                  ),
                ),
              ]),
            ])
          })
          |> ignore
        }
        if truthy(v(same(rig, v("g1")))) {
          wait(() => {
            call(page, "evaluate", [prop(api_bindings, "moonrobo_rend_probe_9")])
          })
          |> ignore
        }
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          errors,
          sequence([]),
        ])
        |> ignore
        wait(() => call(page, "close", [])) |> ignore
      }
      fallthrough
    })
    wait(() => call(browser.val, "close", [])) |> ignore
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => return throw_value(thrown)
    }
    obj([])
  })
}
