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
  number,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  then_value,
  wait,
  promise,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let root : Ref[V] = Ref(undef())

///|
let json : Ref[V] = Ref(undef())

///|
let bytes : Ref[V] = Ref(undef())

///|
let kernel : Ref[V] = Ref(undef())

///|
let key : Ref[V] = Ref(undef())

///|
let ref_value : Ref[V] = Ref(undef())

///|
let clip : Ref[V] = Ref(undef())

///|
fn error_value(a : V, b : V) -> V {
  call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
    prop(a, "length"),
    prop(b, "length"),
  ])
  |> ignore
  return call(
    global_value("Math"),
    "max",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(a, "map", [
            v((x : V, j : V) => {
              call(global_value("Math"), "abs", [
                v(number(x) - number(lookup(b, j))),
              ])
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    root.val = lookup(prop(global_value("process"), "argv"), v(2))
    if truthy(v(!truthy(root.val))) {
      return throw_value(
        error_value(v("Usage: node g1/verify.mjs LOCAL_BUNDLE_ROOT"), undef()),
      )
    }
    json.val = v((p : V) => {
      promise(() => {
        call(global_value("JSON"), "parse", [
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "readFile",
              [
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "join",
                  [root.val, p],
                ),
                v("utf8"),
              ],
            )
          }),
        ])
      })
    })
    bytes.val = v((p : V) => {
      promise(() => {
        prop(
          call(global_value("Uint8Array"), "from", [
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "readFile",
                [p],
              )
            }),
          ]),
          "buffer",
        )
      })
    })
    kernel.val = {
      let pending_item = call(global_value("WebAssembly"), "compile", [
        wait(() => {
          invoke(bytes.val, [
            make(global_value("URL"), [
              v("./dense.wasm"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
          ])
        }),
      ])
      wait(() => pending_item)
    }
    key.val = prop(
      lookup(
        wait(() => invoke(json.val, [v("source/panel-sources.json")])),
        v(0),
      ),
      "key",
    )
    ref_value.val = make(global_value("Float64Array"), [
      wait(() => {
        invoke(bytes.val, [
          call(prop(prop(api_bindings, "dependency_1"), "default"), "join", [
            root.val,
            v("source/clips"),
            call(key.val, "slice", [v(0), v(2)]),
            combine(key.val, v(".f64")),
          ]),
        ])
      }),
    ])
    clip.val = call(global_value("Array"), "from", [
      obj([("length", v(scalar(ref_value.val, "length") / 76.0))]),
      v((__value : V, i : V) => {
        invoke(prop(prop(api_bindings, "dependency_3"), "frame"), [
          call(ref_value.val, "subarray", [
            v(number(i) * 76.0),
            v(number(combine(i, v(1))) * 76.0),
          ]),
        ])
      }),
    ])
    for tag in entries(sequence([v("final"), v("early")])) {
      let meta : V = wait(() => {
        invoke(json.val, [
          combine(combine(v("private/"), tag), v("/model.json")),
        ])
      })
      let policy : V = {
        let pending_item = invoke(
          prop(prop(api_bindings, "dependency_3"), "modelFromBytes"),
          [
            meta,
            wait(() => {
              invoke(bytes.val, [
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "join",
                  [root.val, v("private"), tag, v("weights.f32")],
                ),
              ])
            }),
            kernel.val,
          ],
        )
        wait(() => pending_item)
      }
      let fixtures : V = wait(() => {
        invoke(json.val, [
          combine(combine(v("private/"), tag), v("/native-fixtures.json")),
        ])
      })
      let max : V = obj([
        ("history", v(0)),
        ("goal", v(0)),
        ("action", v(0)),
        ("worldInput", v(0)),
        ("delta", v(0)),
        ("nextState", v(0)),
      ])
      for row in entries(fixtures) {
        let t : V = prop(row, "frame")
        let h : V = call(global_value("Array"), "from", [
          obj([("length", v(10))]),
          v((__value : V, i : V) => {
            let s : V = lookup(
              clip.val,
              call(global_value("Math"), "max", [
                v(0),
                combine(v(number(t) - 9.0), i),
              ]),
            )
            return invoke(
              prop(prop(api_bindings, "dependency_3"), "observation"),
              [
                s,
                call(invoke(global_value("Array"), [v(29)]), "fill", [v(0)]),
                s,
                prop(prop(meta, "contract"), "default_q"),
              ],
            )
          }),
        ])
        let g : V = invoke(prop(prop(api_bindings, "dependency_3"), "goal"), [
          clip.val,
          t,
        ])
        put(
          max,
          "history",
          call(global_value("Math"), "max", [
            prop(max, "history"),
            error_value(
              call(h, "flat", []),
              call(prop(row, "history"), "flat", []),
            ),
          ]),
        )
        |> ignore
        put(
          max,
          "goal",
          call(global_value("Math"), "max", [
            prop(max, "goal"),
            error_value(g, prop(row, "goal")),
          ]),
        )
        |> ignore
        put(
          max,
          "action",
          call(global_value("Math"), "max", [
            prop(max, "action"),
            error_value(call(policy, "action", [h, g]), prop(row, "action")),
          ]),
        )
        |> ignore
        if truthy(prop(row, "delta")) {
          let input : V = invoke(
            prop(prop(api_bindings, "dependency_3"), "worldInput"),
            [lookup(clip.val, t), prop(row, "action"), v(1)],
          )
          let d : V = call(policy, "delta", [input])
          put(
            max,
            "worldInput",
            call(global_value("Math"), "max", [
              prop(max, "worldInput"),
              error_value(input, prop(row, "worldInput")),
            ]),
          )
          |> ignore
          put(
            max,
            "delta",
            call(global_value("Math"), "max", [
              prop(max, "delta"),
              error_value(d, prop(row, "delta")),
            ]),
          )
          |> ignore
          put(
            max,
            "nextState",
            call(global_value("Math"), "max", [
              prop(max, "nextState"),
              error_value(
                invoke(prop(prop(api_bindings, "dependency_3"), "flatten"), [
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "integrate"),
                    [lookup(clip.val, t), d],
                  ),
                ]),
                prop(row, "nextState"),
              ),
            ]),
          )
          |> ignore
        }
      }
      call(global_value("console"), "log", [
        call(global_value("JSON"), "stringify", [
          obj([
            ("iteration", prop(meta, "iteration")),
            ("fixtures", prop(fixtures, "length")),
            ("max_absolute_differences", max),
          ]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_2"), "default"), "ok", [
        then_value(
          then_value(v(number(prop(max, "history")) < 1.0e-7), () => {
            v(number(prop(max, "goal")) < 1.0e-7)
          }),
          () => v(number(prop(max, "worldInput")) < 0.0001),
        ),
        v("observation, preview or dynamics preprocessing mismatch"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_2"), "default"), "ok", [
        then_value(
          then_value(v(number(prop(max, "action")) <= 0.04), () => {
            v(number(prop(max, "delta")) <= 0.05)
          }),
          () => v(number(prop(max, "nextState")) <= 0.05),
        ),
        v("browser BF16 forward deviated from native"),
      ])
      |> ignore
    }
    obj([])
  })
}
