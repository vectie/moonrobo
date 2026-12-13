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
  coalesce,
  then_value,
  optional_lookup,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let element : Ref[V] = Ref(undef())

///|
let old_offsets : Ref[V] = Ref(undef())

///|
let old_peak : Ref[V] = Ref(undef())

///|
let seconds : Ref[V] = Ref(undef())

///|
let degrees : Ref[V] = Ref(undef())

///|
let radians : Ref[V] = Ref(undef())

///|
let valid_vector : Ref[V] = Ref(undef())

///|
let trace : Ref[V] = Ref(undef())

///|
let slider : Ref[V] = Ref(undef())

///|
let is_transfer : Ref[V] = Ref(undef())

///|
let is_raised : Ref[V] = Ref(undef())

///|
let is_gesture : Ref[V] = Ref(undef())

///|
let is_policy : Ref[V] = Ref(undef())

///|
let is_recorded : Ref[V] = Ref(undef())

///|
let recorded_tape : Ref[V] = Ref(undef())

///|
let last_frame : Ref[V] = Ref(undef())

///|
let step : Ref[V] = Ref(undef())

///|
let started : Ref[V] = Ref(undef())

///|
let measured : Ref[V] = Ref(undef())

///|
let planned : Ref[V] = Ref(undef())

///|
let joints : Ref[V] = Ref(undef())

///|
let elbow : Ref[V] = Ref(undef())

///|
let right_elbow : Ref[V] = Ref(undef())

///|
let base : Ref[V] = Ref(undef())

///|
let base_ori : Ref[V] = Ref(undef())

///|
let last_stamp : Ref[V] = Ref(undef())

///|
let last_new : Ref[V] = Ref(undef())

///|
let shadow : Ref[V] = Ref(undef())

///|
let gesture : Ref[V] = Ref(undef())

///|
let policy : Ref[V] = Ref(undef())

///|
let curve_key : Ref[V] = Ref(undef())

///|
let curves : Ref[V] = Ref(undef())

///|
fn update_curves() -> V {
  if truthy(invoke(is_policy.val, [])) {
    let key : V = v(
      "policy:" + string(prop(invoke(element.val, [v("trace-joint")]), "value")),
    )
    if truthy(v(!same(key, curve_key.val))) {
      ({
        curve_key.val = key
        curve_key.val
      })
      |> ignore
      ({
        curves.val = invoke(
          prop(prop(api_bindings, "dependency_5"), "policyCurves"),
          [
            policy.val,
            invoke(global_value("Number"), [
              prop(invoke(element.val, [v("trace-joint")]), "value"),
            ]),
          ],
        )
        curves.val
      })
      |> ignore
    }
    return undef()
  }
  if truthy(invoke(is_gesture.val, [])) {
    let key : V = v(
      "typing:" + string(prop(invoke(element.val, [v("trace-joint")]), "value")),
    )
    if truthy(v(!same(key, curve_key.val))) {
      ({
        curve_key.val = key
        curve_key.val
      })
      |> ignore
      ({
        curves.val = invoke(
          prop(prop(api_bindings, "dependency_3"), "replayCurves"),
          [
            gesture.val,
            invoke(global_value("Number"), [
              prop(invoke(element.val, [v("trace-joint")]), "value"),
            ]),
          ],
        )
        curves.val
      })
      |> ignore
    }
    return undef()
  }
  let left : V = invoke(degrees.val, [
    coalesce(optional_lookup(base.val, elbow.val), () => v(0)),
  ])
  let right : V = invoke(degrees.val, [
    coalesce(optional_lookup(base.val, right_elbow.val), () => v(0)),
  ])
  let key : V = v(
    string(invoke(is_raised.val, [])) +
    ":" +
    string(invoke(is_transfer.val, [])) +
    ":" +
    string(left) +
    ":" +
    string(right),
  )
  if truthy(v(same(key, curve_key.val))) {
    return undef()
  }
  ({
    curve_key.val = key
    curve_key.val
  })
  |> ignore
  if truthy(invoke(is_raised.val, [])) {
    ({
      curves.val = sequence([sequence([]), sequence([])])
      curves.val
    })
    |> ignore
    for i = v(0)
        truthy(v(number(i) <= number(invoke(last_frame.val, []))))
        i = v(number(i) + 1.0) {
      let pair : V = if truthy(invoke(is_transfer.val, [])) {
        invoke(prop(prop(api_bindings, "dependency_4"), "elbowTransferPair"), [
          i,
          left,
          right,
          invoke(degrees.val, [
            lookup(
              prop(lookup(prop(gesture.val, "frames"), v(0)), "reference"),
              combine(v(7), elbow.val),
            ),
          ]),
          invoke(degrees.val, [
            lookup(
              prop(lookup(prop(gesture.val, "frames"), v(0)), "reference"),
              combine(v(7), right_elbow.val),
            ),
          ]),
        ])
      } else {
        invoke(prop(prop(api_bindings, "dependency_1"), "raisedPair"), [
          i, left, right,
        ])
      }
      call(lookup(curves.val, v(0)), "push", [lookup(pair, v(0))]) |> ignore
      call(lookup(curves.val, v(1)), "push", [lookup(pair, v(1))]) |> ignore
    }
  } else {
    ({
      curves.val = sequence([old_offsets.val, sequence([])])
      curves.val
    })
    |> ignore
  }
  undef()
}

///|
fn draw_trace() -> V {
  update_curves() |> ignore
  let w : V = prop(trace.val, "clientWidth")
  let h : V = prop(trace.val, "clientHeight")
  let d : V = fallback(global_value("devicePixelRatio"), () => v(1))
  put(
    trace.val,
    "width",
    call(global_value("Math"), "round", [v(number(w) * number(d))]),
  )
  |> ignore
  put(
    trace.val,
    "height",
    call(global_value("Math"), "round", [v(number(h) * number(d))]),
  )
  |> ignore
  let ctx : V = call(trace.val, "getContext", [v("2d")])
  call(ctx, "scale", [d, d]) |> ignore
  let last : V = invoke(last_frame.val, [])
  let x : V = v((i : V) => {
    combine(v(30), v((number(w) - 36.0) * number(i) / number(last)))
  })
  let minimum : V = if truthy(invoke(is_recorded.val, [])) {
    v(
      number(
        call(
          global_value("Math"),
          "min",
          spread([
            v(
              call(global_value("Array"), "from", [call(curves.val, "flat", [])]),
            ),
          ]).cast(),
        ),
      ) -
      1.0,
    )
  } else {
    v(-90.0)
  }
  let maximum : V = if truthy(invoke(is_recorded.val, [])) {
    combine(
      call(
        global_value("Math"),
        "max",
        spread([
          v(call(global_value("Array"), "from", [call(curves.val, "flat", [])])),
        ]).cast(),
      ),
      v(1),
    )
  } else {
    v(0)
  }
  let y : V = if truthy(invoke(is_recorded.val, [])) {
    v((angle : V) => {
      combine(
        v(7),
        v(
          (number(h) - 14.0) *
          (number(maximum) - number(angle)) /
          (number(maximum) - number(minimum)),
        ),
      )
    })
  } else {
    v((angle : V) => {
      combine(v(number(h) - 7.0), v((number(h) - 14.0) * number(angle) / 90.0))
    })
  }
  put(ctx, "fillStyle", v("#536368")) |> ignore
  put(ctx, "font", v("12px sans-serif")) |> ignore
  call(ctx, "fillText", [
    if truthy(invoke(is_recorded.val, [])) {
      v(string(call(maximum, "toFixed", [v(0)])) + "°")
    } else {
      v("90°")
    },
    v(1),
    v(15),
  ])
  |> ignore
  call(ctx, "fillText", [
    if truthy(invoke(is_recorded.val, [])) {
      v(string(call(minimum, "toFixed", [v(0)])) + "°")
    } else {
      v("0°")
    },
    v(1),
    v(number(h) - 4.0),
  ])
  |> ignore
  let axis : V = call(global_value("Math"), "max", [
    minimum,
    call(global_value("Math"), "min", [maximum, v(0)]),
  ])
  put(ctx, "strokeStyle", v("#cdd9d5")) |> ignore
  call(ctx, "beginPath", []) |> ignore
  call(ctx, "moveTo", [invoke(x, [v(0)]), invoke(y, [axis])]) |> ignore
  call(ctx, "lineTo", [invoke(x, [last]), invoke(y, [axis])]) |> ignore
  call(ctx, "stroke", []) |> ignore
  let stride : V = call(global_value("Math"), "max", [
    v(1),
    call(global_value("Math"), "floor", [
      v(
        number(last) /
        number(call(global_value("Math"), "max", [v(1), v(number(w) * 2.0)])),
      ),
    ]),
  ])
  call(curves.val, "forEach", [
    v((values : V, side : V) => {
      if truthy(v(!truthy(prop(values, "length")))) {
        return undef()
      }
      put(
        ctx,
        "strokeStyle",
        lookup(sequence([v("#006457"), v("#315aa8"), v("#71552f")]), side),
      )
      |> ignore
      put(ctx, "lineWidth", v(2)) |> ignore
      call(ctx, "setLineDash", [
        lookup(
          sequence([
            sequence([]),
            sequence([v(6), v(4)]),
            sequence([v(2), v(4)]),
          ]),
          side,
        ),
      ])
      |> ignore
      call(ctx, "beginPath", []) |> ignore
      call(ctx, "moveTo", [invoke(x, [v(0)]), invoke(y, [lookup(values, v(0))])])
      |> ignore
      for i = stride
          truthy(v(number(i) <= number(last)))
          i = combine(i, stride) {
        call(ctx, "lineTo", [invoke(x, [i]), invoke(y, [lookup(values, i)])])
        |> ignore
      }
      call(ctx, "lineTo", [invoke(x, [last]), invoke(y, [lookup(values, last)])])
      |> ignore
      call(ctx, "stroke", []) |> ignore
      call(ctx, "setLineDash", [sequence([])]) |> ignore
      call(ctx, "beginPath", []) |> ignore
      call(ctx, "arc", [
        invoke(x, [step.val]),
        invoke(y, [lookup(values, step.val)]),
        if truthy(side) {
          v(3)
        } else {
          v(4)
        },
        v(0),
        v(2.0 * number(prop(global_value("Math"), "PI"))),
      ])
      |> ignore
      put(
        ctx,
        "fillStyle",
        lookup(sequence([v("#006457"), v("#315aa8"), v("#71552f")]), side),
      )
      |> ignore
      call(ctx, "fill", []) |> ignore
      undef()
    }),
  ])
  |> ignore
  undef()
}

///|
fn reflect(next : V) -> V {
  ({
    step.val = call(global_value("Math"), "max", [
      v(0),
      call(global_value("Math"), "min", [invoke(last_frame.val, []), next]),
    ])
    step.val
  })
  |> ignore
  put(slider.val, "max", invoke(last_frame.val, [])) |> ignore
  put(slider.val, "value", step.val) |> ignore
  put(
    invoke(element.val, [v("trace-joint-label")]),
    "hidden",
    v(!truthy(invoke(is_recorded.val, []))),
  )
  |> ignore
  put(
    invoke(element.val, [v("viewport-play")]),
    "hidden",
    then_value(v(!truthy(invoke(is_recorded.val, []))), () => {
      v(!truthy(invoke(is_transfer.val, [])))
    }),
  )
  |> ignore
  put(
    invoke(element.val, [v("planned-heading")]),
    "textContent",
    if truthy(invoke(is_recorded.val, [])) {
      v("记录回放")
    } else {
      v("动作预览")
    },
  )
  |> ignore
  put(
    invoke(element.val, [v("measured-legend")]),
    "hidden",
    put(
      invoke(element.val, [v("policy-values")]),
      "hidden",
      v(!truthy(invoke(is_policy.val, []))),
    ),
  )
  |> ignore
  if truthy(invoke(is_policy.val, [])) {
    return reflect_policy()
  }
  if truthy(gesture.val) {
    put(
      invoke(element.val, [v("replay-note")]),
      "hidden",
      then_value(v(!truthy(invoke(is_gesture.val, []))), () => {
        v(!truthy(invoke(is_transfer.val, [])))
      }),
    )
    |> ignore
    put(
      invoke(element.val, [v("replay-note")]),
      "textContent",
      if truthy(invoke(is_transfer.val, [])) {
        v(
          "双肘过渡预览：仅改变左右肘屈伸，腿部、肩部与其余目标保持起始值。网页播放不会启动实机。",
        )
      } else {
        v(
          "站立打字：参考中的最大腿部关节变化约 2.10°。记录的 Actor 左踝目标约 20–37°，因此完整动作未在实机执行。左侧为当前实时遥测。",
        )
      },
    )
    |> ignore
  }
  put(
    invoke(element.val, [v("reference-detail")]),
    "textContent",
    if truthy(invoke(is_gesture.val, [])) {
      v(" · 根部位置固定")
    } else {
      v(" · 其余关节保持起始角度")
    },
  )
  |> ignore
  if truthy(invoke(is_gesture.val, [])) {
    return reflect_gesture()
  }
  let raised : V = invoke(is_raised.val, [])
  update_curves() |> ignore
  let angle : V = if truthy(raised) {
    v(
      "左 " +
      string(
        call(lookup(lookup(curves.val, v(0)), step.val), "toFixed", [v(1)]),
      ) +
      "° · 右 " +
      string(
        call(lookup(lookup(curves.val, v(1)), step.val), "toFixed", [v(1)]),
      ) +
      "°",
    )
  } else {
    v(string(call(lookup(old_offsets.val, step.val), "toFixed", [v(3)])) + "°")
  }
  put(invoke(element.val, [v("delta")]), "textContent", angle) |> ignore
  put(
    invoke(element.val, [v("clock")]),
    "textContent",
    v(
      string(call(invoke(seconds.val, [step.val]), "toFixed", [v(2)])) +
      " / " +
      string(
        call(invoke(seconds.val, [invoke(last_frame.val, [])]), "toFixed", [
          v(2),
        ]),
      ) +
      " s",
    ),
  )
  |> ignore
  put(
    invoke(element.val, [v("trace-heading")]),
    "textContent",
    if truthy(raised) {
      v("双肘目标角度")
    } else {
      v("左肘相对起点变化")
    },
  )
  |> ignore
  put(
    invoke(element.val, [v("preview-phase")]),
    "textContent",
    if truthy(invoke(is_transfer.val, [])) {
      invoke(prop(prop(api_bindings, "dependency_4"), "elbowTransferPhase"), [
        step.val,
      ])
    } else if truthy(raised) {
      v(
        "预览阶段：" +
        string(
          invoke(prop(prop(api_bindings, "dependency_1"), "raisedPhase"), [
            step.val,
          ]),
        ),
      )
    } else {
      v("左肘旧参考 / 已记录影子输出")
    },
  )
  |> ignore
  put(invoke(element.val, [v("right-legend")]), "hidden", v(!truthy(raised)))
  |> ignore
  put(
    invoke(element.val, [v("left-legend")]),
    "textContent",
    v("左肘（实线）"),
  )
  |> ignore
  put(
    invoke(element.val, [v("right-legend")]),
    "textContent",
    v("右肘（虚线）"),
  )
  |> ignore
  put(
    invoke(element.val, [v("peak")]),
    "textContent",
    if truthy(invoke(is_transfer.val, [])) {
      v("查看双肘姿态")
    } else if truthy(raised) {
      v("双肘 90°")
    } else {
      v("查看峰值")
    },
  )
  |> ignore
  put(
    invoke(element.val, [v("left-drop")]),
    "hidden",
    put(
      invoke(element.val, [v("right-drop")]),
      "hidden",
      fallback(v(!truthy(raised)), () => invoke(is_transfer.val, [])),
    ),
  )
  |> ignore
  call(slider.val, "setAttribute", [
    v("aria-valuetext"),
    v(
      string(call(invoke(seconds.val, [step.val]), "toFixed", [v(2)])) +
      " 秒，" +
      string(angle),
    ),
  ])
  |> ignore
  call(trace.val, "setAttribute", [
    v("aria-label"),
    if truthy(invoke(is_transfer.val, [])) {
      v(
        "双肘平滑进入打字参考姿态、保持后返回起始姿态的预览曲线",
      )
    } else if truthy(raised) {
      v(
        "双肘抬至 90 度后，左右交替下落 30 度再抬回的预览曲线",
      )
    } else {
      v("左肘屈伸参考曲线")
    },
  ])
  |> ignore
  draw_trace() |> ignore
  if truthy(v(!truthy(planned.val))) {
    return undef()
  }
  let recorded : V = then_value(
    then_value(v(!truthy(raised)), () => {
      v(
        same(
          prop(invoke(element.val, [v("pose-source")]), "value"),
          v("shadow"),
        ),
      )
    }),
    () => shadow.val,
  )
  let q : V = if truthy(raised) {
    call(base.val, "slice", [])
  } else if truthy(recorded) {
    call(lookup(prop(shadow.val, "nominal"), step.val), "slice", [])
  } else {
    call(coalesce(opt(shadow.val, "baseline"), () => base.val), "slice", [])
  }
  if truthy(raised) {
    put(
      q,
      string(elbow.val),
      invoke(radians.val, [lookup(lookup(curves.val, v(0)), step.val)]),
    )
    |> ignore
    put(
      q,
      string(right_elbow.val),
      invoke(radians.val, [lookup(lookup(curves.val, v(1)), step.val)]),
    )
    |> ignore
    put(
      invoke(element.val, [v("reference-origin")]),
      "textContent",
      if truthy(invoke(is_transfer.val, [])) {
        v(
          "当前采样起始姿态 → 打字参考的双肘姿态 → 原姿态；这是过渡预览",
        )
      } else {
        v("以本次采样的起始姿态预览 · 双肘目标 90° ↔ 60°")
      },
    )
    |> ignore
  } else if truthy(recorded) {
    put(
      invoke(element.val, [v("shadow-angle")]),
      "textContent",
      v(
        string(
          call(invoke(degrees.val, [lookup(q, elbow.val)]), "toFixed", [v(2)]),
        ) +
        "°",
      ),
    )
    |> ignore
    put(
      invoke(element.val, [v("recorded-angle")]),
      "textContent",
      v(
        string(
          call(
            invoke(degrees.val, [
              lookup(lookup(prop(shadow.val, "measured"), step.val), elbow.val),
            ]),
            "toFixed",
            [v(2)],
          ),
        ) +
        "°",
      ),
    )
    |> ignore
  } else {
    put(
      q,
      string(elbow.val),
      combine(
        lookup(q, elbow.val),
        invoke(radians.val, [lookup(old_offsets.val, step.val)]),
      ),
    )
    |> ignore
    put(
      invoke(element.val, [v("reference-origin")]),
      "textContent",
      if truthy(shadow.val) {
        v("以影子测试首帧实测姿态为起点")
      } else {
        v("以本次采样的起始姿态为参考")
      },
    )
    |> ignore
  }
  put(
    invoke(element.val, [v("reference-caption")]),
    "hidden",
    v(!truthy(v(!truthy(recorded)))),
  )
  |> ignore
  put(
    invoke(element.val, [v("shadow-caption")]),
    "hidden",
    v(!truthy(recorded)),
  )
  |> ignore
  call(planned.val, "pose", [
    sequence(
      spread([
        sequence([v(0)]),
        sequence([v(0)]),
        sequence([v(0.85)]),
        v(
          call(global_value("Array"), "from", [
            if truthy(raised) {
              base_ori.val
            } else {
              coalesce(opt(shadow.val, "baseline_ori"), () => base_ori.val)
            },
          ]),
        ),
        v(call(global_value("Array"), "from", [q])),
      ]).cast(),
    ),
  ])
  |> ignore
  call(planned.val, "render", []) |> ignore
  undef()
}

///|
fn reflect_gesture() -> V {
  update_curves() |> ignore
  let actor : V = v(
    same(
      prop(invoke(element.val, [v("pose-source")]), "value"),
      v("typing-actor"),
    ),
  )
  let values : V = v(
    "参考 " +
    string(call(lookup(lookup(curves.val, v(0)), step.val), "toFixed", [v(1)])) +
    "° · Actor " +
    string(call(lookup(lookup(curves.val, v(1)), step.val), "toFixed", [v(1)])) +
    "°",
  )
  put(invoke(element.val, [v("delta")]), "textContent", values) |> ignore
  put(
    invoke(element.val, [v("clock")]),
    "textContent",
    v(
      string(call(invoke(seconds.val, [step.val]), "toFixed", [v(2)])) +
      " / " +
      string(
        call(invoke(seconds.val, [invoke(last_frame.val, [])]), "toFixed", [
          v(2),
        ]),
      ) +
      " s",
    ),
  )
  |> ignore
  put(
    invoke(element.val, [v("trace-heading")]),
    "textContent",
    v("参考角度与 Actor 目标"),
  )
  |> ignore
  put(
    invoke(element.val, [v("preview-phase")]),
    "textContent",
    v(
      "站立打字 · " +
      string(prop(prop(gesture.val, "frames"), "length")) +
      " 帧影子记录 · 实机未执行该动作",
    ),
  )
  |> ignore
  put(
    invoke(element.val, [v("left-legend")]),
    "textContent",
    v("参考（实线）"),
  )
  |> ignore
  put(
    invoke(element.val, [v("right-legend")]),
    "textContent",
    v("Actor 目标（虚线）"),
  )
  |> ignore
  put(invoke(element.val, [v("right-legend")]), "hidden", v(false)) |> ignore
  put(invoke(element.val, [v("peak")]), "textContent", v("最大目标差"))
  |> ignore
  put(
    invoke(element.val, [v("left-drop")]),
    "hidden",
    put(invoke(element.val, [v("right-drop")]), "hidden", v(true)),
  )
  |> ignore
  put(invoke(element.val, [v("reference-caption")]), "hidden", v(false))
  |> ignore
  put(invoke(element.val, [v("shadow-caption")]), "hidden", v(true)) |> ignore
  put(
    invoke(element.val, [v("reference-origin")]),
    "textContent",
    if truthy(actor) {
      v(
        "Ascend 影子测试记录的 PD 目标，未发送；不代表物理运动预测",
      )
    } else {
      v("训练参考在 E1 模型上的回放，不是实机动作记录")
    },
  )
  |> ignore
  call(slider.val, "setAttribute", [
    v("aria-valuetext"),
    v(
      string(call(invoke(seconds.val, [step.val]), "toFixed", [v(2)])) +
      " 秒，" +
      string(values),
    ),
  ])
  |> ignore
  call(trace.val, "setAttribute", [
    v("aria-label"),
    v(
      "所选关节的训练参考角度与记录的 Actor PD 目标对比曲线",
    ),
  ])
  |> ignore
  draw_trace() |> ignore
  if truthy(planned.val) {
    call(planned.val, "pose", [
      lookup(
        lookup(prop(gesture.val, "frames"), step.val),
        if truthy(actor) {
          v("actor")
        } else {
          v("reference")
        },
      ),
    ])
    |> ignore
    call(planned.val, "render", []) |> ignore
  }
  undef()
}

///|
fn reflect_policy() -> V {
  update_curves() |> ignore
  let frame : V = lookup(prop(policy.val, "frames"), step.val)
  let source : V = call(
    prop(invoke(element.val, [v("pose-source")]), "value"),
    "slice",
    [v(7)],
  )
  let values : V = call(curves.val, "map", [
    v((points : V) => {
      v(string(call(lookup(points, step.val), "toFixed", [v(2)])) + "°")
    }),
  ])
  call(sequence([v("raw"), v("applied"), v("measured")]), "forEach", [
    v((name : V, i : V) => {
      put(
        invoke(element.val, [v("policy-" + string(name) + "-value")]),
        "textContent",
        lookup(values, i),
      )
    }),
  ])
  |> ignore
  put(
    invoke(element.val, [v("delta")]),
    "textContent",
    coalesce(
      opt(
        lookup(
          prop(invoke(element.val, [v("trace-joint")]), "selectedOptions"),
          v(0),
        ),
        "textContent",
      ),
      () => v(""),
    ),
  )
  |> ignore
  put(
    invoke(element.val, [v("clock")]),
    "textContent",
    v(
      string(call(invoke(seconds.val, [step.val]), "toFixed", [v(2)])) +
      " / " +
      string(
        call(invoke(seconds.val, [invoke(last_frame.val, [])]), "toFixed", [
          v(2),
        ]),
      ) +
      " s",
    ),
  )
  |> ignore
  put(
    invoke(element.val, [v("trace-heading")]),
    "textContent",
    v("模型目标、受限候选与历史实测"),
  )
  |> ignore
  let phase : V = lookup(
    obj([
      ("baseline", v("起始保持")),
      (
        "policy",
        v(
          "模型推理 · " +
          string(
            call(v(number(prop(frame, "authority")) * 100.0), "toFixed", [v(0)]),
          ) +
          "% 控制权",
        ),
      ),
      ("return", v("返回起始目标 · 非策略动作")),
    ]),
    prop(frame, "phase"),
  )
  put(
    invoke(element.val, [v("preview-phase")]),
    "textContent",
    v("记录阶段：" + string(phase)),
  )
  |> ignore
  put(
    invoke(element.val, [v("left-legend")]),
    "textContent",
    v("模型目标（实线）"),
  )
  |> ignore
  put(
    invoke(element.val, [v("right-legend")]),
    "textContent",
    v("受限候选（虚线）"),
  )
  |> ignore
  put(invoke(element.val, [v("right-legend")]), "hidden", v(false)) |> ignore
  put(invoke(element.val, [v("peak")]), "textContent", v("最大约束差"))
  |> ignore
  put(
    invoke(element.val, [v("left-drop")]),
    "hidden",
    put(invoke(element.val, [v("right-drop")]), "hidden", v(true)),
  )
  |> ignore
  put(invoke(element.val, [v("reference-caption")]), "hidden", v(false))
  |> ignore
  put(invoke(element.val, [v("shadow-caption")]), "hidden", v(true)) |> ignore
  put(
    invoke(element.val, [v("reference-origin")]),
    "textContent",
    lookup(
      obj([
        (
          "raw",
          v(
            "原始神经策略的关节目标；未采用的腿部输出也会显示",
          ),
        ),
        (
          "applied",
          v(
            "受限候选：仅双肘采用模型输出，其余 22 个电机记录保持起始目标",
          ),
        ),
        (
          "measured",
          v(
            "同帧模型输入来自先前保存的 E1 遥测；不是本次控制后的反馈",
          ),
        ),
      ]),
      source,
    ),
  )
  |> ignore
  put(
    invoke(element.val, [v("reference-detail")]),
    "textContent",
    v(" · 显示根部位置与朝向固定"),
  )
  |> ignore
  put(invoke(element.val, [v("replay-note")]), "hidden", v(false)) |> ignore
  put(
    invoke(element.val, [v("replay-note")]),
    "textContent",
    v(
      "真实 Ascend 推理记录：输入是历史 E1 遥测，不是实时数据。" +
      string(
        call(global_value("Math"), "round", [
          v(number(prop(policy.val, "maximum_authority")) * 100.0),
        ]),
      ) +
      "% 模型控制权，双肘候选未发送到机器人；左侧仅在遥测新鲜时显示当前实机。",
    ),
  )
  |> ignore
  call(slider.val, "setAttribute", [
    v("aria-valuetext"),
    v(
      string(call(invoke(seconds.val, [step.val]), "toFixed", [v(2)])) +
      " 秒，模型 " +
      string(lookup(values, v(0))) +
      "，候选 " +
      string(lookup(values, v(1))) +
      "，历史实测 " +
      string(lookup(values, v(2))),
    ),
  ])
  |> ignore
  call(trace.val, "setAttribute", [
    v("aria-label"),
    v(
      "所选关节的原始模型目标、受限候选目标与历史实测输入；候选未发送",
    ),
  ])
  |> ignore
  draw_trace() |> ignore
  if truthy(planned.val) {
    call(planned.val, "pose", [lookup(frame, source)]) |> ignore
    call(planned.val, "render", []) |> ignore
  }
  undef()
}

///|
fn pause() -> V {
  ({
    started.val = absent
    started.val
  })
  |> ignore
  put(
    invoke(element.val, [v("play")]),
    "textContent",
    if truthy(invoke(is_recorded.val, [])) {
      v("播放回放")
    } else {
      v("播放预览")
    },
  )
  |> ignore
  put(
    invoke(element.val, [v("viewport-play")]),
    "textContent",
    if truthy(invoke(is_transfer.val, [])) {
      v("播放过渡预览")
    } else {
      v("播放回放")
    },
  )
  |> ignore
  undef()
}

///|
fn animate(now : V) -> V {
  if truthy(v(same(started.val, absent))) {
    return undef()
  }
  let elapsed : V = v(number(now) - number(started.val))
  let next : V = if truthy(invoke(is_recorded.val, [])) {
    invoke(prop(prop(api_bindings, "dependency_3"), "replayFrameAt"), [
      invoke(recorded_tape.val, []),
      elapsed,
    ])
  } else {
    call(global_value("Math"), "min", [
      invoke(last_frame.val, []),
      call(global_value("Math"), "floor", [
        v(
          number(elapsed) /
          number(
            prop(prop(prop(api_bindings, "dependency_0"), "default"), "step_ms"),
          ),
        ),
      ]),
    ])
  }
  if truthy(v(!same(next, step.val))) {
    reflect(next) |> ignore
  }
  if truthy(v(same(next, invoke(last_frame.val, [])))) {
    pause() |> ignore
  } else {
    invoke(global_value("requestAnimationFrame"), [v(animate)]) |> ignore
  }
  undef()
}

///|
fn link_status(message : V, live : V) -> V {
  let node : V = invoke(element.val, [v("link-state")])
  put(prop(node, "dataset"), "live", invoke(global_value("String"), [live]))
  |> ignore
  if truthy(v(!same(prop(node, "textContent"), message))) {
    put(node, "textContent", message) |> ignore
  }
  undef()
}

///|
fn mark_offline(message : V) -> V {
  link_status(
    if truthy(last_stamp.val) {
      v("遥测中断")
    } else {
      v("等待遥测")
    },
    v(false),
  )
  |> ignore
  put(invoke(element.val, [v("feed-note")]), "hidden", v(false)) |> ignore
  put(invoke(element.val, [v("feed-note")]), "textContent", message) |> ignore
  put(invoke(element.val, [v("measured")]), "hidden", v(true)) |> ignore
  put(
    invoke(element.val, [v("measured-angle")]),
    "textContent",
    put(
      invoke(element.val, [v("measured-right-angle")]),
      "textContent",
      v("—"),
    ),
  )
  |> ignore
  undef()
}

///|
fn poll() -> V {
  promise(() => {
    {
      defer @host.checked(() => {
          invoke(global_value("setTimeout"), [
            v(poll),
            if truthy(prop(global_value("document"), "hidden")) {
              v(500)
            } else {
              v(90)
            },
          ])
        })
        |> ignore
      let attempted = wrap_async(() => {
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            v("./__e1_pose"),
            obj([
              ("cache", v("no-store")),
              ("signal", call(global_value("AbortSignal"), "timeout", [v(800)])),
            ]),
          ])
        })
        if truthy(v(!truthy(prop(response, "ok")))) {
          return @host.reject(invoke(global_value("Error"), []))
        }
        let s : V = wait(() => call(response, "json", []))
        if truthy(
            @host.checked(() => {
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          v(
                            !truthy(
                              call(global_value("Array"), "isArray", [
                                prop(s, "names"),
                              ]),
                            ),
                          ),
                          () => {
                            v(
                              !same(
                                prop(prop(s, "names"), "length"),
                                prop(joints.val, "length"),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !same(
                              prop(
                                make(global_value("Set"), [prop(s, "names")]),
                                "size",
                              ),
                              prop(joints.val, "length"),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !truthy(
                            call(
                              sequence([prop(s, "q"), prop(s, "baseline")]),
                              "every",
                              [
                                v((v_value : V) => {
                                  invoke(valid_vector.val, [
                                    v_value,
                                    prop(joints.val, "length"),
                                  ])
                                }),
                              ],
                            ),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !truthy(
                          call(
                            sequence([prop(s, "ori"), prop(s, "baseline_ori")]),
                            "every",
                            [
                              v((v_value : V) => {
                                then_value(
                                  invoke(valid_vector.val, [v_value, v(4)]),
                                  () => {
                                    v(
                                      number(
                                        call(
                                          global_value("Math"),
                                          "hypot",
                                          spread([
                                            v(
                                              call(
                                                global_value("Array"),
                                                "from",
                                                [v_value],
                                              ),
                                            ),
                                          ]).cast(),
                                        ),
                                      ) >
                                      0.5,
                                    )
                                  },
                                )
                              }),
                            ],
                          ),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(!same(v(type_name(prop(s, "source_ns"))), v("string")))
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(
                        make(global_value("RegExp"), [v("^\\d+$"), v("")]),
                        "test",
                        [prop(s, "source_ns")],
                      ),
                    ),
                  )
                },
              )
            }),
          ) {
          return @host.reject(invoke(global_value("Error"), []))
        }
        let slots : V = @host.checked(() => {
          call(joints.val, "map", [
            v((name : V) => call(prop(s, "names"), "indexOf", [name])),
          ])
        })
        if truthy(@host.checked(() => call(slots, "includes", [v(-1.0)]))) {
          return @host.reject(invoke(global_value("Error"), []))
        }
        if truthy(v(!same(prop(s, "source_ns"), last_stamp.val))) {
          @host.checked(() => {
            last_stamp.val = prop(s, "source_ns")
            last_stamp.val
          })
          |> ignore
          @host.checked(() => {
            last_new.val = call(global_value("performance"), "now", [])
            last_new.val
          })
          |> ignore
          @host.checked(() => {
            base.val = call(slots, "map", [
              v((i : V) => lookup(prop(s, "baseline"), i)),
            ])
            base.val
          })
          |> ignore
          @host.checked(() => {
            base_ori.val = prop(s, "baseline_ori")
            base_ori.val
          })
          |> ignore
          let q : V = @host.checked(() => {
            call(slots, "map", [v((i : V) => lookup(prop(s, "q"), i))])
          })
          @host.checked(() => {
            put(invoke(element.val, [v("measured")]), "hidden", v(false))
          })
          |> ignore
          @host.checked(() => {
            put(invoke(element.val, [v("feed-note")]), "hidden", v(true))
          })
          |> ignore
          @host.checked(() => {
            call(measured.val, "pose", [
              sequence(
                spread([
                  sequence([v(0)]),
                  sequence([v(0)]),
                  sequence([v(0.85)]),
                  v(call(global_value("Array"), "from", [prop(s, "ori")])),
                  v(call(global_value("Array"), "from", [q])),
                ]).cast(),
              ),
            ])
          })
          |> ignore
          @host.checked(() => call(measured.val, "render", [])) |> ignore
          @host.checked(() => {
            put(
              invoke(element.val, [v("measured-angle")]),
              "textContent",
              v(
                string(
                  call(invoke(degrees.val, [lookup(q, elbow.val)]), "toFixed", [
                    v(2),
                  ]),
                ) +
                "°",
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(element.val, [v("measured-right-angle")]),
              "textContent",
              v(
                string(
                  call(
                    invoke(degrees.val, [lookup(q, right_elbow.val)]),
                    "toFixed",
                    [v(2)],
                  ),
                ) +
                "°",
              ),
            )
          })
          |> ignore
          @host.checked(() => link_status(v("实时 · 只读"), v(true)))
          |> ignore
          @host.checked(() => reflect(step.val)) |> ignore
        }
        if truthy(
            @host.checked(() => {
              v(
                number(call(global_value("performance"), "now", [])) -
                number(last_new.val) >
                1200.0,
              )
            }),
          ) {
          return @host.reject(invoke(global_value("Error"), []))
        }
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          ignore(thrown)
          @host.checked(() => {
            mark_offline(
              if truthy(last_stamp.val) {
                v("实时数据已中断")
              } else {
                v("等待只读遥测连接")
              },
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
    let assets : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "loadAssets"), [])
    })
    @host.checked(() => {
      joints.val = prop(prop(prop(assets, "manifest"), "robot"), "joints")
      joints.val
    })
    |> ignore
    @host.checked(() => {
      elbow.val = call(joints.val, "indexOf", [
        prop(prop(prop(api_bindings, "dependency_0"), "default"), "joint"),
      ])
      elbow.val
    })
    |> ignore
    @host.checked(() => {
      right_elbow.val = call(joints.val, "indexOf", [
        v("r_arm_elbow_pitch_joint"),
      ])
      right_elbow.val
    })
    |> ignore
    if truthy(
        fallback(v(number(elbow.val) < 0.0), () => {
          v(number(right_elbow.val) < 0.0)
        }),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [v("模型缺少肘关节")]),
      )
    }
    @host.checked(() => {
      base.val = prop(prop(prop(assets, "manifest"), "robot"), "default_q")
      base.val
    })
    |> ignore
    let joint_labels : V = obj([
      ("hip_yaw", v("髋旋转")),
      ("hip_roll", v("髋侧摆")),
      ("hip_pitch", v("髋屈伸")),
      ("knee", v("膝")),
      ("ankle_pitch", v("踝俯仰")),
      ("ankle_roll", v("踝侧摆")),
      ("shoulder_pitch", v("肩俯仰")),
      ("shoulder_roll", v("肩侧摆")),
      ("shoulder_yaw", v("肩旋转")),
      ("elbow_pitch", v("肘屈伸")),
      ("elbow_yaw", v("肘旋转")),
      ("waist_yaw", v("腰旋转")),
    ])
    @host.checked(() => {
      call(joints.val, "forEach", [
        v((joint : V, i : V) => {
          let option : V = call(global_value("document"), "createElement", [
            v("option"),
          ])
          put(option, "value", i) |> ignore
          let key : V = call(
            call(joint, "replace", [
              make(global_value("RegExp"), [v("_joint$"), v("")]),
              v(""),
            ]),
            "replace",
            [
              make(global_value("RegExp"), [v("^[lr]_(leg|arm)_"), v("")]),
              v(""),
            ],
          )
          put(
            option,
            "textContent",
            combine(
              if truthy(call(joint, "startsWith", [v("l_")])) {
                v("左 · ")
              } else if truthy(call(joint, "startsWith", [v("r_")])) {
                v("右 · ")
              } else {
                v("")
              },
              coalesce(lookup(joint_labels, key), () => key),
            ),
          )
          |> ignore
          call(invoke(element.val, [v("trace-joint")]), "append", [option])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(element.val, [v("trace-joint")]),
        "value",
        call(joints.val, "indexOf", [v("l_leg_ankle_roll_joint")]),
      )
    })
    |> ignore
    @host.checked(() => {
      measured.val = make(
        prop(prop(api_bindings, "dependency_2"), "E1Viewer"),
        [invoke(element.val, [v("measured")]), assets],
      )
      measured.val
    })
    |> ignore
    @host.checked(() => {
      planned.val = make(prop(prop(api_bindings, "dependency_2"), "E1Viewer"), [
        invoke(element.val, [v("planned")]),
        assets,
      ])
      planned.val
    })
    |> ignore
    for viewer in entries(sequence([planned.val, measured.val])) {
      @host.checked(() => {
        call(prop(prop(viewer, "camera"), "position"), "set", [
          v(1.9),
          v(2.8),
          v(1.16),
        ])
      })
      |> ignore
      @host.checked(() => call(prop(viewer, "controls"), "update", []))
      |> ignore
    }
    let mut syncing : V = v(false)
    for
      element_15183 in entries(
        sequence([
          sequence([measured.val, planned.val]),
          sequence([planned.val, measured.val]),
        ]),
      ) {
      let group_15183 : V = element_15183
      let a : V = opt(group_15183, "0")
      let b : V = opt(group_15183, "1")
      @host.checked(() => {
        call(prop(a, "controls"), "addEventListener", [
          v("change"),
          v(() => {
            if truthy(syncing) {
              return undef()
            }
            ({
              syncing = v(true)
              syncing
            })
            |> ignore
            {
              defer ({
                  syncing = v(false)
                  syncing
                })
                |> ignore
              let attempted = wrap_exception(() => {
                call(prop(prop(b, "camera"), "position"), "copy", [
                  prop(prop(a, "camera"), "position"),
                ])
                |> ignore
                call(prop(prop(b, "controls"), "target"), "copy", [
                  prop(prop(a, "controls"), "target"),
                ])
                |> ignore
                call(prop(b, "controls"), "update", []) |> ignore
                call(b, "render", []) |> ignore
                fallthrough
              })
              match attempted {
                Ok(value) => if !same(value, fallthrough) { return value }
                Err(thrown) => return throw_value(thrown)
              }
            }
            undef()
          }),
        ])
      })
      |> ignore
    }
    @host.checked(() => reflect(step.val)) |> ignore
    @host.checked(() => poll()) |> ignore
    @host.checked(() => load_gesture()) |> ignore
    @host.checked(() => load_policy()) |> ignore
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("./__e1_shadow"),
          obj([
            ("cache", v("no-store")),
            ("signal", call(global_value("AbortSignal"), "timeout", [v(2500)])),
          ]),
        ])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return undef()
      }
      let tape : V = wait(() => call(response, "json", []))
      if truthy(
          @host.checked(() => {
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            fallback(
                              v(
                                !same(
                                  opt(prop(tape, "reference"), "joint"),
                                  prop(
                                    prop(
                                      prop(api_bindings, "dependency_0"),
                                      "default",
                                    ),
                                    "joint",
                                  ),
                                ),
                              ),
                              () => {
                                v(
                                  !same(
                                    prop(prop(tape, "reference"), "step_ms"),
                                    prop(
                                      prop(
                                        prop(api_bindings, "dependency_0"),
                                        "default",
                                      ),
                                      "step_ms",
                                    ),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !truthy(
                                  invoke(valid_vector.val, [
                                    prop(
                                      prop(tape, "reference"),
                                      "offset_degrees",
                                    ),
                                    prop(old_offsets.val, "length"),
                                  ]),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !truthy(
                                call(old_offsets.val, "every", [
                                  v((v_value : V, i : V) => {
                                    v(
                                      same(
                                        v_value,
                                        lookup(
                                          prop(
                                            prop(tape, "reference"),
                                            "offset_degrees",
                                          ),
                                          i,
                                        ),
                                      ),
                                    )
                                  }),
                                ]),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !truthy(
                              call(global_value("Array"), "isArray", [
                                prop(tape, "names"),
                              ]),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(
                            prop(prop(tape, "names"), "length"),
                            prop(joints.val, "length"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !truthy(
                          call(joints.val, "every", [
                            v((n : V, i : V) => {
                              v(same(lookup(prop(tape, "names"), i), n))
                            }),
                          ]),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !truthy(
                        invoke(valid_vector.val, [
                          prop(tape, "baseline"),
                          prop(joints.val, "length"),
                        ]),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      invoke(valid_vector.val, [
                        prop(tape, "baseline_ori"),
                        v(4),
                      ]),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !truthy(
                    call(
                      sequence([prop(tape, "nominal"), prop(tape, "measured")]),
                      "every",
                      [
                        v((rows : V) => {
                          then_value(
                            then_value(
                              call(global_value("Array"), "isArray", [rows]),
                              () => {
                                v(
                                  same(
                                    prop(rows, "length"),
                                    prop(old_offsets.val, "length"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              call(rows, "every", [
                                v((row : V) => {
                                  invoke(valid_vector.val, [
                                    row,
                                    prop(joints.val, "length"),
                                  ])
                                }),
                              ])
                            },
                          )
                        }),
                      ],
                    ),
                  ),
                )
              },
            )
          }),
        ) {
        return undef()
      }
      @host.checked(() => {
        shadow.val = tape
        shadow.val
      })
      |> ignore
      @host.checked(() => {
        put(
          call(invoke(element.val, [v("pose-source")]), "querySelector", [
            v("[value=\"shadow\"]"),
          ]),
          "disabled",
          v(false),
        )
      })
      |> ignore
      @host.checked(() => reflect(step.val)) |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => ignore(thrown)
    }
    undef()
  })
}

///|
fn load_gesture() -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("./__e1_replay"),
          obj([
            ("cache", v("no-store")),
            ("signal", call(global_value("AbortSignal"), "timeout", [v(5000)])),
          ]),
        ])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(invoke(global_value("Error"), []))
      }
      ({
        gesture.val = invoke(
          prop(prop(api_bindings, "dependency_3"), "parseGestureReplay"),
          [wait(() => call(response, "json", [])), joints.val],
        )
        gesture.val
      })
      |> ignore
      for
        option in entries(
          call(invoke(element.val, [v("pose-source")]), "querySelectorAll", [
            v("[value^=\"typing-\"]"),
          ]),
        ) {
        @host.checked(() => put(option, "disabled", v(false))) |> ignore
      }
      @host.checked(() => {
        put(
          call(invoke(element.val, [v("pose-source")]), "querySelector", [
            v("[value=\"elbow-transfer\"]"),
          ]),
          "disabled",
          v(false),
        )
      })
      |> ignore
      if truthy(
          @host.checked(() => {
            v(
              same(
                call(
                  make(global_value("URLSearchParams"), [
                    prop(global_value("location"), "search"),
                  ]),
                  "get",
                  [v("gesture")],
                ),
                v("policy"),
              ),
            )
          }),
        ) {
        return undef()
      }
      @host.checked(() => {
        put(
          invoke(element.val, [v("pose-source")]),
          "value",
          if truthy(
              v(
                same(
                  call(
                    make(global_value("URLSearchParams"), [
                      prop(global_value("location"), "search"),
                    ]),
                    "get",
                    [v("gesture")],
                  ),
                  v("elbows"),
                ),
              ),
            ) {
            v("elbow-transfer")
          } else {
            v("typing-reference")
          },
        )
      })
      |> ignore
      @host.checked(() => {
        put(invoke(element.val, [v("replay-note")]), "hidden", v(false))
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(element.val, [v("replay-note")]),
          "textContent",
          v(
            "站立打字：参考中的最大腿部关节变化约 2.10°。记录的 Actor 左踝目标约 20–37°，因此这段动作未在实机执行。左侧为当前实时遥测。",
          ),
        )
      })
      |> ignore
      @host.checked(() => pause()) |> ignore
      @host.checked(() => reflect(v(0))) |> ignore
      let play : V = @host.checked(() => {
        v(
          same(
            call(
              make(global_value("URLSearchParams"), [
                prop(global_value("location"), "search"),
              ]),
              "get",
              [v("play")],
            ),
            v("1"),
          ),
        )
      })
      if truthy(
          @host.checked(() => {
            then_value(play, () => {
              v(
                !truthy(
                  prop(
                    invoke(global_value("matchMedia"), [
                      v("(prefers-reduced-motion: reduce)"),
                    ]),
                    "matches",
                  ),
                ),
              )
            })
          }),
        ) {
        @host.checked(() => call(invoke(element.val, [v("play")]), "click", []))
        |> ignore
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        ignore(thrown)
        @host.checked(() => {
          put(invoke(element.val, [v("replay-note")]), "hidden", v(false))
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(element.val, [v("replay-note")]),
            "textContent",
            v(
              "站立打字记录暂不可用；其他参考预览仍可使用。",
            ),
          )
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
fn load_policy() -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("./__e1_policy"),
          obj([
            ("cache", v("no-store")),
            ("signal", call(global_value("AbortSignal"), "timeout", [v(5000)])),
          ]),
        ])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return undef()
      }
      ({
        policy.val = invoke(
          prop(prop(api_bindings, "dependency_5"), "parsePolicyReplay"),
          [wait(() => call(response, "json", [])), joints.val],
        )
        policy.val
      })
      |> ignore
      for
        option in entries(
          call(invoke(element.val, [v("pose-source")]), "querySelectorAll", [
            v("[value^=\"policy-\"]"),
          ]),
        ) {
        @host.checked(() => put(option, "disabled", v(false))) |> ignore
      }
      if truthy(
          @host.checked(() => {
            v(
              same(
                call(
                  make(global_value("URLSearchParams"), [
                    prop(global_value("location"), "search"),
                  ]),
                  "get",
                  [v("gesture")],
                ),
                v("policy"),
              ),
            )
          }),
        ) {
        @host.checked(() => {
          put(
            invoke(element.val, [v("pose-source")]),
            "value",
            v("policy-applied"),
          )
        })
        |> ignore
        @host.checked(() => pause()) |> ignore
        @host.checked(() => {
          put(invoke(element.val, [v("trace-joint")]), "value", elbow.val)
        })
        |> ignore
        @host.checked(() => reflect(v(0))) |> ignore
        if truthy(
            @host.checked(() => {
              then_value(
                v(
                  same(
                    call(
                      make(global_value("URLSearchParams"), [
                        prop(global_value("location"), "search"),
                      ]),
                      "get",
                      [v("play")],
                    ),
                    v("1"),
                  ),
                ),
                () => {
                  v(
                    !truthy(
                      prop(
                        invoke(global_value("matchMedia"), [
                          v("(prefers-reduced-motion: reduce)"),
                        ]),
                        "matches",
                      ),
                    ),
                  )
                },
              )
            }),
          ) {
          @host.checked(() => {
            call(invoke(element.val, [v("play")]), "click", [])
          })
          |> ignore
        }
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => ignore(thrown)
    }
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  element.val = v((id : V) => {
    call(global_value("document"), "getElementById", [id])
  })
  old_offsets.val = prop(
    prop(prop(api_bindings, "dependency_0"), "default"),
    "offset_degrees",
  )
  old_peak.val = call(old_offsets.val, "indexOf", [
    call(
      global_value("Math"),
      "min",
      spread([v(call(global_value("Array"), "from", [old_offsets.val]))]).cast(),
    ),
  ])
  seconds.val = v((frame : V) => {
    v(
      number(
        if truthy(invoke(is_recorded.val, [])) {
          prop(
            lookup(prop(invoke(recorded_tape.val, []), "frames"), frame),
            "at_ms",
          )
        } else {
          v(
            number(frame) *
            number(
              prop(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "step_ms",
              ),
            ),
          )
        },
      ) /
      1000.0,
    )
  })
  degrees.val = v((radians : V) => {
    v(number(radians) * 180.0 / number(prop(global_value("Math"), "PI")))
  })
  radians.val = v((angle : V) => {
    v(number(angle) * number(prop(global_value("Math"), "PI")) / 180.0)
  })
  valid_vector.val = v((values : V, size : V) => {
    then_value(
      then_value(call(global_value("Array"), "isArray", [values]), () => {
        v(same(prop(values, "length"), size))
      }),
      () => call(values, "every", [prop(global_value("Number"), "isFinite")]),
    )
  })
  trace.val = invoke(element.val, [v("trace")])
  slider.val = invoke(element.val, [v("scrub")])
  is_transfer.val = v(() => {
    then_value(v(!truthy(v(!truthy(gesture.val)))), () => {
      v(
        same(
          prop(invoke(element.val, [v("pose-source")]), "value"),
          v("elbow-transfer"),
        ),
      )
    })
  })
  is_raised.val = v(() => {
    fallback(
      v(
        same(
          prop(invoke(element.val, [v("pose-source")]), "value"),
          v("raised"),
        ),
      ),
      () => invoke(is_transfer.val, []),
    )
  })
  is_gesture.val = v(() => {
    then_value(v(!truthy(v(!truthy(gesture.val)))), () => {
      call(
        prop(invoke(element.val, [v("pose-source")]), "value"),
        "startsWith",
        [v("typing-")],
      )
    })
  })
  is_policy.val = v(() => {
    then_value(v(!truthy(v(!truthy(policy.val)))), () => {
      call(
        prop(invoke(element.val, [v("pose-source")]), "value"),
        "startsWith",
        [v("policy-")],
      )
    })
  })
  is_recorded.val = v(() => {
    fallback(invoke(is_gesture.val, []), () => invoke(is_policy.val, []))
  })
  recorded_tape.val = v(() => {
    if truthy(invoke(is_policy.val, [])) {
      policy.val
    } else {
      gesture.val
    }
  })
  last_frame.val = v(() => {
    if truthy(invoke(is_recorded.val, [])) {
      v(scalar(prop(invoke(recorded_tape.val, []), "frames"), "length") - 1.0)
    } else if truthy(invoke(is_transfer.val, [])) {
      prop(prop(api_bindings, "dependency_4"), "TRANSFER_LAST")
    } else if truthy(invoke(is_raised.val, [])) {
      prop(prop(api_bindings, "dependency_1"), "RAISED_LAST")
    } else {
      v(scalar(old_offsets.val, "length") - 1.0)
    }
  })
  step.val = v(0)
  started.val = absent
  base_ori.val = sequence([v(0), v(0), v(0), v(1)])
  last_stamp.val = v("")
  last_new.val = v(-number(global_value("Infinity")))
  curve_key.val = v("")
  curves.val = sequence([sequence([]), sequence([])])
  put(
    invoke(element.val, [v("play")]),
    "onclick",
    v(() => {
      if truthy(v(!same(started.val, absent))) {
        return pause()
      }
      if truthy(v(same(step.val, invoke(last_frame.val, [])))) {
        reflect(v(0)) |> ignore
      }
      ({
        started.val = v(
          number(call(global_value("performance"), "now", [])) -
          number(invoke(seconds.val, [step.val])) * 1000.0,
        )
        started.val
      })
      |> ignore
      put(invoke(element.val, [v("play")]), "textContent", v("暂停"))
      |> ignore
      put(
        invoke(element.val, [v("viewport-play")]),
        "textContent",
        if truthy(invoke(is_transfer.val, [])) {
          v("暂停预览")
        } else {
          v("暂停回放")
        },
      )
      |> ignore
      invoke(global_value("requestAnimationFrame"), [v(animate)]) |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    invoke(element.val, [v("viewport-play")]),
    "onclick",
    v(() => call(invoke(element.val, [v("play")]), "click", [])),
  )
  |> ignore
  put(
    slider.val,
    "oninput",
    v(() => {
      pause() |> ignore
      reflect(invoke(global_value("Number"), [prop(slider.val, "value")]))
      |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    invoke(element.val, [v("peak")]),
    "onclick",
    v(() => {
      pause() |> ignore
      if truthy(invoke(is_recorded.val, [])) {
        update_curves() |> ignore
        let differences : V = call(lookup(curves.val, v(0)), "map", [
          v((v_value : V, i : V) => {
            call(global_value("Math"), "abs", [
              v(number(v_value) - number(lookup(lookup(curves.val, v(1)), i))),
            ])
          }),
        ])
        return reflect(
          call(differences, "indexOf", [
            call(
              global_value("Math"),
              "max",
              spread([v(call(global_value("Array"), "from", [differences]))]).cast(),
            ),
          ]),
        )
      }
      reflect(
        if truthy(invoke(is_raised.val, [])) {
          v(3000)
        } else {
          old_peak.val
        },
      )
      |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    invoke(element.val, [v("left-drop")]),
    "onclick",
    v(() => {
      pause() |> ignore
      reflect(v(3500)) |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    invoke(element.val, [v("right-drop")]),
    "onclick",
    v(() => {
      pause() |> ignore
      reflect(v(4300)) |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    invoke(element.val, [v("pose-source")]),
    "onchange",
    v(() => {
      pause() |> ignore
      reflect(v(0)) |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    invoke(element.val, [v("trace-joint")]),
    "onchange",
    v(() => reflect(step.val)),
  )
  |> ignore
  call(global_value("document"), "addEventListener", [
    v("visibilitychange"),
    v(() => {
      if truthy(prop(global_value("document"), "hidden")) {
        pause() |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(make(global_value("ResizeObserver"), [v(draw_trace)]), "observe", [
    trace.val,
  ])
  |> ignore
  reflect(v(0)) |> ignore
  call(start(), "catch", [
    v((error_value : V) => {
      put(invoke(element.val, [v("model-error")]), "hidden", v(false)) |> ignore
      put(
        invoke(element.val, [v("model-error")]),
        "textContent",
        combine(v("三维模型载入失败。"), prop(error_value, "message")),
      )
      |> ignore
      mark_offline(v("三维镜像暂不可用")) |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
