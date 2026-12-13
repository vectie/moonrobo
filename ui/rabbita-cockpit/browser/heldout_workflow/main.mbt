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
  fallback,
  then_value,
  default_value,
  optional_method,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let query_node : Ref[V] = Ref(undef())

///|
let fixed : Ref[V] = Ref(undef())

///|
let signed : Ref[V] = Ref(undef())

///|
let title : Ref[V] = Ref(undef())

///|
let labels : Ref[V] = Ref(undef())

///|
let base : Ref[V] = Ref(undef())

///|
let replay_u_r_l : Ref[V] = Ref(undef())

///|
let panel : Ref[V] = Ref(undef())

///|
let workflow : Ref[V] = Ref(undef())

///|
let active : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
fn tag(kind : V, text : V, parent : V, class_name : V) -> V {
  let el : V = call(global_value("document"), "createElement", [kind])
  if truthy(v(exists(text))) {
    put(el, "textContent", text) |> ignore
  }
  if truthy(class_name) {
    put(el, "className", class_name) |> ignore
  }
  call(parent, "append", [el]) |> ignore
  return el
}

///|
fn load(path : V, type_value : V, signal : V) -> V {
  promise(() => {
    let res : V = wait(() => {
      invoke(global_value("fetch"), [
        make(global_value("URL"), [path, base.val]),
        obj([("signal", signal)]),
      ])
    })
    if truthy(v(!truthy(prop(res, "ok")))) {
      return @host.reject(
        invoke(global_value("Error"), [
          combine(v("读取数据失败 "), prop(res, "status")),
        ]),
      )
    }
    return @host.checked(() => call(res, string(type_value), []))
  })
}

///|
fn overview() -> V {
  let n : V = prop(prop(panel.val, "clips"), "length")
  let avg : V = v((values : V) => {
    v(
      number(call(values, "reduce", [v((a : V, b : V) => combine(a, b)), v(0)])) /
      number(n),
    )
  })
  let delta : V = v((k : V) => {
    invoke(avg, [
      call(prop(workflow.val, "clips"), "map", [
        v((c : V) => {
          v(number(lookup(prop(c, "g1"), k)) - number(lookup(prop(c, "e1"), k)))
        }),
      ]),
    ])
  })
  let scores : V = call(
    prop(prop(api_bindings, "dependency_0"), "robots"),
    "map",
    [
      v((r : V) => {
        invoke(avg, [
          call(prop(panel.val, "clips"), "map", [
            v((c : V) => prop(lookup(c, r), "score")),
          ]),
        ])
      }),
    ],
  )
  let completed : V = call(
    prop(prop(api_bindings, "dependency_0"), "robots"),
    "map",
    [
      v((r : V) => {
        prop(
          call(prop(panel.val, "clips"), "filter", [
            v((c : V) => prop(lookup(c, r), "completed")),
          ]),
          "length",
        )
      }),
    ],
  )
  let shared : V = invoke(delta, [v("shared")])
  let tail : V = invoke(delta, [v("tail")])
  let gap : V = v(number(lookup(scores, v(0))) - number(lookup(scores, v(1))))
  if truthy(
      v(
        number(
          call(global_value("Math"), "abs", [
            v(number(combine(shared, tail)) - number(gap)),
          ]),
        ) >
        1.0e-7,
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("累计分差核对失败")]),
    )
  }
  let passed : V = prop(
    call(prop(workflow.val, "clips"), "filter", [
      v((c : V) => prop(c, "screen_passed")),
    ]),
    "length",
  )
  let items : V = sequence([
    sequence([
      v("整段回报差"),
      invoke(signed.val, [gap]),
      combine(
        combine(
          combine(v("G1 "), invoke(fixed.val, [lookup(scores, v(0))])),
          v(" · E1 "),
        ),
        invoke(fixed.val, [lookup(scores, v(1))]),
      ),
    ]),
    sequence([
      v("双方都在执行时"),
      invoke(signed.val, [shared]),
      combine(
        combine(
          v("占总差 "),
          invoke(fixed.val, [v(100.0 * number(shared) / number(gap)), v(1)]),
        ),
        v("%"),
      ),
    ]),
    sequence([
      v("一方停止后"),
      invoke(signed.val, [tail]),
      combine(
        combine(
          combine(
            combine(v("完成数 G1 "), lookup(completed, v(0))),
            v("/40 · E1 "),
          ),
          lookup(completed, v(1)),
        ),
        v("/40"),
      ),
    ]),
  ])
  for element_1734 in entries(items) {
    let group_1734 : V = element_1734
    let label : V = opt(group_1734, "0")
    let value : V = opt(group_1734, "1")
    let detail : V = opt(group_1734, "2")
    let tile : V = tag(
      v("div"),
      absent,
      invoke(query_node.val, [v("overview")]),
      v("tile"),
    )
    tag(v("span"), label, tile, undef()) |> ignore
    tag(v("strong"), value, tile, undef()) |> ignore
    tag(v("small"), detail, tile, undef()) |> ignore
  }
  let note : V = tag(
    v("p"),
    combine(
      combine(
        v(
          "每条动作等权，差值均为 G1 减 E1。E1 几何筛查通过 ",
        ),
        passed,
      ),
      v("/40。"),
    ),
    prop(invoke(query_node.val, [v("overview")]), "parentElement"),
    undef(),
  )
  put(note, "className", v("overview-note")) |> ignore
  undef()
}

///|
fn read_track(
  meta : V,
  steps : V,
  expected_score : V,
  denominator : V,
  signal : V,
) -> V {
  promise(() => {
    let bytes : V = wait(() => {
      load(
        combine(v("workflow/"), prop(meta, "file")),
        v("arrayBuffer"),
        signal,
      )
    })
    let hash : V = call(
      call(global_value("Array"), "from", [
        make(global_value("Uint8Array"), [
          wait(() => {
            call(prop(global_value("crypto"), "subtle"), "digest", [
              v("SHA-256"),
              bytes,
            ])
          }),
        ]),
        v((b : V) => {
          call(call(b, "toString", [v(16)]), "padStart", [v(2), v("0")])
        }),
      ]),
      "join",
      [v("")],
    )
    if truthy(
        fallback(v(!same(hash, prop(meta, "sha256"))), () => {
          v(!same(prop(bytes, "byteLength"), v(number(steps) * 44.0)))
        }),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [v("逐步记录与动作不匹配")]),
      )
    }
    let data : V = @host.checked(() => make(global_value("DataView"), [bytes]))
    let sums : V = @host.checked(() => {
      make(global_value("Float64Array"), [combine(steps, v(1))])
    })
    let at : V = v((step : V, col : V) => {
      call(data, "getFloat32", [
        v(number(combine(v((number(step) - 1.0) * 11.0), col)) * 4.0),
        v(true),
      ])
    })
    for s = v(1); truthy(v(number(s) <= number(steps))); s = v(number(s) + 1.0) {
      @host.checked(() => {
        put(
          sums,
          string(s),
          combine(
            lookup(sums, v(number(s) - 1.0)),
            v(number(invoke(at, [s, v(0)])) / number(denominator)),
          ),
        )
      })
      |> ignore
    }
    if truthy(
        @host.checked(() => {
          v(
            number(
              call(global_value("Math"), "abs", [
                v(number(lookup(sums, steps)) - number(expected_score)),
              ]),
            ) >
            1.0e-7,
          )
        }),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [
          v("逐步回报与已发布分数不符"),
        ]),
      )
    }
    return obj([("at", at), ("sums", sums)])
  })
}

///|
fn render_stages() -> V {
  let group_2779 : V = active.val
  let c : V = prop(group_2779, "clip")
  let d : V = prop(group_2779, "detail")
  let common : V = prop(group_2779, "common")
  let diff : V = v((key : V) => {
    invoke(signed.val, [
      v(number(lookup(prop(d, "g1"), key)) - number(lookup(prop(d, "e1"), key))),
    ])
  })
  let stages : V = sequence([
    sequence([
      v("输入与训练"),
      combine(
        call(prop(d, "source_frames"), "toLocaleString", []),
        v(" 帧 · 同一源动作"),
      ),
      combine(
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(v("G1 Moves "), prop(workflow.val, "source_hz")),
                    v(" Hz → 控制 "),
                  ),
                  prop(panel.val, "control_hz"),
                ),
                v(" Hz。训练目录 G1 "),
              ),
              call(prop(workflow.val, "g1_catalog"), "toLocaleString", []),
            ),
            v(" 条，E1 "),
          ),
          prop(workflow.val, "e1_train"),
        ),
        v(
          " 条。双方目录与留出集的动作 ID 和源哈希重合均为 0。",
        ),
      ),
    ]),
    sequence([
      v("参考重定向"),
      v("G1 原生 29 轴 → E1 拟合 23 轴"),
      combine(
        combine(
          combine(
            combine(
              combine(
                v("E1 身体目标 RMS "),
                invoke(fixed.val, [
                  v(number(prop(d, "body_rms_m")) * 100.0),
                  v(2),
                ]),
              ),
              v(" cm，前臂方向平均误差 "),
            ),
            invoke(fixed.val, [
              prop(prop(d, "arm"), "mean_world_forearm_error_deg"),
              v(1),
            ]),
          ),
          v("°。"),
        ),
        if truthy(prop(d, "screen_passed")) {
          v("通过几何筛查。")
        } else {
          combine(
            combine(
              v("超限项："),
              call(
                call(prop(d, "screen_reasons"), "map", [
                  v((x : V) => {
                    fallback(
                      lookup(
                        obj([
                          ("task_body_rms", v("身体 RMS")),
                          ("stance_position", v("支撑足位置")),
                          ("sole_penetration", v("足底穿透")),
                        ]),
                        x,
                      ),
                      () => x,
                    )
                  }),
                ]),
                "join",
                [v("、")],
              ),
            ),
            v("。"),
          )
        },
      ),
    ]),
    sequence([
      v("共同执行"),
      combine(
        combine(
          combine(
            v("前 "),
            invoke(fixed.val, [
              v(number(common) / number(prop(panel.val, "control_hz"))),
              v(2),
            ]),
          ),
          v(" s · "),
        ),
        invoke(diff, [v("shared")]),
      ),
      combine(
        combine(
          combine(
            combine(
              combine(
                combine(v("相同的 "), call(common, "toLocaleString", [])),
                v(" 步内，G1 已赚取 "),
              ),
              invoke(fixed.val, [prop(prop(d, "g1"), "shared")]),
            ),
            v("，E1 已赚取 "),
          ),
          invoke(fixed.val, [prop(prop(d, "e1"), "shared")]),
        ),
        v("。均除以整段满分。"),
      ),
    ]),
    sequence([
      v("停止与结算"),
      combine(
        combine(
          combine(v("后续 "), invoke(diff, [v("tail")])),
          v(" → 总差 "),
        ),
        invoke(signed.val, [
          v(
            number(prop(prop(c, "g1"), "score")) -
            number(prop(prop(c, "e1"), "score")),
          ),
        ]),
      ),
      combine(
        call(
          call(prop(prop(api_bindings, "dependency_0"), "robots"), "map", [
            v((r : V) => {
              combine(
                combine(
                  combine(
                    combine(call(r, "toUpperCase", []), v(" 在 ")),
                    invoke(fixed.val, [
                      v(
                        number(prop(lookup(c, r), "steps")) /
                        number(prop(panel.val, "control_hz")),
                      ),
                      v(2),
                    ]),
                  ),
                  v(" s "),
                ),
                if truthy(prop(lookup(c, r), "completed")) {
                  v("完成")
                } else {
                  v("停止")
                },
              )
            }),
          ]),
          "join",
          [v("，")],
        ),
        v("。"),
      ),
    ]),
  ])
  call(invoke(query_node.val, [v("stages")]), "replaceChildren", []) |> ignore
  for element_3947 in entries(call(stages, "entries", [])) {
    let group_3947 : V = element_3947
    let i : V = opt(group_3947, "0")
    let group_3950 : V = opt(group_3947, "1")
    let label : V = opt(group_3950, "0")
    let metric : V = opt(group_3950, "1")
    let body : V = opt(group_3950, "2")
    let li : V = tag(
      v("li"),
      absent,
      invoke(query_node.val, [v("stages")]),
      undef(),
    )
    let h : V = tag(v("h3"), absent, li, undef())
    tag(
      v("span"),
      call(invoke(global_value("String"), [combine(i, v(1))]), "padStart", [
        v(2),
        v("0"),
      ]),
      h,
      undef(),
    )
    |> ignore
    call(h, "append", [label]) |> ignore
    tag(v("b"), metric, li, undef()) |> ignore
    tag(v("p"), body, li, undef()) |> ignore
  }
  undef()
}

///|
fn render_details() -> V {
  let group_4208 : V = active.val
  let clip : V = prop(group_4208, "clip")
  let detail : V = prop(group_4208, "detail")
  let tracks : V = prop(group_4208, "tracks")
  render_terms() |> ignore
  call(invoke(query_node.val, [v("stops")]), "replaceChildren", []) |> ignore
  for r in entries(prop(prop(api_bindings, "dependency_0"), "robots")) {
    let group_4324 : V = lookup(clip, r)
    let steps : V = prop(group_4324, "steps")
    let completed : V = prop(group_4324, "completed")
    let z : V = call(lookup(tracks, r), "at", [steps, v(1)])
    let tilt : V = call(lookup(tracks, r), "at", [steps, v(2)])
    let block : V = tag(
      v("div"),
      absent,
      invoke(query_node.val, [v("stops")]),
      v("outcome"),
    )
    tag(
      v("h3"),
      combine(
        combine(
          combine(
            combine(
              combine(call(r, "toUpperCase", []), v(" · ")),
              if truthy(completed) {
                v("完成动作")
              } else {
                v("提前终止")
              },
            ),
            v(" · 第 "),
          ),
          call(steps, "toLocaleString", []),
        ),
        v(" 步"),
      ),
      block,
      undef(),
    )
    |> ignore
    let triggers : V = call(
      sequence([
        if truthy(v(number(z) > 0.25)) {
          v("高度")
        } else {
          absent
        },
        if truthy(v(number(tilt) > 0.8)) {
          v("倾斜")
        } else {
          absent
        },
      ]),
      "filter",
      [global_value("Boolean")],
    )
    tag(
      v("p"),
      combine(
        combine(
          combine(
            combine(
              combine(v("高度误差 "), invoke(fixed.val, [z, v(4)])),
              v(" m，竖直分量误差 "),
            ),
            invoke(fixed.val, [tilt, v(4)]),
          ),
          v("。"),
        ),
        if truthy(prop(triggers, "length")) {
          combine(
            combine(v("触发"), call(triggers, "join", [v("和")])),
            v("判据。"),
          )
        } else {
          v("")
        },
      ),
      block,
      undef(),
    )
    |> ignore
    let rmse : V = prop(lookup(detail, r), "rmse")
    tag(
      v("p"),
      combine(
        combine(
          combine(
            combine(
              v("已执行段 RMS · 关节 "),
              invoke(fixed.val, [prop(rmse, "joint_rmse_rad"), v(3)]),
            ),
            v(" rad，根部相对身体位置 "),
          ),
          invoke(fixed.val, [
            v(number(prop(rmse, "root_relative_body_position_rmse_m")) * 100.0),
            v(2),
          ]),
        ),
        v(" cm。"),
      ),
      block,
      undef(),
    )
    |> ignore
  }
  undef()
}

///|
fn render_terms() -> V {
  let scope : V = prop(invoke(query_node.val, [v("terms-scope")]), "value")
  let clips : V = if truthy(v(same(scope, v("all")))) {
    prop(workflow.val, "clips")
  } else {
    sequence([prop(active.val, "detail")])
  }
  fn average(r : V, i : V) -> V {
    if truthy(v(!same(scope, v("window")))) {
      return v(
        number(
          call(clips, "reduce", [
            v((sum : V, c : V) => {
              combine(sum, lookup(prop(lookup(c, r), "shared_terms"), i))
            }),
            v(0),
          ]),
        ) /
        scalar(clips, "length"),
      )
    }
    let mut sum : V = v(0)
    for s = combine(
            v(
              number(prop(active.val, "peak")) -
              number(prop(panel.val, "control_hz")),
            ),
            v(1),
          )
        truthy(v(number(s) <= number(prop(active.val, "peak"))))
        s = v(number(s) + 1.0) {
      ({
        sum = combine(
          sum,
          call(lookup(prop(active.val, "tracks"), r), "at", [
            s,
            combine(v(3), i),
          ]),
        )
        sum
      })
      |> ignore
    }
    return v(
      number(sum) /
      (number(prop(prop(active.val, "clip"), "expected_steps")) * 0.1),
    )
  }
  let context : V = if truthy(v(same(scope, v("all")))) {
    v("40 条动作各自取共同执行段，再等权平均。")
  } else if truthy(v(same(scope, v("window")))) {
    combine(
      combine(
        combine(
          combine(
            v("所选动作 "),
            invoke(fixed.val, [
              v(
                (
                  number(prop(active.val, "peak")) -
                  number(prop(panel.val, "control_hz"))
                ) /
                number(prop(panel.val, "control_hz")),
              ),
              v(2),
            ]),
          ),
          v("–"),
        ),
        invoke(fixed.val, [
          v(
            number(prop(active.val, "peak")) /
            number(prop(panel.val, "control_hz")),
          ),
          v(2),
        ]),
      ),
      v(" s，双方均在执行。"),
    )
  } else {
    combine(
      combine(
        v("所选动作从开始至 "),
        invoke(fixed.val, [
          v(
            number(prop(active.val, "common")) /
            number(prop(panel.val, "control_hz")),
          ),
          v(2),
        ]),
      ),
      v(" s。"),
    )
  }
  put(
    invoke(query_node.val, [v("term-caption")]),
    "textContent",
    combine(
      context,
      v(
        "各项均除以各自动作的整段满分，正值表示 G1 得分较高。",
      ),
    ),
  )
  |> ignore
  call(invoke(query_node.val, [v("terms")]), "replaceChildren", []) |> ignore
  let rows : V = call(labels.val, "map", [
    v((name : V, i : V) => {
      obj([
        ("name", name),
        ("g", average(v("g1"), i)),
        ("e", average(v("e1"), i)),
      ])
    }),
  ])
  for
    element_5828 in entries(
      call(rows, "sort", [
        v((a : V, b : V) => {
          v(
            number(
              call(global_value("Math"), "abs", [
                v(scalar(b, "g") - number(prop(b, "e"))),
              ]),
            ) -
            number(
              call(global_value("Math"), "abs", [
                v(scalar(a, "g") - number(prop(a, "e"))),
              ]),
            ),
          )
        }),
      ]),
    ) {
    let group_5828 : V = element_5828
    let name : V = prop(group_5828, "name")
    let g : V = prop(group_5828, "g")
    let e : V = prop(group_5828, "e")
    let tr : V = tag(
      v("tr"),
      absent,
      invoke(query_node.val, [v("terms")]),
      undef(),
    )
    put(tag(v("th"), name, tr, undef()), "scope", v("row")) |> ignore
    for
      v_value in entries(
        sequence([
          invoke(fixed.val, [g]),
          invoke(fixed.val, [e]),
          invoke(signed.val, [v(number(g) - number(e))]),
        ]),
      ) {
      tag(v("td"), v_value, tr, undef()) |> ignore
    }
  }
  undef()
}

///|
let svg_n_s : Ref[V] = Ref(undef())

///|
fn svg_node(type_value : V, props : V, content : V) -> V {
  let n : V = call(global_value("document"), "createElementNS", [
    svg_n_s.val,
    type_value,
  ])
  for element_6195 in entries(call(global_value("Object"), "entries", [props])) {
    let group_6195 : V = element_6195
    let key : V = opt(group_6195, "0")
    let v_value : V = opt(group_6195, "1")
    call(n, "setAttribute", [key, invoke(global_value("String"), [v_value])])
    |> ignore
  }
  if truthy(v(!same(content, undef()))) {
    put(n, "textContent", content) |> ignore
  }
  call(invoke(query_node.val, [v("plot")]), "append", [n]) |> ignore
  return n
}

///|
fn render_graph() -> V {
  if truthy(v(!truthy(active.val))) {
    return undef()
  }
  let group_6401 : V = active.val
  let clip : V = prop(group_6401, "clip")
  let tracks : V = prop(group_6401, "tracks")
  let common : V = prop(group_6401, "common")
  let mode : V = prop(invoke(query_node.val, [v("metric")]), "value")
  let is_return : V = v(same(mode, v("return")))
  let n : V = prop(clip, "expected_steps")
  let hz : V = prop(panel.val, "control_hz")
  let col : V = if truthy(v(same(mode, v("height")))) { v(1) } else { v(2) }
  let val : V = v((r : V, s : V) => {
    if truthy(is_return) {
      lookup(
        prop(lookup(tracks, r), "sums"),
        call(global_value("Math"), "min", [s, prop(lookup(clip, r), "steps")]),
      )
    } else {
      call(lookup(tracks, r), "at", [s, col])
    }
  })
  let threshold : V = if truthy(v(same(mode, v("height")))) {
    v(0.25)
  } else {
    v(0.8)
  }
  let mut lo : V = v(0)
  let mut hi : V = if truthy(is_return) { v(0.1) } else { threshold }
  for r in entries(prop(prop(api_bindings, "dependency_0"), "robots")) {
    for s = (if truthy(is_return) { v(0) } else { v(1) })
        truthy(v(number(s) <= number(prop(lookup(clip, r), "steps"))))
        s = v(number(s) + 1.0) {
      let v_value : V = invoke(val, [r, s])
      ({
        lo = call(global_value("Math"), "min", [lo, v_value])
        lo
      })
      |> ignore
      ({
        hi = call(global_value("Math"), "max", [hi, v_value])
        hi
      })
      |> ignore
    }
  }
  let w : V = call(global_value("Math"), "max", [
    v(290),
    prop(invoke(query_node.val, [v("plot")]), "clientWidth"),
  ])
  let h : V = v(190)
  let left : V = v(38)
  let right : V = v(number(w) - 12.0)
  let top : V = v(14)
  let bottom : V = v(number(h) - 26.0)
  call(invoke(query_node.val, [v("plot")]), "setAttribute", [
    v("viewBox"),
    v("0 0 " + string(w) + " " + string(h)),
  ])
  |> ignore
  call(invoke(query_node.val, [v("plot")]), "replaceChildren", []) |> ignore
  let x : V = v((s : V) => {
    combine(left, v((number(right) - number(left)) * number(s) / number(n)))
  })
  let y : V = v((v_value : V) => {
    v(
      number(bottom) -
      (number(v_value) - number(lo)) /
      (number(hi) - number(lo)) *
      (number(bottom) - number(top)),
    )
  })
  let line : V = v((x1 : V, y1 : V, x2 : V, y2 : V, props : V) => {
    svg_node(
      v("line"),
      merge([
        obj([("x1", x1), ("y1", y1), ("x2", x2), ("y2", y2)]),
        props,
        obj([]),
      ]),
      undef(),
    )
  })
  for i = v(0); truthy(v(number(i) < 4.0)); i = v(number(i) + 1.0) {
    let v_value : V = combine(
      lo,
      v((number(hi) - number(lo)) * number(i) / 3.0),
    )
    invoke(line, [
      left,
      invoke(y, [v_value]),
      right,
      invoke(y, [v_value]),
      obj([("stroke", v("#dce4e2"))]),
    ])
    |> ignore
    svg_node(
      v("text"),
      obj([
        ("x", v(number(left) - 4.0)),
        ("y", combine(invoke(y, [v_value]), v(4))),
        ("text-anchor", v("end")),
      ]),
      invoke(fixed.val, [v_value, v(2)]),
    )
    |> ignore
  }
  for
    s in entries(
      sequence([
        v(0),
        call(global_value("Math"), "round", [v(number(n) / 2.0)]),
        n,
      ]),
    ) {
    svg_node(
      v("text"),
      obj([
        ("x", invoke(x, [s])),
        ("y", v(number(h) - 6.0)),
        (
          "text-anchor",
          if truthy(v(same(s, v(0)))) {
            v("start")
          } else if truthy(v(same(s, n))) {
            v("end")
          } else {
            v("middle")
          },
        ),
      ]),
      combine(invoke(fixed.val, [v(number(s) / number(hz)), v(1)]), v(" s")),
    )
    |> ignore
  }
  if truthy(v(!truthy(is_return))) {
    invoke(line, [
      left,
      invoke(y, [threshold]),
      right,
      invoke(y, [threshold]),
      obj([("stroke", v("#936b28")), ("stroke-dasharray", v("7 4"))]),
    ])
    |> ignore
  }
  invoke(line, [
    invoke(x, [common]),
    top,
    invoke(x, [common]),
    bottom,
    obj([("stroke", v("#343f42")), ("stroke-dasharray", v("2 2"))]),
  ])
  |> ignore
  for r in entries(prop(prop(api_bindings, "dependency_0"), "robots")) {
    let start : V = if truthy(is_return) { v(0) } else { v(1) }
    let end : V = prop(lookup(clip, r), "steps")
    let stride : V = call(global_value("Math"), "max", [
      v(1),
      call(global_value("Math"), "ceil", [
        v((number(end) - number(start)) / (number(right) - number(left))),
      ]),
    ])
    let pts : V = sequence([])
    let put_value : V = v((s : V) => {
      call(pts, "push", [
        combine(
          combine(call(invoke(x, [s]), "toFixed", [v(2)]), v(",")),
          call(invoke(y, [invoke(val, [r, s])]), "toFixed", [v(2)]),
        ),
      ])
    })
    invoke(put_value, [start]) |> ignore
    for s = start; truthy(v(number(s) <= number(end))); s = combine(s, stride) {
      let last : V = call(global_value("Math"), "min", [
        end,
        v(number(combine(s, stride)) - 1.0),
      ])
      let mut min : V = s
      let mut max : V = s
      for i = combine(s, v(1))
          truthy(v(number(i) <= number(last)))
          i = v(number(i) + 1.0) {
        if truthy(
            v(number(invoke(val, [r, i])) < number(invoke(val, [r, min]))),
          ) {
          ({
            min = i
            min
          })
          |> ignore
        }
        if truthy(
            v(number(invoke(val, [r, i])) > number(invoke(val, [r, max]))),
          ) {
          ({
            max = i
            max
          })
          |> ignore
        }
      }
      invoke(put_value, [call(global_value("Math"), "min", [min, max])])
      |> ignore
      if truthy(v(!same(min, max))) {
        invoke(put_value, [call(global_value("Math"), "max", [min, max])])
        |> ignore
      }
    }
    invoke(put_value, [end]) |> ignore
    if truthy(then_value(is_return, () => v(number(end) < number(n)))) {
      invoke(put_value, [n]) |> ignore
    }
    svg_node(
      v("polyline"),
      obj([
        ("points", call(pts, "join", [v(" ")])),
        ("fill", v("none")),
        (
          "stroke",
          if truthy(v(same(r, v("g1")))) {
            v("#00685e")
          } else {
            v("#96401e")
          },
        ),
        ("stroke-width", v(2.4)),
        (
          "stroke-dasharray",
          if truthy(v(same(r, v("g1")))) {
            v("none")
          } else {
            v("7 3")
          },
        ),
      ]),
      undef(),
    )
    |> ignore
  }
  put(
    active.val,
    "cursor",
    invoke(line, [
      v(0),
      top,
      v(0),
      bottom,
      obj([("stroke", v("#74837f")), ("stroke-width", v(1))]),
    ]),
  )
  |> ignore
  put(active.val, "X", x) |> ignore
  put(active.val, "limits", sequence([left, right])) |> ignore
  put(
    invoke(query_node.val, [v("plot-caption")]),
    "textContent",
    if truthy(is_return) {
      v(
        "每步实得奖励除以整段满分后累加。机器人停止后，累计值保持不变。",
      )
    } else {
      v(
        "误差相对于该机器人自己的参考姿态。虚线阈值对应终止条件，曲线止于最后一个真实步。",
      )
    },
  )
  |> ignore
  render_cursor() |> ignore
  undef()
}

///|
fn render_cursor() -> V {
  let group_8795 : V = active.val
  let clip : V = prop(group_8795, "clip")
  let tracks : V = prop(group_8795, "tracks")
  let x : V = prop(group_8795, "X")
  let cursor : V = prop(group_8795, "cursor")
  let s : V = invoke(global_value("Number"), [
    prop(invoke(query_node.val, [v("frame")]), "value"),
  ])
  let mode : V = prop(invoke(query_node.val, [v("metric")]), "value")
  call(cursor, "setAttribute", [v("x1"), invoke(x, [s])]) |> ignore
  call(cursor, "setAttribute", [v("x2"), invoke(x, [s])]) |> ignore
  let values : V = call(
    prop(prop(api_bindings, "dependency_0"), "robots"),
    "map",
    [
      v((r : V) => {
        if truthy(v(same(mode, v("return")))) {
          return invoke(fixed.val, [
            lookup(
              prop(lookup(tracks, r), "sums"),
              call(global_value("Math"), "min", [
                s,
                prop(lookup(clip, r), "steps"),
              ]),
            ),
          ])
        }
        if truthy(v(same(s, v(0)))) {
          return v("初始帧")
        }
        if truthy(v(number(s) > number(prop(lookup(clip, r), "steps")))) {
          return v("已停止")
        }
        return combine(
          invoke(fixed.val, [
            call(lookup(tracks, r), "at", [
              s,
              if truthy(v(same(mode, v("height")))) {
                v(1)
              } else {
                v(2)
              },
            ]),
          ]),
          if truthy(v(same(mode, v("height")))) {
            v(" m")
          } else {
            v("")
          },
        )
      }),
    ],
  )
  let when : V = combine(
    combine(
      combine(
        invoke(fixed.val, [
          v(number(s) / number(prop(panel.val, "control_hz"))),
          v(2),
        ]),
        v(" s · 第 "),
      ),
      s,
    ),
    v(" 步"),
  )
  call(invoke(query_node.val, [v("frame")]), "setAttribute", [
    v("aria-valuetext"),
    when,
  ])
  |> ignore
  put(
    invoke(query_node.val, [v("reading")]),
    "textContent",
    combine(
      combine(
        combine(combine(when, v("　G1 ")), lookup(values, v(0))),
        v("　E1 "),
      ),
      lookup(values, v(1)),
    ),
  )
  |> ignore
  let link : V = make(global_value("URL"), [
    prop(invoke(query_node.val, [v("replay-link")]), "href"),
  ])
  call(prop(link, "searchParams"), "set", [v("step"), s]) |> ignore
  put(invoke(query_node.val, [v("frame-link")]), "href", link) |> ignore
  undef()
}

///|
fn select_value(index : V) -> V {
  promise(() => {
    optional_method(request.val, "abort", []) |> ignore
    let controller : V = @host.checked(() => {
      make(global_value("AbortController"), [])
    })
    @host.checked(() => {
      request.val = controller
      request.val
    })
    |> ignore
    @host.checked(() => {
      active.val = absent
      active.val
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("analysis")]), "hidden", v(true))
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("notice")]),
        "textContent",
        v("读取逐步实测记录…"),
      )
    })
    |> ignore
    let c : V = lookup(prop(panel.val, "clips"), index)
    let d : V = lookup(prop(workflow.val, "clips"), index)
    let url : V = @host.checked(() => {
      make(global_value("URL"), [prop(global_value("location"), "href")])
    })
    @host.checked(() => {
      call(prop(url, "searchParams"), "set", [
        v("motion"),
        invoke(title.val, [prop(c, "id")]),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(global_value("history"), "replaceState", [absent, v(""), url])
    })
    |> ignore
    let orient : V = @host.checked(() => {
      make(global_value("URL"), [
        v("./orientation.html"),
        prop(global_value("location"), "href"),
      ])
    })
    @host.checked(() => {
      call(prop(orient, "searchParams"), "set", [
        v("motion"),
        invoke(title.val, [prop(c, "id")]),
      ])
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("orientation-link")]), "href", orient)
    })
    |> ignore
    let back : V = @host.checked(() => {
      make(global_value("URL"), [replay_u_r_l.val])
    })
    @host.checked(() => {
      call(prop(back, "searchParams"), "set", [
        v("motion"),
        invoke(title.val, [prop(c, "id")]),
      ])
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("replay-link")]), "href", back)
    })
    |> ignore
    let attempted = wrap_async(() => {
      let tracks : V = call(global_value("Object"), "fromEntries", [
        {
          let pending_item = call(global_value("Promise"), "all", [
            call(prop(prop(api_bindings, "dependency_0"), "robots"), "map", [
              v((r : V) => {
                promise(() => {
                  sequence([
                    r,
                    wait(() => {
                      read_track(
                        lookup(d, r),
                        prop(lookup(c, r), "steps"),
                        prop(lookup(c, r), "score"),
                        v(number(prop(c, "expected_steps")) * 0.1),
                        prop(controller, "signal"),
                      )
                    }),
                  ])
                })
              }),
            ]),
          ])
          wait(() => pending_item)
        },
      ])
      if truthy(prop(prop(controller, "signal"), "aborted")) {
        return undef()
      }
      @host.checked(() => {
        active.val = obj([
          ("clip", c),
          ("detail", d),
          ("tracks", tracks),
          (
            "common",
            call(global_value("Math"), "min", [
              prop(prop(c, "g1"), "steps"),
              prop(prop(c, "e1"), "steps"),
            ]),
          ),
        ])
        active.val
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(query_node.val, [v("motion-label")]),
          "textContent",
          combine(
            combine(
              combine(invoke(title.val, [prop(c, "id")]), v(" · ")),
              invoke(fixed.val, [
                v(
                  number(prop(c, "expected_steps")) /
                  number(prop(panel.val, "control_hz")),
                ),
                v(2),
              ]),
            ),
            v(" s"),
          ),
        )
      })
      |> ignore
      let gap_at : V = v((s : V) => {
        v(
          number(lookup(prop(prop(tracks, "g1"), "sums"), s)) -
          number(lookup(prop(prop(tracks, "e1"), "sums"), s)),
        )
      })
      let mut peak : V = prop(panel.val, "control_hz")
      for end = combine(peak, v(1))
          truthy(v(number(end) <= number(prop(active.val, "common"))))
          end = v(number(end) + 1.0) {
        if truthy(
            @host.checked(() => {
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(
                      number(invoke(gap_at, [end])) -
                      number(
                        invoke(gap_at, [
                          v(number(end) - number(prop(panel.val, "control_hz"))),
                        ]),
                      ),
                    ),
                  ]),
                ) >
                number(
                  call(global_value("Math"), "abs", [
                    v(
                      number(invoke(gap_at, [peak])) -
                      number(
                        invoke(gap_at, [
                          v(
                            number(peak) - number(prop(panel.val, "control_hz")),
                          ),
                        ]),
                      ),
                    ),
                  ]),
                ),
              )
            }),
          ) {
          @host.checked(() => {
            peak = end
            peak
          })
          |> ignore
        }
      }
      @host.checked(() => put(active.val, "peak", peak)) |> ignore
      @host.checked(() => {
        put(
          invoke(query_node.val, [v("peak")]),
          "title",
          v(
            "双方都在执行的连续 1 秒内，累计分差绝对变化最大的一段",
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(query_node.val, [v("peak")]),
          "textContent",
          combine(
            combine(
              combine(
                combine(
                  invoke(fixed.val, [
                    v(
                      (number(peak) - number(prop(panel.val, "control_hz"))) /
                      number(prop(panel.val, "control_hz")),
                    ),
                    v(2),
                  ]),
                  v("–"),
                ),
                invoke(fixed.val, [
                  v(number(peak) / number(prop(panel.val, "control_hz"))),
                  v(2),
                ]),
              ),
              v(" s · 分差变化 "),
            ),
            invoke(signed.val, [
              v(
                number(invoke(gap_at, [peak])) -
                number(
                  invoke(gap_at, [
                    v(number(peak) - number(prop(panel.val, "control_hz"))),
                  ]),
                ),
              ),
            ]),
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(query_node.val, [v("frame")]),
          "max",
          prop(c, "expected_steps"),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(query_node.val, [v("frame")]),
          "value",
          prop(active.val, "common"),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(query_node.val, [v("jump")]),
          "textContent",
          if truthy(
              v(same(prop(active.val, "common"), prop(c, "expected_steps"))),
            ) {
            v("跳到动作结束")
          } else {
            v("跳到首次停止")
          },
        )
      })
      |> ignore
      @host.checked(() => {
        put(invoke(query_node.val, [v("analysis")]), "hidden", v(false))
      })
      |> ignore
      @host.checked(() => {
        put(invoke(query_node.val, [v("notice")]), "textContent", v(""))
      })
      |> ignore
      @host.checked(() => render_stages()) |> ignore
      @host.checked(() => render_details()) |> ignore
      @host.checked(() => render_graph()) |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        if truthy(v(!truthy(prop(prop(controller, "signal"), "aborted")))) {
          @host.checked(() => {
            put(
              invoke(query_node.val, [v("notice")]),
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

///|
fn start() -> V {
  promise(() => {
    ({
      let assigned = wait(() => {
        call(global_value("Promise"), "all", [
          sequence([
            call(load(v("tracks/manifest.json"), v("json"), undef()), "then", [
              prop(prop(api_bindings, "dependency_0"), "validatePanel"),
            ]),
            load(v("workflow/manifest.json"), v("json"), undef()),
          ]),
        ])
      })
      ({
        panel.val = prop(assigned, "0")
        panel.val
      })
      |> ignore
      ({
        workflow.val = prop(assigned, "1")
        workflow.val
      })
      |> ignore
      assigned
    })
    |> ignore
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              fallback(
                v(
                  !same(
                    prop(workflow.val, "format"),
                    v("moonrobo.paired-workflow.v1"),
                  ),
                ),
                () => {
                  v(
                    !same(
                      prop(workflow.val, "panel_sha256"),
                      prop(panel.val, "panel_sha256"),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !same(
                    prop(prop(workflow.val, "clips"), "length"),
                    prop(prop(panel.val, "clips"), "length"),
                  ),
                )
              },
            ),
            () => {
              v(
                !truthy(
                  call(prop(panel.val, "clips"), "every", [
                    v((c : V, i : V) => {
                      v(
                        same(
                          prop(lookup(prop(workflow.val, "clips"), i), "id"),
                          prop(c, "id"),
                        ),
                      )
                    }),
                  ]),
                ),
              )
            },
          )
        }),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [
          v("流程与回放的动作列表不匹配"),
        ]),
      )
    }
    @host.checked(() => overview()) |> ignore
    let ordered : V = @host.checked(() => {
      call(
        call(prop(panel.val, "clips"), "map", [
          v((clip : V, i : V) => {
            obj([
              ("clip", clip),
              ("i", i),
              (
                "delta",
                v(
                  number(prop(prop(clip, "g1"), "score")) -
                  number(prop(prop(clip, "e1"), "score")),
                ),
              ),
            ])
          }),
        ]),
        "sort",
        [
          v((a : V, b : V) => {
            v(number(prop(b, "delta")) - number(prop(a, "delta")))
          }),
        ],
      )
    })
    for element_11892 in entries(ordered) {
      let group_11892 : V = element_11892
      let clip : V = prop(group_11892, "clip")
      let i : V = prop(group_11892, "i")
      let delta : V = prop(group_11892, "delta")
      let d : V = lookup(prop(workflow.val, "clips"), i)
      let tr : V = @host.checked(() => {
        tag(v("tr"), absent, invoke(query_node.val, [v("ranking")]), undef())
      })
      let th : V = @host.checked(() => tag(v("th"), absent, tr, undef()))
      @host.checked(() => put(th, "scope", v("row"))) |> ignore
      let a : V = @host.checked(() => {
        tag(v("a"), invoke(title.val, [prop(clip, "id")]), th, undef())
      })
      let dest : V = @host.checked(() => {
        make(global_value("URL"), [prop(global_value("location"), "href")])
      })
      @host.checked(() => {
        call(prop(dest, "searchParams"), "set", [
          v("motion"),
          invoke(title.val, [prop(clip, "id")]),
        ])
      })
      |> ignore
      @host.checked(() => put(a, "href", dest)) |> ignore
      for
        value in entries(
          sequence([
            combine(
              invoke(fixed.val, [v(number(prop(d, "body_rms_m")) * 100.0), v(2)]),
              v(" cm"),
            ),
            invoke(signed.val, [
              v(
                number(prop(prop(d, "g1"), "shared")) -
                number(prop(prop(d, "e1"), "shared")),
              ),
            ]),
            invoke(signed.val, [
              v(
                number(prop(prop(d, "g1"), "tail")) -
                number(prop(prop(d, "e1"), "tail")),
              ),
            ]),
            invoke(signed.val, [delta]),
          ]),
        ) {
        @host.checked(() => tag(v("td"), value, tr, undef())) |> ignore
      }
    }
    let picker : V = @host.checked(() => invoke(query_node.val, [v("motion")]))
    @host.checked(() => call(picker, "replaceChildren", [])) |> ignore
    for element_12393 in entries(call(prop(panel.val, "clips"), "entries", [])) {
      let group_12393 : V = element_12393
      let i : V = opt(group_12393, "0")
      let c : V = opt(group_12393, "1")
      @host.checked(() => {
        call(picker, "append", [
          make(global_value("Option"), [
            prop(c, "id"),
            invoke(global_value("String"), [i]),
          ]),
        ])
      })
      |> ignore
    }
    let motion : V = @host.checked(() => {
      fallback(
        call(
          make(global_value("URLSearchParams"), [
            prop(global_value("location"), "search"),
          ]),
          "get",
          [v("motion")],
        ),
        () => v("M_Move3"),
      )
    })
    let index : V = @host.checked(() => {
      call(prop(panel.val, "clips"), "findIndex", [
        v((c : V) => {
          fallback(v(same(invoke(title.val, [prop(c, "id")]), motion)), () => {
            v(same(prop(c, "id"), motion))
          })
        }),
      ])
    })
    @host.checked(() => {
      put(
        picker,
        "selectedIndex",
        if truthy(v(number(index) >= 0.0)) {
          index
        } else {
          v(0)
        },
      )
    })
    |> ignore
    @host.checked(() => put(picker, "disabled", v(false))) |> ignore
    @host.checked(() => {
      put(
        picker,
        "onchange",
        v(() => select_value(prop(picker, "selectedIndex"))),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("terms-scope")]),
        "onchange",
        v(render_terms),
      )
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("metric")]), "onchange", v(render_graph))
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("frame")]), "oninput", v(render_cursor))
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("peak")]),
        "onclick",
        v(() => {
          put(
            invoke(query_node.val, [v("frame")]),
            "value",
            prop(active.val, "peak"),
          )
          |> ignore
          put(invoke(query_node.val, [v("terms-scope")]), "value", v("window"))
          |> ignore
          render_cursor() |> ignore
          render_terms() |> ignore
          undef()
        }),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("jump")]),
        "onclick",
        v(() => {
          put(
            invoke(query_node.val, [v("frame")]),
            "value",
            prop(active.val, "common"),
          )
          |> ignore
          render_cursor() |> ignore
          undef()
        }),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("plot")]),
        "onclick",
        v((event : V) => {
          if truthy(v(!truthy(active.val))) {
            return undef()
          }
          let group_13105 : V = prop(active.val, "limits")
          let left : V = opt(group_13105, "0")
          let right : V = opt(group_13105, "1")
          let x : V = v(
            number(prop(event, "clientX")) -
            number(
              prop(
                call(
                  invoke(query_node.val, [v("plot")]),
                  "getBoundingClientRect",
                  [],
                ),
                "left",
              ),
            ),
          )
          put(
            invoke(query_node.val, [v("frame")]),
            "value",
            call(global_value("Math"), "round", [
              v(
                (number(x) - number(left)) /
                (number(right) - number(left)) *
                number(prop(prop(active.val, "clip"), "expected_steps")),
              ),
            ]),
          )
          |> ignore
          render_cursor() |> ignore
          undef()
        }),
      )
    })
    |> ignore
    @host.checked(() => {
      call(
        make(global_value("ResizeObserver"), [
          v(() => {
            if truthy(active.val) {
              render_graph() |> ignore
            }
            undef()
          }),
        ]),
        "observe",
        [invoke(query_node.val, [v("plot")])],
      )
    })
    |> ignore
    wait(() => select_value(prop(picker, "selectedIndex"))) |> ignore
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
  fixed.val = v((v_value : V, arg_1 : V) => {
    let digits : V = default_value(arg_1, () => v(4))
    call(v_value, "toFixed", [digits])
  })
  signed.val = v((v_value : V, arg_1 : V) => {
    let digits : V = default_value(arg_1, () => v(4))
    combine(
      if truthy(v(number(v_value) >= 0.0)) {
        v("+")
      } else {
        v("−")
      },
      invoke(fixed.val, [call(global_value("Math"), "abs", [v_value]), digits]),
    )
  })
  title.val = v((id : V) => lookup(call(id, "split", [v("/")]), v(1)))
  labels.val = sequence([
    v("身体位置"),
    v("身体朝向"),
    v("身体线速度"),
    v("身体角速度"),
    v("根部位置"),
    v("根部朝向"),
    v("动作变化惩罚"),
    v("关节限位惩罚"),
  ])
  base.val = make(global_value("URL"), [
    v("./heldout/"),
    prop(global_value("document"), "baseURI"),
  ])
  replay_u_r_l.val = make(global_value("URL"), [
    prop(invoke(query_node.val, [v("replay-link")]), "href"),
  ])
  svg_n_s.val = v("http://www.w3.org/2000/svg")
  call(start(), "catch", [
    v((e : V) => {
      put(
        invoke(query_node.val, [v("notice")]),
        "textContent",
        combine(v("无法加载分析。"), prop(e, "message")),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
