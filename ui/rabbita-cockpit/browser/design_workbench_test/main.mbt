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
  type_name,
  wait,
  promise,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let built : Ref[V] = Ref(undef())

///|
let envelope : Ref[V] = Ref(undef())

///|
let library : Ref[V] = Ref(undef())

///|
let draft_view : Ref[V] = Ref(undef())

///|
let response : Ref[V] = Ref(undef())

///|
#export_name("base__Element__Object__1")
pub fn element_init(receiver : V, input_0 : V) -> V {
  let tag : V = default_value(input_0, () => v(""))
  put(receiver, "tag", tag) |> ignore
  put(receiver, "listeners", make(global_value("Map"), [])) |> ignore
  put(receiver, "value", v("")) |> ignore
  put(receiver, "disabled", v(false)) |> ignore
  put(receiver, "dataset", obj([])) |> ignore
  put(receiver, "textContent", v("")) |> ignore
  put(receiver, "open", v(false)) |> ignore
  put(receiver, "attributes", make(global_value("Map"), [])) |> ignore
  undef()
}

///|
#export_name("get__Element__value__0")
pub fn element_get_value(receiver : V) -> V {
  return prop(receiver, "_value")
}

///|
#export_name("set__Element__value__1")
pub fn element_set_value(receiver : V, value : V) -> V {
  put(
    receiver,
    "_value",
    if truthy(v(same(prop(receiver, "tag"), v("textarea")))) {
      call(invoke(global_value("String"), [value]), "replace", [
        make(global_value("RegExp"), [v("\\r\\n?"), v("g")]),
        v("\n"),
      ])
    } else {
      value
    },
  )
  |> ignore
  undef()
}

///|
#export_name("method__Element__addEventListener__2")
pub fn element_add_event_listener(receiver : V, event : V, fn_value : V) -> V {
  call(prop(receiver, "listeners"), "set", [
    event,
    sequence(
      spread([
        v(
          call(global_value("Array"), "from", [
            fallback(call(prop(receiver, "listeners"), "get", [event]), () => {
              sequence([])
            }),
          ]),
        ),
        sequence([fn_value]),
      ]).cast(),
    ),
  ])
  |> ignore
  undef()
}

///|
#export_name("method__Element__dispatch__1")
pub fn element_dispatch(receiver : V, event : V) -> V {
  promise(() => {
    if truthy(
        then_value(prop(receiver, "disabled"), () => v(same(event, v("click")))),
      ) {
      return undef()
    }
    for
      fn_value in entries(
        fallback(call(prop(receiver, "listeners"), "get", [event]), () => {
          sequence([])
        }),
      ) {
      wait(() => invoke(fn_value, [obj([("target", receiver)])])) |> ignore
    }
    undef()
  })
}

///|
#export_name("method__Element__setAttribute__2")
pub fn element_set_attribute(receiver : V, name : V, value : V) -> V {
  call(prop(receiver, "attributes"), "set", [name, value]) |> ignore
  undef()
}

///|
#export_name("get__Element__selectedOptions__0")
pub fn element_get_selected_options(receiver : V) -> V {
  return call(
    fallback(prop(receiver, "children"), () => sequence([])),
    "filter",
    [v((child : V) => prop(child, "selected"))],
  )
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
#export_name("method__Element__replaceChildren__rest")
pub fn element_replace_children(receiver : V, children : V) -> V {
  put(receiver, "children", children) |> ignore
  put(
    receiver,
    "value",
    fallback(opt(lookup(children, v(0)), "value"), () => v("")),
  )
  |> ignore
  undef()
}

///|
#export_name("base__Root__Element__0")
pub fn root_init(receiver : V) -> V {
  element_init(receiver, undef()) |> ignore
  put(
    receiver,
    "ownerDocument",
    obj([
      (
        "createElement",
        v((tag : V) => make(prop(api_bindings, "Element"), [tag])),
      ),
    ]),
  )
  |> ignore
  undef()
}

///|
#export_name("set__Root__innerHTML__1")
pub fn root_set_inner_h_t_m_l(receiver : V, text : V) -> V {
  put(receiver, "markup", text) |> ignore
  put(
    receiver,
    "elements",
    make(global_value("Map"), [
      call(
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                call(text, "matchAll", [
                  make(global_value("RegExp"), [
                    v("<([a-z]+)\\b[^>]*\\bid=\"([^\"]+)\""),
                    v("g"),
                  ]),
                ]),
              ]),
            ),
          ]).cast(),
        ),
        "map",
        [
          v((arg_0 : V) => {
            let group_2390 : V = arg_0
            let tag : V = opt(group_2390, "1")
            let id : V = opt(group_2390, "2")
            sequence([id, make(prop(api_bindings, "Element"), [tag])])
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
fn harness(arg_0 : V, arg_1 : V) -> V {
  let responses : V = default_value(arg_0, () => sequence([]))
  let confirm_replace : V = default_value(arg_1, () => v(() => v(true)))
  let root : V = make(prop(api_bindings, "Root"), [])
  let dialog : V = make(prop(api_bindings, "Element"), [])
  let launcher : V = make(prop(api_bindings, "Element"), [])
  let requests : V = sequence([])
  let downloads : V = sequence([])
  let api : V = invoke(
    prop(prop(api_bindings, "dependency_6"), "mountDesignWorkbench"),
    [
      obj([
        ("root", root),
        ("dialog", dialog),
        ("launcher", launcher),
        ("confirmReplace", confirm_replace),
        ("hostUrl", v("https://host.invalid/moonrobo/")),
        ("now", v(() => v("2026-10-06T16:00:00Z"))),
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
                        "parsed",
                        call(global_value("JSON"), "parse", [
                          prop(options, "body"),
                        ]),
                      ),
                    ]),
                  ]),
                ])
              })
              |> ignore
              let result_value : V = @host.checked(() => {
                call(responses, "shift", [])
              })
              if truthy(
                  @host.checked(() => {
                    call(
                      prop(global_value("Error"), "prototype"),
                      "isPrototypeOf",
                      [result_value],
                    )
                  }),
                ) {
                return @host.reject(result_value)
              }
              if truthy(v(same(v(type_name(result_value)), v("function")))) {
                return @host.checked(() => invoke(result_value, []))
              }
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "ok",
                  [result_value, v("Explicit response required")],
                )
              })
              |> ignore
              return result_value
            })
          }),
        ),
        (
          "download",
          v((payload : V, id : V, revision : V) => {
            call(downloads, "push", [
              obj([("payload", payload), ("id", id), ("revision", revision)]),
            ])
          }),
        ),
      ]),
    ],
  )
  let el : V = v((id : V) => {
    call(root, "querySelector", [v("#dw-" + string(id))])
  })
  let click : V = v((id : V) => {
    promise(() => {
      wait(() => call(invoke(el, [id]), "dispatch", [v("click")])) |> ignore
      wait(() => call(api, "whenIdle", [])) |> ignore
      undef()
    })
  })
  let fill : V = v((id : V, value : V) => {
    promise(() => {
      @host.checked(() => put(invoke(el, [id]), "value", value)) |> ignore
      wait(() => call(invoke(el, [id]), "dispatch", [v("input")])) |> ignore
      undef()
    })
  })
  let choose : V = v((id : V, value : V) => {
    promise(() => {
      @host.checked(() => put(invoke(el, [id]), "value", value)) |> ignore
      wait(() => call(invoke(el, [id]), "dispatch", [v("change")])) |> ignore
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
    ("click", click),
    ("fill", fill),
    ("choose", choose),
  ])
}

///|
fn select_value(h : V) -> V {
  promise(() => {
    wait(() => call(h, "fill", [v("id"), v("excavation-haul")])) |> ignore
    wait(() => call(h, "fill", [v("revision"), v("r1")])) |> ignore
    undef()
  })
}

///|
fn library_selection(h : V, arg_1 : V) -> V {
  promise(() => {
    let right : V = default_value(arg_1, () => v("r2"))
    wait(() => call(h, "click", [v("catalogue")])) |> ignore
    wait(() => call(h, "choose", [v("left"), v("excavation-haul/r1")]))
    |> ignore
    wait(() => {
      call(h, "choose", [v("right"), v("excavation-haul/" + string(right))])
    })
    |> ignore
    undef()
  })
}

///|
let mr : Ref[V] = Ref(undef())

///|
let practice : Ref[V] = Ref(undef())

///|
let concept_fields : Ref[V] = Ref(undef())

///|
let current_concept : Ref[V] = Ref(undef())

///|
let selected_items : Ref[V] = Ref(undef())

///|
let field_snapshot : Ref[V] = Ref(undef())

///|
let set_concept : Ref[V] = Ref(undef())

///|
fn pick_items(h : V, arg_1 : V, arg_2 : V) -> V {
  promise(() => {
    let mechanisms : V = default_value(arg_1, () => sequence([v("excavator")]))
    let scenarios : V = default_value(arg_2, () => {
      sequence([v("nominal-cycle")])
    })
    for
      element_31284 in entries(
        sequence([
          sequence([v("mechanisms"), mechanisms]),
          sequence([v("scenarios"), scenarios]),
        ]),
      ) {
      let group_31284 : V = element_31284
      let key : V = opt(group_31284, "0")
      let ids : V = opt(group_31284, "1")
      @host.checked(() => {
        call(
          prop(call(h, "el", [combine(v("reuse-"), key)]), "children"),
          "forEach",
          [
            v((option : V) => {
              put(
                option,
                "selected",
                call(ids, "includes", [prop(option, "value")]),
              )
            }),
          ],
        )
      })
      |> ignore
      wait(() => {
        call(call(h, "el", [combine(v("reuse-"), key)]), "dispatch", [
          v("change"),
        ])
      })
      |> ignore
    }
    undef()
  })
}

///|
fn prepare_reuse(h : V) -> V {
  promise(() => {
    wait(() => invoke(set_concept.val, [h])) |> ignore
    wait(() => library_selection(h, undef())) |> ignore
    wait(() => call(h, "click", [v("compare")])) |> ignore
    wait(() => call(h, "choose", [v("reuse-source"), v("right")])) |> ignore
    wait(() => call(h, "choose", [v("reuse-group"), v("both")])) |> ignore
    wait(() => pick_items(h, undef(), undef())) |> ignore
    undef()
  })
}

///|
fn synthetic_draft_response(design : V) -> V {
  let text : V = call(global_value("JSON"), "stringify", [design])
  return obj([
    (
      "draft",
      obj([
        ("contract_id", v("moonrobo.design-draft.v1")),
        ("design_id", prop(design, "design_id")),
        ("revision", prop(design, "revision")),
        ("design_text", text),
        (
          "design_digest",
          combine(
            v("sha256:"),
            call(
              call(
                invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
                  v("sha256"),
                ]),
                "update",
                [text],
              ),
              "digest",
              [v("hex")],
            ),
          ),
        ),
        ("recorded_at", v("2026-10-12T15:00:00Z")),
      ]),
    ),
    ("state", v("draft")),
    ("package", absent),
    ("physical_execution_allowed", v(false)),
  ])
}

///|
let portable_text : Ref[V] = Ref(undef())

///|
let rehash_packet : Ref[V] = Ref(undef())

///|
let altered_portable : Ref[V] = Ref(undef())

///|
let file_for : Ref[V] = Ref(undef())

///|
fn choose_portable(h : V, arg_1 : V) -> V {
  promise(() => {
    let file : V = default_value(arg_1, () => invoke(file_for.val, []))
    @host.checked(() => {
      put(
        call(h, "el", [v("portable-file")]),
        "files",
        if truthy(file) {
          sequence([file])
        } else {
          sequence([])
        },
      )
    })
    |> ignore
    wait(() => {
      call(call(h, "el", [v("portable-file")]), "dispatch", [v("change")])
    })
    |> ignore
    undef()
  })
}

///|
fn portable_preview(h : V, arg_1 : V, arg_2 : V, arg_3 : V) -> V {
  promise(() => {
    let text : V = default_value(arg_1, () => invoke(portable_text.val, []))
    let id : V = default_value(arg_2, () => v("local-rover"))
    let revision : V = default_value(arg_3, () => v("r8"))
    wait(() => choose_portable(h, invoke(file_for.val, [text]))) |> ignore
    wait(() => call(h, "click", [v("portable-inspect")])) |> ignore
    wait(() => call(h, "fill", [v("portable-id"), id])) |> ignore
    wait(() => call(h, "fill", [v("portable-revision"), revision])) |> ignore
    wait(() => call(h, "click", [v("portable-preview")])) |> ignore
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    if !truthy(global_value("crypto")) {
      ignore(
        put(
          global_value("globalThis"),
          "crypto",
          prop(prop(api_bindings, "dependency_3"), "webcrypto"),
        ),
      )
    }
    built.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../../fixtures/design-workbench-built-view.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    envelope.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../../fixtures/design-workbench-simulation-input.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    library.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../../fixtures/design-library-roundtrip.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    draft_view.val = v(() => {
      merge([
        obj([]),
        invoke(global_value("structuredClone"), [built.val]),
        obj([("state", v("draft")), ("package", absent)]),
      ])
    })
    response.val = v((payload : V, arg_1 : V) => {
      let status : V = default_value(arg_1, () => v(200))
      obj([
        ("ok", v(same(status, v(200)))),
        ("status", status),
        ("json", v(() => promise(() => { return payload }))),
      ])
    })
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R8 actual producer package verifies every source and exact robot binding",
      ),
      v(() => {
        promise(() => {
          let packet : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_6"), "inspectSimulationInput"),
              [envelope.val, v("excavation-haul"), v("r1")],
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(packet, "sources"), "length"),
              v(8),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(built.val, "package"), envelope.val],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                call(global_value("JSON"), "parse", [
                  prop(
                    call(prop(packet, "sources"), "find", [
                      v((s : V) => {
                        v(
                          same(
                            prop(s, "artifact_ref"),
                            prop(packet, "integration_receipt_ref"),
                          ),
                        )
                      }),
                    ]),
                    "text",
                  ),
                ]),
                "operation_id",
              ),
              v("robot.integrate-digital-model"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(packet, "robot_artifact"), "physical_transport_enabled"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              call(prop(packet, "limitations"), "join", [v(" ")]),
              make(global_value("RegExp"), [v("not general CAD"), v("")]),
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
        "R8 cockpit wires the bounded editor with no eager fetch and accessible controls",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness(undef(), undef()))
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
                v("id=\"design-workbench-open\""),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              bootstrap,
              make(global_value("RegExp"), [
                v("mountDesignWorkbench\\\"\\)\\s*,\\s*\\[\\s*obj\\("),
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
              prop(call(h, "el", [v("build")]), "disabled"),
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
              make(global_value("RegExp"), [v("simulation only"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(prop(h, "root"), "markup"),
              make(global_value("RegExp"), [
                v(
                  "Concept preview only\\. Validate dynamics and mission outcomes in simulation\\.",
                ),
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
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => call(h, "fill", [v("name"), v("My draft")])) |> ignore
          wait(() => call(h, "click", [v("close")])) |> ignore
          wait(() => call(prop(h, "launcher"), "dispatch", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("name")]), "value"),
              v("My draft"),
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
        "R8 full editor save build export path consumes actual producer responses",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [invoke(draft_view.val, [])]),
                invoke(response.val, [built.val]),
                invoke(response.val, [envelope.val]),
              ]),
              undef(),
            )
          })
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => call(h, "click", [v("save")])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(lookup(prop(h, "requests"), v(0)), "parsed"),
                obj([
                  (
                    "design",
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_6"),
                        "excavationDraft",
                      ),
                      [],
                    ),
                  ),
                  ("recorded_at", v("2026-10-06T16:00:00Z")),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("build")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(lookup(prop(h, "requests"), v(1)), "parsed"),
                "expected_digest",
              ),
              prop(prop(built.val, "draft"), "design_digest"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("export")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("export")])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(h, "downloads"),
                sequence([
                  obj([
                    ("payload", envelope.val),
                    ("id", v("excavation-haul")),
                    ("revision", v("r1")),
                  ]),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("export-status")]), "textContent"),
              make(global_value("RegExp"), [v("no simulation was run"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                call(prop(h, "requests"), "map", [v((r : V) => prop(r, "url"))]),
                call(sequence([v("save"), v("build"), v("export")]), "map", [
                  v((op : V) => {
                    v(
                      "https://host.invalid/moonrobo/api/moonrobo/design-workbench/" +
                      string(op),
                    )
                  }),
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
        "the starter speeds are valid and a successful fork reveals the unsaved editable revision",
      ),
      v(() => {
        promise(() => {
          let group_6373 : V = @host.checked(() => {
            make(prop(prop(api_bindings, "dependency_4"), "JSDOM"), [
              v("<button></button><dialog open><main></main></dialog>"),
            ])
          })
          let window : V = prop(group_6373, "window")
          let group_6460 : V = window
          let document : V = prop(group_6460, "document")
          let root : V = @host.checked(() => {
            call(document, "querySelector", [v("main")])
          })
          let dialog : V = @host.checked(() => {
            call(document, "querySelector", [v("dialog")])
          })
          let el : V = v((id : V) => {
            call(document, "getElementById", [combine(v("dw-"), id)])
          })
          let responses : V = sequence([
            prop(library.val, "catalogue"),
            prop(library.val, "left"),
            prop(library.val, "left"),
          ])
          let requests : V = sequence([])
          @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_5"), "installToolTabs"),
              [document],
            )
          })
          |> ignore
          let api : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_6"), "mountDesignWorkbench"),
              [
                obj([
                  ("root", root),
                  ("dialog", dialog),
                  ("launcher", call(document, "querySelector", [v("button")])),
                  ("confirmReplace", v(() => v(true))),
                  (
                    "fetchImpl",
                    v((url : V) => {
                      promise(() => {
                        @host.checked(() => {
                          call(requests, "push", [
                            call(call(url, "split", [v("/")]), "at", [v(-1.0)]),
                          ])
                        })
                        |> ignore
                        return @host.checked(() => {
                          invoke(response.val, [call(responses, "shift", [])])
                        })
                      })
                    }),
                  ),
                ]),
              ],
            )
          })
          @host.checked(() => call(invoke(el, [v("template")]), "click", []))
          |> ignore
          for key in entries(sequence([v("min"), v("max")])) {
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(invoke(el, [key]), "checkValidity", []),
                prop(invoke(el, [key]), "validationMessage"),
              ])
            })
            |> ignore
          }
          @host.checked(() => call(invoke(el, [v("tab-library")]), "click", []))
          |> ignore
          @host.checked(() => call(invoke(el, [v("catalogue")]), "click", []))
          |> ignore
          wait(() => call(api, "whenIdle", [])) |> ignore
          for key in entries(sequence([v("left"), v("right")])) {
            @host.checked(() => {
              put(invoke(el, [key]), "value", v("excavation-haul/r1"))
            })
            |> ignore
            @host.checked(() => {
              call(invoke(el, [key]), "dispatchEvent", [
                make(prop(window, "Event"), [v("change")]),
              ])
            })
            |> ignore
          }
          @host.checked(() => call(invoke(el, [v("compare")]), "click", []))
          |> ignore
          wait(() => call(api, "whenIdle", [])) |> ignore
          @host.checked(() => put(dialog, "scrollTop", v(1100))) |> ignore
          @host.checked(() => {
            put(invoke(el, [v("fork-revision")]), "value", v("r1"))
          })
          |> ignore
          @host.checked(() => call(invoke(el, [v("fork")]), "click", []))
          |> ignore
          wait(() => call(api, "whenIdle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(el, [v("panel-library")]), "hidden"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(invoke(el, [v("fork-revision")]), "value", v("r3"))
          })
          |> ignore
          @host.checked(() => call(invoke(el, [v("fork")]), "click", []))
          |> ignore
          wait(() => call(api, "whenIdle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(el, [v("panel-library")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(el, [v("panel-design")]), "hidden"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(document, "activeElement"),
              invoke(el, [v("tab-design")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(dialog, "scrollTop"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(el, [v("revision")]), "value"),
              v("r3"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(el, [v("build")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [requests, sequence([v("catalogue"), v("open"), v("open")])],
            )
          })
          |> ignore
          @host.checked(() => call(window, "close", [])) |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R8 editing saved revision disables build and export until a fresh save",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(sequence([invoke(response.val, [built.val])]), undef())
          })
          wait(() => select_value(h)) |> ignore
          wait(() => call(h, "click", [v("open")])) |> ignore
          wait(() => call(h, "fill", [v("max"), v("0.2")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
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
          wait(() => call(h, "fill", [v("revision"), v("r2")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("max")]), "value"),
              v("0.2"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("save")]), "disabled"),
              v(false),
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
        "R8 failed save keeps fields, marks outcome uncertain and requires explicit re-open",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                make(global_value("Error"), [v("Connection lost")]),
                invoke(response.val, [invoke(draft_view.val, [])]),
              ]),
              undef(),
            )
          })
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => call(h, "click", [v("save")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("steps")]), "value"),
              call(
                prop(
                  invoke(
                    prop(prop(api_bindings, "dependency_6"), "excavationDraft"),
                    [],
                  ),
                  "task_loop",
                ),
                "join",
                [v("\n")],
              ),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("no retry was made"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("save")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("save")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(1),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("open")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(false),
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
        "R8 partial builds stay unconfirmed and cannot export or automatically retry",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [
                  merge([
                    obj([]),
                    invoke(draft_view.val, []),
                    obj([
                      ("state", v("unconfirmed")),
                      ("message", v("Partial build preserved")),
                    ]),
                  ]),
                ]),
              ]),
              undef(),
            )
          })
          wait(() => select_value(h)) |> ignore
          wait(() => call(h, "click", [v("open")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("save")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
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
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("Partial build preserved"), v("")]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("R8 failed re-open cannot leave prior build actionable"),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [built.val]),
                make(global_value("Error"), [v("No readable host response")]),
              ]),
              undef(),
            )
          })
          wait(() => select_value(h)) |> ignore
          wait(() => call(h, "click", [v("open")])) |> ignore
          wait(() => call(h, "click", [v("open")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("export")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("id")]), "value"),
              v("excavation-haul"),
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
        "R8 repeated actions are single-flight and close suppresses stale build callbacks",
      ),
      v(() => {
        promise(() => {
          let mut release : V = undef()
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [invoke(draft_view.val, [])]),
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
              undef(),
            )
          })
          wait(() => select_value(h)) |> ignore
          wait(() => call(h, "click", [v("open")])) |> ignore
          let pending : V = @host.checked(() => call(h, "click", [v("build")]))
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("id")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(call(h, "el", [v("build")]), "dispatch", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(2),
            ])
          })
          |> ignore
          wait(() => call(call(h, "el", [v("close")]), "dispatch", [v("click")]))
          |> ignore
          @host.checked(() => {
            invoke(release, [invoke(response.val, [built.val])])
          })
          |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("export")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("state")]), "textContent"),
              make(global_value("RegExp"), [v("unconfirmed"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "downloads"), "length"),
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
      v("R8 close and newer selection suppress stale export downloads"),
      v(() => {
        promise(() => {
          let mut release : V = undef()
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [built.val]),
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
              undef(),
            )
          })
          wait(() => select_value(h)) |> ignore
          wait(() => call(h, "click", [v("open")])) |> ignore
          let pending : V = @host.checked(() => call(h, "click", [v("export")]))
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(call(h, "el", [v("close")]), "dispatch", [v("click")]))
          |> ignore
          wait(() => call(h, "fill", [v("revision"), v("r2")])) |> ignore
          @host.checked(() => {
            invoke(release, [invoke(response.val, [envelope.val])])
          })
          |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "downloads"), "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("revision")]), "value"),
              v("r2"),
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
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R8 Escape during save suppresses the callback and a later re-open reconciles it",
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
                invoke(response.val, [invoke(draft_view.val, [])]),
              ]),
              undef(),
            )
          })
          wait(() => call(h, "click", [v("template")])) |> ignore
          let pending : V = @host.checked(() => call(h, "click", [v("save")]))
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(prop(h, "dialog"), "dispatch", [v("cancel")]))
          |> ignore
          @host.checked(() => {
            invoke(release, [invoke(response.val, [invoke(draft_view.val, [])])])
          })
          |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("save")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("open")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(false),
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
      v("R8 newer selection wins over an earlier re-open response"),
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
              undef(),
            )
          })
          wait(() => select_value(h)) |> ignore
          let pending : V = @host.checked(() => call(h, "click", [v("open")]))
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(h, "fill", [v("revision"), v("r2")])) |> ignore
          @host.checked(() => {
            invoke(release, [invoke(response.val, [built.val])])
          })
          |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("revision")]), "value"),
              v("r2"),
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
              call(
                prop(call(h, "el", [v("preview")]), "textContent"),
                "includes",
                [v("generated_sources")],
              ),
              v(false),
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
        "R8 mismatched host selection is rejected and host text never becomes markup",
      ),
      v(() => {
        promise(() => {
          let bad : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [built.val])
          })
          @host.checked(() => put(prop(bad, "draft"), "revision", v("other")))
          |> ignore
          let h : V = @host.checked(() => {
            harness(sequence([invoke(response.val, [bad])]), undef())
          })
          wait(() => select_value(h)) |> ignore
          wait(() => call(h, "click", [v("open")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [
                v("different or unsupported"),
                v(""),
              ]),
            ])
          })
          |> ignore
          let draft : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_6"), "excavationDraft"),
              [],
            )
          })
          @host.checked(() => {
            put(
              prop(draft, "mission"),
              "name",
              v("<img src=x onerror=alert(1)>"),
            )
          })
          |> ignore
          let view : V = @host.checked(() => invoke(draft_view.val, []))
          @host.checked(() => {
            put(
              prop(view, "draft"),
              "design_text",
              call(global_value("JSON"), "stringify", [draft]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              prop(view, "draft"),
              "design_digest",
              combine(
                v("sha256:"),
                call(
                  call(
                    invoke(
                      prop(prop(api_bindings, "dependency_3"), "createHash"),
                      [v("sha256")],
                    ),
                    "update",
                    [prop(prop(view, "draft"), "design_text")],
                  ),
                  "digest",
                  [v("hex")],
                ),
              ),
            )
          })
          |> ignore
          let h2 : V = @host.checked(() => {
            harness(sequence([invoke(response.val, [view])]), undef())
          })
          wait(() => select_value(h2)) |> ignore
          wait(() => call(h2, "click", [v("open")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h2, "el", [v("preview")]), "textContent"),
              make(global_value("RegExp"), [v("<img"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(prop(prop(h2, "root"), "markup"), "includes", [v("<img")]),
              v(false),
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
        "R8 package tampering and self-consistently rehashed wrong source binding fail",
      ),
      v(() => {
        promise(() => {
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "inspectSimulationInput",
                  ),
                  [
                    merge([
                      obj([]),
                      envelope.val,
                      obj([
                        (
                          "package_json",
                          combine(prop(envelope.val, "package_json"), v(" ")),
                        ),
                      ]),
                    ]),
                    v("excavation-haul"),
                    v("r1"),
                  ],
                ),
                make(global_value("RegExp"), [v("digest"), v("")]),
              ],
            )
          })
          |> ignore
          let packet : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [
              prop(envelope.val, "package_json"),
            ])
          })
          @host.checked(() => {
            put(
              prop(packet, "robot_artifact"),
              "robot_json_sha256",
              call(v("0"), "repeat", [v(64)]),
            )
          })
          |> ignore
          let text : V = @host.checked(() => {
            call(global_value("JSON"), "stringify", [packet])
          })
          let bad : V = @host.checked(() => {
            merge([
              obj([]),
              envelope.val,
              obj([
                ("package_json", text),
                (
                  "package_digest",
                  combine(
                    v("sha256:"),
                    call(
                      call(
                        invoke(
                          prop(prop(api_bindings, "dependency_3"), "createHash"),
                          [v("sha256")],
                        ),
                        "update",
                        [text],
                      ),
                      "digest",
                      [v("hex")],
                    ),
                  ),
                ),
              ]),
            ])
          })
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "inspectSimulationInput",
                  ),
                  [bad, v("excavation-haul"), v("r1")],
                ),
                make(global_value("RegExp"), [v("binding mismatch"), v("")]),
              ],
            )
          })
          |> ignore
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [built.val]),
                invoke(response.val, [bad]),
              ]),
              undef(),
            )
          })
          wait(() => select_value(h)) |> ignore
          wait(() => call(h, "click", [v("open")])) |> ignore
          wait(() => call(h, "click", [v("export")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "downloads"), "length"),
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
        "R8 field validation is bounded and rejects nonfinite speed empty evidence and duplicate mechanisms",
      ),
      v(() => {
        let d : V = invoke(
          prop(prop(api_bindings, "dependency_6"), "excavationDraft"),
          [],
        )
        let values : V = obj([
          ("id", prop(d, "design_id")),
          ("revision", prop(d, "revision")),
          ("name", prop(prop(d, "mission"), "name")),
          ("steps", call(prop(d, "task_loop"), "join", [v("\n")])),
          (
            "mechanisms",
            call(
              call(prop(d, "mechanisms"), "map", [
                v((m : V) => {
                  v(string(prop(m, "id")) + "|" + string(prop(m, "kind")))
                }),
              ]),
              "join",
              [v("\n")],
            ),
          ),
          (
            "scenarios",
            call(
              call(prop(prop(d, "validation"), "scenarios"), "map", [
                v((s : V) => {
                  v(string(prop(s, "id")) + "|" + string(prop(s, "expected")))
                }),
              ]),
              "join",
              [v("\n")],
            ),
          ),
          ("min", v("0.01")),
          ("max", v("0.1")),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          invoke(
            prop(prop(api_bindings, "dependency_6"), "parseDesignFields"),
            [values],
          ),
          d,
        ])
        |> ignore
        for
          change in entries(
            sequence([
              obj([("max", v("Infinity"))]),
              obj([("max", v("0.6"))]),
              obj([("min", v(""))]),
              obj([("steps", v("only one"))]),
              obj([("id", v("../escape"))]),
              obj([("mechanisms", v("same|a\nsame|b\nother|c"))]),
              obj([("scenarios", v("a|\nb|value\nc|value"))]),
            ]),
          ) {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(() => {
              invoke(
                prop(prop(api_bindings, "dependency_6"), "parseDesignFields"),
                [merge([obj([]), values, obj([]), change, obj([])])],
              )
            }),
          ])
          |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R8 download helper emits complete envelope and cleans up its object URL",
      ),
      v(() => {
        promise(() => {
          let mut blob : V = undef()
          let mut clicked : V = v(false)
          let mut removed : V = v(false)
          let mut revoked : V = undef()
          let link : V = obj([
            (
              "click",
              v(() => {
                ({
                  clicked = v(true)
                  clicked
                })
                |> ignore
                undef()
              }),
            ),
            (
              "remove",
              v(() => {
                ({
                  removed = v(true)
                  removed
                })
                |> ignore
                undef()
              }),
            ),
          ])
          @host.checked(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_6"),
                "downloadSimulationInput",
              ),
              [
                envelope.val,
                v("../id"),
                v("r/1"),
                obj([
                  ("createElement", v(() => { return link })),
                  ("body", obj([("appendChild", v(() => undef()))])),
                ]),
                obj([
                  (
                    "createObjectURL",
                    v((value : V) => {
                      ({
                        blob = value
                        blob
                      })
                      |> ignore
                      return v("blob:fixture")
                    }),
                  ),
                  (
                    "revokeObjectURL",
                    v((value : V) => {
                      ({
                        revoked = value
                        revoked
                      })
                      |> ignore
                      undef()
                    }),
                  ),
                ]),
              ],
            )
          })
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(global_value("JSON"), "parse", [
                wait(() => call(blob, "text", [])),
              ]),
              envelope.val,
            ],
          )
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              then_value(clicked, () => removed),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              revoked,
              v("blob:fixture"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(link, "download"),
              v("moonrobo-___id-r_1-simulation-input.json"),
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
        "R20 shipped controller native save catalogue compare fork explicit save roundtrip",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [prop(library.val, "catalogue")]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [prop(library.val, "right")]),
                invoke(response.val, [prop(library.val, "right")]),
                invoke(response.val, [prop(library.val, "fork")]),
              ]),
              undef(),
            )
          })
          wait(() => library_selection(h, undef())) |> ignore
          wait(() => call(h, "click", [v("compare")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("diff-loop")]), "textContent"),
              make(global_value("RegExp"), [
                v(
                  "Changed · Step 1\\nA: Excavate a bounded scoop\\nB: Dig a shallow scoop",
                ),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("diff-mechanisms")]), "textContent"),
              make(global_value("RegExp"), [v("B: shallow-scoop"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("diff-scenarios")]), "textContent"),
              make(global_value("RegExp"), [
                v("B: One shallow delivery completes"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("diff-speed")]), "textContent"),
              make(global_value("RegExp"), [v("A: 0.1\\nB: 0.2"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("comparison-status")]), "textContent"),
              make(global_value("RegExp"), [v("5 changed fields"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("steps")]), "value"),
              v(""),
            ])
          })
          |> ignore
          wait(() => call(h, "choose", [v("fork-source"), v("right")]))
          |> ignore
          wait(() => call(h, "fill", [v("fork-revision"), v("r3")])) |> ignore
          wait(() => call(h, "click", [v("fork")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(4),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(prop(h, "requests"), "every", [
                v((r : V) => {
                  call(
                    make(global_value("RegExp"), [
                      v("\\/(catalogue|open)$"),
                      v(""),
                    ]),
                    "test",
                    [prop(r, "url")],
                  )
                }),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("revision")]), "value"),
              v("r3"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("max")]), "value"),
              v("0.2"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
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
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [
                v("nothing was written or built"),
                v(""),
              ]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("save")])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(
                  prop(lookup(prop(h, "requests"), v(4)), "parsed"),
                  "design",
                ),
                call(global_value("JSON"), "parse", [
                  prop(prop(prop(library.val, "fork"), "draft"), "design_text"),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "downloads"), "length"),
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
        "R20 refresh and comparison preserve unsaved fields, cancelled replacement preserves all fields",
      ),
      v(() => {
        promise(() => {
          let mut confirmations : V = v(0)
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [prop(library.val, "catalogue")]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [prop(library.val, "right")]),
              ]),
              v(() => {
                ({
                  let prior = confirmations
                  ({
                    confirmations = combine(confirmations, v(1))
                    confirmations
                  })
                  |> ignore
                  prior
                })
                |> ignore
                return v(false)
              }),
            )
          })
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => call(h, "fill", [v("name"), v("Keep my unsaved design")]))
          |> ignore
          wait(() => library_selection(h, undef())) |> ignore
          wait(() => call(h, "click", [v("compare")])) |> ignore
          wait(() => call(h, "fill", [v("fork-revision"), v("r3")])) |> ignore
          wait(() => call(h, "click", [v("fork")])) |> ignore
          wait(() => call(h, "click", [v("open")])) |> ignore
          wait(() => call(h, "click", [v("template")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              confirmations,
              v(3),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(3),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("name")]), "value"),
              v("Keep my unsaved design"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("revision")]), "value"),
              v("r1"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("save")]), "disabled"),
              v(false),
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
        "R20 same and repeated comparison revalidate read-only and have no differences",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [prop(library.val, "catalogue")]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [prop(library.val, "left")]),
              ]),
              undef(),
            )
          })
          wait(() => library_selection(h, v("r1"))) |> ignore
          wait(() => call(h, "click", [v("compare")])) |> ignore
          wait(() => call(h, "click", [v("compare")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(3),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("comparison-status")]), "textContent"),
              make(global_value("RegExp"), [
                v("0 changed fields.*Same saved revision selected twice"),
                v(""),
              ]),
            ])
          })
          |> ignore
          wait(() => call(h, "fill", [v("fork-revision"), v("r1")])) |> ignore
          wait(() => call(h, "click", [v("fork")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [
                v("different from the source"),
                v(""),
              ]),
            ])
          })
          |> ignore
          wait(() => call(h, "fill", [v("fork-revision"), v("r2")])) |> ignore
          wait(() => call(h, "click", [v("fork")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("already exists"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(3),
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
        "R20 refreshing retains identities but requires fresh inspection and page reload rediscovers library",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [prop(library.val, "catalogue")]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [prop(library.val, "right")]),
                invoke(response.val, [prop(library.val, "catalogue")]),
              ]),
              undef(),
            )
          })
          wait(() => library_selection(h, undef())) |> ignore
          wait(() => call(h, "click", [v("compare")])) |> ignore
          wait(() => call(h, "click", [v("catalogue")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("left")]), "value"),
              v("excavation-haul/r1"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("right")]), "value"),
              v("excavation-haul/r2"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("diff-loop")]), "textContent"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("fork")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          let reloaded : V = @host.checked(() => {
            harness(
              sequence([invoke(response.val, [prop(library.val, "catalogue")])]),
              undef(),
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(reloaded, "requests"), "length"),
              v(0),
            ])
          })
          |> ignore
          wait(() => library_selection(reloaded, undef())) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(reloaded, "el", [v("compare")]), "disabled"),
              v(false),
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
        "R20 empty unavailable partial corrupt and missing entries are explicit and inert",
      ),
      v(() => {
        promise(() => {
          let entries_value : V = @host.checked(() => {
            sequence(
              spread([
                sequence([
                  merge([
                    obj([]),
                    lookup(
                      prop(prop(library.val, "catalogue"), "entries"),
                      v(0),
                    ),
                    obj([
                      ("state", v("unconfirmed")),
                      ("message", v("Partial build; preserve evidence.")),
                    ]),
                  ]),
                ]),
                v(
                  call(global_value("Array"), "from", [
                    call(
                      sequence([
                        v("missing-draft"),
                        v("corrupt-or-unreadable-draft"),
                      ]),
                      "map",
                      [
                        v((state : V, i : V) => {
                          merge([
                            obj([]),
                            lookup(
                              prop(prop(library.val, "catalogue"), "entries"),
                              v(1),
                            ),
                            obj([
                              ("revision", v("bad-" + string(i))),
                              ("state", state),
                              ("selectable", v(false)),
                              ("design_digest", v("")),
                              ("message", state),
                            ]),
                          ])
                        }),
                      ],
                    ),
                  ]),
                ),
              ]).cast(),
            )
          })
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [
                  merge([
                    obj([]),
                    prop(library.val, "catalogue"),
                    obj([("entries", sequence([])), ("truncated", v(false))]),
                  ]),
                ]),
                invoke(response.val, [
                  merge([
                    obj([]),
                    prop(library.val, "catalogue"),
                    obj([("entries", entries_value), ("truncated", v(true))]),
                  ]),
                ]),
                make(global_value("Error"), [v("unavailable")]),
              ]),
              undef(),
            )
          })
          wait(() => call(h, "click", [v("catalogue")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("library-status")]), "textContent"),
              make(global_value("RegExp"), [v("No saved revisions"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("compare")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("catalogue")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("library-status")]), "textContent"),
              make(global_value("RegExp"), [v("limit reached"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("library-issues")]), "textContent"),
              make(global_value("RegExp"), [v("Partial build"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("library-issues")]), "textContent"),
              make(global_value("RegExp"), [v("missing-draft"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                call(prop(call(h, "el", [v("left")]), "children"), "map", [
                  v((entry : V) => prop(entry, "disabled")),
                ]),
                sequence([v(false), v(false), v(true), v(true)]),
              ],
            )
          })
          |> ignore
          wait(() => call(h, "click", [v("catalogue")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("library-status")]), "textContent"),
              make(global_value("RegExp"), [v("unavailable"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("fork")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "downloads"), "length"),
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
        "R20 partial build draft remains comparable and forkable without granting export",
      ),
      v(() => {
        promise(() => {
          let partial : V = merge([
            obj([]),
            prop(library.val, "left"),
            obj([("state", v("unconfirmed")), ("package", absent)]),
          ])
          let catalogue : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [
              prop(library.val, "catalogue"),
            ])
          })
          @host.checked(() => {
            put(
              lookup(prop(catalogue, "entries"), v(0)),
              "state",
              v("unconfirmed"),
            )
          })
          |> ignore
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [catalogue]),
                invoke(response.val, [partial]),
                invoke(response.val, [partial]),
              ]),
              undef(),
            )
          })
          wait(() => library_selection(h, v("r1"))) |> ignore
          wait(() => call(h, "click", [v("compare")])) |> ignore
          wait(() => call(h, "fill", [v("fork-revision"), v("r3")])) |> ignore
          wait(() => call(h, "click", [v("fork")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("left-summary")]), "textContent"),
              make(global_value("RegExp"), [
                v("Partial or changed build evidence"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("revision")]), "value"),
              v("r3"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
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
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R20 stale close selection and reload responses cannot restore a comparison or replace fields",
      ),
      v(() => {
        promise(() => {
          let mut release : V = undef()
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [prop(library.val, "catalogue")]),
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
                invoke(response.val, [prop(library.val, "right")]),
              ]),
              undef(),
            )
          })
          wait(() => library_selection(h, undef())) |> ignore
          let pending : V = @host.checked(() => call(h, "click", [v("compare")]))
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(h, "choose", [v("right"), v("excavation-haul/r1")]))
          |> ignore
          wait(() => call(call(h, "el", [v("close")]), "dispatch", [v("click")]))
          |> ignore
          @host.checked(() => {
            invoke(release, [invoke(response.val, [prop(library.val, "left")])])
          })
          |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("fork")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("diff-loop")]), "textContent"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("save")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("R20 closing delayed fork keeps dirty fields and never writes"),
      v(() => {
        promise(() => {
          let mut release : V = undef()
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [prop(library.val, "catalogue")]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [prop(library.val, "right")]),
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
              undef(),
            )
          })
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => call(h, "fill", [v("name"), v("Keep until fork finishes")]))
          |> ignore
          wait(() => library_selection(h, undef())) |> ignore
          wait(() => call(h, "click", [v("compare")])) |> ignore
          wait(() => call(h, "fill", [v("fork-revision"), v("r3")])) |> ignore
          let pending : V = @host.checked(() => call(h, "click", [v("fork")]))
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(call(h, "el", [v("close")]), "dispatch", [v("click")]))
          |> ignore
          @host.checked(() => {
            invoke(release, [invoke(response.val, [prop(library.val, "left")])])
          })
          |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("name")]), "value"),
              v("Keep until fork finishes"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("save")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(prop(h, "requests"), "every", [
                v((r : V) => {
                  call(
                    make(global_value("RegExp"), [
                      v("\\/(catalogue|open)$"),
                      v(""),
                    ]),
                    "test",
                    [prop(r, "url")],
                  )
                }),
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
        "R20 missing selection at inspection or fork keeps editable draft untouched",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [prop(library.val, "catalogue")]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [prop(library.val, "right")]),
                invoke(response.val, [
                  obj([("message", v("Saved draft is missing"))]),
                  v(409),
                ]),
              ]),
              undef(),
            )
          })
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => call(h, "fill", [v("name"), v("Unsaved content")]))
          |> ignore
          wait(() => library_selection(h, undef())) |> ignore
          wait(() => call(h, "click", [v("compare")])) |> ignore
          wait(() => call(h, "fill", [v("fork-revision"), v("r3")])) |> ignore
          wait(() => call(h, "click", [v("fork")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("missing"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("name")]), "value"),
              v("Unsaved content"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(4),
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
        "R20 stale catalogue digest wrong selection and malformed catalogue fail closed",
      ),
      v(() => {
        promise(() => {
          let stale : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [
              prop(library.val, "catalogue"),
            ])
          })
          @host.checked(() => {
            put(
              lookup(prop(stale, "entries"), v(0)),
              "design_digest",
              combine(v("sha256:"), call(v("0"), "repeat", [v(64)])),
            )
          })
          |> ignore
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [stale]),
                invoke(response.val, [prop(library.val, "left")]),
              ]),
              undef(),
            )
          })
          wait(() => library_selection(h, undef())) |> ignore
          wait(() => call(h, "click", [v("compare")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [
                v("changed since the library"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("fork")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          let bad : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [
                  merge([
                    obj([]),
                    prop(library.val, "catalogue"),
                    obj([
                      (
                        "entries",
                        sequence(
                          spread([
                            v(
                              call(global_value("Array"), "from", [
                                prop(prop(library.val, "catalogue"), "entries"),
                              ]),
                            ),
                            sequence([
                              lookup(
                                prop(prop(library.val, "catalogue"), "entries"),
                                v(0),
                              ),
                            ]),
                          ]).cast(),
                        ),
                      ),
                    ]),
                  ]),
                ]),
              ]),
              undef(),
            )
          })
          wait(() => call(bad, "click", [v("catalogue")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(bad, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("unsupported"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(bad, "el", [v("compare")]), "disabled"),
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
        "R20 close suppresses a delayed catalogue and leaves no perpetual loading state",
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
              undef(),
            )
          })
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => call(h, "fill", [v("name"), v("Keep draft")])) |> ignore
          let pending : V = @host.checked(() => {
            call(h, "click", [v("catalogue")])
          })
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(call(h, "el", [v("close")]), "dispatch", [v("click")]))
          |> ignore
          @host.checked(() => {
            invoke(release, [
              invoke(response.val, [prop(library.val, "catalogue")]),
            ])
          })
          |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("library-status")]), "textContent"),
              make(global_value("RegExp"), [v("interrupted"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("name")]), "value"),
              v("Keep draft"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("save")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("compare")]), "disabled"),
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
        "R20 saved structured fields compare verbatim and unrepresentable editor copies fail without data loss",
      ),
      v(() => {
        promise(() => {
          let design : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [
              prop(prop(prop(library.val, "right"), "draft"), "design_text"),
            ])
          })
          @host.checked(() => {
            put(
              lookup(prop(prop(design, "validation"), "scenarios"), v(0)),
              "id",
              v("id|with-delimiter"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              prop(design, "mission"),
              "name",
              v("<script>host text</script>"),
            )
          })
          |> ignore
          let text : V = @host.checked(() => {
            call(global_value("JSON"), "stringify", [design])
          })
          let digest : V = @host.checked(() => {
            combine(
              v("sha256:"),
              call(
                call(
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "createHash"),
                    [v("sha256")],
                  ),
                  "update",
                  [text],
                ),
                "digest",
                [v("hex")],
              ),
            )
          })
          let view : V = merge([
            obj([]),
            prop(library.val, "right"),
            obj([
              (
                "draft",
                merge([
                  obj([]),
                  prop(prop(library.val, "right"), "draft"),
                  obj([("design_text", text), ("design_digest", digest)]),
                ]),
              ),
            ]),
          ])
          let catalogue : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [
              prop(library.val, "catalogue"),
            ])
          })
          @host.checked(() => {
            put(
              lookup(prop(catalogue, "entries"), v(1)),
              "design_digest",
              digest,
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              lookup(prop(catalogue, "entries"), v(1)),
              "name",
              prop(prop(design, "mission"), "name"),
            )
          })
          |> ignore
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [catalogue]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [view]),
                invoke(response.val, [view]),
              ]),
              undef(),
            )
          })
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => call(h, "fill", [v("name"), v("Keep exact local content")]))
          |> ignore
          wait(() => library_selection(h, undef())) |> ignore
          wait(() => call(h, "click", [v("compare")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("diff-scenarios")]), "textContent"),
              make(global_value("RegExp"), [v("id\\|with-delimiter"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(prop(prop(h, "root"), "markup"), "includes", [
                v("<script>host text"),
              ]),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(
                lookup(prop(call(h, "el", [v("right")]), "children"), v(2)),
                "textContent",
              ),
              make(global_value("RegExp"), [v("<script>host text"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "choose", [v("fork-source"), v("right")]))
          |> ignore
          wait(() => call(h, "fill", [v("fork-revision"), v("r3")])) |> ignore
          wait(() => call(h, "click", [v("fork")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("cannot round-trip"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("name")]), "value"),
              v("Keep exact local content"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("revision")]), "value"),
              v("r1"),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    mr.val = v((h : V, id : V) => {
      call(prop(h, "root"), "querySelector", [v("#mr-" + string(id))])
    })
    practice.val = v((h : V, id : V) => {
      call(invoke(mr.val, [h, id]), "dispatch", [v("click")])
    })
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R578 actual workbench loads edited loop and practices without host or bridge calls",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness(undef(), undef()))
          wait(() => invoke(practice.val, [h, v("load")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(mr.val, [h, v("status")]), "textContent"),
              make(global_value("RegExp"), [v("design ID"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => call(h, "fill", [v("steps"), v("Dig\nLoad\nHaul\nDump")]))
          |> ignore
          wait(() => invoke(practice.val, [h, v("load")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(invoke(mr.val, [h, v("steps")]), "children"), "length"),
              v(4),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(
                lookup(prop(invoke(mr.val, [h, v("steps")]), "children"), v(0)),
                "textContent",
              ),
              make(global_value("RegExp"), [v("Current: Dig"), v("")]),
            ])
          })
          |> ignore
          wait(() => invoke(practice.val, [h, v("start")])) |> ignore
          wait(() => invoke(practice.val, [h, v("start")])) |> ignore
          for i = v(0); truthy(v(number(i) < 4.0)); i = v(number(i) + 1.0) {
            wait(() => invoke(practice.val, [h, v("next")])) |> ignore
          }
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(mr.val, [h, v("status")]), "textContent"),
              make(global_value("RegExp"), [
                v("completed.*4\\/4.*no mission outcome was validated"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("next")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("start")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => invoke(practice.val, [h, v("reset")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("progress")]), "value"),
              v(0),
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
              prop(prop(h, "downloads"), "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(prop(h, "root"), "markup"),
              make(global_value("RegExp"), [
                v("manual digital tabletop exercise"),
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
        "R578 workbench close Escape and edit cannot silently continue rehearsal",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness(undef(), undef()))
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => invoke(practice.val, [h, v("load")])) |> ignore
          wait(() => invoke(practice.val, [h, v("start")])) |> ignore
          wait(() => invoke(practice.val, [h, v("next")])) |> ignore
          wait(() => call(h, "click", [v("close")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(mr.val, [h, v("status")]), "textContent"),
              make(global_value("RegExp"), [v("held.*1\\/4"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(prop(h, "launcher"), "dispatch", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("next")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => invoke(practice.val, [h, v("start")])) |> ignore
          wait(() => call(prop(h, "dialog"), "dispatch", [v("cancel")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(mr.val, [h, v("status")]), "textContent"),
              make(global_value("RegExp"), [v("held.*1\\/4"), v("")]),
            ])
          })
          |> ignore
          wait(() => invoke(practice.val, [h, v("start")])) |> ignore
          wait(() => call(h, "fill", [v("max"), v("0.2")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("next")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("start")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(invoke(mr.val, [h, v("steps")]), "children"), "length"),
              v(0),
            ])
          })
          |> ignore
          wait(() => invoke(practice.val, [h, v("load")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(mr.val, [h, v("status")]), "textContent"),
              make(global_value("RegExp"), [v("ready.*0\\/4"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("template")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("start")]), "disabled"),
              v(true),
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
        "R578 visible interlocks preserve unknown step across repeated recovery clicks",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness(undef(), undef()))
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => invoke(practice.val, [h, v("load")])) |> ignore
          wait(() => invoke(practice.val, [h, v("start")])) |> ignore
          wait(() => invoke(practice.val, [h, v("gap")])) |> ignore
          wait(() => invoke(practice.val, [h, v("hazard")])) |> ignore
          wait(() => invoke(practice.val, [h, v("restore")])) |> ignore
          wait(() => invoke(practice.val, [h, v("restore")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("start")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(mr.val, [h, v("status")]), "textContent"),
              make(global_value("RegExp"), [v("UNKNOWN"), v("")]),
            ])
          })
          |> ignore
          wait(() => invoke(practice.val, [h, v("done")])) |> ignore
          wait(() => invoke(practice.val, [h, v("done")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("progress")]), "value"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("start")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => invoke(practice.val, [h, v("clear")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(mr.val, [h, v("status")]), "textContent"),
              make(global_value("RegExp"), [v("held"), v("")]),
            ])
          })
          |> ignore
          wait(() => invoke(practice.val, [h, v("start")])) |> ignore
          wait(() => invoke(practice.val, [h, v("next")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("progress")]), "value"),
              v(2),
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
        "R578 invalid visible speed cannot start and task text never becomes markup",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness(undef(), undef()))
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => {
            call(h, "fill", [
              v("steps"),
              v("<img src=x onerror=alert(1)>\nLoad\nHaul\nDump"),
            ])
          })
          |> ignore
          wait(() => invoke(practice.val, [h, v("load")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(
                lookup(prop(invoke(mr.val, [h, v("steps")]), "children"), v(0)),
                "textContent",
              ),
              make(global_value("RegExp"), [v("<img"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(prop(prop(h, "root"), "markup"), "includes", [v("<img src")]),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(invoke(mr.val, [h, v("speed")]), "value", v("9"))
          })
          |> ignore
          wait(() => {
            call(invoke(mr.val, [h, v("speed")]), "dispatch", [v("input")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("start")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "choose", [v("fork-source"), v("left")])) |> ignore
          wait(() => invoke(practice.val, [h, v("start")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(mr.val, [h, v("status")]), "textContent"),
              make(global_value("RegExp"), [v("within"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("next")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(invoke(mr.val, [h, v("speed")]), "value", v("0.1"))
          })
          |> ignore
          wait(() => {
            call(invoke(mr.val, [h, v("speed")]), "dispatch", [v("input")])
          })
          |> ignore
          wait(() => invoke(practice.val, [h, v("start")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(mr.val, [h, v("status")]), "textContent"),
              make(global_value("RegExp"), [v("running"), v("")]),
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
        "R578 new workbench instance clears practice and delayed host work blocks practice controls",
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
              undef(),
            )
          })
          wait(() => call(h, "click", [v("template")])) |> ignore
          wait(() => invoke(practice.val, [h, v("load")])) |> ignore
          let pending : V = @host.checked(() => call(h, "click", [v("save")]))
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("start")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => invoke(practice.val, [h, v("start")])) |> ignore
          @host.checked(() => {
            invoke(release, [invoke(response.val, [invoke(draft_view.val, [])])])
          })
          |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("start")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          let fresh : V = @host.checked(() => harness(undef(), undef()))
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(invoke(mr.val, [fresh, v("steps")]), "children"),
                "length",
              ),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [fresh, v("start")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    concept_fields.val = v((design : V) => {
      obj([
        ("id", prop(design, "design_id")),
        ("revision", prop(design, "revision")),
        ("name", prop(prop(design, "mission"), "name")),
        ("steps", call(prop(design, "task_loop"), "join", [v("\n")])),
        (
          "mechanisms",
          call(
            call(prop(design, "mechanisms"), "map", [
              v((m : V) => {
                v(string(prop(m, "id")) + " | " + string(prop(m, "kind")))
              }),
            ]),
            "join",
            [v("\n")],
          ),
        ),
        (
          "scenarios",
          call(
            call(prop(prop(design, "validation"), "scenarios"), "map", [
              v((s : V) => {
                v(string(prop(s, "id")) + " | " + string(prop(s, "expected")))
              }),
            ]),
            "join",
            [v("\n")],
          ),
        ),
        (
          "min",
          invoke(global_value("String"), [
            prop(
              prop(prop(design, "constraints"), "commanded_speed_mps"),
              "min",
            ),
          ]),
        ),
        (
          "max",
          invoke(global_value("String"), [
            prop(
              prop(prop(design, "constraints"), "commanded_speed_mps"),
              "max",
            ),
          ]),
        ),
      ])
    })
    current_concept.val = v(() => {
      let design : V = invoke(
        prop(prop(api_bindings, "dependency_6"), "excavationDraft"),
        [],
      )
      put(design, "design_id", v("current-site")) |> ignore
      put(design, "revision", v("r7")) |> ignore
      put(prop(design, "mission"), "name", v("Current editable site")) |> ignore
      put(prop(design, "task_loop"), string(v(0)), v("Keep my bounded task"))
      |> ignore
      put(
        prop(prop(design, "constraints"), "commanded_speed_mps"),
        "max",
        v(0.15),
      )
      |> ignore
      call(prop(design, "mechanisms"), "forEach", [
        v((item : V) => {
          put(item, "id", combine(v("current-"), prop(item, "id")))
        }),
      ])
      |> ignore
      call(prop(prop(design, "validation"), "scenarios"), "forEach", [
        v((item : V) => {
          put(item, "id", combine(v("current-"), prop(item, "id")))
        }),
      ])
      |> ignore
      return design
    })
    selected_items.val = obj([
      ("mechanisms", sequence([v("excavator")])),
      ("scenarios", sequence([v("nominal-cycle")])),
    ])
    field_snapshot.val = v((h : V) => {
      call(global_value("Object"), "fromEntries", [
        call(
          call(global_value("Object"), "keys", [
            invoke(concept_fields.val, [
              invoke(
                prop(prop(api_bindings, "dependency_6"), "excavationDraft"),
                [],
              ),
            ]),
          ]),
          "map",
          [v((id : V) => sequence([id, prop(call(h, "el", [id]), "value")]))],
        ),
      ])
    })
    set_concept.val = v((h : V, arg_1 : V) => {
      promise(() => {
        let design : V = default_value(arg_1, () => {
          invoke(current_concept.val, [])
        })
        for
          element_31112 in entries(
            call(global_value("Object"), "entries", [
              invoke(concept_fields.val, [design]),
            ]),
          ) {
          let group_31112 : V = element_31112
          let id : V = opt(group_31112, "0")
          let value : V = opt(group_31112, "1")
          wait(() => call(h, "fill", [id, value])) |> ignore
        }
        undef()
      })
    })
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R594 selected declaration merge retains current identity loop speed and untouched items without mutating either source",
      ),
      v(() => {
        let current : V = invoke(current_concept.val, [])
        let source : V = call(global_value("JSON"), "parse", [
          prop(prop(prop(library.val, "right"), "draft"), "design_text"),
        ])
        let before : V = invoke(global_value("structuredClone"), [
          obj([("current", current), ("source", source)]),
        ])
        let merged : V = invoke(
          prop(prop(api_bindings, "dependency_6"), "reuseDesignItems"),
          [current, source, selected_items.val],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          obj([("current", current), ("source", source)]),
          before,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(merged, "design_id"),
          v("current-site"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(merged, "revision"),
          v("r7"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(merged, "mission"),
          prop(current, "mission"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(merged, "task_loop"),
          prop(current, "task_loop"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(merged, "constraints"),
          prop(current, "constraints"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(merged, "mechanisms"),
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  prop(current, "mechanisms"),
                ]),
              ),
              sequence([lookup(prop(source, "mechanisms"), v(0))]),
            ]).cast(),
          ),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(prop(merged, "validation"), "scenarios"),
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  prop(prop(current, "validation"), "scenarios"),
                ]),
              ),
              sequence([
                lookup(prop(prop(source, "validation"), "scenarios"), v(0)),
              ]),
            ]).cast(),
          ),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prop(merged, "mission"), "authority"),
          v("digital-only"),
        ])
        |> ignore
        let selected_only : V = invoke(global_value("structuredClone"), [source])
        put(
          prop(selected_only, "task_loop"),
          string(v(0)),
          v("Unselected\nmultiline step"),
        )
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          invoke(prop(prop(api_bindings, "dependency_6"), "reuseDesignItems"), [
            current,
            selected_only,
            selected_items.val,
          ]),
          merged,
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R594 exact and changed ID conflicts, duplicate or missing selections and limit overflow reject atomically",
      ),
      v(() => {
        let current : V = invoke(current_concept.val, [])
        let source : V = invoke(
          prop(prop(api_bindings, "dependency_6"), "excavationDraft"),
          [],
        )
        let before : V = invoke(global_value("structuredClone"), [current])
        for
          selection in entries(
            sequence([
              absent,
              obj([]),
              obj([("mechanisms", sequence([])), ("scenarios", sequence([]))]),
              obj([
                ("mechanisms", sequence([v("excavator"), v("excavator")])),
                ("scenarios", sequence([])),
              ]),
              obj([
                ("mechanisms", sequence([v("missing")])),
                ("scenarios", sequence([])),
              ]),
              merge([obj([]), selected_items.val, obj([("extra", v(true))])]),
            ]),
          ) {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(() => {
              invoke(
                prop(prop(api_bindings, "dependency_6"), "reuseDesignItems"),
                [current, source, selection],
              )
            }),
          ])
          |> ignore
        }
        for conflict in entries(sequence([v("mechanisms"), v("scenarios")])) {
          let draft : V = invoke(global_value("structuredClone"), [current])
          if truthy(v(same(conflict, v("mechanisms")))) {
            call(prop(draft, "mechanisms"), "push", [
              lookup(prop(source, "mechanisms"), v(0)),
            ])
            |> ignore
          } else {
            call(prop(prop(draft, "validation"), "scenarios"), "push", [
              lookup(prop(prop(source, "validation"), "scenarios"), v(0)),
            ])
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(() => {
              invoke(
                prop(prop(api_bindings, "dependency_6"), "reuseDesignItems"),
                [draft, source, selected_items.val],
              )
            }),
            make(global_value("RegExp"), [v("Conflicting"), v("")]),
          ])
          |> ignore
        }
        for group in entries(sequence([v("mechanisms"), v("scenarios")])) {
          let draft : V = invoke(global_value("structuredClone"), [current])
          let items : V = if truthy(v(same(group, v("mechanisms")))) {
            prop(draft, "mechanisms")
          } else {
            prop(prop(draft, "validation"), "scenarios")
          }
          for i = prop(items, "length")
              truthy(v(number(i) < 11.0))
              i = v(number(i) + 1.0) {
            call(items, "push", [
              if truthy(v(same(group, v("mechanisms")))) {
                obj([("id", combine(v("extra-"), i)), ("kind", v("bounded"))])
              } else {
                obj([
                  ("id", combine(v("extra-"), i)),
                  ("expected", v("bounded")),
                ])
              },
            ])
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              if truthy(v(same(group, v("mechanisms")))) {
                prop(
                  invoke(
                    prop(prop(api_bindings, "dependency_6"), "reuseDesignItems"),
                    [draft, source, selected_items.val],
                  ),
                  "mechanisms",
                )
              } else {
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_6"),
                        "reuseDesignItems",
                      ),
                      [draft, source, selected_items.val],
                    ),
                    "validation",
                  ),
                  "scenarios",
                )
              },
              "length",
            ),
            v(12),
          ])
          |> ignore
          call(items, "push", [
            if truthy(v(same(group, v("mechanisms")))) {
              obj([("id", v("last")), ("kind", v("bounded"))])
            } else {
              obj([("id", v("last")), ("expected", v("bounded"))])
            },
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(() => {
              invoke(
                prop(prop(api_bindings, "dependency_6"), "reuseDesignItems"),
                [draft, source, selected_items.val],
              )
            }),
            make(global_value("RegExp"), [v("12-item limit"), v("")]),
          ])
          |> ignore
        }
        for
          change in entries(
            sequence([
              v((d : V) => {
                put(
                  lookup(prop(d, "mechanisms"), v(0)),
                  "kind",
                  v("two\nlines"),
                )
              }),
              v((d : V) => {
                put(
                  lookup(prop(prop(d, "validation"), "scenarios"), v(0)),
                  "id",
                  v("pipe | id"),
                )
              }),
              v((d : V) => {
                put(
                  lookup(prop(prop(d, "validation"), "scenarios"), v(0)),
                  "expected",
                  v(" trailing "),
                )
              }),
            ]),
          ) {
          let draft : V = invoke(global_value("structuredClone"), [source])
          invoke(change, [draft]) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(() => {
              invoke(
                prop(prop(api_bindings, "dependency_6"), "reuseDesignItems"),
                [current, draft, selected_items.val],
              )
            }),
            make(global_value("RegExp"), [
              v("round-trip|mechanisms|scenarios|pair per line"),
              v(""),
            ]),
          ])
          |> ignore
        }
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_6"), "reuseDesignItems"),
              [
                current,
                merge([
                  obj([]),
                  source,
                  obj([
                    (
                      "mission",
                      merge([
                        obj([]),
                        prop(source, "mission"),
                        obj([("authority", v("physical"))]),
                      ]),
                    ),
                  ]),
                ]),
                selected_items.val,
              ],
            )
          }),
          make(global_value("RegExp"), [v("digital-only"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          current, before,
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R594 production controller previews complete combined fields then re-reads source before selective apply and explicit save",
      ),
      v(() => {
        promise(() => {
          let source : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [
              prop(prop(prop(library.val, "right"), "draft"), "design_text"),
            ])
          })
          let combined : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_6"), "reuseDesignItems"),
              [invoke(current_concept.val, []), source, selected_items.val],
            )
          })
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [prop(library.val, "catalogue")]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [prop(library.val, "right")]),
                invoke(response.val, [prop(library.val, "right")]),
                invoke(response.val, [synthetic_draft_response(combined)]),
              ]),
              undef(),
            )
          })
          wait(() => prepare_reuse(h)) |> ignore
          let before : V = @host.checked(() => invoke(field_snapshot.val, [h]))
          let requests : V = prop(prop(h, "requests"), "length")
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [invoke(field_snapshot.val, [h]), before],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              requests,
            ])
          })
          |> ignore
          let preview : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [
              prop(call(h, "el", [v("reuse-result")]), "textContent"),
            ])
          })
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(preview, "combined_design"), combined],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(preview, "selected_items"), selected_items.val],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(preview, "source_digest"),
              prop(prop(prop(library.val, "right"), "draft"), "design_digest"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-apply")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reuse-apply")])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                invoke(field_snapshot.val, [h]),
                invoke(concept_fields.val, [combined]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(call(prop(h, "requests"), "at", [v(-1.0)]), "parsed"),
                obj([("design_id", v("excavation-haul")), ("revision", v("r2"))]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(prop(h, "requests"), "every", [
                v((r : V) => {
                  call(
                    make(global_value("RegExp"), [
                      v("\\/(catalogue|open)$"),
                      v(""),
                    ]),
                    "test",
                    [prop(r, "url")],
                  )
                }),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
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
              prop(prop(h, "downloads"), "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("reuse-status")]), "textContent"),
              make(global_value("RegExp"), [
                v("no build or hardware action"),
                v(""),
              ]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reuse-apply")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              combine(requests, v(1)),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("save")])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(
                  prop(call(prop(h, "requests"), "at", [v(-1.0)]), "parsed"),
                  "design",
                ),
                combined,
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(false),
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
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R594 source groups restrict additions and visible conflicts retain current editable fields",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [prop(library.val, "catalogue")]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [prop(library.val, "right")]),
                invoke(response.val, [prop(library.val, "right")]),
              ]),
              undef(),
            )
          })
          wait(() => prepare_reuse(h)) |> ignore
          wait(() => call(h, "choose", [v("reuse-group"), v("mechanisms")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-scenarios")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          let preview : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [
              prop(call(h, "el", [v("reuse-result")]), "textContent"),
            ])
          })
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(preview, "selected_items"),
                obj([
                  ("mechanisms", sequence([v("excavator")])),
                  ("scenarios", sequence([])),
                ]),
              ],
            )
          })
          |> ignore
          wait(() => call(h, "click", [v("reuse-apply")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("scenarios")]), "value"),
              prop(
                invoke(concept_fields.val, [invoke(current_concept.val, [])]),
                "scenarios",
              ),
            ])
          })
          |> ignore
          let before : V = @host.checked(() => invoke(field_snapshot.val, [h]))
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("reuse-status")]), "textContent"),
              make(global_value("RegExp"), [
                v("Conflicting mechanisms ID excavator"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [invoke(field_snapshot.val, [h]), before],
            )
          })
          |> ignore
          wait(() => call(h, "choose", [v("reuse-group"), v("scenarios")]))
          |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(
                  prop(
                    prop(
                      call(global_value("JSON"), "parse", [
                        prop(call(h, "el", [v("reuse-result")]), "textContent"),
                      ]),
                      "combined_design",
                    ),
                    "validation",
                  ),
                  "scenarios",
                ),
                "length",
              ),
              v(4),
            ])
          })
          |> ignore
          wait(() => pick_items(h, sequence([]), sequence([]))) |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("reuse-status")]), "textContent"),
              make(global_value("RegExp"), [v("at least one"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-apply")]), "disabled"),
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
        "R594 preview invalidates after editor, source, group, item, close, Escape and library changes",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [prop(library.val, "catalogue")]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [prop(library.val, "right")]),
                invoke(response.val, [prop(library.val, "catalogue")]),
              ]),
              undef(),
            )
          })
          wait(() => prepare_reuse(h)) |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          wait(() => call(h, "fill", [v("name"), v("Changed current name")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-result")]), "textContent"),
              v(""),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          wait(() => call(h, "choose", [v("reuse-group"), v("mechanisms")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          wait(() => pick_items(h, sequence([v("mobility")]), sequence([])))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          wait(() => call(h, "choose", [v("reuse-source"), v("left")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(call(h, "el", [v("reuse-mechanisms")]), "selectedOptions"),
                "length",
              ),
              v(0),
            ])
          })
          |> ignore
          wait(() => pick_items(h, undef(), undef())) |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          wait(() => call(h, "click", [v("close")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          wait(() => call(prop(h, "dialog"), "dispatch", [v("cancel")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          wait(() => call(h, "click", [v("catalogue")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-preview")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-result")]), "textContent"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("name")]), "value"),
              v("Changed current name"),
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
        "R594 stale changed source and unreadable re-read fail without replacing fields or writing",
      ),
      v(() => {
        promise(() => {
          for failure in entries(sequence([v("changed"), v("missing")])) {
            let changed : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [
                prop(prop(prop(library.val, "right"), "draft"), "design_text"),
              ])
            })
            @host.checked(() => {
              put(
                lookup(prop(changed, "mechanisms"), v(0)),
                "kind",
                v("changed after inspection"),
              )
            })
            |> ignore
            let view : V = @host.checked(() => synthetic_draft_response(changed))
            let h : V = @host.checked(() => {
              harness(
                sequence([
                  invoke(response.val, [prop(library.val, "catalogue")]),
                  invoke(response.val, [prop(library.val, "left")]),
                  invoke(response.val, [prop(library.val, "right")]),
                  if truthy(v(same(failure, v("changed")))) {
                    invoke(response.val, [view])
                  } else {
                    invoke(response.val, [
                      obj([("message", v("Missing saved source"))]),
                      v(409),
                    ])
                  },
                ]),
                undef(),
              )
            })
            wait(() => prepare_reuse(h)) |> ignore
            wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
            let before : V = @host.checked(() => invoke(field_snapshot.val, [h]))
            wait(() => call(h, "click", [v("reuse-apply")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "deepEqual",
                [invoke(field_snapshot.val, [h]), before],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(h, "el", [v("reuse-apply")]), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("reuse-status")]), "textContent"),
                  make(global_value("RegExp"), [v("Reuse not applied"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("changed since|Missing saved"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(prop(h, "requests"), "every", [
                  v((r : V) => {
                    call(
                      make(global_value("RegExp"), [
                        v("\\/(catalogue|open)$"),
                        v(""),
                      ]),
                      "test",
                      [prop(r, "url")],
                    )
                  }),
                ]),
              ])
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
        "R594 delayed apply is single-flight and close newer source or newer editor suppresses stale copy",
      ),
      v(() => {
        promise(() => {
          for
            interrupt in entries(
              sequence([v("close"), v("source"), v("editor")]),
            ) {
            let mut release : V = undef()
            let h : V = @host.checked(() => {
              harness(
                sequence([
                  invoke(response.val, [prop(library.val, "catalogue")]),
                  invoke(response.val, [prop(library.val, "left")]),
                  invoke(response.val, [prop(library.val, "right")]),
                  v(() => {
                    make(global_value("Promise"), [
                      v((resolve : V) => {
                        release = resolve
                        release
                      }),
                    ])
                  }),
                ]),
                undef(),
              )
            })
            wait(() => prepare_reuse(h)) |> ignore
            wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
            let before : V = @host.checked(() => invoke(field_snapshot.val, [h]))
            let pending : V = @host.checked(() => {
              call(h, "click", [v("reuse-apply")])
            })
            while truthy(v(!truthy(release))) {
              wait(() => {
                make(global_value("Promise"), [
                  v((resolve : V) => {
                    invoke(global_value("setImmediate"), [resolve])
                  }),
                ])
              })
              |> ignore
            }
            let count : V = prop(prop(h, "requests"), "length")
            wait(() => {
              call(call(h, "el", [v("reuse-apply")]), "dispatch", [v("click")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(h, "requests"), "length"), count],
              )
            })
            |> ignore
            if truthy(v(same(interrupt, v("close")))) {
              wait(() => {
                call(call(h, "el", [v("close")]), "dispatch", [v("click")])
              })
              |> ignore
            } else if truthy(v(same(interrupt, v("source")))) {
              wait(() => call(h, "choose", [v("reuse-source"), v("left")]))
              |> ignore
            } else {
              wait(() => call(h, "fill", [v("name"), v("Newer target")]))
              |> ignore
            }
            @host.checked(() => {
              invoke(release, [
                invoke(response.val, [prop(library.val, "right")]),
              ])
            })
            |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "deepEqual",
                [
                  invoke(field_snapshot.val, [h]),
                  if truthy(v(same(interrupt, v("editor")))) {
                    merge([obj([]), before, obj([("name", v("Newer target"))])])
                  } else {
                    before
                  },
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(h, "el", [v("reuse-apply")]), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(h, "el", [v("export")]), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(h, "downloads"), "length"), v(0)],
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
        "R594 unconfirmed source permits selected declarations only and never copies old build readiness",
      ),
      v(() => {
        promise(() => {
          let partial : V = merge([
            obj([]),
            prop(library.val, "right"),
            obj([("state", v("unconfirmed")), ("package", absent)]),
          ])
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [prop(library.val, "catalogue")]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [partial]),
                invoke(response.val, [partial]),
              ]),
              undef(),
            )
          })
          wait(() => prepare_reuse(h)) |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          wait(() => call(h, "click", [v("reuse-apply")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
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
              prop(call(h, "el", [v("save")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("id")]), "value"),
              v("current-site"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("revision")]), "value"),
              v("r7"),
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
        "R594 apply checks target field bytes again even if a programmatic change omitted its input event",
      ),
      v(() => {
        promise(() => {
          let mut release : V = undef()
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [prop(library.val, "catalogue")]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [prop(library.val, "right")]),
                v(() => {
                  make(global_value("Promise"), [
                    v((resolve : V) => {
                      release = resolve
                      release
                    }),
                  ])
                }),
              ]),
              undef(),
            )
          })
          wait(() => prepare_reuse(h)) |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          let before : V = @host.checked(() => invoke(field_snapshot.val, [h]))
          let pending : V = @host.checked(() => {
            call(h, "click", [v("reuse-apply")])
          })
          while truthy(v(!truthy(release))) {
            wait(() => {
              make(global_value("Promise"), [
                v((resolve : V) => {
                  invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
          }
          @host.checked(() => {
            put(
              call(h, "el", [v("name")]),
              "value",
              v("Changed without an event"),
            )
          })
          |> ignore
          @host.checked(() => {
            invoke(release, [invoke(response.val, [prop(library.val, "right")])])
          })
          |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                invoke(field_snapshot.val, [h]),
                merge([
                  obj([]),
                  before,
                  obj([("name", v("Changed without an event"))]),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("reuse-status")]), "textContent"),
              make(global_value("RegExp"), [
                v(
                  "Reuse not applied: Source selection or editable fields changed",
                ),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reuse-apply")]), "disabled"),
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
        "R594 item labels and combined preview render source declarations strictly as text",
      ),
      v(() => {
        promise(() => {
          let source : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [
              prop(prop(prop(library.val, "right"), "draft"), "design_text"),
            ])
          })
          @host.checked(() => {
            put(
              lookup(prop(source, "mechanisms"), v(0)),
              "kind",
              v("<img src=x onerror=alert(1)> bounded scoop"),
            )
          })
          |> ignore
          let view : V = @host.checked(() => synthetic_draft_response(source))
          let catalogue : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [
              prop(library.val, "catalogue"),
            ])
          })
          @host.checked(() => {
            put(
              lookup(prop(catalogue, "entries"), v(1)),
              "design_digest",
              prop(prop(view, "draft"), "design_digest"),
            )
          })
          |> ignore
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [catalogue]),
                invoke(response.val, [prop(library.val, "left")]),
                invoke(response.val, [view]),
                invoke(response.val, [view]),
              ]),
              undef(),
            )
          })
          wait(() => prepare_reuse(h)) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(
                  prop(call(h, "el", [v("reuse-mechanisms")]), "children"),
                  v(0),
                ),
                "textContent",
              ),
              combine(
                v("excavator | "),
                prop(lookup(prop(source, "mechanisms"), v(0)), "kind"),
              ),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("reuse-preview")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("reuse-result")]), "textContent"),
              make(global_value("RegExp"), [v("<img src=x"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                prop(prop(h, "root"), "markup"),
                make(global_value("RegExp"), [v("<img src=x"), v("")]),
              ],
            )
          })
          |> ignore
          wait(() => call(h, "click", [v("reuse-apply")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(
                prop(call(h, "el", [v("mechanisms")]), "value"),
                "includes",
                [prop(lookup(prop(source, "mechanisms"), v(0)), "kind")],
              ),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(prop(h, "requests"), "every", [
                v((r : V) => {
                  call(
                    make(global_value("RegExp"), [
                      v("\\/(catalogue|open)$"),
                      v(""),
                    ]),
                    "test",
                    [prop(r, "url")],
                  )
                }),
              ]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    portable_text.val = v(() => {
      call(global_value("JSON"), "stringify", [envelope.val])
    })
    rehash_packet.val = v((packet : V) => {
      let package_json : V = call(global_value("JSON"), "stringify", [packet])
      return call(global_value("JSON"), "stringify", [
        obj([
          ("contract_id", prop(envelope.val, "contract_id")),
          ("package_json", package_json),
          (
            "package_digest",
            combine(
              v("sha256:"),
              call(
                call(
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "createHash"),
                    [v("sha256")],
                  ),
                  "update",
                  [package_json],
                ),
                "digest",
                [v("hex")],
              ),
            ),
          ),
        ]),
      ])
    })
    altered_portable.val = v((mutate : V) => {
      let packet : V = call(global_value("JSON"), "parse", [
        prop(envelope.val, "package_json"),
      ])
      let source : V = call(prop(packet, "sources"), "find", [
        v((item : V) => {
          v(same(prop(item, "artifact_ref"), prop(packet, "design_ref")))
        }),
      ])
      let design : V = call(global_value("JSON"), "parse", [
        prop(source, "text"),
      ])
      invoke(mutate, [design, packet]) |> ignore
      put(source, "text", call(global_value("JSON"), "stringify", [design]))
      |> ignore
      put(
        source,
        "digest",
        combine(
          v("sha256:"),
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
                v("sha256"),
              ]),
              "update",
              [prop(source, "text")],
            ),
            "digest",
            [v("hex")],
          ),
        ),
      )
      |> ignore
      return invoke(rehash_packet.val, [packet])
    })
    file_for.val = v((arg_0 : V, arg_1 : V) => {
      let text : V = default_value(arg_0, () => invoke(portable_text.val, []))
      let name : V = default_value(arg_1, () => v("from-other-workspace.json"))
      obj([
        ("name", name),
        ("size", call(global_value("Buffer"), "byteLength", [text])),
        ("text", v(() => promise(() => { return text }))),
      ])
    })
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R608 native exported envelope exposes only digest-bound editable design and source identity",
      ),
      v(() => {
        promise(() => {
          let source : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_6"), "inspectPortableConcept"),
              [invoke(portable_text.val, [])],
            )
          })
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(source, "design"),
                invoke(
                  prop(prop(api_bindings, "dependency_6"), "excavationDraft"),
                  [],
                ),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                call(call(global_value("Object"), "keys", [source]), "sort", []),
                sequence([v("design"), v("source")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(source, "source"),
                obj([
                  ("design_id", v("excavation-haul")),
                  ("revision", v("r1")),
                  (
                    "design_ref",
                    v("books/excavation-haul/r1/design/robot-design.json"),
                  ),
                  (
                    "design_digest",
                    prop(prop(built.val, "draft"), "design_digest"),
                  ),
                  ("package_digest", prop(envelope.val, "package_digest")),
                  (
                    "verified_sources",
                    call(
                      prop(
                        call(global_value("JSON"), "parse", [
                          prop(envelope.val, "package_json"),
                        ]),
                        "sources",
                      ),
                      "map",
                      [
                        v((arg_0 : V) => {
                          let group_45581 : V = arg_0
                          let artifact_ref : V = prop(
                            group_45581, "artifact_ref",
                          )
                          let digest : V = prop(group_45581, "digest")
                          obj([
                            ("artifact_ref", artifact_ref),
                            ("digest", digest),
                          ])
                        }),
                      ],
                    ),
                  ),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                call(global_value("JSON"), "stringify", [source]),
                make(global_value("RegExp"), [
                  v(
                    "robobook_ready|validation_status|physical_ready|run-receipt",
                  ),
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
        "R608 tampered envelope and every source digest are rejected before preview",
      ),
      v(() => {
        promise(() => {
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "inspectPortableConcept",
                  ),
                  [
                    call(global_value("JSON"), "stringify", [
                      merge([
                        obj([]),
                        envelope.val,
                        obj([
                          (
                            "package_json",
                            combine(prop(envelope.val, "package_json"), v(" ")),
                          ),
                        ]),
                      ]),
                    ]),
                  ],
                ),
                make(global_value("RegExp"), [v("digest"), v("")]),
              ],
            )
          })
          |> ignore
          for i = v(0); truthy(v(number(i) < 8.0)); i = v(number(i) + 1.0) {
            let packet : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [
                prop(envelope.val, "package_json"),
              ])
            })
            @host.checked(() => {
              put(
                lookup(prop(packet, "sources"), i),
                "text",
                combine(
                  prop(lookup(prop(packet, "sources"), i), "text"),
                  v(" altered"),
                ),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "inspectPortableConcept",
                    ),
                    [invoke(rehash_packet.val, [packet])],
                  ),
                  make(global_value("RegExp"), [v("digest mismatch"), v("")]),
                ],
              )
            })
            |> ignore
          }
          for
            change in entries(
              sequence([
                v((p : V) => put(p, "design_ref", v("elsewhere"))),
                v((p : V) => {
                  put(
                    prop(p, "robot_artifact"),
                    "robot_json_sha256",
                    call(v("0"), "repeat", [v(64)]),
                  )
                }),
                v((p : V) => call(prop(p, "sources"), "pop", [])),
                v((p : V) => {
                  put(
                    prop(p, "sources"),
                    string(v(1)),
                    lookup(prop(p, "sources"), v(0)),
                  )
                }),
                v((p : V) => put(p, "physical_execution_allowed", v(true))),
                v((p : V) => put(p, "review_required", v(false))),
              ]),
            ) {
            let packet : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [
                prop(envelope.val, "package_json"),
              ])
            })
            @host.checked(() => invoke(change, [packet])) |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "inspectPortableConcept",
                    ),
                    [invoke(rehash_packet.val, [packet])],
                  ),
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
        "R608 self-consistently rehashed embedded identity class and authority mismatches reject",
      ),
      v(() => {
        promise(() => {
          for
            change in entries(
              sequence([
                v((d : V) => put(d, "design_id", v("other"))),
                v((d : V) => put(d, "revision", v("other"))),
                v((d : V) => put(d, "contract_id", v("other"))),
                v((d : V) => put(prop(d, "mission"), "authority", v("physical"))),
                v((d : V) => put(prop(d, "mission"), "robot_class", v("other"))),
              ]),
            ) {
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "inspectPortableConcept",
                    ),
                    [invoke(altered_portable.val, [change])],
                  ),
                  make(global_value("RegExp"), [v("embedded design"), v("")]),
                ],
              )
            })
            |> ignore
          }
          for
            value in entries(
              sequence([
                v("../escape"),
                v(""),
                v("UPPER"),
                call(v("x"), "repeat", [v(65)]),
                absent,
              ]),
            ) {
            let packet : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [
                prop(envelope.val, "package_json"),
              ])
            })
            @host.checked(() => put(packet, "design_id", value)) |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "inspectPortableConcept",
                    ),
                    [invoke(rehash_packet.val, [packet])],
                  ),
                  make(global_value("RegExp"), [v("lowercase slugs"), v("")]),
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
        "R608 unknown design fields, stripped values and unsupported editor round-trips fail closed",
      ),
      v(() => {
        promise(() => {
          for
            change in entries(
              sequence([
                v((d : V) => {
                  put(d, "geometry", obj([("secret", v("unsupported"))]))
                }),
                v((d : V) => {
                  put(prop(d, "mission"), "calibration", v("foreign"))
                }),
                v((d : V) => {
                  put(lookup(prop(d, "mechanisms"), v(0)), "length", v(4))
                }),
                v((d : V) => {
                  put(
                    lookup(prop(prop(d, "validation"), "scenarios"), v(0)),
                    "receipt",
                    v("accepted"),
                  )
                }),
                v((d : V) => put(prop(d, "validation"), "accepted", v(true))),
                v((d : V) => put(prop(d, "constraints"), "acceleration", v(1))),
                v((d : V) => {
                  put(
                    prop(prop(d, "constraints"), "commanded_speed_mps"),
                    "units",
                    v("m/s"),
                  )
                }),
                v((d : V) => put(prop(d, "mission"), "name", v(" spaced "))),
                v((d : V) => put(prop(d, "mission"), "name", v("two\nlines"))),
                v((d : V) => put(prop(d, "mission"), "name", v(""))),
                v((d : V) => {
                  put(
                    prop(d, "task_loop"),
                    string(v(0)),
                    combine(
                      lookup(prop(d, "task_loop"), v(0)),
                      v("\nextra step"),
                    ),
                  )
                }),
                v((d : V) => {
                  put(
                    lookup(prop(d, "mechanisms"), v(0)),
                    "kind",
                    v(" trimmed "),
                  )
                }),
                v((d : V) => {
                  put(
                    lookup(prop(prop(d, "validation"), "scenarios"), v(0)),
                    "id",
                    v("pipe | id"),
                  )
                }),
                v((d : V) => {
                  put(
                    prop(prop(d, "constraints"), "commanded_speed_mps"),
                    "max",
                    v(0.9),
                  )
                }),
                v((d : V) => put(d, "task_loop", sequence([]))),
                v((d : V) => {
                  put(lookup(prop(d, "mechanisms"), v(0)), "kind", v(7))
                }),
                v((d : V) => put(prop(d, "mission"), "name", absent)),
              ]),
            ) {
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "inspectPortableConcept",
                    ),
                    [invoke(altered_portable.val, [change])],
                  ),
                  make(global_value("RegExp"), [v("losslessly editable"), v("")]),
                ],
              )
            })
            |> ignore
          }
          let reordered : V = @host.checked(() => {
            invoke(altered_portable.val, [
              v((d : V) => {
                put(
                  d,
                  "mission",
                  obj([
                    ("robot_class", prop(prop(d, "mission"), "robot_class")),
                    ("name", prop(prop(d, "mission"), "name")),
                    ("authority", prop(prop(d, "mission"), "authority")),
                  ]),
                )
                |> ignore
                undef()
              }),
            ])
          })
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(
                wait(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "inspectPortableConcept",
                    ),
                    [reordered],
                  )
                }),
                "design",
              ),
              invoke(
                prop(prop(api_bindings, "dependency_6"), "excavationDraft"),
                [],
              ),
            ],
          )
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R608 production file controls inspect and preview locally then replace into ordinary separate save",
      ),
      v(() => {
        promise(() => {
          let local_value : V = @host.checked(() => {
            merge([
              obj([]),
              invoke(
                prop(prop(api_bindings, "dependency_6"), "excavationDraft"),
                [],
              ),
              obj([("design_id", v("local-rover")), ("revision", v("r8"))]),
            ])
          })
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [synthetic_draft_response(local_value)]),
              ]),
              undef(),
            )
          })
          wait(() => invoke(set_concept.val, [h])) |> ignore
          let before : V = @host.checked(() => invoke(field_snapshot.val, [h]))
          wait(() => portable_preview(h, undef(), undef(), undef())) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [invoke(field_snapshot.val, [h]), before],
            )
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
              prop(prop(h, "downloads"), "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(
                  call(global_value("JSON"), "parse", [
                    prop(call(h, "el", [v("portable-source")]), "textContent"),
                  ]),
                  "editable_design",
                ),
                invoke(
                  prop(prop(api_bindings, "dependency_6"), "excavationDraft"),
                  [],
                ),
              ],
            )
          })
          |> ignore
          let verified_sources : V = @host.checked(() => {
            call(
              prop(
                call(global_value("JSON"), "parse", [
                  prop(envelope.val, "package_json"),
                ]),
                "sources",
              ),
              "map",
              [
                v((arg_0 : V) => {
                  let group_49089 : V = arg_0
                  let artifact_ref : V = prop(group_49089, "artifact_ref")
                  let digest : V = prop(group_49089, "digest")
                  obj([("artifact_ref", artifact_ref), ("digest", digest)])
                }),
              ],
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(verified_sources, "length"),
              v(8),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    call(global_value("JSON"), "parse", [
                      prop(call(h, "el", [v("portable-source")]), "textContent"),
                    ]),
                    "source",
                  ),
                  "verified_sources",
                ),
                verified_sources,
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    call(global_value("JSON"), "parse", [
                      prop(call(h, "el", [v("portable-result")]), "textContent"),
                    ]),
                    "source",
                  ),
                  "verified_sources",
                ),
                verified_sources,
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(
                  call(global_value("JSON"), "parse", [
                    prop(call(h, "el", [v("portable-result")]), "textContent"),
                  ]),
                  "replacement_design",
                ),
                local_value,
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(prop(h, "root"), "markup"),
              make(global_value("RegExp"), [
                v("type=\"file\" accept=\".json,application\\/json\""),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("portable-status")]), "textContent"),
              make(global_value("RegExp"), [v("Preview only"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("portable-apply")])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                invoke(field_snapshot.val, [h]),
                invoke(concept_fields.val, [local_value]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("portable-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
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
              prop(prop(h, "requests"), "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "downloads"), "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("portable-status")]), "textContent"),
              make(global_value("RegExp"), [
                v("validation acceptance was not transferred"),
                v(""),
              ]),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("portable-apply")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(0),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("save")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(lookup(prop(h, "requests"), v(0)), "url"),
              make(global_value("RegExp"), [v("\\/save$"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(
                  prop(lookup(prop(h, "requests"), v(0)), "parsed"),
                  "design",
                ),
                local_value,
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(false),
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
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                call(global_value("JSON"), "stringify", [
                  prop(lookup(prop(h, "requests"), v(0)), "parsed"),
                ]),
                make(global_value("RegExp"), [
                  v("package_json|robobook_ready|validation_status"),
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
        "R608 replacement preserves unsaved work on cancellation and consumes its preview",
      ),
      v(() => {
        promise(() => {
          let mut confirmations : V = v(0)
          let h : V = @host.checked(() => {
            harness(
              sequence([]),
              v(() => {
                ({
                  let prior = confirmations
                  ({
                    confirmations = combine(confirmations, v(1))
                    confirmations
                  })
                  |> ignore
                  prior
                })
                |> ignore
                return v(false)
              }),
            )
          })
          wait(() => invoke(set_concept.val, [h])) |> ignore
          let before : V = @host.checked(() => invoke(field_snapshot.val, [h]))
          wait(() => portable_preview(h, undef(), undef(), undef())) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              confirmations,
              v(0),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("portable-apply")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              confirmations,
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [invoke(field_snapshot.val, [h]), before],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("portable-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("portable-status")]), "textContent"),
              make(global_value("RegExp"), [v("canceled"), v("")]),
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
        "R608 source tuple and known local revisions reject while a changed ID or revision permits preview",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([invoke(response.val, [prop(library.val, "catalogue")])]),
              undef(),
            )
          })
          wait(() => {
            portable_preview(
              h,
              invoke(portable_text.val, []),
              v("excavation-haul"),
              v("r1"),
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("portable-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("portable-status")]), "textContent"),
              make(global_value("RegExp"), [v("different from"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "fill", [v("portable-revision"), v("r2")]))
          |> ignore
          wait(() => call(h, "click", [v("portable-preview")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("portable-apply")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("catalogue")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("portable-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("portable-preview")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("portable-status")]), "textContent"),
              make(global_value("RegExp"), [v("already known"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "fill", [v("portable-id"), v("local-site")]))
          |> ignore
          wait(() => call(h, "fill", [v("portable-revision"), v("r1")]))
          |> ignore
          wait(() => call(h, "click", [v("portable-preview")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("portable-apply")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          for
            value in entries(
              sequence([
                v(""),
                v("../bad"),
                v("BAD"),
                call(v("x"), "repeat", [v(65)]),
              ]),
            ) {
            wait(() => call(h, "fill", [v("portable-id"), value])) |> ignore
            wait(() => call(h, "click", [v("portable-preview")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("portable-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
          }
          let saved_design : V = @host.checked(() => {
            merge([
              obj([]),
              invoke(
                prop(prop(api_bindings, "dependency_6"), "excavationDraft"),
                [],
              ),
              obj([("design_id", v("saved-local")), ("revision", v("r7"))]),
            ])
          })
          let saved : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [synthetic_draft_response(saved_design)]),
              ]),
              undef(),
            )
          })
          wait(() => call(saved, "fill", [v("id"), v("saved-local")])) |> ignore
          wait(() => call(saved, "fill", [v("revision"), v("r7")])) |> ignore
          wait(() => call(saved, "click", [v("open")])) |> ignore
          wait(() => {
            portable_preview(
              saved,
              invoke(portable_text.val, []),
              v("saved-local"),
              v("r7"),
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(saved, "el", [v("portable-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(saved, "el", [v("portable-status")]), "textContent"),
              make(global_value("RegExp"), [v("already known"), v("")]),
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
        "R608 applied concept invalidates prior local build and rehearsal without inheriting export readiness",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(sequence([invoke(response.val, [built.val])]), undef())
          })
          wait(() => select_value(h)) |> ignore
          wait(() => call(h, "click", [v("open")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("export")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          wait(() => portable_preview(h, undef(), undef(), undef())) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("export")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          wait(() => call(h, "click", [v("portable-apply")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("export")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(mr.val, [h, v("start")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("state")]), "textContent"),
              make(global_value("RegExp"), [v("Unsaved"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("export-status")]), "textContent"),
              make(global_value("RegExp"), [v("No export"), v("")]),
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
        "R608 file, target, editor, close and Escape changes invalidate portable previews",
      ),
      v(() => {
        promise(() => {
          for
            interrupt in entries(
              sequence([
                v("file"),
                v("identity"),
                v("editor"),
                v("close"),
                v("escape"),
              ]),
            ) {
            let h : V = @host.checked(() => harness(undef(), undef()))
            wait(() => invoke(set_concept.val, [h])) |> ignore
            wait(() => portable_preview(h, undef(), undef(), undef())) |> ignore
            if truthy(v(same(interrupt, v("file")))) {
              wait(() => choose_portable(h, undef())) |> ignore
            }
            if truthy(v(same(interrupt, v("identity")))) {
              wait(() => call(h, "fill", [v("portable-id"), v("newer")]))
              |> ignore
            }
            if truthy(v(same(interrupt, v("editor")))) {
              wait(() => call(h, "fill", [v("name"), v("Keep newer draft")]))
              |> ignore
            }
            if truthy(v(same(interrupt, v("close")))) {
              wait(() => call(h, "click", [v("close")])) |> ignore
            }
            if truthy(v(same(interrupt, v("escape")))) {
              wait(() => call(prop(h, "dialog"), "dispatch", [v("cancel")]))
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("portable-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("portable-result")]), "textContent"),
                  v(""),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(h, "requests"), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("name")]), "value"),
                  if truthy(v(same(interrupt, v("editor")))) {
                    v("Keep newer draft")
                  } else {
                    prop(
                      prop(invoke(current_concept.val, []), "mission"),
                      "name",
                    )
                  },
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
        "R608 apply rechecks exact editor bytes and identity even without input events",
      ),
      v(() => {
        promise(() => {
          for
            target in entries(
              sequence([v("name"), v("portable-id"), v("portable-file")]),
            ) {
            let h : V = @host.checked(() => harness(undef(), undef()))
            wait(() => invoke(set_concept.val, [h])) |> ignore
            wait(() => portable_preview(h, undef(), undef(), undef())) |> ignore
            if truthy(v(same(target, v("portable-file")))) {
              @host.checked(() => {
                put(
                  call(h, "el", [target]),
                  "files",
                  sequence([invoke(file_for.val, [])]),
                )
              })
              |> ignore
            } else {
              @host.checked(() => {
                put(
                  call(h, "el", [target]),
                  "value",
                  combine(prop(call(h, "el", [target]), "value"), v(" ")),
                )
              })
              |> ignore
            }
            let before : V = @host.checked(() => invoke(field_snapshot.val, [h]))
            wait(() => call(h, "click", [v("portable-apply")])) |> ignore
            if truthy(v(same(target, v("portable-id")))) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(call(h, "el", [v("id")]), "value"), v("local-rover")],
                )
              })
              |> ignore
            } else {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "deepEqual",
                  [invoke(field_snapshot.val, [h]), before],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "match",
                  [
                    prop(call(h, "el", [v("portable-status")]), "textContent"),
                    make(global_value("RegExp"), [v("changed"), v("")]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(call(h, "el", [v("portable-apply")]), "disabled"),
                    v(true),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(h, "requests"), "length"), v(0)],
              )
            })
            |> ignore
          }
          let h : V = @host.checked(() => harness(undef(), undef()))
          wait(() => portable_preview(h, undef(), undef(), undef())) |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("portable-revision")]), "value", v("newer"))
          })
          |> ignore
          wait(() => call(h, "click", [v("portable-apply")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("portable-status")]), "textContent"),
              make(global_value("RegExp"), [v("changed"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(
              call(h, "el", [v("portable-file")]),
              "files",
              sequence([invoke(file_for.val, [])]),
            )
          })
          |> ignore
          wait(() => call(h, "click", [v("portable-preview")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("portable-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("portable-status")]), "textContent"),
              make(global_value("RegExp"), [v("selected file changed"), v("")]),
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
        "R608 local file reading is single-flight and interrupted callbacks cannot replace newer state",
      ),
      v(() => {
        promise(() => {
          for
            interrupt in entries(
              sequence([
                v("close"),
                v("escape"),
                v("file"),
                v("editor"),
                v("identity"),
              ]),
            ) {
            let mut release : V = undef()
            let mut reads : V = v(0)
            let h : V = @host.checked(() => harness(undef(), undef()))
            wait(() => invoke(set_concept.val, [h])) |> ignore
            let file : V = @host.checked(() => {
              obj([
                (
                  "size",
                  call(global_value("Buffer"), "byteLength", [
                    invoke(portable_text.val, []),
                  ]),
                ),
                (
                  "text",
                  v(() => {
                    ({
                      let prior = reads
                      ({
                        reads = combine(reads, v(1))
                        reads
                      })
                      |> ignore
                      prior
                    })
                    |> ignore
                    return make(global_value("Promise"), [
                      v((resolve : V) => {
                        release = resolve
                        release
                      }),
                    ])
                  }),
                ),
              ])
            })
            wait(() => choose_portable(h, file)) |> ignore
            let pending : V = @host.checked(() => {
              call(h, "click", [v("portable-inspect")])
            })
            while truthy(v(!truthy(release))) {
              wait(() => {
                make(global_value("Promise"), [
                  v((resolve : V) => {
                    invoke(global_value("setImmediate"), [resolve])
                  }),
                ])
              })
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(h, "el", [v("portable-file")]), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => {
              call(call(h, "el", [v("portable-inspect")]), "dispatch", [
                v("click"),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [reads, v(1)],
              )
            })
            |> ignore
            if truthy(v(same(interrupt, v("close")))) {
              wait(() => {
                call(call(h, "el", [v("close")]), "dispatch", [v("click")])
              })
              |> ignore
            }
            if truthy(v(same(interrupt, v("escape")))) {
              wait(() => call(prop(h, "dialog"), "dispatch", [v("cancel")]))
              |> ignore
            }
            if truthy(v(same(interrupt, v("file")))) {
              wait(() => choose_portable(h, undef())) |> ignore
            }
            if truthy(v(same(interrupt, v("editor")))) {
              wait(() => call(h, "fill", [v("name"), v("Newer draft")]))
              |> ignore
            }
            if truthy(v(same(interrupt, v("identity")))) {
              wait(() => call(h, "fill", [v("portable-id"), v("newer")]))
              |> ignore
            }
            @host.checked(() => invoke(release, [invoke(portable_text.val, [])]))
            |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("portable-source")]), "textContent"),
                  v(""),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("portable-preview")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("portable-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(h, "requests"), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("name")]), "value"),
                  if truthy(v(same(interrupt, v("editor")))) {
                    v("Newer draft")
                  } else {
                    prop(
                      prop(invoke(current_concept.val, []), "mission"),
                      "name",
                    )
                  },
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
        "R608 invalid, unreadable and oversized files clear prior import without altering editor",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness(undef(), undef()))
          wait(() => invoke(set_concept.val, [h])) |> ignore
          let before : V = @host.checked(() => invoke(field_snapshot.val, [h]))
          for
            file in entries(
              sequence([
                invoke(file_for.val, [v("{broken")]),
                invoke(file_for.val, [v("{}")]),
                invoke(file_for.val, [v("null")]),
                obj([
                  ("size", combine(v(2.0 * 1024.0 * 1024.0), v(1))),
                  (
                    "text",
                    v(() => {
                      return throw_value(
                        invoke(global_value("Error"), [
                          v("must not read oversized file"),
                        ]),
                      )
                    }),
                  ),
                ]),
                obj([
                  ("size", v(1)),
                  (
                    "text",
                    v(() => {
                      promise(() => {
                        return @host.reject(
                          invoke(global_value("Error"), [
                            v("File access failed"),
                          ]),
                        )
                      })
                    }),
                  ),
                ]),
                invoke(file_for.val, [v("")]),
              ]),
            ) {
            wait(() => portable_preview(h, undef(), undef(), undef())) |> ignore
            wait(() => choose_portable(h, file)) |> ignore
            wait(() => call(h, "click", [v("portable-inspect")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("portable-preview")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("portable-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("portable-source")]), "textContent"),
                  v(""),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "deepEqual",
                [invoke(field_snapshot.val, [h]), before],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(h, "requests"), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("portable-status")]), "textContent"),
                  make(global_value("RegExp"), [v("rejected"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "doesNotMatch",
                [
                  prop(call(h, "el", [v("portable-status")]), "textContent"),
                  make(global_value("RegExp"), [v("must not read"), v("")]),
                ],
              )
            })
            |> ignore
          }
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "inspectPortableConcept",
                  ),
                  [call(v("é"), "repeat", [combine(v(1024.0 * 1024.0), v(1))])],
                ),
                make(global_value("RegExp"), [v("2 MiB"), v("")]),
              ],
            )
          })
          |> ignore
          wait(() => choose_portable(h, absent)) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("portable-inspect")]), "disabled"),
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
        "R608 local immutable-save conflict is visible and never silently renames or retries",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                invoke(response.val, [
                  obj([("message", v("Revision already exists"))]),
                  v(409),
                ]),
              ]),
              undef(),
            )
          })
          wait(() => portable_preview(h, undef(), undef(), undef())) |> ignore
          wait(() => call(h, "click", [v("portable-apply")])) |> ignore
          let before : V = @host.checked(() => invoke(field_snapshot.val, [h]))
          wait(() => call(h, "click", [v("save")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [invoke(field_snapshot.val, [h]), before],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [
                v("already exists.*no retry"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("save")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("build")]), "disabled"),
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
          wait(() => call(h, "click", [v("save")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(1),
            ])
          })
          |> ignore
          wait(() => portable_preview(h, undef(), undef(), undef())) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("portable-apply")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("portable-status")]), "textContent"),
              make(global_value("RegExp"), [v("unconfirmed"), v("")]),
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
        "R608 portable names and concept text remain text while reload starts without imported state",
      ),
      v(() => {
        promise(() => {
          let text : V = @host.checked(() => {
            invoke(altered_portable.val, [
              v((d : V) => {
                put(
                  prop(d, "mission"),
                  "name",
                  v("<img src=x onerror=alert(1)>"),
                )
                |> ignore
                put(
                  lookup(prop(d, "mechanisms"), v(0)),
                  "kind",
                  v("<script>no execution</script>"),
                )
                |> ignore
                undef()
              }),
            ])
          })
          let h : V = @host.checked(() => harness(undef(), undef()))
          wait(() => portable_preview(h, text, undef(), undef())) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("portable-source")]), "textContent"),
              make(global_value("RegExp"), [v("<img src=x"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("portable-result")]), "textContent"),
              make(global_value("RegExp"), [v("<script>"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                prop(prop(h, "root"), "markup"),
                make(global_value("RegExp"), [v("<img src=x|<script>"), v("")]),
              ],
            )
          })
          |> ignore
          wait(() => call(h, "click", [v("portable-apply")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("name")]), "value"),
              v("<img src=x onerror=alert(1)>"),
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
          let fresh : V = @host.checked(() => harness(undef(), undef()))
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(fresh, "el", [v("portable-source")]), "textContent"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(fresh, "el", [v("portable-preview")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(fresh, "el", [v("portable-apply")]), "disabled"),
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
        "R608 textarea CR and CRLF normalization cannot silently alter portable declarations",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => harness(undef(), undef()))
          wait(() => invoke(set_concept.val, [h])) |> ignore
          let before : V = @host.checked(() => invoke(field_snapshot.val, [h]))
          let control : V = @host.checked(() => {
            make(prop(api_bindings, "Element"), [v("textarea")])
          })
          @host.checked(() => put(control, "value", v("First\rsecond\r\nthird")))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(control, "value"),
              v("First\nsecond\nthird"),
            ])
          })
          |> ignore
          for newline in entries(sequence([v("\r"), v("\r\n")])) {
            for
              change in entries(
                sequence([
                  v((d : V) => {
                    put(
                      prop(d, "task_loop"),
                      string(v(0)),
                      v("First" + string(newline) + "second"),
                    )
                  }),
                  v((d : V) => {
                    put(
                      lookup(prop(d, "mechanisms"), v(0)),
                      "kind",
                      v("scoop" + string(newline) + "second"),
                    )
                  }),
                  v((d : V) => {
                    put(
                      lookup(prop(prop(d, "validation"), "scenarios"), v(0)),
                      "expected",
                      v("safe" + string(newline) + "second"),
                    )
                  }),
                  v((d : V) => {
                    put(
                      lookup(prop(prop(d, "validation"), "scenarios"), v(0)),
                      "id",
                      v("scenario" + string(newline) + "second"),
                    )
                  }),
                ]),
              ) {
              let text : V = @host.checked(() => {
                invoke(altered_portable.val, [change])
              })
              wait(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "rejects",
                  [
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_6"),
                        "inspectPortableConcept",
                      ),
                      [text],
                    ),
                    make(global_value("RegExp"), [
                      v("losslessly editable"),
                      v(""),
                    ]),
                  ],
                )
              })
              |> ignore
              wait(() => choose_portable(h, invoke(file_for.val, [text])))
              |> ignore
              wait(() => call(h, "click", [v("portable-inspect")])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "deepEqual",
                  [invoke(field_snapshot.val, [h]), before],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(call(h, "el", [v("portable-preview")]), "disabled"),
                    v(true),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(call(h, "el", [v("portable-apply")]), "disabled"),
                    v(true),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(prop(h, "requests"), "length"), v(0)],
                )
              })
              |> ignore
            }
          }
          undef()
        })
      }),
    ])
    |> ignore
    obj([])
  })
}
