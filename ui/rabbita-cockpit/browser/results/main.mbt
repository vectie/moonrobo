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
  optional_method,
  wait,
  promise,
  scalar,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let el : Ref[V] = Ref(undef())

///|
let escape : Ref[V] = Ref(undef())

///|
let number_value : Ref[V] = Ref(undef())

///|
let integer : Ref[V] = Ref(undef())

///|
let data : Ref[V] = Ref(undef())

///|
let active_evaluation : Ref[V] = Ref(undef())

///|
let experiments : Ref[V] = Ref(undef())

///|
let replay_ids : Ref[V] = Ref(undef())

///|
let replay_controller : Ref[V] = Ref(undef())

///|
let focused_opener : Ref[V] = Ref(undef())

///|
let archive : Ref[V] = Ref(undef())

///|
fn activate(group : V, selected : V) -> V {
  for tab in entries(call(group, "querySelectorAll", [v("[role=\"tab\"]")])) {
    let active : V = v(same(tab, selected))
    call(tab, "setAttribute", [
      v("aria-selected"),
      invoke(global_value("String"), [active]),
    ])
    |> ignore
    put(tab, "tabIndex", if truthy(active) { v(0) } else { v(-1.0) }) |> ignore
    put(
      invoke(el.val, [call(tab, "getAttribute", [v("aria-controls")])]),
      "hidden",
      v(!truthy(active)),
    )
    |> ignore
  }
  undef()
}

///|
fn navigate(arg_0 : V) -> V {
  let hash : V = default_value(arg_0, () => {
    prop(global_value("location"), "hash")
  })
  let name : V = fallback(call(hash, "slice", [v(1)]), () => v("overview"))
  let paper : V = v(same(name, v("paper")))
  activate(
    call(global_value("document"), "querySelector", [v(".source-tabs")]),
    invoke(el.val, [
      if truthy(paper) {
        v("source-paper")
      } else {
        v("source-local")
      },
    ]),
  )
  |> ignore
  if truthy(paper) {
    if truthy(
        v(
          !truthy(
            call(invoke(el.val, [v("paper-frame")]), "getAttribute", [v("src")]),
          ),
        ),
      ) {
      put(
        invoke(el.val, [v("paper-frame")]),
        "src",
        prop(prop(invoke(el.val, [v("paper-frame")]), "dataset"), "src"),
      )
      |> ignore
    }
  } else {
    call(invoke(el.val, [v("paper-frame")]), "removeAttribute", [v("src")])
    |> ignore
    let section : V = if truthy(
        call(
          sequence([v("motions"), v("experiments"), v("method")]),
          "includes",
          [name],
        ),
      ) {
      name
    } else {
      v("overview")
    }
    activate(
      call(global_value("document"), "querySelector", [v(".section-tabs")]),
      invoke(el.val, [v("tab-" + string(section))]),
    )
    |> ignore
  }
  let showing_replay : V = then_value(
    then_value(v(!truthy(archive.val)), () => v(!truthy(paper))),
    () => v(!truthy(prop(invoke(el.val, [v("overview")]), "hidden"))),
  )
  put(invoke(el.val, [v("replay-shell")]), "open", showing_replay) |> ignore
  if truthy(v(!truthy(showing_replay))) {
    optional_method(replay_controller.val, "pause", []) |> ignore
  }
  if truthy(v(same(name, v("replay")))) {
    call(invoke(el.val, [v("replay")]), "scrollIntoView", [
      obj([("block", v("start"))]),
    ])
    |> ignore
  } else {
    call(global_value("window"), "scrollTo", [v(0), v(0)]) |> ignore
  }
  undef()
}

///|
fn show_dialog(id : V, opener : V) -> V {
  ({
    focused_opener.val = opener
    focused_opener.val
  })
  |> ignore
  call(invoke(el.val, [id]), "showModal", []) |> ignore
  undef()
}

///|
fn render_motions() -> V {
  let query : V = call(
    call(prop(invoke(el.val, [v("motion-search")]), "value"), "toLowerCase", []),
    "trim",
    [],
  )
  let group : V = prop(invoke(el.val, [v("motion-group")]), "value")
  let rows : V = call(prop(active_evaluation.val, "per_clip"), "filter", [
    v((row : V) => {
      then_value(
        call(call(prop(row, "clip_id"), "toLowerCase", []), "includes", [query]),
        () => {
          fallback(v(!truthy(group)), () => {
            v(
              same(
                invoke(
                  prop(prop(api_bindings, "dependency_2"), "motionGroup"),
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
    invoke(el.val, [v("motion-count")]),
    "textContent",
    v(
      string(prop(rows, "length")) +
      " / " +
      string(prop(active_evaluation.val, "n_clips")) +
      " 条动作",
    ),
  )
  |> ignore
  put(
    invoke(el.val, [v("motion-rows")]),
    "innerHTML",
    fallback(
      call(
        call(rows, "map", [
          v((row : V) => {
            v(
              "<tr><td>" +
              string(invoke(escape.val, [prop(row, "clip_id")])) +
              "</td><td>" +
              string(
                invoke(number_value.val, [prop(row, "normalized_return"), v(6)]),
              ) +
              "</td><td>" +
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
              " s</td><td><span class=\"" +
              string(
                if truthy(prop(row, "failed")) {
                  v("fail")
                } else {
                  v("pass")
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
              "</span></td><td><button data-motion=\"" +
              string(invoke(escape.val, [prop(row, "clip_id")])) +
              "\" aria-label=\"查看 " +
              string(invoke(escape.val, [prop(row, "clip_id")])) +
              " 的详情\">详情 ↗</button></td></tr>",
            )
          }),
        ]),
        "join",
        [v("")],
      ),
      () => v("<tr><td colspan=\"5\">没有匹配的动作。</td></tr>"),
    ),
  )
  |> ignore
  undef()
}

///|
fn render_evaluation() -> V {
  let entry : V = fallback(
    call(prop(data.val, "evaluations"), "find", [
      v((value : V) => {
        v(
          same(
            prop(value, "experiment_id"),
            prop(invoke(el.val, [v("motion-evaluation")]), "value"),
          ),
        )
      }),
    ]),
    () => lookup(prop(data.val, "evaluations"), v(0)),
  )
  ({
    active_evaluation.val = prop(entry, "evaluation")
    active_evaluation.val
  })
  |> ignore
  let evaluation : V = active_evaluation.val
  put(
    invoke(el.val, [v("evaluation-download")]),
    "href",
    v("./results/" + string(prop(entry, "file"))),
  )
  |> ignore
  put(
    invoke(el.val, [v("motion-summary")]),
    "innerHTML",
    v(
      "<div><strong>" +
      string(prop(evaluation, "n_failed")) +
      " / " +
      string(prop(evaluation, "n_clips")) +
      "</strong><span>终止失败</span></div><div><strong>" +
      string(invoke(number_value.val, [prop(evaluation, "norm_return"), v(6)])) +
      "</strong><span>平均归一化回报</span></div><div><strong>" +
      string(
        prop(
          call(prop(evaluation, "per_clip"), "filter", [
            v((c : V) => prop(c, "completed_full_duration")),
          ]),
          "length",
        ),
      ) +
      "</strong><span>完整完成</span></div>",
    ),
  )
  |> ignore
  let groups : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "failureGroups"),
    [prop(evaluation, "per_clip")],
  )
  put(
    invoke(el.val, [v("failure-chart")]),
    "innerHTML",
    call(
      call(groups, "map", [
        v((group : V) => {
          v(
            "<div class=\"failure-row\"><span>" +
            string(invoke(escape.val, [prop(group, "name")])) +
            "</span><div class=\"failure-bar\"><i style=\"width:" +
            string(
              v(
                number(prop(group, "failed")) /
                number(
                  call(
                    global_value("Math"),
                    "max",
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          call(groups, "map", [v((g : V) => prop(g, "count"))]),
                        ]),
                      ),
                    ]).cast(),
                  ),
                ) *
                100.0,
              ),
            ) +
            "%\"></i></div><span>" +
            string(prop(group, "failed")) +
            "/" +
            string(prop(group, "count")) +
            "</span></div>",
          )
        }),
      ]),
      "join",
      [v("")],
    ),
  )
  |> ignore
  put(
    invoke(el.val, [v("motion-group")]),
    "innerHTML",
    v("<option value=\"\">全部类别</option>"),
  )
  |> ignore
  for group in entries(groups) {
    let option : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(option, "value", prop(group, "name")) |> ignore
    put(option, "textContent", prop(group, "name")) |> ignore
    call(invoke(el.val, [v("motion-group")]), "append", [option]) |> ignore
  }
  render_motions() |> ignore
  undef()
}

///|
fn render_experiments() -> V {
  let filtered : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "filterExperiments"),
    [
      experiments.val,
      prop(invoke(el.val, [v("experiment-search")]), "value"),
      prop(invoke(el.val, [v("experiment-filter")]), "value"),
      replay_ids.val,
    ],
  )
  put(
    invoke(el.val, [v("experiment-list")]),
    "innerHTML",
    fallback(
      call(
        call(filtered, "map", [
          v((value : V) => {
            let candidates : V = prop(value, "candidates")
            let passing : V = prop(
              call(candidates, "filter", [
                v((c : V) => prop(c, "producer_qualified")),
              ]),
              "length",
            )
            let has_replay : V = call(replay_ids.val, "includes", [
              prop(value, "experiment_id"),
            ])
            return v(
              "<article class=\"experiment-card\"><h2>" +
              string(invoke(escape.val, [prop(value, "experiment_id")])) +
              "</h2><p>" +
              string(
                if truthy(prop(candidates, "length")) {
                  v(
                    string(prop(candidates, "length")) +
                    " 个候选 · " +
                    string(passing) +
                    " 个记录达标",
                  )
                } else {
                  v("完整动作评测 · 独立协议")
                },
              ) +
              string(
                if truthy(has_replay) {
                  v(" · 含 3D 回放")
                } else {
                  v("")
                },
              ) +
              "</p><div class=\"card-bottom\"><span class=\"record-badge\">" +
              string(
                if truthy(prop(candidates, "length")) {
                  if truthy(passing) {
                    v("含达标记录")
                  } else {
                    v("未达标")
                  }
                } else {
                  v("方法验证")
                },
              ) +
              "</span><button data-experiment=\"" +
              string(invoke(escape.val, [prop(value, "experiment_id")])) +
              "\">Review results <span aria-hidden=\"true\">↗</span></button></div></article>",
            )
          }),
        ]),
        "join",
        [v("")],
      ),
      () => v("<p class=\"muted\">没有匹配的实验。</p>"),
    ),
  )
  |> ignore
  undef()
}

///|
fn refresh_library() -> V {
  promise(() => {
    @host.checked(() => {
      put(invoke(el.val, [v("refresh-library")]), "disabled", v(true))
    })
    |> ignore
    {
      defer {
        @host.checked(() => {
          put(invoke(el.val, [v("refresh-library")]), "disabled", v(false))
        })
        |> ignore
        @host.checked(() => render_experiments()) |> ignore
      }
      let attempted = wrap_async(() => {
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            v("./api/moondata/learning-experiments"),
            obj([
              (
                "signal",
                call(global_value("AbortSignal"), "timeout", [v(20000)]),
              ),
            ]),
          ])
        })
        if truthy(v(!truthy(prop(response, "ok")))) {
          return @host.reject(
            make(global_value("Error"), [
              v("HTTP " + string(prop(response, "status"))),
            ]),
          )
        }
        let result_value : V = wait(() => call(response, "json", []))
        @host.checked(() => {
          experiments.val = invoke(
            prop(
              prop(api_bindings, "dependency_3"),
              "inspectLearningExperiments",
            ),
            [result_value],
          )
          experiments.val
        })
        |> ignore
        @host.checked(() => {
          replay_ids.val = if truthy(
              call(global_value("Array"), "isArray", [
                prop(result_value, "replay_experiment_ids"),
              ]),
            ) {
            prop(result_value, "replay_experiment_ids")
          } else {
            sequence([])
          }
          replay_ids.val
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(el.val, [v("library-status")]),
            "textContent",
            v(
              "本地服务已连接 · " +
              string(prop(experiments.val, "length")) +
              " 个实验",
            ),
          )
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          ignore(thrown)
          @host.checked(() => {
            experiments.val = prop(data.val, "experiments")
            experiments.val
          })
          |> ignore
          @host.checked(() => {
            replay_ids.val = prop(data.val, "replay_experiment_ids")
            replay_ids.val
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(el.val, [v("library-status")]),
              "textContent",
              v(
                "服务暂不可用 · 显示 " +
                string(prop(data.val, "checked_at")) +
                " 导出的 " +
                string(prop(experiments.val, "length")) +
                " 个实验",
              ),
            )
          })
          |> ignore
        }
      }
    }
    undef()
  })
}

///|
fn init_value() -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [v("./results/smoke.json")])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [
            v("请先运行结果页 smoke，生成本地结果包。"),
          ]),
        )
      }
      ({
        data.val = invoke(
          prop(prop(api_bindings, "dependency_2"), "inspectResults"),
          [wait(() => call(response, "json", []))],
        )
        data.val
      })
      |> ignore
      let report : V = prop(data.val, "recorded_training")
      let evaluation : V = prop(data.val, "evaluation")
      @host.checked(() => {
        put(
          invoke(el.val, [v("page-status")]),
          "textContent",
          if truthy(archive.val) {
            v("Archived G1 example · Recorded results only")
          } else {
            v("本地实验记录 · 只读验证")
          },
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("checked-at")]),
          "textContent",
          call(
            make(global_value("Date"), [prop(data.val, "checked_at")]),
            "toLocaleString",
            [
              v("zh-CN"),
              obj([
                ("month", v("2-digit")),
                ("day", v("2-digit")),
                ("hour", v("2-digit")),
                ("minute", v("2-digit")),
                ("hour12", v(false)),
              ]),
            ],
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("highlights")]),
          "innerHTML",
          call(
            call(
              sequence([
                sequence([
                  prop(prop(data.val, "experiments"), "length"),
                  v("个"),
                  v("已登记实验"),
                ]),
                sequence([
                  prop(evaluation, "n_clips"),
                  v("条"),
                  v("完整协议 smoke 评测"),
                ]),
                sequence([
                  prop(
                    call(prop(data.val, "checks"), "filter", [
                      v((c : V) => v(same(prop(c, "status"), v("passed")))),
                    ]),
                    "length",
                  ),
                  v("项"),
                  v("本轮只读检查通过"),
                ]),
              ]),
              "map",
              [
                v((arg_0 : V) => {
                  let group_11344 : V = arg_0
                  let value : V = opt(group_11344, "0")
                  let unit : V = opt(group_11344, "1")
                  let label : V = opt(group_11344, "2")
                  v(
                    "<article><strong>" +
                    string(invoke(integer.val, [value])) +
                    "</strong><span>" +
                    string(unit) +
                    "</span><p>" +
                    string(label) +
                    "</p></article>",
                  )
                }),
              ],
            ),
            "join",
            [v("")],
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("compute-grid")]),
          "innerHTML",
          call(
            call(
              sequence([
                sequence([
                  combine(
                    invoke(number_value.val, [
                      prop(report, "wall_seconds_this_invocation"),
                      v(2),
                    ]),
                    v(" s"),
                  ),
                  v("历史短测墙钟时间"),
                ]),
                sequence([
                  invoke(integer.val, [
                    prop(prop(report, "counters"), "physical_transitions"),
                  ]),
                  v("仿真转移"),
                ]),
                sequence([
                  invoke(integer.val, [
                    prop(prop(report, "counters"), "imagined_transitions"),
                  ]),
                  v("想象转移"),
                ]),
                sequence([
                  invoke(integer.val, [prop(report, "iteration")]),
                  v("历史 smoke 迭代"),
                ]),
              ]),
              "map",
              [
                v((arg_0 : V) => {
                  let group_11738 : V = arg_0
                  let value : V = opt(group_11738, "0")
                  let label : V = opt(group_11738, "1")
                  v(
                    "<article><strong>" +
                    string(value) +
                    "</strong><p>" +
                    string(label) +
                    "</p></article>",
                  )
                }),
              ],
            ),
            "join",
            [v("")],
          ),
        )
      })
      |> ignore
      let coverage : V = sequence([
        sequence([
          v("完整动作评测"),
          v("已记录"),
          v(
            string(prop(evaluation, "n_failed")) +
            " / " +
            string(prop(evaluation, "n_clips")) +
            " 终止失败，保留逐动作误差。",
          ),
        ]),
        sequence([
          v("计算量与成本"),
          v("部分记录"),
          v("CPU smoke 计数可查；没有论文规模收敛曲线。"),
        ]),
        sequence([
          v("交互式动作回放"),
          v("已记录"),
          v("两组初始化实验的参考动作与物理姿态。"),
        ]),
        sequence([
          v("世界模型预测"),
          v("未登记"),
          v("没有同步预测姿态；不以参考动作替代。"),
        ]),
        sequence([
          v("数据规模与梯度效率"),
          v("未运行"),
          v("未运行数据扩展、吞吐或 PPO-WM 对照。"),
        ]),
        sequence([
          v("实机与零样本迁移"),
          v("未运行"),
          v("没有启动实机动作，也不提供实机成功声明。"),
        ]),
      ])
      @host.checked(() => {
        put(
          invoke(el.val, [v("coverage-grid")]),
          "innerHTML",
          call(
            call(coverage, "map", [
              v((arg_0 : V) => {
                let group_12210 : V = arg_0
                let name : V = opt(group_12210, "0")
                let status : V = opt(group_12210, "1")
                let text : V = opt(group_12210, "2")
                v(
                  "<article><h3>" +
                  string(name) +
                  "</h3><span>" +
                  string(status) +
                  "</span><p>" +
                  string(text) +
                  "</p></article>",
                )
              }),
            ]),
            "join",
            [v("")],
          ),
        )
      })
      |> ignore
      for entry in entries(prop(data.val, "evaluations")) {
        let option : V = @host.checked(() => {
          call(global_value("document"), "createElement", [v("option")])
        })
        @host.checked(() => put(option, "value", prop(entry, "experiment_id")))
        |> ignore
        @host.checked(() => {
          put(option, "textContent", prop(entry, "experiment_id"))
        })
        |> ignore
        @host.checked(() => {
          call(invoke(el.val, [v("motion-evaluation")]), "append", [option])
        })
        |> ignore
      }
      let requested_evaluation : V = @host.checked(() => {
        call(
          make(global_value("URLSearchParams"), [
            prop(global_value("location"), "search"),
          ]),
          "get",
          [v("evaluation")],
        )
      })
      if truthy(
          @host.checked(() => {
            call(prop(data.val, "evaluations"), "some", [
              v((entry : V) => {
                v(same(prop(entry, "experiment_id"), requested_evaluation))
              }),
            ])
          }),
        ) {
        @host.checked(() => {
          put(
            invoke(el.val, [v("motion-evaluation")]),
            "value",
            requested_evaluation,
          )
        })
        |> ignore
      }
      @host.checked(() => render_evaluation()) |> ignore
      let check_names : V = obj([
        ("Local service", v("本地服务响应")),
        ("Read-only cockpit", v("工作台只读模式")),
        ("Experiment registry", v("完整实验目录")),
        ("Sealed smoke evaluation", v("封存评测与 SHA-256 校验")),
      ])
      @host.checked(() => {
        put(
          invoke(el.val, [v("smoke-checks")]),
          "innerHTML",
          call(
            call(prop(data.val, "checks"), "map", [
              v((check : V) => {
                v(
                  "<li>" +
                  string(
                    invoke(escape.val, [
                      fallback(lookup(check_names, prop(check, "name")), () => {
                        call(prop(check, "name"), "replace", [
                          v("3D replay:"),
                          v("3D 回放："),
                        ])
                      }),
                    ]),
                  ) +
                  string(
                    if truthy(prop(check, "count")) {
                      v(" · " + string(prop(check, "count")))
                    } else {
                      v("")
                    },
                  ) +
                  "</li>",
                )
              }),
            ]),
            "join",
            [v("")],
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("provenance")]),
          "textContent",
          call(global_value("JSON"), "stringify", [
            obj([
              ("checked_at", prop(data.val, "checked_at")),
              ("mode", prop(data.val, "mode")),
              ("training_started", prop(data.val, "training_started")),
              ("sources", prop(data.val, "sources")),
              ("scope", prop(data.val, "scope")),
            ]),
            absent,
            v(2),
          ]),
        )
      })
      |> ignore
      @host.checked(() => {
        experiments.val = prop(data.val, "experiments")
        experiments.val
      })
      |> ignore
      @host.checked(() => {
        replay_ids.val = if truthy(archive.val) {
          sequence([])
        } else {
          prop(data.val, "replay_experiment_ids")
        }
        replay_ids.val
      })
      |> ignore
      @host.checked(() => render_experiments()) |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("library-status")]),
          "textContent",
          v(
            string(prop(experiments.val, "length")) +
            " 个实验 · 导出快照",
          ),
        )
      })
      |> ignore
      if truthy(archive.val) {
        return undef()
      }
      @host.checked(() => {
        replay_controller.val = invoke(
          prop(prop(api_bindings, "dependency_4"), "mountLearningReplay"),
          [
            obj([
              ("root", invoke(el.val, [v("results-replay")])),
              ("dialog", invoke(el.val, [v("replay-shell")])),
            ]),
          ],
        )
        replay_controller.val
      })
      |> ignore
      @host.checked(() => {
        put(
          call(invoke(el.val, [v("results-replay")]), "querySelector", [
            v("details"),
          ]),
          "open",
          v(true),
        )
      })
      |> ignore
      wait(() => refresh_library()) |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          put(
            invoke(el.val, [v("page-status")]),
            "textContent",
            prop(error_value, "message"),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            call(global_value("document"), "querySelector", [v(".hero-note")]),
            "textContent",
            v("结果包暂不可用"),
          )
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  el.val = v((id : V) => call(global_value("document"), "getElementById", [id]))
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
  integer.val = v((value : V) => {
    if truthy(call(global_value("Number"), "isFinite", [value])) {
      call(value, "toLocaleString", [v("zh-CN")])
    } else {
      v("未记录")
    }
  })
  experiments.val = sequence([])
  replay_ids.val = sequence([])
  archive.val = v(
    same(
      call(
        make(global_value("URLSearchParams"), [
          prop(global_value("location"), "search"),
        ]),
        "get",
        [v("archive")],
      ),
      v("1"),
    ),
  )
  if truthy(archive.val) {
    put(
      call(global_value("document"), "querySelector", [v(".wordmark")]),
      "href",
      v("#overview"),
    )
    |> ignore
    put(invoke(el.val, [v("replay")]), "hidden", v(true)) |> ignore
    put(invoke(el.val, [v("refresh-library")]), "hidden", v(true)) |> ignore
    call(
      call(invoke(el.val, [v("experiment-filter")]), "querySelector", [
        v("[value=\"replay\"]"),
      ]),
      "remove",
      [],
    )
    |> ignore
    put(
      call(invoke(el.val, [v("experiments")]), "querySelector", [
        v(".section-intro"),
      ]),
      "hidden",
      v(true),
    )
    |> ignore
    for
      link in entries(
        call(global_value("document"), "querySelectorAll", [
          v("a[href=\"#replay\"]"),
        ]),
      ) {
      put(link, "href", v("#motions")) |> ignore
      if truthy(call(link, "querySelector", [v("img")])) {
        call(link, "setAttribute", [v("aria-label"), v("Motions & failures")])
        |> ignore
      } else {
        put(link, "textContent", v("Motions & failures")) |> ignore
      }
    }
  }
  for
    group in entries(
      call(global_value("document"), "querySelectorAll", [
        v("[role=\"tablist\"]"),
      ]),
    ) {
    call(group, "addEventListener", [
      v("click"),
      v((event : V) => {
        let tab : V = call(prop(event, "target"), "closest", [
          v("[role=\"tab\"]"),
        ])
        if truthy(v(!truthy(tab))) {
          return undef()
        }
        put(
          global_value("location"),
          "hash",
          if truthy(v(same(prop(tab, "id"), v("source-paper")))) {
            v("paper")
          } else if truthy(v(same(prop(tab, "id"), v("source-local")))) {
            v("overview")
          } else {
            call(tab, "getAttribute", [v("aria-controls")])
          },
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
    call(group, "addEventListener", [
      v("keydown"),
      v((event : V) => {
        if truthy(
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
            ),
          ) {
          return undef()
        }
        let tabs : V = sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                call(group, "querySelectorAll", [v("[role=\"tab\"]")]),
              ]),
            ),
          ]).cast(),
        )
        let index : V = call(tabs, "indexOf", [prop(event, "target")])
        if truthy(v(number(index) < 0.0)) {
          return undef()
        }
        call(event, "preventDefault", []) |> ignore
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
        call(lookup(tabs, next), "focus", []) |> ignore
        call(lookup(tabs, next), "click", []) |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  call(global_value("window"), "addEventListener", [
    v("hashchange"),
    v(() => navigate(undef())),
  ])
  |> ignore
  navigate(undef()) |> ignore
  for
    dialog in entries(
      sequence([
        invoke(el.val, [v("motion-detail")]),
        invoke(el.val, [v("experiment-detail")]),
      ]),
    ) {
    call(
      call(dialog, "querySelector", [v(".dialog-close")]),
      "addEventListener",
      [v("click"), v(() => call(dialog, "close", []))],
    )
    |> ignore
    call(dialog, "addEventListener", [
      v("close"),
      v(() => optional_method(focused_opener.val, "focus", [])),
    ])
    |> ignore
  }
  call(invoke(el.val, [v("motion-evaluation")]), "addEventListener", [
    v("change"),
    v(render_evaluation),
  ])
  |> ignore
  call(invoke(el.val, [v("motion-search")]), "addEventListener", [
    v("input"),
    v(render_motions),
  ])
  |> ignore
  call(invoke(el.val, [v("motion-group")]), "addEventListener", [
    v("change"),
    v(render_motions),
  ])
  |> ignore
  call(invoke(el.val, [v("motion-rows")]), "addEventListener", [
    v("click"),
    v((event : V) => {
      let button : V = call(prop(event, "target"), "closest", [
        v("[data-motion]"),
      ])
      if truthy(v(!truthy(button))) {
        return undef()
      }
      let row : V = call(prop(active_evaluation.val, "per_clip"), "find", [
        v((value : V) => {
          v(
            same(
              prop(value, "clip_id"),
              prop(prop(button, "dataset"), "motion"),
            ),
          )
        }),
      ])
      put(
        invoke(el.val, [v("motion-title")]),
        "textContent",
        prop(row, "clip_id"),
      )
      |> ignore
      let rmse : V = fallback(opt(prop(row, "strict_tracking"), "rmse"), () => {
        obj([])
      })
      put(
        invoke(el.val, [v("motion-detail-body")]),
        "innerHTML",
        v(
          "<p class=\"muted\">" +
          string(
            if truthy(prop(row, "failed")) {
              v("终止失败")
            } else {
              v("未触发训练终止")
            },
          ) +
          " · " +
          string(
            if truthy(prop(row, "protocol_complete")) {
              v("评测协议完整")
            } else {
              v("评测未完成")
            },
          ) +
          "</p><dl><dt>归一化回报</dt><dd>" +
          string(
            invoke(number_value.val, [prop(row, "normalized_return"), v(6)]),
          ) +
          "</dd><dt>执行时长</dt><dd>" +
          string(
            invoke(number_value.val, [
              v(number(prop(row, "executed_steps")) * 0.02),
              v(2),
            ]),
          ) +
          " s</dd><dt>完整计划时长</dt><dd>" +
          string(
            invoke(number_value.val, [
              v(number(prop(row, "expected_steps")) * 0.02),
              v(2),
            ]),
          ) +
          " s</dd><dt>关节误差</dt><dd>" +
          string(invoke(number_value.val, [prop(rmse, "joint_rmse_rad"), v(4)])) +
          " rad</dd><dt>身体位置误差</dt><dd>" +
          string(
            invoke(number_value.val, [prop(rmse, "body_position_rmse_m"), v(4)]),
          ) +
          " m</dd><dt>根部位置误差</dt><dd>" +
          string(
            invoke(number_value.val, [prop(rmse, "root_position_rmse_m"), v(4)]),
          ) +
          " m</dd><dt>根部角度误差</dt><dd>" +
          string(
            invoke(number_value.val, [
              prop(rmse, "root_orientation_rmse_rad"),
              v(4),
            ]),
          ) +
          " rad</dd></dl><details><summary>完整记录</summary><pre>" +
          string(
            invoke(escape.val, [
              call(global_value("JSON"), "stringify", [row, absent, v(2)]),
            ]),
          ) +
          "</pre></details>",
        ),
      )
      |> ignore
      show_dialog(v("motion-detail"), button) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("refresh-library")]), "addEventListener", [
    v("click"),
    v(refresh_library),
  ])
  |> ignore
  call(invoke(el.val, [v("experiment-search")]), "addEventListener", [
    v("input"),
    v(render_experiments),
  ])
  |> ignore
  call(invoke(el.val, [v("experiment-filter")]), "addEventListener", [
    v("change"),
    v(render_experiments),
  ])
  |> ignore
  call(invoke(el.val, [v("experiment-list")]), "addEventListener", [
    v("click"),
    v((event : V) => {
      let button : V = call(prop(event, "target"), "closest", [
        v("[data-experiment]"),
      ])
      if truthy(v(!truthy(button))) {
        return undef()
      }
      let experiment : V = call(experiments.val, "find", [
        v((value : V) => {
          v(
            same(
              prop(value, "experiment_id"),
              prop(prop(button, "dataset"), "experiment"),
            ),
          )
        }),
      ])
      let evaluation_entry : V = call(prop(data.val, "evaluations"), "find", [
        v((value : V) => {
          v(
            same(
              prop(value, "experiment_id"),
              prop(experiment, "experiment_id"),
            ),
          )
        }),
      ])
      put(
        invoke(el.val, [v("experiment-title")]),
        "textContent",
        prop(experiment, "experiment_id"),
      )
      |> ignore
      put(
        invoke(el.val, [v("experiment-detail-body")]),
        "innerHTML",
        v(
          "<p class=\"muted\">仿真记录 · 不授予实机执行权限</p>" +
          string(
            if truthy(prop(prop(experiment, "candidates"), "length")) {
              v(
                "<div class=\"table-scroll\"><table><thead><tr><th>种子</th><th>跌倒 / 试次</th><th>平均存活</th><th>结果</th></tr></thead><tbody>" +
                string(
                  call(
                    call(prop(experiment, "candidates"), "map", [
                      v((candidate : V) => {
                        v(
                          "<tr><td>" +
                          string(prop(candidate, "seed")) +
                          "</td><td>" +
                          string(prop(prop(candidate, "candidate"), "falls")) +
                          " / " +
                          string(prop(prop(candidate, "candidate"), "trials")) +
                          "</td><td>" +
                          string(
                            invoke(number_value.val, [
                              prop(
                                prop(candidate, "candidate"),
                                "mean_survival_s",
                              ),
                            ]),
                          ) +
                          " s</td><td>" +
                          string(
                            if truthy(prop(candidate, "producer_qualified")) {
                              v("记录达标")
                            } else {
                              v("未达标")
                            },
                          ) +
                          "</td></tr>",
                        )
                      }),
                    ]),
                    "join",
                    [v("")],
                  ),
                ) +
                "</tbody></table></div><div class=\"source-actions\"><a class=\"pill primary\" href=\"./?experiment=" +
                string(
                  invoke(global_value("encodeURIComponent"), [
                    prop(experiment, "experiment_id"),
                  ]),
                ) +
                "\">在工作台查看轨迹 ↗</a></div>",
              )
            } else {
              v(
                "<p>该实验使用完整动作评测。</p>" +
                string(
                  if truthy(evaluation_entry) {
                    v(
                      "<a class=\"pill\" href=\"#motions\" data-close-detail>查看逐动作结果 ↗</a>",
                    )
                  } else {
                    v(
                      "<p class=\"muted\">本次导出未包含此协议的逐动作结果。</p>",
                    )
                  },
                ),
              )
            },
          ) +
          "<details><summary>来源记录</summary><pre>" +
          string(
            invoke(escape.val, [
              call(global_value("JSON"), "stringify", [experiment, absent, v(2)]),
            ]),
          ) +
          "</pre></details>",
        ),
      )
      |> ignore
      optional_method(
        call(invoke(el.val, [v("experiment-detail-body")]), "querySelector", [
          v("[data-close-detail]"),
        ]),
        "addEventListener",
        [
          v("click"),
          v(() => {
            put(
              invoke(el.val, [v("motion-evaluation")]),
              "value",
              prop(experiment, "experiment_id"),
            )
            |> ignore
            render_evaluation() |> ignore
            call(invoke(el.val, [v("experiment-detail")]), "close", [])
            |> ignore
            undef()
          }),
        ],
      )
      |> ignore
      show_dialog(v("experiment-detail"), button) |> ignore
      undef()
    }),
  ])
  |> ignore
  init_value() |> ignore
  obj([])
}
