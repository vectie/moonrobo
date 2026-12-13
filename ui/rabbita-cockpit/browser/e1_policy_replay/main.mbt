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
  coalesce,
  then_value,
  scalar,
  throw_value,
}

///|
let vector : Ref[V] = Ref(undef())

///|
let elbows : Ref[V] = Ref(undef())

///|
fn parse_policy_replay(tape : V, names : V) -> V {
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
                            fallback(
                              fallback(
                                fallback(
                                  fallback(
                                    fallback(
                                      v(
                                        !same(
                                          opt(tape, "format"),
                                          v(
                                            "moonrobo.e1-actor-policy-replay.v1",
                                          ),
                                        ),
                                      ),
                                      () => {
                                        v(
                                          !same(
                                            prop(tape, "published"),
                                            v(false),
                                          ),
                                        )
                                      },
                                    ),
                                    () => {
                                      v(
                                        !same(
                                          prop(tape, "source_kind"),
                                          v("recorded-input"),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        prop(tape, "fixed_motor_records"),
                                        v(22),
                                      ),
                                    )
                                  },
                                ),
                                () => v(!same(prop(tape, "step_ms"), v(20))),
                              ),
                              () => {
                                v(
                                  !truthy(
                                    call(global_value("Number"), "isFinite", [
                                      prop(tape, "maximum_authority"),
                                    ]),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(number(prop(tape, "maximum_authority")) <= 0.0)
                            },
                          ),
                          () => v(number(prop(tape, "maximum_authority")) > 1.0),
                        ),
                        () => {
                          v(
                            !truthy(
                              call(
                                make(global_value("RegExp"), [
                                  v("^[a-f0-9]{64}$"),
                                  v(""),
                                ]),
                                "test",
                                [coalesce(prop(tape, "model_id"), () => v(""))],
                              ),
                            ),
                          )
                        },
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
                  call(elbows.val, "every", [
                    v((name : V) => call(names, "includes", [name])),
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
        v("推理记录的来源或关节不匹配"),
      ]),
    )
  }
  for element_924 in entries(call(prop(tape, "frames"), "entries", [])) {
    let group_924 : V = element_924
    let i : V = opt(group_924, "0")
    let frame : V = opt(group_924, "1")
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    v(!same(prop(frame, "at_ms"), v(number(i) * 20.0))),
                    () => {
                      v(
                        !truthy(
                          call(
                            sequence([v("baseline"), v("policy"), v("return")]),
                            "includes",
                            [prop(frame, "phase")],
                          ),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !truthy(
                        call(global_value("Number"), "isFinite", [
                          prop(frame, "authority"),
                        ]),
                      ),
                    )
                  },
                ),
                () => v(number(prop(frame, "authority")) < 0.0),
              ),
              () => {
                v(
                  number(prop(frame, "authority")) >
                  number(prop(tape, "maximum_authority")),
                )
              },
            ),
            () => {
              then_value(v(!same(prop(frame, "phase"), v("policy"))), () => {
                v(!same(prop(frame, "authority"), v(0)))
              })
            },
          ),
          () => {
            v(
              !truthy(
                call(
                  sequence([
                    prop(frame, "raw"),
                    prop(frame, "applied"),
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
        invoke(global_value("Error"), [v("推理记录缺帧或姿态无效")]),
      )
    }
    for joint = v(0)
        truthy(v(number(joint) < 23.0))
        joint = v(number(joint) + 1.0) {
      if truthy(
          then_value(
            v(!truthy(call(elbows.val, "includes", [lookup(names, joint)]))),
            () => {
              v(
                !same(
                  lookup(prop(frame, "applied"), combine(v(7), joint)),
                  lookup(
                    prop(lookup(prop(tape, "frames"), v(0)), "applied"),
                    combine(v(7), joint),
                  ),
                ),
              )
            },
          ),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("推理候选改变了非肘关节")]),
        )
      }
    }
  }
  return tape
}

///|
fn policy_curves(tape : V, joint : V) -> V {
  if truthy(
      fallback(
        fallback(
          v(!truthy(call(global_value("Number"), "isInteger", [joint]))),
          () => v(number(joint) < 0.0),
        ),
        () => v(number(joint) >= 23.0),
      ),
    ) {
    return throw_value(invoke(global_value("Error"), [v("无效推理关节")]))
  }
  return call(sequence([v("raw"), v("applied"), v("measured")]), "map", [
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
  elbows.val = sequence([
    v("l_arm_elbow_pitch_joint"),
    v("r_arm_elbow_pitch_joint"),
  ])
  obj([
    ("parsePolicyReplay", v(parse_policy_replay)),
    ("policyCurves", v(policy_curves)),
  ])
}
