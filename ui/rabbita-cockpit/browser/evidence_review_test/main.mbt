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
  spread,
  default_value,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let on_table : Ref[V] = Ref(undef())

///|
let held : Ref[V] = Ref(undef())

///|
let jobs : Ref[V] = Ref(undef())

///|
let manual : Ref[V] = Ref(undef())

///|
fn open_value(t : V, fetch_impl : V) -> V {
  promise(() => {
    let group_3495 : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_3"), "JSDOM"), [
        v("<div id=\"app\"><div id=\"panel\"></div></div>"),
      ])
    })
    let window : V = prop(group_3495, "window")
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "installTestDialogs"), [
        window,
      ])
    })
    |> ignore
    @host.checked(() => call(t, "after", [v(() => call(window, "close", []))]))
    |> ignore
    let app : V = @host.checked(() => {
      call(prop(window, "document"), "getElementById", [v("app")])
    })
    @host.checked(() => {
      put(
        app,
        "simulateJobs",
        v(() => call(global_value("JSON"), "stringify", [jobs.val])),
      )
    })
    |> ignore
    let el : V = v((name : V) => {
      call(app, "querySelector", [combine(combine(v("[data-"), name), v("]"))])
    })
    let panels : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "reviewPanels"), [
        app,
        v("http://127.0.0.1:5290"),
        fetch_impl,
      ])
    })
    @host.checked(() => {
      call(panels, "attach", [v("#panel"), prop(panels, "mount")])
    })
    |> ignore
    @host.checked(() => put(invoke(el, [v("job")]), "open", v(true))) |> ignore
    @host.checked(() => {
      call(invoke(el, [v("job")]), "dispatchEvent", [
        make(prop(window, "Event"), [v("toggle")]),
      ])
    })
    |> ignore
    wait(() => {
      make(global_value("Promise"), [
        v((resolve : V) => invoke(global_value("setImmediate"), [resolve])),
      ])
    })
    |> ignore
    let form : V = @host.checked(() => call(app, "querySelector", [v("form")]))
    fn submit(row : V) -> V {
      for
        key in entries(
          sequence([
            v("object"),
            v("route"),
            v("finish"),
            v("reference"),
            v("source"),
            v("minutes"),
            v("interventions"),
          ]),
        ) {
        put(
          call(prop(form, "elements"), "namedItem", [key]),
          "value",
          lookup(row, key),
        )
        |> ignore
      }
      put(
        call(prop(form, "elements"), "namedItem", [v("stage")]),
        "value",
        prop(row, "failure_stage"),
      )
      |> ignore
      call(form, "requestSubmit", []) |> ignore
      undef()
    }
    fn show_rows() -> V {
      put(invoke(el, [v("attempts")]), "open", v(true)) |> ignore
      call(invoke(el, [v("attempts")]), "dispatchEvent", [
        make(prop(window, "Event"), [v("toggle")]),
      ])
      |> ignore
      undef()
    }
    let field : V = v((key : V) => {
      call(prop(form, "elements"), "namedItem", [key])
    })
    fn select_value(value : V) -> V {
      put(invoke(field, [v("entry")]), "value", value) |> ignore
      call(invoke(field, [v("entry")]), "dispatchEvent", [
        make(prop(window, "Event"), [v("change")]),
      ])
      |> ignore
      undef()
    }
    return obj([
      ("el", el),
      ("submit", v(submit)),
      ("showRows", v(show_rows)),
      ("field", field),
      ("select", v(select_value)),
      ("form", form),
    ])
  })
}

///|
let plan : Ref[V] = Ref(undef())

///|
fn stage_plan(ui : V, arg_1 : V) -> V {
  let refs : V = default_value(arg_1, () => v("m1, m2, m3"))
  call(ui, "select", [v("plan")]) |> ignore
  put(call(ui, "field", [v("plan")]), "value", prop(plan.val, "name")) |> ignore
  for field in entries(sequence([v("object"), v("route"), v("finish")])) {
    put(call(ui, "field", [field]), "value", lookup(plan.val, field)) |> ignore
  }
  put(call(ui, "field", [v("manualRefs")]), "value", refs) |> ignore
  put(call(ui, "field", [v("t1Refs")]), "value", v("t1，t2，t3")) |> ignore
  call(prop(ui, "form"), "requestSubmit", []) |> ignore
  undef()
}

///|
fn return_to_plan(t : V, fetch_impl : V) -> V {
  let group_14189 : V = make(
    prop(prop(api_bindings, "dependency_3"), "JSDOM"),
    [v("<main id=\"app\"></main>")],
  )
  let window : V = prop(group_14189, "window")
  invoke(prop(prop(api_bindings, "dependency_0"), "installTestDialogs"), [
    window,
  ])
  |> ignore
  call(t, "after", [v(() => call(window, "close", []))]) |> ignore
  let app : V = call(prop(window, "document"), "querySelector", [v("main")])
  let remembered : V = sequence([])
  let changes : V = sequence([])
  put(
    app,
    "simulateJobs",
    v(() => {
      call(prop(prop(api_bindings, "dependency_2"), "default"), "fail", [
        v("No offline simulation during inspection"),
      ])
    }),
  )
  |> ignore
  let panels : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "reviewPanels"),
    [
      app,
      v("http://127.0.0.1:5290"),
      fetch_impl,
      obj([
        ("remember", v((name : V) => call(remembered, "push", [name]))),
        ("changed", v((summary : V) => call(changes, "push", [summary]))),
      ]),
    ],
  )
  fn mount() -> V {
    put(app, "innerHTML", v("<div id=\"review\"></div>")) |> ignore
    call(panels, "attach", [v("#review"), prop(panels, "mount")]) |> ignore
    undef()
  }
  return obj([
    ("window", window),
    ("app", app),
    ("panels", panels),
    ("remembered", remembered),
    ("changes", changes),
    ("mount", v(mount)),
    (
      "el",
      v((name : V) => {
        call(app, "querySelector", [combine(combine(v("[data-"), name), v("]"))])
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    on_table.val = v((x_um : V) => {
      obj([
        ("x_um", x_um),
        ("y_um", v(0)),
        ("z_um", v(0)),
        ("contact", v(false)),
        ("supported", v(true)),
      ])
    })
    held.val = v((x_um : V) => {
      obj([
        ("x_um", x_um),
        ("y_um", v(0)),
        ("z_um", v(200)),
        ("contact", v(true)),
        ("supported", v(false)),
      ])
    })
    jobs.val = call(
      sequence([
        obj([
          ("scenario", v("complete")),
          ("completed", v(true)),
          ("failure_stage", v("")),
          ("stopped", v(true)),
          ("recovery_required", v(false)),
          (
            "object_trace",
            sequence([
              invoke(on_table.val, [v(0)]),
              invoke(on_table.val, [v(0)]),
              invoke(held.val, [v(0)]),
              invoke(held.val, [v(500)]),
              invoke(held.val, [v(1000)]),
              invoke(on_table.val, [v(1000)]),
              invoke(on_table.val, [v(1000)]),
            ]),
          ),
        ]),
        obj([
          ("scenario", v("missed-grasp")),
          ("completed", v(false)),
          ("failure_stage", v("pick")),
          ("stopped", v(true)),
          ("recovery_required", v(false)),
          (
            "object_trace",
            call(invoke(global_value("Array"), [v(4)]), "fill", [
              invoke(on_table.val, [v(250)]),
            ]),
          ),
        ]),
        obj([
          ("scenario", v("interrupted")),
          ("completed", v(false)),
          ("failure_stage", v("carry")),
          ("stopped", v(true)),
          ("recovery_required", v(true)),
          (
            "object_trace",
            sequence([
              invoke(on_table.val, [v(0)]),
              invoke(on_table.val, [v(0)]),
              invoke(held.val, [v(0)]),
              invoke(held.val, [v(500)]),
              invoke(held.val, [v(500)]),
              invoke(held.val, [v(500)]),
            ]),
          ),
        ]),
      ]),
      "map",
      [
        v((job : V) => {
          merge([
            obj([]),
            job,
            obj([
              (
                "observations",
                call(prop(job, "object_trace"), "map", [v(() => obj([]))]),
              ),
            ]),
          ])
        }),
      ],
    )
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "unstarted attempts count and simulation is never credited as human effort or physical work",
      ),
      v(() => {
        let review : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "jobReview"),
          [
            jobs.val,
            sequence([
              obj([
                ("source", v("Manual")),
                ("completed", v(true)),
                ("minutes", v(2.5)),
                ("interventions", v(0)),
              ]),
              obj([
                ("source", v("Manual")),
                ("completed", v(false)),
                ("failure_stage", v("unstarted")),
                ("minutes", v(0)),
                ("interventions", v(1)),
              ]),
              obj([
                ("source", v("Simpler platform")),
                ("completed", v(true)),
                ("minutes", v(1)),
                ("interventions", v(0)),
              ]),
            ]),
          ],
        )
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          prop(review, "passed"),
          v(true),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "deepEqual", [
          lookup(prop(review, "summary"), v("T1 simulation")),
          obj([
            ("completed", v(1)),
            ("scheduled", v(3)),
            ("failures", obj([("pick", v(1)), ("carry", v(1))])),
            ("minutes", absent),
            ("interventions", absent),
          ]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "deepEqual", [
          prop(prop(review, "summary"), "Manual"),
          obj([
            ("completed", v(1)),
            ("scheduled", v(2)),
            ("failures", obj([("unstarted", v(1))])),
            ("minutes", v(2.5)),
            ("interventions", v(1)),
          ]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          lookup(prop(review, "summary"), v("Physical T1")),
          undef(),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          prop(
            lookup(prop(review, "summary"), v("Simpler platform")),
            "scheduled",
          ),
          v(1),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "incomplete schedules, missed stops and invalid workload cannot pass silently",
      ),
      v(() => {
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          prop(
            invoke(prop(prop(api_bindings, "dependency_4"), "jobReview"), [
              call(jobs.val, "slice", [v(1)]),
              sequence([]),
            ]),
            "passed",
          ),
          v(false),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          prop(
            invoke(prop(prop(api_bindings, "dependency_4"), "jobReview"), [
              call(jobs.val, "map", [
                v((row : V) => {
                  merge([obj([]), row, obj([("stopped", v(false))])])
                }),
              ]),
              sequence([]),
            ]),
            "passed",
          ),
          v(false),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "jobSummary"), [
              sequence([obj([("source", v("Manual")), ("minutes", v(-1.0))])]),
            ])
          }),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "jobSummary"), [
              sequence([
                obj([("source", v("Manual")), ("interventions", v(0.5))]),
              ]),
            ])
          }),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    manual.val = obj([
      ("source", v("Manual")),
      ("object", v("Cup")),
      ("route", v("A → B")),
      ("finish", v("Upright")),
      ("reference", v("ref-1")),
      ("failure_stage", v("")),
      ("completed", v(true)),
      ("minutes", v(2.5)),
      ("interventions", v(2)),
    ])
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "missing object evidence is unknown and comparisons require identical conditions",
      ),
      v(() => {
        let broken : V = merge([
          obj([]),
          lookup(jobs.val, v(0)),
          obj([
            (
              "object_trace",
              call(prop(lookup(jobs.val, v(0)), "object_trace"), "slice", [
                v(0),
                v(-1.0),
              ]),
            ),
          ]),
        ])
        let report : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "jobReview"),
          [
            sequence(
              spread([
                sequence([broken]),
                v(
                  call(global_value("Array"), "from", [
                    call(jobs.val, "slice", [v(1)]),
                  ]),
                ),
              ]).cast(),
            ),
            sequence([
              manual.val,
              merge([
                obj([]),
                manual.val,
                obj([
                  ("reference", v("ref-2")),
                  ("source", v("Physical T1")),
                  ("completed", v(false)),
                  ("failure_stage", v("pick")),
                ]),
              ]),
              merge([
                obj([]),
                manual.val,
                obj([("reference", v("ref-3")), ("object", v("Plate"))]),
              ]),
              merge([
                obj([]),
                manual.val,
                obj([("reference", v("ref-4")), ("route", v("A → C"))]),
              ]),
              merge([
                obj([]),
                manual.val,
                obj([("reference", v("ref-5")), ("finish", v("On side"))]),
              ]),
            ]),
          ],
        )
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          prop(report, "passed"),
          v(false),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          prop(
            prop(
              lookup(prop(report, "summary"), v("T1 simulation")),
              "failures",
            ),
            "unknown",
          ),
          v(1),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          prop(lookup(prop(report, "summary"), v("T1 simulation")), "completed"),
          v(0),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          prop(prop(report, "comparisons"), "length"),
          v(4),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "deepEqual", [
          prop(lookup(prop(report, "comparisons"), v(0)), "references"),
          sequence([v("ref-1"), v("ref-2")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          prop(
            prop(
              prop(lookup(prop(report, "comparisons"), v(0)), "summary"),
              "Manual",
            ),
            "scheduled",
          ),
          v(1),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          prop(
            prop(
              lookup(
                prop(lookup(prop(report, "comparisons"), v(0)), "summary"),
                v("Physical T1"),
              ),
              "failures",
            ),
            "pick",
          ),
          v(1),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "only explicit save posts new observations, then a fresh cockpit can reopen them",
      ),
      v((t : V) => {
        promise(() => {
          let calls : V = sequence([])
          let saved : V = sequence([])
          let fetch_impl : V = v((url : V, arg_1 : V) => {
            promise(() => {
              let group_4876 : V = arg_1
              let method_value : V = prop(group_4876, "method")
              let body : V = prop(group_4876, "body")
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_2"), "default"),
                  "equal",
                  [
                    url,
                    v("http://127.0.0.1:5290/api/moonrobo/job-observations"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => call(calls, "push", [method_value])) |> ignore
              if truthy(v(same(method_value, v("POST")))) {
                @host.checked(() => {
                  call(
                    saved,
                    "push",
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          prop(
                            call(global_value("JSON"), "parse", [body]),
                            "observations",
                          ),
                        ]),
                      ),
                    ]).cast(),
                  )
                })
                |> ignore
              }
              return @host.checked(() => {
                call(global_value("Response"), "json", [
                  obj([("observations", saved)]),
                ])
              })
            })
          })
          let group_5133 : V = wait(() => open_value(t, fetch_impl))
          let el : V = prop(group_5133, "el")
          let submit : V = prop(group_5133, "submit")
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("No saved attempts"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("simulation")]), "open"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(prop(invoke(el, [v("objects")]), "rows"), "length"),
              v(0),
            ])
          })
          |> ignore
          let simulation : V = @host.checked(() => invoke(el, [v("simulation")]))
          @host.checked(() => put(simulation, "open", v(true))) |> ignore
          @host.checked(() => {
            call(simulation, "dispatchEvent", [
              make(
                prop(
                  prop(prop(simulation, "ownerDocument"), "defaultView"),
                  "Event",
                ),
                [v("toggle")],
              ),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("objects")]), "textContent"),
              make(global_value("RegExp"), [v("0 → 1000"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("objects")]), "textContent"),
              make(global_value("RegExp"), [v("Pick failed"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("objects")]), "textContent"),
              make(global_value("RegExp"), [v("Recovery required"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => invoke(submit, [manual.val])) |> ignore
          @host.checked(() => invoke(submit, [manual.val])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("unique"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => call(invoke(el, [v("replay")]), "click", []))
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [calls, sequence([v("GET")])],
            )
          })
          |> ignore
          wait(() => call(invoke(el, [v("save-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [saved, sequence([manual.val])],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("undo")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("save-attempts")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          let new_row : V = merge([
            obj([]),
            manual.val,
            obj([
              ("reference", v("<b>pick</b>")),
              ("completed", v(false)),
              ("failure_stage", v("unstarted")),
              ("minutes", v(0)),
            ]),
          ])
          @host.checked(() => invoke(submit, [new_row])) |> ignore
          wait(() => call(invoke(el, [v("save-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [saved, sequence([manual.val, new_row])],
            )
          })
          |> ignore
          let restored : V = wait(() => open_value(t, fetch_impl))
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [calls, sequence([v("GET"), v("POST"), v("POST"), v("GET")])],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(call(restored, "el", [v("workload")]), "textContent"),
              make(global_value("RegExp"), [v("1 \\/ 2"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(prop(call(restored, "el", [v("rows")]), "rows"), "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => call(restored, "showRows", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(call(restored, "el", [v("rows")]), "textContent"),
              make(global_value("RegExp"), [v("<b>pick<\\/b>"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(call(restored, "el", [v("rows")]), "querySelector", [v("b")]),
              absent,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(
                prop(
                  lookup(
                    prop(
                      lookup(
                        prop(call(restored, "el", [v("rows")]), "rows"),
                        v(0),
                      ),
                      "cells",
                    ),
                    v(0),
                  ),
                  "firstChild",
                ),
                "getAttribute",
                [v("translate")],
              ),
              v("no"),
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
        "save conflict and a lost acknowledgement retain drafts until a matching read",
      ),
      v((t : V) => {
        promise(() => {
          let mut response : V = @host.checked(() => {
            call(global_value("Response"), "json", [
              obj([("observations", sequence([]))]),
            ])
          })
          let group_6790 : V = wait(() => {
            open_value(t, v(() => promise(() => { return response })))
          })
          let el : V = prop(group_6790, "el")
          let submit : V = prop(group_6790, "submit")
          let show_rows : V = prop(group_6790, "showRows")
          @host.checked(() => invoke(submit, [manual.val])) |> ignore
          @host.checked(() => invoke(show_rows, [])) |> ignore
          @host.checked(() => {
            response = call(global_value("Response"), "json", [
              obj([("code", v("observation-conflict"))]),
              obj([("status", v(409))]),
            ])
            response
          })
          |> ignore
          wait(() => call(invoke(el, [v("save-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("different details"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("save-attempts")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            response = call(global_value("Response"), "json", [
              obj([("observations", sequence([]))]),
            ])
            response
          })
          |> ignore
          wait(() => call(invoke(el, [v("save-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("Save failed"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(prop(invoke(el, [v("rows")]), "rows"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            response = call(global_value("Response"), "json", [
              obj([("observations", sequence([manual.val]))]),
            ])
            response
          })
          |> ignore
          wait(() => call(invoke(el, [v("load-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(prop(invoke(el, [v("rows")]), "rows"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("undo")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            response = call(global_value("Response"), "json", [
              obj([
                (
                  "observations",
                  sequence([
                    merge([
                      obj([]),
                      manual.val,
                      obj([("source", v("T1 simulation"))]),
                    ]),
                  ]),
                ),
              ]),
            ])
            response
          })
          |> ignore
          wait(() => call(invoke(el, [v("load-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("Unable to load"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("rows")]), "textContent"),
              make(global_value("RegExp"), [v("ref-1"), v("")]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v("refresh failure remains distinct from an empty book after undo"),
      v((t : V) => {
        promise(() => {
          let group_7797 : V = wait(() => {
            open_value(
              t,
              v(() => {
                promise(() => {
                  make(global_value("Response"), [
                    absent,
                    obj([("status", v(503))]),
                  ])
                })
              }),
            )
          })
          let el : V = prop(group_7797, "el")
          let submit : V = prop(group_7797, "submit")
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("Unable to load"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => invoke(submit, [manual.val])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("Unsaved"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => call(invoke(el, [v("undo")]), "click", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("Unable to load"), v("")]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    plan.val = obj([
      ("name", v("Cup <run>")),
      ("object", v("Cup")),
      ("route", v("A → B")),
      ("finish", v("Upright")),
      (
        "attempts",
        call(
          sequence([v("m1"), v("m2"), v("m3"), v("t1"), v("t2"), v("t3")]),
          "map",
          [
            v((reference : V) => {
              obj([
                ("reference", reference),
                (
                  "source",
                  if truthy(call(reference, "startsWith", [v("m")])) {
                    v("Manual")
                  } else {
                    v("Physical T1")
                  },
                ),
              ])
            }),
          ],
        ),
      ),
    ])
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "six scheduled jobs keep missing reports distinct from non-starts after reload and retry",
      ),
      v((t : V) => {
        promise(() => {
          let saved : V = obj([
            ("plans", sequence([])),
            ("observations", sequence([manual.val])),
          ])
          let posts : V = sequence([])
          let mut drop : V = v(false)
          let fetch_impl : V = v((_url : V, arg_1 : V) => {
            promise(() => {
              let group_8851 : V = arg_1
              let method_value : V = prop(group_8851, "method")
              let body : V = prop(group_8851, "body")
              if truthy(v(same(method_value, v("POST")))) {
                let batch : V = @host.checked(() => {
                  call(global_value("JSON"), "parse", [body])
                })
                @host.checked(() => call(posts, "push", [batch])) |> ignore
                if truthy(prop(batch, "plans")) {
                  @host.checked(() => {
                    call(
                      prop(saved, "plans"),
                      "push",
                      spread([
                        v(
                          call(global_value("Array"), "from", [
                            prop(batch, "plans"),
                          ]),
                        ),
                      ]).cast(),
                    )
                  })
                  |> ignore
                }
                for row in entries(prop(batch, "observations")) {
                  if truthy(
                      @host.checked(() => {
                        v(
                          !truthy(
                            call(prop(saved, "observations"), "some", [
                              v((old : V) => {
                                v(
                                  same(
                                    prop(old, "reference"),
                                    prop(row, "reference"),
                                  ),
                                )
                              }),
                            ]),
                          ),
                        )
                      }),
                    ) {
                    @host.checked(() => {
                      call(prop(saved, "observations"), "push", [row])
                    })
                    |> ignore
                  }
                }
                if truthy(drop) {
                  @host.checked(() => {
                    drop = v(false)
                    drop
                  })
                  |> ignore
                  return @host.reject(
                    make(global_value("Error"), [v("Lost reply")]),
                  )
                }
              }
              return @host.checked(() => {
                call(global_value("Response"), "json", [saved])
              })
            })
          })
          let author : V = wait(() => open_value(t, fetch_impl))
          @host.checked(() => stage_plan(author, undef())) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(posts, "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(author, "el", [v("save-attempts")]), "textContent"),
              v("Save plan to RoboBook"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                call(prop(author, "form"), "querySelector", [v("fieldset")]),
                "disabled",
              ),
              v(true),
            ])
          })
          |> ignore
          wait(() => {
            call(call(author, "el", [v("save-attempts")]), "onclick", [])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                posts,
                sequence([
                  obj([
                    ("observations", sequence([])),
                    ("plans", sequence([plan.val])),
                  ]),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(author, "field", [v("entry")]), "value"),
              v(""),
            ])
          })
          |> ignore
          let ui : V = wait(() => open_value(t, fetch_impl))
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(ui, "el", [v("planned")]), "hidden"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(call(ui, "el", [v("plan-results")]), "querySelector", [
                v("run"),
              ]),
              absent,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "ok", [
              call(
                prop(
                  call(call(ui, "el", [v("plan-results")]), "querySelector", [
                    v("caption[translate=no]"),
                  ]),
                  "textContent",
                ),
                "includes",
                [prop(plan.val, "name")],
              ),
            ])
          })
          |> ignore
          let mut cells : V = undef()
          cells = v((view : V, i : V) => {
            call(global_value("Array"), "from", [
              prop(
                lookup(prop(call(view, "el", [v("plans")]), "rows"), i),
                "cells",
              ),
              v((cell : V) => prop(cell, "textContent")),
            ])
          })
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [ui, v(2)]),
                sequence([
                  v("Missing reports"),
                  v("3 (m1, m2, m3)"),
                  v("3 (t1, t2, t3)"),
                ]),
              ],
            )
          })
          |> ignore
          fn record(id : V, stage : V, minutes : V, interventions : V) -> V {
            call(ui, "select", [combine(v("ref:"), id)]) |> ignore
            for
              key in entries(
                sequence([
                  v("source"),
                  v("reference"),
                  v("object"),
                  v("route"),
                  v("finish"),
                ]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "equal",
                [prop(call(ui, "field", [key]), "disabled"), v(true)],
              )
              |> ignore
            }
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(ui, "field", [v("reference")]), "value"),
              id,
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(ui, "field", [v("source")]), "value"),
              if truthy(call(id, "startsWith", [v("m")])) {
                v("Manual")
              } else {
                v("Physical T1")
              },
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(ui, "field", [v("route")]), "value"),
              v("A → B"),
            ])
            |> ignore
            put(call(ui, "field", [v("stage")]), "value", stage) |> ignore
            put(call(ui, "field", [v("minutes")]), "value", minutes) |> ignore
            put(call(ui, "field", [v("interventions")]), "value", interventions)
            |> ignore
            call(prop(ui, "form"), "requestSubmit", []) |> ignore
            undef()
          }
          for ref_value in entries(sequence([v("m1"), v("m2"), v("m3")])) {
            @host.checked(() => record(ref_value, v(""), v(2), v(0))) |> ignore
          }
          @host.checked(() => record(v("t1"), v(""), v(1), v(0))) |> ignore
          wait(() => call(call(ui, "el", [v("save-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [ui, v(0)]),
                sequence([v("Source"), v("Manual"), v("Physical T1")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [ui, v(1)]),
                sequence([v("Completed / scheduled"), v("3 / 3"), v("1 / 3")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [ui, v(2)]),
                sequence([v("Missing reports"), v("0"), v("2 (t2, t3)")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [ui, v(3)]),
                sequence([v("Active minutes"), v("6"), v("1")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [ui, v(4)]),
                sequence([v("Interventions"), v("0"), v("0")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [ui, v(5)]),
                sequence([v("Minutes per completion"), v("—"), v("—")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [ui, v(6)]),
                sequence([v("Failures by stage"), v("—"), v("—")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => record(v("t2"), v("carry"), v(2), v(1))) |> ignore
          @host.checked(() => record(v("t3"), v("unstarted"), v(2), v(1)))
          |> ignore
          @host.checked(() => {
            drop = v(true)
            drop
          })
          |> ignore
          wait(() => call(call(ui, "el", [v("save-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(call(ui, "el", [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("Save failed"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(call(ui, "el", [v("save-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [call(posts, "at", [v(-2.0)]), call(posts, "at", [v(-1.0)])],
            )
          })
          |> ignore
          let restored : V = wait(() => open_value(t, fetch_impl))
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [restored, v(1)]),
                sequence([v("Completed / scheduled"), v("3 / 3"), v("1 / 3")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [restored, v(2)]),
                sequence([v("Missing reports"), v("0"), v("0")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [restored, v(3)]),
                sequence([v("Active minutes"), v("6"), v("5")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [restored, v(4)]),
                sequence([v("Interventions"), v("0"), v("2")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                invoke(cells, [restored, v(5)]),
                sequence([v("Minutes per completion"), v("2"), v("5")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              lookup(invoke(cells, [restored, v(6)]), v(2)),
              make(global_value("RegExp"), [
                v("Carry × 1.*Did not start × 1"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                call(
                  call(restored, "field", [v("entry")]),
                  "querySelectorAll",
                  [v("optgroup")],
                ),
                "length",
              ),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => call(restored, "showRows", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                lookup(
                  prop(
                    lookup(
                      prop(call(restored, "el", [v("rows")]), "rows"),
                      v(0),
                    ),
                    "cells",
                  ),
                  v(4),
                ),
                "textContent",
              ),
              v("—"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                lookup(
                  prop(
                    lookup(
                      prop(call(restored, "el", [v("rows")]), "rows"),
                      v(1),
                    ),
                    "cells",
                  ),
                  v(4),
                ),
                "textContent",
              ),
              prop(plan.val, "name"),
            ])
          })
          |> ignore
          let review : V = @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "jobReview"), [
              jobs.val,
              prop(saved, "observations"),
              prop(saved, "plans"),
            ])
          })
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                prop(lookup(prop(review, "comparisons"), v(0)), "references"),
                sequence([prop(manual.val, "reference")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                lookup(
                  prop(lookup(prop(review, "plans"), v(0)), "summary"),
                  v("Physical T1"),
                ),
                "minutes_per_completion",
              ),
              v(5),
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
        "zero deliveries cannot yield a cost per completion and changed conditions cannot join a plan",
      ),
      v(() => {
        let failed : V = merge([
          obj([]),
          manual.val,
          obj([
            ("reference", v("m1")),
            ("failure_stage", v("pick")),
            ("completed", v(false)),
          ]),
        ])
        let single : V = merge([
          obj([]),
          plan.val,
          obj([
            ("attempts", sequence([lookup(prop(plan.val, "attempts"), v(0))])),
          ]),
        ])
        let result_value : V = prop(
          prop(
            lookup(
              prop(
                invoke(prop(prop(api_bindings, "dependency_4"), "jobReview"), [
                  jobs.val,
                  sequence([failed]),
                  sequence([single]),
                ]),
                "plans",
              ),
              v(0),
            ),
            "summary",
          ),
          "Manual",
        )
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          prop(result_value, "minutes_per_completion"),
          absent,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          prop(result_value, "missing"),
          v(0),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "jobReview"), [
              jobs.val,
              sequence([
                merge([obj([]), failed, obj([("finish", v("On side"))])]),
              ]),
              sequence([single]),
            ])
          }),
          make(global_value("RegExp"), [v("conflicts"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "jobReview"), [
              jobs.val,
              sequence([failed, failed]),
              sequence([single]),
            ])
          }),
          make(global_value("RegExp"), [v("conflicts"), v("")]),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        "plan errors preserve editable inputs and a lost acknowledgement recovers on a matching refresh",
      ),
      v((t : V) => {
        promise(() => {
          let mut saved : V = obj([("observations", sequence([manual.val]))])
          let ui : V = wait(() => {
            open_value(
              t,
              v(() => {
                promise(() => call(global_value("Response"), "json", [saved]))
              }),
            )
          })
          for refs in entries(sequence([v("ref-1"), v("r1,r1"), v("r1,,r2")])) {
            @host.checked(() => stage_plan(ui, refs)) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("book")]), "textContent"),
                  make(global_value("RegExp"), [v("unique plan"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("save-attempts")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
          }
          @host.checked(() => stage_plan(ui, undef())) |> ignore
          wait(() => call(call(ui, "el", [v("save-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(call(ui, "el", [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("Save failed"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            saved = merge([
              obj([]),
              saved,
              obj([
                (
                  "plans",
                  sequence([
                    merge([obj([]), plan.val, obj([("route", v("A → C"))])]),
                  ]),
                ),
              ]),
            ])
            saved
          })
          |> ignore
          wait(() => call(call(ui, "el", [v("load-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(call(ui, "el", [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("already in use"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(ui, "field", [v("route")]), "value"),
              v("A → B"),
            ])
          })
          |> ignore
          @host.checked(() => put(saved, "plans", sequence([plan.val])))
          |> ignore
          wait(() => call(call(ui, "el", [v("load-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(ui, "el", [v("undo")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(ui, "el", [v("save-attempts")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => stage_plan(ui, undef())) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(ui, "field", [v("plan")]), "value"),
              prop(plan.val, "name"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(call(ui, "el", [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("unique plan"), v("")]),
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
        "Operate restores only confirmed counts, opens the exact plan, and never submits a draft",
      ),
      v((t : V) => {
        promise(() => {
          let saved : V = @host.checked(() => {
            obj([
              (
                "plans",
                sequence([
                  plan.val,
                  merge([
                    obj([]),
                    plan.val,
                    obj([
                      ("name", v("Other")),
                      (
                        "attempts",
                        sequence([
                          obj([
                            ("source", v("Manual")),
                            ("reference", v("another")),
                          ]),
                        ]),
                      ),
                    ]),
                  ]),
                ]),
              ),
              (
                "observations",
                call(
                  call(prop(plan.val, "attempts"), "slice", [v(0), v(4)]),
                  "map",
                  [
                    v((a : V) => {
                      merge([obj([]), manual.val, obj([]), a, obj([])])
                    }),
                  ],
                ),
              ),
            ])
          })
          let calls : V = sequence([])
          let group_15211 : V = @host.checked(() => {
            return_to_plan(
              t,
              v((_url : V, arg_1 : V) => {
                promise(() => {
                  let group_15298 : V = arg_1
                  let method_value : V = prop(group_15298, "method")
                  let body : V = prop(group_15298, "body")
                  @host.checked(() => call(calls, "push", [method_value]))
                  |> ignore
                  if truthy(v(same(method_value, v("POST")))) {
                    @host.checked(() => {
                      call(
                        prop(saved, "observations"),
                        "push",
                        spread([
                          v(
                            call(global_value("Array"), "from", [
                              prop(
                                call(global_value("JSON"), "parse", [body]),
                                "observations",
                              ),
                            ]),
                          ),
                        ]).cast(),
                      )
                    })
                    |> ignore
                  }
                  return @host.checked(() => {
                    call(global_value("Response"), "json", [saved])
                  })
                })
              }),
            )
          })
          let window : V = prop(group_15211, "window")
          let app : V = prop(group_15211, "app")
          let panels : V = prop(group_15211, "panels")
          let remembered : V = prop(group_15211, "remembered")
          let changes : V = prop(group_15211, "changes")
          let mount : V = prop(group_15211, "mount")
          let el : V = prop(group_15211, "el")
          call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
            wait(() => call(panels, "restore", [v("")])),
            absent,
          ])
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [calls, sequence([])],
            )
          })
          |> ignore
          let summary : V = wait(() => {
            call(panels, "restore", [prop(plan.val, "name")])
          })
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                summary,
                obj([
                  ("name", prop(plan.val, "name")),
                  ("status", v("ready")),
                  ("scheduled", v(6)),
                  ("recorded", v(4)),
                  ("missing", v(2)),
                  ("complete", v(false)),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [remembered, sequence([])],
            )
          })
          |> ignore
          @host.checked(() => call(panels, "openPlan", [prop(plan.val, "name")]))
          |> ignore
          @host.checked(() => invoke(mount, [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("job")]), "open"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(invoke(el, [v("job")]), "querySelector", [v("summary")]),
              prop(prop(window, "document"), "activeElement"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("active-plan")]), "value"),
              prop(plan.val, "name"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("missing-count")]), "textContent"),
              v("2"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                call(
                  sequence(
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          call(
                            invoke(el, [v("missing-refs")]),
                            "querySelectorAll",
                            [v("button")],
                          ),
                        ]),
                      ),
                    ]).cast(),
                  ),
                  "map",
                  [v((b : V) => prop(prop(b, "dataset"), "chooseRef"))],
                ),
                sequence([v("t2"), v("t3")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => call(invoke(el, [v("choose-ref")]), "click", []))
          |> ignore
          let field : V = v((name : V) => {
            call(app, "querySelector", [
              combine(combine(v("[name="), name), v("]")),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(field, [v("entry")]), "value"),
              v("ref:t2"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              invoke(field, [v("stage")]),
              prop(prop(window, "document"), "activeElement"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(remembered, "at", [v(-1.0)]),
              prop(plan.val, "name"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(panels, "hasDraft", []),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(invoke(field, [v("minutes")]), "value", v("1.5"))
          })
          |> ignore
          @host.checked(() => {
            call(invoke(field, [v("minutes")]), "dispatchEvent", [
              make(prop(window, "Event"), [
                v("input"),
                obj([("bubbles", v(true))]),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(panels, "hasDraft", []),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => invoke(mount, [])) |> ignore
          @host.checked(() => call(panels, "openPlan", [prop(plan.val, "name")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(field, [v("entry")]), "value"),
              v("ref:t2"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(field, [v("minutes")]), "value"),
              v("1.5"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              call(app, "querySelector", [v("[data-choose-ref=\"t3\"]")]),
              "click",
              [],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              call(prop(window, "document"), "querySelector", [v("[data-keep]")]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(field, [v("entry")]), "value"),
              v("ref:t2"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(field, [v("minutes")]), "value"),
              v("1.5"),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(invoke(field, [v("interventions")]), "value", v("0"))
          })
          |> ignore
          @host.checked(() => {
            call(call(app, "querySelector", [v("form")]), "requestSubmit", [])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(panels, "hasDraft", []),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(changes, "at", [v(-1.0)]), "missing"),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("missing-count")]), "textContent"),
              v("2"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [calls, sequence([v("GET")])],
            )
          })
          |> ignore
          wait(() => call(invoke(el, [v("save-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(changes, "at", [v(-1.0)]), "missing"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(panels, "hasDraft", []),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(saved, "observations"), "push", [
              merge([
                obj([]),
                manual.val,
                obj([]),
                call(prop(plan.val, "attempts"), "at", [v(-1.0)]),
                obj([]),
              ]),
            ])
          })
          |> ignore
          wait(() => call(invoke(el, [v("load-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(changes, "at", [v(-1.0)]), "complete"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("plan-results")]), "open"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("complete")]), "hidden"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [calls, sequence([v("GET"), v("POST"), v("GET")])],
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
        "a missing plan cannot open another plan and old responses cannot repopulate a switched book",
      ),
      v((t : V) => {
        promise(() => {
          let mut respond : V = undef()
          let delayed : V = @host.checked(() => {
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
          })
          let replies : V = @host.checked(() => {
            sequence([
              delayed,
              call(global_value("Response"), "json", [
                obj([
                  ("plans", sequence([plan.val])),
                  ("observations", sequence([])),
                ]),
              ]),
              make(global_value("Response"), [v(""), obj([("status", v(503))])]),
            ])
          })
          let group_17907 : V = @host.checked(() => {
            return_to_plan(
              t,
              v((_url : V, arg_1 : V) => {
                let group_17975 : V = arg_1
                let method_value : V = prop(group_17975, "method")
                call(
                  prop(prop(api_bindings, "dependency_2"), "default"),
                  "equal",
                  [method_value, v("GET")],
                )
                |> ignore
                return call(replies, "shift", [])
              }),
            )
          })
          let panels : V = prop(group_17907, "panels")
          let remembered : V = prop(group_17907, "remembered")
          let changes : V = prop(group_17907, "changes")
          let mount : V = prop(group_17907, "mount")
          let el : V = prop(group_17907, "el")
          let old : V = @host.checked(() => {
            call(panels, "restore", [prop(plan.val, "name")])
          })
          @host.checked(() => call(panels, "reset", [])) |> ignore
          call(
            prop(prop(api_bindings, "dependency_2"), "default"),
            "deepEqual",
            [
              wait(() => call(panels, "restore", [v("missing")])),
              obj([("name", v("missing")), ("status", v("missing"))]),
            ],
          )
          |> ignore
          @host.checked(() => call(panels, "openPlan", [v("missing")]))
          |> ignore
          @host.checked(() => invoke(mount, [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("coverage")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("active-plan")]), "value"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("unavailable")]), "hidden"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(respond, [
              call(global_value("Response"), "json", [
                obj([
                  ("plans", sequence([plan.val])),
                  ("observations", sequence([])),
                ]),
              ]),
            ])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
            wait(() => old),
            absent,
          ])
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(changes, "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [remembered, sequence([])],
            )
          })
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_2"), "default"),
            "deepEqual",
            [
              wait(() => call(panels, "restore", [v("missing")])),
              obj([("name", v("missing")), ("status", v("error"))]),
            ],
          )
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("book")]), "textContent"),
              make(global_value("RegExp"), [v("Unable to load"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("unavailable")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [replies, sequence([])],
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
        "the plan picker keeps an unfinished report on cancel and opens the chosen results on confirmation",
      ),
      v((t : V) => {
        promise(() => {
          let previous : V = merge([
            obj([]),
            plan.val,
            obj([
              ("name", v("Prior shift")),
              (
                "attempts",
                sequence([
                  obj([("source", v("Manual")), ("reference", v("prior-1"))]),
                ]),
              ),
            ]),
          ])
          let calls : V = sequence([])
          let group_19027 : V = @host.checked(() => {
            return_to_plan(
              t,
              v((_url : V, arg_1 : V) => {
                let group_19108 : V = arg_1
                let method_value : V = prop(group_19108, "method")
                call(calls, "push", [method_value]) |> ignore
                return call(global_value("Response"), "json", [
                  obj([
                    ("plans", sequence([previous, plan.val])),
                    (
                      "observations",
                      sequence([
                        merge([
                          obj([]),
                          manual.val,
                          obj([("reference", v("prior-1"))]),
                        ]),
                      ]),
                    ),
                  ]),
                ])
              }),
            )
          })
          let window : V = prop(group_19027, "window")
          let app : V = prop(group_19027, "app")
          let panels : V = prop(group_19027, "panels")
          let remembered : V = prop(group_19027, "remembered")
          let changes : V = prop(group_19027, "changes")
          let mount : V = prop(group_19027, "mount")
          let el : V = prop(group_19027, "el")
          wait(() => call(panels, "restore", [prop(plan.val, "name")]))
          |> ignore
          @host.checked(() => invoke(mount, [])) |> ignore
          @host.checked(() => call(panels, "openPlan", [prop(plan.val, "name")]))
          |> ignore
          let picker : V = @host.checked(() => invoke(el, [v("active-plan")]))
          let choose : V = v((name : V) => {
            put(picker, "value", name) |> ignore
            call(picker, "dispatchEvent", [
              make(prop(window, "Event"), [
                v("change"),
                obj([("bubbles", v(true))]),
              ]),
            ])
            |> ignore
            undef()
          })
          let more : V = @host.checked(() => {
            call(invoke(el, [v("missing-refs")]), "querySelector", [
              v("details"),
            ])
          })
          @host.checked(() => {
            call(call(more, "querySelector", [v("summary")]), "click", [])
          })
          |> ignore
          @host.checked(() => {
            call(
              call(more, "querySelector", [v("[data-choose-ref=\"t3\"]")]),
              "click",
              [],
            )
          })
          |> ignore
          let form : V = @host.checked(() => {
            call(app, "querySelector", [v("form")])
          })
          let minutes : V = @host.checked(() => {
            call(prop(form, "elements"), "namedItem", [v("minutes")])
          })
          @host.checked(() => put(minutes, "value", v("1.75"))) |> ignore
          @host.checked(() => {
            call(minutes, "dispatchEvent", [
              make(prop(window, "Event"), [
                v("input"),
                obj([("bubbles", v(true))]),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => invoke(choose, [prop(previous, "name")]))
          |> ignore
          @host.checked(() => {
            call(
              call(prop(window, "document"), "querySelector", [v("[data-keep]")]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(picker, "value"),
              prop(plan.val, "name"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                call(prop(form, "elements"), "namedItem", [v("reference")]),
                "value",
              ),
              v("t3"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(minutes, "value"),
              v("1.75"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(remembered, "at", [v(-1.0)]),
              prop(plan.val, "name"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(changes, "at", [v(-1.0)]), "missing"),
              v(6),
            ])
          })
          |> ignore
          @host.checked(() => invoke(choose, [prop(previous, "name")]))
          |> ignore
          @host.checked(() => {
            call(
              call(prop(window, "document"), "querySelector", [
                v("[data-discard]"),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(remembered, "at", [v(-1.0)]),
              prop(previous, "name"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(changes, "at", [v(-1.0)]), "complete"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("saved-count")]), "textContent"),
              v("1 / 1"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("plan-results")]), "open"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(panels, "hasDraft", []),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(minutes, "value"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => invoke(choose, [prop(plan.val, "name")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("plan-results")]), "open"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("missing-count")]), "textContent"),
              v("6"),
            ])
          })
          |> ignore
          let entry : V = @host.checked(() => {
            call(prop(form, "elements"), "namedItem", [v("entry")])
          })
          @host.checked(() => put(entry, "value", v(""))) |> ignore
          @host.checked(() => {
            call(entry, "dispatchEvent", [
              make(prop(window, "Event"), [
                v("change"),
                obj([("bubbles", v(true))]),
              ]),
            ])
          })
          |> ignore
          let reference : V = @host.checked(() => {
            call(prop(form, "elements"), "namedItem", [v("reference")])
          })
          @host.checked(() => put(reference, "value", v("manual-next")))
          |> ignore
          @host.checked(() => {
            call(reference, "dispatchEvent", [
              make(prop(window, "Event"), [
                v("input"),
                obj([("bubbles", v(true))]),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => invoke(choose, [prop(previous, "name")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(prop(window, "document"), "querySelector", [
                v("[data-discard-dialog]"),
              ]),
              absent,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("plan-results")]), "open"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(reference, "value"),
              v("manual-next"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              call(panels, "hasDraft", []),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [calls, sequence([v("GET")])],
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
        "a staged non-start survives remount, can be undone, and closes reporting only after explicit save",
      ),
      v((t : V) => {
        promise(() => {
          let solo : V = merge([
            obj([]),
            plan.val,
            obj([
              (
                "attempts",
                sequence([
                  obj([
                    ("source", v("Simpler platform")),
                    ("reference", v("cart-1")),
                  ]),
                ]),
              ),
            ]),
          ])
          let saved : V = obj([
            ("plans", sequence([solo])),
            ("observations", sequence([])),
          ])
          let calls : V = sequence([])
          let group_21687 : V = @host.checked(() => {
            return_to_plan(
              t,
              v((_url : V, arg_1 : V) => {
                let group_21748 : V = arg_1
                let method_value : V = prop(group_21748, "method")
                let body : V = prop(group_21748, "body")
                call(calls, "push", [method_value]) |> ignore
                if truthy(v(same(method_value, v("POST")))) {
                  call(
                    prop(saved, "observations"),
                    "push",
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          prop(
                            call(global_value("JSON"), "parse", [body]),
                            "observations",
                          ),
                        ]),
                      ),
                    ]).cast(),
                  )
                  |> ignore
                }
                return call(global_value("Response"), "json", [saved])
              }),
            )
          })
          let app : V = prop(group_21687, "app")
          let panels : V = prop(group_21687, "panels")
          let changes : V = prop(group_21687, "changes")
          let mount : V = prop(group_21687, "mount")
          let el : V = prop(group_21687, "el")
          wait(() => call(panels, "restore", [prop(solo, "name")])) |> ignore
          @host.checked(() => invoke(mount, [])) |> ignore
          @host.checked(() => call(panels, "openPlan", [prop(solo, "name")]))
          |> ignore
          fn stage() -> V {
            call(invoke(el, [v("choose-ref")]), "click", []) |> ignore
            let form : V = call(app, "querySelector", [v("form")])
            put(
              call(prop(form, "elements"), "namedItem", [v("stage")]),
              "value",
              v("unstarted"),
            )
            |> ignore
            put(
              call(prop(form, "elements"), "namedItem", [v("minutes")]),
              "value",
              v("0"),
            )
            |> ignore
            put(
              call(prop(form, "elements"), "namedItem", [v("interventions")]),
              "value",
              v("0"),
            )
            |> ignore
            call(form, "requestSubmit", []) |> ignore
            undef()
          }
          @host.checked(() => stage()) |> ignore
          @host.checked(() => invoke(mount, [])) |> ignore
          @host.checked(() => call(panels, "openPlan", [prop(solo, "name")]))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "match", [
              prop(invoke(el, [v("missing-refs")]), "textContent"),
              make(global_value("RegExp"), [v("Unsaved"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("saved-count")]), "textContent"),
              v("0 / 1"),
            ])
          })
          |> ignore
          @host.checked(() => call(invoke(el, [v("undo")]), "click", []))
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(prop(invoke(el, [v("choose-ref")]), "dataset"), "chooseRef"),
              v("cart-1"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("save-attempts")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => stage()) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(changes, "at", [v(-1.0)]), "complete"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [calls, sequence([v("GET")])],
            )
          })
          |> ignore
          wait(() => call(invoke(el, [v("save-attempts")]), "onclick", []))
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [calls, sequence([v("GET"), v("POST")])],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(call(changes, "at", [v(-1.0)]), "complete"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(invoke(el, [v("saved-count")]), "textContent"),
              v("1 / 1"),
            ])
          })
          |> ignore
          let cells : V = @host.checked(() => {
            call(global_value("Array"), "from", [
              prop(invoke(el, [v("plans")]), "rows"),
              v((row : V) => {
                call(
                  prop(lookup(prop(row, "cells"), v(1)), "textContent"),
                  "trim",
                  [],
                )
              }),
            ])
          })
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_2"), "default"),
              "deepEqual",
              [
                cells,
                sequence([
                  v("Simpler platform"),
                  v("0 / 1"),
                  v("0"),
                  v("0"),
                  v("0"),
                  v("—"),
                  v("Did not start × 1"),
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
    obj([])
  })
}
