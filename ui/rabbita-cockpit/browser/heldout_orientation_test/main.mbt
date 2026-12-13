///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  make,
  put,
  lookup,
  string,
  number,
  same,
  obj,
  merge,
  sequence,
  entries,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let id : Ref[V] = Ref(undef())

///|
let root_yaw : Ref[V] = Ref(undef())

///|
let pose : Ref[V] = Ref(undef())

///|
let stream : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  id.val = sequence([v(1), v(0), v(0), v(0)])
  root_yaw.val = sequence([
    call(global_value("Math"), "sqrt", [v(0.5)]),
    v(0),
    v(0),
    call(global_value("Math"), "sqrt", [v(0.5)]),
  ])
  pose.val = v((q : V) => {
    call(global_value("Array"), "from", [
      obj([("length", v(14))]),
      v(() => { return q }),
    ])
  })
  stream.val = invoke(v(@host.collect_args), [
    v((poses : V) => {
      make(global_value("Float32Array"), [call(poses, "flat", [v(2)])])
    }),
  ])
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "a common heading and opposite quaternion signs leave all aligned angles zero",
    ),
    v(() => {
      let data : V = invoke(stream.val, [
        invoke(pose.val, [id.val]),
        invoke(pose.val, [root_yaw.val]),
        invoke(pose.val, [
          call(root_yaw.val, "map", [v((x : V) => v(-number(x)))]),
        ]),
        invoke(pose.val, [id.val]),
      ])
      for
        e in entries(
          call(
            invoke(prop(prop(api_bindings, "dependency_2"), "frameErrors"), [
              data,
              v(0),
            ]),
            "flat",
            [],
          ),
        ) {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
          v(number(call(global_value("Math"), "abs", [e])) < 0.000001),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "one limb deviates in the reference and returns toward the source in physics",
    ),
    v(() => {
      let ref_value : V = invoke(pose.val, [id.val])
      let actual : V = invoke(pose.val, [id.val])
      put(
        ref_value,
        string(v(11)),
        sequence([
          call(global_value("Math"), "cos", [
            v(number(prop(global_value("Math"), "PI")) / 6.0),
          ]),
          call(global_value("Math"), "sin", [
            v(number(prop(global_value("Math"), "PI")) / 6.0),
          ]),
          v(0),
          v(0),
        ]),
      )
      |> ignore
      put(
        actual,
        string(v(11)),
        sequence([
          call(global_value("Math"), "cos", [
            v(number(prop(global_value("Math"), "PI")) / 12.0),
          ]),
          call(global_value("Math"), "sin", [
            v(number(prop(global_value("Math"), "PI")) / 12.0),
          ]),
          v(0),
          v(0),
        ]),
      )
      |> ignore
      let e : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "frameErrors"),
        [
          invoke(stream.val, [
            invoke(pose.val, [id.val]),
            ref_value,
            actual,
            invoke(pose.val, [id.val]),
          ]),
          v(0),
        ],
      )
      call(sequence([v(60), v(30), v(30), v(0)]), "forEach", [
        v((deg : V, k : V) => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(
                    number(lookup(lookup(e, k), v(11))) *
                    number(prop(prop(api_bindings, "dependency_2"), "radToDeg")) -
                    number(deg),
                  ),
                ]),
              ) <
              0.00001,
            ),
          ])
        }),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(
            invoke(prop(prop(api_bindings, "dependency_2"), "bodyReward"), [
              lookup(e, v(2)),
            ]),
          ) >
          number(
            invoke(prop(prop(api_bindings, "dependency_2"), "bodyReward"), [
              lookup(e, v(0)),
            ]),
          ),
        ),
      ])
      |> ignore
      let g : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "gapShares"),
        [
          lookup(e, v(3)),
          lookup(e, v(1)),
          invoke(prop(prop(api_bindings, "dependency_2"), "bodyReward"), [
            lookup(e, v(3)),
          ]),
          invoke(prop(prop(api_bindings, "dependency_2"), "bodyReward"), [
            lookup(e, v(1)),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          call(g, "filter", [v((v_value : V) => v(!same(v_value, v(0))))]),
          "length",
        ),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(
                number(lookup(g, v(11))) -
                (
                  number(
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "bodyReward"),
                      [lookup(e, v(3))],
                    ),
                  ) -
                  number(
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "bodyReward"),
                      [lookup(e, v(1))],
                    ),
                  )
                ),
              ),
            ]),
          ) <
          1.0e-15,
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "onsets count consecutive, strictly over-threshold frames including reset",
    ),
    v(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "firstPersistent"), [
          sequence([v(17), v(17), v(17), v(17), v(17)]),
          v(15),
        ]),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "firstPersistent"), [
          sequence([v(16), v(16), v(15), v(16), v(16), v(16), v(16), v(16)]),
          v(15),
        ]),
        v(3),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "firstPersistent"), [
          sequence([v(16), v(16), v(16), v(16)]),
          v(15),
        ]),
        absent,
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
