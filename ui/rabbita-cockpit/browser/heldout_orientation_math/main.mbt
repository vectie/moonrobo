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
  put,
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  sequence,
  entries,
  spread,
  fallback,
  default_value,
  scalar,
  throw_value,
  absent,
}

///|
let body_names : Ref[V] = Ref(undef())

///|
let frame_width : Ref[V] = Ref(undef())

///|
let rad_to_deg : Ref[V] = Ref(undef())

///|
let control_hz : Ref[V] = Ref(undef())

///|
fn product(arg_0 : V, arg_1 : V) -> V {
  let group_372 : V = arg_0
  let w : V = opt(group_372, "0")
  let x : V = opt(group_372, "1")
  let y : V = opt(group_372, "2")
  let z : V = opt(group_372, "3")
  let group_382 : V = arg_1
  let a : V = opt(group_382, "0")
  let b : V = opt(group_382, "1")
  let c : V = opt(group_382, "2")
  let d : V = opt(group_382, "3")
  return sequence([
    v(
      number(w) * number(a) -
      number(x) * number(b) -
      number(y) * number(c) -
      number(z) * number(d),
    ),
    v(
      number(
        combine(
          combine(v(number(w) * number(b)), v(number(x) * number(a))),
          v(number(y) * number(d)),
        ),
      ) -
      number(z) * number(c),
    ),
    combine(
      combine(
        v(number(w) * number(c) - number(x) * number(d)),
        v(number(y) * number(a)),
      ),
      v(number(z) * number(b)),
    ),
    combine(
      v(
        number(combine(v(number(w) * number(d)), v(number(x) * number(c)))) -
        number(y) * number(b),
      ),
      v(number(z) * number(a)),
    ),
  ])
}

///|
fn yaw_correction(ref_value : V, actual : V) -> V {
  let group_516 : V = ref_value
  let a : V = opt(group_516, "0")
  let b : V = opt(group_516, "1")
  let c : V = opt(group_516, "2")
  let d : V = opt(group_516, "3")
  let group_539 : V = product(
    actual,
    sequence([a, v(-number(b)), v(-number(c)), v(-number(d))]),
  )
  let w : V = opt(group_539, "0")
  let x : V = opt(group_539, "1")
  let y : V = opt(group_539, "2")
  let z : V = opt(group_539, "3")
  let mut xx : V = v(
    1.0 -
    2.0 * number(combine(v(number(y) * number(y)), v(number(z) * number(z)))),
  )
  let mut yx : V = v(
    2.0 * number(combine(v(number(x) * number(y)), v(number(w) * number(z)))),
  )
  if truthy(
      v(
        number(combine(v(number(xx) * number(xx)), v(number(yx) * number(yx)))) <
        1.0e-12,
      ),
    ) {
    ({
      xx = v(
        1.0 -
        2.0 *
        number(combine(v(number(x) * number(x)), v(number(z) * number(z)))),
      )
      xx
    })
    |> ignore
    ({
      yx = v(-2.0 * (number(x) * number(y) - number(w) * number(z)))
      yx
    })
    |> ignore
  }
  let half : V = v(0.5 * number(call(global_value("Math"), "atan2", [yx, xx])))
  return sequence([
    call(global_value("Math"), "cos", [half]),
    v(0),
    v(0),
    call(global_value("Math"), "sin", [half]),
  ])
}

///|
fn angle_pair(ref_value : V, actual : V) -> V {
  let group_803 : V = ref_value
  let a : V = opt(group_803, "0")
  let b : V = opt(group_803, "1")
  let c : V = opt(group_803, "2")
  let d : V = opt(group_803, "3")
  let group_826 : V = product(
    actual,
    sequence([a, v(-number(b)), v(-number(c)), v(-number(d))]),
  )
  let w : V = opt(group_826, "0")
  let x : V = opt(group_826, "1")
  let y : V = opt(group_826, "2")
  let z : V = opt(group_826, "3")
  return v(
    2.0 *
    number(
      call(global_value("Math"), "atan2", [
        call(global_value("Math"), "hypot", [x, y, z]),
        call(global_value("Math"), "abs", [w]),
      ]),
    ),
  )
}

///|
fn errors(ref_value : V, actual : V) -> V {
  let yaw : V = yaw_correction(lookup(ref_value, v(0)), lookup(actual, v(0)))
  return call(ref_value, "map", [
    v((q : V, i : V) => angle_pair(product(yaw, q), lookup(actual, i))),
  ])
}

///|
fn orientations(data : V, frame : V) -> V {
  let offset : V = v(number(frame) * number(frame_width.val))
  return call(global_value("Array"), "from", [
    obj([("length", v(4))]),
    v((__value : V, k : V) => {
      call(global_value("Array"), "from", [
        obj([("length", v(14))]),
        v((__value : V, b : V) => {
          let p : V = combine(
            offset,
            v(number(combine(v(number(k) * 14.0), b)) * 4.0),
          )
          let q : V = call(data, "subarray", [p, combine(p, v(4))])
          let norm : V = call(
            global_value("Math"),
            "hypot",
            spread([v(call(global_value("Array"), "from", [q]))]).cast(),
          )
          if truthy(
              fallback(
                v(!truthy(call(global_value("Number"), "isFinite", [norm]))),
                () => {
                  v(
                    number(
                      call(global_value("Math"), "abs", [v(number(norm) - 1.0)]),
                    ) >
                    0.00001,
                  )
                },
              ),
            ) {
            return throw_value(
              invoke(global_value("Error"), [
                v("Invalid orientation quaternion"),
              ]),
            )
          }
          return call(global_value("Array"), "from", [
            q,
            v((x : V) => v(number(x) / number(norm))),
          ])
        }),
      ])
    }),
  ])
}

///|
fn frame_errors(data : V, frame : V) -> V {
  let group_1492 : V = orientations(data, frame)
  let s : V = opt(group_1492, "0")
  let r : V = opt(group_1492, "1")
  let a : V = opt(group_1492, "2")
  let g : V = opt(group_1492, "3")
  return sequence([errors(s, r), errors(r, a), errors(s, a), errors(s, g)])
}

///|
fn body_reward(angles : V) -> V {
  return v(
    0.02 *
    number(
      call(global_value("Math"), "exp", [
        v(
          -number(
            call(angles, "reduce", [
              v((s : V, x : V) => combine(s, v(number(x) * number(x)))),
              v(0),
            ]),
          ) /
          (14.0 * number(call(global_value("Math"), "pow", [v(0.4), v(2)]))),
        ),
      ]),
    ),
  )
}

///|
fn gap_shares(g : V, e : V, rg : V, re : V) -> V {
  let delta : V = call(e, "map", [
    v((x : V, i : V) => {
      v(number(x) * number(x) - number(lookup(g, i)) * number(lookup(g, i)))
    }),
  ])
  let sum : V = call(delta, "reduce", [v((x : V, y : V) => combine(x, y)), v(0)])
  let multiplier : V = if truthy(
      v(number(call(global_value("Math"), "abs", [sum])) < 1.0e-12),
    ) {
    v(
      number(rg) /
      (14.0 * number(call(global_value("Math"), "pow", [v(0.4), v(2)]))),
    )
  } else {
    v((number(rg) - number(re)) / number(sum))
  }
  return call(delta, "map", [
    v((v_value : V) => v(number(v_value) * number(multiplier))),
  ])
}

///|
fn first_persistent(series : V, limit : V, arg_2 : V) -> V {
  let frames : V = default_value(arg_2, () => v(5))
  let mut count : V = v(0)
  for i = v(0)
      truthy(v(number(i) < scalar(series, "length")))
      i = v(number(i) + 1.0) {
    ({
      count = if truthy(v(number(lookup(series, i)) > number(limit))) {
        combine(count, v(1))
      } else {
        v(0)
      }
      count
    })
    |> ignore
    if truthy(v(same(count, frames))) {
      return combine(v(number(i) - number(frames)), v(1))
    }
  }
  return absent
}

///|
fn summarize_pose_stream(data : V, clip : V, metrics : V) -> V {
  let n : V = prop(clip, "steps")
  let scale : V = v(number(prop(clip, "expected_steps")) * 0.1)
  if truthy(
      fallback(
        v(
          !same(
            prop(data, "length"),
            v(number(combine(n, v(1))) * number(frame_width.val)),
          ),
        ),
        () => v(number(n) <= 0.0),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("Unexpected frame count")]),
    )
  }
  let parts : V = call(body_names.val, "map", [
    v(() => {
      obj([("squares", sequence([v(0), v(0), v(0), v(0)])), ("gap", v(0))])
    }),
  ])
  let scores : V = sequence([v(0), v(0), v(0), v(0)])
  let mut max_error : V = v(0)
  for f = v(0); truthy(v(number(f) <= number(n))); f = v(number(f) + 1.0) {
    let channels : V = frame_errors(data, f)
    if truthy(v(same(f, v(0)))) {
      continue
    }
    let reward : V = call(channels, "map", [v(body_reward)])
    for
      element_2721 in entries(
        sequence([sequence([v(1), v("e1")]), sequence([v(3), v("g1")])]),
      ) {
      let group_2721 : V = element_2721
      let k : V = opt(group_2721, "0")
      let col : V = opt(group_2721, "1")
      let recorded : V = lookup(
        lookup(metrics, col),
        combine(v((number(f) - 1.0) * 11.0), v(4)),
      )
      if truthy(
          v(!truthy(call(global_value("Number"), "isFinite", [recorded]))),
        ) {
        return throw_value(
          invoke(global_value("Error"), [
            v("Missing measured orientation reward"),
          ]),
        )
      }
      ({
        max_error = call(global_value("Math"), "max", [
          max_error,
          call(global_value("Math"), "abs", [
            v(number(lookup(reward, k)) - number(recorded)),
          ]),
        ])
        max_error
      })
      |> ignore
    }
    let shares : V = gap_shares(
      lookup(channels, v(3)),
      lookup(channels, v(1)),
      lookup(reward, v(3)),
      lookup(reward, v(1)),
    )
    for k = v(0); truthy(v(number(k) < 4.0)); k = v(number(k) + 1.0) {
      put(
        scores,
        string(k),
        combine(lookup(scores, k), v(number(lookup(reward, k)) / number(scale))),
      )
      |> ignore
      for b = v(0); truthy(v(number(b) < 14.0)); b = v(number(b) + 1.0) {
        put(
          prop(lookup(parts, b), "squares"),
          string(k),
          combine(
            lookup(prop(lookup(parts, b), "squares"), k),
            v(
              number(
                call(global_value("Math"), "pow", [
                  lookup(lookup(channels, k), b),
                  v(2),
                ]),
              ) /
              number(n),
            ),
          ),
        )
        |> ignore
      }
    }
    for b = v(0); truthy(v(number(b) < 14.0)); b = v(number(b) + 1.0) {
      put(
        lookup(parts, b),
        "gap",
        combine(
          prop(lookup(parts, b), "gap"),
          v(number(lookup(shares, b)) / number(scale)),
        ),
      )
      |> ignore
    }
  }
  if truthy(
      fallback(v(number(max_error) > 1.0e-7), () => {
        v(
          number(
            call(global_value("Math"), "abs", [
              v(
                number(
                  call(parts, "reduce", [
                    v((v_value : V, p : V) => combine(v_value, prop(p, "gap"))),
                    v(0),
                  ]),
                ) -
                (number(lookup(scores, v(3))) - number(lookup(scores, v(1)))),
              ),
            ]),
          ) >
          1.0e-10,
        )
      }),
    ) {
    return throw_value(
      invoke(global_value("Error"), [
        combine(
          v("Orientation reward reconciliation failed for "),
          prop(clip, "id"),
        ),
      ]),
    )
  }
  return obj([
    ("parts", parts),
    ("scores", scores),
    ("ceiling", v(number(n) * 0.02 / number(scale))),
    ("maxError", max_error),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  body_names.val = sequence([
    v("骨盆"),
    v("左髋"),
    v("左膝"),
    v("左踝"),
    v("右髋"),
    v("右膝"),
    v("右踝"),
    v("躯干"),
    v("左肩"),
    v("左肘"),
    v("左臂远端"),
    v("右肩"),
    v("右肘"),
    v("右臂远端"),
  ])
  frame_width.val = v(4.0 * 14.0 * 4.0)
  rad_to_deg.val = v(180.0 / number(prop(global_value("Math"), "PI")))
  control_hz.val = v(50)
  obj([
    ("bodyNames", body_names.val),
    ("frameWidth", frame_width.val),
    ("radToDeg", rad_to_deg.val),
    ("controlHz", control_hz.val),
    ("orientations", v(orientations)),
    ("frameErrors", v(frame_errors)),
    ("bodyReward", v(body_reward)),
    ("gapShares", v(gap_shares)),
    ("firstPersistent", v(first_persistent)),
    ("summarizePoseStream", v(summarize_pose_stream)),
  ])
}
