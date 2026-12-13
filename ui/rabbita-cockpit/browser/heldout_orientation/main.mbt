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
let query_node : Ref[V] = Ref(undef())

///|
let short : Ref[V] = Ref(undef())

///|
let fixed : Ref[V] = Ref(undef())

///|
let signed : Ref[V] = Ref(undef())

///|
let colors : Ref[V] = Ref(undef())

///|
let series_names : Ref[V] = Ref(undef())

///|
let anatomical_names : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
let back : Ref[V] = Ref(undef())

///|
let workflow : Ref[V] = Ref(undef())

///|
let clips : Ref[V] = Ref(undef())

///|
let el : Ref[V] = Ref(undef())

///|
let row : Ref[V] = Ref(undef())

///|
let requested : Ref[V] = Ref(undef())

///|
let clip : Ref[V] = Ref(undef())

///|
let raw_value : Ref[V] = Ref(undef())

///|
let angles : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let body : Ref[V] = Ref(undef())

///|
let traces : Ref[V] = Ref(undef())

///|
fn location_for(url : V, frame : V) -> V {
  let dest : V = make(global_value("URL"), [url])
  call(prop(dest, "searchParams"), "set", [
    v("motion"),
    invoke(short.val, [prop(clip.val, "id")]),
  ])
  |> ignore
  call(prop(dest, "searchParams"), "delete", [v("body")]) |> ignore
  call(prop(dest, "searchParams"), "delete", [v("step")]) |> ignore
  if truthy(v(exists(frame))) {
    call(prop(dest, "searchParams"), "set", [
      v("step"),
      invoke(global_value("String"), [frame]),
    ])
    |> ignore
  }
  return dest
}

///|
fn render_summary() -> V {
  let all : V = v(
    same(prop(invoke(query_node.val, [v("scope")]), "value"), v("all")),
  )
  let group : V = if truthy(all) { clips.val } else { sequence([clip.val]) }
  let mean : V = v((fn_value : V) => {
    v(
      number(
        call(group, "reduce", [
          v((s : V, c : V) => combine(s, invoke(fn_value, [c]))),
          v(0),
        ]),
      ) /
      scalar(group, "length"),
    )
  })
  let gap : V = invoke(mean, [
    v((c : V) => {
      v(
        number(lookup(prop(c, "scores"), v(3))) -
        number(lookup(prop(c, "scores"), v(1))),
      )
    }),
  ])
  let fit : V = invoke(mean, [
    v((c : V) => {
      v(number(prop(c, "ceiling")) - number(lookup(prop(c, "scores"), v(0))))
    }),
  ])
  let follow : V = invoke(mean, [
    v((c : V) => {
      v(
        number(lookup(prop(c, "scores"), v(0))) -
        number(lookup(prop(c, "scores"), v(2))),
      )
    }),
  ])
  let parts : V = call(
    call(prop(prop(api_bindings, "dependency_1"), "bodyNames"), "map", [
      v((name : V, b : V) => {
        obj([
          ("name", name),
          (
            "g",
            invoke(mean, [
              v((c : V) => prop(lookup(prop(c, "parts"), b), "gap")),
            ]),
          ),
        ])
      }),
    ]),
    "sort",
    [v((a : V, b : V) => v(scalar(b, "g") - scalar(a, "g")))],
  )
  call(invoke(query_node.val, [v("overview")]), "replaceChildren", []) |> ignore
  for
    element_1833 in entries(
      sequence([
        sequence([
          v("原评测的朝向分差"),
          invoke(signed.val, [gap]),
          v("G1 减 E1 · 各自参考"),
        ]),
        sequence([
          v("贡献最大的部位"),
          prop(lookup(parts, v(0)), "name"),
          combine(
            invoke(signed.val, [prop(lookup(parts, v(0)), "g")]),
            v(" 分"),
          ),
        ]),
        sequence([
          v("源目标下的 E1 损失"),
          invoke(fixed.val, [combine(fit, follow)]),
          v("满分姿态减实际姿态"),
        ]),
      ]),
    ) {
    let group_1833 : V = element_1833
    let label : V = opt(group_1833, "0")
    let value : V = opt(group_1833, "1")
    let note : V = opt(group_1833, "2")
    let tile : V = invoke(el.val, [
      v("div"),
      absent,
      invoke(query_node.val, [v("overview")]),
    ])
    put(tile, "className", v("tile")) |> ignore
    invoke(el.val, [v("span"), label, tile]) |> ignore
    invoke(el.val, [v("strong"), value, tile]) |> ignore
    invoke(el.val, [v("small"), note, tile]) |> ignore
  }
  let frames : V = call(group, "reduce", [
    v((s : V, c : V) => combine(s, prop(c, "steps"))),
    v(0),
  ])
  put(
    invoke(query_node.val, [v("overview-note")]),
    "textContent",
    combine(
      combine(
        combine(
          if truthy(all) {
            v("40 条动作")
          } else {
            combine(
              v("所选动作 "),
              invoke(short.val, [prop(clip.val, "id")]),
            )
          },
          v(" · "),
        ),
        call(frames, "toLocaleString", []),
      ),
      v(
        " 个共同执行步。以下两张对照表使用同一统计范围，逐帧图始终显示所选动作。",
      ),
    ),
  )
  |> ignore
  call(invoke(query_node.val, [v("replace")]), "replaceChildren", []) |> ignore
  invoke(row.val, [
    invoke(query_node.val, [v("replace")]),
    v("源姿态（理想跟踪）"),
    sequence([
      invoke(fixed.val, [invoke(mean, [v((c : V) => prop(c, "ceiling"))])]),
      v("—"),
    ]),
  ])
  |> ignore
  invoke(row.val, [
    invoke(query_node.val, [v("replace")]),
    v("替换为 E1 参考"),
    sequence([
      invoke(fixed.val, [
        invoke(mean, [v((c : V) => lookup(prop(c, "scores"), v(0)))]),
      ]),
      invoke(signed.val, [fit]),
    ]),
  ])
  |> ignore
  invoke(row.val, [
    invoke(query_node.val, [v("replace")]),
    v("替换为 E1 实际"),
    sequence([
      invoke(fixed.val, [
        invoke(mean, [v((c : V) => lookup(prop(c, "scores"), v(2)))]),
      ]),
      invoke(signed.val, [follow]),
    ]),
  ])
  |> ignore
  put(
    invoke(query_node.val, [v("loss-note")]),
    "textContent",
    combine(
      combine(
        v("这两步损失合计 "),
        invoke(fixed.val, [combine(fit, follow)]),
      ),
      v(
        "。第一步是假设能完美跟踪参考的几何对照，第二步含策略、机体动力学和实际接触的共同影响。",
      ),
    ),
  )
  |> ignore
  call(invoke(query_node.val, [v("shares")]), "replaceChildren", []) |> ignore
  let max : V = call(
    global_value("Math"),
    "max",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(parts, "map", [
            v((p : V) => call(global_value("Math"), "abs", [prop(p, "g")])),
          ]),
        ]),
      ),
      sequence([v(1.0e-12)]),
    ]).cast(),
  )
  for element_2812 in entries(parts) {
    let group_2812 : V = element_2812
    let name : V = prop(group_2812, "name")
    let g : V = prop(group_2812, "g")
    let line : V = invoke(el.val, [
      v("div"),
      absent,
      invoke(query_node.val, [v("shares")]),
    ])
    put(line, "className", v("share")) |> ignore
    invoke(el.val, [v("span"), name, line]) |> ignore
    let lane : V = invoke(el.val, [v("span"), absent, line])
    let bar : V = invoke(el.val, [v("i"), absent, lane])
    put(
      prop(bar, "style"),
      "width",
      combine(
        v(100.0 * number(call(global_value("Math"), "abs", [g])) / number(max)),
        v("%"),
      ),
    )
    |> ignore
    if truthy(v(number(g) < 0.0)) {
      put(prop(bar, "style"), "background", lookup(colors.val, v(2))) |> ignore
    }
    invoke(el.val, [v("output"), invoke(signed.val, [g]), line]) |> ignore
  }
  let source : V = v(
    same(prop(invoke(query_node.val, [v("factor-goal")]), "value"), v("source")),
  )
  let s : V = call(sequence([v(0), v(1), v(2), v(3)]), "map", [
    v((j : V) => {
      invoke(mean, [
        v((c : V) => {
          lookup(
            if truthy(source) {
              prop(prop(c, "controls"), "sourceScores")
            } else {
              prop(prop(c, "controls"), "scores")
            },
            j,
          )
        }),
      ])
    }),
  ])
  call(invoke(query_node.val, [v("factor")]), "replaceChildren", []) |> ignore
  invoke(row.val, [
    invoke(query_node.val, [v("factor")]),
    v("旧绑定（肘 0°）"),
    sequence([
      invoke(fixed.val, [lookup(s, v(0))]),
      invoke(fixed.val, [lookup(s, v(2))]),
      invoke(signed.val, [v(number(lookup(s, v(2))) - number(lookup(s, v(0))))]),
    ]),
  ])
  |> ignore
  invoke(row.val, [
    invoke(query_node.val, [v("factor")]),
    v("解剖绑定（肘 90°）"),
    sequence([
      invoke(fixed.val, [lookup(s, v(1))]),
      invoke(fixed.val, [lookup(s, v(3))]),
      invoke(signed.val, [v(number(lookup(s, v(3))) - number(lookup(s, v(1))))]),
    ]),
  ])
  |> ignore
  invoke(row.val, [
    invoke(query_node.val, [v("factor")]),
    v("仅换绑定"),
    sequence([
      invoke(signed.val, [v(number(lookup(s, v(1))) - number(lookup(s, v(0))))]),
      invoke(signed.val, [v(number(lookup(s, v(3))) - number(lookup(s, v(2))))]),
      v("—"),
    ]),
  ])
  |> ignore
  let n : V = call(group, "reduce", [
    v((s : V, c : V) => combine(s, prop(prop(c, "controls"), "common"))),
    v(0),
  ])
  put(
    invoke(query_node.val, [v("factor-note")]),
    "textContent",
    combine(
      combine(
        combine(
          combine(
            combine(
              if truthy(source) {
                v("四组实际姿态都对同一个源动作打分。")
              } else {
                v("按 E1 对各自参考的朝向奖励计分。")
              },
              v("取 G1 和四组 E1 都还在执行的 "),
            ),
            call(n, "toLocaleString", []),
          ),
          v(" 步。两套策略的换绑定收益相差 "),
        ),
        invoke(signed.val, [
          combine(
            v(
              number(lookup(s, v(3))) -
              number(lookup(s, v(2))) -
              number(lookup(s, v(1))),
            ),
            lookup(s, v(0)),
          ),
        ]),
      ),
      v(" 分（交互项）。"),
    ),
  )
  |> ignore
  undef()
}

///|
fn onset(channel : V, b : V) -> V {
  return invoke(prop(prop(api_bindings, "dependency_1"), "firstPersistent"), [
    lookup(lookup(angles.val, channel), b),
    invoke(global_value("Number"), [
      prop(invoke(query_node.val, [v("limit")]), "value"),
    ]),
  ])
}

///|
fn render_table() -> V {
  let target : V = invoke(query_node.val, [v("onsets")])
  call(target, "replaceChildren", []) |> ignore
  let sorted : V = call(
    call(prop(clip.val, "parts"), "map", [
      v((p : V, b : V) => obj([("p", p), ("b", b)])),
    ]),
    "sort",
    [
      v((a : V, b : V) => {
        v(number(prop(prop(b, "p"), "gap")) - number(prop(prop(a, "p"), "gap")))
      }),
    ],
  )
  put(
    invoke(query_node.val, [v("onset-note")]),
    "textContent",
    combine(
      invoke(short.val, [prop(clip.val, "id")]),
      v(
        " · 点击帧号跳到曲线及同步回放。第 0 帧是复位姿态，横线表示共同执行段内未持续越线。",
      ),
    ),
  )
  |> ignore
  for element_4085 in entries(sorted) {
    let group_4085 : V = element_4085
    let p : V = prop(group_4085, "p")
    let b : V = prop(group_4085, "b")
    let tr : V = invoke(row.val, [
      target,
      lookup(prop(prop(api_bindings, "dependency_1"), "bodyNames"), b),
      sequence(
        spread([
          sequence([invoke(signed.val, [prop(p, "gap")])]),
          v(
            call(global_value("Array"), "from", [
              call(call(prop(p, "squares"), "slice", [v(0), v(2)]), "map", [
                v((x : V) => {
                  combine(
                    call(
                      v(
                        number(call(global_value("Math"), "sqrt", [x])) *
                        number(
                          prop(prop(api_bindings, "dependency_1"), "radToDeg"),
                        ),
                      ),
                      "toFixed",
                      [v(1)],
                    ),
                    v("°"),
                  )
                }),
              ]),
            ]),
          ),
        ]).cast(),
      ),
    ])
    if truthy(v(same(b, body.val))) {
      put(tr, "className", v("selected")) |> ignore
    }
    for j = v(0); truthy(v(number(j) < 3.0)); j = v(number(j) + 1.0) {
      let f : V = onset(j, b)
      let td : V = invoke(el.val, [v("td"), absent, tr])
      if truthy(v(!exists(f))) {
        put(td, "textContent", v("—")) |> ignore
      } else {
        let a : V = invoke(el.val, [
          v("button"),
          invoke(global_value("String"), [f]),
          td,
        ])
        put(
          a,
          "title",
          combine(
            combine(
              combine(
                combine(
                  combine(
                    lookup(
                      prop(prop(api_bindings, "dependency_1"), "bodyNames"),
                      b,
                    ),
                    v(" · "),
                  ),
                  lookup(series_names.val, j),
                ),
                v(" · "),
              ),
              call(v(number(f) / 50.0), "toFixed", [v(2)]),
            ),
            v(" s"),
          ),
        )
        |> ignore
        put(
          a,
          "onclick",
          v(() => {
            select_body(b, f) |> ignore
            call(invoke(query_node.val, [v("trace-title")]), "scrollIntoView", [
              obj([("block", v("start"))]),
            ])
            |> ignore
            undef()
          }),
        )
        |> ignore
      }
    }
  }
  undef()
}

///|
let svg_n_s : Ref[V] = Ref(undef())

///|
fn svg(parent : V, tag : V, attrs : V, text : V) -> V {
  let v_value : V = call(global_value("document"), "createElementNS", [
    svg_n_s.val,
    tag,
  ])
  for element_4741 in entries(call(global_value("Object"), "entries", [attrs])) {
    let group_4741 : V = element_4741
    let k : V = opt(group_4741, "0")
    let val : V = opt(group_4741, "1")
    call(v_value, "setAttribute", [k, invoke(global_value("String"), [val])])
    |> ignore
  }
  if truthy(v(exists(text))) {
    put(v_value, "textContent", text) |> ignore
  }
  call(parent, "append", [v_value]) |> ignore
  return v_value
}

///|
fn render_plot() -> V {
  let graph : V = invoke(query_node.val, [v("plot")])
  call(graph, "replaceChildren", []) |> ignore
  ({
    traces.val = call(angles.val, "map", [
      v((group : V) => lookup(group, body.val)),
    ])
    traces.val
  })
  |> ignore
  let hi : V = call(global_value("Math"), "max", [
    v(30),
    v(
      number(
        call(global_value("Math"), "ceil", [
          v(
            number(
              call(
                global_value("Math"),
                "max",
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      call(traces.val, "map", [
                        v((t : V) => {
                          call(t, "reduce", [
                            v((peak : V, x : V) => {
                              call(global_value("Math"), "max", [peak, x])
                            }),
                            v(0),
                          ])
                        }),
                      ]),
                    ]),
                  ),
                ]).cast(),
              ),
            ) /
            30.0,
          ),
        ]),
      ) *
      30.0,
    ),
  ])
  let x : V = v((f : V) => {
    combine(v(44), v(758.0 * number(f) / number(prop(clip.val, "steps"))))
  })
  let y : V = v((d : V) => v(158.0 - 144.0 * number(d) / number(hi)))
  for i = v(0); truthy(v(number(i) <= 3.0)); i = v(number(i) + 1.0) {
    let deg : V = v(number(hi) * number(i) / 3.0)
    svg(
      graph,
      v("line"),
      obj([
        ("x1", v(44)),
        ("x2", v(802)),
        ("y1", invoke(y, [deg])),
        ("y2", invoke(y, [deg])),
        ("stroke", v("#dce4e2")),
      ]),
      undef(),
    )
    |> ignore
    svg(
      graph,
      v("text"),
      obj([
        ("x", v(38)),
        ("y", combine(invoke(y, [deg]), v(4))),
        ("text-anchor", v("end")),
      ]),
      combine(deg, v("°")),
    )
    |> ignore
  }
  for i = v(0); truthy(v(number(i) <= 4.0)); i = v(number(i) + 1.0) {
    let f : V = call(global_value("Math"), "round", [
      v(number(prop(clip.val, "steps")) * number(i) / 4.0),
    ])
    svg(
      graph,
      v("text"),
      obj([
        ("x", invoke(x, [f])),
        ("y", v(181)),
        (
          "text-anchor",
          if truthy(v(same(i, v(4)))) {
            v("end")
          } else if truthy(v(same(i, v(0)))) {
            v("start")
          } else {
            v("middle")
          },
        ),
      ]),
      combine(
        call(
          v(
            number(f) /
            number(prop(prop(api_bindings, "dependency_1"), "controlHz")),
          ),
          "toFixed",
          [v(1)],
        ),
        v(" s"),
      ),
    )
    |> ignore
  }
  svg(
    graph,
    v("line"),
    obj([
      ("x1", v(44)),
      ("x2", v(802)),
      (
        "y1",
        invoke(y, [
          v(number(prop(invoke(query_node.val, [v("limit")]), "value"))),
        ]),
      ),
      (
        "y2",
        invoke(y, [
          v(number(prop(invoke(query_node.val, [v("limit")]), "value"))),
        ]),
      ),
      ("stroke", v("#899591")),
      ("stroke-dasharray", v("2 4")),
    ]),
    undef(),
  )
  |> ignore
  call(traces.val, "forEach", [
    v((t : V, k : V) => {
      let points : V = call(t, "map", [
        v((v_value : V, f : V) => {
          combine(
            combine(call(invoke(x, [f]), "toFixed", [v(2)]), v(",")),
            call(invoke(y, [v_value]), "toFixed", [v(2)]),
          )
        }),
      ])
      svg(
        graph,
        v("polyline"),
        obj([
          ("points", call(points, "join", [v(" ")])),
          ("fill", v("none")),
          ("stroke", lookup(colors.val, k)),
          (
            "stroke-width",
            if truthy(v(same(k, v(1)))) {
              v(1.8)
            } else {
              v(1.45)
            },
          ),
          (
            "stroke-dasharray",
            lookup(sequence([v(""), v(""), v("6 2"), v("2 2")]), k),
          ),
        ]),
        undef(),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  svg(
    graph,
    v("line"),
    obj([
      ("id", v("cursor")),
      ("y1", v(10)),
      ("y2", v(158)),
      ("stroke", v("#223d39")),
      ("stroke-width", v(1.5)),
    ]),
    undef(),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("trace-title")]),
    "textContent",
    combine(
      combine(invoke(short.val, [prop(clip.val, "id")]), v(" · ")),
      lookup(prop(prop(api_bindings, "dependency_1"), "bodyNames"), body.val),
    ),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("plot-caption")]),
    "textContent",
    combine(
      combine(
        combine(
          combine(
            combine(
              combine(
                v("角度越大，姿态偏离越远。虚线阈值 "),
                prop(invoke(query_node.val, [v("limit")]), "value"),
              ),
              v("°。共同执行至第 "),
            ),
            prop(clip.val, "steps"),
          ),
          v(" 帧，共 "),
        ),
        call(
          v(
            number(prop(clip.val, "steps")) /
            number(prop(prop(api_bindings, "dependency_1"), "controlHz")),
          ),
          "toFixed",
          [v(2)],
        ),
      ),
      v(" s。"),
    ),
  )
  |> ignore
  undef()
}

///|
fn render_triads(f : V) -> V {
  let sets : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "orientations"),
    [raw_value.val, f],
  )
  let target : V = invoke(query_node.val, [v("triads")])
  call(target, "replaceChildren", []) |> ignore
  for element_6370 in entries(call(sets, "entries", [])) {
    let group_6370 : V = element_6370
    let k : V = opt(group_6370, "0")
    let qs : V = opt(group_6370, "1")
    let group_6407 : V = lookup(qs, body.val)
    let w : V = opt(group_6407, "0")
    let x : V = opt(group_6407, "1")
    let y : V = opt(group_6407, "2")
    let z : V = opt(group_6407, "3")
    let axes : V = sequence([
      sequence([
        v(
          1.0 -
          2.0 *
          number(combine(v(number(y) * number(y)), v(number(z) * number(z)))),
        ),
        v(
          2.0 *
          number(combine(v(number(x) * number(y)), v(number(w) * number(z)))),
        ),
        v(2.0 * (number(x) * number(z) - number(w) * number(y))),
      ]),
      sequence([
        v(2.0 * (number(x) * number(y) - number(w) * number(z))),
        v(
          1.0 -
          2.0 *
          number(combine(v(number(x) * number(x)), v(number(z) * number(z)))),
        ),
        v(
          2.0 *
          number(combine(v(number(y) * number(z)), v(number(w) * number(x)))),
        ),
      ]),
      sequence([
        v(
          2.0 *
          number(combine(v(number(x) * number(z)), v(number(w) * number(y)))),
        ),
        v(2.0 * (number(y) * number(z) - number(w) * number(x))),
        v(
          1.0 -
          2.0 *
          number(combine(v(number(x) * number(x)), v(number(y) * number(y)))),
        ),
      ]),
    ])
    let fig : V = invoke(el.val, [v("figure"), absent, target])
    let pic : V = svg(
      fig,
      v("svg"),
      obj([("viewBox", v("0 0 64 54")), ("aria-hidden", v("true"))]),
      undef(),
    )
    let ac : V = sequence([v("#b74932"), v("#007969"), v("#4566a6")])
    for j = v(0); truthy(v(number(j) < 3.0)); j = v(number(j) + 1.0) {
      let group_6758 : V = lookup(axes, j)
      let a : V = opt(group_6758, "0")
      let b : V = opt(group_6758, "1")
      let c : V = opt(group_6758, "2")
      let px : V = combine(
        v(32),
        v(20.0 * (0.7071 * number(a) - 0.7071 * number(b))),
      )
      let py : V = combine(
        v(27),
        v(
          20.0 *
          (
            number(combine(v(0.4082 * number(a)), v(0.4082 * number(b)))) -
            0.8165 * number(c)
          ),
        ),
      )
      svg(
        pic,
        v("line"),
        obj([
          ("x1", v(32)),
          ("y1", v(27)),
          ("x2", px),
          ("y2", py),
          ("stroke", lookup(ac, j)),
          ("stroke-width", v(2)),
        ]),
        undef(),
      )
      |> ignore
      svg(
        pic,
        v("circle"),
        obj([("cx", px), ("cy", py), ("r", v(2)), ("fill", lookup(ac, j))]),
        undef(),
      )
      |> ignore
    }
    invoke(el.val, [v("figcaption"), lookup(anatomical_names.val, k), fig])
    |> ignore
    put(
      fig,
      "title",
      v(
        "世界坐标中的部位三轴 · X 红 / Y 绿 / Z 蓝。曲线另补偿相对根部航向。",
      ),
    )
    |> ignore
  }
  undef()
}

///|
fn render_cursor() -> V {
  if truthy(v(!truthy(raw_value.val))) {
    return undef()
  }
  let f : V = v(number(prop(invoke(query_node.val, [v("frame")]), "value")))
  let x : V = combine(
    v(44),
    v(758.0 * number(f) / number(prop(clip.val, "steps"))),
  )
  call(invoke(query_node.val, [v("cursor")]), "setAttribute", [v("x1"), x])
  |> ignore
  call(invoke(query_node.val, [v("cursor")]), "setAttribute", [v("x2"), x])
  |> ignore
  put(
    invoke(query_node.val, [v("reading")]),
    "textContent",
    combine(
      combine(
        combine(combine(v("第 "), f), v(" 帧 · ")),
        call(
          v(
            number(f) /
            number(prop(prop(api_bindings, "dependency_1"), "controlHz")),
          ),
          "toFixed",
          [v(2)],
        ),
      ),
      v(" s"),
    ),
  )
  |> ignore
  call(invoke(query_node.val, [v("frame")]), "setAttribute", [
    v("aria-valuetext"),
    prop(invoke(query_node.val, [v("reading")]), "textContent"),
  ])
  |> ignore
  call(
    call(global_value("document"), "querySelectorAll", [v("#legend output")]),
    "forEach",
    [
      v((v_value : V, j : V) => {
        put(
          v_value,
          "textContent",
          combine(
            call(lookup(lookup(traces.val, j), f), "toFixed", [v(1)]),
            v("°"),
          ),
        )
      }),
    ],
  )
  |> ignore
  put(invoke(query_node.val, [v("replay")]), "href", location_for(back.val, f))
  |> ignore
  render_triads(f) |> ignore
  undef()
}

///|
fn share_selection() -> V {
  let url : V = location_for(
    prop(global_value("location"), "href"),
    v(number(prop(invoke(query_node.val, [v("frame")]), "value"))),
  )
  call(prop(url, "searchParams"), "set", [
    v("body"),
    lookup(
      prop(prop(prop(api_bindings, "dependency_0"), "default"), "e1_bodies"),
      body.val,
    ),
  ])
  |> ignore
  call(global_value("history"), "replaceState", [absent, v(""), url]) |> ignore
  undef()
}

///|
fn select_body(b : V, frame : V) -> V {
  ({
    body.val = b
    body.val
  })
  |> ignore
  put(
    invoke(query_node.val, [v("body")]),
    "value",
    invoke(global_value("String"), [b]),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("frame")]),
    "value",
    coalesce(coalesce(frame, () => onset(v(1), b)), () => v(0)),
  )
  |> ignore
  render_table() |> ignore
  render_plot() |> ignore
  render_cursor() |> ignore
  share_selection() |> ignore
  undef()
}

///|
fn select_clip(index : V, arg_1 : V) -> V {
  promise(() => {
    let initial : V = default_value(arg_1, () => v(false))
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
      raw_value.val = absent
      raw_value.val
    })
    |> ignore
    @host.checked(() => {
      angles.val = absent
      angles.val
    })
    |> ignore
    @host.checked(() => {
      clip.val = lookup(clips.val, index)
      clip.val
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("trace-title")]),
        "textContent",
        invoke(short.val, [prop(clip.val, "id")]),
      )
    })
    |> ignore
    @host.checked(() => {
      call(
        call(global_value("document"), "querySelectorAll", [v("#legend output")]),
        "forEach",
        [v((v_value : V) => put(v_value, "textContent", v("")))],
      )
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("plot-caption")]), "textContent", v(""))
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("notice")]),
        "textContent",
        v("正在核对逐帧姿态…"),
      )
    })
    |> ignore
    for
      id in entries(
        sequence([v("plot"), v("triads"), v("onsets"), v("reading")]),
      ) {
      @host.checked(() => {
        call(invoke(query_node.val, [id]), "replaceChildren", [])
      })
      |> ignore
    }
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("body")]),
        "disabled",
        put(
          invoke(query_node.val, [v("frame")]),
          "disabled",
          put(invoke(query_node.val, [v("limit")]), "disabled", v(true)),
        ),
      )
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("replay")]), "hidden", v(true))
    })
    |> ignore
    let dest : V = @host.checked(() => {
      location_for(prop(global_value("location"), "href"), undef())
    })
    @host.checked(() => {
      call(global_value("history"), "replaceState", [absent, v(""), dest])
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("back")]),
        "href",
        location_for(back.val, undef()),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("workflow")]),
        "href",
        location_for(workflow.val, undef()),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("raw")]),
        "href",
        make(global_value("URL"), [combine(index, v(".f32")), root.val]),
      )
    })
    |> ignore
    @host.checked(() => render_summary()) |> ignore
    let attempted = wrap_async(() => {
      let res : V = wait(() => {
        invoke(global_value("fetch"), [
          prop(invoke(query_node.val, [v("raw")]), "href"),
          obj([("signal", prop(controller, "signal"))]),
        ])
      })
      if truthy(v(!truthy(prop(res, "ok")))) {
        return @host.reject(
          invoke(global_value("Error"), [
            combine(v("HTTP "), prop(res, "status")),
          ]),
        )
      }
      let buf : V = wait(() => call(res, "arrayBuffer", []))
      let digest : V = call(
        call(global_value("Array"), "from", [
          make(global_value("Uint8Array"), [
            wait(() => {
              call(prop(global_value("crypto"), "subtle"), "digest", [
                v("SHA-256"),
                buf,
              ])
            }),
          ]),
          v((x : V) => {
            call(call(x, "toString", [v(16)]), "padStart", [v(2), v("0")])
          }),
        ]),
        "join",
        [v("")],
      )
      if truthy(prop(prop(controller, "signal"), "aborted")) {
        return undef()
      }
      if truthy(
          fallback(v(!same(digest, prop(clip.val, "sha256"))), () => {
            v(
              !same(
                prop(buf, "byteLength"),
                v(
                  number(combine(prop(clip.val, "steps"), v(1))) *
                  4.0 *
                  number(prop(prop(api_bindings, "dependency_1"), "frameWidth")),
                ),
              ),
            )
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("姿态文件校验失败")]),
        )
      }
      @host.checked(() => {
        raw_value.val = make(global_value("Float32Array"), [buf])
        raw_value.val
      })
      |> ignore
      @host.checked(() => {
        angles.val = call(global_value("Array"), "from", [
          obj([("length", v(4))]),
          v(() => {
            call(prop(prop(api_bindings, "dependency_1"), "bodyNames"), "map", [
              v(() => sequence([])),
            ])
          }),
        ])
        angles.val
      })
      |> ignore
      for f = v(0)
          truthy(v(number(f) <= number(prop(clip.val, "steps"))))
          f = v(number(f) + 1.0) {
        @host.checked(() => {
          call(
            invoke(prop(prop(api_bindings, "dependency_1"), "frameErrors"), [
              raw_value.val,
              f,
            ]),
            "forEach",
            [
              v((channel : V, k : V) => {
                call(channel, "forEach", [
                  v((ang : V, b : V) => {
                    call(lookup(lookup(angles.val, k), b), "push", [
                      v(
                        number(ang) *
                        number(
                          prop(prop(api_bindings, "dependency_1"), "radToDeg"),
                        ),
                      ),
                    ])
                  }),
                ])
              }),
            ],
          )
        })
        |> ignore
      }
      @host.checked(() => {
        put(
          invoke(query_node.val, [v("frame")]),
          "max",
          prop(clip.val, "steps"),
        )
      })
      |> ignore
      let biggest : V = @host.checked(() => {
        call(prop(clip.val, "parts"), "reduce", [
          v((top : V, p : V, i : V) => {
            if truthy(
                v(
                  number(prop(p, "gap")) >
                  number(prop(lookup(prop(clip.val, "parts"), top), "gap")),
                ),
              ) {
              i
            } else {
              top
            }
          }),
          v(0),
        ])
      })
      let named : V = @host.checked(() => {
        if truthy(initial) {
          call(
            prop(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "e1_bodies",
            ),
            "indexOf",
            [call(requested.val, "get", [v("body")])],
          )
        } else {
          v(-1.0)
        }
      })
      let value : V = @host.checked(() => {
        if truthy(
            then_value(initial, () => call(requested.val, "has", [v("step")])),
          ) {
          invoke(global_value("Number"), [
            call(requested.val, "get", [v("step")]),
          ])
        } else {
          global_value("NaN")
        }
      })
      @host.checked(() => {
        select_body(
          if truthy(v(number(named) >= 0.0)) {
            named
          } else {
            biggest
          },
          if truthy(
              then_value(
                then_value(call(global_value("Number"), "isInteger", [value]), () => {
                  v(number(value) >= 0.0)
                }),
                () => v(number(value) <= number(prop(clip.val, "steps"))),
              ),
            ) {
            value
          } else {
            undef()
          },
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(query_node.val, [v("body")]),
          "disabled",
          put(
            invoke(query_node.val, [v("frame")]),
            "disabled",
            put(invoke(query_node.val, [v("limit")]), "disabled", v(false)),
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        put(invoke(query_node.val, [v("replay")]), "hidden", v(false))
      })
      |> ignore
      @host.checked(() => {
        put(invoke(query_node.val, [v("notice")]), "textContent", v(""))
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let e = thrown
        if truthy(v(!truthy(prop(prop(controller, "signal"), "aborted")))) {
          @host.checked(() => {
            put(
              invoke(query_node.val, [v("notice")]),
              "textContent",
              combine(v("无法读取该动作。"), prop(e, "message")),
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
let wanted : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  query_node.val = v((id : V) => {
    call(global_value("document"), "getElementById", [id])
  })
  short.val = v((id : V) => call(call(id, "split", [v("/")]), "at", [v(-1.0)]))
  fixed.val = v((x : V) => call(x, "toFixed", [v(5)]))
  signed.val = v((x : V) => {
    combine(
      if truthy(v(number(x) >= 0.0)) {
        v("+")
      } else {
        v("−")
      },
      invoke(fixed.val, [call(global_value("Math"), "abs", [x])]),
    )
  })
  colors.val = sequence([v("#986416"), v("#00756b"), v("#a44632"), v("#4f62a3")])
  series_names.val = sequence([
    v("源 → E1 参考"),
    v("E1 参考 → E1 实际"),
    v("源 → E1 实际"),
    v("源 → G1 实际"),
  ])
  anatomical_names.val = sequence([
    v("源动作"),
    v("E1 参考"),
    v("E1 实际"),
    v("G1 实际"),
  ])
  root.val = make(global_value("URL"), [
    v("./heldout/orientation/"),
    prop(global_value("document"), "baseURI"),
  ])
  back.val = make(global_value("URL"), [
    prop(invoke(query_node.val, [v("back")]), "href"),
  ])
  workflow.val = make(global_value("URL"), [
    prop(invoke(query_node.val, [v("workflow")]), "href"),
  ])
  clips.val = prop(prop(prop(api_bindings, "dependency_0"), "default"), "clips")
  el.val = v((type_value : V, text : V, parent : V) => {
    let node : V = call(global_value("document"), "createElement", [type_value])
    if truthy(v(exists(text))) {
      put(node, "textContent", text) |> ignore
    }
    optional_method(parent, "append", [node]) |> ignore
    return node
  })
  row.val = v((parent : V, label : V, cells : V) => {
    let tr : V = invoke(el.val, [v("tr"), absent, parent])
    put(invoke(el.val, [v("th"), label, tr]), "scope", v("row")) |> ignore
    for v_value in entries(cells) {
      invoke(el.val, [v("td"), v_value, tr]) |> ignore
    }
    return tr
  })
  requested.val = make(global_value("URLSearchParams"), [
    prop(global_value("location"), "search"),
  ])
  body.val = v(0)
  svg_n_s.val = v("http://www.w3.org/2000/svg")
  for element_9902 in entries(call(series_names.val, "entries", [])) {
    let group_9902 : V = element_9902
    let j : V = opt(group_9902, "0")
    let name : V = opt(group_9902, "1")
    let item : V = invoke(el.val, [
      v("span"),
      absent,
      invoke(query_node.val, [v("legend")]),
    ])
    let key : V = invoke(el.val, [v("i"), absent, item])
    put(prop(key, "style"), "borderColor", lookup(colors.val, j)) |> ignore
    if truthy(v(number(j) >= 2.0)) {
      put(
        prop(key, "style"),
        "borderTopStyle",
        if truthy(v(same(j, v(2)))) {
          v("dashed")
        } else {
          v("dotted")
        },
      )
      |> ignore
    }
    call(item, "append", [combine(name, v(" "))]) |> ignore
    invoke(el.val, [v("output"), v(""), item]) |> ignore
  }
  call(clips.val, "forEach", [
    v((c : V, i : V) => {
      call(invoke(query_node.val, [v("motion")]), "add", [
        make(global_value("Option"), [
          prop(c, "id"),
          invoke(global_value("String"), [i]),
        ]),
      ])
    }),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_1"), "bodyNames"), "forEach", [
    v((s : V, i : V) => {
      call(invoke(query_node.val, [v("body")]), "add", [
        make(global_value("Option"), [s, invoke(global_value("String"), [i])]),
      ])
    }),
  ])
  |> ignore
  wanted.val = coalesce(
    call(
      prop(
        make(global_value("URL"), [prop(global_value("location"), "href")]),
        "searchParams",
      ),
      "get",
      [v("motion")],
    ),
    () => v("M_Move3"),
  )
  put(
    invoke(query_node.val, [v("motion")]),
    "selectedIndex",
    call(global_value("Math"), "max", [
      v(0),
      call(clips.val, "findIndex", [
        v((c : V) => {
          fallback(v(same(prop(c, "id"), wanted.val)), () => {
            v(same(invoke(short.val, [prop(c, "id")]), wanted.val))
          })
        }),
      ]),
    ]),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("motion")]),
    "onchange",
    v(() => {
      select_clip(
        prop(invoke(query_node.val, [v("motion")]), "selectedIndex"),
        undef(),
      )
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("body")]),
    "onchange",
    v(() => {
      select_body(
        v(number(prop(invoke(query_node.val, [v("body")]), "value"))),
        undef(),
      )
    }),
  )
  |> ignore
  put(invoke(query_node.val, [v("scope")]), "onchange", v(render_summary))
  |> ignore
  put(invoke(query_node.val, [v("factor-goal")]), "onchange", v(render_summary))
  |> ignore
  put(
    invoke(query_node.val, [v("limit")]),
    "onchange",
    v(() => {
      render_table() |> ignore
      render_plot() |> ignore
      render_cursor() |> ignore
      undef()
    }),
  )
  |> ignore
  put(invoke(query_node.val, [v("frame")]), "oninput", v(render_cursor))
  |> ignore
  put(invoke(query_node.val, [v("frame")]), "onchange", v(share_selection))
  |> ignore
  select_clip(
    prop(invoke(query_node.val, [v("motion")]), "selectedIndex"),
    v(true),
  )
  |> ignore
  obj([])
}
