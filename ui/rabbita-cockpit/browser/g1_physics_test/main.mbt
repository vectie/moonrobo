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
  truthy,
  string,
  number,
  combine,
  obj,
  merge,
  sequence,
  spread,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let file : Ref[V] = Ref(undef())

///|
let xml : Ref[V] = Ref(undef())

///|
let manifest : Ref[V] = Ref(undef())

///|
let pins : Ref[V] = Ref(undef())

///|
fn shipped() -> V {
  let engine : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "dynamics"),
    [xml.val],
  )
  let files : V = make(global_value("Map"), [
    call(prop(engine, "colliders"), "map", [
      v((key : V) => {
        sequence([
          key,
          invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
            make(global_value("URL"), [
              combine(
                combine(v("../public/heldout/g1-model/"), key),
                v(".mesh"),
              ),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
          ]),
        ])
      }),
    ]),
  ])
  call(engine, "attach", [files, v(true)]) |> ignore
  return engine
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  file.val = v((path : V) => {
    invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
      make(global_value("URL"), [
        combine(v("../public/"), path),
        prop(prop(api_bindings, "meta"), "url"),
      ]),
      v("utf8"),
    ])
  })
  xml.val = invoke(file.val, [v("heldout/g1-model/scene.xml")])
  manifest.val = call(global_value("JSON"), "parse", [
    invoke(file.val, [v("heldout/tracks/manifest.json")]),
  ])
  pins.val = call(global_value("JSON"), "parse", [
    invoke(file.val, [v("g1/checkpoints.json")]),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "test"), [
    v("shipped G1 dynamics use the pinned model and all 29 joints"),
    v(() => {
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "equal", [
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
              v("sha256"),
            ]),
            "update",
            [xml.val],
          ),
          "digest",
          [v("hex")],
        ),
        prop(pins.val, "scene_sha256"),
      ])
      |> ignore
      let engine : V = shipped()
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "deepEqual", [
        call(
          sequence(
            spread([
              v(call(global_value("Array"), "from", [prop(engine, "joints")])),
            ]).cast(),
          ),
          "sort",
          [],
        ),
        call(
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  prop(prop(prop(manifest.val, "robots"), "g1"), "joints"),
                ]),
              ),
            ]).cast(),
          ),
          "sort",
          [],
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "equal", [
        prop(prop(engine, "meshes"), "length"),
        v(35),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        v(scalar(prop(engine, "colliders"), "length") > 0.0),
      ])
      |> ignore
      let s : V = call(engine, "createState", [])
      put(prop(s, "qpos"), string(v(2)), v(2)) |> ignore
      put(prop(s, "qpos"), string(v(3)), v(1)) |> ignore
      call(engine, "evaluate", [s, v(4)]) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              combine(lookup(prop(s, "qvel"), v(2)), v(0.1962)),
            ]),
          ) <
          1.0e-10,
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        call(prop(s, "geom_xpos"), "every", [
          prop(global_value("Number"), "isFinite"),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "equal", [
        lookup(prop(s, "geom_xpos"), v(2)),
        lookup(prop(s, "qpos"), v(2)),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(number(lookup(prop(s, "geom_xmat"), v(8))) - 1.0),
            ]),
          ) <
          1.0e-10,
        ),
      ])
      |> ignore
      let before : V = call(prop(s, "qpos"), "slice", [])
      put(prop(s, "ctrl"), string(v(1)), global_value("NaN")) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "throws", [
        v(() => call(engine, "evaluate", [s, v(4)])),
        make(global_value("RegExp"), [v("Invalid MoonPhys"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "deepEqual", [
        prop(s, "qpos"),
        before,
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "test"), [
    v("G1 order, reset, independent overlays and bounded push"),
    v(() => {
      let engine : V = shipped()
      let contract : V = obj([
        (
          "joints",
          call(
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    prop(prop(prop(manifest.val, "robots"), "g1"), "joints"),
                  ]),
                ),
              ]).cast(),
            ),
            "reverse",
            [],
          ),
        ),
        (
          "default_q",
          call(invoke(global_value("Array"), [v(29)]), "fill", [v(0)]),
        ),
        (
          "action_scales",
          call(invoke(global_value("Array"), [v(29)]), "fill", [v(1)]),
        ),
      ])
      let policy : V = obj([
        ("meta", obj([("contract", contract)])),
        (
          "action",
          v(() => call(invoke(global_value("Array"), [v(29)]), "fill", [v(0)])),
        ),
      ])
      let predictor : V = obj([
        (
          "delta",
          v(() => call(invoke(global_value("Array"), [v(70)]), "fill", [v(0)])),
        ),
      ])
      let sim : V = make(
        prop(prop(api_bindings, "dependency_5"), "Simulation"),
        [engine, policy, predictor],
      )
      let pose : V = obj([
        ("p", sequence([v(0), v(0), v(1.5)])),
        ("r", sequence([v(1), v(0), v(0), v(0), v(1), v(0), v(0), v(0), v(1)])),
        ("v", sequence([v(0), v(0), v(0)])),
        ("w", sequence([v(0), v(0), v(0)])),
        ("q", call(invoke(global_value("Array"), [v(29)]), "fill", [v(0)])),
        ("qd", call(invoke(global_value("Array"), [v(29)]), "fill", [v(0)])),
      ])
      let clip : V = call(invoke(global_value("Array"), [v(8)]), "fill", [pose])
      call(sim, "reset", [clip]) |> ignore
      call(sim, "step", []) |> ignore
      let free : V = call(sim, "read", [])
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        v(number(lookup(prop(free, "p"), v(2))) < 1.5),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "equal", [
        lookup(prop(prop(sim, "wmData"), "qpos"), v(2)),
        v(1.5),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "equal", [
        lookup(prop(prop(sim, "refData"), "qpos"), v(2)),
        v(1.5),
      ])
      |> ignore
      call(sim, "reset", [clip]) |> ignore
      call(sim, "step", []) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "deepEqual", [
        call(sim, "read", []),
        free,
      ])
      |> ignore
      call(sim, "reset", [clip]) |> ignore
      call(sim, "push", []) |> ignore
      for i = v(0); truthy(v(number(i) < 5.0)); i = v(number(i) + 1.0) {
        call(sim, "step", []) |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "equal", [
        prop(sim, "impulse"),
        absent,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        v(number(lookup(prop(call(sim, "read", []), "v"), v(0))) > 0.0),
      ])
      |> ignore
      call(sim, "dispose", []) |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "test"), [
    v("ground support resists falling and friction changes motion"),
    v(() => {
      let model : V = shipped()
      let run : V = v((mu : V) => {
        let s : V = call(model, "createState", [])
        put(prop(s, "qpos"), string(v(2)), v(0.79)) |> ignore
        put(prop(s, "qpos"), string(v(3)), v(1)) |> ignore
        put(prop(s, "qvel"), string(v(0)), v(0.2)) |> ignore
        for i = v(0); truthy(v(number(i) < 20.0)); i = v(number(i) + 1.0) {
          call(model, "evaluate", [s, v(4), mu]) |> ignore
        }
        call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
          call(prop(s, "qpos"), "every", [
            prop(global_value("Number"), "isFinite"),
          ]),
        ])
        |> ignore
        return s
      })
      let free : V = invoke(run, [v(0)])
      let grip : V = invoke(run, [v(1)])
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(number(lookup(prop(grip, "qpos"), v(2))) - 0.7868799249642877),
            ]),
          ) <
          1.0e-7,
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(number(lookup(prop(grip, "qpos"), v(0))) - 0.08266321333121084),
            ]),
          ) <
          1.0e-7,
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        v(number(lookup(prop(grip, "qpos"), v(2))) > 0.65),
        v("robot must remain supported"),
      ])
      |> ignore
      let foot : V = call(prop(model, "meshes"), "indexOf", [
        v("meshes/left_ankle_roll_link.STL"),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        v(number(foot) >= 0.0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              lookup(prop(grip, "geom_xpos"), v(number(foot) * 3.0)),
            ]),
          ) <
          0.001,
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              lookup(prop(free, "geom_xpos"), v(number(foot) * 3.0)),
            ]),
          ) >
          0.01,
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(
                number(
                  lookup(
                    prop(grip, "geom_xpos"),
                    combine(v(number(foot) * 3.0), v(2)),
                  ),
                ) -
                0.035,
              ),
            ]),
          ) <
          0.001,
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "test"), [
    v("visual data is separate from dynamics and malformed inputs fail"),
    v(() => {
      let model : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "dynamics"),
        [xml.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "dynamics"), [
            call(xml.val, "replace", [
              v("0.005\" integrator"),
              v("0.02\" integrator"),
            ]),
          ])
        }),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "dynamics"), [
            v("<mujoco/>"),
          ])
        }),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "visuals"), [
            model,
            make(global_value("Map"), []),
          ])
        }),
        make(global_value("RegExp"), [v("Missing G1"), v("")]),
      ])
      |> ignore
      let stl : V = make(global_value("Uint8Array"), [v(134)])
      let bytes : V = make(global_value("DataView"), [prop(stl, "buffer")])
      call(bytes, "setUint32", [v(80), v(1), v(true)]) |> ignore
      call(bytes, "setFloat32", [v(108), v(1), v(true)]) |> ignore
      call(bytes, "setFloat32", [v(124), v(1), v(true)]) |> ignore
      let meshes : V = make(global_value("Map"), [
        call(prop(model, "meshes"), "map", [
          v((name : V) => sequence([name, stl])),
        ]),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "throws", [
        v(() => call(model, "attach", [make(global_value("Map"), [])])),
        make(global_value("RegExp"), [v("Missing G1 collider"), v("")]),
      ])
      |> ignore
      let visual : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "visuals"),
        [model, meshes],
      )
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "equal", [
        prop(visual, "ngeom"),
        prop(prop(model, "meshes"), "length"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "deepEqual", [
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                call(prop(visual, "mesh_face"), "slice", [v(0), v(3)]),
              ]),
            ),
          ]).cast(),
        ),
        sequence([v(0), v(1), v(2)]),
      ])
      |> ignore
      call(bytes, "setFloat32", [v(108), global_value("NaN"), v(true)])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "strict"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "visuals"), [
            model, meshes,
          ])
        }),
        make(global_value("RegExp"), [v("Invalid G1 vertex"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
