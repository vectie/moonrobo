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
  optional_method,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let query_node : Ref[V] = Ref(undef())

///|
let show : Ref[V] = Ref(undef())

///|
let signed : Ref[V] = Ref(undef())

///|
let short : Ref[V] = Ref(undef())

///|
let node : Ref[V] = Ref(undef())

///|
fn row(id : V, values : V) -> V {
  let tr : V = invoke(node.val, [v("tr"), absent, invoke(query_node.val, [id])])
  call(values, "forEach", [
    v((v_value : V, i : V) => {
      let td : V = invoke(node.val, [
        if truthy(i) {
          v("td")
        } else {
          v("th")
        },
        v_value,
        tr,
      ])
      if truthy(v(!truthy(i))) {
        put(td, "scope", v("row")) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  return tr
}

///|
let replay : Ref[V] = Ref(undef())

///|
let report : Ref[V] = Ref(undef())

///|
let locked_screens : Ref[V] = Ref(undef())

///|
let guarded_refs : Ref[V] = Ref(undef())

///|
fn render_pair(clip : V) -> V {
  let picker : V = invoke(query_node.val, [v("pair-frame")])
  let section : V = invoke(query_node.val, [v("pair-view")])
  put(section, "hidden", v(!truthy(clip))) |> ignore
  if truthy(v(!truthy(clip))) {
    return undef()
  }
  let traces : V = prop(clip, "pair_contact_traces")
  let exemplar : V = lookup(traces, v(0))
  let limit : V = prop(
    prop(
      prop(call(guarded_refs.val, "get", [prop(clip, "id")]), "screen"),
      "rules",
    ),
    "self_penetration_m",
  )
  call(invoke(query_node.val, [v("pair-attempts")]), "replaceChildren", [])
  |> ignore
  for
    a in entries(
      prop(
        prop(call(guarded_refs.val, "get", [prop(clip, "id")]), "arm_repair"),
        "attempts",
      ),
    ) {
    row(
      v("pair-attempts"),
      sequence([
        combine(
          invoke(show.val, [v(number(prop(a, "fraction")) * 100.0), v(2)]),
          v("%"),
        ),
        combine(
          invoke(show.val, [v(number(prop(a, "peak_m")) * 1000.0), v(2)]),
          v(" mm"),
        ),
        combine(
          invoke(show.val, [v(number(prop(a, "pair_excess_m")) * 1000.0), v(2)]),
          v(" mm"),
        ),
      ]),
    )
    |> ignore
  }
  let above : V = v((t : V) => {
    prop(
      call(prop(t, "reference_m"), "filter", [
        v((depth : V) => v(number(depth) > number(limit))),
      ]),
      "length",
    )
  })
  put(
    invoke(query_node.val, [v("pair-label")]),
    "textContent",
    combine(
      combine(
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(invoke(short.val, [prop(clip, "id")]), v(" · ")),
                    call(prop(exemplar, "bodies"), "join", [v(" / ")]),
                  ),
                  v("。这对碰撞体的参考穿透超过 "),
                ),
                invoke(show.val, [v(number(limit) * 1000.0), v(0)]),
              ),
              v(" mm 的帧数从 "),
            ),
            invoke(above, [lookup(traces, v(1))]),
          ),
          v(" 降至 "),
        ),
        invoke(above, [lookup(traces, v(2))]),
      ),
      v(
        "。滑块起始位置是修复前的峰值帧。0 mm 表示该帧未检测到这对碰撞体穿透。",
      ),
    ),
  )
  |> ignore
  put(picker, "max", v(scalar(prop(exemplar, "reference_m"), "length") - 1.0))
  |> ignore
  if truthy(v(!same(prop(prop(picker, "dataset"), "clip"), prop(clip, "id")))) {
    put(picker, "value", prop(exemplar, "peak_frame_before_repair")) |> ignore
    put(prop(picker, "dataset"), "clip", prop(clip, "id")) |> ignore
  }
  let draw : V = v(() => {
    let frame : V = invoke(global_value("Number"), [prop(picker, "value")])
    let url : V = make(global_value("URL"), [replay.val])
    call(prop(url, "searchParams"), "set", [
      v("motion"),
      invoke(short.val, [prop(clip, "id")]),
    ])
    |> ignore
    call(prop(url, "searchParams"), "set", [
      v("step"),
      invoke(global_value("String"), [frame]),
    ])
    |> ignore
    call(prop(url, "searchParams"), "set", [v("e1"), v("arms-guarded")])
    |> ignore
    put(invoke(query_node.val, [v("pair-replay")]), "href", url) |> ignore
    put(
      invoke(query_node.val, [v("pair-frame-label")]),
      "textContent",
      combine(combine(frame, v(" / ")), prop(picker, "max")),
    )
    |> ignore
    call(invoke(query_node.val, [v("pair-rows")]), "replaceChildren", [])
    |> ignore
    for v_value in entries(traces) {
      let mm : V = v((value : V) => {
        if truthy(v(!exists(value))) {
          v("已停止")
        } else {
          combine(invoke(show.val, [v(number(value) * 1000.0), v(2)]), v(" mm"))
        }
      })
      row(
        v("pair-rows"),
        sequence([
          lookup(
            prop(prop(api_bindings, "dependency_0"), "labels"),
            call(prop(prop(api_bindings, "dependency_0"), "modes"), "indexOf", [
              prop(v_value, "mode"),
            ]),
          ),
          invoke(mm, [lookup(prop(v_value, "reference_m"), frame)]),
          invoke(mm, [lookup(prop(v_value, "recorded_pose_m"), frame)]),
        ]),
      )
      |> ignore
    }
    undef()
  })
  put(picker, "oninput", draw) |> ignore
  invoke(draw, []) |> ignore
  undef()
}

///|
fn render() -> V {
  let index : V = v(
    number(prop(invoke(query_node.val, [v("scope")]), "selectedIndex")) - 1.0,
  )
  let clips : V = if truthy(v(number(index) < 0.0)) {
    prop(report.val, "clips")
  } else {
    sequence([lookup(prop(report.val, "clips"), index)])
  }
  let n : V = prop(clips, "length")
  let sum : V = invoke(prop(prop(api_bindings, "dependency_0"), "summarize"), [
    clips,
    prop(invoke(query_node.val, [v("feet-scope")]), "value"),
  ])
  let common : V = call(clips, "reduce", [
    v((s : V, c : V) => combine(s, prop(c, "shared_steps"))),
    v(0),
  ])
  for
    id in entries(
      sequence([
        v("outcomes"),
        v("elbows"),
        v("contacts"),
        v("angle-chart"),
        v("motion-list"),
      ]),
    ) {
    call(invoke(query_node.val, [id]), "replaceChildren", []) |> ignore
  }
  let motion : V = if truthy(v(number(index) < 0.0)) {
    v("M_Move3")
  } else {
    invoke(short.val, [prop(lookup(clips, v(0)), "id")])
  }
  let link : V = make(global_value("URL"), [
    prop(global_value("location"), "href"),
  ])
  if truthy(v(number(index) < 0.0)) {
    call(prop(link, "searchParams"), "delete", [v("motion")]) |> ignore
  } else {
    call(prop(link, "searchParams"), "set", [v("motion"), motion]) |> ignore
  }
  call(global_value("history"), "replaceState", [absent, v(""), link]) |> ignore
  let orientation : V = make(global_value("URL"), [
    v("./orientation.html"),
    prop(global_value("location"), "href"),
  ])
  call(prop(orientation, "searchParams"), "set", [v("motion"), motion])
  |> ignore
  put(invoke(query_node.val, [v("orientation")]), "href", orientation) |> ignore
  let back : V = make(global_value("URL"), [replay.val])
  call(prop(back, "searchParams"), "set", [v("motion"), motion]) |> ignore
  put(invoke(query_node.val, [v("replay")]), "href", back) |> ignore
  call(prop(back, "searchParams"), "set", [v("e1"), v("arms-guarded")])
  |> ignore
  put(invoke(query_node.val, [v("guard-replay")]), "href", back) |> ignore
  let unit : V = v((x : V) => combine(invoke(show.val, [x, v(1)]), v("°")))
  let angle_max : V = call(
    global_value("Math"),
    "max",
    spread([
      sequence([v(1)]),
      v(
        call(global_value("Array"), "from", [
          call(sum, "flatMap", [v((v_value : V) => prop(v_value, "angles"))]),
        ]),
      ),
    ]).cast(),
  )
  let count : V = v((x : V) => combine(combine(x, v("/")), n))
  call(sum, "forEach", [
    v((r : V, i : V) => {
      row(
        v("outcomes"),
        sequence(
          spread([
            sequence([
              lookup(prop(prop(api_bindings, "dependency_0"), "labels"), i),
            ]),
            v(
              call(global_value("Array"), "from", [
                call(prop(r, "elbows"), "map", [unit]),
              ]),
            ),
            sequence([invoke(unit, [lookup(prop(r, "angles"), v(1))])]),
            sequence([invoke(show.val, [prop(r, "ret"), v(4)])]),
            sequence([
              if truthy(i) {
                invoke(signed.val, [
                  v(
                    number(prop(r, "ret")) -
                    number(prop(lookup(sum, v(0)), "ret")),
                  ),
                ])
              } else {
                v("—")
              },
            ]),
            sequence([invoke(count, [prop(r, "done")])]),
            sequence([invoke(count, [prop(r, "screen")])]),
          ]).cast(),
        ),
      )
      |> ignore
      row(
        v("elbows"),
        sequence(
          spread([
            sequence([
              lookup(prop(prop(api_bindings, "dependency_0"), "labels"), i),
            ]),
            v(
              call(global_value("Array"), "from", [
                call(prop(r, "over15"), "map", [count]),
              ]),
            ),
            v(
              call(global_value("Array"), "from", [
                call(prop(r, "persistent"), "map", [count]),
              ]),
            ),
          ]).cast(),
        ),
      )
      |> ignore
      let f : V = prop(r, "feet")
      row(
        v("contacts"),
        sequence(
          spread([
            sequence([
              lookup(prop(prop(api_bindings, "dependency_0"), "labels"), i),
            ]),
            sequence([call(prop(f, "samples"), "toLocaleString", [])]),
            v(
              call(global_value("Array"), "from", [
                call(prop(f, "ratios"), "map", [
                  v((x : V) => {
                    if truthy(v(!exists(x))) {
                      v("—")
                    } else {
                      combine(invoke(show.val, [x, v(2)]), v("%"))
                    }
                  }),
                ]),
              ]),
            ),
            sequence([
              combine(invoke(show.val, [prop(f, "peak"), v(2)]), v(" mm")),
            ]),
            sequence([
              if truthy(v(!exists(prop(f, "speed")))) {
                v("—")
              } else {
                combine(invoke(show.val, [prop(f, "speed"), v(2)]), v(" cm/s"))
              },
            ]),
          ]).cast(),
        ),
      )
      |> ignore
      let line : V = invoke(node.val, [
        v("div"),
        absent,
        invoke(query_node.val, [v("angle-chart")]),
      ])
      put(line, "className", v("angle-row")) |> ignore
      invoke(node.val, [
        v("span"),
        lookup(prop(prop(api_bindings, "dependency_0"), "labels"), i),
        line,
      ])
      |> ignore
      let bars : V = invoke(node.val, [v("div"), absent, line])
      put(bars, "className", v("angle-bars")) |> ignore
      call(prop(r, "angles"), "forEach", [
        v((v_value : V, j : V) => {
          let b : V = invoke(node.val, [v("i"), absent, bars])
          put(
            prop(b, "style"),
            "width",
            combine(v(100.0 * number(v_value) / number(angle_max)), v("%")),
          )
          |> ignore
          call(b, "setAttribute", [
            v("aria-label"),
            combine(
              lookup(
                sequence([
                  v("源到参考"),
                  v("参考到实际"),
                  v("源到实际"),
                ]),
                j,
              ),
              invoke(unit, [v_value]),
            ),
          ])
          |> ignore
          invoke(node.val, [v("b"), invoke(unit, [v_value]), b]) |> ignore
          undef()
        }),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  put(
    invoke(query_node.val, [v("summary")]),
    "textContent",
    combine(
      combine(
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      if truthy(v(number(index) < 0.0)) {
                        v("全部 40 条动作")
                      } else {
                        prop(lookup(clips, v(0)), "id")
                      },
                      v(
                        " · 肩肘都加、锁住下身并复查几何后，整段回报 ",
                      ),
                    ),
                    invoke(show.val, [prop(lookup(sum, v(0)), "ret"), v(4)]),
                  ),
                  v(" → "),
                ),
                invoke(show.val, [prop(lookup(sum, v(5)), "ret"), v(4)]),
              ),
              v("，完成 "),
            ),
            prop(lookup(sum, v(0)), "done"),
          ),
          v(" → "),
        ),
        prop(lookup(sum, v(5)), "done"),
      ),
      v(" 条。"),
    ),
  )
  |> ignore
  let repaired : V = call(
    call(clips, "map", [
      v((c : V) => call(guarded_refs.val, "get", [prop(c, "id")])),
    ]),
    "filter",
    [v((c : V) => prop(c, "arm_repair"))],
  )
  put(
    invoke(query_node.val, [v("repair-result")]),
    "textContent",
    if truthy(prop(repaired, "length")) {
      combine(
        combine(
          combine(
            combine(
              combine(
                call(
                  call(repaired, "map", [
                    v((c : V) => {
                      let r : V = prop(c, "arm_repair")
                      return combine(
                        combine(
                          combine(
                            combine(
                              combine(
                                combine(
                                  combine(
                                    combine(
                                      combine(
                                        invoke(short.val, [prop(c, "id")]),
                                        v(" 的手臂修正保留 "),
                                      ),
                                      invoke(show.val, [
                                        v(100.0 * number(prop(r, "fraction"))),
                                        v(2),
                                      ]),
                                    ),
                                    v("%，整段最大自穿透由 "),
                                  ),
                                  invoke(show.val, [
                                    v(
                                      1000.0 * number(prop(r, "initial_peak_m")),
                                    ),
                                    v(2),
                                  ]),
                                ),
                                v(" mm 降至 "),
                              ),
                              invoke(show.val, [
                                v(
                                  1000.0 *
                                  number(
                                    prop(
                                      prop(c, "screen"),
                                      "maximum_self_penetration_m",
                                    ),
                                  ),
                                ),
                                v(2),
                              ]),
                            ),
                            v(" mm，原版为 "),
                          ),
                          invoke(show.val, [
                            v(1000.0 * number(prop(r, "baseline_peak_m"))),
                            v(2),
                          ]),
                        ),
                        v(" mm。"),
                      )
                    }),
                  ]),
                  "join",
                  [v(" ")],
                ),
                v(" 触发重新求解 "),
              ),
              prop(repaired, "length"),
            ),
            v("/"),
          ),
          n,
        ),
        v(" 条。"),
      )
    } else {
      v("此范围内所有动作均保留完整的手臂修正。")
    },
  )
  |> ignore
  render_pair(
    call(clips, "find", [
      v((c : V) => prop(prop(c, "pair_contact_traces"), "length")),
    ]),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("angles-note")]),
    "textContent",
    combine(
      call(common, "toLocaleString", []),
      v(
        " 个共同执行步。柱长表示角误差，越短越接近目标。",
      ),
    ),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("foot-note")]),
    "textContent",
    combine(
      combine(
        v(
          "最深穿透取所有支撑足帧的最大值。滑速只计连续近地支撑，有效样本数按表中顺序为 ",
        ),
        call(
          call(sum, "map", [
            v((v_value : V) => {
              call(prop(prop(v_value, "feet"), "slip"), "toLocaleString", [])
            }),
          ]),
          "join",
          [v(" / ")],
        ),
      ),
      v("。"),
    ),
  )
  |> ignore
  let baseline : V = prop(lookup(sum, v(0)), "feet")
  let locked : V = prop(lookup(sum, v(5)), "feet")
  put(
    invoke(query_node.val, [v("contact-result")]),
    "textContent",
    if truthy(
        then_value(prop(baseline, "samples"), () => prop(locked, "samples")),
      ) {
      combine(
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(
                          combine(
                            combine(
                              v("几何复查方案与原版对照 · 触地 "),
                              invoke(show.val, [
                                lookup(prop(baseline, "ratios"), v(0)),
                                v(2),
                              ]),
                            ),
                            v("% → "),
                          ),
                          invoke(show.val, [
                            lookup(prop(locked, "ratios"), v(0)),
                            v(2),
                          ]),
                        ),
                        v("%，离地超过 20 mm "),
                      ),
                      invoke(show.val, [
                        lookup(prop(baseline, "ratios"), v(2)),
                        v(2),
                      ]),
                    ),
                    v("% → "),
                  ),
                  invoke(show.val, [lookup(prop(locked, "ratios"), v(2)), v(2)]),
                ),
                v("%，滑速 "),
              ),
              invoke(show.val, [prop(baseline, "speed"), v(2)]),
            ),
            v(" → "),
          ),
          invoke(show.val, [prop(locked, "speed"), v(2)]),
        ),
        v(" cm/s。"),
      )
    } else {
      v("此范围内没有标记为支撑的足帧。")
    },
  )
  |> ignore
  let m : V = invoke(global_value("Number"), [
    prop(invoke(query_node.val, [v("candidate")]), "value"),
  ])
  let changes : V = call(clips, "map", [
    v((c : V) => {
      obj([
        ("c", c),
        ("v", lookup(prop(c, "variants"), m)),
        ("b", lookup(prop(c, "variants"), v(0))),
      ])
    }),
  ])
  let names : V = v((a : V) => {
    fallback(
      call(
        call(a, "map", [
          v((x : V) => invoke(short.val, [prop(prop(x, "c"), "id")])),
        ]),
        "join",
        [v("、")],
      ),
      () => v("无"),
    )
  })
  put(
    invoke(query_node.val, [v("changes")]),
    "textContent",
    combine(
      combine(
        combine(
          combine(
            v("新完成："),
            invoke(names, [
              call(changes, "filter", [
                v((x : V) => {
                  then_value(prop(prop(x, "v"), "completed"), () => {
                    v(!truthy(prop(prop(x, "b"), "completed")))
                  })
                }),
              ]),
            ]),
          ),
          v("。转为提前停止："),
        ),
        invoke(names, [
          call(changes, "filter", [
            v((x : V) => {
              then_value(v(!truthy(prop(prop(x, "v"), "completed"))), () => {
                prop(prop(x, "b"), "completed")
              })
            }),
          ]),
        ]),
      ),
      v("。"),
    ),
  )
  |> ignore
  let rejected : V = call(changes, "filter", [
    v((x : V) => {
      then_value(prop(prop(x, "b"), "screen"), () => {
        v(!truthy(prop(prop(x, "v"), "screen")))
      })
    }),
  ])
  put(
    invoke(query_node.val, [v("gates")]),
    "textContent",
    combine(
      combine(
        v("参考筛查新增失败 · "),
        fallback(
          call(
            call(rejected, "map", [
              v((x : V) => {
                combine(
                  combine(
                    combine(
                      invoke(short.val, [prop(prop(x, "c"), "id")]),
                      v("（"),
                    ),
                    call(
                      call(prop(prop(x, "v"), "reasons"), "map", [
                        v((r : V) => {
                          coalesce(
                            lookup(
                              prop(
                                prop(api_bindings, "dependency_0"),
                                "reasons",
                              ),
                              r,
                            ),
                            () => r,
                          )
                        }),
                      ]),
                      "join",
                      [v("、")],
                    ),
                  ),
                  v("）"),
                )
              }),
            ]),
            "join",
            [v("、")],
          ),
          () => v("无"),
        ),
      ),
      v("。"),
    ),
  )
  |> ignore
  if truthy(v(same(m, v(4)))) {
    let peak : V = lookup(
      call(
        call(
          call(rejected, "map", [
            v((x : V) => {
              call(locked_screens.val, "get", [prop(prop(x, "c"), "id")])
            }),
          ]),
          "filter",
          [
            v((x : V) => {
              call(prop(x, "reasons"), "includes", [v("self_collision")])
            }),
          ],
        ),
        "sort",
        [
          v((a : V, b : V) => {
            v(
              number(prop(b, "maximum_self_penetration_m")) -
              number(prop(a, "maximum_self_penetration_m")),
            )
          }),
        ],
      ),
      v(0),
    )
    if truthy(peak) {
      put(
        invoke(query_node.val, [v("gates")]),
        "textContent",
        combine(
          prop(invoke(query_node.val, [v("gates")]), "textContent"),
          combine(
            combine(
              combine(
                combine(
                  v(" 最深自碰撞发生在第 "),
                  prop(peak, "maximum_self_penetration_frame"),
                ),
                v(" 帧，穿透 "),
              ),
              invoke(show.val, [
                v(1000.0 * number(prop(peak, "maximum_self_penetration_m"))),
                v(1),
              ]),
            ),
            v(" mm。"),
          ),
        ),
      )
      |> ignore
    }
  }
  let foot_key : V = prop(invoke(query_node.val, [v("feet-scope")]), "value")
  if truthy(
      then_value(v(same(foot_key, v("physical_feet"))), () => {
        v(scalar(clips, "length") > 1.0)
      }),
    ) {
    let worse : V = prop(
      call(clips, "filter", [
        v((c : V) => {
          let a : V = lookup(lookup(prop(c, "variants"), v(0)), foot_key)
          let b : V = lookup(lookup(prop(c, "variants"), v(5)), foot_key)
          return then_value(
            then_value(v(number(prop(a, "samples")) > 0.0), () => {
              v(number(prop(b, "samples")) > 0.0)
            }),
            () => {
              v(
                number(prop(b, "near")) / number(prop(b, "samples")) <
                number(prop(a, "near")) / number(prop(a, "samples")),
              )
            },
          )
        }),
      ]),
      "length",
    )
    put(
      invoke(query_node.val, [v("contact-result")]),
      "textContent",
      combine(
        prop(invoke(query_node.val, [v("contact-result")]), "textContent"),
        combine(
          combine(combine(combine(v(" 其中 "), worse), v("/")), n),
          v(" 条动作的近地比例低于原版。"),
        ),
      ),
    )
    |> ignore
  }
  call(changes, "sort", [
    v((x : V, y : V) => {
      v(
        number(
          call(global_value("Math"), "abs", [
            v(
              number(prop(prop(y, "v"), "normalized_return")) -
              number(prop(prop(y, "b"), "normalized_return")),
            ),
          ]),
        ) -
        number(
          call(global_value("Math"), "abs", [
            v(
              number(prop(prop(x, "v"), "normalized_return")) -
              number(prop(prop(x, "b"), "normalized_return")),
            ),
          ]),
        ),
      )
    }),
  ])
  |> ignore
  for element_6544 in entries(changes) {
    let group_6544 : V = element_6544
    let c : V = prop(group_6544, "c")
    let v_value : V = prop(group_6544, "v")
    let b : V = prop(group_6544, "b")
    let tr : V = row(
      v("motion-list"),
      sequence([
        absent,
        invoke(show.val, [prop(b, "normalized_return"), v(4)]),
        invoke(show.val, [prop(v_value, "normalized_return"), v(4)]),
        invoke(signed.val, [
          v(
            number(prop(v_value, "normalized_return")) -
            number(prop(b, "normalized_return")),
          ),
        ]),
        combine(combine(prop(b, "steps"), v("/")), prop(c, "expected_steps")),
        combine(
          combine(prop(v_value, "steps"), v("/")),
          prop(c, "expected_steps"),
        ),
        if truthy(prop(v_value, "screen")) {
          v("通过")
        } else {
          call(
            call(prop(v_value, "reasons"), "map", [
              v((s : V) => {
                coalesce(
                  lookup(prop(prop(api_bindings, "dependency_0"), "reasons"), s),
                  () => s,
                )
              }),
            ]),
            "join",
            [v("、")],
          )
        },
      ]),
    )
    let button : V = invoke(node.val, [
      v("button"),
      invoke(short.val, [prop(c, "id")]),
      prop(tr, "firstChild"),
    ])
    put(
      button,
      "onclick",
      v(() => {
        put(
          invoke(query_node.val, [v("scope")]),
          "selectedIndex",
          combine(call(prop(report.val, "clips"), "indexOf", [c]), v(1)),
        )
        |> ignore
        render() |> ignore
        call(invoke(query_node.val, [v("scope")]), "scrollIntoView", [
          obj([("block", v("center"))]),
        ])
        |> ignore
        undef()
      }),
    )
    |> ignore
  }
  undef()
}

///|
fn start() -> V {
  promise(() => {
    let res : V = wait(() => {
      invoke(global_value("fetch"), [
        make(global_value("URL"), [
          v("./heldout/arm-ik/results.json"),
          prop(global_value("document"), "baseURI"),
        ]),
      ])
    })
    if truthy(v(!truthy(prop(res, "ok")))) {
      return @host.reject(
        invoke(global_value("Error"), [
          combine(v("读取实验结果失败 "), prop(res, "status")),
        ]),
      )
    }
    ({
      report.val = wait(() => call(res, "json", []))
      report.val
    })
    |> ignore
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              v(
                !same(prop(report.val, "format"), v("moonrobo.arm-ik-study.v1")),
              ),
              () => v(!same(prop(prop(report.val, "clips"), "length"), v(40))),
            ),
            () => {
              v(
                !same(
                  call(
                    call(prop(report.val, "runs"), "map", [
                      v((r : V) => prop(r, "mode")),
                    ]),
                    "join",
                    [],
                  ),
                  call(
                    prop(prop(api_bindings, "dependency_0"), "modes"),
                    "join",
                    [],
                  ),
                ),
              )
            },
          )
        }),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [v("评测清单不匹配")]),
      )
    }
    let locked : V = wait(() => {
      invoke(global_value("fetch"), [
        make(global_value("URL"), [
          v("./heldout/arm-ik/arms-only/references.json"),
          prop(global_value("document"), "baseURI"),
        ]),
      ])
    })
    if truthy(v(!truthy(prop(locked, "ok")))) {
      return @host.reject(
        invoke(global_value("Error"), [
          combine(v("读取参考筛查失败 "), prop(locked, "status")),
        ]),
      )
    }
    let refs : V = wait(() => call(locked, "json", []))
    if truthy(
        fallback(
          v(!same(prop(refs, "panel_sha256"), prop(report.val, "panel_sha256"))),
          () => {
            v(
              !same(
                prop(prop(refs, "clips"), "length"),
                prop(prop(report.val, "clips"), "length"),
              ),
            )
          },
        ),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [v("筛查与动作清单不匹配")]),
      )
    }
    @host.checked(() => {
      locked_screens.val = make(global_value("Map"), [
        call(prop(refs, "clips"), "map", [
          v((c : V) => sequence([prop(c, "id"), prop(c, "screen")])),
        ]),
      ])
      locked_screens.val
    })
    |> ignore
    let checked : V = wait(() => {
      invoke(global_value("fetch"), [
        make(global_value("URL"), [
          v("./heldout/arm-ik/arms-guarded/references.json"),
          prop(global_value("document"), "baseURI"),
        ]),
      ])
    })
    if truthy(v(!truthy(prop(checked, "ok")))) {
      return @host.reject(
        invoke(global_value("Error"), [
          combine(v("读取几何复查结果失败 "), prop(checked, "status")),
        ]),
      )
    }
    let evidence : V = wait(() => call(checked, "json", []))
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              v(
                !same(
                  prop(evidence, "panel_sha256"),
                  prop(report.val, "panel_sha256"),
                ),
              ),
              () => {
                v(
                  !same(
                    prop(prop(evidence, "clips"), "length"),
                    prop(prop(report.val, "clips"), "length"),
                  ),
                )
              },
            ),
            () => {
              call(prop(evidence, "clips"), "some", [
                v((c : V, i : V) => {
                  fallback(
                    v(
                      !same(
                        prop(c, "id"),
                        prop(lookup(prop(report.val, "clips"), i), "id"),
                      ),
                    ),
                    () => {
                      v(
                        !same(
                          prop(c, "reference_sha256"),
                          prop(
                            lookup(
                              prop(
                                lookup(prop(report.val, "clips"), i),
                                "variants",
                              ),
                              v(5),
                            ),
                            "reference_sha256",
                          ),
                        ),
                      )
                    },
                  )
                }),
              ])
            },
          )
        }),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [v("复查与动作清单不匹配")]),
      )
    }
    @host.checked(() => {
      guarded_refs.val = make(global_value("Map"), [
        call(prop(evidence, "clips"), "map", [
          v((c : V) => sequence([prop(c, "id"), c])),
        ]),
      ])
      guarded_refs.val
    })
    |> ignore
    for
      element_8230 in entries(
        call(prop(prop(api_bindings, "dependency_0"), "modes"), "entries", []),
      ) {
      let group_8230 : V = element_8230
      let i : V = opt(group_8230, "0")
      let mode : V = opt(group_8230, "1")
      let line : V = @host.checked(() => {
        invoke(node.val, [
          v("p"),
          combine(
            lookup(prop(prop(api_bindings, "dependency_0"), "labels"), i),
            v(" · "),
          ),
          invoke(query_node.val, [v("raw-reports")]),
        ])
      })
      @host.checked(() => {
        put(
          invoke(node.val, [v("a"), v("参考筛查"), line]),
          "href",
          combine(combine(v("./heldout/arm-ik/"), mode), v("/references.json")),
        )
      })
      |> ignore
      @host.checked(() => call(line, "append", [v(" · ")])) |> ignore
      @host.checked(() => {
        put(
          invoke(node.val, [v("a"), v("完整评测"), line]),
          "href",
          combine(combine(v("./heldout/arm-ik/"), mode), v("/final.json")),
        )
      })
      |> ignore
    }
    let picker : V = @host.checked(() => invoke(query_node.val, [v("scope")]))
    @host.checked(() => {
      call(picker, "replaceChildren", [
        make(global_value("Option"), [v("全部 40 条动作"), v("")]),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(report.val, "clips"), "forEach", [
        v((c : V) => {
          call(picker, "add", [
            make(global_value("Option"), [prop(c, "id"), prop(c, "id")]),
          ])
        }),
      ])
    })
    |> ignore
    let wanted : V = @host.checked(() => {
      call(
        prop(
          make(global_value("URL"), [prop(global_value("location"), "href")]),
          "searchParams",
        ),
        "get",
        [v("motion")],
      )
    })
    @host.checked(() => {
      put(
        picker,
        "selectedIndex",
        combine(
          v(1),
          call(prop(report.val, "clips"), "findIndex", [
            v((c : V) => {
              fallback(v(same(prop(c, "id"), wanted)), () => {
                v(same(invoke(short.val, [prop(c, "id")]), wanted))
              })
            }),
          ]),
        ),
      )
    })
    |> ignore
    @host.checked(() => put(picker, "disabled", v(false))) |> ignore
    @host.checked(() => {
      put(
        picker,
        "onchange",
        put(
          invoke(query_node.val, [v("feet-scope")]),
          "onchange",
          put(invoke(query_node.val, [v("candidate")]), "onchange", v(render)),
        ),
      )
    })
    |> ignore
    @host.checked(() => render()) |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("results")]), "hidden", v(false))
    })
    |> ignore
    undef()
  })
}

///|
fn show_fine_tune() -> V {
  promise(() => {
    let load : V = v((file : V) => {
      promise(() => {
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            combine(v("./heldout/arm-ik/finetune/"), file),
          ])
        })
        if truthy(v(!truthy(prop(response, "ok")))) {
          return @host.reject(
            invoke(global_value("Error"), [
              v("微调实验数据暂时无法读取。"),
            ]),
          )
        }
        return @host.checked(() => call(response, "json", []))
      })
    })
    let group_9202 : V = wait(() => {
      call(global_value("Promise"), "all", [
        sequence([
          invoke(load, [v("result.json")]),
          invoke(load, [v("tracking.json")]),
        ]),
      ])
    })
    let result_value : V = opt(group_9202, "0")
    let tracking : V = opt(group_9202, "1")
    for
      element_9301 in entries(
        sequence([
          sequence([
            v("原 40 条（回归）"),
            prop(result_value, "development40"),
          ]),
          sequence([
            v("新增 21 条（留出）"),
            prop(result_value, "fresh21"),
          ]),
        ]),
      ) {
      let group_9301 : V = element_9301
      let label : V = opt(group_9301, "0")
      let data : V = opt(group_9301, "1")
      @host.checked(() => {
        row(
          v("finetune-scores"),
          sequence([
            label,
            invoke(show.val, [prop(data, "baseline_mean_return"), v(4)]),
            invoke(show.val, [prop(data, "candidate_mean_return"), v(4)]),
            invoke(signed.val, [prop(data, "paired_return_delta")]),
            combine(
              combine(prop(data, "baseline_completed"), v("/")),
              prop(data, "motions"),
            ),
            combine(
              combine(prop(data, "candidate_completed"), v("/")),
              prop(data, "motions"),
            ),
          ]),
        )
      })
      |> ignore
    }
    let changes : V = @host.checked(() => {
      call(
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                prop(result_value, "development_motions"),
              ]),
            ),
            v(
              call(global_value("Array"), "from", [
                prop(result_value, "fresh_motions"),
              ]),
            ),
          ]).cast(),
        ),
        "filter",
        [
          v((m : V) => {
            v(
              !same(
                prop(m, "baseline_completed"),
                prop(m, "candidate_completed"),
              ),
            )
          }),
        ],
      )
    })
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("finetune-changes")]),
        "textContent",
        combine(
          call(
            call(changes, "map", [
              v((m : V) => {
                combine(
                  combine(
                    combine(
                      combine(
                        combine(invoke(short.val, [prop(m, "motion")]), v(" ")),
                        call(prop(m, "baseline_steps"), "toLocaleString", [
                          v("zh-CN"),
                        ]),
                      ),
                      v(" → "),
                    ),
                    call(prop(m, "candidate_steps"), "toLocaleString", [
                      v("zh-CN"),
                    ]),
                  ),
                  v(" 步"),
                )
              }),
            ]),
            "join",
            [v("。")],
          ),
          v("。"),
        ),
      )
    })
    |> ignore
    let group_9985 : V = prop(tracking, "right_shoulder_tracking_rmse_deg")
    let a : V = opt(group_9985, "0")
    let b : V = opt(group_9985, "1")
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("finetune-tracking")]),
        "textContent",
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    v("原 40 条中，两版共同执行了 "),
                    call(prop(tracking, "common_steps"), "toLocaleString", [
                      v("zh-CN"),
                    ]),
                  ),
                  v(" 步。右肩相对参考的朝向 RMS 从 "),
                ),
                invoke(show.val, [a, v(2)]),
              ),
              v("° 变为 "),
            ),
            invoke(show.val, [b, v(2)]),
          ),
          v("°。"),
        ),
      )
    })
    |> ignore
    let feet : V = prop(tracking, "foot_stance_common")
    let near : V = @host.checked(() => {
      call(feet, "map", [
        v((f : V) => {
          combine(
            invoke(show.val, [
              v(100.0 * number(prop(f, "near")) / number(prop(f, "samples"))),
              v(2),
            ]),
            v("%"),
          )
        }),
      ])
    })
    let speed : V = @host.checked(() => {
      call(feet, "map", [
        v((f : V) => {
          invoke(show.val, [
            v(
              50.0 *
              number(prop(f, "slip_distance_m")) /
              number(prop(f, "slip_samples")),
            ),
            v(3),
          ])
        }),
      ])
    })
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("finetune-feet")]),
        "textContent",
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        v(
                          "共同时间窗内，支撑脚距地 ≤ 2 mm 的占比从 ",
                        ),
                        lookup(near, v(0)),
                      ),
                      v(" 变为 "),
                    ),
                    lookup(near, v(1)),
                  ),
                  v("，近地支撑脚的平均滑速从 "),
                ),
                lookup(speed, v(0)),
              ),
              v(" 变为 "),
            ),
            lookup(speed, v(1)),
          ),
          v(" m/s。"),
        ),
      )
    })
    |> ignore
    fn update_replay() -> V {
      let link : V = make(global_value("URL"), [replay.val])
      let selected : V = if truthy(
          prop(invoke(query_node.val, [v("scope")]), "disabled"),
        ) {
        call(
          prop(
            make(global_value("URL"), [prop(global_value("location"), "href")]),
            "searchParams",
          ),
          "get",
          [v("motion")],
        )
      } else {
        prop(invoke(query_node.val, [v("scope")]), "value")
      }
      call(prop(link, "searchParams"), "set", [
        v("motion"),
        invoke(short.val, [fallback(selected, () => v("karate/M_Move3"))]),
      ])
      |> ignore
      call(prop(link, "searchParams"), "set", [v("e1"), v("arm-ft100")])
      |> ignore
      put(invoke(query_node.val, [v("finetune-replay")]), "href", link)
      |> ignore
      undef()
    }
    @host.checked(() => {
      call(invoke(query_node.val, [v("scope")]), "addEventListener", [
        v("change"),
        v(update_replay),
      ])
    })
    |> ignore
    @host.checked(() => update_replay()) |> ignore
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
  show.val = v((x : V, n : V) => {
    if truthy(v(!exists(x))) {
      v("—")
    } else {
      call(x, "toFixed", [n])
    }
  })
  signed.val = v((x : V) => {
    combine(
      if truthy(v(number(x) < 0.0)) {
        v("−")
      } else {
        v("+")
      },
      invoke(show.val, [call(global_value("Math"), "abs", [x]), v(4)]),
    )
  })
  short.val = v((id : V) => call(call(id, "split", [v("/")]), "at", [v(-1.0)]))
  node.val = v((tag : V, txt : V, parent : V) => {
    let e : V = call(global_value("document"), "createElement", [tag])
    if truthy(v(exists(txt))) {
      put(e, "textContent", txt) |> ignore
    }
    optional_method(parent, "append", [e]) |> ignore
    return e
  })
  replay.val = make(global_value("URL"), [
    prop(invoke(query_node.val, [v("replay")]), "href"),
  ])
  call(start(), "catch", [
    v((e : V) => {
      put(
        invoke(query_node.val, [v("status")]),
        "textContent",
        prop(e, "message"),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(show_fine_tune(), "catch", [
    v((error_value : V) => {
      put(
        invoke(query_node.val, [v("finetune-status")]),
        "textContent",
        prop(error_value, "message"),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
