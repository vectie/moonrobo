///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  put,
  lookup,
  truthy,
  string,
  number,
  obj,
  merge,
  sequence,
  entries,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "R578 complete bounded tabletop loop and ended sequence require explicit reset",
    ),
    v(() => {
      let initial : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "createRehearsal"),
        [
          invoke(prop(prop(api_bindings, "dependency_3"), "excavationDraft"), []),
        ],
      )
      let mut s : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
        [initial, v("start")],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
            [s, v("start")],
          )
        }),
      ])
      |> ignore
      for i = v(0)
          truthy(v(number(i) < scalar(prop(s, "steps"), "length")))
          i = v(number(i) + 1.0) {
        ({
          s = invoke(
            prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
            [s, v("next")],
          )
          s
        })
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "state"),
        v("completed"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "cursor"),
        v(4),
      ])
      |> ignore
      for
        action in entries(
          sequence([v("next"), v("start"), v("hold"), v("gap"), v("hazard")]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
              [s, action],
            )
          }),
        ])
        |> ignore
      }
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("reset")],
        )
        s
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "cursor"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "state"),
        v("ready"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "physical_execution_allowed"),
        v(false),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(initial, "cursor"),
        v(0),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("R578 hazard and telemetry recovery remain independent interlocks"),
    v(() => {
      let mut s : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
        [
          invoke(prop(prop(api_bindings, "dependency_2"), "createRehearsal"), [
            invoke(
              prop(prop(api_bindings, "dependency_3"), "excavationDraft"),
              [],
            ),
          ]),
          v("start"),
        ],
      )
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("gap")],
        )
        s
      })
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("hazard")],
        )
        s
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "unknown"),
        v(true),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "cursor"),
        v(0),
      ])
      |> ignore
      for
        action in entries(
          sequence([v("next"), v("start"), v("done"), v("not-started")]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
              [s, action],
            )
          }),
        ])
        |> ignore
      }
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("restore")],
        )
        s
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "state"),
        v("held"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "unknown"),
        v(true),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
            [s, v("start")],
          )
        }),
      ])
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("done")],
        )
        s
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "cursor"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "state"),
        v("held"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
            [s, v("done")],
          )
        }),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
            [s, v("start")],
          )
        }),
      ])
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("clear")],
        )
        s
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "state"),
        v("held"),
      ])
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("start")],
        )
        s
      })
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("next")],
        )
        s
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "cursor"),
        v(2),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "R578 simulated never-started evidence preserves step and does not resume",
    ),
    v(() => {
      let mut s : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
        [
          invoke(prop(prop(api_bindings, "dependency_2"), "createRehearsal"), [
            invoke(
              prop(prop(api_bindings, "dependency_3"), "excavationDraft"),
              [],
            ),
          ]),
          v("start"),
        ],
      )
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("gap")],
        )
        s
      })
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("gap")],
        )
        s
      })
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("restore")],
        )
        s
      })
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("not-started")],
        )
        s
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "cursor"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "state"),
        v("held"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "unknown"),
        v(false),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
            [s, v("next")],
          )
        }),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
            [s, v("not-started")],
          )
        }),
      ])
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("start")],
        )
        s
      })
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("next")],
        )
        s
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "cursor"),
        v(1),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("R578 stop resume and speed limits enforce manual bounded practice"),
    v(() => {
      let mut s : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "createRehearsal"),
        [
          invoke(prop(prop(api_bindings, "dependency_3"), "excavationDraft"), []),
        ],
      )
      for
        speed in entries(
          sequence([
            global_value("NaN"),
            global_value("Infinity"),
            v(-1.0),
            v(0),
            v(0.11),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
              [s, v("speed"), speed],
            )
          }),
        ])
        |> ignore
      }
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("speed"), v(0.1)],
        )
        s
      })
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("start")],
        )
        s
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
            [s, v("speed"), v(0.05)],
          )
        }),
      ])
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("hold")],
        )
        s
      })
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("hold")],
        )
        s
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "cursor"),
        v(0),
      ])
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("speed"), v(0.05)],
        )
        s
      })
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("start")],
        )
        s
      })
      |> ignore
      ({
        s = invoke(
          prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
          [s, v("next")],
        )
        s
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "speed"),
        v(0.05),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(s, "cursor"),
        v(1),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("R578 rejecting unsupported designs and preserving source loop"),
    v(() => {
      let d : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "excavationDraft"),
        [],
      )
      let s : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "createRehearsal"),
        [d],
      )
      put(prop(d, "task_loop"), string(v(0)), v("changed")) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "notEqual", [
        lookup(prop(s, "steps"), v(0)),
        lookup(prop(d, "task_loop"), v(0)),
      ])
      |> ignore
      for
        bad in entries(
          sequence([
            absent,
            obj([]),
            merge([
              obj([]),
              d,
              obj([
                (
                  "mission",
                  merge([
                    obj([]),
                    prop(d, "mission"),
                    obj([("authority", v("physical"))]),
                  ]),
                ),
              ]),
            ]),
            merge([obj([]), d, obj([("task_loop", sequence([v("one")]))])]),
            merge([
              obj([]),
              d,
              obj([
                (
                  "constraints",
                  obj([
                    (
                      "commanded_speed_mps",
                      obj([("min", v(0.1)), ("max", global_value("Infinity"))]),
                    ),
                  ]),
                ),
              ]),
            ]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_2"), "createRehearsal"),
              [bad],
            )
          }),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "transitionRehearsal"),
            [s, v("dispatch")],
          )
        }),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
