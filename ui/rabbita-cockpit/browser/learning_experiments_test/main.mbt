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
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  then_value,
  default_value,
  optional_invoke,
  type_name,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
#export_name("base__MockResizeObserver__Object__0")
pub fn observer_init(_target : V) -> V {
  undef()
}

///|
#export_name("method__MockResizeObserver__observe__0")
pub fn observe(_target : V) -> V {
  undef()
}

///|
#export_name("method__MockResizeObserver__disconnect__0")
pub fn disconnect(_target : V) -> V {
  undef()
}

///|
let frame : Ref[V] = Ref(undef())

///|
let trial : Ref[V] = Ref(undef())

///|
let stats : Ref[V] = Ref(undef())

///|
let reference : Ref[V] = Ref(undef())

///|
let candidate : Ref[V] = Ref(undef())

///|
let experiment : Ref[V] = Ref(undef())

///|
let listing : Ref[V] = Ref(undef())

///|
let physics : Ref[V] = Ref(undef())

///|
#export_name("base__Element__Object__0")
pub fn element_init(receiver : V) -> V {
  put(receiver, "listeners", make(global_value("Map"), [])) |> ignore
  put(receiver, "value", v("")) |> ignore
  put(receiver, "disabled", v(false)) |> ignore
  put(receiver, "hidden", v(false)) |> ignore
  put(receiver, "textContent", v("")) |> ignore
  put(receiver, "dataset", obj([])) |> ignore
  undef()
}

///|
#export_name("set__Element__innerHTML__1")
pub fn element_set_inner_h_t_m_l(receiver : V, value : V) -> V {
  put(receiver, "markup", value) |> ignore
  undef()
}

///|
#export_name("method__Element__addEventListener__2")
pub fn element_add_event_listener(
  receiver : V,
  type_value : V,
  fn_value : V,
) -> V {
  call(prop(receiver, "listeners"), "set", [type_value, fn_value]) |> ignore
  undef()
}

///|
#export_name("method__Element__dispatch__1")
pub fn element_dispatch(receiver : V, type_value : V) -> V {
  promise(() => {
    if truthy(
        v(
          !truthy(
            then_value(prop(receiver, "disabled"), () => {
              v(same(type_value, v("click")))
            }),
          ),
        ),
      ) {
      wait(() => {
        optional_invoke(
          call(prop(receiver, "listeners"), "get", [type_value]),
          [obj([("target", receiver)])],
        )
      })
      |> ignore
    }
    undef()
  })
}

///|
#export_name("method__Element__replaceChildren__rest")
pub fn element_replace_children(receiver : V, values : V) -> V {
  put(receiver, "children", values) |> ignore
  if truthy(prop(values, "length")) {
    put(receiver, "value", prop(lookup(values, v(0)), "value")) |> ignore
  }
  undef()
}

///|
#export_name("method__Element__setAttribute__0")
pub fn element_set_attribute(_receiver : V) -> V {
  undef()
}

///|
#export_name("method__Element__focus__0")
pub fn element_focus(receiver : V) -> V {
  put(receiver, "focused", v(true)) |> ignore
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
  optional_invoke(call(prop(receiver, "listeners"), "get", [v("close")]), [])
  |> ignore
  undef()
}

///|
fn harness(responses : V, arg_1 : V) -> V {
  let options : V = default_value(arg_1, () => obj([]))
  let root : V = make(prop(api_bindings, "Element"), [])
  let dialog : V = make(prop(api_bindings, "Element"), [])
  let elements : V = make(global_value("Map"), [])
  let requests : V = sequence([])
  put(
    root,
    "ownerDocument",
    obj([
      ("createElement", v(() => make(prop(api_bindings, "Element"), []))),
      ("addEventListener", v(() => undef())),
    ]),
  )
  |> ignore
  put(
    root,
    "querySelector",
    v((selector : V) => {
      if truthy(v(!truthy(call(elements, "has", [selector])))) {
        call(elements, "set", [
          selector,
          make(prop(api_bindings, "Element"), []),
        ])
        |> ignore
      }
      return call(elements, "get", [selector])
    }),
  )
  |> ignore
  let api : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "mountLearningExperiments"),
    [
      merge([
        obj([("root", root), ("dialog", dialog)]),
        options,
        obj([
          ("hostUrl", v("https://host.invalid/book/")),
          (
            "fetchImpl",
            v((url : V, options : V) => {
              promise(() => {
                @host.checked(() => {
                  call(requests, "push", [
                    merge([obj([("url", url)]), options, obj([])]),
                  ])
                })
                |> ignore
                let response : V = @host.checked(() => {
                  call(responses, "shift", [])
                })
                if truthy(
                    @host.checked(() => {
                      call(
                        prop(global_value("Error"), "prototype"),
                        "isPrototypeOf",
                        [response],
                      )
                    }),
                  ) {
                  return @host.reject(response)
                }
                let payload : V = if truthy(
                    v(same(v(type_name(response)), v("function"))),
                  ) {
                  wait(() => invoke(response, []))
                } else {
                  response
                }
                return obj([
                  ("ok", v(true)),
                  ("json", v(() => promise(() => { return payload }))),
                ])
              })
            }),
          ),
        ]),
      ]),
    ],
  )
  return obj([
    ("root", root),
    ("dialog", dialog),
    ("api", api),
    ("requests", requests),
    (
      "el",
      v((name : V) => call(root, "querySelector", [v("#le-" + string(name))])),
    ),
  ])
}

///|
let recorded : Ref[V] = Ref(undef())

///|
let replay : Ref[V] = Ref(undef())

///|
fn workspace(t : V, responses : V, arg_2 : V, arg_3 : V) -> V {
  let search : V = default_value(arg_2, () => v(""))
  let generated : V = default_value(arg_3, () => v(false))
  let group_18254 : V = make(
    prop(prop(api_bindings, "dependency_2"), "JSDOM"),
    [
      v(
        "<main></main><div id=\"parking\"></div><button data-workspace=\"data\"></button>",
      ),
      obj([
        ("url", combine(v("https://host.invalid/book/"), search)),
        ("pretendToBeVisual", v(true)),
      ]),
    ],
  )
  let window : V = prop(group_18254, "window")
  if truthy(generated) {
    call(prop(window, "history"), "replaceState", [
      obj([("moonroboView", v(true))]),
      v(""),
    ])
    |> ignore
  }
  put(window, "ResizeObserver", prop(api_bindings, "MockResizeObserver"))
  |> ignore
  put(window, "scrollTo", v(() => undef())) |> ignore
  let group_18612 : V = window
  let document : V = prop(group_18612, "document")
  let app : V = call(document, "querySelector", [v("main")])
  let slot : V = call(document, "createElement", [v("div")])
  let el : V = v((id : V) => call(document, "getElementById", [id]))
  let views : V = sequence([])
  let requests : V = sequence([])
  let frames : V = sequence([])
  call(window, "addEventListener", [
    v("moonrobo:view-changed"),
    v((event : V) => call(views, "push", [prop(event, "detail")])),
  ])
  |> ignore
  put(
    call(document, "querySelector", [v("[data-workspace]")]),
    "onclick",
    v(() => {
      if truthy(prop(slot, "parentNode")) {
        return undef()
      }
      put(prop(slot, "dataset"), "learningSection", v("experiments")) |> ignore
      call(app, "append", [slot]) |> ignore
      undef()
    }),
  )
  |> ignore
  for
    section in entries(sequence([v("experiments"), v("results"), v("replay")])) {
    let button : V = call(document, "createElement", [v("button")])
    put(button, "id", combine(v("section-"), section)) |> ignore
    put(
      button,
      "onclick",
      v(() => {
        put(prop(slot, "dataset"), "learningSection", section) |> ignore
        undef()
      }),
    )
    |> ignore
    call(app, "append", [button]) |> ignore
  }
  let api : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "mountLearningWorkspace"),
    [
      obj([
        ("app", app),
        ("parking", invoke(el, [v("parking")])),
        ("hostUrl", v("https://host.invalid/book/")),
        (
          "fetchImpl",
          v((url : V, options : V) => {
            promise(() => {
              @host.checked(() => {
                call(requests, "push", [
                  merge([obj([("url", url)]), options, obj([])]),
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
              return @host.checked(() => {
                obj([
                  ("ok", v(true)),
                  (
                    "json",
                    v(() => {
                      promise(() => {
                        if truthy(
                            v(same(v(type_name(result_value)), v("function"))),
                          ) {
                          invoke(result_value, [])
                        } else {
                          result_value
                        }
                      })
                    }),
                  ),
                ])
              })
            })
          }),
        ),
        (
          "loadViewer",
          v(() => {
            promise(() => {
              obj([
                (
                  "createPoseReplayViewer",
                  v(() => {
                    obj([
                      ("dispose", v(() => undef())),
                      ("setModel", v(() => undef())),
                      ("fitCamera", v(() => undef())),
                      ("clearTracks", v(() => undef())),
                      (
                        "setFrame",
                        v((__value : V, frame : V) => {
                          call(frames, "push", [prop(frame, "time_s")])
                          |> ignore
                          undef()
                        }),
                      ),
                    ])
                  }),
                ),
              ])
            })
          }),
        ),
      ]),
    ],
  )
  let idle : V = v(() => {
    promise(() => {
      wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
      wait(() => call(api, "whenIdle", [])) |> ignore
      undef()
    })
  })
  let reopen : V = v((detail : V) => {
    promise(() => {
      @host.checked(() => {
        call(window, "dispatchEvent", [
          make(prop(window, "CustomEvent"), [
            v("moonrobo:reopen-view"),
            obj([("detail", detail)]),
          ]),
        ])
      })
      |> ignore
      wait(() => invoke(idle, [])) |> ignore
      undef()
    })
  })
  let change : V = v((id : V, value : V, arg_2 : V) => {
    let event : V = default_value(arg_2, () => v("change"))
    put(invoke(el, [id]), "value", value) |> ignore
    call(invoke(el, [id]), "dispatchEvent", [
      make(prop(window, "Event"), [event]),
    ])
    |> ignore
    undef()
  })
  call(t, "after", [
    v(() => {
      call(api, "dispose", []) |> ignore
      call(window, "close", []) |> ignore
      undef()
    }),
  ])
  |> ignore
  return obj([
    ("el", el),
    ("slot", slot),
    ("views", views),
    ("requests", requests),
    ("frames", frames),
    ("window", window),
    ("idle", idle),
    ("reopen", reopen),
    ("change", change),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    frame.val = v((time_s : V, arg_1 : V) => {
      let root_height_m : V = default_value(arg_1, () => v(0.7))
      obj([
        ("time_s", time_s),
        ("root_height_m", root_height_m),
        ("upright_z", v(0.8)),
        ("contacts", v(2)),
      ])
    })
    trial.val = v((seed : V, arg_1 : V) => {
      let replay : V = default_value(arg_1, () => {
        sequence([invoke(frame.val, [v(0.02)]), invoke(frame.val, [v(0.04)])])
      })
      obj([
        ("case_id", v("stand")),
        ("seed", seed),
        ("failed", v(true)),
        ("end_reason", v("fall")),
        ("simulated_seconds", prop(call(replay, "at", [v(-1.0)]), "time_s")),
        ("joint_rmse_rad", v(0.12)),
        ("replay", replay),
      ])
    })
    stats.val = obj([
      ("trials", v(1)),
      ("falls", v(1)),
      ("mean_survival_s", v(0.04)),
      ("mean_joint_rmse_rad", v(0.12)),
    ])
    reference.val = obj([
      ("uri", v("moondata://blobs/sha256/ab/abcdef")),
      ("checksum", v("sha256:abcdef")),
    ])
    candidate.val = obj([
      ("seed", v(0)),
      ("selected_update", v(100)),
      ("baseline", stats.val),
      ("candidate", stats.val),
      ("producer_qualified", v(false)),
      ("checkpoint_ref", reference.val),
    ])
    experiment.val = v((id : V) => {
      obj([
        ("format", v("moonrobo.learning-experiment.v1")),
        ("experiment_id", id),
        ("physical_execution_allowed", v(false)),
        ("candidates", sequence([candidate.val])),
      ])
    })
    listing.val = obj([
      (
        "experiments",
        sequence([
          invoke(experiment.val, [v("first")]),
          invoke(experiment.val, [v("warm")]),
        ]),
      ),
      ("physical_execution_allowed", v(false)),
    ])
    physics.val = v((id : V) => {
      obj([
        ("format", v("moonrobo.learning-physics.v1")),
        ("experiment_id", id),
        ("seed", v(0)),
        ("data_ref", reference.val),
        ("physical_execution_allowed", v(false)),
        (
          "report",
          obj([
            (
              "baseline",
              obj([("trials", sequence([invoke(trial.val, [v(20)])]))]),
            ),
            (
              "candidate",
              obj([
                (
                  "trials",
                  sequence([
                    invoke(trial.val, [
                      v(20),
                      sequence([
                        invoke(frame.val, [v(0.02)]),
                        invoke(frame.val, [v(0.04)]),
                        invoke(frame.val, [v(0.06), v(0.4)]),
                      ]),
                    ]),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
      ])
    })
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "physics pairing follows case and evaluation seed, including absent baseline observations",
      ),
      v(() => {
        let payload : V = invoke(physics.val, [v("warm")])
        call(
          prop(prop(prop(payload, "report"), "baseline"), "trials"),
          "unshift",
          [invoke(trial.val, [v(21)])],
        )
        |> ignore
        let report : V = prop(
          invoke(
            prop(prop(api_bindings, "dependency_5"), "inspectLearningPhysics"),
            [payload, v("warm"), v(0)],
          ),
          "report",
        )
        let pair : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "pairLearningTrial"),
          [report, v(0)],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prop(pair, "baseline"), "seed"),
          v(20),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(
            prop(prop(api_bindings, "dependency_5"), "learningObservation"),
            [prop(pair, "baseline"), v(0.06)],
          ),
          absent,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(
            prop(prop(api_bindings, "dependency_5"), "learningObservation"),
            [prop(pair, "baseline"), v(0.03)],
          ),
          absent,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_5"), "learningObservation"),
              [prop(pair, "baseline"), v(0.04)],
            ),
            "time_s",
          ),
          v(0.04),
        ])
        |> ignore
        put(prop(report, "baseline"), "trials", sequence([])) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_5"), "pairLearningTrial"),
              [report, v(0)],
            ),
            "baseline",
          ),
          absent,
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("evidence checks selection binding and chronology before plotting"),
      v(() => {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(
              prop(
                prop(api_bindings, "dependency_5"),
                "inspectLearningExperiments",
              ),
              [listing.val],
            ),
            "length",
          ),
          v(2),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_5"),
                "inspectLearningExperiments",
              ),
              [
                merge([
                  obj([]),
                  listing.val,
                  obj([("physical_execution_allowed", v(true))]),
                ]),
              ],
            )
          }),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_5"), "inspectLearningPhysics"),
              [invoke(physics.val, [v("first")]), v("warm"), v(0)],
            )
          }),
          make(global_value("RegExp"), [v("match"), v("")]),
        ])
        |> ignore
        let payload : V = invoke(physics.val, [v("warm")])
        put(
          lookup(
            prop(
              lookup(
                prop(prop(prop(payload, "report"), "candidate"), "trials"),
                v(0),
              ),
              "replay",
            ),
            v(1),
          ),
          "time_s",
          v(0.02),
        )
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_5"), "inspectLearningPhysics"),
              [payload, v("warm"), v(0)],
            )
          }),
          make(global_value("RegExp"), [v("sample"), v("")]),
        ])
        |> ignore
        let pair : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "pairLearningTrial"),
          [prop(invoke(physics.val, [v("warm")]), "report"), v(0)],
        )
        let svg : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "learningTraceSVG"),
          [pair, v("root_height_m"), v("Root height (m)"), v(2)],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          svg,
          make(global_value("RegExp"), [
            v("Baseline ended: fall at 0.04 s"),
            v(""),
          ]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          svg,
          make(global_value("RegExp"), [
            v("Candidate ended: fall at 0.06 s"),
            v(""),
          ]),
        ])
        |> ignore
        call(
          prop(prop(api_bindings, "dependency_1"), "default"),
          "doesNotMatch",
          [svg, make(global_value("RegExp"), [v("NaN|Infinity"), v("")])],
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "workbench compares failed policies and inspects terminal samples using read-only requests",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                listing.val,
                merge([
                  obj([]),
                  invoke(physics.val, [v("warm")]),
                  obj([("original_duration_s", v(10))]),
                ]),
              ]),
              undef(),
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(0),
            ])
          })
          |> ignore
          wait(() => call(prop(h, "api"), "refresh", [])) |> ignore
          wait(() => call(prop(h, "api"), "inspect", [v(1), v(0)])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("comparison")]), "markup"),
              make(global_value("RegExp"), [v("Not qualified"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("inspector")]), "hidden"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("scope")]), "textContent"),
              make(global_value("RegExp"), [
                v("Maximum trial duration: 10 s"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(prop(call(h, "el", [v("evaluation")]), "children"), v(0)),
                "textContent",
              ),
              v("Original 10 s trials"),
            ])
          })
          |> ignore
          wait(() => call(call(h, "el", [v("end")]), "dispatch", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("observation")]), "textContent"),
              make(global_value("RegExp"), [
                v("Baseline: no observation at this time"),
                v(""),
              ]),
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
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("provenance")]), "textContent"),
              make(global_value("RegExp"), [
                v("Physics checksum: sha256:abcdef"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(prop(h, "requests"), "every", [
                v((request : V) => {
                  then_value(v(same(prop(request, "method"), v("GET"))), () => {
                    v(!truthy(prop(request, "body")))
                  })
                }),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(prop(h, "requests"), v(1)), "url"),
              v(
                "https://host.invalid/book/api/moondata/learning-experiments/warm/physics/0",
              ),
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
        "experiment selection avoids an all-candidates wall and retains aligned records",
      ),
      v(() => {
        promise(() => {
          let aligned : V = @host.checked(() => {
            merge([
              obj([]),
              invoke(experiment.val, [v("aligned")]),
              obj([("candidates", sequence([]))]),
            ])
          })
          let h : V = @host.checked(() => {
            harness(
              sequence([
                merge([
                  obj([]),
                  listing.val,
                  obj([
                    (
                      "experiments",
                      sequence(
                        spread([
                          v(
                            call(global_value("Array"), "from", [
                              prop(listing.val, "experiments"),
                            ]),
                          ),
                          sequence([aligned]),
                        ]).cast(),
                      ),
                    ),
                  ]),
                ]),
              ]),
              undef(),
            )
          })
          wait(() => call(prop(h, "api"), "refresh", [])) |> ignore
          @host.checked(() => {
            call(prop(h, "api"), "selectExperiment", [v("warm")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("comparison")]), "markup"),
              make(global_value("RegExp"), [
                v("Inspect warm training seed"),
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
                prop(call(h, "el", [v("comparison")]), "markup"),
                make(global_value("RegExp"), [
                  v("Inspect first training seed"),
                  v(""),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(h, "api"), "selectExperiment", [v("aligned")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("comparison")]), "markup"),
              make(global_value("RegExp"), [v("full-motion evaluation"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("inspector")]), "hidden"),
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
        "embedded evidence loads without a dialog and returns the live replay inventory",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                merge([
                  obj([]),
                  listing.val,
                  obj([("replay_experiment_ids", sequence([v("warm")]))]),
                ]),
                invoke(physics.val, [v("warm")]),
              ]),
              obj([("dialog", absent), ("embedded", v(true))]),
            )
          })
          let registry : V = wait(() => call(prop(h, "api"), "refresh", []))
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(registry, "replayIds"), sequence([v("warm")])],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(h, "api"), "selectExperiment", [v("warm")])
          })
          |> ignore
          wait(() => call(prop(h, "api"), "inspect", [v(1), v(0)])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("panel-inspect")]), "hidden"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("inspector")]), "hidden"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("selection")]), "textContent"),
              v("候选 0 · 轨迹"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(prop(h, "requests"), "every", [
                v((request : V) => {
                  then_value(v(same(prop(request, "method"), v("GET"))), () => {
                    v(!truthy(prop(request, "body")))
                  })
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
        "robot-scoped inspector excludes foreign experiments and fails closed without source ownership",
      ),
      v(() => {
        promise(() => {
          let h : V = @host.checked(() => {
            harness(
              sequence([
                merge([
                  obj([]),
                  listing.val,
                  obj([
                    (
                      "experiment_robot_ids",
                      obj([
                        ("warm", v("g1-simulation")),
                        ("first", v("noetix-e1-lab-01")),
                      ]),
                    ),
                  ]),
                ]),
                listing.val,
              ]),
              obj([
                ("dialog", absent),
                ("embedded", v(true)),
                ("robotId", v("g1-simulation")),
              ]),
            )
          })
          let registered : V = wait(() => call(prop(h, "api"), "refresh", []))
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                call(prop(registered, "experiments"), "map", [
                  v((value : V) => prop(value, "experiment_id")),
                ]),
                sequence([v("warm")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                prop(call(h, "el", [v("comparison")]), "markup"),
                make(global_value("RegExp"), [v("Inspect first"), v("")]),
              ],
            )
          })
          |> ignore
          let unavailable : V = wait(() => call(prop(h, "api"), "refresh", []))
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(unavailable, "experiments"), "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                prop(call(h, "el", [v("comparison")]), "markup"),
                make(global_value("RegExp"), [v("Inspect warm"), v("")]),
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
        "switching candidates ignores late evidence and a failed refresh clears the old inspector",
      ),
      v(() => {
        promise(() => {
          let mut resolve : V = undef()
          let delayed : V = @host.checked(() => {
            make(global_value("Promise"), [
              v((done : V) => {
                ({
                  resolve = done
                  resolve
                })
                |> ignore
                undef()
              }),
            ])
          })
          let h : V = @host.checked(() => {
            harness(
              sequence([
                listing.val,
                v(() => { return delayed }),
                invoke(physics.val, [v("warm")]),
                make(global_value("Error"), [v("Host unavailable")]),
              ]),
              undef(),
            )
          })
          wait(() => call(prop(h, "api"), "refresh", [])) |> ignore
          let first : V = @host.checked(() => {
            call(prop(h, "api"), "inspect", [v(0), v(0)])
          })
          wait(() => call(prop(h, "api"), "inspect", [v(1), v(0)])) |> ignore
          @host.checked(() => {
            invoke(resolve, [invoke(physics.val, [v("first")])])
          })
          |> ignore
          wait(() => first) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("selection")]), "textContent"),
              v("warm · training seed 0"),
            ])
          })
          |> ignore
          wait(() => call(prop(h, "api"), "refresh", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("inspector")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("Host unavailable"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("comparison")]), "textContent"),
              v("Experiment list unavailable."),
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
        "the editor asks for missing fields independently and reuses drafts only for the same evidence and actor",
      ),
      v(() => {
        promise(() => {
          let payload : V = @host.checked(() => {
            invoke(physics.val, [v("first")])
          })
          @host.checked(() => {
            put(
              lookup(
                prop(prop(prop(payload, "report"), "candidate"), "trials"),
                v(0),
              ),
              "body_sha256",
              call(v("a"), "repeat", [v(64)]),
            )
          })
          |> ignore
          let changed_actor : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [listing.val])
          })
          @host.checked(() => {
            put(
              prop(
                lookup(
                  prop(
                    lookup(prop(changed_actor, "experiments"), v(0)),
                    "candidates",
                  ),
                  v(0),
                ),
                "checkpoint_ref",
              ),
              "checksum",
              combine(v("sha256:"), call(v("b"), "repeat", [v(64)])),
            )
          })
          |> ignore
          let h : V = @host.checked(() => {
            harness(
              sequence([listing.val, payload, payload, changed_actor, payload]),
              undef(),
            )
          })
          wait(() => call(prop(h, "api"), "refresh", [])) |> ignore
          wait(() => call(prop(h, "api"), "inspect", [v(0), v(0)])) |> ignore
          let original : V = @host.checked(() => {
            prop(call(h, "el", [v("plan")]), "value")
          })
          let blanks : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [original])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(global_value("Reflect"), "has", [blanks, v("body_sha256")]),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(blanks, "baseline_context"), "body_sha256"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(global_value("Reflect"), "has", [
                blanks,
                v("evaluation_mode"),
              ]),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(
              call(h, "el", [v("plan")]),
              "value",
              call(global_value("JSON"), "stringify", [
                merge([
                  obj([]),
                  blanks,
                  obj([("held_out", sequence([v("test")]))]),
                ]),
              ]),
            )
          })
          |> ignore
          wait(() => call(call(h, "el", [v("plan")]), "dispatch", [v("input")]))
          |> ignore
          wait(() => call(prop(h, "api"), "inspect", [v(0), v(0)])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(
                  call(global_value("JSON"), "parse", [
                    prop(call(h, "el", [v("plan")]), "value"),
                  ]),
                  "held_out",
                ),
                sequence([v("test")]),
              ],
            )
          })
          |> ignore
          wait(() => call(prop(h, "api"), "refresh", [])) |> ignore
          wait(() => call(prop(h, "api"), "inspect", [v(0), v(0)])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("plan")]), "value"),
              original,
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
        "a short reported pass keeps extended failures visible and loads their own recorded trace",
      ),
      v(() => {
        promise(() => {
          let original : V = @host.checked(() => {
            invoke(physics.val, [v("warm")])
          })
          @host.checked(() => {
            put(
              original,
              "followup",
              obj([
                ("format", v("moonrobo.g1-candidate-followup.v1")),
                ("physical_execution_allowed", v(false)),
                ("original_duration_s", v(2)),
                (
                  "candidates",
                  sequence([
                    obj([
                      ("seed", v(0)),
                      (
                        "evaluations",
                        sequence([
                          obj([
                            ("mode", v("fresh-ten-second")),
                            (
                              "summary",
                              obj([
                                ("trials", v(1)),
                                ("falls", v(1)),
                                ("mean_survival_s", v(0.06)),
                              ]),
                            ),
                          ]),
                        ]),
                      ),
                    ]),
                  ]),
                ),
              ]),
            )
          })
          |> ignore
          let extended : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [original])
          })
          @host.checked(() => {
            put(extended, "evaluation_mode", v("fresh-ten-second"))
          })
          |> ignore
          let h : V = @host.checked(() => {
            harness(sequence([listing.val, original, extended]), undef())
          })
          wait(() => call(prop(h, "api"), "refresh", [])) |> ignore
          wait(() => call(prop(h, "api"), "inspect", [v(1), v(0)])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("scope")]), "textContent"),
              make(global_value("RegExp"), [v("2 s trials only"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("scope")]), "textContent"),
              make(global_value("RegExp"), [
                v("Extended 10 s trials: 1\\/1 falls"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(
              call(h, "el", [v("evaluation")]),
              "value",
              v("fresh-ten-second"),
            )
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("evaluation")]), "dispatch", [v("change")])
          })
          |> ignore
          wait(() => call(prop(h, "api"), "whenIdle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("evaluation")]), "value"),
              v("fresh-ten-second"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(prop(h, "requests"), "at", [v(-1.0)]), "url"),
              make(global_value("RegExp"), [
                v("\\/warm\\/physics\\/0\\/fresh-ten-second$"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("provenance")]), "textContent"),
              make(global_value("RegExp"), [
                v("Evaluation: Extended 10 s trials"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "throws",
              [
                v(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_5"),
                      "inspectLearningPhysics",
                    ),
                    [original, v("warm"), v(0), v("fresh-ten-second")],
                  )
                }),
                make(global_value("RegExp"), [v("match"), v("")]),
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
        "reference trials pair by origin and keep planned remainder visible after a fall",
      ),
      v(() => {
        promise(() => {
          let payload : V = @host.checked(() => invoke(physics.val, [v("warm")]))
          @host.checked(() => {
            put(
              prop(payload, "report"),
              "evaluation_protocol",
              obj([
                ("kind", v("reference-remainder")),
                ("clip_duration_s", v(30)),
                ("origins_s", sequence([v(0), v(10), v(20)])),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              prop(prop(payload, "report"), "candidate"),
              "trials",
              call(sequence([v(0), v(500), v(1000)]), "map", [
                v((origin : V, index : V) => {
                  merge([
                    obj([]),
                    invoke(trial.val, [v(7300)]),
                    obj([
                      ("reference_start_step", origin),
                      ("reference_start_time_s", v(number(index) * 10.0)),
                      ("requested_seconds", v(30.0 - number(index) * 10.0)),
                      ("body_position_rmse_m", v(0.001)),
                      ("root_position_rmse_m", v(0.002)),
                      ("root_orientation_rmse_rad", v(0.003)),
                      (
                        "reference_replay",
                        sequence([
                          invoke(frame.val, [v(0.02)]),
                          invoke(frame.val, [v(30.0 - number(index) * 10.0)]),
                        ]),
                      ),
                    ]),
                  ])
                }),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              prop(prop(payload, "report"), "baseline"),
              "trials",
              call(
                call(
                  prop(prop(prop(payload, "report"), "candidate"), "trials"),
                  "map",
                  [v((value : V) => merge([obj([]), value, obj([])]))],
                ),
                "reverse",
                [],
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_5"), "inspectLearningPhysics"),
              [payload, v("warm"), v(0)],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_5"),
                      "pairLearningTrial",
                    ),
                    [prop(payload, "report"), v(1)],
                  ),
                  "baseline",
                ),
                "reference_start_step",
              ),
              v(500),
            ])
          })
          |> ignore
          let svg : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_5"), "learningTraceSVG"),
              [
                invoke(
                  prop(prop(api_bindings, "dependency_5"), "pairLearningTrial"),
                  [prop(payload, "report"), v(1)],
                ),
                v("root_height_m"),
                v("Height"),
                v(0),
              ],
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              svg,
              make(global_value("RegExp"), [v("le-reference"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              svg,
              make(global_value("RegExp"), [
                v("Reference ended: reference_end at 20 s"),
                v(""),
              ]),
            ])
          })
          |> ignore
          let h : V = @host.checked(() => {
            harness(sequence([listing.val, payload]), undef())
          })
          wait(() => call(prop(h, "api"), "refresh", [])) |> ignore
          wait(() => call(prop(h, "api"), "inspect", [v(1), v(0)])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(
                lookup(prop(call(h, "el", [v("evaluation")]), "children"), v(0)),
                "textContent",
              ),
              make(global_value("RegExp"), [v("30\\/20\\/10 s"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("scope")]), "textContent"),
              make(global_value("RegExp"), [
                v("remaining durations 30\\/20\\/10 s"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => put(call(h, "el", [v("trial")]), "value", v("1")))
          |> ignore
          wait(() => {
            call(call(h, "el", [v("trial")]), "dispatch", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("trial-summary")]), "textContent"),
              make(global_value("RegExp"), [
                v("reference origin 10.000 s · requested 20.000 s"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("trial-summary")]), "textContent"),
              make(global_value("RegExp"), [v("body RMSE 0.0010 m"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("reference-legend")]), "hidden"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("observation")]), "textContent"),
              make(global_value("RegExp"), [v("Reference: height"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(
              call(
                prop(
                  lookup(
                    prop(prop(prop(payload, "report"), "candidate"), "trials"),
                    v(1),
                  ),
                  "reference_replay",
                ),
                "at",
                [v(-1.0)],
              ),
              "time_s",
              v(19),
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "throws",
              [
                v(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_5"),
                      "inspectLearningPhysics",
                    ),
                    [payload, v("warm"), v(0)],
                  )
                }),
                make(global_value("RegExp"), [v("Incomplete planned"), v("")]),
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
        "individual tracking quality distinguishes completion, limits and the full policy gate",
      ),
      v(() => {
        promise(() => {
          let payload : V = @host.checked(() => invoke(physics.val, [v("warm")]))
          @host.checked(() => {
            put(
              prop(payload, "report"),
              "evaluation_protocol",
              obj([
                ("kind", v("reference-remainder")),
                ("clip_duration_s", v(30)),
                ("origins_s", sequence([v(20)])),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              prop(payload, "report"),
              "tracking_quality_target",
              obj([
                (
                  "maximum_per_trial",
                  obj([
                    ("joint_rmse_rad", v(0.03)),
                    ("body_position_rmse_m", v(0.05)),
                    ("root_position_rmse_m", v(0.05)),
                    ("root_orientation_rmse_rad", v(0.1)),
                  ]),
                ),
              ]),
            )
          })
          |> ignore
          let completed : V = @host.checked(() => {
            merge([
              obj([]),
              invoke(trial.val, [v(7300)]),
              obj([
                ("reference_start_step", v(1000)),
                ("reference_start_time_s", v(20)),
                ("requested_seconds", v(10)),
                ("simulated_seconds", v(10)),
                ("failed", v(false)),
                ("end_reason", v("time_limit")),
                (
                  "replay",
                  sequence([
                    invoke(frame.val, [v(0.02)]),
                    invoke(frame.val, [v(10)]),
                  ]),
                ),
                ("joint_rmse_rad", v(0.02)),
                ("body_position_rmse_m", v(0.03)),
                ("root_position_rmse_m", v(0.04)),
                ("root_orientation_rmse_rad", v(0.06)),
                (
                  "reference_replay",
                  sequence([
                    invoke(frame.val, [v(0.02)]),
                    invoke(frame.val, [v(10)]),
                  ]),
                ),
              ]),
            ])
          })
          let inaccurate : V = merge([
            obj([]),
            completed,
            obj([
              ("case_id", v("inaccurate")),
              ("root_orientation_rmse_rad", v(0.15)),
            ]),
          ])
          let fallen : V = merge([
            obj([]),
            completed,
            obj([
              ("case_id", v("fall")),
              ("failed", v(true)),
              ("end_reason", v("fall")),
            ]),
          ])
          @host.checked(() => {
            put(
              prop(prop(payload, "report"), "candidate"),
              "trials",
              sequence([fallen, inaccurate, completed]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              prop(prop(payload, "report"), "baseline"),
              "trials",
              invoke(global_value("structuredClone"), [
                prop(prop(prop(payload, "report"), "candidate"), "trials"),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_5"),
                    "learningTrialQuality",
                  ),
                  [prop(payload, "report"), completed],
                ),
                "passed",
              ),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_5"),
                      "learningTrialQuality",
                    ),
                    [prop(payload, "report"), inaccurate],
                  ),
                  "failures",
                ),
                sequence([v("root_orientation_rmse_rad")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_5"),
                    "learningTrialQuality",
                  ),
                  [prop(payload, "report"), fallen],
                ),
                "passed",
              ),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              invoke(
                prop(prop(api_bindings, "dependency_5"), "learningTrialQuality"),
                [
                  merge([
                    obj([]),
                    prop(payload, "report"),
                    obj([
                      (
                        "tracking_quality_target",
                        obj([("maximum_per_trial", obj([]))]),
                      ),
                    ]),
                  ]),
                  completed,
                ],
              ),
              absent,
            ])
          })
          |> ignore
          let h : V = @host.checked(() => {
            harness(sequence([listing.val, payload]), undef())
          })
          wait(() => call(prop(h, "api"), "refresh", [])) |> ignore
          wait(() => call(prop(h, "api"), "inspect", [v(1), v(0)])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("quality-summary")]), "textContent"),
              make(global_value("RegExp"), [
                v("1\\/3 individual trials.*Full recorded suite: not qualified"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("comparison")]), "markup"),
              make(global_value("RegExp"), [v("Not qualified"), v("")]),
            ])
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("first-passing")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("trial")]), "value"),
              v("2"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("trial-quality")]), "textContent"),
              make(global_value("RegExp"), [
                v("meets the fixed tracking limits.*not qualified"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => put(call(h, "el", [v("trial")]), "value", v("1")))
          |> ignore
          wait(() => {
            call(call(h, "el", [v("trial")]), "dispatch", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("trial-quality")]), "textContent"),
              make(global_value("RegExp"), [v("root angle RMSE"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("metrics")]), "textContent"),
              make(global_value("RegExp"), [
                v("root_orientation_rmse_rad.*0\\.15.*0\\.1"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("tail")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("earlier")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("first-passing")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("limit")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("earlier")]), "hidden"),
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
        "short failure opens the entire trace and retains terminal and exact difference navigation",
      ),
      v(() => {
        promise(() => {
          let data : V = @host.checked(() => invoke(physics.val, [v("first")]))
          @host.checked(() => {
            put(
              lookup(
                prop(
                  lookup(
                    prop(prop(prop(data, "report"), "candidate"), "trials"),
                    v(0),
                  ),
                  "replay",
                ),
                v(1),
              ),
              "contacts",
              v(1),
            )
          })
          |> ignore
          let h : V = @host.checked(() => {
            harness(sequence([listing.val, data]), obj([("embedded", v(true))]))
          })
          wait(() => call(prop(h, "api"), "refresh", [])) |> ignore
          wait(() => call(prop(h, "api"), "inspect", [v(0), v(0)])) |> ignore
          wait(() => {
            call(call(h, "el", [v("first-failed")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("cursor")]), "value"),
              v("0"),
            ])
          })
          |> ignore
          wait(() => call(call(h, "el", [v("end")]), "dispatch", [v("click")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("cursor")]), "value"),
              v("2"),
            ])
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("divergence")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("cursor")]), "value"),
              v("1"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("values")]), "textContent"),
              make(global_value("RegExp"), [v("contacts"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("decision")]), "textContent"),
              make(global_value("RegExp"), [v("Stop"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => put(call(h, "el", [v("plan")]), "value", v("{")))
          |> ignore
          wait(() => {
            call(call(h, "el", [v("assess")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("decision")]), "textContent"),
              make(global_value("RegExp"), [v("JSON"), v("")]),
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
        "the window and earlier marker move all synchronized cursors without rebuilding the plots",
      ),
      v(() => {
        promise(() => {
          let data : V = @host.checked(() => invoke(physics.val, [v("first")]))
          let frames : V = @host.checked(() => {
            call(global_value("Array"), "from", [
              obj([("length", v(201))]),
              v((__value : V, i : V) => {
                merge([
                  obj([]),
                  invoke(frame.val, [v(number(i) / 50.0)]),
                  obj([
                    (
                      "body_position_error_m",
                      if truthy(v(number(i) < 5.0)) {
                        v(0.06)
                      } else {
                        v(0)
                      },
                    ),
                  ]),
                ])
              }),
            ])
          })
          let candidate : V = @host.checked(() => {
            merge([
              obj([]),
              invoke(trial.val, [v(20), frames]),
              obj([
                ("clock_hz", v(50)),
                (
                  "reference_replay",
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [frames])),
                      sequence([invoke(frame.val, [v(8)])]),
                    ]).cast(),
                  ),
                ),
              ]),
            ])
          })
          @host.checked(() => {
            put(
              prop(prop(data, "report"), "baseline"),
              "trials",
              sequence([invoke(global_value("structuredClone"), [candidate])]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              prop(prop(data, "report"), "candidate"),
              "trials",
              sequence([candidate]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(lookup(prop(candidate, "replay"), v(0)), "contacts", v(0))
          })
          |> ignore
          let group_15906 : V = @host.checked(() => {
            make(prop(prop(api_bindings, "dependency_2"), "JSDOM"), [
              v("<main></main>"),
            ])
          })
          let window : V = prop(group_15906, "window")
          let root : V = @host.checked(() => {
            call(prop(window, "document"), "querySelector", [v("main")])
          })
          let el : V = v((name : V) => {
            call(root, "querySelector", [combine(v("#le-"), name)])
          })
          let requests : V = sequence([])
          let app : V = @host.checked(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_5"),
                "mountLearningExperiments",
              ),
              [
                obj([
                  ("root", root),
                  ("embedded", v(true)),
                  (
                    "fetchImpl",
                    v((url : V, arg_1 : V) => {
                      promise(() => {
                        let group_16162 : V = arg_1
                        let method_value : V = prop(group_16162, "method")
                        @host.checked(() => {
                          call(requests, "push", [method_value])
                        })
                        |> ignore
                        return @host.checked(() => {
                          obj([
                            ("ok", v(true)),
                            (
                              "json",
                              v(() => {
                                if truthy(call(url, "endsWith", [v("/0")])) {
                                  data
                                } else {
                                  listing.val
                                }
                              }),
                            ),
                          ])
                        })
                      })
                    }),
                  ),
                ]),
              ],
            )
          })
          wait(() => call(app, "refresh", [])) |> ignore
          wait(() => call(app, "inspect", [v(0), v(0)])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(el, [v("cursor")]), "value"),
              v("100"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(el, [v("observation")]), "textContent"),
              make(global_value("RegExp"), [
                v("2\\.000 s.*Baseline: height.*Reference: height"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(el, [v("match")]), "textContent"),
              make(global_value("RegExp"), [v("Provisional"), v("")]),
            ])
          })
          |> ignore
          let plots : V = @host.checked(() => {
            call(global_value("Array"), "from", [
              call(root, "querySelectorAll", [v("path.le-cursor")]),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(plots, "length"),
              v(3),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(lookup(plots, v(0)), "getAttribute", [v("d")]),
              v("M 176 8 V 176"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(el, [v("earlier")]), "hidden"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => call(invoke(el, [v("earlier")]), "click", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(el, [v("cursor")]), "value"),
              v("4"),
            ])
          })
          |> ignore
          for path in entries(plots) {
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                prop(path, "isConnected"),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                v(
                  number(
                    call(global_value("Math"), "abs", [
                      v(
                        number(
                          invoke(global_value("Number"), [
                            lookup(
                              call(
                                call(path, "getAttribute", [v("d")]),
                                "split",
                                [v(" ")],
                              ),
                              v(1),
                            ),
                          ]),
                        ) -
                        10.88,
                      ),
                    ]),
                  ) <
                  1.0e-9,
                ),
              ])
            })
            |> ignore
          }
          @host.checked(() => call(invoke(el, [v("divergence")]), "click", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(el, [v("cursor")]), "value"),
              v("0"),
            ])
          })
          |> ignore
          @host.checked(() => call(invoke(el, [v("tail")]), "click", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(el, [v("cursor")]), "value"),
              v("100"),
            ])
          })
          |> ignore
          @host.checked(() => call(invoke(el, [v("end")]), "click", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(el, [v("cursor")]), "value"),
              v("200"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(lookup(plots, v(0)), "getAttribute", [v("d")]),
              v("M 348 8 V 176"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [requests, sequence([v("GET"), v("GET")])],
            )
          })
          |> ignore
          @host.checked(() => call(window, "close", [])) |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    recorded.val = merge([
      obj([]),
      listing.val,
      obj([
        (
          "experiment_robot_ids",
          obj([("first", v("g1-simulation")), ("warm", v("g1-simulation"))]),
        ),
        ("replay_experiment_ids", sequence([v("warm")])),
      ]),
    ])
    replay.val = obj([
      ("format", v("moonrobo.pose-replay.v1")),
      ("experiment_id", v("warm")),
      ("source", obj([("model_ref", v("unitree_g1/g1.xml"))])),
      (
        "model",
        obj([
          ("id", v("g1")),
          ("sha256", call(v("a"), "repeat", [v(64)])),
          ("coordinate_system", v("right-handed-z-up")),
          ("bodies", sequence([obj([("id", v("root")), ("name", v("root"))])])),
          (
            "visuals",
            sequence([
              obj([
                ("id", v("pelvis")),
                ("body_id", v("root")),
                ("local_position", sequence([v(0), v(0), v(0)])),
                ("local_quaternion_wxyz", sequence([v(1), v(0), v(0), v(0)])),
                ("geometry", obj([("kind", v("sphere")), ("radius", v(0.1))])),
              ]),
            ]),
          ),
        ]),
      ),
      (
        "clips",
        call(sequence([v("walk"), v("step")]), "map", [
          v((id : V) => {
            obj([
              ("id", id),
              (
                "tracks",
                sequence([
                  obj([
                    ("id", v("main")),
                    ("kind", v("physics")),
                    (
                      "frames",
                      call(sequence([v(0), v(1)]), "map", [
                        v((time_s : V) => {
                          obj([
                            ("time_s", time_s),
                            (
                              "bodies",
                              sequence([
                                obj([
                                  ("body_id", v("root")),
                                  ("position", sequence([v(0), v(0), time_s])),
                                  (
                                    "quaternion_wxyz",
                                    sequence([v(1), v(0), v(0), v(0)]),
                                  ),
                                ]),
                              ]),
                            ),
                          ])
                        }),
                      ]),
                    ),
                  ]),
                ]),
              ),
            ])
          }),
        ]),
      ),
    ])
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "an empty G1 book identifies the disabled picker and links to the exported example from every data tab",
      ),
      v((t : V) => {
        promise(() => {
          let h : V = @host.checked(() => {
            workspace(
              t,
              sequence([
                merge([
                  obj([]),
                  recorded.val,
                  obj([
                    ("experiments", sequence([])),
                    ("replay_experiment_ids", sequence([])),
                  ]),
                ]),
                recorded.val,
              ]),
              undef(),
              undef(),
            )
          })
          @host.checked(() => {
            call(
              call(prop(prop(h, "window"), "document"), "querySelector", [
                v("[data-workspace=\"data\"]"),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              prop(call(h, "el", [v("lw-experiment")]), "disabled"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(
                lookup(
                  prop(call(h, "el", [v("lw-experiment")]), "selectedOptions"),
                  v(0),
                ),
                "textContent",
              ),
              make(global_value("RegExp"), [v("No experiments"), v("")]),
            ])
          })
          |> ignore
          for
            tab in entries(
              sequence([v("experiments"), v("results"), v("replay")]),
            ) {
            @host.checked(() => {
              call(call(h, "el", [combine(v("section-"), tab)]), "click", [])
            })
            |> ignore
            wait(() => call(h, "idle", [])) |> ignore
            let link : V = @host.checked(() => {
              call(call(h, "el", [combine(v("lw-"), tab)]), "querySelector", [
                v(".lw-empty .lw-overview-link"),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [call(link, "closest", [v("[hidden]")]), absent],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  call(
                    prop(
                      make(global_value("URL"), [prop(link, "href")]),
                      "searchParams",
                    ),
                    "get",
                    [v("archive")],
                  ),
                  v("1"),
                ],
              )
            })
            |> ignore
          }
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("lw-show-recordings")]), "hidden"),
              v(true),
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
          @host.checked(() => {
            call(call(h, "el", [v("section-experiments")]), "click", [])
          })
          |> ignore
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => {
            call(call(h, "el", [v("lw-refresh")]), "click", [])
          })
          |> ignore
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("lw-experiment")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("lw-replay-help")]), "hidden"),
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
        "the G1 model preview opens the same initial recording as the experiment picker regardless of registry order",
      ),
      v((t : V) => {
        promise(() => {
          let registry : V = @host.checked(() => {
            merge([
              obj([]),
              recorded.val,
              obj([
                (
                  "experiments",
                  sequence([
                    invoke(experiment.val, [v("warm")]),
                    invoke(experiment.val, [v("first")]),
                  ]),
                ),
                ("replay_experiment_ids", sequence([v("warm"), v("first")])),
              ]),
            ])
          })
          let h : V = @host.checked(() => {
            workspace(t, sequence([registry]), undef(), undef())
          })
          let doc : V = prop(prop(h, "window"), "document")
          let app : V = @host.checked(() => {
            call(doc, "querySelector", [v("main")])
          })
          let slot : V = @host.checked(() => {
            call(doc, "createElement", [v("div")])
          })
          @host.checked(() => put(slot, "id", v("recorded-robot-slot")))
          |> ignore
          @host.checked(() => call(app, "append", [slot])) |> ignore
          let request : V = @host.checked(() => {
            call(global_value("Promise"), "withResolvers", [])
          })
          let model : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_4"), "mountRecordedRobot"),
              [
                obj([
                  ("app", app),
                  ("parking", call(h, "el", [v("parking")])),
                  ("loadRegistry", v(() => promise(() => { return registry }))),
                  (
                    "fetchImpl",
                    v((url : V) => {
                      promise(() => {
                        @host.checked(() => call(request, "resolve", [url]))
                        |> ignore
                        return obj([("ok", v(false))])
                      })
                    }),
                  ),
                ]),
              ],
            )
          })
          @host.checked(() => {
            call(t, "after", [v(() => call(model, "dispose", []))])
          })
          |> ignore
          let preview : V = wait(() => prop(request, "promise"))
          @host.checked(() => call(slot, "remove", [])) |> ignore
          @host.checked(() => {
            call(
              call(doc, "querySelector", [v("[data-workspace=\"data\"]")]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => call(h, "idle", [])) |> ignore
          let selected : V = @host.checked(() => {
            prop(call(h, "el", [v("lw-experiment")]), "value")
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              selected,
              v("first"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              preview,
              v(
                "/api/moondata/learning-experiments/" +
                string(selected) +
                "/replay",
              ),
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
        "G1 keeps the exact trial sample and an independent paused 3D cursor through tabs, refresh and reopen",
      ),
      v((t : V) => {
        promise(() => {
          let data : V = @host.checked(() => invoke(physics.val, [v("warm")]))
          @host.checked(() => {
            call(global_value("Object"), "assign", [
              lookup(
                prop(prop(prop(data, "report"), "candidate"), "trials"),
                v(0),
              ),
              obj([
                ("failed", v(false)),
                ("end_reason", v("time_limit")),
                ("requested_seconds", v(0.06)),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(prop(data, "report"), "candidate"), "trials"),
              "push",
              [
                merge([
                  obj([]),
                  invoke(trial.val, [v(20)]),
                  obj([("reference_start_step", v(1000))]),
                ]),
              ],
            )
          })
          |> ignore
          let reordered : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [data])
          })
          @host.checked(() => {
            call(
              prop(prop(prop(reordered, "report"), "candidate"), "trials"),
              "reverse",
              [],
            )
          })
          |> ignore
          let h : V = @host.checked(() => {
            workspace(
              t,
              sequence([recorded.val, data, replay.val, recorded.val, reordered]),
              v("?experiment=warm&view=results"),
              undef(),
            )
          })
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(prop(prop(h, "window"), "history"), "state"),
                "moonroboView",
              ),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              call(call(h, "el", [v("le-comparison")]), "querySelector", [
                v("button"),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => call(h, "change", [v("le-trial"), v("0")]))
          |> ignore
          @host.checked(() => {
            call(call(h, "el", [v("le-first-failed")]), "click", [])
          })
          |> ignore
          @host.checked(() => call(call(h, "el", [v("le-end")]), "click", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(prop(h, "views"), "at", [v(-1.0)]), "timeS"),
              v(0.04),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(call(h, "el", [v("section-replay")]), "click", [])
          })
          |> ignore
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => call(h, "change", [v("lr-action"), v("step")]))
          |> ignore
          @host.checked(() => {
            call(h, "change", [v("lr-time"), v(".625"), v("input")])
          })
          |> ignore
          let saved : V = @host.checked(() => {
            call(prop(h, "views"), "at", [v(-1.0)])
          })
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                saved,
                obj([
                  ("kind", v("g1")),
                  ("experimentId", v("warm")),
                  ("section", v("replay")),
                  ("seed", v(0)),
                  ("mode", v("original")),
                  ("trialKey", v("[\"stand\",20,1000]")),
                  ("timeS", v(0.04)),
                  ("checkpointChecksum", prop(reference.val, "checksum")),
                  ("physicsChecksum", prop(reference.val, "checksum")),
                  ("clipId", v("step")),
                  ("clipTimeS", v(0.625)),
                  ("modelChecksum", prop(prop(replay.val, "model"), "sha256")),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(call(h, "el", [v("section-results")]), "click", [])
          })
          |> ignore
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("le-trial")]), "value"),
              v("1"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("le-cursor")]), "value"),
              v("1"),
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
            call(call(h, "el", [v("lw-refresh")]), "click", [])
          })
          |> ignore
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("le-trial")]), "value"),
              v("0"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("le-cursor")]), "value"),
              v("1"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(5),
            ])
          })
          |> ignore
          let next : V = @host.checked(() => {
            workspace(
              t,
              sequence([recorded.val, replay.val, reordered]),
              v("?experiment=first&view=results"),
              v(true),
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(next, "requests"), "length"),
              v(0),
            ])
          })
          |> ignore
          wait(() => call(next, "reopen", [saved])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(next, "frames"), sequence([v(0.625)])],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(next, "el", [v("lr-action")]), "value"),
              v("step"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(call(next, "el", [v("lr-play")]), "getAttribute", [
                v("aria-pressed"),
              ]),
              v("false"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(next, "requests"), "length"),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(call(next, "el", [v("section-results")]), "click", [])
          })
          |> ignore
          wait(() => call(next, "idle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(next, "el", [v("le-trial")]), "value"),
              v("0"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(next, "el", [v("le-cursor")]), "value"),
              v("1"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(call(next, "el", [v("section-replay")]), "click", [])
          })
          |> ignore
          wait(() => call(next, "idle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(next, "el", [v("lr-time")]), "value"),
              v("0.625"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(next, "requests"), "length"),
              v(3),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(
                sequence(
                  spread([
                    v(
                      call(global_value("Array"), "from", [prop(h, "requests")]),
                    ),
                    v(
                      call(global_value("Array"), "from", [
                        prop(next, "requests"),
                      ]),
                    ),
                  ]).cast(),
                ),
                "every",
                [
                  v((request : V) => {
                    then_value(v(same(prop(request, "method"), v("GET"))), () => {
                      v(!truthy(prop(request, "body")))
                    })
                  }),
                ],
              ),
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
        "a missing experiment link returns to the list without selecting the newest record or overwriting the saved view",
      ),
      v((t : V) => {
        promise(() => {
          let h : V = @host.checked(() => {
            workspace(
              t,
              sequence([recorded.val]),
              v("?experiment=absent&view=replay"),
              undef(),
            )
          })
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(prop(h, "slot"), "dataset"), "learningSection"),
              v("experiments"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("lw-experiment")]), "selectedIndex"),
              v(-1.0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("lw-status")]), "textContent"),
              make(global_value("RegExp"), [v("unavailable.*absent"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "views"), "length"),
              v(0),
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
          @host.checked(() => {
            call(
              call(call(h, "el", [v("lw-cards")]), "querySelector", [
                v("[data-lw-experiment=\"first\"]"),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(prop(h, "views"), "at", [v(-1.0)]), "experimentId"),
              v("first"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(call(h, "el", [v("lw-status")]), "dataset"), "error"),
              v("false"),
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
        "a shared G1 link opens its registered experiment even when another record sorts first",
      ),
      v((t : V) => {
        promise(() => {
          let h : V = @host.checked(() => {
            workspace(
              t,
              sequence([recorded.val]),
              v("?experiment=first&view=results"),
              undef(),
            )
          })
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("lw-experiment")]), "value"),
              v("first"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(prop(h, "slot"), "dataset"), "learningSection"),
              v("results"),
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
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(h, "views"),
                sequence([
                  obj([
                    ("kind", v("g1")),
                    ("experimentId", v("first")),
                    ("section", v("results")),
                  ]),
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
        "G1 refuses a changed actor, missing exact sample, changed recording and unregistered mode",
      ),
      v((t : V) => {
        promise(() => {
          let view : V = obj([
            ("kind", v("g1")),
            ("experimentId", v("warm")),
            ("section", v("results")),
            ("seed", v(0)),
            ("mode", v("original")),
            ("trialKey", v("[\"stand\",20,null]")),
            ("timeS", v(0.03)),
            ("physicsChecksum", prop(reference.val, "checksum")),
            ("checkpointChecksum", prop(reference.val, "checksum")),
          ])
          let h : V = @host.checked(() => {
            workspace(
              t,
              sequence([
                recorded.val,
                recorded.val,
                recorded.val,
                invoke(physics.val, [v("warm")]),
                recorded.val,
                replay.val,
              ]),
              undef(),
              undef(),
            )
          })
          wait(() => {
            call(h, "reopen", [
              merge([obj([]), view, obj([("checkpointChecksum", v("changed"))])]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("le-status")]), "textContent"),
              make(global_value("RegExp"), [v("missing"), v("")]),
            ])
          })
          |> ignore
          wait(() => {
            call(h, "reopen", [merge([obj([]), view, obj([("mode", v(".."))])])])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(2),
            ])
          })
          |> ignore
          wait(() => call(h, "reopen", [view])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("le-inspector")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("le-status")]), "textContent"),
              make(global_value("RegExp"), [v("missing"), v("")]),
            ])
          })
          |> ignore
          wait(() => {
            call(h, "reopen", [
              merge([
                obj([]),
                view,
                obj([
                  ("section", v("replay")),
                  ("clipId", v("removed")),
                  ("clipTimeS", v(0)),
                  ("modelChecksum", prop(prop(replay.val, "model"), "sha256")),
                ]),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("lr-player")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("lr-status")]), "textContent"),
              make(global_value("RegExp"), [v("unavailable"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(h, "frames"), sequence([])],
            )
          })
          |> ignore
          @host.checked(() => call(h, "change", [v("lr-action"), v("walk")]))
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(h, "frames"), sequence([v(0)])],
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
        "Operate validates against the current G1 registry and does not poll after a failed reopen",
      ),
      v((t : V) => {
        promise(() => {
          let view : V = obj([
            ("kind", v("g1")),
            ("experimentId", v("warm")),
            ("section", v("results")),
          ])
          let lookup_value : V = v((registry : V) => {
            invoke(prop(prop(api_bindings, "dependency_3"), "validateG1View"), [
              view,
              v(""),
              v(() => {
                promise(() => {
                  obj([
                    ("ok", v(true)),
                    ("json", v(() => promise(() => { return registry }))),
                  ])
                })
              }),
            ])
          })
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              wait(() => invoke(lookup_value, [recorded.val])),
              obj([("status", v("ready")), ("name", v("warm"))]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(wait(() => invoke(lookup_value, [listing.val])), "status"),
            v("missing"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              wait(() => {
                invoke(lookup_value, [
                  merge([
                    obj([]),
                    recorded.val,
                    obj([("physical_execution_allowed", v(true))]),
                  ]),
                ])
              }),
              "status",
            ),
            v("error"),
          ])
          |> ignore
          let h : V = @host.checked(() => {
            workspace(
              t,
              sequence([
                make(global_value("Error"), [v("offline")]),
                recorded.val,
              ]),
              undef(),
              undef(),
            )
          })
          wait(() => call(h, "reopen", [view])) |> ignore
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(call(h, "el", [v("lw-status")]), "dataset"), "error"),
              v("true"),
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
          @host.checked(() => {
            call(call(h, "el", [v("lw-refresh")]), "click", [])
          })
          |> ignore
          wait(() => call(h, "idle", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("lw-experiment")]), "value"),
              v("warm"),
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
        "G1 resumes a non-default candidate and evaluation only while its exact physics report is available",
      ),
      v((t : V) => {
        promise(() => {
          let registry : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [recorded.val])
          })
          let actor : V = obj([
            ("uri", v("moondata://blobs/sha256/ab/abc007")),
            ("checksum", v("sha256:abc007")),
          ])
          let warm : V = @host.checked(() => {
            call(prop(registry, "experiments"), "find", [
              v((row : V) => v(same(prop(row, "experiment_id"), v("warm")))),
            ])
          })
          @host.checked(() => {
            call(prop(warm, "candidates"), "push", [
              merge([
                obj([]),
                candidate.val,
                obj([("seed", v(7)), ("checkpoint_ref", actor)]),
              ]),
            ])
          })
          |> ignore
          let report : V = @host.checked(() => {
            merge([
              obj([]),
              invoke(physics.val, [v("warm")]),
              obj([
                ("seed", v(7)),
                ("evaluation_mode", v("fresh-ten-second")),
                (
                  "followup",
                  obj([
                    ("format", v("moonrobo.g1-candidate-followup.v1")),
                    ("physical_execution_allowed", v(false)),
                    ("original_duration_s", v(2)),
                    (
                      "candidates",
                      sequence([
                        obj([
                          ("seed", v(7)),
                          (
                            "evaluations",
                            sequence([
                              obj([
                                ("mode", v("fresh-ten-second")),
                                ("summary", stats.val),
                              ]),
                            ]),
                          ),
                        ]),
                      ]),
                    ),
                  ]),
                ),
              ]),
            ])
          })
          let replaced : V = merge([
            obj([]),
            report,
            obj([
              (
                "data_ref",
                obj([
                  ("uri", v("moondata://blobs/sha256/de/def123")),
                  ("checksum", v("sha256:def123")),
                ]),
              ),
            ]),
          ])
          let h : V = @host.checked(() => {
            workspace(
              t,
              sequence([registry, report, registry, replaced]),
              undef(),
              undef(),
            )
          })
          let saved : V = obj([
            ("kind", v("g1")),
            ("experimentId", v("warm")),
            ("section", v("results")),
            ("seed", v(7)),
            ("mode", v("fresh-ten-second")),
            ("checkpointChecksum", prop(actor, "checksum")),
            ("physicsChecksum", prop(reference.val, "checksum")),
            ("trialKey", v("[\"stand\",20,null]")),
            ("timeS", v(0.06)),
          ])
          wait(() => call(h, "reopen", [saved])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(lookup(prop(h, "requests"), v(1)), "url"),
              make(global_value("RegExp"), [
                v("\\/warm\\/physics\\/7\\/fresh-ten-second$"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("le-inspector")]), "hidden"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("le-evaluation")]), "value"),
              prop(saved, "mode"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("le-cursor")]), "value"),
              v("2"),
            ])
          })
          |> ignore
          @host.checked(() => call(call(h, "el", [v("le-prev")]), "click", []))
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                call(prop(h, "views"), "at", [v(-1.0)]),
                merge([obj([]), saved, obj([("timeS", v(0.04))])]),
              ],
            )
          })
          |> ignore
          wait(() => {
            call(h, "reopen", [call(prop(h, "views"), "at", [v(-1.0)])])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("le-inspector")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("le-status")]), "textContent"),
              make(global_value("RegExp"), [v("changed or is missing"), v("")]),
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
        "a late G1 recording cannot overwrite a newer reopen of another clip in the same experiment",
      ),
      v((t : V) => {
        promise(() => {
          let started : V = @host.checked(() => {
            call(global_value("Promise"), "withResolvers", [])
          })
          let delayed : V = @host.checked(() => {
            call(global_value("Promise"), "withResolvers", [])
          })
          let h : V = @host.checked(() => {
            workspace(
              t,
              sequence([
                recorded.val,
                v(() => {
                  call(started, "resolve", []) |> ignore
                  return prop(delayed, "promise")
                }),
                recorded.val,
                replay.val,
              ]),
              undef(),
              undef(),
            )
          })
          let saved : V = obj([
            ("kind", v("g1")),
            ("experimentId", v("warm")),
            ("section", v("replay")),
            ("modelChecksum", prop(prop(replay.val, "model"), "sha256")),
          ])
          let first : V = @host.checked(() => {
            call(h, "reopen", [
              merge([
                obj([]),
                saved,
                obj([("clipId", v("walk")), ("clipTimeS", v(0.25))]),
              ]),
            ])
          })
          wait(() => prop(started, "promise")) |> ignore
          let latest : V = merge([
            obj([]),
            saved,
            obj([("clipId", v("step")), ("clipTimeS", v(0.75))]),
          ])
          wait(() => call(h, "reopen", [latest])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(lookup(prop(h, "requests"), v(1)), "signal"), "aborted"),
              v(true),
            ])
          })
          |> ignore
          let updates : V = prop(prop(h, "views"), "length")
          @host.checked(() => call(delayed, "resolve", [replay.val])) |> ignore
          wait(() => first) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "views"), "length"),
              updates,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [call(prop(h, "views"), "at", [v(-1.0)]), latest],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(h, "frames"), sequence([v(0.75)])],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("lr-action")]), "value"),
              v("step"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("lr-time")]), "value"),
              v("0.75"),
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
        "G1 checks the recording source, model and timeline before drawing a saved frame",
      ),
      v((t : V) => {
        promise(() => {
          let foreign : V = merge([
            obj([]),
            replay.val,
            obj([("source", obj([("model_ref", v("another_robot/scene.xml"))]))]),
          ])
          let changed : V = @host.checked(() => {
            merge([
              obj([]),
              replay.val,
              obj([
                (
                  "model",
                  merge([
                    obj([]),
                    prop(replay.val, "model"),
                    obj([("sha256", call(v("b"), "repeat", [v(64)]))]),
                  ]),
                ),
              ]),
            ])
          })
          let h : V = @host.checked(() => {
            workspace(
              t,
              sequence([
                recorded.val,
                foreign,
                recorded.val,
                changed,
                recorded.val,
                replay.val,
                recorded.val,
                replay.val,
              ]),
              undef(),
              undef(),
            )
          })
          let saved : V = obj([
            ("kind", v("g1")),
            ("experimentId", v("warm")),
            ("section", v("replay")),
            ("clipId", v("step")),
            ("clipTimeS", v(0)),
            ("modelChecksum", prop(prop(replay.val, "model"), "sha256")),
          ])
          wait(() => call(h, "reopen", [saved])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("lr-status")]), "textContent"),
              make(global_value("RegExp"), [v("different robot"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "reopen", [saved])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("lr-status")]), "textContent"),
              make(global_value("RegExp"), [v("unavailable"), v("")]),
            ])
          })
          |> ignore
          wait(() => {
            call(h, "reopen", [
              merge([obj([]), saved, obj([("clipTimeS", v(1.1))])]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("lr-player")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(h, "frames"), sequence([])],
            )
          })
          |> ignore
          wait(() => call(h, "reopen", [saved])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(h, "frames"), sequence([v(0)])],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("lr-action")]), "value"),
              v("step"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(call(h, "el", [v("lr-play")]), "getAttribute", [
                v("aria-pressed"),
              ]),
              v("false"),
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
