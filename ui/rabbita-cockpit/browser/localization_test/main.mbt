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
  same,
  obj,
  merge,
  sequence,
  entries,
  spread,
  wait,
  promise,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let translate : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    translate.val = invoke(
      prop(prop(api_bindings, "dependency_3"), "createCopyTranslator"),
      [
        merge([
          obj([]),
          prop(prop(api_bindings, "dependency_4"), "workspaceMessages"),
          obj([]),
          prop(prop(api_bindings, "dependency_5"), "learningMessages"),
          obj([]),
          prop(prop(api_bindings, "dependency_6"), "statusMessages"),
          obj([]),
        ]),
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                prop(prop(api_bindings, "dependency_5"), "learningTemplates"),
              ]),
            ),
            v(
              call(global_value("Array"), "from", [
                prop(prop(api_bindings, "dependency_6"), "statusTemplates"),
              ]),
            ),
          ]).cast(),
        ),
      ],
    )
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "Chinese learning copy also renders in English, including accessible labels",
      ),
      v(() => {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [v("搜索实验…"), v("en-US")]),
          v("Search experiments…"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [v("切换浅色模式"), v("en-US")]),
          v("Switch to light mode"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [
            v("参考动作 · 前馈初始化"),
            v("en-US"),
          ]),
          v("Reference motion · Feedforward initialization"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [
            v("查看 reference-feedforward-initialization 的结果"),
            v("en-US"),
          ]),
          v("View results for reference-feedforward-initialization"),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("runtime copy renders in Chinese without losing counts or routes"),
      v(() => {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [
            v("Runtime validation blocked; failures 13"),
            v("zh-Hans"),
          ]),
          v("连接验证受阻，13 项失败"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [v("Learning experiment warm"), v("zh-Hans")]),
          v("学习实验 warm"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [v("next: /api/moonclaw/context"), v("zh-Hans")]),
          v("下一步：/api/moonclaw/context"),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("both template directions preserve parameter order and whitespace"),
      v(() => {
        let zh : V = v(
          " 服务暂不可用 · 显示 2026-10-28 导出的 48 个实验 ",
        )
        let en : V = v(
          " Service unavailable · Showing 48 experiments exported on 2026-10-28 ",
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [zh, v("en-US")]),
          en,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [en, v("zh-Hans")]),
          zh,
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("playback updates translate at every frame without altering time"),
      v(() => {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [v("已暂停 · 4.250 s"), v("en-US")]),
          v("Paused at 4.250 s."),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [
            v("Physics ended at 2.500 s · Holding final pose"),
            v("zh-Hans"),
          ]),
          v("仿真结束于 2.500 s · 保留末帧"),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("unknown identifiers, paths and units are never guessed"),
      v(() => {
        for
          text in entries(
            sequence([
              v("reference-feedforward-initialization"),
              v("constructor"),
              v("toString"),
              v("/api/moonclaw/context"),
              v("0.032 rad"),
              v("10.000 s / 30.000 s"),
              v("inspect robot status"),
            ]),
          ) {
          for locale in entries(sequence([v("en-US"), v("zh-Hans")])) {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              invoke(translate.val, [text, locale]),
              text,
            ])
            |> ignore
          }
        }
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [v("MOONROBO / MOTION LEARNING"), v("en-US")]),
          v("MOONROBO / MOTION LEARNING"),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("numeric templates do not swallow adjacent copy or decorative arrows"),
      v(() => {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [
            v("3 个候选 · 0 个记录达标"),
            v("en-US"),
          ]),
          v("3 candidates · 0 records qualified"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [v("40 / 40 条动作"), v("en-US")]),
          v("40 / 40 motions"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [
            v("SuperMimic 原站 · 2026-10-28 查看 ↗"),
            v("en-US"),
          ]),
          v("SuperMimic website · Viewed 2026-10-28 ↗"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [
            v("40 / 40 终止失败，保留逐动作误差。"),
            v("en-US"),
          ]),
          v("40 / 40 terminated; per-motion errors retained."),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("translated copy is stable under repeated DOM observations"),
      v(() => {
        for
          text in entries(
            sequence([
              v("终止失败"),
              v("全部实验"),
              v("Playback help"),
              v("Switch to light mode"),
              v("Local service connected · 48 experiments · 2 with 3D replay"),
            ]),
          ) {
          for locale in entries(sequence([v("en-US"), v("zh-Hans")])) {
            let result_value : V = invoke(translate.val, [text, locale])
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              invoke(translate.val, [result_value, locale]),
              result_value,
            ])
            |> ignore
          }
        }
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("navigation Trials remains distinct from recorded trajectories"),
      v(() => {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [v("Trials"), v("zh-Hans")]),
          v("试验"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(translate.val, [v("Trial records"), v("zh-Hans")]),
          v("轨迹"),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "changing cockpit language preserves the mounted workspace and its draft",
      ),
      v(() => {
        promise(() => {
          let dom : V = @host.checked(() => {
            make(prop(prop(api_bindings, "dependency_2"), "JSDOM"), [
              v("<div id=\"app\"><h2>Tasks</h2><input value=\"\"></div>"),
              obj([("url", v("http://localhost.test/?locale=en-US"))]),
            ])
          })
          let group_3667 : V = dom
          let window : V = prop(group_3667, "window")
          let names : V = sequence([
            v("window"),
            v("document"),
            v("navigator"),
            v("location"),
            v("history"),
            v("localStorage"),
            v("Node"),
            v("NodeFilter"),
            v("MutationObserver"),
          ])
          let previous : V = @host.checked(() => {
            make(global_value("Map"), [
              call(names, "map", [
                v((name : V) => {
                  sequence([
                    name,
                    call(global_value("Object"), "getOwnPropertyDescriptor", [
                      global_value("globalThis"),
                      name,
                    ]),
                  ])
                }),
              ]),
            ])
          })
          let attempted = wrap_async(() => {
            for name in entries(names) {
              @host.checked(() => {
                call(global_value("Object"), "defineProperty", [
                  global_value("globalThis"),
                  name,
                  obj([
                    ("configurable", v(true)),
                    (
                      "value",
                      if truthy(v(same(name, v("window")))) {
                        window
                      } else {
                        lookup(window, name)
                      },
                    ),
                  ]),
                ])
              })
              |> ignore
            }
            wait(() => invoke(prop(api_bindings, "load_0"), [])) |> ignore
            let draft : V = @host.checked(() => {
              call(prop(window, "document"), "querySelector", [v("#app input")])
            })
            @host.checked(() => put(draft, "value", v("unsaved operator note")))
            |> ignore
            let language : V = @host.checked(() => {
              call(prop(window, "document"), "querySelector", [
                v("#moonsuite-language select"),
              ])
            })
            @host.checked(() => put(language, "value", v("zh-Hans"))) |> ignore
            @host.checked(() => {
              call(language, "dispatchEvent", [
                make(prop(window, "Event"), [v("change")]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    prop(prop(window, "document"), "documentElement"),
                    "lang",
                  ),
                  v("zh-Hans"),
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
                    call(prop(window, "document"), "querySelector", [
                      v("#app h2"),
                    ]),
                    "textContent",
                  ),
                  v("任务"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  call(prop(window, "document"), "querySelector", [
                    v("#app input"),
                  ]),
                  draft,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(draft, "value"), v("unsaved operator note")],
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
                      make(global_value("URL"), [
                        prop(prop(window, "location"), "href"),
                      ]),
                      "searchParams",
                    ),
                    "get",
                    [v("locale")],
                  ),
                  v("zh-Hans"),
                ],
              )
            })
            |> ignore
            wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
            fallthrough
          })
          @host.checked(() => call(window, "close", [])) |> ignore
          for element_4832 in entries(previous) {
            let group_4832 : V = element_4832
            let name : V = opt(group_4832, "0")
            let descriptor : V = opt(group_4832, "1")
            if truthy(descriptor) {
              @host.checked(() => {
                call(global_value("Object"), "defineProperty", [
                  global_value("globalThis"),
                  name,
                  descriptor,
                ])
              })
              |> ignore
            } else {
              @host.checked(() => {
                call(global_value("Reflect"), "deleteProperty", [
                  global_value("globalThis"),
                  v(string(name)),
                ])
              })
              |> ignore
            }
          }
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => return @host.reject(thrown)
          }
          undef()
        })
      }),
    ])
    |> ignore
    obj([])
  })
}
