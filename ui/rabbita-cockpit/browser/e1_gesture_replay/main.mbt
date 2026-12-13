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
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  type_name,
  scalar,
  throw_value,
}

///|
let vector : Ref[V] = Ref(undef())

///|
fn parse_gesture_replay(tape : V, names : V) -> V {
  if truthy(
      fallback(
        fallback(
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
                                opt(tape, "format"),
                                v("moonrobo.e1-gesture-replay.v1"),
                              ),
                            ),
                            () => v(!same(prop(tape, "published"), v(false))),
                          ),
                          () => v(!same(prop(tape, "step_ms"), v(20))),
                        ),
                        () => {
                          v(
                            !same(
                              v(type_name(prop(tape, "reference_id"))),
                              v("string"),
                            ),
                          )
                        },
                      ),
                      () => v(!truthy(prop(tape, "reference_id"))),
                    ),
                    () => v(!same(prop(names, "length"), v(23))),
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
                () => v(!same(prop(prop(tape, "names"), "length"), v(23))),
              ),
              () => {
                v(
                  !same(
                    prop(
                      make(global_value("Set"), [prop(tape, "names")]),
                      "size",
                    ),
                    v(23),
                  ),
                )
              },
            ),
            () => {
              v(
                !truthy(
                  call(names, "every", [
                    v((name : V, i : V) => {
                      v(same(name, lookup(prop(tape, "names"), i)))
                    }),
                  ]),
                ),
              )
            },
          ),
          () => {
            v(
              !truthy(
                call(global_value("Array"), "isArray", [prop(tape, "frames")]),
              ),
            )
          },
        ),
        () => v(scalar(prop(tape, "frames"), "length") < 2.0),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [
        v("动作回放的关节或记录格式不匹配"),
      ]),
    )
  }
  let mut previous : V = v(-1.0)
  for frame in entries(prop(tape, "frames")) {
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                v(
                  !truthy(
                    call(global_value("Number"), "isInteger", [
                      prop(frame, "at_ms"),
                    ]),
                  ),
                ),
                () => v(number(prop(frame, "at_ms")).mod(20.0)),
              ),
              () => v(number(prop(frame, "at_ms")) <= number(previous)),
            ),
            () => {
              then_value(v(number(previous) < 0.0), () => {
                v(!same(prop(frame, "at_ms"), v(0)))
              })
            },
          ),
          () => {
            v(
              !truthy(
                call(
                  sequence([
                    prop(frame, "reference"),
                    prop(frame, "actor"),
                    prop(frame, "measured"),
                  ]),
                  "every",
                  [
                    v((pose : V) => {
                      then_value(invoke(vector.val, [pose, v(30)]), () => {
                        v(
                          number(
                            call(
                              global_value("Math"),
                              "hypot",
                              spread([
                                v(
                                  call(global_value("Array"), "from", [
                                    call(pose, "slice", [v(3), v(7)]),
                                  ]),
                                ),
                              ]).cast(),
                            ),
                          ) >
                          0.5,
                        )
                      })
                    }),
                  ],
                ),
              ),
            )
          },
        ),
      ) {
      return throw_value(
        invoke(global_value("Error"), [
          v("动作回放存在无效姿态或时间顺序"),
        ]),
      )
    }
    ({
      previous = prop(frame, "at_ms")
      previous
    })
    |> ignore
  }
  return tape
}

///|
fn replay_frame_at(tape : V, milliseconds : V) -> V {
  let mut low : V = v(0)
  let mut high : V = v(scalar(prop(tape, "frames"), "length") - 1.0)
  while truthy(v(number(low) < number(high))) {
    let mid : V = call(global_value("Math"), "ceil", [
      v(number(combine(low, high)) / 2.0),
    ])
    if truthy(
        v(
          number(prop(lookup(prop(tape, "frames"), mid), "at_ms")) <=
          number(milliseconds),
        ),
      ) {
      ({
        low = mid
        low
      })
      |> ignore
    } else {
      ({
        high = v(number(mid) - 1.0)
        high
      })
      |> ignore
    }
  }
  return low
}

///|
fn replay_curves(tape : V, joint : V) -> V {
  if truthy(
      fallback(
        fallback(
          v(!truthy(call(global_value("Number"), "isInteger", [joint]))),
          () => v(number(joint) < 0.0),
        ),
        () => v(number(joint) >= 23.0),
      ),
    ) {
    return throw_value(invoke(global_value("Error"), [v("无效回放关节")]))
  }
  return call(sequence([v("reference"), v("actor")]), "map", [
    v((source : V) => {
      call(prop(tape, "frames"), "map", [
        v((frame : V) => {
          v(
            number(lookup(lookup(frame, source), combine(v(7), joint))) *
            180.0 /
            number(prop(global_value("Math"), "PI")),
          )
        }),
      ])
    }),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  vector.val = v((value : V, size : V) => {
    then_value(
      then_value(call(global_value("Array"), "isArray", [value]), () => {
        v(same(prop(value, "length"), size))
      }),
      () => call(value, "every", [prop(global_value("Number"), "isFinite")]),
    )
  })
  obj([
    ("parseGestureReplay", v(parse_gesture_replay)),
    ("replayFrameAt", v(replay_frame_at)),
    ("replayCurves", v(replay_curves)),
  ])
}
