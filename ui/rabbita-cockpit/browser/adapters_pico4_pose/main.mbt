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
  sequence,
  spread,
  fallback,
  then_value,
  type_name,
  absent,
}

///|
let degrees : Ref[V] = Ref(undef())

///|
let clamp : Ref[V] = Ref(undef())

///|
let angle_limit : Ref[V] = Ref(undef())

///|
let ticks_per_degree : Ref[V] = Ref(undef())

///|
fn normalize(arg_0 : V) -> V {
  let group_193 : V = arg_0
  let x : V = prop(group_193, "x")
  let y : V = prop(group_193, "y")
  let z : V = prop(group_193, "z")
  let w : V = prop(group_193, "w")
  let length : V = call(global_value("Math"), "hypot", [x, y, z, w])
  return if truthy(
      then_value(call(global_value("Number"), "isFinite", [length]), () => {
        v(number(length) > 0.0)
      }),
    ) {
    sequence([
      v(number(x) / number(length)),
      v(number(y) / number(length)),
      v(number(z) / number(length)),
      v(number(w) / number(length)),
    ])
  } else {
    absent
  }
}

///|
fn head_target(neutral : V, current : V) -> V {
  let group_422 : V = neutral
  let a : V = opt(group_422, "0")
  let b : V = opt(group_422, "1")
  let c : V = opt(group_422, "2")
  let d : V = opt(group_422, "3")
  let group_453 : V = current
  let x : V = opt(group_453, "0")
  let y : V = opt(group_453, "1")
  let z : V = opt(group_453, "2")
  let w : V = opt(group_453, "3")
  let rx : V = combine(
    v(number(d) * number(x) - number(a) * number(w) - number(b) * number(z)),
    v(number(c) * number(y)),
  )
  let ry : V = v(
    number(combine(v(number(d) * number(y)), v(number(a) * number(z)))) -
    number(b) * number(w) -
    number(c) * number(x),
  )
  let rz : V = v(
    number(
      combine(
        v(number(d) * number(z) - number(a) * number(y)),
        v(number(b) * number(x)),
      ),
    ) -
    number(c) * number(w),
  )
  let rw : V = combine(
    combine(
      combine(v(number(d) * number(w)), v(number(a) * number(x))),
      v(number(b) * number(y)),
    ),
    v(number(c) * number(z)),
  )
  let right : V = v(
    -2.0 *
    number(combine(v(number(rx) * number(rz)), v(number(rw) * number(ry)))),
  )
  let up : V = v(2.0 * (number(rw) * number(rx) - number(ry) * number(rz)))
  let forward : V = v(
    1.0 -
    2.0 *
    number(combine(v(number(rx) * number(rx)), v(number(ry) * number(ry)))),
  )
  return sequence([
    invoke(clamp.val, [
      v(
        number(call(global_value("Math"), "atan2", [right, forward])) *
        number(degrees.val),
      ),
      angle_limit.val,
    ]),
    invoke(clamp.val, [
      v(
        -number(
          call(global_value("Math"), "asin", [invoke(clamp.val, [up, v(1)])]),
        ) *
        number(degrees.val),
      ),
      angle_limit.val,
    ]),
  ])
}

///|
#export_name("method__NeckPreview__reset__0")
pub fn neck_preview_reset(receiver : V) -> V {
  put(private_fields(receiver), "released", v(false)) |> ignore
  put(private_fields(receiver), "neutral", absent) |> ignore
  put(private_fields(receiver), "lastSample", absent) |> ignore
  put(receiver, "active", v(false)) |> ignore
  put(
    receiver,
    "target",
    sequence(
      spread([
        v(call(global_value("Array"), "from", [prop(receiver, "position")])),
      ]).cast(),
    ),
  )
  |> ignore
  undef()
}

///|
#export_name("method__NeckPreview__update__3")
pub fn neck_preview_update(
  receiver : V,
  now : V,
  orientation : V,
  pressed : V,
) -> V {
  let current : V = then_value(orientation, () => normalize(orientation))
  if truthy(
      fallback(
        fallback(v(!truthy(current)), () => {
          v(!truthy(call(global_value("Number"), "isFinite", [now])))
        }),
        () => v(!same(v(type_name(pressed)), v("boolean"))),
      ),
    ) {
    call(receiver, "reset", []) |> ignore
    return undef()
  }
  let previous : V = prop(private_fields(receiver), "lastSample")
  if truthy(
      then_value(v(!same(previous, absent)), () => {
        fallback(v(number(now) < number(previous)), () => {
          v(number(now) - number(previous) > 150.0)
        })
      }),
    ) {
    call(receiver, "reset", []) |> ignore
  }
  put(private_fields(receiver), "lastSample", now) |> ignore
  if truthy(v(!truthy(pressed))) {
    put(private_fields(receiver), "released", v(true)) |> ignore
    put(receiver, "active", v(false)) |> ignore
    put(
      receiver,
      "target",
      sequence(
        spread([
          v(call(global_value("Array"), "from", [prop(receiver, "position")])),
        ]).cast(),
      ),
    )
    |> ignore
    return undef()
  }
  if truthy(v(!truthy(prop(receiver, "active")))) {
    if truthy(v(!truthy(prop(private_fields(receiver), "released")))) {
      return undef()
    }
    put(private_fields(receiver), "neutral", current) |> ignore
    put(
      private_fields(receiver),
      "origin",
      sequence(
        spread([
          v(call(global_value("Array"), "from", [prop(receiver, "position")])),
        ]).cast(),
      ),
    )
    |> ignore
    put(private_fields(receiver), "lastStep", now) |> ignore
    put(receiver, "active", v(true)) |> ignore
    put(private_fields(receiver), "released", v(false)) |> ignore
  }
  let limit : V = call(global_value("Math"), "round", [
    v(number(angle_limit.val) * number(ticks_per_degree.val)),
  ])
  put(
    receiver,
    "target",
    call(
      head_target(prop(private_fields(receiver), "neutral"), current),
      "map",
      [
        v((angle : V, axis : V) => {
          invoke(clamp.val, [
            combine(
              lookup(prop(private_fields(receiver), "origin"), axis),
              call(global_value("Math"), "round", [
                v(number(angle) * number(ticks_per_degree.val)),
              ]),
            ),
            limit,
          ])
        }),
      ],
    ),
  )
  |> ignore
  if truthy(
      v(number(now) - number(prop(private_fields(receiver), "lastStep")) < 50.0),
    ) {
    return undef()
  }
  put(
    receiver,
    "position",
    call(prop(receiver, "position"), "map", [
      v((value : V, axis : V) => {
        combine(
          value,
          invoke(clamp.val, [
            v(number(lookup(prop(receiver, "target"), axis)) - number(value)),
            v(1),
          ]),
        )
      }),
    ]),
  )
  |> ignore
  put(private_fields(receiver), "lastStep", now) |> ignore
  undef()
}

///|
#export_name("ctor__NeckPreview__Object__0")
pub fn neck_preview_init(receiver : V) -> V {
  ignore(put(receiver, "position", sequence([v(0), v(0)])))
  ignore(put(receiver, "target", sequence([v(0), v(0)])))
  ignore(put(receiver, "active", v(false)))
  ignore(put(private_fields(receiver), "released", v(false)))
  ignore(put(private_fields(receiver), "neutral", absent))
  ignore(put(private_fields(receiver), "lastSample", absent))
  ignore(put(private_fields(receiver), "lastStep", v(0)))
  ignore(put(private_fields(receiver), "origin", sequence([v(0), v(0)])))
  undef()
}

///|
fn test_orientation(yaw : V, pitch : V) -> V {
  let y : V = v(-number(yaw) / (2.0 * number(degrees.val)))
  let x : V = v(-number(pitch) / (2.0 * number(degrees.val)))
  return obj([
    (
      "x",
      v(
        number(call(global_value("Math"), "cos", [y])) *
        number(call(global_value("Math"), "sin", [x])),
      ),
    ),
    (
      "y",
      v(
        number(call(global_value("Math"), "sin", [y])) *
        number(call(global_value("Math"), "cos", [x])),
      ),
    ),
    (
      "z",
      v(
        -number(call(global_value("Math"), "sin", [y])) *
        number(call(global_value("Math"), "sin", [x])),
      ),
    ),
    (
      "w",
      v(
        number(call(global_value("Math"), "cos", [y])) *
        number(call(global_value("Math"), "cos", [x])),
      ),
    ),
  ])
}

///|
let private_slots : V = make(global_value("WeakMap"), [])

///|
fn private_fields(item : V) -> V {
  let fields = call(private_slots, "get", [item])
  if exists(fields) {
    return fields
  }
  let data = obj([])
  ignore(call(private_slots, "set", [item, data]))
  data
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  degrees.val = v(180.0 / number(prop(global_value("Math"), "PI")))
  clamp.val = v((value : V, limit : V) => {
    call(global_value("Math"), "max", [
      v(-number(limit)),
      call(global_value("Math"), "min", [limit, value]),
    ])
  })
  angle_limit.val = v(30)
  ticks_per_degree.val = v(4096.0 / 360.0)
  obj([
    ("angleLimit", angle_limit.val),
    ("ticksPerDegree", ticks_per_degree.val),
    ("headTarget", v(head_target)),
    ("testOrientation", v(test_orientation)),
  ])
}
