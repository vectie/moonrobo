///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  sequence,
}

///|
let k_raised_last : Ref[V] = Ref(undef())

///|
fn raised_pair(frame : V, left_start : V, right_start : V) -> V {
  let f : V = call(global_value("Math"), "max", [
    v(0),
    call(global_value("Math"), "min", [k_raised_last.val, frame]),
  ])
  if truthy(v(same(f, k_raised_last.val))) {
    return sequence([left_start, right_start])
  }
  if truthy(v(number(f) <= 3000.0)) {
    let blend : V = v(
      (
        1.0 -
        number(
          call(global_value("Math"), "cos", [
            v(number(prop(global_value("Math"), "PI")) * number(f) / 3000.0),
          ]),
        )
      ) /
      2.0,
    )
    return sequence([
      combine(left_start, v((-90.0 - number(left_start)) * number(blend))),
      combine(right_start, v((-90.0 - number(right_start)) * number(blend))),
    ])
  }
  if truthy(v(number(f) < 3100.0)) {
    return sequence([v(-90.0), v(-90.0)])
  }
  if truthy(v(number(f) < 6300.0)) {
    let stroke : V = call(global_value("Math"), "floor", [
      v((number(f) - 3100.0) / 800.0),
    ])
    let drop : V = v(
      15.0 *
      (
        1.0 -
        number(
          call(global_value("Math"), "cos", [
            v(
              2.0 *
              number(prop(global_value("Math"), "PI")) *
              (number(f) - 3100.0).mod(800.0) /
              800.0,
            ),
          ]),
        )
      ),
    )
    return if truthy(v(same(v(number(stroke).mod(2.0)), v(0)))) {
      sequence([combine(v(-90.0), drop), v(-90.0)])
    } else {
      sequence([v(-90.0), combine(v(-90.0), drop)])
    }
  }
  let blend : V = v(
    (
      1.0 -
      number(
        call(global_value("Math"), "cos", [
          v(
            number(prop(global_value("Math"), "PI")) *
            (number(f) - 6300.0) /
            2250.0,
          ),
        ]),
      )
    ) /
    2.0,
  )
  return sequence([
    combine(v(-90.0), v(number(combine(left_start, v(90))) * number(blend))),
    combine(v(-90.0), v(number(combine(right_start, v(90))) * number(blend))),
  ])
}

///|
fn raised_phase(frame : V) -> V {
  if truthy(v(number(frame) < 3000.0)) {
    return v("双肘抬至 90°")
  }
  if truthy(v(number(frame) < 3100.0)) {
    return v("双肘保持 90°")
  }
  if truthy(v(number(frame) < 6300.0)) {
    let stroke : V = call(global_value("Math"), "floor", [
      v((number(frame) - 3100.0) / 800.0),
    ])
    let side : V = if truthy(v(same(v(number(stroke).mod(2.0)), v(0)))) {
      v("左肘")
    } else {
      v("右肘")
    }
    return v(
      string(side) +
      string(
        if truthy(v((number(frame) - 3100.0).mod(800.0) < 400.0)) {
          v("下落至 60°")
        } else {
          v("抬回 90°")
        },
      ) +
      " · 第 " +
      string(combine(stroke, v(1))) +
      "/4 次",
    )
  }
  return if truthy(v(number(frame) < number(k_raised_last.val))) {
    v("双肘缓慢回到起始姿态")
  } else {
    v("预览结束")
  }
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  k_raised_last.val = v(8550)
  obj([
    ("RAISED_LAST", k_raised_last.val),
    ("raisedPair", v(raised_pair)),
    ("raisedPhase", v(raised_phase)),
  ])
}
