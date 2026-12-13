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
  put,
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
  spread,
  fallback,
  then_value,
  default_value,
  wait,
  promise,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let fixture_text : Ref[V] = Ref(undef())

///|
let fixture : Ref[V] = Ref(undef())

///|
#export_name("base__Element__Object__0")
pub fn element_init(receiver : V) -> V {
  put(receiver, "children", sequence([])) |> ignore
  put(receiver, "listeners", make(global_value("Map"), [])) |> ignore
  put(receiver, "value", v("")) |> ignore
  put(receiver, "disabled", v(false)) |> ignore
  put(receiver, "textContent", v("")) |> ignore
  put(receiver, "open", v(false)) |> ignore
  undef()
}

///|
#export_name("method__Element__addEventListener__2")
pub fn element_add_event_listener(
  receiver : V,
  type_value : V,
  handler : V,
) -> V {
  call(prop(receiver, "listeners"), "set", [
    type_value,
    sequence(
      spread([
        v(
          call(global_value("Array"), "from", [
            fallback(call(prop(receiver, "listeners"), "get", [type_value]), () => {
              sequence([])
            }),
          ]),
        ),
        sequence([handler]),
      ]).cast(),
    ),
  ])
  |> ignore
  undef()
}

///|
#export_name("method__Element__dispatch__1")
pub fn element_dispatch(receiver : V, type_value : V) -> V {
  promise(() => {
    if truthy(
        then_value(prop(receiver, "disabled"), () => {
          v(same(type_value, v("click")))
        }),
      ) {
      return undef()
    }
    for
      handler in entries(
        fallback(call(prop(receiver, "listeners"), "get", [type_value]), () => {
          sequence([])
        }),
      ) {
      wait(() => invoke(handler, [obj([("target", receiver)])])) |> ignore
    }
    undef()
  })
}

///|
#export_name("method__Element__replaceChildren__rest")
pub fn element_replace_children(receiver : V, children : V) -> V {
  put(receiver, "children", children) |> ignore
  undef()
}

///|
#export_name("method__Element__showModal__0")
pub fn element_show_modal(receiver : V) -> V {
  put(receiver, "open", v(true)) |> ignore
  undef()
}

///|
#export_name("method__Element__close__0")
pub fn element_close(receiver : V) -> V {
  put(receiver, "open", v(false)) |> ignore
  undef()
}

///|
#export_name("base__Root__Element__0")
pub fn root_init(receiver : V) -> V {
  element_init(receiver) |> ignore
  put(
    receiver,
    "ownerDocument",
    obj([("createElement", v(() => make(prop(api_bindings, "Element"), [])))]),
  )
  |> ignore
  undef()
}

///|
#export_name("set__Root__innerHTML__1")
pub fn root_set_inner_h_t_m_l(receiver : V, value : V) -> V {
  put(receiver, "markup", value) |> ignore
  put(
    receiver,
    "elements",
    make(global_value("Map"), [
      call(
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                call(value, "matchAll", [
                  make(global_value("RegExp"), [v("id=\"([^\"]+)\""), v("g")]),
                ]),
              ]),
            ),
          ]).cast(),
        ),
        "map",
        [
          v((arg_0 : V) => {
            let group_1304 : V = arg_0
            let id : V = opt(group_1304, "1")
            sequence([id, make(prop(api_bindings, "Element"), [])])
          }),
        ],
      ),
    ]),
  )
  |> ignore
  undef()
}

///|
#export_name("method__Root__querySelector__1")
pub fn root_query_selector(receiver : V, selector : V) -> V {
  let element : V = call(prop(receiver, "elements"), "get", [
    call(selector, "slice", [v(1)]),
  ])
  call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
    element, selector,
  ])
  |> ignore
  return element
}

///|
fn harness() -> V {
  let root : V = make(prop(api_bindings, "Root"), [])
  let dialog : V = make(prop(api_bindings, "Element"), [])
  let launcher : V = make(prop(api_bindings, "Element"), [])
  invoke(prop(prop(api_bindings, "dependency_3"), "mountTelemetryReview"), [
    obj([("root", root), ("dialog", dialog), ("launcher", launcher)]),
  ])
  |> ignore
  let el : V = v((id : V) => {
    call(root, "querySelector", [v("#tr-" + string(id))])
  })
  let load : V = v((arg_0 : V) => {
    promise(() => {
      let text : V = default_value(arg_0, () => fixture_text.val)
      @host.checked(() => {
        put(
          invoke(el, [v("file")]),
          "files",
          sequence([
            obj([
              (
                "size",
                prop(
                  call(make(global_value("TextEncoder"), []), "encode", [text]),
                  "length",
                ),
              ),
              ("text", v(() => promise(() => { return text }))),
            ]),
          ]),
        )
      })
      |> ignore
      wait(() => call(invoke(el, [v("file")]), "dispatch", [v("change")]))
      |> ignore
      undef()
    })
  })
  return obj([
    ("root", root),
    ("dialog", dialog),
    ("launcher", launcher),
    ("el", el),
    ("load", load),
    ("click", v((id : V) => call(invoke(el, [id]), "dispatch", [v("click")]))),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture_text.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [
          v("../../fixtures/cockpit-telemetry-plot.json"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        v("utf8"),
      ])
    })
    fixture.val = v(() => {
      call(global_value("JSON"), "parse", [fixture_text.val])
    })
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "Chinese replay preserves recorded labels and clears the previous range on a failed import",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness())
          @host.checked(() => {
            put(
              prop(prop(h, "root"), "ownerDocument"),
              "documentElement",
              obj([("lang", v("zh-Hans"))]),
            )
          })
          |> ignore
          wait(() => call(h, "load", [])) |> ignore
          wait(() => call(h, "click", [v("pin")])) |> ignore
          wait(() => call(h, "click", [v("next")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("时间差（当前 − 参考）：100 ms"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("details")]), "textContent"),
              make(global_value("RegExp"), [v("历史观测 2\\/6"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("plot")]), "innerHTML"),
              make(global_value("RegExp"), [
                v("遥测记录曲线: motor.current.a"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("plot")]), "innerHTML"),
              make(global_value("RegExp"), [
                v("参考观测: 9007199254740993 ms"),
                v(""),
              ]),
            ])
          })
          |> ignore
          wait(() => call(h, "load", [v("invalid")])) |> ignore
          for field in entries(sequence([v("start"), v("end"), v("exact")])) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(h, "el", [field]), "value"), v("")],
              )
            })
            |> ignore
          }
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              then_value(prop(call(h, "el", [v("measurement")]), "hidden"), () => {
                prop(call(h, "el", [v("details")]), "hidden")
              }),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "pinned reference measures exact signed elapsed time and both channel endpoints through mounted controls",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness())
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("pin")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "load", [])) |> ignore
          wait(() => call(h, "click", [v("pin")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("Signed elapsed \\(current − reference\\): 0 ms"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [v("difference 0"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("next")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("Reference timestamp: 9007199254740993"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("Signed elapsed \\(current − reference\\): 100 ms"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v(
                  "motor.current.a \\(A\\): reference 1.2; current 1.8; difference 0.6000000000000001",
                ),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("compare")]), "value", v("1"))
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("compare")]), "dispatch", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v(
                  "temperature.c \\(°C\\): reference 22; current 22.5; difference 0.5",
                ),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                fallback(
                  call(prop(call(h, "el", [v("plot")]), "innerHTML"), "match", [
                    make(global_value("RegExp"), [
                      v("Pinned reference: 9007199254740993"),
                      v("g"),
                    ]),
                  ]),
                  () => sequence([]),
                ),
                "length",
              ),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                fallback(
                  call(prop(call(h, "el", [v("plot")]), "innerHTML"), "match", [
                    make(global_value("RegExp"), [
                      v("Shared recorded observation cursor"),
                      v("g"),
                    ]),
                  ]),
                  () => sequence([]),
                ),
                "length",
              ),
              v(2),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("pin")])) |> ignore
          wait(() => call(h, "click", [v("prev")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("Signed elapsed \\(current − reference\\): -100 ms"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("reference 22.5; current 22; difference -0.5"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("channel")]), "value", v("1"))
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("channel")]), "dispatch", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("Reference timestamp: 9007199254741093"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                fallback(
                  call(prop(call(h, "el", [v("plot")]), "innerHTML"), "match", [
                    make(global_value("RegExp"), [
                      v("Pinned reference:"),
                      v("g"),
                    ]),
                  ]),
                  () => sequence([]),
                ),
                "length",
              ),
              v(1),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("unpin")])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                prop(call(h, "el", [v("plot")]), "innerHTML"),
                make(global_value("RegExp"), [v("Pinned reference:"), v("")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("unpin")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "reference measurements count gaps in both directions without fabricating missing observations",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness())
          wait(() => call(h, "load", [])) |> ignore
          wait(() => call(h, "click", [v("pin")])) |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("exact")]), "value", v("9007199254742993"))
          })
          |> ignore
          wait(() => call(h, "click", [v("seek")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("Signed elapsed \\(current − reference\\): 2000 ms"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("Unobserved gaps crossed: 1"),
                v(""),
              ]),
            ])
          })
          |> ignore
          let measurement : V = @host.checked(() => {
            prop(call(h, "el", [v("measurement")]), "textContent")
          })
          @host.checked(() => {
            put(call(h, "el", [v("exact")]), "value", v("9007199254742992"))
          })
          |> ignore
          wait(() => call(h, "click", [v("seek")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              measurement,
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("pin")])) |> ignore
          @host.checked(() => put(call(h, "el", [v("cursor")]), "value", v("0")))
          |> ignore
          wait(() => {
            call(call(h, "el", [v("cursor")]), "dispatch", [v("input")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("Signed elapsed \\(current − reference\\): -2000 ms"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("Unobserved gaps crossed: 1"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("Endpoint differences only"),
                v(""),
              ]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "reference resets on windows, invalid windows, file changes, close and Escape",
      ),
      v(() => {
        promise(() => {
          for
            action in entries(
              sequence([
                v((h : V) => call(h, "click", [v("window")])),
                v((h : V) => call(h, "click", [v("reset")])),
                v((h : V) => call(h, "load", [])),
                v((h : V) => call(h, "load", [v("invalid")])),
                v((h : V) => call(h, "click", [v("close")])),
                v((h : V) => call(prop(h, "dialog"), "dispatch", [v("cancel")])),
                v((h : V) => call(prop(h, "dialog"), "dispatch", [v("close")])),
                v((h : V) => {
                  promise(() => {
                    @host.checked(() => {
                      put(call(h, "el", [v("start")]), "value", v("9"))
                    })
                    |> ignore
                    @host.checked(() => {
                      put(call(h, "el", [v("end")]), "value", v("2"))
                    })
                    |> ignore
                    wait(() => call(h, "click", [v("window")])) |> ignore
                    undef()
                  })
                }),
                v((h : V) => {
                  promise(() => {
                    @host.checked(() => {
                      put(call(h, "el", [v("start")]), "value", v("1"))
                    })
                    |> ignore
                    @host.checked(() => {
                      put(call(h, "el", [v("end")]), "value", v("2"))
                    })
                    |> ignore
                    wait(() => call(h, "click", [v("window")])) |> ignore
                    @host.checked(() => {
                      call(
                        prop(prop(api_bindings, "dependency_1"), "default"),
                        "equal",
                        [prop(call(h, "el", [v("pin")]), "disabled"), v(true)],
                      )
                    })
                    |> ignore
                    undef()
                  })
                }),
              ]),
            ) {
            let h : V = @host.checked(() => harness())
            wait(() => call(h, "load", [])) |> ignore
            wait(() => call(h, "click", [v("pin")])) |> ignore
            wait(() => invoke(action, [h])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(h, "el", [v("unpin")]), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "doesNotMatch",
                [
                  prop(call(h, "el", [v("plot")]), "innerHTML"),
                  make(global_value("RegExp"), [v("Pinned reference:"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("measurement")]), "textContent"),
                  make(global_value("RegExp"), [v("Pin an observation"), v("")]),
                ],
              )
            })
            |> ignore
          }
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "measurement preserves Int64 extremes and reports numeric difference overflow honestly",
      ),
      v(() => {
        promise(() => {
          let p : V = @host.checked(() => invoke(fixture.val, []))
          @host.checked(() => {
            put(p, "samples", call(prop(p, "samples"), "slice", [v(0), v(2)]))
          })
          |> ignore
          @host.checked(() => {
            put(lookup(prop(p, "samples"), v(0)), "timestamp_ms", v("0"))
          })
          |> ignore
          @host.checked(() => {
            put(
              lookup(prop(p, "samples"), v(1)),
              "timestamp_ms",
              v("9223372036854775807"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(lookup(prop(p, "samples"), v(1)), "connected", v(false))
          })
          |> ignore
          @host.checked(() => {
            put(lookup(prop(p, "samples"), v(1)), "segment", v(1))
          })
          |> ignore
          @host.checked(() => {
            put(
              lookup(prop(p, "samples"), v(0)),
              "values",
              sequence([
                v(-number(prop(global_value("Number"), "MAX_VALUE"))),
                v(5),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              lookup(prop(p, "samples"), v(1)),
              "values",
              sequence([prop(global_value("Number"), "MAX_VALUE"), v(5)]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              lookup(prop(p, "channels"), v(0)),
              "minimum",
              v(-number(prop(global_value("Number"), "MAX_VALUE"))),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              lookup(prop(p, "channels"), v(0)),
              "maximum",
              prop(global_value("Number"), "MAX_VALUE"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(lookup(prop(p, "channels"), v(1)), "minimum", v(5))
          })
          |> ignore
          @host.checked(() => {
            put(lookup(prop(p, "channels"), v(1)), "maximum", v(5))
          })
          |> ignore
          let h : V = @host.checked(() => harness())
          wait(() => {
            call(h, "load", [call(global_value("JSON"), "stringify", [p])])
          })
          |> ignore
          wait(() => call(h, "click", [v("pin")])) |> ignore
          wait(() => call(h, "click", [v("next")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [v("9223372036854775807 ms"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("difference outside representable range"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                prop(call(h, "el", [v("measurement")]), "textContent"),
                make(global_value("RegExp"), [v("Infinity|NaN"), v("")]),
              ],
            )
          })
          |> ignore
          wait(() => call(h, "click", [v("pin")])) |> ignore
          wait(() => call(h, "click", [v("prev")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [v("-9223372036854775807 ms"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("channel")]), "value", v("1"))
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("channel")]), "dispatch", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("measurement")]), "textContent"),
              make(global_value("RegExp"), [
                v("reference 5; current 5; difference 0"),
                v(""),
              ]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "actual native CLI projection enters mounted loader, selects channels and exact observations",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness())
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("next")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(prop(h, "launcher"), "dispatch", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "dialog"), "open"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "load", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("details")]), "textContent"),
              make(global_value("RegExp"), [v("9007199254740993"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("next")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("details")]), "textContent"),
              make(global_value("RegExp"), [v("9007199254741093"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("prev")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("details")]), "textContent"),
              make(global_value("RegExp"), [v("9007199254740993"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("channel")]), "value", v("1"))
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("channel")]), "dispatch", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("details")]), "textContent"),
              make(global_value("RegExp"), [v("temperature.c: 22 °C"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("exact")]), "value", v("9007199254742993"))
          })
          |> ignore
          wait(() => call(h, "click", [v("seek")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("cursor")]), "value"),
              v("4"),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("exact")]), "value", v("9007199254742994"))
          })
          |> ignore
          wait(() => call(h, "click", [v("seek")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("No exact"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("cursor")]), "value"),
              v("4"),
            ])
          })
          |> ignore
          @host.checked(() => put(call(h, "el", [v("cursor")]), "value", v("5")))
          |> ignore
          wait(() => {
            call(call(h, "el", [v("cursor")]), "dispatch", [v("input")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("next")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "mounted inclusive windows, empty window, invalid window and full projection recovery",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness())
          wait(() => call(h, "load", [])) |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("start")]), "value", v("9007199254741093"))
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("end")]), "value", v("9007199254741493"))
          })
          |> ignore
          wait(() => call(h, "click", [v("window")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("3 recorded"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("details")]), "textContent"),
              make(global_value("RegExp"), [v("Source sample index: 1"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("start")]), "value", v("9007199254741494"))
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("end")]), "value", v("9007199254742992"))
          })
          |> ignore
          wait(() => call(h, "click", [v("window")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("plot")]), "innerHTML"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("seek")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("No observations"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => put(call(h, "el", [v("start")]), "value", v("9")))
          |> ignore
          @host.checked(() => put(call(h, "el", [v("end")]), "value", v("2")))
          |> ignore
          wait(() => call(h, "click", [v("window")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("must not exceed"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reset")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("6 recorded"), v("")]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "gaps disconnected, one point/constants centered, precise nearby timestamps and extremes finite",
      ),
      v(() => {
        let p : V = invoke(
          prop(prop(api_bindings, "dependency_3"), "inspectTelemetryProjection"),
          [fixture_text.val],
        )
        let svg : V = invoke(
          prop(prop(api_bindings, "dependency_3"), "telemetrySVG"),
          [prop(p, "samples"), lookup(prop(p, "channels"), v(0)), v(0), v(0)],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            fallback(
              call(svg, "match", [
                make(global_value("RegExp"), [v("<line "), v("g")]),
              ]),
              () => sequence([]),
            ),
            "length",
          ),
          v(4),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            fallback(
              call(svg, "match", [
                make(global_value("RegExp"), [v("<rect "), v("g")]),
              ]),
              () => sequence([]),
            ),
            "length",
          ),
          v(1),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          svg,
          make(global_value("RegExp"), [v("1500 ms"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          svg,
          make(global_value("RegExp"), [v("9007199254740993"), v("")]),
        ])
        |> ignore
        let samples : V = sequence([
          merge([
            obj([]),
            lookup(prop(p, "samples"), v(0)),
            obj([
              ("values", sequence([prop(global_value("Number"), "MAX_VALUE")])),
            ]),
          ]),
          merge([
            obj([]),
            lookup(prop(p, "samples"), v(1)),
            obj([
              ("timestamp_ms", v("9007199254740994")),
              (
                "values",
                sequence([v(-number(prop(global_value("Number"), "MAX_VALUE")))]),
              ),
            ]),
          ]),
        ])
        let extreme : V = invoke(
          prop(prop(api_bindings, "dependency_3"), "telemetrySVG"),
          [samples, lookup(prop(p, "channels"), v(0)), v(0), v(0)],
        )
        call(
          prop(prop(api_bindings, "dependency_1"), "default"),
          "doesNotMatch",
          [extreme, make(global_value("RegExp"), [v("NaN|Infinity"), v("")])],
        )
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          extreme,
          make(global_value("RegExp"), [v("cx=\"760\""), v("")]),
        ])
        |> ignore
        let single : V = invoke(
          prop(prop(api_bindings, "dependency_3"), "telemetrySVG"),
          [
            call(samples, "slice", [v(0), v(1)]),
            lookup(prop(p, "channels"), v(0)),
            v(0),
            v(0),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          single,
          make(global_value("RegExp"), [v("constant"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          single,
          make(global_value("RegExp"), [v("cx=\"400\" cy=\"115\""), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "selectTelemetryWindow"),
              [
                p,
                prop(lookup(prop(p, "samples"), v(0)), "timestamp_ms"),
                prop(lookup(prop(p, "samples"), v(0)), "timestamp_ms"),
              ],
            ),
            "length",
          ),
          v(1),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "projection validation rejects malformed formats, timestamps, counts, order, topology and summaries",
      ),
      v(() => {
        for
          mutate in entries(
            sequence([
              v((p : V) => put(p, "format", v("moonrobo.replay.v1"))),
              v((p : V) => {
                put(
                  lookup(prop(p, "samples"), v(0)),
                  "timestamp_ms",
                  v(9007199254740992.0),
                )
              }),
              v((p : V) => put(p, "start_ms", v("-1"))),
              v((p : V) => put(p, "end_ms", v("9223372036854775808"))),
              v((p : V) => put(p, "max_gap_ms", v("0"))),
              v((p : V) => {
                put(
                  lookup(prop(p, "samples"), v(1)),
                  "timestamp_ms",
                  prop(lookup(prop(p, "samples"), v(0)), "timestamp_ms"),
                )
              }),
              v((p : V) => {
                put(lookup(prop(p, "samples"), v(1)), "connected", v(false))
              }),
              v((p : V) => {
                put(lookup(prop(p, "samples"), v(4)), "segment", v(0))
              }),
              v((p : V) => put(p, "gap_count", v(0))),
              v((p : V) => put(p, "source_sample_count", v(5))),
              v((p : V) => {
                put(
                  lookup(prop(p, "samples"), v(2)),
                  "source_sample_index",
                  v(9),
                )
              }),
              v((p : V) => {
                put(lookup(prop(p, "channels"), v(0)), "maximum", v(4))
              }),
              v((p : V) => {
                put(
                  lookup(prop(p, "channels"), v(1)),
                  "channel",
                  prop(lookup(prop(p, "channels"), v(0)), "channel"),
                )
              }),
              v((p : V) => {
                call(prop(lookup(prop(p, "samples"), v(0)), "values"), "pop", [])
              }),
              v((p : V) => put(p, "samples", sequence([]))),
              v((p : V) => {
                put(lookup(prop(p, "channels"), v(0)), "unit_label", v("\n"))
              }),
            ]),
          ) {
          let p : V = invoke(fixture.val, [])
          invoke(mutate, [p]) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_3"),
                  "inspectTelemetryProjection",
                ),
                [call(global_value("JSON"), "stringify", [p])],
              )
            }),
          ])
          |> ignore
        }
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_3"),
                "inspectTelemetryProjection",
              ),
              [v("timestamp_ms,value\n1,2")],
            )
          }),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_3"),
                "inspectTelemetryProjection",
              ),
              [
                call(v(" "), "repeat", [
                  combine(
                    prop(prop(api_bindings, "dependency_3"), "PROJECTION_BYTES"),
                    v(1),
                  ),
                ]),
              ],
            )
          }),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("hostile channel and unit labels remain text or escaped SVG markup"),
      v(() => {
        promise(() => {
          let p : V = @host.checked(() => invoke(fixture.val, []))
          @host.checked(() => {
            put(
              lookup(prop(p, "channels"), v(0)),
              "channel",
              v("<img onerror=\"evil()\">&&"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              lookup(prop(p, "channels"), v(0)),
              "unit_label",
              v("</text><script>evil()</script>"),
            )
          })
          |> ignore
          let h : V = @host.checked(() => harness())
          wait(() => {
            call(h, "load", [call(global_value("JSON"), "stringify", [p])])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(prop(call(h, "el", [v("channel")]), "children"), v(0)),
                "textContent",
              ),
              v(
                string(prop(lookup(prop(p, "channels"), v(0)), "channel")) +
                " (" +
                string(prop(lookup(prop(p, "channels"), v(0)), "unit_label")) +
                ")",
              ),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                prop(call(h, "el", [v("plot")]), "innerHTML"),
                make(global_value("RegExp"), [v("<script>|<img"), v("")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("plot")]), "innerHTML"),
              make(global_value("RegExp"), [v("&lt;img"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("details")]), "textContent"),
              make(global_value("RegExp"), [v("<img"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                prop(prop(h, "root"), "markup"),
                make(global_value("RegExp"), [v("evil"), v("")]),
              ],
            )
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "new selection supersedes stale success and stale failure; oversized reads never start",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness())
          let mut release : V = undef()
          @host.checked(() => {
            put(
              call(h, "el", [v("file")]),
              "files",
              sequence([
                obj([
                  ("size", v(100)),
                  (
                    "text",
                    v(() => {
                      make(global_value("Promise"), [
                        v((resolve : V) => {
                          ({
                            release = resolve
                            release
                          })
                          |> ignore
                          undef()
                        }),
                      ])
                    }),
                  ),
                ]),
              ]),
            )
          })
          |> ignore
          let pending : V = @host.checked(() => {
            call(call(h, "el", [v("file")]), "dispatch", [v("change")])
          })
          wait(() => call(h, "load", [])) |> ignore
          wait(() => call(h, "click", [v("next")])) |> ignore
          @host.checked(() => invoke(release, [fixture_text.val])) |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("cursor")]), "value"),
              v("1"),
            ])
          })
          |> ignore
          let mut reject : V = undef()
          @host.checked(() => {
            put(
              call(h, "el", [v("file")]),
              "files",
              sequence([
                obj([
                  ("size", v(100)),
                  (
                    "text",
                    v(() => {
                      make(global_value("Promise"), [
                        v((__value : V, fail : V) => {
                          ({
                            reject = fail
                            reject
                          })
                          |> ignore
                          undef()
                        }),
                      ])
                    }),
                  ),
                ]),
              ]),
            )
          })
          |> ignore
          let failing : V = @host.checked(() => {
            call(call(h, "el", [v("file")]), "dispatch", [v("change")])
          })
          wait(() => call(h, "load", [])) |> ignore
          @host.checked(() => {
            invoke(reject, [make(global_value("Error"), [v("old failure")])])
          })
          |> ignore
          wait(() => failing) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("6 recorded"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(
              call(h, "el", [v("file")]),
              "files",
              sequence([
                obj([
                  (
                    "size",
                    combine(
                      prop(
                        prop(api_bindings, "dependency_3"),
                        "PROJECTION_BYTES",
                      ),
                      v(1),
                    ),
                  ),
                  (
                    "text",
                    v(() => {
                      return throw_value(
                        make(global_value("Error"), [v("must not read")]),
                      )
                    }),
                  ),
                ]),
              ]),
            )
          })
          |> ignore
          wait(() => call(call(h, "el", [v("file")]), "dispatch", [v("change")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("no larger than"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("next")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "close and Escape invalidate pending reads and clear historical selections",
      ),
      v(() => {
        promise(() => {
          for
            close in entries(
              sequence([
                v((h : V) => call(h, "click", [v("close")])),
                v((h : V) => call(prop(h, "dialog"), "dispatch", [v("cancel")])),
                v((h : V) => call(prop(h, "dialog"), "dispatch", [v("close")])),
              ]),
            ) {
            let h : V = @host.checked(() => harness())
            let mut release : V = undef()
            @host.checked(() => {
              put(
                call(h, "el", [v("file")]),
                "files",
                sequence([
                  obj([
                    ("size", v(100)),
                    (
                      "text",
                      v(() => {
                        make(global_value("Promise"), [
                          v((resolve : V) => {
                            ({
                              release = resolve
                              release
                            })
                            |> ignore
                            undef()
                          }),
                        ])
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            let pending : V = @host.checked(() => {
              call(call(h, "el", [v("file")]), "dispatch", [v("change")])
            })
            wait(() => invoke(close, [h])) |> ignore
            @host.checked(() => invoke(release, [fixture_text.val])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(h, "el", [v("next")]), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(h, "el", [v("plot")]), "innerHTML"), v("")],
              )
            })
            |> ignore
          }
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "production entrypoint mounts review and module has no network or hardware path",
      ),
      v(() => {
        promise(() => {
          let html : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              make(global_value("URL"), [
                v("./index.html"),
                prop(prop(api_bindings, "meta"), "url"),
              ]),
              v("utf8"),
            ])
          })
          let bootstrap : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              make(global_value("URL"), [
                v("./browser/bootstrap/main.mbt"),
                prop(prop(api_bindings, "meta"), "url"),
              ]),
              v("utf8"),
            ])
          })
          let source : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              make(global_value("URL"), [
                v("./telemetry-review.js"),
                prop(prop(api_bindings, "meta"), "url"),
              ]),
              v("utf8"),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              html,
              make(global_value("RegExp"), [
                v("id=\"telemetry-review-open\""),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              bootstrap,
              make(global_value("RegExp"), [
                v("mountTelemetryReview\\\"\\)\\s*,\\s*\\[\\s*obj\\("),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                source,
                make(global_value("RegExp"), [
                  v("\\bfetch\\s*\\(|XMLHttpRequest|WebSocket|\\/api\\/"),
                  v(""),
                ]),
              ],
            )
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "explicit paired channels share exact cursor, gaps and inclusive window with independent units",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness())
          wait(() => call(h, "load", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("compare")]), "value"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                fallback(
                  call(prop(call(h, "el", [v("plot")]), "innerHTML"), "match", [
                    make(global_value("RegExp"), [v("<svg "), v("g")]),
                  ]),
                  () => sequence([]),
                ),
                "length",
              ),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("compare")]), "value", v("1"))
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("compare")]), "dispatch", [v("change")])
          })
          |> ignore
          let plots : V = v(() => {
            call(prop(call(h, "el", [v("plot")]), "innerHTML"), "match", [
              make(global_value("RegExp"), [v("<svg .*?<\\/svg>"), v("g")]),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(plots, []), "length"),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              lookup(invoke(plots, []), v(0)),
              make(global_value("RegExp"), [v("motor.current.a \\(A\\)"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              lookup(invoke(plots, []), v(1)),
              make(global_value("RegExp"), [v("temperature.c \\(°C\\)"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("details")]), "textContent"),
              make(global_value("RegExp"), [
                v("motor.current.a: 1.2 A\\ntemperature.c: 22 °C"),
                v(""),
              ]),
            ])
          })
          |> ignore
          for plot in entries(invoke(plots, [])) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    fallback(
                      call(plot, "match", [
                        make(global_value("RegExp"), [v("<rect "), v("g")]),
                      ]),
                      () => sequence([]),
                    ),
                    "length",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [plot, make(global_value("RegExp"), [v("1500 ms"), v("")])],
              )
            })
            |> ignore
          }
          @host.checked(() => {
            put(call(h, "el", [v("exact")]), "value", v("9007199254742993"))
          })
          |> ignore
          wait(() => call(h, "click", [v("seek")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("details")]), "textContent"),
              make(global_value("RegExp"), [
                v("motor.current.a: 1.1 A\\ntemperature.c: 23.2 °C"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              lookup(
                call(lookup(invoke(plots, []), v(0)), "match", [
                  make(global_value("RegExp"), [v("<path d=\"([^\"]+)"), v("")]),
                ]),
                v(1),
              ),
              lookup(
                call(lookup(invoke(plots, []), v(1)), "match", [
                  make(global_value("RegExp"), [v("<path d=\"([^\"]+)"), v("")]),
                ]),
                v(1),
              ),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("details")]), "textContent"),
              make(global_value("RegExp"), [
                v(
                  "Original segment: 1; connected to prior artifact observation: false",
                ),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("exact")]), "value", v("9007199254742000"))
          })
          |> ignore
          wait(() => call(h, "click", [v("seek")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("No exact"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("cursor")]), "value"),
              v("4"),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("start")]), "value", v("9007199254741093"))
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("end")]), "value", v("9007199254741493"))
          })
          |> ignore
          wait(() => call(h, "click", [v("window")])) |> ignore
          for plot in entries(invoke(plots, [])) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  plot,
                  make(global_value("RegExp"), [
                    v("9007199254741093 → 9007199254741493"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    fallback(
                      call(plot, "match", [
                        make(global_value("RegExp"), [v("<circle "), v("g")]),
                      ]),
                      () => sequence([]),
                    ),
                    "length",
                  ),
                  v(3),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "doesNotMatch",
                [plot, make(global_value("RegExp"), [v("<rect "), v("")])],
              )
            })
            |> ignore
          }
          wait(() => call(h, "click", [v("next")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("details")]), "textContent"),
              make(global_value("RegExp"), [
                v("motor.current.a: 3.2 A\\ntemperature.c: 23 °C"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("start")]), "value", v("9007199254741494"))
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("end")]), "value", v("9007199254742992"))
          })
          |> ignore
          wait(() => call(h, "click", [v("window")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("plot")]), "innerHTML"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("next")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reset")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(plots, []), "length"),
              v(2),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "channel switching removes duplicate comparison, and one-channel or replacement files reset it",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness())
          wait(() => call(h, "load", [])) |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("compare")]), "value", v("1"))
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("compare")]), "dispatch", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("channel")]), "value", v("1"))
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("channel")]), "dispatch", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("compare")]), "value"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(prop(call(h, "el", [v("compare")]), "children"), v(2)),
                "disabled",
              ),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("compare")]), "value", v("0"))
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("compare")]), "dispatch", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("details")]), "textContent"),
              make(global_value("RegExp"), [
                v("temperature.c: 22 °C\\nmotor.current.a: 1.2 A"),
                v(""),
              ]),
            ])
          })
          |> ignore
          wait(() => call(h, "load", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("compare")]), "value"),
              v(""),
            ])
          })
          |> ignore
          let p : V = @host.checked(() => invoke(fixture.val, []))
          @host.checked(() => call(prop(p, "channels"), "pop", [])) |> ignore
          @host.checked(() => {
            call(prop(p, "samples"), "forEach", [
              v((s : V) => call(prop(s, "values"), "pop", [])),
            ])
          })
          |> ignore
          wait(() => {
            call(h, "load", [call(global_value("JSON"), "stringify", [p])])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("compare")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                fallback(
                  call(prop(call(h, "el", [v("plot")]), "innerHTML"), "match", [
                    make(global_value("RegExp"), [v("<svg "), v("g")]),
                  ]),
                  () => sequence([]),
                ),
                "length",
              ),
              v(1),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("close")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(call(h, "el", [v("compare")]), "children"), "length"),
              v(0),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "production stylesheet stacks full-width plots and keeps narrow-screen scrolling",
      ),
      v(() => {
        promise(() => {
          let css : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              make(global_value("URL"), [
                v("./styles.css"),
                prop(prop(api_bindings, "meta"), "url"),
              ]),
              v("utf8"),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              css,
              make(global_value("RegExp"), [
                v(
                  "#tr-plot svg \\{ display: block; width: 100%; height: auto; min-width: 600px; \\}",
                ),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              css,
              make(global_value("RegExp"), [
                v("#tr-plot svg \\+ svg \\{ margin-top: 1rem; \\}"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              css,
              make(global_value("RegExp"), [
                v("#tr-plot \\{ overflow-x: auto; \\}"),
                v(""),
              ]),
            ])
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
