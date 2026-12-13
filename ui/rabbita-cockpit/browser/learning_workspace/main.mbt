///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  exists,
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
  optional_method,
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
let escape : Ref[V] = Ref(undef())

///|
let number_value : Ref[V] = Ref(undef())

///|
let titles : Ref[V] = Ref(undef())

///|
let archive_help : Ref[V] = Ref(undef())

///|
let empty_registry : Ref[V] = Ref(undef())

///|
fn validate_g1_view(view : V, arg_1 : V, arg_2 : V) -> V {
  promise(() => {
    let host_url : V = default_value(arg_1, () => v(""))
    let fetch_impl : V = default_value(arg_2, () => {
      call(prop(global_value("globalThis"), "fetch"), "bind", [
        global_value("globalThis"),
      ])
    })
    let name : V = prop(view, "experimentId")
    let attempted = wrap_async(() => {
      let registry : V = wait(() => {
        invoke(
          prop(prop(api_bindings, "dependency_0"), "readLearningRegistry"),
          [host_url, fetch_impl],
        )
      })
      let records : V = @host.checked(() => {
        call(
          invoke(
            prop(prop(api_bindings, "dependency_3"), "experimentsForRobot"),
            [
              registry,
              prop(prop(api_bindings, "dependency_3"), "RECORDED_ROBOT"),
            ],
          ),
          "filter",
          [v((value : V) => v(same(prop(value, "experiment_id"), name)))],
        )
      })
      if truthy(
          @host.checked(() => {
            fallback(
              fallback(v(!same(prop(records, "length"), v(1))), () => {
                then_value(v(exists(prop(view, "seed"))), () => {
                  v(
                    !truthy(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_0"),
                          "savedCandidate",
                        ),
                        [lookup(records, v(0)), view],
                      ),
                    ),
                  )
                })
              }),
              () => {
                then_value(prop(view, "clipId"), () => {
                  v(
                    !truthy(
                      optional_method(
                        prop(registry, "replay_experiment_ids"),
                        "includes",
                        [name],
                      ),
                    ),
                  )
                })
              },
            )
          }),
        ) {
        return obj([("status", v("missing")), ("name", name)])
      }
      return obj([("status", v("ready")), ("name", name)])
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        ignore(thrown)
        return obj([("status", v("error")), ("name", name)])
      }
    }
  })
}

///|
fn mount_learning_workspace(arg_0 : V) -> V {
  let group_2082 : V = arg_0
  let app : V = prop(group_2082, "app")
  let parking : V = prop(group_2082, "parking")
  let host_url : V = default_value(prop(group_2082, "hostUrl"), () => v(""))
  let fetch_impl : V = default_value(prop(group_2082, "fetchImpl"), () => {
    call(prop(global_value("globalThis"), "fetch"), "bind", [
      global_value("globalThis"),
    ])
  })
  let load_viewer : V = prop(group_2082, "loadViewer")
  let mut remember : V = undef()
  let mut select_experiment : V = undef()
  let document : V = prop(app, "ownerDocument")
  let window : V = prop(document, "defaultView")
  let root : V = call(document, "createElement", [v("section")])
  put(root, "id", v("learning-workspace")) |> ignore
  put(
    root,
    "innerHTML",
    v(
      "\n    <div class=\"lw-context\"><label for=\"lw-experiment\">当前实验</label><select id=\"lw-experiment\" disabled><option>正在读取本地实验…</option></select><button id=\"lw-refresh\" class=\"icon-action\" type=\"button\" title=\"刷新实验\" aria-label=\"刷新实验\"><span class=\"robo-glyph glyph-refresh\" aria-hidden=\"true\"></span></button></div>\n    <p id=\"lw-status\" class=\"lw-status\" role=\"status\" aria-live=\"polite\"></p>\n    <section id=\"lw-experiments\"><div class=\"lw-filters\"><label><span class=\"visually-hidden\">搜索实验</span><input id=\"lw-search\" type=\"search\" placeholder=\"搜索实验…\"></label><label><span class=\"visually-hidden\">Experiment type</span><select id=\"lw-filter\"><option value=\"\">全部实验</option><option value=\"replay\">含 3D 回放</option><option value=\"full\">完整动作评测</option><option value=\"pass\">含达标候选</option><option value=\"failed\">Unqualified candidates</option></select></label><span id=\"lw-count\" role=\"status\"></span></div><div id=\"lw-cards\" class=\"lw-cards\"></div></section>\n    <section id=\"lw-results\" hidden><div id=\"lw-candidates\" class=\"lw-candidates\"></div><div id=\"lw-full\" hidden></div><a class=\"lw-overview-link\" href=\"./results.html?robot=g1-simulation\">Results overview <span aria-hidden=\"true\">↗</span></a></section>\n    <section id=\"lw-replay\" hidden><div id=\"lw-replay-empty\" class=\"lw-empty\" hidden><span class=\"robo-glyph glyph-history\" aria-hidden=\"true\"></span><h3>暂无 3D 记录</h3><div id=\"lw-replay-help\" hidden>" +
      string(archive_help.val) +
      "</div><button id=\"lw-show-recordings\" type=\"button\" class=\"lw-primary\">选择含回放的实验 <span aria-hidden=\"true\">→</span></button></div><div id=\"lw-player\"></div></section>",
    ),
  )
  |> ignore
  call(parking, "append", [root]) |> ignore
  let el : V = v((id : V) => {
    call(root, "querySelector", [v("#lw-" + string(id))])
  })
  let shared : V = obj([
    ("embedded", v(true)),
    ("hostUrl", host_url),
    ("fetchImpl", fetch_impl),
    ("robotId", prop(prop(api_bindings, "dependency_3"), "RECORDED_ROBOT")),
  ])
  let candidates : V = invoke(
    prop(prop(api_bindings, "dependency_0"), "mountLearningExperiments"),
    [
      merge([
        obj([("root", invoke(el, [v("candidates")]))]),
        shared,
        obj([("onTrial", v((state : V) => invoke(remember, [state])))]),
      ]),
    ],
  )
  let replay : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "mountLearningReplay"),
    [
      merge([
        obj([("root", invoke(el, [v("player")]))]),
        shared,
        obj([
          ("loadViewer", load_viewer),
          ("onClip", v((state : V) => invoke(remember, [state]))),
        ]),
      ]),
    ],
  )
  let context : V = call(root, "querySelector", [v(".lw-context")])
  let mut experiments : V = sequence([])
  let mut replay_ids : V = sequence([])
  let mut selected_id : V = v("")
  let mut section : V = v("")
  let mut visible : V = v(false)
  let mut loaded : V = v(false)
  let mut pending_section : V = v("")
  let mut refreshing : V = v(false)
  let mut results_package : V = undef()
  let mut result_request : V = undef()
  let mut result_generation : V = v(0)
  let mut pending : V = call(global_value("Promise"), "resolve", [])
  let requested : V = make(global_value("URLSearchParams"), [
    prop(prop(window, "location"), "search"),
  ])
  let mut opening : V = if truthy(
      then_value(
        v(!truthy(opt(prop(prop(window, "history"), "state"), "moonroboView"))),
        () => call(requested, "get", [v("experiment")]),
      ),
    ) {
    obj([
      ("experimentId", call(requested, "get", [v("experiment")])),
      (
        "section",
        if truthy(
            call(sequence([v("results"), v("replay")]), "includes", [
              call(requested, "get", [v("view")]),
            ]),
          ) {
          call(requested, "get", [v("view")])
        } else {
          v("experiments")
        },
      ),
    ])
  } else {
    undef()
  }
  let mut view : V = undef()
  let mut restore_trial : V = v(false)
  let mut disposed : V = v(false)
  let mut layout_frame : V = v(0)
  let mut observed_header : V = undef()
  let mut observed_tabs : V = undef()
  remember = v((position : V) => {
    if truthy(
        fallback(
          fallback(fallback(v(!truthy(selected_id)), () => disposed), () =>
            refreshing),
          () => opening,
        ),
      ) {
      return undef()
    }
    call(global_value("Object"), "assign", [view, position]) |> ignore
    if truthy(visible) {
      call(window, "dispatchEvent", [
        make(prop(window, "CustomEvent"), [
          v("moonrobo:view-changed"),
          obj([
            (
              "detail",
              merge([
                obj([]),
                view,
                obj([("kind", v("g1")), ("section", section)]),
              ]),
            ),
          ]),
        ]),
      ])
      |> ignore
    }
    undef()
  })
  fn fit_first_screen() -> V {
    if truthy(layout_frame) {
      return undef()
    }
    ({
      layout_frame = call(window, "requestAnimationFrame", [
        v(() => {
          ({
            layout_frame = v(0)
            layout_frame
          })
          |> ignore
          let header : V = call(document, "querySelector", [
            v(".cockpit-header"),
          ])
          if truthy(header) {
            call(
              prop(prop(document, "documentElement"), "style"),
              "setProperty",
              [
                v("--cockpit-header-edge"),
                v(
                  string(
                    call(global_value("Math"), "ceil", [
                      combine(
                        prop(
                          call(header, "getBoundingClientRect", []),
                          "height",
                        ),
                        v(16),
                      ),
                    ]),
                  ) +
                  "px",
                ),
              ],
            )
            |> ignore
          }
          if truthy(
              fallback(v(!truthy(visible)), () => v(!same(section, v("replay")))),
            ) {
            return undef()
          }
          let stage : V = call(root, "querySelector", [v(".lr-stage")])
          let dock : V = call(root, "querySelector", [v(".lr-dock")])
          if truthy(
              fallback(
                v(
                  !truthy(
                    opt(
                      optional_method(stage, "getBoundingClientRect", []),
                      "height",
                    ),
                  ),
                ),
                () => {
                  v(
                    !truthy(
                      opt(
                        optional_method(dock, "getBoundingClientRect", []),
                        "height",
                      ),
                    ),
                  )
                },
              ),
            ) {
            return undef()
          }
          let top : V = combine(
            prop(call(stage, "getBoundingClientRect", []), "top"),
            prop(window, "scrollY"),
          )
          let viewport : V = fallback(
            opt(prop(window, "visualViewport"), "height"),
            () => prop(window, "innerHeight"),
          )
          let height : V = call(global_value("Math"), "max", [
            v(160),
            call(global_value("Math"), "floor", [
              v(
                number(viewport) -
                number(top) -
                number(prop(call(dock, "getBoundingClientRect", []), "height")) -
                20.0,
              ),
            ]),
          ])
          call(prop(root, "style"), "setProperty", [
            v("--replay-stage-height"),
            v(string(height) + "px"),
          ])
          |> ignore
          undef()
        }),
      ])
      layout_frame
    })
    |> ignore
    undef()
  }
  let layout_observer : V = make(prop(window, "ResizeObserver"), [
    v(fit_first_screen),
  ])
  call(layout_observer, "observe", [
    call(root, "querySelector", [v(".lr-selectors")]),
  ])
  |> ignore
  call(layout_observer, "observe", [
    call(root, "querySelector", [v(".lr-dock")]),
  ])
  |> ignore
  call(window, "addEventListener", [v("resize"), v(fit_first_screen)]) |> ignore
  optional_method(prop(window, "visualViewport"), "addEventListener", [
    v("resize"),
    v(fit_first_screen),
  ])
  |> ignore
  fn observe_navigation() -> V {
    let header : V = call(document, "querySelector", [v(".cockpit-header")])
    let tabs : V = call(document, "querySelector", [
      v(".cockpit-main > .workspace-tabs"),
    ])
    if truthy(v(!same(header, observed_header))) {
      if truthy(observed_header) {
        call(layout_observer, "unobserve", [observed_header]) |> ignore
      }
      if truthy(header) {
        call(layout_observer, "observe", [header]) |> ignore
      }
      ({
        observed_header = header
        observed_header
      })
      |> ignore
    }
    if truthy(v(!same(tabs, observed_tabs))) {
      if truthy(observed_tabs) {
        call(layout_observer, "unobserve", [observed_tabs]) |> ignore
      }
      if truthy(tabs) {
        call(layout_observer, "observe", [tabs]) |> ignore
      }
      ({
        observed_tabs = tabs
        observed_tabs
      })
      |> ignore
    }
    undef()
  }
  fn navigate(next : V) -> V {
    ({
      pending_section = next
      pending_section
    })
    |> ignore
    optional_method(
      call(document, "querySelector", [v("[data-workspace=\"data\"]")]),
      "click",
      [],
    )
    |> ignore
    let tab : V = call(document, "getElementById", [
      v("section-" + string(next)),
    ])
    if truthy(tab) {
      ({
        pending_section = v("")
        pending_section
      })
      |> ignore
      call(tab, "click", []) |> ignore
    }
    undef()
  }
  fn update_url() -> V {
    if truthy(
        fallback(
          fallback(
            fallback(v(!truthy(visible)), () => v(!truthy(selected_id))),
            () => opening,
          ),
          () => refreshing,
        ),
      ) {
      return undef()
    }
    let url : V = make(global_value("URL"), [
      prop(prop(prop(document, "defaultView"), "location"), "href"),
    ])
    call(prop(url, "searchParams"), "set", [v("experiment"), selected_id])
    |> ignore
    call(prop(url, "searchParams"), "set", [v("view"), section]) |> ignore
    call(prop(url, "searchParams"), "set", [
      v("robot"),
      prop(prop(api_bindings, "dependency_3"), "RECORDED_ROBOT"),
    ])
    |> ignore
    call(prop(window, "history"), "replaceState", [
      merge([
        obj([]),
        prop(prop(window, "history"), "state"),
        obj([("moonroboView", v(true))]),
      ]),
      v(""),
      url,
    ])
    |> ignore
    invoke(remember, []) |> ignore
    undef()
  }
  fn render_cards() -> V {
    let rows : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "filterExperiments"),
      [
        experiments,
        prop(invoke(el, [v("search")]), "value"),
        prop(invoke(el, [v("filter")]), "value"),
        replay_ids,
      ],
    )
    put(
      invoke(el, [v("count")]),
      "textContent",
      v(
        string(prop(rows, "length")) +
        " / " +
        string(prop(experiments, "length")),
      ),
    )
    |> ignore
    put(
      invoke(el, [v("cards")]),
      "innerHTML",
      fallback(
        call(
          call(rows, "map", [
            v((experiment : V) => {
              let id : V = prop(experiment, "experiment_id")
              let passing : V = prop(
                call(prop(experiment, "candidates"), "filter", [
                  v((c : V) => prop(c, "producer_qualified")),
                ]),
                "length",
              )
              let recorded : V = call(replay_ids, "includes", [id])
              return v(
                "<article class=\"lw-card" +
                string(
                  if truthy(v(same(id, selected_id))) {
                    v(" is-selected")
                  } else {
                    v("")
                  },
                ) +
                "\"><button class=\"lw-open\" type=\"button\" data-lw-experiment=\"" +
                string(invoke(escape.val, [id])) +
                "\" aria-label=\"查看 " +
                string(invoke(escape.val, [id])) +
                " 的结果\" " +
                string(
                  if truthy(v(same(id, selected_id))) {
                    v("aria-current=\"true\"")
                  } else {
                    v("")
                  },
                ) +
                "><span class=\"robo-glyph glyph-" +
                string(if truthy(recorded) { v("history") } else { v("flask") }) +
                "\" aria-hidden=\"true\"></span><span class=\"lw-name\" title=\"" +
                string(invoke(escape.val, [id])) +
                "\">" +
                string(
                  invoke(escape.val, [
                    fallback(lookup(titles.val, id), () => id),
                  ]),
                ) +
                "</span><span class=\"lw-recording\">" +
                string(if truthy(recorded) { v("3D") } else { v("") }) +
                "</span><span class=\"lw-outcome " +
                string(if truthy(passing) { v("is-pass") } else { v("") }) +
                "\">" +
                string(
                  if truthy(prop(prop(experiment, "candidates"), "length")) {
                    if truthy(passing) {
                      v(string(passing) + " 个记录达标")
                    } else {
                      v("未达标")
                    }
                  } else {
                    v("协议验证")
                  },
                ) +
                "</span><span class=\"lw-arrow\" aria-hidden=\"true\">↗</span></button></article>",
              )
            }),
          ]),
          "join",
          [v("")],
        ),
        () => {
          if truthy(prop(experiments, "length")) {
            v(
              "<div class=\"lw-empty\"><p>没有匹配的实验。试试其他关键词。</p><button type=\"button\" id=\"lw-reset\">Clear filters</button></div>",
            )
          } else {
            empty_registry.val
          }
        },
      ),
    )
    |> ignore
    undef()
  }
  fn load_results() -> V {
    promise(() => {
      if truthy(v(!truthy(result_request))) {
        ({
          result_request = call(
            invoke(
              v(() => {
                promise(() => {
                  let response : V = wait(() => {
                    invoke(fetch_impl, [
                      v("./results/smoke.json"),
                      obj([("method", v("GET"))]),
                    ])
                  })
                  if truthy(v(!truthy(prop(response, "ok")))) {
                    return @host.reject(
                      make(global_value("Error"), [
                        v("完整动作结果暂不可用，请刷新重试。"),
                      ]),
                    )
                  }
                  ({
                    results_package = invoke(
                      prop(prop(api_bindings, "dependency_2"), "inspectResults"),
                      [wait(() => call(response, "json", []))],
                    )
                    results_package
                  })
                  |> ignore
                  return results_package
                })
              }),
              [],
            ),
            "catch",
            [
              v((error_value : V) => {
                ({
                  result_request = absent
                  result_request
                })
                |> ignore
                return throw_value(error_value)
              }),
            ],
          )
          result_request
        })
        |> ignore
      }
      return result_request
    })
  }
  fn render_full_result() -> V {
    promise(() => {
      let token : V = {
        result_generation = combine(result_generation, v(1))
        result_generation
      }
      let id : V = selected_id
      @host.checked(() => {
        put(
          invoke(el, [v("full")]),
          "textContent",
          v("正在读取已封存的动作结果…"),
        )
      })
      |> ignore
      let attempted = wrap_async(() => {
        let data : V = wait(() => load_results())
        if truthy(
            fallback(v(!same(token, result_generation)), () => {
              v(!same(id, selected_id))
            }),
          ) {
          return undef()
        }
        let entry : V = @host.checked(() => {
          call(prop(data, "evaluations"), "find", [
            v((value : V) => v(same(prop(value, "experiment_id"), id))),
          ])
        })
        if truthy(v(!truthy(entry))) {
          @host.checked(() => {
            put(
              invoke(el, [v("full")]),
              "innerHTML",
              v(
                "<p class=\"lw-empty\">尚未导出这个实验的逐动作结果。</p>",
              ),
            )
          })
          |> ignore
          return undef()
        }
        let evaluation : V = @host.checked(() => {
          prop(
            invoke(prop(prop(api_bindings, "dependency_2"), "inspectResults"), [
              merge([
                obj([]),
                data,
                obj([("evaluation", prop(entry, "evaluation"))]),
              ]),
            ]),
            "evaluation",
          )
        })
        @host.checked(() => {
          put(
            invoke(el, [v("full")]),
            "innerHTML",
            v(
              "<div class=\"lw-metrics\"><article><strong>" +
              string(prop(evaluation, "n_failed")) +
              "<small> / " +
              string(prop(evaluation, "n_clips")) +
              "</small></strong><span>终止失败</span></article><article><strong>" +
              string(
                invoke(number_value.val, [prop(evaluation, "norm_return"), v(6)]),
              ) +
              "</strong><span>平均归一化回报</span></article><article><strong>" +
              string(
                prop(
                  call(prop(evaluation, "per_clip"), "filter", [
                    v((row : V) => prop(row, "completed_full_duration")),
                  ]),
                  "length",
                ),
              ) +
              "</strong><span>完整完成</span></article></div><div class=\"lw-filters\"><label>搜索动作<input id=\"lw-motion-search\" type=\"search\" placeholder=\"动作名称\"></label><label>动作类别<select id=\"lw-motion-group\"><option value=\"\">全部类别</option>" +
              string(
                call(
                  call(
                    sequence(
                      spread([
                        v(
                          call(global_value("Array"), "from", [
                            make(global_value("Set"), [
                              call(prop(evaluation, "per_clip"), "map", [
                                v((row : V) => {
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_2"),
                                      "motionGroup",
                                    ),
                                    [prop(row, "clip_id")],
                                  )
                                }),
                              ]),
                            ]),
                          ]),
                        ),
                      ]).cast(),
                    ),
                    "map",
                    [
                      v((group : V) => {
                        v(
                          "<option value=\"" +
                          string(invoke(escape.val, [group])) +
                          "\">" +
                          string(invoke(escape.val, [group])) +
                          "</option>",
                        )
                      }),
                    ],
                  ),
                  "join",
                  [v("")],
                ),
              ) +
              "</select></label><span id=\"lw-motion-count\" role=\"status\"></span></div><div id=\"lw-motions\" class=\"lw-motions\"></div><details class=\"lw-source\"><summary>数据来源</summary><p>封存结果 · " +
              string(invoke(escape.val, [prop(data, "checked_at")])) +
              " · 本次只读 smoke</p><a href=\"./results/" +
              string(
                invoke(global_value("encodeURIComponent"), [prop(entry, "file")]),
              ) +
              "\" download>下载完整评测 JSON ↓</a></details>",
            ),
          )
        })
        |> ignore
        let render : V = v(() => {
          let query : V = call(
            call(
              prop(invoke(el, [v("motion-search")]), "value"),
              "toLowerCase",
              [],
            ),
            "trim",
            [],
          )
          let group : V = prop(invoke(el, [v("motion-group")]), "value")
          let rows : V = call(prop(evaluation, "per_clip"), "filter", [
            v((row : V) => {
              then_value(
                call(
                  call(prop(row, "clip_id"), "toLowerCase", []),
                  "includes",
                  [query],
                ),
                () => {
                  fallback(v(!truthy(group)), () => {
                    v(
                      same(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_2"),
                            "motionGroup",
                          ),
                          [prop(row, "clip_id")],
                        ),
                        group,
                      ),
                    )
                  })
                },
              )
            }),
          ])
          put(
            invoke(el, [v("motion-count")]),
            "textContent",
            v(
              string(prop(rows, "length")) +
              " / " +
              string(prop(evaluation, "n_clips")) +
              " 条动作",
            ),
          )
          |> ignore
          put(
            invoke(el, [v("motions")]),
            "innerHTML",
            fallback(
              call(
                call(rows, "map", [
                  v((row : V) => {
                    let rmse : V = fallback(
                      opt(prop(row, "strict_tracking"), "rmse"),
                      () => obj([]),
                    )
                    return v(
                      "<details class=\"lw-motion\"><summary><strong>" +
                      string(invoke(escape.val, [prop(row, "clip_id")])) +
                      "</strong><span>" +
                      string(
                        invoke(number_value.val, [
                          v(number(prop(row, "executed_steps")) * 0.02),
                          v(2),
                        ]),
                      ) +
                      " / " +
                      string(
                        invoke(number_value.val, [
                          v(number(prop(row, "expected_steps")) * 0.02),
                          v(2),
                        ]),
                      ) +
                      " s</span><span class=\"" +
                      string(
                        if truthy(prop(row, "failed")) {
                          v("le-failed")
                        } else {
                          v("le-reported-pass")
                        },
                      ) +
                      "\">" +
                      string(
                        if truthy(prop(row, "failed")) {
                          v("终止失败")
                        } else {
                          v("未触发终止")
                        },
                      ) +
                      "</span><span aria-hidden=\"true\">＋</span></summary><dl><dt>归一化回报</dt><dd>" +
                      string(
                        invoke(number_value.val, [
                          prop(row, "normalized_return"),
                          v(6),
                        ]),
                      ) +
                      "</dd><dt>关节误差</dt><dd>" +
                      string(
                        invoke(number_value.val, [
                          prop(rmse, "joint_rmse_rad"),
                          v(4),
                        ]),
                      ) +
                      " rad</dd><dt>身体位置误差</dt><dd>" +
                      string(
                        invoke(number_value.val, [
                          prop(rmse, "body_position_rmse_m"),
                          v(4),
                        ]),
                      ) +
                      " m</dd><dt>根部位置误差</dt><dd>" +
                      string(
                        invoke(number_value.val, [
                          prop(rmse, "root_position_rmse_m"),
                          v(4),
                        ]),
                      ) +
                      " m</dd><dt>根部角度误差</dt><dd>" +
                      string(
                        invoke(number_value.val, [
                          prop(rmse, "root_orientation_rmse_rad"),
                          v(4),
                        ]),
                      ) +
                      " rad</dd></dl></details>",
                    )
                  }),
                ]),
                "join",
                [v("")],
              ),
              () => v("<p class=\"lw-empty\">没有匹配的动作。</p>"),
            ),
          )
          |> ignore
          undef()
        })
        @host.checked(() => {
          call(invoke(el, [v("motion-search")]), "addEventListener", [
            v("input"),
            render,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(invoke(el, [v("motion-group")]), "addEventListener", [
            v("change"),
            render,
          ])
        })
        |> ignore
        @host.checked(() => invoke(render, [])) |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          if truthy(v(same(token, result_generation))) {
            @host.checked(() => {
              put(
                invoke(el, [v("full")]),
                "textContent",
                prop(error_value, "message"),
              )
            })
            |> ignore
          }
        }
      }
      undef()
    })
  }
  fn activate_section() -> V {
    let available : V = call(replay_ids, "includes", [selected_id])
    let selectors : V = call(root, "querySelector", [v(".lr-selectors")])
    let refresh_parent : V = if truthy(v(same(section, v("experiments")))) {
      call(invoke(el, [v("experiments")]), "querySelector", [v(".lw-filters")])
    } else {
      context
    }
    if truthy(
        v(!same(prop(invoke(el, [v("refresh")]), "parentNode"), refresh_parent)),
      ) {
      call(refresh_parent, "append", [invoke(el, [v("refresh")])]) |> ignore
    }
    if truthy(then_value(v(same(section, v("replay"))), () => available)) {
      if truthy(v(!same(prop(context, "parentNode"), selectors))) {
        call(selectors, "prepend", [context]) |> ignore
      }
    } else if truthy(v(!same(prop(context, "parentNode"), root))) {
      call(root, "insertBefore", [context, invoke(el, [v("status")])]) |> ignore
    }
    put(
      invoke(el, [v("replay-empty")]),
      "hidden",
      fallback(available, () => refreshing),
    )
    |> ignore
    put(
      invoke(el, [v("show-recordings")]),
      "hidden",
      v(!truthy(prop(replay_ids, "length"))),
    )
    |> ignore
    put(
      invoke(el, [v("replay-help")]),
      "hidden",
      invoke(global_value("Boolean"), [prop(replay_ids, "length")]),
    )
    |> ignore
    put(invoke(el, [v("player")]), "hidden", v(!truthy(available))) |> ignore
    call(replay, "setActive", [
      then_value(then_value(visible, () => v(same(section, v("replay")))), () =>
        available),
    ])
    |> ignore
    if truthy(
        then_value(then_value(visible, () => v(!truthy(refreshing))), () => {
          v(!truthy(opening))
        }),
      ) {
      if truthy(then_value(v(same(section, v("replay"))), () => available)) {
        ({
          pending = call(replay, "selectExperiment", [
            selected_id,
            if truthy(prop(view, "clipId")) {
              view
            } else {
              undef()
            },
          ])
          pending
        })
        |> ignore
      }
      if truthy(then_value(v(same(section, v("results"))), () => restore_trial)) {
        ({
          restore_trial = v(false)
          restore_trial
        })
        |> ignore
        ({
          pending = call(candidates, "restoreTrial", [view])
          pending
        })
        |> ignore
      }
    }
    fit_first_screen() |> ignore
    undef()
  }
  select_experiment = v((id : V, saved : V) => {
    let experiment : V = call(experiments, "find", [
      v((value : V) => v(same(prop(value, "experiment_id"), id))),
    ])
    if truthy(
        fallback(
          fallback(v(!truthy(experiment)), () => v(same(id, selected_id))),
          () => refreshing,
        ),
      ) {
      return undef()
    }
    call(replay, "selectExperiment", [v("")]) |> ignore
    ({
      opening = undef()
      opening
    })
    |> ignore
    ({
      view = merge([obj([]), saved, obj([("experimentId", id)])])
      view
    })
    |> ignore
    ({
      restore_trial = v(exists(prop(view, "seed")))
      restore_trial
    })
    |> ignore
    put(prop(invoke(el, [v("status")]), "dataset"), "error", v("false"))
    |> ignore
    put(
      invoke(el, [v("status")]),
      "textContent",
      v(
        "本地服务已连接 · " +
        string(prop(experiments, "length")) +
        " 个实验 · " +
        string(prop(replay_ids, "length")) +
        " 个含 3D 回放",
      ),
    )
    |> ignore
    ({
      selected_id = id
      selected_id
    })
    |> ignore
    ({
      result_generation = combine(result_generation, v(1))
      result_generation
    })
    |> ignore
    call(window, "dispatchEvent", [
      make(prop(window, "CustomEvent"), [
        v("moonrobo:experiment-selected"),
        obj([("detail", obj([("experimentId", id)]))]),
      ]),
    ])
    |> ignore
    put(invoke(el, [v("experiment")]), "value", id) |> ignore
    call(candidates, "selectExperiment", [id]) |> ignore
    let full : V = v(same(prop(prop(experiment, "candidates"), "length"), v(0)))
    put(invoke(el, [v("candidates")]), "hidden", full) |> ignore
    put(invoke(el, [v("full")]), "hidden", v(!truthy(full))) |> ignore
    if truthy(full) {
      ({
        pending = render_full_result()
        pending
      })
      |> ignore
    }
    if truthy(then_value(restore_trial, () => full)) {
      put(prop(invoke(el, [v("status")]), "dataset"), "error", v("true"))
      |> ignore
      put(
        invoke(el, [v("status")]),
        "textContent",
        v(
          "This experiment no longer lists the saved candidate. Choose another experiment.",
        ),
      )
      |> ignore
      ({
        restore_trial = v(false)
        restore_trial
      })
      |> ignore
    } else if truthy(
        then_value(prop(view, "clipId"), () => {
          v(!truthy(call(replay_ids, "includes", [id])))
        }),
      ) {
      put(prop(invoke(el, [v("status")]), "dataset"), "error", v("true"))
      |> ignore
      put(
        invoke(el, [v("status")]),
        "textContent",
        v(
          "This experiment no longer has the saved 3D recording. Choose another experiment.",
        ),
      )
      |> ignore
    }
    render_cards() |> ignore
    activate_section() |> ignore
    if truthy(fallback(saved, () => v(!same(section, v("experiments"))))) {
      update_url() |> ignore
    }
    undef()
  })
  fn refresh() -> V {
    promise(() => {
      if truthy(refreshing) {
        return undef()
      }
      @host.checked(() => call(replay, "pause", [])) |> ignore
      @host.checked(() => {
        refreshing = v(true)
        refreshing
      })
      |> ignore
      @host.checked(() => put(invoke(el, [v("refresh")]), "disabled", v(true)))
      |> ignore
      @host.checked(() => {
        put(invoke(el, [v("experiment")]), "disabled", v(true))
      })
      |> ignore
      @host.checked(() => {
        put(prop(invoke(el, [v("status")]), "dataset"), "loading", v("true"))
      })
      |> ignore
      @host.checked(() => {
        put(prop(invoke(el, [v("status")]), "dataset"), "error", v("false"))
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el, [v("status")]),
          "textContent",
          v("正在连接本地实验…"),
        )
      })
      |> ignore
      let registry : V = wait(() => call(candidates, "refresh", []))
      if truthy(disposed) {
        return undef()
      }
      @host.checked(() => {
        refreshing = v(false)
        refreshing
      })
      |> ignore
      @host.checked(() => put(invoke(el, [v("refresh")]), "disabled", v(false)))
      |> ignore
      @host.checked(() => {
        put(prop(invoke(el, [v("status")]), "dataset"), "loading", v("false"))
      })
      |> ignore
      if truthy(v(!truthy(registry))) {
        if truthy(opening) {
          @host.checked(() => {
            experiments = sequence([])
            experiments
          })
          |> ignore
          @host.checked(() => {
            replay_ids = sequence([])
            replay_ids
          })
          |> ignore
          @host.checked(() => {
            put(invoke(el, [v("count")]), "textContent", v(""))
          })
          |> ignore
        }
        @host.checked(() => {
          put(
            invoke(el, [v("experiment")]),
            "disabled",
            v(!truthy(prop(experiments, "length"))),
          )
        })
        |> ignore
        if truthy(v(!truthy(prop(experiments, "length")))) {
          @host.checked(() => {
            call(invoke(el, [v("cards")]), "replaceChildren", [])
          })
          |> ignore
          @host.checked(() => {
            put(invoke(el, [v("show-recordings")]), "hidden", v(true))
          })
          |> ignore
          @host.checked(() => {
            call(invoke(el, [v("experiment")]), "replaceChildren", [])
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(el, [v("search")]),
              "disabled",
              put(invoke(el, [v("filter")]), "disabled", v(true)),
            )
          })
          |> ignore
        }
        @host.checked(() => {
          put(prop(invoke(el, [v("status")]), "dataset"), "error", v("true"))
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(el, [v("status")]),
            "textContent",
            v(
              "实验服务暂不可用。已打开的回放可继续查看，点击刷新重试。",
            ),
          )
        })
        |> ignore
        return undef()
      }
      @host.checked(() => {
        experiments = call(
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  prop(registry, "experiments"),
                ]),
              ),
            ]).cast(),
          ),
          "sort",
          [
            v((a : V, b : V) => {
              fallback(
                v(
                  number(
                    invoke(global_value("Number"), [
                      call(prop(registry, "replayIds"), "includes", [
                        prop(b, "experiment_id"),
                      ]),
                    ]),
                  ) -
                  number(
                    invoke(global_value("Number"), [
                      call(prop(registry, "replayIds"), "includes", [
                        prop(a, "experiment_id"),
                      ]),
                    ]),
                  ),
                ),
                () => {
                  call(prop(a, "experiment_id"), "localeCompare", [
                    prop(b, "experiment_id"),
                  ])
                },
              )
            }),
          ],
        )
        experiments
      })
      |> ignore
      @host.checked(() => {
        replay_ids = call(prop(registry, "replayIds"), "filter", [
          v((id : V) => {
            call(experiments, "some", [
              v((value : V) => v(same(prop(value, "experiment_id"), id))),
            ])
          }),
        ])
        replay_ids
      })
      |> ignore
      @host.checked(() => {
        call(
          invoke(el, [v("experiment")]),
          "replaceChildren",
          spread([
            v(
              call(global_value("Array"), "from", [
                call(experiments, "map", [
                  v((value : V) => {
                    let option : V = call(document, "createElement", [
                      v("option"),
                    ])
                    put(option, "value", prop(value, "experiment_id")) |> ignore
                    put(
                      option,
                      "textContent",
                      fallback(
                        optional_method(
                          optional_method(
                            lookup(titles.val, prop(value, "experiment_id")),
                            "replace",
                            [v("参考动作 · "), v("")],
                          ),
                          "replace",
                          [v("SuperMimic · "), v("")],
                        ),
                        () => prop(value, "experiment_id"),
                      ),
                    )
                    |> ignore
                    return option
                  }),
                ]),
              ]),
            ),
          ]).cast(),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el, [v("experiment")]),
          "disabled",
          v(!truthy(prop(experiments, "length"))),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el, [v("search")]),
          "disabled",
          put(
            invoke(el, [v("filter")]),
            "disabled",
            v(!truthy(prop(experiments, "length"))),
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          call(invoke(el, [v("results")]), "querySelector", [
            v(":scope > .lw-overview-link"),
          ]),
          "hidden",
          v(!truthy(prop(experiments, "length"))),
        )
      })
      |> ignore
      let saved : V = fallback(opening, () => view)
      let next : V = fallback(opt(saved, "experimentId"), () => {
        opt(lookup(experiments, v(0)), "experiment_id")
      })
      @host.checked(() => {
        selected_id = v("")
        selected_id
      })
      |> ignore
      if truthy(
          @host.checked(() => {
            then_value(next, () => {
              v(
                same(
                  prop(
                    call(experiments, "filter", [
                      v((value : V) => {
                        v(same(prop(value, "experiment_id"), next))
                      }),
                    ]),
                    "length",
                  ),
                  v(1),
                ),
              )
            })
          }),
        ) {
        @host.checked(() => invoke(select_experiment, [next, saved])) |> ignore
      } else {
        ({
          result_generation = combine(result_generation, v(1))
          result_generation
        })
        |> ignore
        @host.checked(() => call(replay, "selectExperiment", [v("")])) |> ignore
        if truthy(prop(experiments, "length")) {
          @host.checked(() => {
            put(invoke(el, [v("experiment")]), "selectedIndex", v(-1.0))
          })
          |> ignore
        } else {
          @host.checked(() => {
            put(
              invoke(el, [v("experiment")]),
              "innerHTML",
              v("<option value=\"\">No experiments for this robot</option>"),
            )
          })
          |> ignore
        }
        @host.checked(() => put(invoke(el, [v("status")]), "textContent", v("")))
        |> ignore
        @host.checked(() => {
          put(invoke(el, [v("candidates")]), "hidden", v(true))
        })
        |> ignore
        @host.checked(() => put(invoke(el, [v("full")]), "hidden", v(false)))
        |> ignore
        @host.checked(() => {
          put(
            invoke(el, [v("full")]),
            "innerHTML",
            if truthy(prop(experiments, "length")) {
              v("")
            } else {
              empty_registry.val
            },
          )
        })
        |> ignore
        if truthy(saved) {
          @host.checked(() => {
            opening = saved
            opening
          })
          |> ignore
          @host.checked(() => {
            put(prop(invoke(el, [v("status")]), "dataset"), "error", v("true"))
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(el, [v("status")]),
              "innerHTML",
              v(
                "<span>The requested experiment is unavailable in this RoboBook. Choose an experiment or refresh.</span> <code class=\"lw-id\" translate=\"no\"></code>",
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              call(invoke(el, [v("status")]), "querySelector", [v("code")]),
              "textContent",
              prop(saved, "experimentId"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(el, [v("search")]),
              "value",
              put(invoke(el, [v("filter")]), "value", v("")),
            )
          })
          |> ignore
          if truthy(
              then_value(visible, () => v(!same(section, v("experiments")))),
            ) {
            @host.checked(() => navigate(v("experiments"))) |> ignore
          }
        }
        @host.checked(() => render_cards()) |> ignore
        @host.checked(() => activate_section()) |> ignore
      }
      undef()
    })
  }
  fn sync() -> V {
    observe_navigation() |> ignore
    let slot : V = call(app, "querySelector", [v("[data-learning-section]")])
    if truthy(pending_section) {
      let tab : V = call(document, "getElementById", [
        v("section-" + string(pending_section)),
      ])
      if truthy(tab) {
        ({
          pending_section = v("")
          pending_section
        })
        |> ignore
        if truthy(
            v(!same(call(tab, "getAttribute", [v("aria-selected")]), v("true"))),
          ) {
          call(tab, "click", []) |> ignore
          return undef()
        }
      }
    }
    let was_visible : V = visible
    if truthy(then_value(was_visible, () => v(!truthy(slot)))) {
      call(replay, "setActive", [v(false)]) |> ignore
    }
    ({
      visible = invoke(global_value("Boolean"), [slot])
      visible
    })
    |> ignore
    if truthy(v(!truthy(slot))) {
      if truthy(v(!same(prop(root, "parentNode"), parking))) {
        call(parking, "append", [root]) |> ignore
      }
      return undef()
    }
    let changed : V = fallback(v(!truthy(was_visible)), () => {
      v(!same(prop(prop(slot, "dataset"), "learningSection"), section))
    })
    if truthy(v(!same(prop(root, "parentNode"), slot))) {
      call(slot, "append", [root]) |> ignore
    }
    let next : V = prop(prop(slot, "dataset"), "learningSection")
    if truthy(v(!same(next, section))) {
      ({
        section = next
        section
      })
      |> ignore
      put(prop(root, "dataset"), "section", section) |> ignore
      for
        name in entries(sequence([v("experiments"), v("results"), v("replay")])) {
        put(invoke(el, [name]), "hidden", v(!same(name, section))) |> ignore
      }
      update_url() |> ignore
    }
    if truthy(then_value(v(!truthy(loaded)), () => v(!truthy(refreshing)))) {
      ({
        loaded = v(true)
        loaded
      })
      |> ignore
      ({
        pending = refresh()
        pending
      })
      |> ignore
    }
    if truthy(changed) {
      call(window, "scrollTo", [v(0), v(0)]) |> ignore
      activate_section() |> ignore
    }
    undef()
  }
  let observer : V = make(
    prop(prop(document, "defaultView"), "MutationObserver"),
    [v(sync)],
  )
  call(observer, "observe", [
    app,
    obj([
      ("childList", v(true)),
      ("subtree", v(true)),
      ("attributes", v(true)),
      ("attributeFilter", sequence([v("data-learning-section")])),
    ]),
  ])
  |> ignore
  call(root, "addEventListener", [
    v("click"),
    v((event : V) => {
      let selection : V = call(prop(event, "target"), "closest", [
        v("[data-lw-experiment]"),
      ])
      if truthy(selection) {
        invoke(select_experiment, [
          prop(prop(selection, "dataset"), "lwExperiment"),
        ])
        |> ignore
        navigate(v("results")) |> ignore
      }
      let next : V = call(prop(event, "target"), "closest", [v("[data-lw-go]")])
      if truthy(next) {
        navigate(prop(prop(next, "dataset"), "lwGo")) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("experiment")]), "addEventListener", [
    v("change"),
    v(() => {
      invoke(select_experiment, [prop(invoke(el, [v("experiment")]), "value")])
    }),
  ])
  |> ignore
  call(invoke(el, [v("refresh")]), "addEventListener", [
    v("click"),
    v(() => {
      ({
        pending = refresh()
        pending
      })
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("cards")]), "addEventListener", [
    v("click"),
    v((event : V) => {
      if truthy(v(!same(prop(prop(event, "target"), "id"), v("lw-reset")))) {
        return undef()
      }
      put(
        invoke(el, [v("search")]),
        "value",
        put(invoke(el, [v("filter")]), "value", v("")),
      )
      |> ignore
      render_cards() |> ignore
      call(invoke(el, [v("search")]), "focus", []) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("search")]), "addEventListener", [
    v("input"),
    v(render_cards),
  ])
  |> ignore
  call(invoke(el, [v("filter")]), "addEventListener", [
    v("change"),
    v(render_cards),
  ])
  |> ignore
  call(invoke(el, [v("show-recordings")]), "addEventListener", [
    v("click"),
    v(() => {
      put(invoke(el, [v("filter")]), "value", v("replay")) |> ignore
      put(invoke(el, [v("search")]), "value", v("")) |> ignore
      render_cards() |> ignore
      navigate(v("experiments")) |> ignore
      undef()
    }),
  ])
  |> ignore
  fn open_experiments(event : V) -> V {
    if truthy(
        optional_method(prop(event, "target"), "closest", [
          v("[data-open-learning-experiments]"),
        ]),
      ) {
      navigate(v("experiments")) |> ignore
    }
    undef()
  }
  fn reopen(event : V) -> V {
    let saved : V = prop(event, "detail")
    if truthy(
        fallback(
          fallback(v(!same(opt(saved, "kind"), v("g1"))), () => {
            v(!truthy(prop(saved, "experimentId")))
          }),
          () => {
            v(
              !truthy(
                call(
                  sequence([v("experiments"), v("results"), v("replay")]),
                  "includes",
                  [prop(saved, "section")],
                ),
              ),
            )
          },
        ),
      ) {
      return undef()
    }
    ({
      opening = saved
      opening
    })
    |> ignore
    if truthy(v(!truthy(refreshing))) {
      ({
        loaded = v(false)
        loaded
      })
      |> ignore
    }
    ({
      selected_id = v("")
      selected_id
    })
    |> ignore
    ({
      result_generation = combine(result_generation, v(1))
      result_generation
    })
    |> ignore
    call(replay, "selectExperiment", [v("")]) |> ignore
    put(
      invoke(el, [v("full")]),
      "hidden",
      put(invoke(el, [v("candidates")]), "hidden", v(true)),
    )
    |> ignore
    navigate(prop(saved, "section")) |> ignore
    sync() |> ignore
    undef()
  }
  call(document, "addEventListener", [v("click"), v(open_experiments)])
  |> ignore
  call(window, "addEventListener", [v("moonrobo:reopen-view"), v(reopen)])
  |> ignore
  if truthy(opening) {
    navigate(prop(opening, "section")) |> ignore
  }
  sync() |> ignore
  return obj([
    (
      "whenIdle",
      v(() => {
        promise(() => {
          wait(() => pending) |> ignore
          wait(() => {
            call(global_value("Promise"), "all", [
              sequence([
                call(candidates, "whenIdle", []),
                call(replay, "whenIdle", []),
              ]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ),
    (
      "dispose",
      v(() => {
        ({
          disposed = v(true)
          disposed
        })
        |> ignore
        call(document, "removeEventListener", [v("click"), v(open_experiments)])
        |> ignore
        call(window, "removeEventListener", [
          v("moonrobo:reopen-view"),
          v(reopen),
        ])
        |> ignore
        call(observer, "disconnect", []) |> ignore
        call(layout_observer, "disconnect", []) |> ignore
        call(window, "removeEventListener", [v("resize"), v(fit_first_screen)])
        |> ignore
        optional_method(prop(window, "visualViewport"), "removeEventListener", [
          v("resize"),
          v(fit_first_screen),
        ])
        |> ignore
        if truthy(layout_frame) {
          call(window, "cancelAnimationFrame", [layout_frame]) |> ignore
        }
        call(replay, "dispose", []) |> ignore
        call(root, "remove", []) |> ignore
        undef()
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  escape.val = v((value : V) => {
    call(invoke(global_value("String"), [value]), "replace", [
      make(global_value("RegExp"), [v("[&<>\"']"), v("g")]),
      v((c : V) => {
        lookup(
          obj([
            ("&", v("&amp;")),
            ("<", v("&lt;")),
            (">", v("&gt;")),
            ("\"", v("&quot;")),
            ("'", v("&#39;")),
          ]),
          c,
        )
      }),
    ])
  })
  number_value.val = v((value : V, arg_1 : V) => {
    let digits : V = default_value(arg_1, () => v(3))
    if truthy(call(global_value("Number"), "isFinite", [value])) {
      call(value, "toFixed", [digits])
    } else {
      v("未记录")
    }
  })
  titles.val = obj([
    ("reference-joint-initialization", v("参考动作 · 关节初始化")),
    (
      "reference-feedforward-initialization",
      v("参考动作 · 前馈初始化"),
    ),
    ("supermimic-aligned-smoke", v("SuperMimic · 对齐验证")),
    ("supermimic-smc-protocol-check", v("SuperMimic · SMC 协议验证")),
  ])
  archive_help.val = v(
    "<p>Open a research RoboBook with G1 experiments, then refresh.</p><a class=\"lw-overview-link\" href=\"./results.html?robot=g1-simulation&amp;archive=1\">View archived G1 example</a>",
  )
  empty_registry.val = v(
    "<div class=\"lw-empty\"><h3>No G1 experiments in this RoboBook</h3>" +
    string(archive_help.val) +
    "</div>",
  )
  obj([
    ("validateG1View", v(validate_g1_view)),
    ("mountLearningWorkspace", v(mount_learning_workspace)),
  ])
}
