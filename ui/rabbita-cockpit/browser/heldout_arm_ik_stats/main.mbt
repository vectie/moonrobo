///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  sequence,
  spread,
  fallback,
  scalar,
  throw_value,
  absent,
}

///|
let modes : Ref[V] = Ref(undef())

///|
let labels : Ref[V] = Ref(undef())

///|
let reasons : Ref[V] = Ref(undef())

///|
fn summarize(clips : V, feet_scope : V) -> V {
  return call(modes.val, "map", [
    v((mode : V, i : V) => {
      let rows : V = call(clips, "map", [
        v((c : V) => lookup(prop(c, "variants"), i)),
      ])
      if truthy(
          fallback(v(!truthy(prop(rows, "length"))), () => {
            call(rows, "some", [
              v((v_value : V) => v(!same(prop(v_value, "mode"), mode))),
            ])
          }),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("实验分组不匹配")]),
        )
      }
      let sum : V = v((fn_value : V) => {
        call(rows, "reduce", [
          v((total : V, row : V) => combine(total, invoke(fn_value, [row]))),
          v(0),
        ])
      })
      let mean : V = v((fn_value : V) => {
        v(number(invoke(sum, [fn_value])) / scalar(rows, "length"))
      })
      let foot_sum : V = v((key : V) => {
        invoke(sum, [
          v((v_value : V) => lookup(lookup(v_value, feet_scope), key)),
        ])
      })
      let samples : V = invoke(foot_sum, [v("samples")])
      let slip : V = invoke(foot_sum, [v("slip_samples")])
      return obj([
        (
          "ret",
          invoke(mean, [v((v_value : V) => prop(v_value, "normalized_return"))]),
        ),
        (
          "done",
          invoke(sum, [
            v((v_value : V) => {
              invoke(global_value("Number"), [prop(v_value, "completed")])
            }),
          ]),
        ),
        (
          "screen",
          invoke(sum, [
            v((v_value : V) => {
              invoke(global_value("Number"), [prop(v_value, "screen")])
            }),
          ]),
        ),
        (
          "elbows",
          call(sequence([v(0), v(1)]), "map", [
            v((k : V) => {
              invoke(mean, [
                v((v_value : V) => lookup(prop(v_value, "elbow_zero_deg"), k)),
              ])
            }),
          ]),
        ),
        (
          "over15",
          call(sequence([v(0), v(1)]), "map", [
            v((k : V) => {
              invoke(sum, [
                v((v_value : V) => {
                  invoke(global_value("Number"), [
                    v(number(lookup(prop(v_value, "elbow_zero_deg"), k)) > 15.0),
                  ])
                }),
              ])
            }),
          ]),
        ),
        (
          "persistent",
          call(sequence([v(0), v(1)]), "map", [
            v((k : V) => {
              invoke(sum, [
                v((v_value : V) => {
                  invoke(global_value("Number"), [
                    lookup(prop(v_value, "elbow_persistent"), k),
                  ])
                }),
              ])
            }),
          ]),
        ),
        (
          "angles",
          call(sequence([v(0), v(1), v(2)]), "map", [
            v((k : V) => {
              v(
                number(
                  call(global_value("Math"), "sqrt", [
                    invoke(mean, [
                      v((v_value : V) => {
                        lookup(prop(v_value, "right_shoulder_mse_rad2"), k)
                      }),
                    ]),
                  ]),
                ) *
                180.0 /
                number(prop(global_value("Math"), "PI")),
              )
            }),
          ]),
        ),
        (
          "feet",
          obj([
            ("samples", samples),
            (
              "ratios",
              call(sequence([v("touching"), v("near"), v("lifted")]), "map", [
                v((k : V) => {
                  if truthy(samples) {
                    v(100.0 * number(invoke(foot_sum, [k])) / number(samples))
                  } else {
                    absent
                  }
                }),
              ]),
            ),
            (
              "peak",
              v(
                number(
                  call(
                    global_value("Math"),
                    "max",
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          call(rows, "map", [
                            v((v_value : V) => {
                              prop(
                                lookup(v_value, feet_scope),
                                "peak_penetration_m",
                              )
                            }),
                          ]),
                        ]),
                      ),
                    ]).cast(),
                  ),
                ) *
                1000.0,
              ),
            ),
            (
              "speed",
              if truthy(slip) {
                v(
                  100.0 *
                  50.0 *
                  number(invoke(foot_sum, [v("slip_distance_m")])) /
                  number(slip),
                )
              } else {
                absent
              },
            ),
            ("slip", slip),
          ]),
        ),
      ])
    }),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  modes.val = sequence([
    v("original"),
    v("shoulders"),
    v("elbows"),
    v("both"),
    v("arms-only"),
    v("arms-guarded"),
  ])
  labels.val = sequence([
    v("原版"),
    v("只加肩"),
    v("只加肘"),
    v("肩肘都加"),
    v("肩肘都加 · 锁住下身"),
    v("锁住下身 · 几何复查"),
  ])
  reasons.val = obj([
    ("stance_position", v("支撑脚位置")),
    ("stance_orientation", v("支撑脚朝向")),
    ("sole_penetration", v("脚底穿透")),
    ("task_body_rms", v("身体位置 RMS")),
    ("self_collision", v("自碰撞")),
    ("joint_speed", v("关节速度")),
    ("joint_range", v("关节角限位")),
  ])
  obj([
    ("modes", modes.val),
    ("labels", labels.val),
    ("reasons", reasons.val),
    ("summarize", v(summarize)),
  ])
}
