///|
using @host {
  type V,
  v,
  global_value,
  undef,
  call,
  invoke,
  truthy,
  number,
  same,
  combine,
  obj,
  sequence,
  fallback,
  then_value,
  throw_value,
}

///|
let k_transfer_last : Ref[V] = Ref(undef())

///|
fn elbow_transfer_pair(
  frame : V,
  left_start : V,
  right_start : V,
  left_target : V,
  right_target : V,
) -> V {
  if truthy(
      fallback(
        fallback(
          v(!truthy(call(global_value("Number"), "isInteger", [frame]))),
          () => v(number(frame) < 0.0),
        ),
        () => v(number(frame) > number(k_transfer_last.val)),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("无效肘部过渡帧")]),
    )
  }
  if truthy(
      fallback(v(same(frame, v(0))), () => v(same(frame, k_transfer_last.val))),
    ) {
    return sequence([left_start, right_start])
  }
  if truthy(
      then_value(v(number(frame) >= 3000.0), () => v(number(frame) <= 3100.0)),
    ) {
    return sequence([left_target, right_target])
  }
  let u : V = if truthy(v(number(frame) < 3000.0)) {
    v(number(frame) / 3000.0)
  } else {
    v((number(frame) - 3100.0) / 3000.0)
  }
  let eased : V = v(
    number(u) *
    number(u) *
    number(u) *
    number(
      combine(
        v(10),
        v(number(u) * number(combine(v(-15.0), v(6.0 * number(u))))),
      ),
    ),
  )
  let weight : V = if truthy(v(number(frame) < 3000.0)) {
    eased
  } else {
    v(1.0 - number(eased))
  }
  return sequence([
    combine(
      left_start,
      v((number(left_target) - number(left_start)) * number(weight)),
    ),
    combine(
      right_start,
      v((number(right_target) - number(right_start)) * number(weight)),
    ),
  ])
}

///|
fn elbow_transfer_phase(frame : V) -> V {
  return if truthy(v(number(frame) < 3000.0)) {
    v("60 秒平滑进入双肘姿态")
  } else if truthy(v(number(frame) <= 3100.0)) {
    v("双肘保持 2 秒")
  } else {
    v("60 秒平滑返回起始姿态")
  }
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  k_transfer_last.val = v(6100)
  obj([
    ("TRANSFER_LAST", k_transfer_last.val),
    ("elbowTransferPair", v(elbow_transfer_pair)),
    ("elbowTransferPhase", v(elbow_transfer_phase)),
  ])
}
