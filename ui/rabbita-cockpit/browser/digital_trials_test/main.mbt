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
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  type_name,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
#export_name("base__Element__Object__0")
pub fn element_init(receiver : V) -> V {
  put(receiver, "listeners", make(global_value("Map"), [])) |> ignore
  put(receiver, "value", v("")) |> ignore
  put(receiver, "textContent", v("")) |> ignore
  put(receiver, "dataset", obj([])) |> ignore
  put(receiver, "attributes", make(global_value("Map"), [])) |> ignore
  put(receiver, "disabled", v(false)) |> ignore
  put(receiver, "files", sequence([])) |> ignore
  put(receiver, "open", v(false)) |> ignore
  undef()
}

///|
#export_name("method__Element__addEventListener__2")
pub fn element_add_event_listener(
  receiver : V,
  type_value : V,
  listener : V,
) -> V {
  let listeners : V = fallback(
    call(prop(receiver, "listeners"), "get", [type_value]),
    () => sequence([]),
  )
  call(listeners, "push", [listener]) |> ignore
  call(prop(receiver, "listeners"), "set", [type_value, listeners]) |> ignore
  undef()
}

///|
#export_name("method__Element__setAttribute__2")
pub fn element_set_attribute(receiver : V, key : V, value : V) -> V {
  call(prop(receiver, "attributes"), "set", [key, value]) |> ignore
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
      listener in entries(
        fallback(call(prop(receiver, "listeners"), "get", [type_value]), () => {
          sequence([])
        }),
      ) {
      wait(() => invoke(listener, [obj([("target", receiver)])])) |> ignore
    }
    undef()
  })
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
            let group_1328 : V = arg_0
            let id : V = opt(group_1328, "1")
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
#export_name("get__Root__innerHTML__0")
pub fn root_get_inner_h_t_m_l(receiver : V) -> V {
  return prop(receiver, "markup")
}

///|
#export_name("method__Root__querySelector__1")
pub fn root_query_selector(receiver : V, selector : V) -> V {
  let element : V = call(prop(receiver, "elements"), "get", [
    call(selector, "slice", [v(1)]),
  ])
  call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
    element,
    v("The panel contains " + string(selector)),
  ])
  |> ignore
  return element
}

///|
#export_name("base__Root__Element__0")
pub fn root_init(receiver : V) -> V {
  ignore(element_init(receiver))
  undef()
}

///|
let response : Ref[V] = Ref(undef())

///|
let record : Ref[V] = Ref(undef())

///|
let file : Ref[V] = Ref(undef())

///|
fn harness(arg_0 : V) -> V {
  let responses : V = default_value(arg_0, () => sequence([]))
  let root : V = make(prop(api_bindings, "Root"), [])
  let dialog : V = make(prop(api_bindings, "Element"), [])
  let launcher : V = make(prop(api_bindings, "Element"), [])
  let requests : V = sequence([])
  let downloads : V = sequence([])
  let api : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "mountDigitalTrials"),
    [
      obj([
        ("root", root),
        ("dialog", dialog),
        ("launcher", launcher),
        ("hostUrl", v("https://host.invalid/moonrobo/")),
        ("now", v(() => v(123456))),
        (
          "fetchImpl",
          v((url : V, options : V) => {
            promise(() => {
              @host.checked(() => {
                call(requests, "push", [
                  merge([
                    obj([("url", url)]),
                    options,
                    obj([
                      (
                        "parsedBody",
                        if truthy(prop(options, "body")) {
                          call(global_value("JSON"), "parse", [
                            prop(options, "body"),
                          ])
                        } else {
                          undef()
                        },
                      ),
                    ]),
                  ]),
                ])
              })
              |> ignore
              let next : V = @host.checked(() => call(responses, "shift", []))
              if truthy(
                  @host.checked(() => {
                    call(
                      prop(global_value("Error"), "prototype"),
                      "isPrototypeOf",
                      [next],
                    )
                  }),
                ) {
                return @host.reject(next)
              }
              if truthy(v(same(v(type_name(next)), v("function")))) {
                return @host.checked(() => invoke(next, []))
              }
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "ok",
                  [next, v("Every fetch has an explicitly mocked response")],
                )
              })
              |> ignore
              return next
            })
          }),
        ),
        (
          "download",
          v((payload : V, id : V) => {
            call(downloads, "push", [obj([("payload", payload), ("id", id)])])
          }),
        ),
      ]),
    ],
  )
  let el : V = v((id : V) => {
    call(root, "querySelector", [v("#dt-" + string(id))])
  })
  let fill : V = v((id : V, value : V) => {
    promise(() => {
      @host.checked(() => put(invoke(el, [id]), "value", value)) |> ignore
      wait(() => call(invoke(el, [id]), "dispatch", [v("input")])) |> ignore
      undef()
    })
  })
  let choose : V = v((kind : V, selected : V) => {
    promise(() => {
      @host.checked(() => {
        put(
          invoke(el, [v(string(kind) + "-file")]),
          "files",
          if truthy(selected) {
            sequence([selected])
          } else {
            sequence([])
          },
        )
      })
      |> ignore
      wait(() => {
        call(invoke(el, [v(string(kind) + "-file")]), "dispatch", [v("change")])
      })
      |> ignore
      undef()
    })
  })
  let click : V = v((id : V) => {
    promise(() => {
      wait(() => call(invoke(el, [id]), "dispatch", [v("click")])) |> ignore
      wait(() => call(api, "whenIdle", [])) |> ignore
      undef()
    })
  })
  return obj([
    ("root", root),
    ("dialog", dialog),
    ("launcher", launcher),
    ("requests", requests),
    ("downloads", downloads),
    ("api", api),
    ("el", el),
    ("fill", fill),
    ("choose", choose),
    ("click", click),
  ])
}

///|
fn import_draft(h : V) -> V {
  promise(() => {
    wait(() => call(h, "fill", [v("trial-id"), v("trial-1")])) |> ignore
    wait(() => call(h, "fill", [v("session-id"), v("session-1")])) |> ignore
    wait(() => {
      call(h, "choose", [
        v("dossier"),
        invoke(file.val, [v("dossier.json"), v("﻿{ \"envelope\": true }\r\n")]),
      ])
    })
    |> ignore
    wait(() => {
      call(h, "choose", [
        v("result"),
        invoke(file.val, [
          v("result.json"),
          v("{ \"digital\": \"result\" }\r\n"),
        ]),
      ])
    })
    |> ignore
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    response.val = v((payload : V, arg_1 : V) => {
      let status : V = default_value(arg_1, () => v(200))
      obj([
        (
          "ok",
          then_value(v(number(status) >= 200.0), () => v(number(status) < 300.0)),
        ),
        ("status", status),
        ("json", v(() => promise(() => { return payload }))),
      ])
    })
    record.val = v((arg_0 : V, arg_1 : V, arg_2 : V) => {
      let id : V = default_value(arg_0, () => v("trial-1"))
      let revision : V = default_value(arg_1, () => v(1))
      let overrides : V = default_value(arg_2, () => obj([]))
      merge([
        obj([
          (
            "record",
            obj([
              ("contract_id", v("moonrobo.digital-trial.v1")),
              ("revision", revision),
              (
                "import_request",
                obj([
                  ("trial_id", id),
                  ("session_id", v("session-1")),
                  ("dossier_text", v("envelope")),
                  ("result_text", v("result")),
                ]),
              ),
              (
                "binding",
                obj([
                  ("trial_id", id),
                  ("attempt_id", v("attempt-frozen-1")),
                  ("calibration", absent),
                ]),
              ),
              ("events", sequence([])),
            ]),
          ),
          ("state", v("unknown")),
          ("digital_result_state", v("digital-ready")),
          ("binding_state", v("unknown")),
          ("acknowledgement_state", v("confirmed")),
          ("physical_execution_allowed", v(false)),
          ("automatic_retry_allowed", v(false)),
          ("blockers", sequence([])),
          ("unknowns", sequence([v("Calibration is absent or unqualified")])),
          ("retention_state", v("pending-book-review")),
        ]),
        overrides,
        obj([]),
      ])
    })
    file.val = v((name : V, text : V) => {
      obj([
        ("name", name),
        (
          "arrayBuffer",
          v(() => {
            promise(() => {
              prop(
                call(make(global_value("TextEncoder"), []), "encode", [text]),
                "buffer",
              )
            })
          }),
        ),
      ])
    })
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "cockpit launcher and bootstrap wire a separate inert panel with no eager fetch",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness(undef()))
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
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              html,
              make(global_value("RegExp"), [
                v("id=\"app\">[\\s\\S]*?<h1>Loading cockpit<\\/h1>"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              html,
              make(global_value("RegExp"), [
                v("id=\"digital-trials-open\""),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              html,
              make(global_value("RegExp"), [
                v("<dialog id=\"digital-trials-dialog\""),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              bootstrap,
              make(global_value("RegExp"), [
                v("mountDigitalTrials\\\"\\)\\s*,\\s*\\[\\s*obj\\("),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("trial-id")]), "value"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("session-id")]), "value"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("review")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("export")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(prop(h, "root"), "markup"),
              make(global_value("RegExp"), [
                v("Simulation records · no robot control"),
                v(""),
              ]),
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
          wait(() => call(h, "click", [v("close")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "dialog"), "open"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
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
        "import sends the exact frozen file strings, IDs, and only the inert endpoint",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(sequence([invoke(response.val, [invoke(record.val, [])])]))
          })
          wait(() => import_draft(h)) |> ignore
          wait(() => call(h, "click", [v("import")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(prop(h, "requests"), v(0)), "url"),
              v(
                "https://host.invalid/moonrobo/api/moonrobo/digital-trials/import",
              ),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(prop(h, "requests"), v(0)), "method"),
              v("POST"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(prop(h, "requests"), v(0)), "cache"),
              v("no-store"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(lookup(prop(h, "requests"), v(0)), "parsedBody"),
                obj([
                  ("trial_id", v("trial-1")),
                  ("session_id", v("session-1")),
                  ("dossier_text", v("﻿{ \"envelope\": true }\r\n")),
                  ("result_text", v("{ \"digital\": \"result\" }\r\n")),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("state")]), "textContent"),
              v("Digital-only state: unknown"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("evidence-state")]), "textContent"),
              make(global_value("RegExp"), [
                v("Digital result: digital-ready"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("calibration")]), "textContent"),
              make(global_value("RegExp"), [
                v("Calibration is absent or unqualified"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("revision")]), "textContent"),
              make(global_value("RegExp"), [v("1"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("review")]), "disabled"),
              v(false),
              v(
                "Named notes remain possible without elevating unknown calibration",
              ),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reconcile")]), "disabled"),
              v(true),
              v("Reconciliation cannot resolve missing calibration"),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("empty import and incomplete review are rejected locally"),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(sequence([invoke(response.val, [invoke(record.val, [])])]))
          })
          wait(() => call(h, "click", [v("import")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("Enter a trial ID"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "fill", [v("trial-id"), v("trial-1")])) |> ignore
          wait(() => call(h, "click", [v("import")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("session ID"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "fill", [v("session-id"), v("session-1")]))
          |> ignore
          wait(() => call(h, "click", [v("import")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("Choose both"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(0),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          wait(() => call(h, "fill", [v("event-id"), v("note-1")])) |> ignore
          wait(() => call(h, "fill", [v("reviewer"), v("Alice")])) |> ignore
          wait(() => call(h, "click", [v("review")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [
                v("reviewer name and a review note"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(1),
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
        "network loss keeps draft, marks uncertainty, and requires explicit re-open without retry",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                make(global_value("Error"), [v("Connection lost")]),
                invoke(response.val, [invoke(record.val, [v("trial-1"), v(3)])]),
                invoke(response.val, [invoke(record.val, [v("trial-1"), v(4)])]),
              ]),
            )
          })
          wait(() => import_draft(h)) |> ignore
          wait(() => call(h, "fill", [v("reviewer"), v("Named reviewer")]))
          |> ignore
          wait(() => {
            call(h, "fill", [
              v("note"),
              v("Keep this exact draft.\nSecond line."),
            ])
          })
          |> ignore
          wait(() => call(h, "fill", [v("event-id"), v("review-event-1")]))
          |> ignore
          wait(() => call(h, "click", [v("import")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("import")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("review")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(call(h, "el", [v("state")]), "dataset"), "state"),
              v("unknown"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("No automatic retry"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("close")])) |> ignore
          wait(() => call(prop(h, "launcher"), "dispatch", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("note")]), "value"),
              v("Keep this exact draft.\nSecond line."),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(prop(call(h, "el", [v("dossier-file")]), "files"), v(0)),
                "name",
              ),
              v("dossier.json"),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("import")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(1),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(prop(h, "requests"), v(1)), "method"),
              v("GET"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("review")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("review")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(3),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(lookup(prop(h, "requests"), v(2)), "parsedBody"),
                obj([
                  ("trial_id", v("trial-1")),
                  ("expected_revision", v(3)),
                  ("event_id", v("review-event-1")),
                  ("kind", v("review")),
                  ("proof_text", v("")),
                  ("reviewer", v("Named reviewer")),
                  ("note", v("Keep this exact draft.\nSecond line.")),
                  ("now_ms", v("123456")),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [
                v("No authority was granted"),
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
        "HTTP conflict preserves files and review draft and blocks stale event repetition",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [invoke(record.val, [])]),
                invoke(response.val, [
                  obj([
                    ("code", v("digital-trial-event-unconfirmed")),
                    ("path", v("trial-1")),
                    ("message", v("stale revision")),
                  ]),
                  v(409),
                ]),
                invoke(response.val, [
                  obj([("message", v("unavailable"))]),
                  v(503),
                ]),
              ]),
            )
          })
          wait(() => import_draft(h)) |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          wait(() => call(h, "fill", [v("event-id"), v("review-1")])) |> ignore
          wait(() => call(h, "fill", [v("reviewer"), v("A. Reviewer")]))
          |> ignore
          wait(() => call(h, "fill", [v("note"), v("Do not erase.")])) |> ignore
          wait(() => call(h, "click", [v("review")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("409.*stale revision"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("note")]), "value"),
              v("Do not erase."),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("review")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(3),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("review")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("note")]), "value"),
              v("Do not erase."),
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
        "lost acknowledgement and manual reconciliation stay on the same attempt",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [
                  invoke(record.val, [
                    v("trial-1"),
                    v(1),
                    obj([
                      ("state", v("digital-ready")),
                      ("binding_state", v("matched")),
                    ]),
                  ]),
                ]),
                invoke(response.val, [
                  invoke(record.val, [
                    v("trial-1"),
                    v(2),
                    obj([("acknowledgement_state", v("unknown"))]),
                  ]),
                ]),
                invoke(response.val, [invoke(record.val, [v("trial-1"), v(3)])]),
              ]),
            )
          })
          wait(() => call(h, "fill", [v("trial-id"), v("trial-1")])) |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          wait(() => call(h, "fill", [v("event-id"), v("lost-1")])) |> ignore
          wait(() => {
            call(h, "fill", [
              v("note"),
              v("The inert import acknowledgement was lost."),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("lost-ack")])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(lookup(prop(h, "requests"), v(1)), "parsedBody"),
                obj([
                  ("trial_id", v("trial-1")),
                  ("expected_revision", v(1)),
                  ("event_id", v("lost-1")),
                  ("kind", v("lost-ack")),
                  ("proof_text", v("")),
                  ("reviewer", v("")),
                  ("note", v("The inert import acknowledgement was lost.")),
                  ("now_ms", v("123456")),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(call(h, "el", [v("state")]), "dataset"), "state"),
              v("unknown"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("lost-ack")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [
                v("inert import acknowledgement"),
                v(""),
              ]),
            ])
          })
          |> ignore
          wait(() => call(h, "fill", [v("event-id"), v("proof-1")])) |> ignore
          wait(() => call(h, "click", [v("reconcile")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("exact frozen result"), v("")]),
            ])
          })
          |> ignore
          wait(() => {
            call(h, "choose", [
              v("proof"),
              invoke(file.val, [
                v("original-result.json"),
                v("﻿{ \"frozen\": true }\r\n"),
              ]),
            ])
          })
          |> ignore
          wait(() => call(h, "fill", [v("reviewer"), v("Proof reviewer")]))
          |> ignore
          wait(() => {
            call(h, "fill", [
              v("note"),
              v("Compared the exact frozen result for this attempt."),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reconcile")])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(lookup(prop(h, "requests"), v(2)), "parsedBody"),
                obj([
                  ("trial_id", v("trial-1")),
                  ("expected_revision", v(2)),
                  ("event_id", v("proof-1")),
                  ("kind", v("reconcile")),
                  ("proof_text", v("﻿{ \"frozen\": true }\r\n")),
                  ("reviewer", v("Proof reviewer")),
                  (
                    "note",
                    v("Compared the exact frozen result for this attempt."),
                  ),
                  ("now_ms", v("123456")),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("state")]), "textContent"),
              v("Digital-only state: unknown"),
              v("Reconciliation must not clear absent calibration locally"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(prop(h, "requests"), "every", [
                v((arg_0 : V) => {
                  let group_10964 : V = arg_0
                  let url : V = prop(group_10964, "url")
                  call(url, "includes", [v("/digital-trials/")])
                }),
              ]),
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
        "a rejected reconciliation leaves the frozen proof selected and never retries",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [
                  invoke(record.val, [
                    v("trial-1"),
                    v(2),
                    obj([("acknowledgement_state", v("unknown"))]),
                  ]),
                ]),
                invoke(response.val, [
                  obj([("error", v("proof mismatch"))]),
                  v(400),
                ]),
              ]),
            )
          })
          wait(() => call(h, "fill", [v("trial-id"), v("trial-1")])) |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          wait(() => call(h, "fill", [v("event-id"), v("proof-1")])) |> ignore
          wait(() => call(h, "fill", [v("reviewer"), v("Proof reviewer")]))
          |> ignore
          wait(() => {
            call(h, "fill", [v("note"), v("Check this candidate proof.")])
          })
          |> ignore
          wait(() => {
            call(h, "choose", [
              v("proof"),
              invoke(file.val, [v("wrong.json"), v("{ \"wrong\": true }")]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reconcile")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("proof mismatch"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(prop(call(h, "el", [v("proof-file")]), "files"), v(0)),
                "name",
              ),
              v("wrong.json"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reconcile")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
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
        "re-open safely encodes IDs and changing the ID discards the previous inspection only",
      ),
      v(() => {
        promise(() => {
          let id : V = v("trial /?query#fragment")
          let h : V = @host.checked(() => {
            harness(
              sequence([invoke(response.val, [invoke(record.val, [id])])]),
            )
          })
          wait(() => call(h, "fill", [v("trial-id"), id])) |> ignore
          wait(() => call(h, "fill", [v("note"), v("Keep draft")])) |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(prop(h, "requests"), v(0)), "url"),
              v(
                "https://host.invalid/moonrobo/api/moonrobo/digital-trials/" +
                string(invoke(global_value("encodeURIComponent"), [id])),
              ),
            ])
          })
          |> ignore
          wait(() => call(h, "fill", [v("trial-id"), v("another-trial")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("export")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("review")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("inspection")]), "textContent"),
              make(global_value("RegExp"), [v("No host record"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("note")]), "value"),
              v("Keep draft"),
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
        "mismatched records, invalid revisions, and absent records are not trusted",
      ),
      v(() => {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_3"), "inspectDigitalTrial"),
              [invoke(record.val, [v("different")]), v("trial-1")],
            )
          }),
          make(global_value("RegExp"), [v("different trial"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_3"), "inspectDigitalTrial"),
              [invoke(record.val, [v("trial-1"), v("1")]), v("trial-1")],
            )
          }),
          make(global_value("RegExp"), [v("revision"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_3"), "inspectDigitalTrial"),
              [invoke(record.val, [v("trial-1"), v(-1.0)]), v("trial-1")],
            )
          }),
          make(global_value("RegExp"), [v("revision"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_3"), "inspectDigitalTrial"),
              [obj([]), v("trial-1")],
            )
          }),
          make(global_value("RegExp"), [v("no digital-trial record"), v("")]),
        ])
        |> ignore
        let wrong_contract : V = invoke(record.val, [])
        put(prop(wrong_contract, "record"), "contract_id", v("other-contract"))
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_3"), "inspectDigitalTrial"),
              [wrong_contract, v("trial-1")],
            )
          }),
          make(global_value("RegExp"), [v("unsupported"), v("")]),
        ])
        |> ignore
        let wrong_binding : V = invoke(record.val, [])
        put(
          prop(prop(wrong_binding, "record"), "binding"),
          "trial_id",
          v("different"),
        )
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_3"), "inspectDigitalTrial"),
              [wrong_binding, v("trial-1")],
            )
          }),
          make(global_value("RegExp"), [v("different trial"), v("")]),
        ])
        |> ignore
        let inspection : V = invoke(
          prop(prop(api_bindings, "dependency_3"), "inspectDigitalTrial"),
          [
            invoke(record.val, [
              v("trial-1"),
              v(1),
              obj([
                ("state", v("physically-ready")),
                ("physical_execution_allowed", v(true)),
              ]),
            ]),
            v("trial-1"),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(inspection, "state"),
          v("unknown"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(inspection, "physicalAuthority"),
          v(false),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "server content is rendered as text; digital-ready remains explicitly digital-only",
      ),
      v(() => {
        promise(() => {
          let warning : V = v("<img src=x onerror=\"alert(1)\">")
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [
                  invoke(record.val, [
                    v("trial-1"),
                    v(8),
                    obj([
                      ("state", v("digital-ready")),
                      ("unknowns", sequence([warning])),
                    ]),
                  ]),
                ]),
              ]),
            )
          })
          wait(() => call(h, "fill", [v("trial-id"), v("trial-1")])) |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("state")]), "textContent"),
              v("Digital-only state: digital-ready"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("inspection")]), "textContent"),
              make(global_value("RegExp"), [v("<img"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("calibration")]), "textContent"),
              make(global_value("RegExp"), [v("<img"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(prop(prop(h, "root"), "markup"), "includes", [warning]),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(prop(h, "root"), "markup"),
              make(global_value("RegExp"), [
                v("Simulation records · no robot control"),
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
        "export downloads the complete host response and keeps Book retention pending",
      ),
      v(() => {
        promise(() => {
          let exported : V = obj([
            ("contract_id", v("moonrobo.digital-incident-export.v1")),
            (
              "submission",
              obj([("product_id", v("moonrobo")), ("outcome_id", v("trial-1"))]),
            ),
            (
              "evidence",
              sequence([
                obj([
                  ("reference_id", v("result-1")),
                  ("text", v("frozen exact text")),
                  ("digest", v("digest")),
                ]),
              ]),
            ),
            ("retention_state", v("pending-book-review")),
            ("physical_execution_allowed", v(false)),
          ])
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [invoke(record.val, [])]),
                invoke(response.val, [exported]),
              ]),
            )
          })
          wait(() => call(h, "fill", [v("trial-id"), v("trial-1")])) |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          wait(() => call(h, "click", [v("export")])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(lookup(prop(h, "requests"), v(1)), "parsedBody"),
                obj([("trial_id", v("trial-1"))]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(prop(lookup(prop(h, "requests"), v(1)), "url"), "endsWith", [
                v("/digital-trials/export"),
              ]),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(h, "downloads"),
                sequence([obj([("payload", exported), ("id", v("trial-1"))])]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("export-status")]), "textContent"),
              make(global_value("RegExp"), [
                v("retention remains pending"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("export-status")]), "textContent"),
              make(global_value("RegExp"), [v("no Book acknowledgement"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                call(global_value("JSON"), "parse", [
                  prop(call(h, "el", [v("export-preview")]), "textContent"),
                ]),
                exported,
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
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
      v("download helper emits JSON and releases its temporary link"),
      v(() => {
        promise(() => {
          let mut blob : V = undef()
          let clicks : V = sequence([])
          let removed : V = sequence([])
          let revoked : V = sequence([])
          let link : V = @host.checked(() => {
            obj([
              (
                "click",
                invoke(v(@host.bound_method), [
                  v((receiver : V) => {
                    call(clicks, "push", [prop(receiver, "download")]) |> ignore
                    undef()
                  }),
                ]),
              ),
              (
                "remove",
                v(() => {
                  call(removed, "push", [v(true)]) |> ignore
                  undef()
                }),
              ),
            ])
          })
          let document : V = @host.checked(() => {
            obj([
              (
                "createElement",
                v((tag : V) => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [tag, v("a")],
                  )
                  |> ignore
                  return link
                }),
              ),
              (
                "body",
                obj([
                  (
                    "appendChild",
                    v((value : V) => {
                      call(
                        prop(prop(api_bindings, "dependency_1"), "default"),
                        "equal",
                        [value, link],
                      )
                    }),
                  ),
                ]),
              ),
            ])
          })
          let url : V = @host.checked(() => {
            obj([
              (
                "createObjectURL",
                v((value : V) => {
                  ({
                    blob = value
                    blob
                  })
                  |> ignore
                  return v("blob:local")
                }),
              ),
              (
                "revokeObjectURL",
                v((value : V) => {
                  call(revoked, "push", [value]) |> ignore
                  undef()
                }),
              ),
            ])
          })
          @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_3"), "downloadTrialExport"),
              [
                obj([("retention_state", v("pending-book-review"))]),
                v("../trial/name"),
                document,
                url,
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(blob, "type"),
              v("application/json"),
            ])
          })
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(global_value("JSON"), "parse", [
                wait(() => call(blob, "text", [])),
              ]),
              obj([("retention_state", v("pending-book-review"))]),
            ],
          )
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                clicks,
                sequence([v("digital-trial-___trial_name-pending-book.json")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [removed, sequence([v(true)])],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [revoked, sequence([v("blob:local")])],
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
        "a malformed export cannot produce a download or retention acknowledgement",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [invoke(record.val, [])]),
                invoke(response.val, [
                  obj([
                    ("retention_state", v("retained")),
                    ("physical_execution_allowed", v(true)),
                  ]),
                ]),
              ]),
            )
          })
          wait(() => call(h, "fill", [v("trial-id"), v("trial-1")])) |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          wait(() => call(h, "click", [v("export")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "downloads"), "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [
                v("No download or Book acknowledgement"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("export-status")]), "textContent"),
              make(global_value("RegExp"), [v("pending"), v("")]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("failed re-open does not leave an earlier revision actionable"),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [invoke(record.val, [])]),
                make(global_value("Error"), [v("Read disconnected")]),
              ]),
            )
          })
          wait(() => call(h, "fill", [v("trial-id"), v("trial-1")])) |> ignore
          wait(() => call(h, "fill", [v("note"), v("Keep the review draft")]))
          |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("review")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("review")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("export")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(call(h, "el", [v("state")]), "dataset"), "state"),
              v("unknown"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("note")]), "value"),
              v("Keep the review draft"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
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
        "the host requires an explanation for loss and a named reviewer for proof",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [invoke(record.val, [])]),
                invoke(response.val, [
                  invoke(record.val, [
                    v("trial-1"),
                    v(2),
                    obj([("acknowledgement_state", v("unknown"))]),
                  ]),
                ]),
              ]),
            )
          })
          wait(() => call(h, "fill", [v("trial-id"), v("trial-1")])) |> ignore
          wait(() => call(h, "fill", [v("event-id"), v("event-1")])) |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          wait(() => call(h, "click", [v("lost-ack")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("explanation"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reopen")])) |> ignore
          wait(() => {
            call(h, "choose", [
              v("proof"),
              invoke(file.val, [v("proof.json"), v("{}")]),
            ])
          })
          |> ignore
          wait(() => call(h, "fill", [v("note"), v("Exact bytes checked")]))
          |> ignore
          wait(() => call(h, "click", [v("reconcile")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("reviewer name"), v("")]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("exact-file reading preserves BOM and CRLF and rejects invalid UTF-8"),
      v(() => {
        promise(() => {
          let content : V = v("﻿{ \"value\": \"🛰\" }\r\n")
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_3"), "readExactTrialFile"),
                [invoke(file.val, [v("file.json"), content])],
              )
            }),
            content,
          ])
          |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "readExactTrialFile"),
                  [
                    obj([
                      (
                        "arrayBuffer",
                        v(() => {
                          promise(() => {
                            prop(
                              call(global_value("Uint8Array"), "from", [
                                sequence([v(255), v(254)]),
                              ]),
                              "buffer",
                            )
                          })
                        }),
                      ),
                    ]),
                  ],
                ),
                make(global_value("RegExp"), [v("encoded data"), v("")]),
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
      v("invalid or deselected files cannot reuse a previously loaded payload"),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness(undef()))
          wait(() => import_draft(h)) |> ignore
          wait(() => {
            call(h, "choose", [
              v("result"),
              obj([
                ("name", v("bad.json")),
                (
                  "arrayBuffer",
                  v(() => {
                    promise(() => {
                      prop(
                        call(global_value("Uint8Array"), "from", [
                          sequence([v(255)]),
                        ]),
                        "buffer",
                      )
                    })
                  }),
                ),
              ]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("import")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("Choose both"), v("")]),
            ])
          })
          |> ignore
          wait(() => {
            call(h, "choose", [
              v("result"),
              invoke(file.val, [v("valid.json"), v("{}")]),
            ])
          })
          |> ignore
          wait(() => call(h, "choose", [v("result"), absent])) |> ignore
          wait(() => call(h, "click", [v("import")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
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
        "busy requests prevent a second action without clearing editable drafts",
      ),
      v(() => {
        promise(() => {
          let mut release : V = undef()
          let h : V = @host.checked(() => {
            harness(
              sequence([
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
              ]),
            )
          })
          wait(() => import_draft(h)) |> ignore
          let pending : V = @host.checked(() => call(h, "click", [v("import")]))
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("import")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("trial-id")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(prop(prop(h, "root"), "attributes"), "get", [v("aria-busy")]),
              v("true"),
            ])
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("import")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(release, [invoke(response.val, [invoke(record.val, [])])])
          })
          |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("trial-id")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("session-id")]), "value"),
              v("session-1"),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("a slow earlier file read never replaces the newest chosen result"),
      v(() => {
        promise(() => {
          let mut release : V = undef()
          let h : V = @host.checked(() => {
            harness(sequence([invoke(response.val, [invoke(record.val, [])])]))
          })
          wait(() => import_draft(h)) |> ignore
          let old_read : V = @host.checked(() => {
            call(h, "choose", [
              v("result"),
              obj([
                ("name", v("old.json")),
                (
                  "arrayBuffer",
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
            ])
          })
          wait(() => {
            call(h, "choose", [
              v("result"),
              invoke(file.val, [v("new.json"), v("{\"new\":true}\n")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("import")]), "disabled"),
              v(true),
              v("Wait for outstanding reads without sending either draft"),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(release, [
              prop(
                call(make(global_value("TextEncoder"), []), "encode", [
                  v("{\"old\":true}"),
                ]),
                "buffer",
              ),
            ])
          })
          |> ignore
          wait(() => old_read) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("result-file-status")]), "textContent"),
              make(global_value("RegExp"), [v("new.json"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("import")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(lookup(prop(h, "requests"), v(0)), "parsedBody"),
                "result_text",
              ),
              v("{\"new\":true}\n"),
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
