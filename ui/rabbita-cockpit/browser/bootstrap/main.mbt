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
  spread,
  fallback,
  then_value,
  optional_method,
  wait,
  promise,
  scalar,
}

///|
let api_bindings : V = obj([])

///|
let app : Ref[V] = Ref(undef())

///|
fn start_cockpit() -> V {
  promise(() => {
    let host_url : V = prop(global_value("globalThis"), "__MOONROBO_HOST_URL")
    let parking : V = @host.checked(() => {
      call(global_value("document"), "getElementById", [
        v("learning-workspace-parking"),
      ])
    })
    let group_2587 : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_13"), "installRobotContext"), [
        obj([("hostUrl", host_url)]),
      ])
    })
    let ready : V = prop(group_2587, "ready")
    let load_registry : V = prop(group_2587, "loadRegistry")
    wait(() => ready) |> ignore
    wait(() => invoke(prop(api_bindings, "load_0"), [])) |> ignore
    let memory : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_12"), "workMemory"), [
        app.val,
        v((view : V) => {
          invoke(prop(prop(api_bindings, "dependency_11"), "validateG1View"), [
            view, host_url,
          ])
        }),
      ])
    })
    let panels : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "reviewPanels"), [
        app.val,
        host_url,
        global_value("fetch"),
        prop(memory, "hooks"),
      ])
    })
    let load_e1 = prop(api_bindings, "loadRehearsal")
    let sync_rehearsal = e1_disclosure(
      app.val,
      load_e1,
      "#e1-rehearsal",
      "mountRehearsal",
      "Loading the E1 recording…",
      "E1 replay unavailable. Close and reopen to retry.",
    )
    let sync_observation = e1_disclosure(
      app.val,
      load_e1,
      "#e1-observation",
      "mountObservation",
      "Loading D455 and measured pose…",
      "E1 observation unavailable. Close and reopen to retry.",
    )
    let sync_evidence : V = v(() => {
      sync_rehearsal()
      sync_observation()
      call(memory, "sync", [panels]) |> ignore
      call(panels, "attach", [
        v("#console-checks"),
        v((slot : V) => {
          invoke(
            prop(prop(api_bindings, "dependency_1"), "mountConsoleChecks"),
            [
              obj([
                ("app", app.val),
                ("hostUrl", host_url),
                ("frames", prop(prop(api_bindings, "dependency_4"), "default")),
                ("slot", slot),
              ]),
            ],
          )
        }),
      ])
      |> ignore
      call(panels, "attach", [v("#evidence-review"), prop(panels, "mount")])
      |> ignore
      undef()
    })
    @host.checked(() => {
      call(make(global_value("MutationObserver"), [sync_evidence]), "observe", [
        app.val,
        obj([
          ("childList", v(true)),
          ("subtree", v(true)),
          (
            "attributeFilter",
            sequence([
              v("data-book"),
              v("data-robot-id"),
              v("data-robot-context"),
              v("data-snapshot-state"),
            ]),
          ),
        ]),
      ])
    })
    |> ignore
    @host.checked(() => invoke(sync_evidence, [])) |> ignore
    @host.checked(() => {
      invoke(
        prop(prop(api_bindings, "dependency_11"), "mountLearningWorkspace"),
        [obj([("app", app.val), ("parking", parking), ("hostUrl", host_url)])],
      )
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_14"), "mountRecordedRobot"), [
        obj([
          ("app", app.val),
          ("parking", parking),
          ("loadRegistry", load_registry),
          ("hostUrl", host_url),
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
  invoke(prop(prop(api_bindings, "dependency_10"), "mountTelemetryReview"), [
    obj([
      (
        "root",
        call(global_value("document"), "getElementById", [
          v("telemetry-review-panel"),
        ]),
      ),
      (
        "dialog",
        call(global_value("document"), "getElementById", [
          v("telemetry-review-dialog"),
        ]),
      ),
      (
        "launcher",
        call(global_value("document"), "getElementById", [
          v("telemetry-review-open"),
        ]),
      ),
    ]),
  ])
  |> ignore
  put(
    global_value("globalThis"),
    "__MOONROBO_PUBLIC_BASE",
    prop(prop(prop(api_bindings, "meta"), "env"), "BASE_URL"),
  )
  |> ignore
  put(
    global_value("globalThis"),
    "__MOONROBO_HOST_URL",
    fallback(
      fallback(
        fallback(
          prop(
            prop(prop(api_bindings, "meta"), "env"),
            "VITE_MOONROBO_HOST_URL",
          ),
          () => prop(global_value("globalThis"), "__MOONROBO_HOST_URL"),
        ),
        () => {
          then_value(
            opt(prop(global_value("globalThis"), "location"), "origin"),
            () => {
              v(
                string(
                  prop(prop(global_value("globalThis"), "location"), "origin"),
                ) +
                string(
                  call(
                    prop(prop(prop(api_bindings, "meta"), "env"), "BASE_URL"),
                    "replace",
                    [make(global_value("RegExp"), [v("\\/$"), v("")]), v("")],
                  ),
                ),
              )
            },
          )
        },
      ),
      () => v("http://127.0.0.1:5290"),
    ),
  )
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_8"), "mountDigitalTrials"), [
    obj([
      (
        "root",
        call(global_value("document"), "getElementById", [
          v("digital-trials-panel"),
        ]),
      ),
      (
        "dialog",
        call(global_value("document"), "getElementById", [
          v("digital-trials-dialog"),
        ]),
      ),
      (
        "launcher",
        call(global_value("document"), "getElementById", [
          v("digital-trials-open"),
        ]),
      ),
      ("hostUrl", prop(global_value("globalThis"), "__MOONROBO_HOST_URL")),
    ]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_9"), "mountDesignWorkbench"), [
    obj([
      (
        "root",
        call(global_value("document"), "getElementById", [
          v("design-workbench-panel"),
        ]),
      ),
      (
        "dialog",
        call(global_value("document"), "getElementById", [
          v("design-workbench-dialog"),
        ]),
      ),
      (
        "launcher",
        call(global_value("document"), "getElementById", [
          v("design-workbench-open"),
        ]),
      ),
      ("hostUrl", prop(global_value("globalThis"), "__MOONROBO_HOST_URL")),
    ]),
  ])
  |> ignore
  app.val = call(global_value("document"), "getElementById", [v("app")])
  invoke(prop(prop(api_bindings, "dependency_3"), "installInspectionFocus"), [
    app.val,
  ])
  |> ignore
  call(app.val, "addEventListener", [
    v("click"),
    v((event : V) => {
      if truthy(
          optional_method(prop(event, "target"), "closest", [
            v(".camera-viewer-links a[target=\"_blank\"]"),
          ]),
        ) {
        call(event, "stopPropagation", []) |> ignore
      }
      undef()
    }),
    v(true),
  ])
  |> ignore
  ({
    call(start_cockpit(), "catch", [
      v((error_value : V) => {
        call(global_value("console"), "error", [
          v("MoonRobo cockpit startup failed"),
          error_value,
        ])
        |> ignore
        if truthy(call(app.val, "querySelector", [v(".app-shell")])) {
          return undef()
        }
        call(app.val, "replaceChildren", [
          call(
            prop(
              call(global_value("document"), "getElementById", [
                v("cockpit-start-error"),
              ]),
              "content",
            ),
            "cloneNode",
            [v(true)],
          ),
        ])
        |> ignore
        call(
          call(app.val, "querySelector", [v("button")]),
          "addEventListener",
          [v("click"), v(() => call(global_value("location"), "reload", []))],
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
    undef()
  })
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_6"), "installToolTabs"), [
    global_value("document"),
  ])
  |> ignore
  call(global_value("window"), "addEventListener", [
    v("message"),
    v((event : V) => {
      let simulator : V = call(global_value("document"), "getElementById", [
        v("robot-console-simulator"),
      ])
      if truthy(
          fallback(
            fallback(v(!truthy(simulator)), () => {
              v(
                !same(
                  prop(event, "origin"),
                  prop(global_value("location"), "origin"),
                ),
              )
            }),
            () => {
              v(!same(prop(event, "source"), prop(simulator, "contentWindow")))
            },
          ),
        ) {
        return undef()
      }
      let group_3933 : V = fallback(prop(event, "data"), () => obj([]))
      let type_value : V = prop(group_3933, "type")
      let height : V = prop(group_3933, "height")
      let target : V = prop(group_3933, "target")
      if truthy(
          then_value(v(same(type_value, v("moonrobo:console-target"))), () => {
            call(sequence([v("vectie-t1"), v("noetix-e1")]), "includes", [
              target,
            ])
          }),
        ) {
        let label : V = call(global_value("document"), "getElementById", [
          v("simulation-target"),
        ])
        if truthy(label) {
          put(
            label,
            "textContent",
            if truthy(v(same(target, v("vectie-t1")))) {
              v("Vectie T1")
            } else {
              v("Noetix E1")
            },
          )
          |> ignore
        }
      }
      if truthy(
          then_value(
            then_value(
              then_value(v(same(type_value, v("moonrobo:console-resize"))), () => {
                call(global_value("Number"), "isFinite", [height])
              }),
              () => v(number(height) >= 1.0),
            ),
            () => v(number(height) <= 5000.0),
          ),
        ) {
        put(
          prop(simulator, "style"),
          "height",
          v(string(call(global_value("Math"), "ceil", [height])) + "px"),
        )
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(global_value("document"), "addEventListener", [
    v("keydown"),
    v((event : V) => {
      let tab : V = optional_method(prop(event, "target"), "closest", [
        v(".workspace-tab"),
      ])
      if truthy(
          fallback(v(!truthy(tab)), () => {
            v(
              !truthy(
                call(
                  sequence([
                    v("ArrowLeft"),
                    v("ArrowRight"),
                    v("Home"),
                    v("End"),
                  ]),
                  "includes",
                  [prop(event, "key")],
                ),
              ),
            )
          }),
        ) {
        return undef()
      }
      let tabs : V = sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              call(
                call(tab, "closest", [v("[role=\"tablist\"]")]),
                "querySelectorAll",
                [v("[role=\"tab\"]")],
              ),
            ]),
          ),
        ]).cast(),
      )
      let index : V = call(tabs, "indexOf", [tab])
      let next : V = if truthy(v(same(prop(event, "key"), v("Home")))) {
        v(0)
      } else if truthy(v(same(prop(event, "key"), v("End")))) {
        v(scalar(tabs, "length") - 1.0)
      } else {
        v(
          number(
            combine(
              combine(
                index,
                if truthy(v(same(prop(event, "key"), v("ArrowRight")))) {
                  v(1)
                } else {
                  v(-1.0)
                },
              ),
              prop(tabs, "length"),
            ),
          ).mod(scalar(tabs, "length")),
        )
      }
      call(event, "preventDefault", []) |> ignore
      let destination : V = lookup(tabs, next)
      call(destination, "focus", []) |> ignore
      call(destination, "click", []) |> ignore
      if truthy(
          then_value(v(!truthy(prop(destination, "isConnected"))), () => {
            prop(destination, "id")
          }),
        ) {
        optional_method(
          call(global_value("document"), "getElementById", [
            prop(destination, "id"),
          ]),
          "focus",
          [],
        )
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(global_value("document"), "addEventListener", [
    v("click"),
    v((event : V) => {
      let trigger : V = optional_method(prop(event, "target"), "closest", [
        v("[data-open-workspace-tool]"),
      ])
      if truthy(v(!truthy(trigger))) {
        return undef()
      }
      let tool : V = prop(prop(trigger, "dataset"), "openWorkspaceTool")
      if truthy(
          v(
            !truthy(
              call(
                sequence([
                  v("design-workbench"),
                  v("digital-trials"),
                  v("telemetry-review"),
                ]),
                "includes",
                [tool],
              ),
            ),
          ),
        ) {
        return undef()
      }
      let dialog : V = call(global_value("document"), "getElementById", [
        v(string(tool) + "-dialog"),
      ])
      if truthy(fallback(v(!truthy(dialog)), () => prop(dialog, "open"))) {
        return undef()
      }
      call(dialog, "addEventListener", [
        v("close"),
        v(() => {
          let launcher : V = if truthy(prop(trigger, "isConnected")) {
            trigger
          } else {
            call(app.val, "querySelector", [
              v("[data-open-workspace-tool=\"" + string(tool) + "\"]"),
            ])
          }
          optional_method(launcher, "focus", []) |> ignore
          undef()
        }),
        obj([("once", v(true))]),
      ])
      |> ignore
      optional_method(
        call(global_value("document"), "getElementById", [
          v(string(tool) + "-open"),
        ]),
        "click",
        [],
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
