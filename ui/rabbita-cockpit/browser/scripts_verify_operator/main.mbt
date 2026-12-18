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
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  then_value,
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
let chromium : Ref[V] = Ref(undef())

///|
let host : Ref[V] = Ref(undef())

///|
let browser : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    chromium.val = prop(
      invoke(
        invoke(prop(prop(api_bindings, "dependency_1"), "createRequire"), [
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        [v("playwright")],
      ),
      "chromium",
    )
    host.val = make(global_value("URL"), [
      lookup(prop(global_value("process"), "argv"), v(2)),
    ])
    call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
      prop(host.val, "hostname"),
      v("127.0.0.1"),
    ])
    |> ignore
    call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
      prop(host.val, "protocol"),
      v("http:"),
    ])
    |> ignore
    browser.val = wait(() => {
      call(chromium.val, "launch", [
        obj([
          (
            "executablePath",
            prop(prop(global_value("process"), "env"), "CHROME_BIN"),
          ),
          ("headless", v(true)),
        ]),
      ])
    })
    let attempted = wrap_async(() => {
      let page : V = wait(() => {
        call(browser.val, "newPage", [
          obj([
            ("viewport", obj([("width", v(1360)), ("height", v(890))])),
            ("serviceWorkers", v("block")),
          ]),
        ])
      })
      let probe_file = invoke(
        prop(prop(api_bindings, "dependency_2"), "fileURLToPath"),
        [
          make(global_value("URL"), [
            v("./operator-probes.generated.js"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
        ],
      )
      ignore(
        wait(() => call(page, "addInitScript", [obj([("path", probe_file)])])),
      )
      call(page, "setDefaultTimeout", [v(20000)]) |> ignore
      let writes : V = sequence([])
      let errors : V = sequence([])
      let external : V = sequence([])
      let mut scenario : V = v("long-name")
      let long_name : V = v(
        "Noetix E1 Lab 01 · North entrance calibration table 2026 / 左侧试验台",
      )
      let conditions : V = obj([
        ("object", v("Cup")),
        ("route", v("A → B")),
        ("finish", v("Upright")),
      ])
      let attempts : V = call(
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
      )
      let plan : V = merge([
        obj([("name", v("Cup <run>"))]),
        conditions,
        obj([("attempts", attempts)]),
      ])
      let mut saved : V = v(4)
      call(page, "on", [
        v("pageerror"),
        v((error_value : V) => {
          call(errors, "push", [invoke(global_value("String"), [error_value])])
        }),
      ])
      |> ignore
      ({
        let pending_item = call(page, "route", [
          v("**/*"),
          v((route : V) => {
            promise(() => {
              let request : V = @host.checked(() => call(route, "request", []))
              let url : V = @host.checked(() => {
                make(global_value("URL"), [call(request, "url", [])])
              })
              if truthy(
                  @host.checked(() => {
                    v(
                      !truthy(
                        call(sequence([v("GET"), v("HEAD")]), "includes", [
                          call(request, "method", []),
                        ]),
                      ),
                    )
                  }),
                ) {
                @host.checked(() => {
                  call(writes, "push", [prop(url, "pathname")])
                })
                |> ignore
                return @host.checked(() => call(route, "abort", []))
              }
              if truthy(
                  @host.checked(() => {
                    call(sequence([v("data:"), v("blob:")]), "includes", [
                      prop(url, "protocol"),
                    ])
                  }),
                ) {
                return @host.checked(() => call(route, "continue", []))
              }
              if truthy(v(!same(prop(url, "origin"), prop(host.val, "origin")))) {
                @host.checked(() => {
                  call(external, "push", [prop(url, "origin")])
                })
                |> ignore
                return @host.checked(() => call(route, "abort", []))
              }
              if truthy(
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/moonrobo/job-observations"),
                    ),
                  ),
                ) {
                return @host.checked(() => {
                  call(route, "fulfill", [
                    obj([
                      (
                        "json",
                        obj([
                          (
                            "plans",
                            if truthy(saved) {
                              sequence([plan])
                            } else {
                              sequence([])
                            },
                          ),
                          (
                            "observations",
                            call(
                              call(attempts, "slice", [v(0), saved]),
                              "map",
                              [
                                v((item : V) => {
                                  merge([
                                    obj([]),
                                    conditions,
                                    obj([]),
                                    item,
                                    obj([
                                      ("failure_stage", v("")),
                                      ("completed", v(true)),
                                      ("minutes", v(2.5)),
                                      ("interventions", v(0)),
                                    ]),
                                  ])
                                }),
                              ],
                            ),
                          ),
                        ]),
                      ),
                    ]),
                  ])
                })
              }
              if truthy(
                  then_value(v(same(scenario, v("scale"))), () => {
                    v(
                      same(prop(url, "pathname"), v("/api/moonrobo/executions")),
                    )
                  }),
                ) {
                let executions : V = @host.checked(() => {
                  call(global_value("Array"), "from", [
                    obj([("length", v(1000))]),
                    v((__value : V, index : V) => {
                      obj([
                        ("status", v("verified")),
                        ("verified", v(true)),
                        ("unresolved", v(false)),
                        (
                          "snapshot",
                          obj([
                            ("task_id", v("same-task")),
                            ("snapshot_id", combine(v("snapshot-"), index)),
                            ("receipt_id", combine(v("receipt-"), index)),
                            (
                              "captured_at_ms",
                              invoke(global_value("String"), [
                                combine(index, v(1)),
                              ]),
                            ),
                          ]),
                        ),
                      ])
                    }),
                  ])
                })
                return @host.checked(() => {
                  call(route, "fulfill", [
                    obj([
                      (
                        "json",
                        obj([
                          ("execution_count", v(1000)),
                          ("verified_count", v(1000)),
                          ("latest_snapshot_id", v("snapshot-999")),
                          ("latest", call(executions, "at", [v(-1.0)])),
                          ("executions", executions),
                        ]),
                      ),
                    ]),
                  ])
                })
              }
              if truthy(
                  v(same(prop(url, "pathname"), v("/api/cockpit/snapshot"))),
                ) {
                if truthy(v(same(scenario, v("long-name")))) {
                  let snapshot : V = {
                    let pending_item = call(
                      wait(() => call(route, "fetch", [])),
                      "json",
                      [],
                    )
                    wait(() => pending_item)
                  }
                  @host.checked(() => {
                    put(prop(snapshot, "robot"), "label", long_name)
                  })
                  |> ignore
                  return @host.checked(() => {
                    call(route, "fulfill", [obj([("json", snapshot)])])
                  })
                }
                if truthy(v(same(scenario, v("missing")))) {
                  return @host.checked(() => {
                    call(route, "fulfill", [
                      obj([
                        ("status", v(503)),
                        ("json", obj([("message", v("unavailable"))])),
                      ]),
                    ])
                  })
                }
                if truthy(v(same(scenario, v("stale")))) {
                  let snapshot : V = {
                    let pending_item = call(
                      wait(() => call(route, "fetch", [])),
                      "json",
                      [],
                    )
                    wait(() => pending_item)
                  }
                  @host.checked(() => {
                    put(prop(snapshot, "sidecar"), "command_available", v(true))
                  })
                  |> ignore
                  @host.checked(() => {
                    put(snapshot, "telemetry_source", v("Live"))
                  })
                  |> ignore
                  @host.checked(() => {
                    put(
                      prop(snapshot, "telemetry"),
                      "frame_id",
                      v("stale-fixture"),
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    put(prop(snapshot, "bridge"), "telemetry_stale", v(true))
                  })
                  |> ignore
                  return @host.checked(() => {
                    call(route, "fulfill", [obj([("json", snapshot)])])
                  })
                }
              }
              if truthy(
                  @host.checked(() => {
                    then_value(
                      call(
                        sequence([v("uncertain"), v("undated"), v("shared-id")]),
                        "includes",
                        [scenario],
                      ),
                      () => {
                        v(
                          same(
                            prop(url, "pathname"),
                            v("/api/moonrobo/executions"),
                          ),
                        )
                      },
                    )
                  }),
                ) {
                let closed : V = obj([
                  ("status", v("verified")),
                  ("unresolved", v(false)),
                  ("verified", v(true)),
                  (
                    "snapshot",
                    obj([
                      ("task_id", v("example-attempt")),
                      ("snapshot_id", v("try-1")),
                      ("receipt_id", v("receipt-old")),
                      ("captured_at_ms", v("1000")),
                    ]),
                  ),
                ])
                let failed : V = obj([
                  ("status", v("failed")),
                  ("unresolved", v(false)),
                  ("verified", v(false)),
                  (
                    "snapshot",
                    obj([
                      ("task_id", v("example-attempt")),
                      ("snapshot_id", v("try-2")),
                      ("receipt_id", v("receipt-failed")),
                      (
                        "captured_at_ms",
                        if truthy(v(same(scenario, v("undated")))) {
                          v("0")
                        } else {
                          v("2000")
                        },
                      ),
                    ]),
                  ),
                ])
                if truthy(v(same(scenario, v("undated")))) {
                  return @host.checked(() => {
                    call(route, "fulfill", [
                      obj([
                        (
                          "json",
                          obj([
                            ("execution_count", v(1)),
                            ("verified_count", v(0)),
                            ("latest_snapshot_id", v("")),
                            ("executions", sequence([failed])),
                          ]),
                        ),
                      ]),
                    ])
                  })
                }
                let open_value : V = obj([
                  ("status", v("outcome-unconfirmed")),
                  ("unresolved", v(true)),
                  ("verified", v(false)),
                  (
                    "snapshot",
                    obj([
                      ("task_id", v("example-attempt")),
                      ("snapshot_id", v("open-1")),
                      ("receipt_id", v("receipt-1")),
                      ("bridge_request_id", v("bridge-1")),
                      ("captured_at_ms", v("3000")),
                    ]),
                  ),
                ])
                let latest : V = obj([
                  ("status", v("verified")),
                  ("unresolved", v(false)),
                  ("verified", v(true)),
                  (
                    "snapshot",
                    obj([
                      ("task_id", v("independent")),
                      ("snapshot_id", v("closed-2")),
                      ("receipt_id", v("receipt-latest")),
                      ("captured_at_ms", v("4000")),
                    ]),
                  ),
                ])
                if truthy(v(same(scenario, v("shared-id")))) {
                  let other : V = merge([
                    obj([]),
                    open_value,
                    obj([
                      ("command_outcome_status", v("feedback-mismatch")),
                      (
                        "snapshot",
                        merge([
                          obj([]),
                          prop(open_value, "snapshot"),
                          obj([
                            ("receipt_id", v("receipt-2")),
                            ("bridge_request_id", v("bridge-2")),
                            ("captured_at_ms", v("3500")),
                          ]),
                        ]),
                      ),
                    ]),
                  ])
                  return @host.checked(() => {
                    call(route, "fulfill", [
                      obj([
                        (
                          "json",
                          obj([
                            ("execution_count", v(3)),
                            ("verified_count", v(1)),
                            ("latest_snapshot_id", v("closed-2")),
                            ("latest", latest),
                            (
                              "executions",
                              sequence([open_value, other, latest]),
                            ),
                          ]),
                        ),
                      ]),
                    ])
                  })
                }
                return @host.checked(() => {
                  call(route, "fulfill", [
                    obj([
                      (
                        "json",
                        obj([
                          ("execution_count", v(4)),
                          ("verified_count", v(2)),
                          ("latest_snapshot_id", v("closed-2")),
                          ("latest", latest),
                          (
                            "executions",
                            sequence([closed, failed, open_value, latest]),
                          ),
                        ]),
                      ),
                    ]),
                  ])
                })
              }
              return @host.checked(() => call(route, "continue", []))
            })
          }),
        ])
        wait(() => pending_item)
      })
      |> ignore
      let mut click : V = undef()
      click = v((selector : V) => {
        call(call(call(page, "locator", [selector]), "first", []), "click", [])
      })
      let enter : V = v((name : V) => {
        invoke(click, [
          combine(combine(v("[data-workspace=\""), name), v("\"]")),
        ])
      })
      let wait_value : V = v((text : V) => {
        call(
          call(
            call(page, "getByText", [text, obj([("exact", v(false))])]),
            "first",
            [],
          ),
          "waitFor",
          [],
        )
      })
      let fits : V = v(() => {
        promise(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            wait(() => {
              call(page, "evaluate", [
                prop(api_bindings, "moonrobo_operator_probe_0"),
              ])
            }),
          ])
        })
      })
      let in_view : V = v((selector : V) => {
        promise(() => {
          let element : V = @host.checked(() => {
            call(call(page, "locator", [selector]), "first", [])
          })
          wait(() => call(element, "waitFor", [])) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            wait(() => {
              call(element, "evaluate", [
                prop(api_bindings, "moonrobo_operator_probe_1"),
              ])
            }),
            combine(
              combine(
                combine(selector, v(" must be visible before scrolling at ")),
                prop(call(page, "viewportSize", []), "width"),
              ),
              v("px"),
            ),
          ])
          |> ignore
          undef()
        })
      })
      let check_overview : V = v((action : V) => {
        promise(() => {
          let identity : V = @host.checked(() => {
            call(page, "locator", [v(".robot-name")])
          })
          for
            element_6164 in entries(
              sequence([
                sequence([v(1280), v(720)]),
                sequence([v(640), v(360)]),
                sequence([v(390), v(844)]),
                sequence([v(320), v(620)]),
              ]),
            ) {
            let group_6164 : V = element_6164
            let width : V = opt(group_6164, "0")
            let height : V = opt(group_6164, "1")
            wait(() => {
              call(page, "setViewportSize", [
                obj([("width", width), ("height", height)]),
              ])
            })
            |> ignore
            wait(() => invoke(fits, [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => call(identity, "textContent", [])),
              long_name,
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              wait(() => {
                call(identity, "evaluate", [
                  prop(api_bindings, "moonrobo_operator_probe_2"),
                ])
              }),
            ])
            |> ignore
            wait(() => invoke(in_view, [v(".header-action.emergency")]))
            |> ignore
            wait(() => invoke(in_view, [action])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              wait(() => {
                call(
                  call(page, "locator", [v(".header-action.emergency")]),
                  "evaluate",
                  [prop(api_bindings, "moonrobo_operator_probe_3")],
                )
              }),
            ])
            |> ignore
          }
          undef()
        })
      })
      wait(() => {
        call(page, "goto", [
          prop(host.val, "href"),
          obj([("waitUntil", v("domcontentloaded"))]),
        ])
      })
      |> ignore
      let languages : V = call(page, "locator", [
        v("#moonsuite-language select"),
      ])
      wait(() => call(languages, "selectOption", [v("en-US")])) |> ignore
      wait(() => invoke(wait_value, [v("Open Vectie T1 simulator")])) |> ignore
      wait(() => invoke(check_overview, [v(".operator-next-action")])) |> ignore
      wait(() => {
        call(page, "setViewportSize", [
          obj([("width", v(1360)), ("height", v(890))]),
        ])
      })
      |> ignore
      ({
        scenario = v("example")
        scenario
      })
      |> ignore
      wait(() => {
        call(page, "reload", [obj([("waitUntil", v("domcontentloaded"))])])
      })
      |> ignore
      wait(() => invoke(wait_value, [v("Sample workspace")])) |> ignore
      wait(() => invoke(wait_value, [v("Open Vectie T1 simulator")])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(
            call(page, "locator", [v(".moonrobo-mesh-viewer,.command-editor")]),
            "count",
            [],
          )
        }),
        v(0),
      ])
      |> ignore
      wait(() => {
        call(call(page, "locator", [v("#section-control")]), "focus", [])
      })
      |> ignore
      wait(() => call(prop(page, "keyboard"), "press", [v("ArrowRight")]))
      |> ignore
      wait(() => {
        call(
          call(page, "locator", [
            v("#section-command[aria-selected=true]:focus"),
          ]),
          "waitFor",
          [],
        )
      })
      |> ignore
      wait(() => {
        call(call(page, "locator", [v(".command-editor")]), "waitFor", [])
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(
            call(page, "locator", [v(".command-editor input:invalid")]),
            "count",
            [],
          )
        }),
        v(0),
      ])
      |> ignore
      let preview : V = call(
        call(page, "locator", [v("[data-mesh-viewer-loaded]")]),
        "first",
        [],
      )
      wait(() => call(preview, "waitFor", [])) |> ignore
      wait(() => {
        call(page, "waitForFunction", [
          prop(api_bindings, "moonrobo_operator_probe_4"),
          absent,
          obj([("timeout", v(120000))]),
        ])
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(preview, "getAttribute", [v("data-load-state")])),
        v("ready"),
        wait(() => call(preview, "getAttribute", [v("data-mesh-viewer-status")])),
      ])
      |> ignore
      let objects : V = invoke(global_value("Number"), [
        wait(() => call(preview, "getAttribute", [v("data-mesh-viewer-loaded")])),
      ])
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(number(objects) > 0.0),
      ])
      |> ignore
      if truthy(
          v(
            same(
              prop(prop(global_value("process"), "env"), "MOONROBO_SEED"),
              v("1"),
            ),
          ),
        ) {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          objects,
          v(6),
        ])
        |> ignore
      }
      wait(() => invoke(click, [v("#section-telemetry")])) |> ignore
      let viewer_links : V = call(page, "locator", [v(".camera-viewer-links a")])
      wait(() => call(call(viewer_links, "first", []), "waitFor", [])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        wait(() => {
          call(viewer_links, "evaluateAll", [
            prop(api_bindings, "moonrobo_operator_probe_5"),
          ])
        }),
        sequence([
          sequence([v("http://127.0.0.1:4195/"), v("_blank")]),
          sequence([v("http://127.0.0.1:4196/"), v("_blank")]),
        ]),
      ])
      |> ignore
      wait(() => {
        call(call(page, "context", []), "route", [
          make(global_value("RegExp"), [
            v("^http:\\/\\/127\\.0\\.0\\.1:419[56]\\/"),
            v(""),
          ]),
          v((route : V) => {
            call(route, "fulfill", [
              obj([
                ("contentType", v("text/html")),
                ("body", v("<title>Viewer fixture</title>")),
              ]),
            ])
          }),
        ])
      })
      |> ignore
      for link in entries(wait(() => call(viewer_links, "all", []))) {
        let group_8830 : V = wait(() => {
          call(global_value("Promise"), "all", [
            sequence([
              call(page, "waitForEvent", [v("popup")]),
              call(link, "click", []),
            ]),
          ])
        })
        let viewer : V = opt(group_8830, "0")
        wait(() => call(viewer, "waitForLoadState", [v("domcontentloaded")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          wait(() => call(viewer, "title", [])),
          v("Viewer fixture"),
        ])
        |> ignore
        wait(() => call(viewer, "close", [])) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
          wait(() => {
            call(
              call(page, "locator", [
                v("#section-telemetry[aria-selected=true]"),
              ]),
              "isVisible",
              [],
            )
          }),
        ])
        |> ignore
      }
      let replay : V = v("[data-open-workspace-tool=\"telemetry-review\"]")
      let projection : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "fileURLToPath"),
        [
          make(global_value("URL"), [
            v("../fixtures/cockpit-telemetry-plot.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
        ],
      )
      for
        element_9313 in entries(
          sequence([
            sequence([v("zh-Hans"), v(320)]),
            sequence([v("en-US"), v(390)]),
          ]),
        ) {
        let group_9313 : V = element_9313
        let language : V = opt(group_9313, "0")
        let width : V = opt(group_9313, "1")
        wait(() => {
          call(page, "setViewportSize", [
            obj([("width", width), ("height", v(720))]),
          ])
        })
        |> ignore
        wait(() => call(languages, "selectOption", [language])) |> ignore
        wait(() => invoke(click, [replay])) |> ignore
        let zh : V = v(same(language, v("zh-Hans")))
        wait(() => {
          invoke(wait_value, [
            if truthy(zh) {
              v("历史遥测 · 离线查看")
            } else {
              v("Historical telemetry · offline inspection")
            },
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          wait(() => {
            call(call(page, "locator", [v("#tr-start")]), "inputValue", [])
          }),
          v(""),
        ])
        |> ignore
        wait(() => {
          call(call(page, "locator", [v("#tr-file")]), "setInputFiles", [
            projection,
          ])
        })
        |> ignore
        wait(() => {
          invoke(wait_value, [
            if truthy(zh) {
              v("所选时间范围内共 6 条观测")
            } else {
              v("6 recorded observations")
            },
          ])
        })
        |> ignore
        wait(() => {
          call(call(page, "locator", [v("#tr-compare")]), "selectOption", [
            v("1"),
          ])
        })
        |> ignore
        wait(() => invoke(click, [v("#tr-pin")])) |> ignore
        wait(() => invoke(click, [v("#tr-next")])) |> ignore
        let measurement : V = wait(() => {
          call(call(page, "locator", [v("#tr-measurement")]), "textContent", [])
        })
        call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
          call(measurement, "includes", [
            if truthy(zh) {
              v("时间差（当前 − 参考）：100 ms")
            } else {
              v("Signed elapsed (current − reference): 100 ms")
            },
          ]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
          call(measurement, "includes", [v("9007199254740993")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
          call(measurement, "includes", [v("temperature.c (°C)")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          wait(() => {
            call(call(page, "locator", [v("#tr-plot svg")]), "count", [])
          }),
          v(2),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
          wait(() => {
            call(
              call(page, "locator", [v("#telemetry-review-dialog")]),
              "evaluate",
              [prop(api_bindings, "moonrobo_operator_probe_6")],
            )
          }),
        ])
        |> ignore
        wait(() => {
          call(call(page, "locator", [v("#tr-start")]), "fill", [v("9")])
        })
        |> ignore
        wait(() => call(call(page, "locator", [v("#tr-end")]), "fill", [v("2")]))
        |> ignore
        wait(() => invoke(click, [v("#tr-window")])) |> ignore
        wait(() => {
          invoke(wait_value, [
            if truthy(zh) {
              v("起始时间不能晚于结束时间")
            } else {
              v("Window start must not exceed end")
            },
          ])
        })
        |> ignore
        wait(() => invoke(click, [v("#tr-reset")])) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          wait(() => {
            call(call(page, "locator", [v("#tr-start")]), "inputValue", [])
          }),
          v("9007199254740993"),
        ])
        |> ignore
        wait(() => call(prop(page, "keyboard"), "press", [v("Escape")]))
        |> ignore
        wait(() => {
          call(
            call(page, "locator", [combine(replay, v(":focus"))]),
            "waitFor",
            [],
          )
        })
        |> ignore
      }
      wait(() => {
        call(page, "setViewportSize", [
          obj([("width", v(1360)), ("height", v(890))]),
        ])
      })
      |> ignore
      wait(() => invoke(click, [v("#section-activity")])) |> ignore
      wait(() => invoke(wait_value, [v("Latest Receipt")])) |> ignore
      wait(() => invoke(click, [v("#section-control")])) |> ignore
      let started : V = call(
        prop(prop(api_bindings, "dependency_3"), "performance"),
        "now",
        [],
      )
      wait(() => invoke(click, [v(".operator-next-action")])) |> ignore
      wait(() => invoke(click, [v(".console-check > summary")])) |> ignore
      wait(() => {
        invoke(wait_value, [
          v("Expected timeout and repeated nonce rejection confirmed."),
        ])
      })
      |> ignore
      wait(() => {
        call(
          call(call(page, "locator", [v("[data-refresh]:enabled")]), "first", []),
          "waitFor",
          [],
        )
      })
      |> ignore
      let elapsed_ms : V = call(global_value("Math"), "round", [
        v(
          number(
            call(
              prop(prop(api_bindings, "dependency_3"), "performance"),
              "now",
              [],
            ),
          ) -
          number(started),
        ),
      ])
      verify_e1_rehearsal(
        page,
        click,
        fits,
        prop(prop(api_bindings, "dependency_0"), "default"),
      )
      verify_e1_observation(
        page,
        click,
        fits,
        prop(prop(api_bindings, "dependency_0"), "default"),
      )
      let simulator : V = call(page, "frameLocator", [
        v("#robot-console-simulator"),
      ])
      wait(() => call(call(simulator, "locator", [v("#e1")]), "click", []))
      |> ignore
      wait(() => {
        call(page, "waitForFunction", [
          prop(api_bindings, "moonrobo_operator_probe_7"),
        ])
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(call(page, "locator", [v("#workspace-robot")]), "inputValue", [])
        }),
        v("workspace"),
      ])
      |> ignore
      let stick_color : V = v(() => {
        call(
          call(call(simulator, "locator", [v(".side")]), "first", []),
          "evaluate",
          [prop(api_bindings, "moonrobo_operator_probe_8")],
        )
      })
      let dark_deck_label : V = wait(() => invoke(stick_color, []))
      wait(() => call(languages, "selectOption", [v("zh-Hans")])) |> ignore
      wait(() => invoke(wait_value, [v("两次仿真步进")])) |> ignore
      wait(() => invoke(click, [v("[data-theme-toggle]")])) |> ignore
      wait(() => {
        call(page, "setViewportSize", [
          obj([("width", v(390)), ("height", v(844))]),
        ])
      })
      |> ignore
      wait(() => {
        call(
          call(simulator, "locator", [v("html[data-theme=\"light\"] #pause")]),
          "hover",
          [],
        )
      })
      |> ignore
      wait(() => {
        call(
          call(call(simulator, "locator", [v("#stats")]), "filter", [
            obj([
              ("hasText", make(global_value("RegExp"), [v("帧 \\d+"), v("")])),
            ]),
          ]),
          "waitFor",
          [],
        )
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => invoke(stick_color, [])),
        dark_deck_label,
        v("The simulator deck stays dark in both themes"),
      ])
      |> ignore
      let contrast : V = wait(() => {
        call(call(simulator, "locator", [v("#pause")]), "evaluate", [
          prop(api_bindings, "moonrobo_operator_probe_9"),
        ])
      })
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(number(contrast) >= 4.5),
        v("Light-theme pause text must remain readable on hover"),
      ])
      |> ignore
      wait(() => invoke(fits, [])) |> ignore
      wait(() => invoke(enter, [v("data")])) |> ignore
      wait(() => invoke(click, [v("[data-job] summary")])) |> ignore
      let entry : V = call(page, "locator", [v("[data-job] [name=\"entry\"]")])
      wait(() => call(entry, "waitFor", [])) |> ignore
      wait(() => {
        call(
          call(call(page, "locator", [v("[data-missing-count]")]), "filter", [
            obj([("hasText", make(global_value("RegExp"), [v("^2$"), v("")]))]),
          ]),
          "waitFor",
          [],
        )
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        wait(() => {
          call(entry, "evaluate", [
            prop(api_bindings, "moonrobo_operator_probe_10"),
          ])
        }),
      ])
      |> ignore
      wait(() => invoke(click, [v("[data-job] [data-simulation] > summary")]))
      |> ignore
      wait(() => invoke(wait_value, [v("三种预期结果")])) |> ignore
      wait(() => invoke(click, [v("[data-hold] summary")])) |> ignore
      wait(() => invoke(wait_value, [v("影子测试通过")])) |> ignore
      wait(() => invoke(fits, [])) |> ignore
      let picker : V = call(page, "locator", [v("#workspace-robot")])
      let return_to_workspace : V = v(() => {
        promise(() => {
          wait(() => call(picker, "selectOption", [v("workspace")])) |> ignore
          wait(() => {
            call(page, "waitForURL", [
              v((url : V) => {
                v(
                  same(
                    call(prop(url, "searchParams"), "get", [v("robot")]),
                    v("workspace"),
                  ),
                )
              }),
            ])
          })
          |> ignore
          wait(() => {
            call(
              call(page, "locator", [
                v(
                  ".app-shell[data-robot-context=\"workspace\"][data-snapshot-state=\"ready\"] [data-job]",
                ),
              ]),
              "waitFor",
              [],
            )
          })
          |> ignore
          undef()
        })
      })
      wait(() => call(picker, "selectOption", [v("g1-simulation")])) |> ignore
      wait(() => invoke(wait_value, [v("此 RoboBook 暂无 G1 实验")]))
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(call(page, "locator", [v(".review-panel")]), "count", [])
        }),
        v(0),
      ])
      |> ignore
      wait(() => invoke(click, [v("#section-replay")])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(call(page, "locator", [v("#lw-show-recordings")]), "isHidden", [])
        }),
        v(true),
      ])
      |> ignore
      wait(() => invoke(return_to_workspace, [])) |> ignore
      wait(() => call(languages, "selectOption", [v("en-US")])) |> ignore
      wait(() => {
        call(page, "reload", [obj([("waitUntil", v("domcontentloaded"))])])
      })
      |> ignore
      wait(() => invoke(wait_value, [v("Continue comparison")])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(call(page, "locator", [v("#saved-work h2")]), "textContent", [])
        }),
        prop(plan, "name"),
      ])
      |> ignore
      wait(() => invoke(click, [v(".resume-action")])) |> ignore
      wait(() => {
        call(call(page, "locator", [v("[data-job][open]")]), "waitFor", [])
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(call(page, "locator", [v("[data-active-plan]")]), "inputValue", [])
        }),
        prop(plan, "name"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        wait(() => {
          call(call(page, "locator", [v("[data-choose-ref]")]), "evaluateAll", [
            prop(api_bindings, "moonrobo_operator_probe_11"),
          ])
        }),
        sequence([v("t2"), v("t3")]),
      ])
      |> ignore
      wait(() => invoke(fits, [])) |> ignore
      wait(() => invoke(click, [v("[data-choose-ref=\"t2\"]")])) |> ignore
      let minutes : V = call(page, "locator", [
        v("[data-job] [name=\"minutes\"]"),
      ])
      wait(() => call(minutes, "fill", [v("1.75")])) |> ignore
      wait(() => invoke(enter, [v("operate")])) |> ignore
      wait(() => invoke(click, [v(".resume-action")])) |> ignore
      wait(() => call(minutes, "waitFor", [])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(entry, "inputValue", [])),
        v("ref:t2"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(minutes, "inputValue", [])),
        v("1.75"),
      ])
      |> ignore
      let switch_with_draft : V = v((discard : V) => {
        promise(() => {
          wait(() => call(picker, "selectOption", [v("g1-simulation")]))
          |> ignore
          let dialog : V = @host.checked(() => {
            call(page, "locator", [v("[data-discard-dialog][open]")])
          })
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            wait(() => call(dialog, "innerText", [])),
            make(global_value("RegExp"), [
              v("Discard unsaved comparison entries"),
              v(""),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            wait(() => {
              call(call(dialog, "locator", [v("[data-keep]")]), "evaluate", [
                prop(api_bindings, "moonrobo_operator_probe_12"),
              ])
            }),
          ])
          |> ignore
          if truthy(discard) {
            wait(() => invoke(click, [v("[data-discard]")])) |> ignore
          } else {
            wait(() => call(prop(page, "keyboard"), "press", [v("Escape")]))
            |> ignore
          }
          wait(() => call(dialog, "waitFor", [obj([("state", v("detached"))])]))
          |> ignore
          undef()
        })
      })
      wait(() => invoke(switch_with_draft, [v(false)])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(picker, "inputValue", [])),
        v("workspace"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(minutes, "inputValue", [])),
        v("1.75"),
      ])
      |> ignore
      wait(() => invoke(switch_with_draft, [v(true)])) |> ignore
      wait(() => invoke(wait_value, [v("No G1 experiments in this RoboBook")]))
      |> ignore
      wait(() => invoke(return_to_workspace, [])) |> ignore
      ({
        saved = v(6)
        saved
      })
      |> ignore
      wait(() => {
        call(page, "reload", [obj([("waitUntil", v("domcontentloaded"))])])
      })
      |> ignore
      wait(() => invoke(wait_value, [v("View completed comparison")])) |> ignore
      wait(() => invoke(click, [v(".resume-action")])) |> ignore
      let comparison : V = call(page, "locator", [
        v("[data-plan-results][open] .review-scroll"),
      ])
      wait(() => call(comparison, "waitFor", [])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        wait(() => {
          call(
            call(
              call(call(comparison, "getByRole", [v("row")]), "filter", [
                obj([("hasText", v("Minutes per completion"))]),
              ]),
              "getByRole",
              [v("cell")],
            ),
            "allTextContents",
            [],
          )
        }),
        sequence([v("2.5"), v("2.5")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        wait(() => {
          call(comparison, "evaluate", [
            prop(api_bindings, "moonrobo_operator_probe_13"),
          ])
        }),
        v("Both costs must fit the phone"),
      ])
      |> ignore
      ({
        saved = v(0)
        saved
      })
      |> ignore
      wait(() => {
        call(page, "reload", [obj([("waitUntil", v("domcontentloaded"))])])
      })
      |> ignore
      wait(() => {
        invoke(wait_value, [v("This saved view is no longer in this RoboBook.")])
      })
      |> ignore
      wait(() => invoke(click, [v(".resume-action")])) |> ignore
      wait(() => {
        call(
          call(call(page, "locator", [v("[data-job] summary")]), "first", []),
          "waitFor",
          [],
        )
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(call(page, "locator", [v("[data-job][open]")]), "count", [])
        }),
        v(0),
      ])
      |> ignore
      ({
        saved = v(4)
        saved
      })
      |> ignore
      wait(() => invoke(enter, [v("tasks")])) |> ignore
      wait(() => invoke(click, [v("#section-history")])) |> ignore
      wait(() => invoke(enter, [v("diagnostics")])) |> ignore
      wait(() => invoke(click, [v("#section-readiness")])) |> ignore
      wait(() => {
        call(
          call(
            call(page, "getByRole", [
              v("button"),
              obj([("name", v("Inspect connection")), ("exact", v(true))]),
            ]),
            "first",
            [],
          ),
          "click",
          [],
        )
      })
      |> ignore
      wait(() => {
        call(
          call(page, "locator", [v("#section-connection[aria-selected=true]")]),
          "waitFor",
          [],
        )
      })
      |> ignore
      wait(() => invoke(click, [v(".inspection-back")])) |> ignore
      wait(() => {
        call(
          call(page, "locator", [v("#section-readiness[aria-selected=true]")]),
          "waitFor",
          [],
        )
      })
      |> ignore
      wait(() => invoke(enter, [v("operate")])) |> ignore
      for
        element_16845 in entries(
          sequence([
            sequence([v("stale"), v("No fresh telemetry")]),
            sequence([v("missing"), v("Workspace unavailable")]),
            sequence([v("example"), v("Open Vectie T1 simulator")]),
            sequence([v("uncertain"), v("Review attempt")]),
          ]),
        ) {
        let group_16845 : V = element_16845
        let mode : V = opt(group_16845, "0")
        let text : V = opt(group_16845, "1")
        ({
          scenario = mode
          scenario
        })
        |> ignore
        wait(() => {
          call(page, "reload", [obj([("waitUntil", v("domcontentloaded"))])])
        })
        |> ignore
        wait(() => invoke(wait_value, [text])) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          wait(() => {
            call(
              call(page, "locator", [v(".operator-next-action.is-danger")]),
              "count",
              [],
            )
          }),
          v(0),
        ])
        |> ignore
      }
      for
        element_17212 in entries(
          sequence([sequence([v(1280), v(720)]), sequence([v(390), v(844)])]),
        ) {
        let group_17212 : V = element_17212
        let width : V = opt(group_17212, "0")
        let height : V = opt(group_17212, "1")
        wait(() => {
          call(page, "setViewportSize", [
            obj([("width", width), ("height", height)]),
          ])
        })
        |> ignore
        wait(() => invoke(in_view, [v(".operator-next-action")])) |> ignore
        wait(() => invoke(in_view, [v(".header-action.emergency")])) |> ignore
        wait(() => invoke(click, [v(".operator-next-action")])) |> ignore
        wait(() => invoke(in_view, [v(".attempt-detail .attempt-receipt")]))
        |> ignore
        wait(() => invoke(in_view, [v(".attempt-detail .attempt-feedback")]))
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          wait(() => {
            call(
              call(page, "locator", [v(".attempt-detail .attempt-receipt")]),
              "textContent",
              [],
            )
          }),
          v("receipt-1"),
        ])
        |> ignore
        wait(() => invoke(wait_value, [v("bridge-1")])) |> ignore
        wait(() => invoke(click, [v(".inspection-back")])) |> ignore
        wait(() => {
          call(
            call(page, "locator", [v(".operator-next-action:focus")]),
            "waitFor",
            [],
          )
        })
        |> ignore
      }
      wait(() => invoke(click, [v(".attempt-all")])) |> ignore
      let cards : V = call(page, "locator", [
        v(".execution-history .execution-attempt"),
      ])
      wait(() => call(call(cards, "nth", [v(3)]), "waitFor", [])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(cards, "count", [])),
        v(4),
      ])
      |> ignore
      for
        id in entries(
          sequence([
            v("receipt-1"),
            v("receipt-old"),
            v("receipt-failed"),
            v("receipt-latest"),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          wait(() => {
            call(
              call(cards, "getByText", [id, obj([("exact", v(true))])]),
              "count",
              [],
            )
          }),
          v(1),
        ])
        |> ignore
      }
      wait(() => {
        call(call(page, "locator", [v(".history-filter input")]), "fill", [
          v("receipt-failed"),
        ])
      })
      |> ignore
      wait(() => {
        call(call(cards, "nth", [v(1)]), "waitFor", [
          obj([("state", v("detached"))]),
        ])
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(call(cards, "first", []), "evaluate", [
            prop(api_bindings, "moonrobo_operator_probe_14"),
          ])
        }),
        v(false),
      ])
      |> ignore
      wait(() => {
        invoke(click, [v(".history-closed .execution-attempt > summary")])
      })
      |> ignore
      wait(() => invoke(wait_value, [v("receipt-failed")])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(cards, "count", [])),
        v(1),
      ])
      |> ignore
      wait(() => invoke(fits, [])) |> ignore
      wait(() => invoke(enter, [v("diagnostics")])) |> ignore
      wait(() => invoke(click, [v("#section-readiness")])) |> ignore
      wait(() => invoke(click, [v(".history-jump")])) |> ignore
      wait(() => {
        call(call(page, "locator", [v(".attempt-detail")]), "waitFor", [])
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(cards, "count", [])),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(
            call(cards, "getByText", [v("receipt-1"), obj([("exact", v(true))])]),
            "count",
            [],
          )
        }),
        v(1),
      ])
      |> ignore
      wait(() => invoke(click, [v(".history-clear")])) |> ignore
      wait(() => call(call(cards, "nth", [v(3)]), "waitFor", [])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(cards, "count", [])),
        v(4),
      ])
      |> ignore
      wait(() => invoke(enter, [v("operate")])) |> ignore
      ({
        scenario = v("missing")
        scenario
      })
      |> ignore
      wait(() => {
        invoke(click, [
          v(".cockpit-global-actions [aria-label=\"Refresh evidence\"]"),
        ])
      })
      |> ignore
      wait(() => invoke(wait_value, [v("Workspace unavailable")])) |> ignore
      wait(() => invoke(wait_value, [v("Last known unresolved attempts")]))
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(
            call(page, "locator", [v(".attempt-overview .attempt-receipt")]),
            "textContent",
            [],
          )
        }),
        v("receipt-1"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(
            call(call(page, "locator", [v(".attempt-overview")]), "getByText", [
              v("receipt-latest"),
            ]),
            "count",
            [],
          )
        }),
        v(0),
      ])
      |> ignore
      ({
        scenario = v("undated")
        scenario
      })
      |> ignore
      wait(() => {
        call(page, "reload", [obj([("waitUntil", v("domcontentloaded"))])])
      })
      |> ignore
      wait(() => invoke(enter, [v("tasks")])) |> ignore
      wait(() => invoke(click, [v("#section-history")])) |> ignore
      wait(() => invoke(wait_value, [v("Unknown capture time")])) |> ignore
      wait(() => invoke(click, [v(".history-undated summary")])) |> ignore
      wait(() => invoke(wait_value, [v("receipt-failed")])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(cards, "count", [])),
        v(1),
      ])
      |> ignore
      ({
        scenario = v("scale")
        scenario
      })
      |> ignore
      wait(() => {
        call(page, "reload", [obj([("waitUntil", v("domcontentloaded"))])])
      })
      |> ignore
      wait(() => invoke(enter, [v("tasks")])) |> ignore
      wait(() => invoke(click, [v("#section-history")])) |> ignore
      wait(() => {
        call(call(page, "locator", [v(".history-more")]), "waitFor", [])
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(cards, "count", [])),
        v(10),
      ])
      |> ignore
      wait(() => invoke(click, [v(".history-more")])) |> ignore
      wait(() => call(call(cards, "nth", [v(19)]), "waitFor", [])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(cards, "count", [])),
        v(20),
      ])
      |> ignore
      wait(() => {
        call(call(page, "locator", [v(".history-filter input")]), "fill", [
          v("receipt-0"),
        ])
      })
      |> ignore
      wait(() => invoke(wait_value, [v("receipt-0")])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(cards, "count", [])),
        v(1),
      ])
      |> ignore
      wait(() => invoke(fits, [])) |> ignore
      ({
        scenario = v("shared-id")
        scenario
      })
      |> ignore
      wait(() => {
        call(page, "reload", [obj([("waitUntil", v("domcontentloaded"))])])
      })
      |> ignore
      wait(() => invoke(wait_value, [v("Review attempts")])) |> ignore
      wait(() => {
        call(call(page, "locator", [v(".operator-next-action")]), "press", [
          v("Enter"),
        ])
      })
      |> ignore
      wait(() => call(call(cards, "nth", [v(1)]), "waitFor", [])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(cards, "count", [])),
        v(2),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(call(page, "locator", [v(".attempt-detail")]), "count", [])
        }),
        v(0),
      ])
      |> ignore
      let conflict : V = call(
        call(cards, "filter", [obj([("hasText", v("receipt-2"))])]),
        "locator",
        [v(".attempt-link")],
      )
      wait(() => call(conflict, "press", [v("Enter")])) |> ignore
      wait(() => {
        call(call(page, "locator", [v(".attempt-detail:focus")]), "waitFor", [])
      })
      |> ignore
      let detail : V = call(page, "locator", [v(".attempt-detail")])
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(
            call(detail, "locator", [v(".attempt-receipt")]),
            "textContent",
            [],
          )
        }),
        v("receipt-2"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(
            call(detail, "locator", [v(".attempt-feedback")]),
            "textContent",
            [],
          )
        }),
        v("Conflicting evidence"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(
            call(detail, "getByText", [v("bridge-2"), obj([("exact", v(true))])]),
            "count",
            [],
          )
        }),
        v(1),
      ])
      |> ignore
      wait(() => call(languages, "selectOption", [v("zh-Hans")])) |> ignore
      wait(() => invoke(wait_value, [v("返回")])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(
            call(detail, "locator", [v(".attempt-receipt")]),
            "textContent",
            [],
          )
        }),
        v("receipt-2"),
      ])
      |> ignore
      wait(() => {
        call(call(page, "locator", [v(".inspection-back")]), "press", [
          v("Enter"),
        ])
      })
      |> ignore
      wait(() => call(conflict, "waitFor", [])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => {
          call(conflict, "evaluate", [
            prop(api_bindings, "moonrobo_operator_probe_15"),
          ])
        }),
        v(true),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        wait(() => call(cards, "count", [])),
        v(2),
      ])
      |> ignore
      wait(() => {
        call(call(page, "locator", [v(".inspection-back")]), "press", [
          v("Enter"),
        ])
      })
      |> ignore
      wait(() => {
        call(
          call(page, "locator", [v(".operator-next-action:focus")]),
          "waitFor",
          [],
        )
      })
      |> ignore
      wait(() => call(languages, "selectOption", [v("en-US")])) |> ignore
      ({
        scenario = v("long-name")
        scenario
      })
      |> ignore
      wait(() => {
        call(page, "reload", [obj([("waitUntil", v("domcontentloaded"))])])
      })
      |> ignore
      wait(() => invoke(wait_value, [v("Open Vectie T1 simulator")])) |> ignore
      wait(() => invoke(wait_value, [v("Continue comparison")])) |> ignore
      wait(() => invoke(check_overview, [v(".resume-action")])) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        errors,
        sequence([]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        writes,
        sequence([]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        external,
        sequence([]),
      ])
      |> ignore
      call(global_value("console"), "log", [
        call(global_value("JSON"), "stringify", [
          obj([
            ("objects", objects),
            ("elapsedMs", elapsed_ms),
            ("cockpitClicks", v(2)),
            ("writes", writes),
            ("external", external),
            ("errors", errors),
          ]),
        ]),
      ])
      |> ignore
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
