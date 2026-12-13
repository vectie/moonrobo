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
  entries,
  spread,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let root : Ref[V] = Ref(undef())

///|
let read : Ref[V] = Ref(undef())

///|
let json : Ref[V] = Ref(undef())

///|
let panel : Ref[V] = Ref(undef())

///|
let kernel : Ref[V] = Ref(undef())

///|
let packs : Ref[V] = Ref(undef())

///|
let xml : Ref[V] = Ref(undef())

///|
let m : Ref[V] = Ref(undef())

///|
let sim : Ref[V] = Ref(undef())

///|
let mapping : Ref[V] = Ref(undef())

///|
let rows : Ref[V] = Ref(undef())

///|
let summary : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    root.val = lookup(prop(global_value("process"), "argv"), v(2))
    if truthy(v(!truthy(root.val))) {
      return throw_value(
        invoke(global_value("Error"), [v("Provide the local G1 bundle root")]),
      )
    }
    read.val = v((rel : V) => {
      promise(() => {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "readFile", [
          call(prop(prop(api_bindings, "dependency_1"), "default"), "join", [
            root.val,
            rel,
          ]),
        ])
      })
    })
    json.val = v((rel : V) => {
      promise(() => {
        call(global_value("JSON"), "parse", [
          wait(() => invoke(read.val, [rel])),
        ])
      })
    })
    panel.val = call(global_value("JSON"), "parse", [
      wait(() => {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "readFile", [
          make(global_value("URL"), [
            v("../public/g1/panel.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
        ])
      }),
    ])
    kernel.val = {
      let pending_item = call(global_value("WebAssembly"), "compile", [
        wait(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "readFile",
            [
              make(global_value("URL"), [
                v("./dense.wasm"),
                prop(prop(api_bindings, "meta"), "url"),
              ]),
            ],
          )
        }),
      ])
      wait(() => pending_item)
    }
    packs.val = obj([])
    for tag in entries(sequence([v("early"), v("final")])) {
      let m : V = wait(() => {
        invoke(json.val, [
          combine(combine(v("private/"), tag), v("/model.json")),
        ])
      })
      let weights : V = wait(() => {
        invoke(read.val, [
          combine(combine(v("private/"), tag), v("/weights.f32")),
        ])
      })
      put(
        packs.val,
        string(tag),
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "modelFromBytes"), [
            m,
            prop(call(global_value("Uint8Array"), "from", [weights]), "buffer"),
            kernel.val,
          ])
        }),
      )
      |> ignore
    }
    xml.val = wait(() => invoke(read.val, [v("source/g1/scene.xml")]))
    call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_4"), "digest"), [xml.val])
      }),
      prop(prop(prop(packs.val, "final"), "meta"), "sceneSha256"),
    ])
    |> ignore
    m.val = invoke(prop(prop(api_bindings, "dependency_3"), "dynamics"), [
      call(xml.val, "toString", []),
    ])
    call(m.val, "attach", [
      make(global_value("Map"), [
        {
          let pending_item = call(global_value("Promise"), "all", [
            call(
              sequence(
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      make(global_value("Set"), [prop(m.val, "colliders")]),
                    ]),
                  ),
                ]).cast(),
              ),
              "map",
              [
                v((file : V) => {
                  promise(() => {
                    sequence([
                      file,
                      wait(() => {
                        invoke(read.val, [combine(v("source/g1/"), file)])
                      }),
                    ])
                  })
                }),
              ],
            ),
          ])
          wait(() => pending_item)
        },
      ]),
    ])
    |> ignore
    sim.val = make(prop(prop(api_bindings, "dependency_5"), "Simulation"), [
      m.val,
      prop(packs.val, "final"),
      prop(packs.val, "final"),
    ])
    put(sim.val, "prediction", v(false)) |> ignore
    mapping.val = wait(() => invoke(json.val, [v("source/panel-sources.json")]))
    rows.val = sequence([])
    call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
      prop(mapping.val, "length"),
      prop(prop(panel.val, "per_clip"), "length"),
    ])
    |> ignore
    let attempted = wrap_async(() => {
      for
        element_1588 in entries(
          call(prop(panel.val, "per_clip"), "entries", []),
        ) {
        let group_1588 : V = element_1588
        let i : V = opt(group_1588, "0")
        let metric : V = opt(group_1588, "1")
        let group_1641 : V = lookup(mapping.val, i)
        let key : V = prop(group_1641, "key")
        let idx : V = prop(group_1641, "i")
        let file : V = combine(
          combine(
            combine(
              combine(v("source/clips/"), call(key, "slice", [v(0), v(2)])),
              v("/"),
            ),
            key,
          ),
          v(".f64"),
        )
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          idx,
          prop(metric, "index"),
        ])
        |> ignore
        let bytes : V = wait(() => invoke(read.val, [file]))
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "digest"), [bytes])
          }),
          prop(
            wait(() => invoke(json.val, [combine(file, v(".json"))])),
            "state_sha256",
          ),
        ])
        |> ignore
        let f : V = make(global_value("Float64Array"), [
          prop(call(global_value("Uint8Array"), "from", [bytes]), "buffer"),
        ])
        let clip : V = call(global_value("Array"), "from", [
          obj([("length", v(scalar(f, "length") / 76.0))]),
          v((__value : V, j : V) => {
            invoke(prop(prop(api_bindings, "dependency_4"), "frame"), [
              call(f, "subarray", [
                v(number(j) * 76.0),
                v(number(combine(j, v(1))) * 76.0),
              ]),
            ])
          }),
        ])
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          v(scalar(clip, "length") - 1.0),
          prop(metric, "expected_steps"),
        ])
        |> ignore
        let row : V = obj([
          ("index", idx),
          ("name", prop(metric, "clip")),
          ("expected_steps", prop(metric, "expected_steps")),
        ])
        for tag in entries(sequence([v("early"), v("final")])) {
          put(sim.val, "policy", lookup(packs.val, tag)) |> ignore
          call(sim.val, "reset", [clip]) |> ignore
          while truthy(v(!truthy(prop(sim.val, "end")))) {
            call(sim.val, "step", []) |> ignore
          }
          put(
            row,
            string(tag),
            obj([
              ("browser_steps", prop(sim.val, "i")),
              (
                "browser_failed",
                v(!same(prop(sim.val, "end"), v("Motion complete"))),
              ),
              ("apic_steps", lookup(metric, combine(tag, v("_steps")))),
              ("apic_failed", lookup(metric, combine(tag, v("_failed")))),
            ]),
          )
          |> ignore
        }
        call(rows.val, "push", [row]) |> ignore
        call(global_value("console"), "error", [
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(combine(i, v(1)), v("/40 ")),
                    prop(row, "name"),
                  ),
                  v(" "),
                ),
                prop(prop(row, "final"), "browser_steps"),
              ),
              v("/"),
            ),
            prop(row, "expected_steps"),
          ),
        ])
        |> ignore
      }
      fallthrough
    })
    call(sim.val, "dispose", []) |> ignore
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => return throw_value(thrown)
    }
    summary.val = call(global_value("Object"), "fromEntries", [
      call(sequence([v("early"), v("final")]), "map", [
        v((tag : V) => {
          sequence([
            tag,
            obj([
              (
                "browser_completed",
                prop(
                  call(rows.val, "filter", [
                    v((r : V) => {
                      v(!truthy(prop(lookup(r, tag), "browser_failed")))
                    }),
                  ]),
                  "length",
                ),
              ),
              (
                "apic_completed",
                prop(
                  call(rows.val, "filter", [
                    v((r : V) => v(!truthy(prop(lookup(r, tag), "apic_failed")))),
                  ]),
                  "length",
                ),
              ),
              (
                "matching_outcomes",
                prop(
                  call(rows.val, "filter", [
                    v((r : V) => {
                      v(
                        same(
                          prop(lookup(r, tag), "browser_failed"),
                          prop(lookup(r, tag), "apic_failed"),
                        ),
                      )
                    }),
                  ]),
                  "length",
                ),
              ),
            ]),
          ])
        }),
      ]),
    ])
    call(global_value("console"), "log", [
      call(global_value("JSON"), "stringify", [
        obj([
          ("format", v("moonrobo.browser-g1-physics-check.v1")),
          ("engine", prop(m.val, "engine")),
          ("mesh_colliders", prop(prop(m.val, "colliders"), "length")),
          (
            "scene_sha256",
            prop(prop(prop(packs.val, "final"), "meta"), "sceneSha256"),
          ),
          (
            "actor_source",
            lookup(
              prop(prop(prop(packs.val, "final"), "meta"), "sourceFiles"),
              v("policy.pt"),
            ),
          ),
          ("friction", v(1)),
          ("action_noise", v(0)),
          ("summary", summary.val),
          ("per_clip", rows.val),
        ]),
        absent,
        v(2),
      ]),
    ])
    |> ignore
    obj([])
  })
}
