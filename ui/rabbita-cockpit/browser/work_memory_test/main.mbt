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
  lookup,
  truthy,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  optional_method,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let plan : Ref[V] = Ref(undef())

///|
let ready : Ref[V] = Ref(undef())

///|
let recorded : Ref[V] = Ref(undef())

///|
fn setup(t : V, validate : V) -> V {
  let group_639 : V = make(prop(prop(api_bindings, "dependency_3"), "JSDOM"), [
    v(
      "<main class=\"app-shell\" data-book=\"/robot\" data-robot-id=\"e1\"\n    data-robot-context=\"workspace\" data-snapshot-state=\"ready\">\n    <select id=\"workspace-robot\"><option>workspace</option><option>g1-simulation</option></select>\n    <button data-workspace=\"data\"></button><aside id=\"saved-work\"></aside></main>",
    ),
    obj([("url", v("http://localhost/")), ("pretendToBeVisual", v(true))]),
  ])
  let window : V = prop(group_639, "window")
  invoke(prop(prop(api_bindings, "dependency_0"), "installTestDialogs"), [
    window,
  ])
  |> ignore
  call(t, "after", [v(() => call(window, "close", []))]) |> ignore
  let app : V = prop(prop(window, "document"), "body")
  let scope : V = prop(call(app, "querySelector", [v("main")]), "dataset")
  let memory : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "workMemory"),
    [app, validate],
  )
  let slot : V = call(app, "querySelector", [v("aside")])
  let calls : V = sequence([])
  let panels : V = obj([
    (
      "restore",
      v((name : V) => {
        promise(() => {
          @host.checked(() => call(calls, "push", [sequence([v("read"), name])]))
          |> ignore
          return ready.val
        })
      }),
    ),
    (
      "reset",
      v(() => {
        call(calls, "push", [sequence([v("reset")])]) |> ignore
        undef()
      }),
    ),
    (
      "openPlan",
      v((name : V) => {
        call(calls, "push", [sequence([v("open"), name])]) |> ignore
        undef()
      }),
    ),
    ("hasDraft", v(() => v(false))),
  ])
  let save : V = v((value : V) => {
    call(prop(window, "localStorage"), "setItem", [
      call(global_value("JSON"), "stringify", [
        sequence([
          v("moonrobo.view.v1"),
          prop(scope, "book"),
          prop(scope, "robotId"),
        ]),
      ]),
      call(global_value("JSON"), "stringify", [value]),
    ])
  })
  let mut sync : V = undef()
  sync = v(() => call(memory, "sync", [panels]))
  return obj([
    ("window", window),
    ("app", app),
    ("scope", scope),
    ("slot", slot),
    ("panels", panels),
    ("save", save),
    ("sync", sync),
    ("calls", calls),
    ("hooks", prop(memory, "hooks")),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    plan.val = obj([("kind", v("plan")), ("name", v("Cup <run>"))])
    ready.val = obj([
      ("name", prop(plan.val, "name")),
      ("status", v("ready")),
      ("missing", v(2)),
      ("recorded", v(4)),
    ])
    recorded.val = obj([
      ("kind", v("g1")),
      ("experimentId", v("winter")),
      ("section", v("replay")),
      ("seed", v(0)),
      ("trialKey", v("left")),
      ("checkpointChecksum", v("checkpoint")),
      ("physicsChecksum", v("physics")),
      ("timeS", v(0)),
      ("mode", v("candidate")),
      ("clipId", v("step")),
      ("clipTimeS", v(0.26)),
      ("modelChecksum", v("model")),
    ])
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v("only a view identifier and replay position survive serialization"),
      v(() => {
        for view in entries(sequence([plan.val, recorded.val])) {
          let extra : V = merge([
            obj([]),
            view,
            obj([
              ("approval", v("old")),
              ("command", v("old")),
              ("receipt", obj([])),
              ("target", v(5)),
              ("coverage", v(42)),
            ]),
          ])
          call(
            prop(prop(api_bindings, "dependency_2"), "default"),
            "deepEqual",
            [
              invoke(
                prop(prop(api_bindings, "dependency_4"), "viewReference"),
                [extra, v(same(view, recorded.val))],
              ),
              view,
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
            invoke(prop(prop(api_bindings, "dependency_4"), "viewReference"), [
              extra,
              v(!same(view, recorded.val)),
            ]),
            absent,
          ])
          |> ignore
        }
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          invoke(prop(prop(api_bindings, "dependency_4"), "viewReference"), [
            merge([obj([]), recorded.val, obj([("seed", obj([]))])]),
            v(true),
          ]),
          absent,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          invoke(prop(prop(api_bindings, "dependency_4"), "viewReference"), [
            merge([obj([]), recorded.val, obj([("section", v("command"))])]),
            v(true),
          ]),
          absent,
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "a saved plan is read once, never opened implicitly, and rechecked after refresh",
      ),
      v((t : V) => {
        promise(() => {
          let h : V = @host.checked(() => setup(t, undef()))
          @host.checked(() => {
            call(h, "save", [
              merge([obj([]), plan.val, obj([("complete", v(true))])]),
            ])
          })
          |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                call(prop(h, "slot"), "querySelector", [v("button")]),
                "textContent",
              ),
              v("Continue comparison"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                call(prop(h, "slot"), "querySelector", [v("h2")]),
                "textContent",
              ),
              prop(plan.val, "name"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                prop(h, "calls"),
                sequence([sequence([v("read"), prop(plan.val, "name")])]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              call(prop(h, "slot"), "querySelector", [v("button")]),
              "click",
              [],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                call(prop(h, "calls"), "at", [v(-1.0)]),
                sequence([v("open"), prop(plan.val, "name")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            put(prop(h, "panels"), "hasDraft", v(() => v(true)))
          })
          |> ignore
          @host.checked(() => put(prop(h, "scope"), "snapshotState", v("error")))
          |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(prop(h, "slot"), "textContent"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(
              prop(h, "panels"),
              "restore",
              v(() => {
                promise(() => {
                  merge([
                    obj([]),
                    ready.val,
                    obj([
                      ("missing", v(0)),
                      ("recorded", v(6)),
                      ("complete", v(true)),
                    ]),
                  ])
                })
              }),
            )
          })
          |> ignore
          @host.checked(() => put(prop(h, "scope"), "snapshotState", v("ready")))
          |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                call(prop(h, "slot"), "querySelector", [v("button")]),
                "textContent",
              ),
              v("View completed comparison"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(prop(h, "calls"), "length"),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(h, "hooks"), "changed", [
              obj([("name", prop(plan.val, "name")), ("status", v("missing"))]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              call(prop(h, "slot"), "querySelector", [v("button")]),
              "click",
              [],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(prop(h, "calls"), "length"),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(prop(h, "slot"), "textContent"),
              make(global_value("RegExp"), [v("no longer"), v("")]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v("a late lookup cannot cross a book or robot change"),
      v((t : V) => {
        promise(() => {
          let h : V = @host.checked(() => setup(t, undef()))
          @host.checked(() => call(h, "save", [plan.val])) |> ignore
          let mut respond : V = undef()
          @host.checked(() => {
            put(
              prop(h, "panels"),
              "restore",
              v(() => {
                make(global_value("Promise"), [
                  v((resolve : V) => {
                    ({
                      respond = resolve
                      respond
                    })
                    |> ignore
                    undef()
                  }),
                ])
              }),
            )
          })
          |> ignore
          @host.checked(() => call(h, "sync", [])) |> ignore
          @host.checked(() => put(prop(h, "scope"), "book", v("/other")))
          |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => invoke(respond, [ready.val])) |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(prop(h, "slot"), "textContent"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [prop(h, "calls"), sequence([sequence([v("reset")])])],
            )
          })
          |> ignore
          @host.checked(() => put(prop(h, "scope"), "book", v("/robot")))
          |> ignore
          @host.checked(() => put(prop(h, "scope"), "robotId", v("other")))
          |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(prop(h, "slot"), "textContent"),
              v(""),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "a recorded-only book reopens the validated experiment and both recorded cursors on request",
      ),
      v((t : V) => {
        promise(() => {
          let h : V = @host.checked(() => {
            setup(
              t,
              v((view : V) => {
                promise(() => {
                  obj([
                    ("status", v("ready")),
                    ("name", prop(view, "experimentId")),
                  ])
                })
              }),
            )
          })
          @host.checked(() => {
            put(
              prop(h, "scope"),
              "robotId",
              put(prop(h, "scope"), "robotContext", v("g1-simulation")),
            )
          })
          |> ignore
          @host.checked(() => put(prop(h, "scope"), "snapshotState", v("error")))
          |> ignore
          @host.checked(() => call(h, "save", [recorded.val])) |> ignore
          let mut opened : V = undef()
          @host.checked(() => {
            call(prop(h, "window"), "addEventListener", [
              v("moonrobo:reopen-view"),
              v((event : V) => {
                ({
                  opened = prop(event, "detail")
                  opened
                })
                |> ignore
                undef()
              }),
            ])
          })
          |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              opened,
              undef(),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              call(prop(h, "slot"), "querySelector", [v("button")]),
              "click",
              [],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [opened, recorded.val],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [prop(h, "calls"), sequence([])],
            )
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "canceling a switch preserves the current robot and any unsaved comparison",
      ),
      v((t : V) => {
        promise(() => {
          let h : V = @host.checked(() => setup(t, undef()))
          @host.checked(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            put(prop(h, "panels"), "hasDraft", v(() => v(true)))
          })
          |> ignore
          let picker : V = @host.checked(() => {
            call(prop(h, "app"), "querySelector", [v("select")])
          })
          let mut changes : V = v(0)
          @host.checked(() => {
            put(
              picker,
              "onchange",
              v(() => {
                let prior = changes
                ({
                  changes = combine(changes, v(1))
                  changes
                })
                |> ignore
                prior
              }),
            )
          })
          |> ignore
          for allowed in entries(sequence([v(false), v(true)])) {
            @host.checked(() => put(picker, "value", v("g1-simulation")))
            |> ignore
            @host.checked(() => {
              call(picker, "dispatchEvent", [
                make(prop(prop(h, "window"), "Event"), [
                  v("change"),
                  obj([("bubbles", v(true))]),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "equal",
                [prop(picker, "value"), v("workspace")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                call(prop(h, "app"), "querySelector", [
                  if truthy(allowed) {
                    v("[data-discard]")
                  } else {
                    v("[data-keep]")
                  },
                ]),
                "click",
                [],
              )
            })
            |> ignore
            wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "equal",
                [
                  call(prop(h, "app"), "querySelector", [
                    v("[data-discard-dialog]"),
                  ]),
                  absent,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "equal",
                [
                  prop(picker, "value"),
                  if truthy(allowed) {
                    v("g1-simulation")
                  } else {
                    v("workspace")
                  },
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "equal",
                [changes, invoke(global_value("Number"), [allowed])],
              )
            })
            |> ignore
          }
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "the same comparison name in two books gets its own freshly read coverage on each visit",
      ),
      v((t : V) => {
        promise(() => {
          let h : V = @host.checked(() => setup(t, undef()))
          let reads : V = sequence([])
          @host.checked(() => {
            put(
              prop(h, "panels"),
              "restore",
              v((name : V) => {
                promise(() => {
                  @host.checked(() => {
                    call(reads, "push", [
                      sequence([prop(prop(h, "scope"), "book"), name]),
                    ])
                  })
                  |> ignore
                  return if truthy(
                      v(same(prop(prop(h, "scope"), "book"), v("/other"))),
                    ) {
                    merge([
                      obj([]),
                      ready.val,
                      obj([
                        ("missing", v(0)),
                        ("recorded", v(6)),
                        ("complete", v(true)),
                      ]),
                    ])
                  } else {
                    ready.val
                  }
                })
              }),
            )
          })
          |> ignore
          @host.checked(() => call(h, "save", [plan.val])) |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                call(prop(h, "slot"), "querySelector", [v("button")]),
                "textContent",
              ),
              v("Continue comparison"),
            ])
          })
          |> ignore
          @host.checked(() => put(prop(h, "scope"), "book", v("/other")))
          |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(prop(h, "slot"), "textContent"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(h, "hooks"), "remember", [prop(plan.val, "name")])
          })
          |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                call(prop(h, "slot"), "querySelector", [v("button")]),
                "textContent",
              ),
              v("View completed comparison"),
            ])
          })
          |> ignore
          @host.checked(() => put(prop(h, "scope"), "book", v("/robot")))
          |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                call(prop(h, "slot"), "querySelector", [v("button")]),
                "textContent",
              ),
              v("Continue comparison"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                reads,
                sequence([
                  sequence([v("/robot"), prop(plan.val, "name")]),
                  sequence([v("/other"), prop(plan.val, "name")]),
                  sequence([v("/robot"), prop(plan.val, "name")]),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                prop(h, "calls"),
                sequence([sequence([v("reset")]), sequence([v("reset")])]),
              ],
            )
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "a comparison read error opens the library and a later refresh restores the original plan",
      ),
      v((t : V) => {
        promise(() => {
          let h : V = @host.checked(() => setup(t, undef()))
          @host.checked(() => call(h, "save", [plan.val])) |> ignore
          let restore : V = prop(prop(h, "panels"), "restore")
          @host.checked(() => {
            put(
              prop(h, "panels"),
              "restore",
              v((name : V) => {
                promise(() => obj([("name", name), ("status", v("error"))]))
              }),
            )
          })
          |> ignore
          let mut visits : V = v(0)
          @host.checked(() => {
            put(
              call(prop(h, "app"), "querySelector", [
                v("[data-workspace=\"data\"]"),
              ]),
              "onclick",
              v(() => {
                let prior = visits
                ({
                  visits = combine(visits, v(1))
                  visits
                })
                |> ignore
                prior
              }),
            )
          })
          |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(prop(h, "slot"), "textContent"),
              make(global_value("RegExp"), [v("Could not check"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              call(prop(h, "slot"), "querySelector", [v("button")]),
              "click",
              [],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              visits,
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [prop(h, "calls"), sequence([])],
            )
          })
          |> ignore
          @host.checked(() => put(prop(h, "panels"), "restore", restore))
          |> ignore
          @host.checked(() => {
            put(prop(h, "scope"), "snapshotState", v("loading"))
          })
          |> ignore
          @host.checked(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(prop(h, "slot"), "childElementCount"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => put(prop(h, "scope"), "snapshotState", v("ready")))
          |> ignore
          wait(() => call(h, "sync", [])) |> ignore
          @host.checked(() => {
            call(
              call(prop(h, "slot"), "querySelector", [v("button")]),
              "click",
              [],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                prop(h, "calls"),
                sequence([
                  sequence([v("read"), prop(plan.val, "name")]),
                  sequence([v("open"), prop(plan.val, "name")]),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              visits,
              v(2),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "a late G1 lookup cannot replace the last paused position selected while away from Overview",
      ),
      v((t : V) => {
        promise(() => {
          let lookups : V = sequence([])
          let h : V = @host.checked(() => {
            setup(
              t,
              v((view : V) => {
                make(global_value("Promise"), [
                  v((resolve : V) => {
                    call(lookups, "push", [
                      obj([("view", view), ("resolve", resolve)]),
                    ])
                  }),
                ])
              }),
            )
          })
          @host.checked(() => {
            put(
              prop(h, "scope"),
              "robotId",
              put(prop(h, "scope"), "robotContext", v("g1-simulation")),
            )
          })
          |> ignore
          @host.checked(() => call(h, "save", [recorded.val])) |> ignore
          @host.checked(() => call(h, "sync", [])) |> ignore
          @host.checked(() => call(prop(h, "slot"), "remove", [])) |> ignore
          @host.checked(() => call(h, "sync", [])) |> ignore
          for time_s in entries(sequence([v(0.1), v(0.2), v(0.3)])) {
            @host.checked(() => {
              call(prop(h, "window"), "dispatchEvent", [
                make(prop(prop(h, "window"), "CustomEvent"), [
                  v("moonrobo:view-changed"),
                  obj([
                    (
                      "detail",
                      merge([
                        obj([]),
                        recorded.val,
                        obj([
                          ("timeS", time_s),
                          ("clipTimeS", v(1)),
                          ("playing", v(true)),
                        ]),
                      ]),
                    ),
                  ]),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => call(h, "sync", [])) |> ignore
          }
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(lookups, "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(call(prop(h, "app"), "querySelector", [v("main")]), "append", [
              prop(h, "slot"),
            ])
          })
          |> ignore
          @host.checked(() => call(h, "sync", [])) |> ignore
          let final_value : V = merge([
            obj([]),
            recorded.val,
            obj([("timeS", v(0.3)), ("clipTimeS", v(1))]),
          ])
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                call(lookups, "map", [v((item : V) => prop(item, "view"))]),
                sequence([recorded.val, final_value]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(lookup(lookups, v(1)), "resolve", [
              obj([
                ("name", prop(recorded.val, "experimentId")),
                ("status", v("ready")),
              ]),
            ])
          })
          |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          @host.checked(() => {
            call(lookup(lookups, v(0)), "resolve", [
              obj([
                ("name", prop(recorded.val, "experimentId")),
                ("status", v("missing")),
              ]),
            ])
          })
          |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          let mut opened : V = undef()
          @host.checked(() => {
            call(prop(h, "window"), "addEventListener", [
              v("moonrobo:reopen-view"),
              v((event : V) => {
                ({
                  opened = prop(event, "detail")
                  opened
                })
                |> ignore
                undef()
              }),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              call(prop(h, "slot"), "querySelector", [v("button")]),
              "click",
              [],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [opened, final_value],
            )
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "the empty workspace shortcut and closing the window both respect unsaved entries",
      ),
      v((t : V) => {
        let h : V = setup(t, undef())
        call(h, "sync", []) |> ignore
        call(prop(h, "app"), "insertAdjacentHTML", [
          v("beforeend"),
          v(
            "<div class=\"robot-context-empty\"><button><span>View Unitree G1</span></button></div>",
          ),
        ])
        |> ignore
        let shortcut : V = call(prop(h, "app"), "querySelector", [
          v(".robot-context-empty button"),
        ])
        let mut switches : V = v(0)
        put(
          shortcut,
          "onclick",
          v(() => {
            let prior = switches
            ({
              switches = combine(switches, v(1))
              switches
            })
            |> ignore
            prior
          }),
        )
        |> ignore
        for dirty in entries(sequence([v(true), v(false)])) {
          put(prop(h, "panels"), "hasDraft", v(() => { return dirty }))
          |> ignore
          call(call(shortcut, "querySelector", [v("span")]), "click", [])
          |> ignore
          call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
            v(
              !truthy(
                v(
                  !truthy(
                    call(prop(h, "app"), "querySelector", [v("[data-keep]")]),
                  ),
                ),
              ),
            ),
            dirty,
          ])
          |> ignore
          optional_method(
            call(prop(h, "app"), "querySelector", [v("[data-keep]")]),
            "click",
            [],
          )
          |> ignore
          let unload : V = make(prop(prop(h, "window"), "Event"), [
            v("beforeunload"),
            obj([("cancelable", v(true))]),
          ])
          call(prop(h, "window"), "dispatchEvent", [unload]) |> ignore
          call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
            prop(unload, "defaultPrevented"),
            dirty,
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
            switches,
            if truthy(dirty) {
              v(0)
            } else {
              v(1)
            },
          ])
          |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    obj([])
  })
}
