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
  coalesce,
  then_value,
  default_value,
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
let query_node : Ref[V] = Ref(undef())

///|
let reduce : Ref[V] = Ref(undef())

///|
let names : Ref[V] = Ref(undef())

///|
let play_icon : Ref[V] = Ref(undef())

///|
let pause_icon : Ref[V] = Ref(undef())

///|
let hero : Ref[V] = Ref(undef())

///|
let viewer : Ref[V] = Ref(undef())

///|
let assets : Ref[V] = Ref(undef())

///|
let clip : Ref[V] = Ref(undef())

///|
let frame : Ref[V] = Ref(undef())

///|
let playing : Ref[V] = Ref(undef())

///|
let rotating : Ref[V] = Ref(undef())

///|
let looping : Ref[V] = Ref(undef())

///|
let last : Ref[V] = Ref(undef())

///|
let busy : Ref[V] = Ref(undef())

///|
let ticket : Ref[V] = Ref(undef())

///|
let clips : Ref[V] = Ref(undef())

///|
let libraries : Ref[V] = Ref(undef())

///|
let model_picker : Ref[V] = Ref(undef())

///|
let motion_picker : Ref[V] = Ref(undef())

///|
fn select_library(key : V, preferred : V) -> V {
  let motions : V = call(libraries.val, "get", [key])
  let selected : V = coalesce(
    coalesce(
      call(motions, "find", [
        v((m : V) => {
          fallback(v(same(prop(m, "id"), opt(preferred, "id"))), () => {
            then_value(opt(preferred, "clip_id"), () => {
              v(same(prop(m, "clip_id"), prop(preferred, "clip_id")))
            })
          })
        }),
      ]),
      () => {
        call(motions, "find", [
          v((m : V) => v(same(prop(m, "panel_index"), v(10)))),
        ])
      },
    ),
    () => lookup(motions, v(0)),
  )
  put(model_picker.val, "value", key) |> ignore
  call(
    motion_picker.val,
    "replaceChildren",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(motions, "map", [
            v((m : V) => {
              let title : V = coalesce(
                coalesce(prop(m, "title"), () => {
                  lookup(names.val, prop(m, "id"))
                }),
                () => prop(m, "id"),
              )
              let outcome : V = if truthy(
                  v(same(prop(m, "completed"), v(false))),
                ) {
                v(" · 提前终止")
              } else {
                v("")
              }
              return make(global_value("Option"), [
                combine(title, outcome),
                prop(m, "id"),
              ])
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  |> ignore
  put(motion_picker.val, "value", prop(selected, "id")) |> ignore
  return choose(
    prop(selected, "id"),
    v(same(prop(selected, "kind"), v("policy-rollout"))),
  )
}

///|
fn play(on : V) -> V {
  ({
    playing.val = on
    playing.val
  })
  |> ignore
  ({
    last.val = v(0)
    last.val
  })
  |> ignore
  put(
    invoke(query_node.val, [v("play")]),
    "innerHTML",
    if truthy(on) {
      pause_icon.val
    } else {
      play_icon.val
    },
  )
  |> ignore
  call(invoke(query_node.val, [v("play")]), "setAttribute", [
    v("aria-label"),
    if truthy(on) {
      v("暂停动作")
    } else {
      v("播放动作")
    },
  ])
  |> ignore
  undef()
}

///|
fn reflect_frame() -> V {
  let i : V = call(global_value("Math"), "min", [
    v(number(prop(prop(clip.val, "meta"), "frames")) - 1.0),
    call(global_value("Math"), "floor", [frame.val]),
  ])
  let row : V = call(prop(clip.val, "values"), "subarray", [
    v(number(i) * number(prop(prop(clip.val, "meta"), "width"))),
    v(number(combine(i, v(1))) * number(prop(prop(clip.val, "meta"), "width"))),
  ])
  call(viewer.val, "pose", [row]) |> ignore
  let x : V = prop(prop(prop(viewer.val, "root"), "position"), "x")
  let y : V = prop(prop(prop(viewer.val, "root"), "position"), "y")
  put(
    prop(prop(viewer.val, "camera"), "position"),
    "x",
    combine(
      prop(prop(prop(viewer.val, "camera"), "position"), "x"),
      v(number(x) - scalar(prop(prop(viewer.val, "controls"), "target"), "x")),
    ),
  )
  |> ignore
  put(
    prop(prop(viewer.val, "camera"), "position"),
    "y",
    combine(
      prop(prop(prop(viewer.val, "camera"), "position"), "y"),
      v(number(y) - scalar(prop(prop(viewer.val, "controls"), "target"), "y")),
    ),
  )
  |> ignore
  put(prop(prop(viewer.val, "controls"), "target"), "x", x) |> ignore
  put(prop(prop(viewer.val, "controls"), "target"), "y", y) |> ignore
  call(viewer.val, "render", []) |> ignore
  put(
    invoke(query_node.val, [v("timeline")]),
    "value",
    invoke(global_value("String"), [i]),
  )
  |> ignore
  call(invoke(query_node.val, [v("timeline")]), "setAttribute", [
    v("aria-valuetext"),
    v(string(call(v(number(i) / 50.0), "toFixed", [v(2)])) + " 秒"),
  ])
  |> ignore
  put(
    invoke(query_node.val, [v("clip-clock")]),
    "textContent",
    v(
      string(call(v(number(i) / 50.0), "toFixed", [v(2)])) +
      " / " +
      string(
        call(
          v((number(prop(prop(clip.val, "meta"), "frames")) - 1.0) / 50.0),
          "toFixed",
          [v(2)],
        ),
      ) +
      " s",
    ),
  )
  |> ignore
  undef()
}

///|
fn choose(id : V, arg_1 : V) -> V {
  promise(() => {
    let autoplay : V = default_value(arg_1, () => v(true))
    let request : V = {
      ticket.val = combine(ticket.val, v(1))
      ticket.val
    }
    @host.checked(() => {
      busy.val = v(true)
      busy.val
    })
    |> ignore
    @host.checked(() => play(v(false))) |> ignore
    @host.checked(() => {
      call(invoke(query_node.val, [v("motion-stage")]), "setAttribute", [
        v("aria-busy"),
        v("true"),
      ])
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("stage-loading")]), "hidden", v(false))
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("stage-loading")]),
        "textContent",
        v("正在读取动作…"),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("play")]),
        "disabled",
        put(invoke(query_node.val, [v("timeline")]), "disabled", v(true)),
      )
    })
    |> ignore
    {
      defer (if truthy(v(same(request, ticket.val))) {
        @host.checked(() => {
          call(invoke(query_node.val, [v("motion-stage")]), "setAttribute", [
            v("aria-busy"),
            v("false"),
          ])
        })
        |> ignore
      })
      let attempted = wrap_async(() => {
        let meta : V = @host.checked(() => {
          call(prop(prop(assets.val, "manifest"), "clips"), "find", [
            v((c : V) => v(same(prop(c, "id"), id))),
          ])
        })
        if truthy(v(!truthy(meta))) {
          return @host.reject(
            invoke(global_value("Error"), [v("未找到动作")]),
          )
        }
        if truthy(@host.checked(() => v(!truthy(call(clips.val, "has", [id]))))) {
          let group_2945 : V = wait(() => {
            invoke(prop(api_bindings, "load_0"), [])
          })
          let load_file : V = prop(group_2945, "loadFile")
          let verify : V = prop(group_2945, "verify")
          let buffer : V = wait(() => {
            invoke(load_file, [prop(meta, "file"), v("arrayBuffer")])
          })
          wait(() => invoke(verify, [buffer, prop(meta, "sha256")])) |> ignore
          let values : V = @host.checked(() => {
            make(global_value("Float32Array"), [buffer])
          })
          if truthy(
              @host.checked(() => {
                fallback(
                  v(
                    !same(
                      prop(values, "length"),
                      v(
                        number(prop(meta, "frames")) *
                        number(prop(meta, "width")),
                      ),
                    ),
                  ),
                  () => {
                    call(values, "some", [
                      v((v_value : V) => {
                        v(
                          !truthy(
                            call(global_value("Number"), "isFinite", [v_value]),
                          ),
                        )
                      }),
                    ])
                  },
                )
              }),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [v("动作数据不完整")]),
            )
          }
          @host.checked(() => {
            call(clips.val, "set", [
              id,
              obj([("meta", meta), ("values", values)]),
            ])
          })
          |> ignore
        }
        if truthy(v(!same(request, ticket.val))) {
          return undef()
        }
        @host.checked(() => {
          clip.val = call(clips.val, "get", [id])
          clip.val
        })
        |> ignore
        @host.checked(() => {
          frame.val = v(0)
          frame.val
        })
        |> ignore
        @host.checked(() => {
          put(
            viewer.val,
            "anchor",
            sequence([
              lookup(prop(clip.val, "values"), v(0)),
              lookup(prop(clip.val, "values"), v(1)),
            ]),
          )
        })
        |> ignore
        @host.checked(() => {
          call(viewer.val, "setView", [
            prop(
              prop(
                call(global_value("document"), "querySelector", [
                  v("[data-view][aria-pressed=true]"),
                ]),
                "dataset",
              ),
              "view",
            ),
          ])
        })
        |> ignore
        let rollout : V = v(same(prop(meta, "kind"), v("policy-rollout")))
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("clip-title")]),
            "textContent",
            coalesce(prop(meta, "title"), () => lookup(names.val, id)),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("clip-source")]),
            "textContent",
            if truthy(rollout) {
              if truthy(v(exists(prop(meta, "panel_index")))) {
                v("重训策略 · MuJoCo 回放")
              } else {
                v("旧策略 · MuJoCo 回放")
              }
            } else {
              v("供应商参考动作")
            },
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("clip-split")]),
            "textContent",
            if truthy(rollout) {
              v(
                "第 " +
                string(
                  call(prop(meta, "checkpoint"), "toLocaleString", [v("en-US")]),
                ) +
                " 轮",
              )
            } else {
              v("历史参考库")
            },
          )
        })
        |> ignore
        let steps : V = v(number(prop(meta, "frames")) - 1.0)
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("replay-outcome")]),
            "textContent",
            if truthy(rollout) {
              v(
                string(
                  if truthy(v(same(prop(meta, "completed"), v(false)))) {
                    v("提前终止")
                  } else {
                    v("完整执行")
                  },
                ) +
                " · " +
                string(steps) +
                "/" +
                string(coalesce(prop(meta, "expected_steps"), () => steps)) +
                " 步 · 回报 " +
                string(call(prop(meta, "normalized_return"), "toFixed", [v(3)])),
              )
            } else {
              v(
                string(call(v(number(steps) / 50.0), "toFixed", [v(1)])) +
                " 秒",
              )
            },
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("timeline")]),
            "max",
            invoke(global_value("String"), [steps]),
          )
        })
        |> ignore
        let url : V = @host.checked(() => {
          make(global_value("URL"), [prop(global_value("location"), "href")])
        })
        @host.checked(() => {
          call(prop(url, "searchParams"), "set", [v("motion"), id])
        })
        |> ignore
        @host.checked(() => {
          call(global_value("history"), "replaceState", [absent, v(""), url])
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("play")]),
            "disabled",
            put(invoke(query_node.val, [v("timeline")]), "disabled", v(false)),
          )
        })
        |> ignore
        @host.checked(() => {
          put(invoke(query_node.val, [v("stage-loading")]), "hidden", v(true))
        })
        |> ignore
        @host.checked(() => {
          busy.val = v(false)
          busy.val
        })
        |> ignore
        @host.checked(() => reflect_frame()) |> ignore
        @host.checked(() => {
          play(
            then_value(autoplay, () => v(!truthy(prop(reduce.val, "matches")))),
          )
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          if truthy(v(!same(request, ticket.val))) {
            return undef()
          }
          @host.checked(() => {
            put(
              invoke(query_node.val, [v("stage-loading")]),
              "textContent",
              v(
                string(prop(error_value, "message")) +
                "，请选择动作重试。",
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            busy.val = v(true)
            busy.val
          })
          |> ignore
        }
      }
    }
    undef()
  })
}

///|
fn reflect_rotation() -> V {
  call(invoke(query_node.val, [v("hero-rotate")]), "setAttribute", [
    v("aria-pressed"),
    invoke(global_value("String"), [rotating.val]),
  ])
  |> ignore
  call(invoke(query_node.val, [v("hero-rotate")]), "setAttribute", [
    v("aria-label"),
    if truthy(rotating.val) {
      v("暂停模型旋转")
    } else {
      v("旋转模型")
    },
  ])
  |> ignore
  put(
    invoke(query_node.val, [v("hero-rotate")]),
    "innerHTML",
    if truthy(rotating.val) {
      pause_icon.val
    } else {
      v(
        "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M19 8a8 8 0 1 0 1 7M19 3v5h-5\" /></svg>",
      )
    },
  )
  |> ignore
  undef()
}

///|
fn animate(time : V) -> V {
  let delta : V = if truthy(last.val) {
    call(global_value("Math"), "min", [
      v((number(time) - number(last.val)) / 1000.0),
      v(0.1),
    ])
  } else {
    v(0)
  }
  ({
    last.val = time
    last.val
  })
  |> ignore
  if truthy(v(!truthy(prop(global_value("document"), "hidden")))) {
    if truthy(then_value(opt(hero.val, "visible"), () => rotating.val)) {
      put(prop(hero.val, "controls"), "autoRotate", v(true)) |> ignore
      call(prop(hero.val, "controls"), "update", [delta]) |> ignore
    } else if truthy(hero.val) {
      put(prop(hero.val, "controls"), "autoRotate", v(false)) |> ignore
    }
    if truthy(
        then_value(then_value(opt(viewer.val, "visible"), () => playing.val), () => {
          v(!truthy(busy.val))
        }),
      ) {
      ({
        frame.val = combine(
          frame.val,
          v(
            number(delta) *
            50.0 *
            number(
              invoke(global_value("Number"), [
                prop(invoke(query_node.val, [v("speed")]), "value"),
              ]),
            ),
          ),
        )
        frame.val
      })
      |> ignore
      if truthy(
          v(
            number(frame.val) >=
            number(prop(prop(clip.val, "meta"), "frames")) - 1.0,
          ),
        ) {
        if truthy(looping.val) {
          ({
            frame.val = v(
              number(frame.val).mod(
                number(v(number(prop(prop(clip.val, "meta"), "frames")) - 1.0)),
              ),
            )
            frame.val
          })
          |> ignore
        } else {
          ({
            frame.val = v(number(prop(prop(clip.val, "meta"), "frames")) - 1.0)
            frame.val
          })
          |> ignore
          play(v(false)) |> ignore
        }
      }
      reflect_frame() |> ignore
    }
  }
  invoke(global_value("requestAnimationFrame"), [v(animate)]) |> ignore
  undef()
}

///|
fn start() -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let group_6591 : V = wait(() => invoke(prop(api_bindings, "load_1"), []))
      let e1_viewer : V = prop(group_6591, "E1Viewer")
      let load_assets : V = prop(group_6591, "loadAssets")
      let load_file : V = prop(group_6591, "loadFile")
      let group_6667 : V = wait(() => {
        call(global_value("Promise"), "all", [
          sequence([
            invoke(load_assets, []),
            invoke(load_file, [v("retrained-14000/manifest.json")]),
            invoke(load_file, [v("retrained-7000/manifest.json")]),
            invoke(load_file, [v("panel-7000-anatomical/manifest.json")]),
            invoke(load_file, [v("panel-7000/manifest.json")]),
          ]),
        ])
      })
      let model : V = opt(group_6667, "0")
      let final_value : V = opt(group_6667, "1")
      let mid : V = opt(group_6667, "2")
      let calibrated : V = opt(group_6667, "3")
      let original : V = opt(group_6667, "4")
      @host.checked(() => {
        assets.val = model
        assets.val
      })
      |> ignore
      @host.checked(() => {
        call(libraries.val, "set", [v("14000"), prop(final_value, "clips")])
      })
      |> ignore
      @host.checked(() => {
        call(libraries.val, "set", [v("7000"), prop(mid, "clips")])
      })
      |> ignore
      @host.checked(() => {
        call(libraries.val, "set", [v("calibrated"), prop(calibrated, "clips")])
      })
      |> ignore
      @host.checked(() => {
        call(libraries.val, "set", [v("original"), prop(original, "clips")])
      })
      |> ignore
      @host.checked(() => {
        call(libraries.val, "set", [
          v("references"),
          prop(prop(model, "manifest"), "clips"),
        ])
      })
      |> ignore
      @host.checked(() => {
        put(
          prop(assets.val, "manifest"),
          "clips",
          call(
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(libraries.val, "values", []),
                  ]),
                ),
              ]).cast(),
            ),
            "flat",
            [],
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        hero.val = make(e1_viewer, [
          invoke(query_node.val, [v("hero-canvas")]),
          assets.val,
          obj([("hero", v(true))]),
        ])
        hero.val
      })
      |> ignore
      @host.checked(() => {
        viewer.val = make(e1_viewer, [
          invoke(query_node.val, [v("motion-canvas")]),
          assets.val,
        ])
        viewer.val
      })
      |> ignore
      @host.checked(() => {
        put(invoke(query_node.val, [v("model-loading")]), "hidden", v(true))
      })
      |> ignore
      @host.checked(() => {
        put(invoke(query_node.val, [v("hero-rotate")]), "disabled", v(false))
      })
      |> ignore
      @host.checked(() => reflect_rotation()) |> ignore
      let requested : V = @host.checked(() => {
        call(
          make(global_value("URLSearchParams"), [
            prop(global_value("location"), "search"),
          ]),
          "get",
          [v("motion")],
        )
      })
      let key : V = @host.checked(() => {
        coalesce(
          call(
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(libraries.val, "keys", []),
                  ]),
                ),
              ]).cast(),
            ),
            "find",
            [
              v((k : V) => {
                call(call(libraries.val, "get", [k]), "some", [
                  v((m : V) => v(same(prop(m, "id"), requested))),
                ])
              }),
            ],
          ),
          () => v("14000"),
        )
      })
      @host.checked(() => {
        put(
          model_picker.val,
          "disabled",
          put(motion_picker.val, "disabled", v(false)),
        )
      })
      |> ignore
      wait(() => select_library(key, obj([("id", requested)]))) |> ignore
      @host.checked(() => {
        invoke(global_value("requestAnimationFrame"), [v(animate)])
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("model-loading")]),
            "textContent",
            put(
              invoke(query_node.val, [v("stage-loading")]),
              "textContent",
              v(
                string(prop(error_value, "message")) +
                "。请刷新页面重试；三维展示需要 WebGL。",
              ),
            ),
          )
        })
        |> ignore
        @host.checked(() => {
          call(invoke(query_node.val, [v("motion-stage")]), "setAttribute", [
            v("aria-busy"),
            v("false"),
          ])
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
let number_value : Ref[V] = Ref(undef())

///|
let date : Ref[V] = Ref(undef())

///|
fn svg(tag : V, attrs : V, content : V) -> V {
  let node : V = call(global_value("document"), "createElementNS", [
    v("http://www.w3.org/2000/svg"),
    tag,
  ])
  call(call(global_value("Object"), "entries", [attrs]), "forEach", [
    v((arg_0 : V) => {
      let group_8409 : V = arg_0
      let k : V = opt(group_8409, "0")
      let v_value : V = opt(group_8409, "1")
      call(node, "setAttribute", [k, v_value])
    }),
  ])
  |> ignore
  if truthy(v(!same(content, undef()))) {
    put(node, "textContent", content) |> ignore
  }
  return node
}

///|
fn draw_chart(points : V) -> V {
  let plot : V = invoke(query_node.val, [v("loss-plot")])
  let rows : V = invoke(
    prop(prop(api_bindings, "dependency_0"), "chartPoints"),
    [points],
  )
  call(plot, "replaceChildren", []) |> ignore
  if truthy(v(!truthy(prop(rows, "length")))) {
    call(plot, "append", [
      svg(
        v("text"),
        obj([
          ("x", v(320)),
          ("y", v(130)),
          ("text-anchor", v("middle")),
          ("fill", v("#606067")),
          ("font-size", v(14)),
        ]),
        v("暂无可用损失数据"),
      ),
    ])
    |> ignore
    return undef()
  }
  let first : V = prop(lookup(rows, v(0)), "iteration")
  let last_row : V = call(rows, "at", [v(-1.0)])
  let max : V = v(
    number(
      call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(rows, "map", [v((p : V) => prop(p, "world_loss"))]),
            ]),
          ),
        ]).cast(),
      ),
    ) *
    1.06,
  )
  let x : V = v((v_value : V) => {
    combine(
      v(48),
      v(
        (number(v_value) - number(first)) /
        number(
          call(global_value("Math"), "max", [
            v(1),
            v(number(prop(last_row, "iteration")) - number(first)),
          ]),
        ) *
        570.0,
      ),
    )
  })
  let y : V = v((v_value : V) => {
    v(
      220.0 -
      number(v_value) /
      number(call(global_value("Math"), "max", [v(0.001), max])) *
      200.0,
    )
  })
  for i = v(0); truthy(v(number(i) <= 4.0)); i = v(number(i) + 1.0) {
    let value : V = v(number(max) * number(i) / 4.0)
    let yy : V = invoke(y, [value])
    call(plot, "append", [
      svg(
        v("line"),
        obj([
          ("x1", v(48)),
          ("x2", v(618)),
          ("y1", yy),
          ("y2", yy),
          ("stroke", v("#dcdce0")),
          ("stroke-dasharray", if truthy(i) { v("3 5") } else { v("none") }),
        ]),
        undef(),
      ),
    ])
    |> ignore
    call(plot, "append", [
      svg(
        v("text"),
        obj([
          ("x", v(39)),
          ("y", combine(yy, v(4))),
          ("text-anchor", v("end")),
          ("fill", v("#606067")),
          ("font-size", v(11)),
        ]),
        call(value, "toFixed", [v(2)]),
      ),
    ])
    |> ignore
  }
  let d : V = call(
    call(rows, "map", [
      v((p : V, i : V) => {
        v(
          string(if truthy(i) { v("L") } else { v("M") }) +
          string(call(invoke(x, [prop(p, "iteration")]), "toFixed", [v(2)])) +
          "," +
          string(call(invoke(y, [prop(p, "world_loss")]), "toFixed", [v(2)])),
        )
      }),
    ]),
    "join",
    [v(" ")],
  )
  call(plot, "append", [
    svg(
      v("path"),
      obj([
        ("d", v(string(d) + " L618,220 L48,220 Z")),
        ("fill", v("#006f63")),
        ("opacity", v(0.06)),
      ]),
      undef(),
    ),
  ])
  |> ignore
  call(plot, "append", [
    svg(
      v("path"),
      obj([
        ("d", d),
        ("fill", v("none")),
        ("stroke", v("#006f63")),
        ("stroke-width", v(2)),
        ("stroke-linejoin", v("round")),
      ]),
      undef(),
    ),
  ])
  |> ignore
  call(plot, "append", [
    svg(
      v("circle"),
      obj([
        ("cx", invoke(x, [prop(last_row, "iteration")])),
        ("cy", invoke(y, [prop(last_row, "world_loss")])),
        ("r", v(3.5)),
        ("fill", v("#006f63")),
      ]),
      undef(),
    ),
  ])
  |> ignore
  for
    p in entries(
      sequence([
        lookup(rows, v(0)),
        lookup(
          rows,
          call(global_value("Math"), "floor", [v(scalar(rows, "length") / 2.0)]),
        ),
        last_row,
      ]),
    ) {
    call(plot, "append", [
      svg(
        v("text"),
        obj([
          ("x", invoke(x, [prop(p, "iteration")])),
          ("y", v(245)),
          ("text-anchor", v("middle")),
          ("fill", v("#606067")),
          ("font-size", v(11)),
        ]),
        call(number_value.val, "format", [prop(p, "iteration")]),
      ),
    ])
    |> ignore
  }
  call(plot, "setAttribute", [
    v("aria-label"),
    v(
      "世界模型损失，第 " +
      string(first) +
      " 至 " +
      string(prop(last_row, "iteration")) +
      " 轮；最新 " +
      string(
        call(prop(call(points, "at", [v(-1.0)]), "world_loss"), "toFixed", [
          v(5),
        ]),
      ),
    ),
  ])
  |> ignore
  undef()
}

///|
let refreshing : Ref[V] = Ref(undef())

///|
let last_data : Ref[V] = Ref(undef())

///|
fn refresh_status() -> V {
  promise(() => {
    if truthy(refreshing.val) {
      return undef()
    }
    @host.checked(() => {
      refreshing.val = v(true)
      refreshing.val
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("refresh-status")]), "disabled", v(true))
    })
    |> ignore
    {
      defer {
        @host.checked(() => {
          refreshing.val = v(false)
          refreshing.val
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("refresh-status")]),
            "disabled",
            v(false),
          )
        })
        |> ignore
      }
      let attempted = wrap_async(() => {
        let mut data : V = undef()
        let mut live : V = v(false)
        let attempted = wrap_async(() => {
          let response : V = wait(() => {
            invoke(global_value("fetch"), [
              make(global_value("URL"), [
                v("./__e1/status"),
                prop(global_value("document"), "baseURI"),
              ]),
              obj([
                ("cache", v("no-store")),
                (
                  "signal",
                  call(global_value("AbortSignal"), "timeout", [v(22000)]),
                ),
              ]),
            ])
          })
          if truthy(v(!truthy(prop(response, "ok")))) {
            return @host.reject(
              invoke(global_value("Error"), [v("无实时连接")]),
            )
          }
          ({
            data = invoke(
              prop(prop(api_bindings, "dependency_0"), "validateStatus"),
              [wait(() => call(response, "json", []))],
            )
            data
          })
          |> ignore
          @host.checked(() => {
            live = v(true)
            live
          })
          |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            ignore(thrown)
            if truthy(last_data.val) {
              @host.checked(() => {
                data = last_data.val
                data
              })
              |> ignore
            } else {
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  make(global_value("URL"), [
                    v("./e1/training.json"),
                    prop(global_value("document"), "baseURI"),
                  ]),
                  obj([("cache", v("no-store"))]),
                ])
              })
              if truthy(v(!truthy(prop(response, "ok")))) {
                return @host.reject(
                  invoke(global_value("Error"), [v("训练记录暂不可用")]),
                )
              }
              ({
                data = invoke(
                  prop(prop(api_bindings, "dependency_0"), "validateStatus"),
                  [wait(() => call(response, "json", []))],
                )
                data
              })
              |> ignore
            }
          }
        }
        @host.checked(() => {
          last_data.val = data
          last_data.val
        })
        |> ignore
        let fresh : V = @host.checked(() => {
          v(
            number(call(global_value("Date"), "now", [])) -
            number(
              call(global_value("Date"), "parse", [prop(data, "observed_at")]),
            ) <
            120000.0,
          )
        })
        let labels : V = obj([
          ("running", v("训练中")),
          ("completed", v("训练已结束")),
          ("stopped", v("训练已停止")),
          ("failed", v("训练异常")),
        ])
        let label : V = if truthy(
            fallback(v(!truthy(live)), () => v(!truthy(fresh))),
          ) {
          v("记录：" + string(lookup(labels, prop(data, "state"))))
        } else {
          lookup(labels, prop(data, "state"))
        }
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("training-badge")]),
            "textContent",
            label,
          )
        })
        |> ignore
        @host.checked(() => {
          put(invoke(query_node.val, [v("hero-state")]), "textContent", label)
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("hero-iteration")]),
            "textContent",
            v(
              "第 " +
              string(
                call(number_value.val, "format", [prop(data, "iteration")]),
              ) +
              " 轮",
            ),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("iteration")]),
            "textContent",
            call(number_value.val, "format", [prop(data, "iteration")]),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(invoke(query_node.val, [v("progress-fill")]), "style"),
            "width",
            v(string(v(number(prop(data, "iteration")) / 140.0)) + "%"),
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            invoke(query_node.val, [v("training-progress")]),
            "setAttribute",
            [
              v("aria-valuenow"),
              invoke(global_value("String"), [prop(data, "iteration")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("progress-percent")]),
            "textContent",
            v(
              string(
                call(v(number(prop(data, "iteration")) / 140.0), "toFixed", [
                  v(1),
                ]),
              ) +
              "%",
            ),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("phase")]),
            "textContent",
            if truthy(v(same(prop(data, "state"), v("completed")))) {
              v("训练已完成")
            } else if truthy(v(number(prop(data, "iteration")) < 500.0)) {
              v("世界模型预热")
            } else {
              v("世界模型 + 策略 + 价值")
            },
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("checkpoint")]),
            "textContent",
            if truthy(prop(data, "checkpoint")) {
              v(
                "第 " +
                string(
                  call(number_value.val, "format", [
                    prop(prop(data, "checkpoint"), "iteration"),
                  ]),
                ) +
                " 轮",
              )
            } else {
              v("尚未保存")
            },
          )
        })
        |> ignore
        if truthy(
            @host.checked(() => {
              call(global_value("Number"), "isInteger", [
                prop(data, "environments"),
              ])
            }),
          ) {
          @host.checked(() => {
            put(
              invoke(query_node.val, [v("environment-count")]),
              "textContent",
              call(number_value.val, "format", [prop(data, "environments")]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(query_node.val, [v("current-config")]),
              "textContent",
              v(
                string(prop(data, "environments")) +
                " 环境 · W" +
                string(prop(data, "world_window")) +
                " / H" +
                string(prop(data, "horizon")),
              ),
            )
          })
          |> ignore
        }
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("status-freshness")]),
            "textContent",
            v(
              string(
                if truthy(prop(data, "anatomical_retrain")) {
                  v("手臂校准后重训 · ")
                } else {
                  v("")
                },
              ) +
              string(
                if truthy(then_value(live, () => fresh)) {
                  v("已连接 Spark · 每 30 秒刷新")
                } else {
                  v("状态快照 · 当前未实时连接")
                },
              ) +
              " · " +
              string(invoke(date.val, [prop(data, "observed_at")])) +
              "（北京时间）",
            ),
          )
        })
        |> ignore
        let rate : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_0"), "estimateRate"), [
            prop(data, "points"),
          ])
        })
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("chart-note")]),
            "textContent",
            v(
              "实测日志" +
              string(
                if truthy(rate) {
                  v(
                    " · 当前阶段约 " +
                    string(call(rate, "toFixed", [v(2)])) +
                    " 秒/轮",
                  )
                } else {
                  v("")
                },
              ) +
              " · 不代表动作完成率",
            ),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("latest-loss")]),
            "textContent",
            if truthy(prop(prop(data, "points"), "length")) {
              call(
                prop(call(prop(data, "points"), "at", [v(-1.0)]), "world_loss"),
                "toFixed",
                [v(5)],
              )
            } else {
              v("—")
            },
          )
        })
        |> ignore
        @host.checked(() => {
          draw_chart(call(prop(data, "points"), "slice", [v(-300.0)]))
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          @host.checked(() => {
            put(
              invoke(query_node.val, [v("training-badge")]),
              "textContent",
              v("状态暂不可用"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(query_node.val, [v("status-freshness")]),
              "textContent",
              v(string(prop(error_value, "message")) + "，可稍后刷新。"),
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
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  query_node.val = v((id : V) => {
    call(global_value("document"), "getElementById", [id])
  })
  reduce.val = invoke(global_value("matchMedia"), [
    v("(prefers-reduced-motion: reduce)"),
  ])
  names.val = obj([
    ("dance1", v("舞蹈")),
    ("0_boxing", v("拳击 I")),
    ("135_02", v("动作 135_02")),
    ("02_boxing", v("拳击 II")),
  ])
  play_icon.val = v(
    "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"m9 5 11 7-11 7Z\" /></svg>",
  )
  pause_icon.val = v(
    "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M8 5h2v14H8zM15 5h2v14h-2z\" /></svg>",
  )
  frame.val = v(0)
  playing.val = v(false)
  rotating.val = v(!truthy(prop(reduce.val, "matches")))
  looping.val = v(true)
  last.val = v(0)
  busy.val = v(true)
  ticket.val = v(0)
  clips.val = make(global_value("Map"), [])
  libraries.val = make(global_value("Map"), [])
  model_picker.val = invoke(query_node.val, [v("replay-model")])
  motion_picker.val = invoke(query_node.val, [v("replay-motion")])
  put(
    model_picker.val,
    "onchange",
    v(() => {
      let previous : V = call(
        prop(prop(assets.val, "manifest"), "clips"),
        "find",
        [v((m : V) => v(same(prop(m, "id"), prop(motion_picker.val, "value"))))],
      )
      select_library(prop(model_picker.val, "value"), previous) |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    motion_picker.val,
    "onchange",
    v(() => choose(prop(motion_picker.val, "value"), undef())),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("play")]),
    "onclick",
    v(() => {
      if truthy(
          v(
            number(frame.val) >=
            number(prop(prop(clip.val, "meta"), "frames")) - 1.0,
          ),
        ) {
        ({
          frame.val = v(0)
          frame.val
        })
        |> ignore
      }
      play(v(!truthy(playing.val))) |> ignore
      reflect_frame() |> ignore
      undef()
    }),
  )
  |> ignore
  call(invoke(query_node.val, [v("timeline")]), "addEventListener", [
    v("input"),
    v(() => {
      play(v(false)) |> ignore
      ({
        frame.val = invoke(global_value("Number"), [
          prop(invoke(query_node.val, [v("timeline")]), "value"),
        ])
        frame.val
      })
      |> ignore
      reflect_frame() |> ignore
      undef()
    }),
  ])
  |> ignore
  put(
    invoke(query_node.val, [v("repeat")]),
    "onclick",
    v(() => {
      ({
        looping.val = v(!truthy(looping.val))
        looping.val
      })
      |> ignore
      call(invoke(query_node.val, [v("repeat")]), "setAttribute", [
        v("aria-pressed"),
        invoke(global_value("String"), [looping.val]),
      ])
      |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("hero-rotate")]),
    "onclick",
    v(() => {
      ({
        rotating.val = v(!truthy(rotating.val))
        rotating.val
      })
      |> ignore
      reflect_rotation() |> ignore
      undef()
    }),
  )
  |> ignore
  call(reduce.val, "addEventListener", [
    v("change"),
    v(() => {
      if truthy(prop(reduce.val, "matches")) {
        ({
          rotating.val = v(false)
          rotating.val
        })
        |> ignore
        play(v(false)) |> ignore
        reflect_rotation() |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(
    call(global_value("document"), "querySelectorAll", [v("[data-view]")]),
    "forEach",
    [
      v((button : V) => {
        put(
          button,
          "onclick",
          v(() => {
            if truthy(v(!truthy(viewer.val))) {
              return undef()
            }
            call(
              call(global_value("document"), "querySelectorAll", [
                v("[data-view]"),
              ]),
              "forEach",
              [
                v((b : V) => {
                  call(b, "setAttribute", [
                    v("aria-pressed"),
                    invoke(global_value("String"), [v(same(b, button))]),
                  ])
                }),
              ],
            )
            |> ignore
            call(viewer.val, "setView", [prop(prop(button, "dataset"), "view")])
            |> ignore
            if truthy(clip.val) {
              reflect_frame() |> ignore
            }
            undef()
          }),
        )
        |> ignore
        undef()
      }),
    ],
  )
  |> ignore
  call(global_value("document"), "addEventListener", [
    v("visibilitychange"),
    v(() => {
      ({
        last.val = v(0)
        last.val
      })
      |> ignore
      undef()
    }),
  ])
  |> ignore
  start() |> ignore
  number_value.val = make(prop(global_value("Intl"), "NumberFormat"), [
    v("en-US"),
  ])
  date.val = v((value : V) => {
    call(
      make(prop(global_value("Intl"), "DateTimeFormat"), [
        v("zh-CN"),
        obj([
          ("month", v("numeric")),
          ("day", v("numeric")),
          ("hour", v("2-digit")),
          ("minute", v("2-digit")),
          ("second", v("2-digit")),
          ("hour12", v(false)),
          ("timeZone", v("Asia/Shanghai")),
        ]),
      ]),
      "format",
      [make(global_value("Date"), [value])],
    )
  })
  refreshing.val = v(false)
  put(
    invoke(query_node.val, [v("refresh-status")]),
    "onclick",
    v(refresh_status),
  )
  |> ignore
  refresh_status() |> ignore
  invoke(global_value("setInterval"), [
    v(() => {
      if truthy(v(!truthy(prop(global_value("document"), "hidden")))) {
        refresh_status() |> ignore
      }
      undef()
    }),
    v(30000),
  ])
  |> ignore
  obj([])
}
