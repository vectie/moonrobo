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
  spread,
  fallback,
  then_value,
  default_value,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn quaternion(r : V) -> V {
  let parts : V = sequence([
    combine(
      combine(combine(v(1), lookup(r, v(0))), lookup(r, v(4))),
      lookup(r, v(8)),
    ),
    v(
      number(combine(v(1), lookup(r, v(0)))) -
      number(lookup(r, v(4))) -
      number(lookup(r, v(8))),
    ),
    v(
      number(combine(v(1.0 - number(lookup(r, v(0)))), lookup(r, v(4)))) -
      number(lookup(r, v(8))),
    ),
    combine(
      v(1.0 - number(lookup(r, v(0))) - number(lookup(r, v(4)))),
      lookup(r, v(8)),
    ),
  ])
  let i : V = call(parts, "indexOf", [
    call(
      global_value("Math"),
      "max",
      spread([v(call(global_value("Array"), "from", [parts]))]).cast(),
    ),
  ])
  let d : V = v(
    2.0 *
    number(
      call(global_value("Math"), "sqrt", [
        call(global_value("Math"), "max", [lookup(parts, i), v(1.0e-12)]),
      ]),
    ),
  )
  let q : V = lookup(
    sequence([
      sequence([
        v(number(d) / 4.0),
        v((number(lookup(r, v(7))) - number(lookup(r, v(5)))) / number(d)),
        v((number(lookup(r, v(2))) - number(lookup(r, v(6)))) / number(d)),
        v((number(lookup(r, v(3))) - number(lookup(r, v(1)))) / number(d)),
      ]),
      sequence([
        v((number(lookup(r, v(7))) - number(lookup(r, v(5)))) / number(d)),
        v(number(d) / 4.0),
        v(number(combine(lookup(r, v(1)), lookup(r, v(3)))) / number(d)),
        v(number(combine(lookup(r, v(2)), lookup(r, v(6)))) / number(d)),
      ]),
      sequence([
        v((number(lookup(r, v(2))) - number(lookup(r, v(6)))) / number(d)),
        v(number(combine(lookup(r, v(1)), lookup(r, v(3)))) / number(d)),
        v(number(d) / 4.0),
        v(number(combine(lookup(r, v(5)), lookup(r, v(7)))) / number(d)),
      ]),
      sequence([
        v((number(lookup(r, v(3))) - number(lookup(r, v(1)))) / number(d)),
        v(number(combine(lookup(r, v(2)), lookup(r, v(6)))) / number(d)),
        v(number(combine(lookup(r, v(5)), lookup(r, v(7)))) / number(d)),
        v(number(d) / 4.0),
      ]),
    ]),
    i,
  )
  let n : V = call(
    global_value("Math"),
    "hypot",
    spread([v(call(global_value("Array"), "from", [q]))]).cast(),
  )
  return call(q, "map", [v((x : V) => v(number(x) / number(n)))])
}

///|
fn rotation(q : V) -> V {
  let group_762 : V = q
  let w : V = opt(group_762, "0")
  let x : V = opt(group_762, "1")
  let y : V = opt(group_762, "2")
  let z : V = opt(group_762, "3")
  return sequence([
    v(
      1.0 -
      2.0 * number(combine(v(number(y) * number(y)), v(number(z) * number(z)))),
    ),
    v(2.0 * (number(x) * number(y) - number(z) * number(w))),
    v(2.0 * number(combine(v(number(x) * number(z)), v(number(y) * number(w))))),
    v(2.0 * number(combine(v(number(x) * number(y)), v(number(z) * number(w))))),
    v(
      1.0 -
      2.0 * number(combine(v(number(x) * number(x)), v(number(z) * number(z)))),
    ),
    v(2.0 * (number(y) * number(z) - number(x) * number(w))),
    v(2.0 * (number(x) * number(z) - number(y) * number(w))),
    v(2.0 * number(combine(v(number(y) * number(z)), v(number(x) * number(w))))),
    v(
      1.0 -
      2.0 * number(combine(v(number(x) * number(x)), v(number(y) * number(y)))),
    ),
  ])
}

///|
fn push_history(prev : V, obs : V) -> V {
  if truthy(v(!truthy(prop(prev, "length")))) {
    return call(global_value("Array"), "from", [
      obj([("length", v(10))]),
      v(() => { return obs }),
    ])
  }
  return sequence(
    spread([
      v(call(global_value("Array"), "from", [call(prev, "slice", [v(1)])])),
      sequence([obs]),
    ]).cast(),
  )
}

///|
#export_name("ctor__Simulation__Object__3")
pub fn simulation_init(receiver : V, model : V, policy : V, world : V) -> V {
  put(receiver, "model", model) |> ignore
  put(receiver, "policy", policy) |> ignore
  put(receiver, "world", world) |> ignore
  call(receiver, "bindJoints", []) |> ignore
  put(receiver, "data", call(model, "createState", [])) |> ignore
  put(receiver, "refData", call(model, "createState", [])) |> ignore
  put(receiver, "wmData", call(model, "createState", [])) |> ignore
  put(receiver, "power", v(true)) |> ignore
  put(receiver, "noise", v(0)) |> ignore
  put(receiver, "friction", v(1)) |> ignore
  put(receiver, "prediction", v(true)) |> ignore
  put(receiver, "stopOnFall", v(true)) |> ignore
  undef()
}

///|
#export_name("method__Simulation__bindJoints__0")
pub fn simulation_bind_joints(receiver : V) -> V {
  let group_1601 : V = prop(prop(prop(receiver, "policy"), "meta"), "contract")
  let joints : V = prop(group_1601, "joints")
  let default_q : V = prop(group_1601, "default_q")
  let action_scales : V = prop(group_1601, "action_scales")
  put(
    receiver,
    "joints",
    call(joints, "map", [
      v((name : V) => {
        call(prop(prop(receiver, "model"), "joints"), "indexOf", [name])
      }),
    ]),
  )
  |> ignore
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              v(!same(prop(prop(receiver, "joints"), "length"), v(29))),
              () => call(prop(receiver, "joints"), "includes", [v(-1.0)]),
            ),
            () => {
              v(
                !same(
                  prop(
                    make(global_value("Set"), [prop(receiver, "joints")]),
                    "size",
                  ),
                  v(29),
                ),
              )
            },
          ),
          () => v(!same(prop(default_q, "length"), v(29))),
        ),
        () => v(!same(prop(action_scales, "length"), v(29))),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("G1 actuator mapping mismatch")]),
    )
  }
  undef()
}

///|
#export_name("method__Simulation__dispose__0")
pub fn simulation_dispose(receiver : V) -> V {
  put(
    receiver,
    "data",
    put(
      receiver,
      "refData",
      put(receiver, "wmData", put(receiver, "model", absent)),
    ),
  )
  |> ignore
  undef()
}

///|
#export_name("method__Simulation__setFriction__1")
pub fn simulation_set_friction(receiver : V, mu : V) -> V {
  if truthy(
      fallback(v(!truthy(call(global_value("Number"), "isFinite", [mu]))), () => {
        v(number(mu) < 0.0)
      }),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("Invalid ground friction")]),
    )
  }
  put(receiver, "friction", mu) |> ignore
  undef()
}

///|
#export_name("method__Simulation__pose__3")
pub fn simulation_pose(receiver : V, data : V, s : V, input_2 : V) -> V {
  let clamp : V = default_value(input_2, () => v(false))
  call(prop(data, "qpos"), "set", [prop(s, "p"), v(0)]) |> ignore
  call(prop(data, "qpos"), "set", [quaternion(prop(s, "r")), v(3)]) |> ignore
  call(prop(data, "qvel"), "set", [prop(s, "v"), v(0)]) |> ignore
  call(prop(data, "qvel"), "set", [
    invoke(prop(prop(api_bindings, "dependency_0"), "mv"), [
      invoke(prop(prop(api_bindings, "dependency_0"), "tr"), [prop(s, "r")]),
      prop(s, "w"),
    ]),
    v(3),
  ])
  |> ignore
  call(prop(receiver, "joints"), "forEach", [
    v((j : V, i : V) => {
      let group_2384 : V = lookup(prop(prop(receiver, "model"), "limits"), j)
      let lower : V = opt(group_2384, "0")
      let upper : V = opt(group_2384, "1")
      put(
        prop(data, "qpos"),
        string(combine(j, v(7))),
        if truthy(clamp) {
          call(global_value("Math"), "min", [
            upper,
            call(global_value("Math"), "max", [lower, lookup(prop(s, "q"), i)]),
          ])
        } else {
          lookup(prop(s, "q"), i)
        },
      )
      |> ignore
      put(
        prop(data, "qvel"),
        string(combine(j, v(6))),
        lookup(prop(s, "qd"), i),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(prop(receiver, "model"), "evaluate", [data]) |> ignore
  undef()
}

///|
#export_name("method__Simulation__read__0")
pub fn simulation_read(receiver : V) -> V {
  let d : V = prop(receiver, "data")
  let r : V = rotation(call(prop(d, "qpos"), "slice", [v(3), v(7)]))
  return obj([
    (
      "p",
      call(global_value("Array"), "from", [
        call(prop(d, "qpos"), "slice", [v(0), v(3)]),
      ]),
    ),
    ("r", r),
    (
      "v",
      call(global_value("Array"), "from", [
        call(prop(d, "qvel"), "slice", [v(0), v(3)]),
      ]),
    ),
    (
      "w",
      invoke(prop(prop(api_bindings, "dependency_0"), "mv"), [
        r,
        call(prop(d, "qvel"), "slice", [v(3), v(6)]),
      ]),
    ),
    (
      "q",
      call(prop(receiver, "joints"), "map", [
        v((j : V) => lookup(prop(d, "qpos"), combine(v(7), j))),
      ]),
    ),
    (
      "qd",
      call(prop(receiver, "joints"), "map", [
        v((j : V) => lookup(prop(d, "qvel"), combine(v(6), j))),
      ]),
    ),
  ])
}

///|
#export_name("method__Simulation__reset__2")
pub fn simulation_reset(receiver : V, clip : V, input_1 : V) -> V {
  let frame : V = default_value(input_1, () => v(0))
  put(receiver, "clip", clip) |> ignore
  put(receiver, "i", frame) |> ignore
  put(receiver, "end", v("")) |> ignore
  put(receiver, "impulse", absent) |> ignore
  put(receiver, "history", sequence([])) |> ignore
  put(
    receiver,
    "prev",
    call(invoke(global_value("Array"), [v(29)]), "fill", [v(0)]),
  )
  |> ignore
  put(receiver, "rng", v(178)) |> ignore
  put(receiver, "tick", v(0)) |> ignore
  call(receiver, "bindJoints", []) |> ignore
  call(prop(prop(receiver, "data"), "ctrl"), "fill", [v(0)]) |> ignore
  call(receiver, "pose", [prop(receiver, "data"), lookup(clip, frame), v(true)])
  |> ignore
  call(receiver, "setFriction", [prop(receiver, "friction")]) |> ignore
  put(receiver, "pred", call(receiver, "read", [])) |> ignore
  put(receiver, "predPrev", call(prop(receiver, "prev"), "slice", [])) |> ignore
  put(receiver, "predHistory", sequence([])) |> ignore
  call(receiver, "pose", [prop(receiver, "wmData"), prop(receiver, "pred")])
  |> ignore
  call(receiver, "pose", [prop(receiver, "refData"), lookup(clip, frame)])
  |> ignore
  put(receiver, "drift", v(0)) |> ignore
  undef()
}

///|
#export_name("method__Simulation__push__2")
pub fn simulation_push(receiver : V, input_0 : V, input_1 : V) -> V {
  let dx : V = default_value(input_0, () => v(1))
  let dy : V = default_value(input_1, () => v(0))
  put(
    receiver,
    "impulse",
    obj([
      ("n", v(5)),
      ("x", v(number(dx) * 100.0)),
      ("y", v(number(dy) * 100.0)),
    ]),
  )
  |> ignore
  undef()
}

///|
#export_name("method__Simulation__step__0")
pub fn simulation_step(receiver : V) -> V {
  if truthy(prop(receiver, "end")) {
    return undef()
  }
  let at : V = prop(receiver, "i")
  let ref_value : V = lookup(prop(receiver, "clip"), at)
  let state : V = call(receiver, "read", [])
  let c : V = prop(prop(prop(receiver, "policy"), "meta"), "contract")
  let g : V = invoke(prop(prop(api_bindings, "dependency_0"), "goal"), [
    prop(receiver, "clip"),
    at,
  ])
  put(
    receiver,
    "history",
    push_history(
      prop(receiver, "history"),
      invoke(prop(prop(api_bindings, "dependency_0"), "observation"), [
        state,
        prop(receiver, "prev"),
        ref_value,
        prop(c, "default_q"),
      ]),
    ),
  )
  |> ignore
  let mut action : V = if truthy(prop(receiver, "power")) {
    call(prop(receiver, "policy"), "action", [prop(receiver, "history"), g])
  } else {
    call(invoke(global_value("Array"), [v(29)]), "fill", [v(0)])
  }
  let noise : V = call(action, "map", [
    v(() => {
      put(
        receiver,
        "rng",
        v(
          (number(
            combine(
              call(global_value("Math"), "imul", [
                v(1664525),
                prop(receiver, "rng"),
              ]),
              v(1013904223.0),
            ),
          )
          .to_int()
          .reinterpret_as_uint() >>
          number(v(0)).to_int()).to_double(),
        ),
      )
      |> ignore
      return v(
        (number(prop(receiver, "rng")) / 2147483648.0 - 1.0) *
        number(prop(receiver, "noise")),
      )
    }),
  ])
  ({
    action = call(action, "map", [
      v((x : V, i : V) => combine(x, lookup(noise, i))),
    ])
    action
  })
  |> ignore
  if truthy(prop(receiver, "prediction")) {
    if truthy(v(same(v(number(prop(receiver, "tick")).mod(32.0)), v(0)))) {
      put(receiver, "pred", state) |> ignore
      put(receiver, "predPrev", prop(receiver, "prev")) |> ignore
      put(receiver, "predHistory", call(prop(receiver, "history"), "slice", []))
      |> ignore
    } else {
      put(
        receiver,
        "predHistory",
        push_history(
          prop(receiver, "predHistory"),
          invoke(prop(prop(api_bindings, "dependency_0"), "observation"), [
            prop(receiver, "pred"),
            prop(receiver, "predPrev"),
            ref_value,
            prop(c, "default_q"),
          ]),
        ),
      )
      |> ignore
    }
    let mut a : V = if truthy(prop(receiver, "power")) {
      call(prop(receiver, "policy"), "action", [
        prop(receiver, "predHistory"),
        g,
      ])
    } else {
      call(invoke(global_value("Array"), [v(29)]), "fill", [v(0)])
    }
    ({
      a = call(a, "map", [v((x : V, i : V) => combine(x, lookup(noise, i)))])
      a
    })
    |> ignore
    put(
      receiver,
      "pred",
      invoke(prop(prop(api_bindings, "dependency_0"), "integrate"), [
        prop(receiver, "pred"),
        call(prop(receiver, "world"), "delta", [
          invoke(prop(prop(api_bindings, "dependency_0"), "worldInput"), [
            prop(receiver, "pred"),
            a,
            prop(receiver, "friction"),
          ]),
        ]),
      ]),
    )
    |> ignore
    put(receiver, "predPrev", a) |> ignore
  }
  call(prop(receiver, "joints"), "forEach", [
    v((j : V, i : V) => {
      put(
        prop(prop(receiver, "data"), "ctrl"),
        string(j),
        combine(
          lookup(prop(c, "default_q"), i),
          v(
            number(lookup(prop(c, "action_scales"), i)) *
            number(lookup(action, i)),
          ),
        ),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(prop(receiver, "model"), "evaluate", [
    prop(receiver, "data"),
    v(4),
    prop(receiver, "friction"),
    prop(receiver, "impulse"),
  ])
  |> ignore
  if truthy(
      then_value(prop(receiver, "impulse"), () => {
        v(
          same(
            put(
              prop(receiver, "impulse"),
              "n",
              v(number(prop(prop(receiver, "impulse"), "n")) - number(v(1))),
            ),
            v(0),
          ),
        )
      }),
    ) {
    put(receiver, "impulse", absent) |> ignore
  }
  put(receiver, "prev", action) |> ignore
  ({
    let prior = prop(receiver, "i")
    put(receiver, "i", combine(prop(receiver, "i"), v(1))) |> ignore
    prior
  })
  |> ignore
  ({
    let prior = prop(receiver, "tick")
    put(receiver, "tick", combine(prop(receiver, "tick"), v(1))) |> ignore
    prior
  })
  |> ignore
  let next : V = lookup(prop(receiver, "clip"), prop(receiver, "i"))
  let now : V = call(receiver, "read", [])
  call(receiver, "pose", [prop(receiver, "refData"), next]) |> ignore
  if truthy(
      v(
        !truthy(
          call(
            invoke(prop(prop(api_bindings, "dependency_0"), "flatten"), [now]),
            "every",
            [prop(global_value("Number"), "isFinite")],
          ),
        ),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("Nonfinite MoonPhys state")]),
    )
  }
  if truthy(prop(receiver, "prediction")) {
    if truthy(
        v(
          !truthy(
            call(
              invoke(prop(prop(api_bindings, "dependency_0"), "flatten"), [
                prop(receiver, "pred"),
              ]),
              "every",
              [prop(global_value("Number"), "isFinite")],
            ),
          ),
        ),
      ) {
      return throw_value(
        invoke(global_value("Error"), [v("Nonfinite learned prediction")]),
      )
    }
    call(receiver, "pose", [prop(receiver, "wmData"), prop(receiver, "pred")])
    |> ignore
    put(
      receiver,
      "drift",
      call(
        global_value("Math"),
        "hypot",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(prop(prop(receiver, "pred"), "p"), "map", [
                v((x : V, j : V) => {
                  v(number(x) - number(lookup(prop(now, "p"), j)))
                }),
              ]),
            ]),
          ),
        ]).cast(),
      ),
    )
    |> ignore
  }
  if truthy(
      then_value(prop(receiver, "stopOnFall"), () => {
        fallback(
          v(
            number(
              call(global_value("Math"), "abs", [
                v(
                  number(lookup(prop(next, "p"), v(2))) -
                  number(lookup(prop(now, "p"), v(2))),
                ),
              ]),
            ) >
            0.25,
          ),
          () => {
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(
                    number(lookup(prop(next, "r"), v(8))) -
                    number(lookup(prop(now, "r"), v(8))),
                  ),
                ]),
              ) >
              0.8,
            )
          },
        )
      }),
    ) {
    put(receiver, "end", v("Reference-relative termination")) |> ignore
  } else if truthy(
      v(
        number(prop(receiver, "i")) >=
        scalar(prop(receiver, "clip"), "length") - 1.0,
      ),
    ) {
    put(receiver, "end", v("Motion complete")) |> ignore
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("quaternion", v(quaternion))])
}
