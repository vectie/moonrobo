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
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  spread,
  fallback,
  coalesce,
  then_value,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let base : Ref[V] = Ref(undef())

///|
let file_sha : Ref[V] = Ref(undef())

///|
let json : Ref[V] = Ref(undef())

///|
fn verified(path : V, sha : V) -> V {
  let b : V = invoke(prop(prop(api_bindings, "dependency_0"), "readFileSync"), [
    make(global_value("URL"), [path, base.val]),
  ])
  if truthy(
      v(
        !same(
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
                v("sha256"),
              ]),
              "update",
              [b],
            ),
            "digest",
            [v("hex")],
          ),
          sha,
        ),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [
        combine(v("Orientation input digest mismatch: "), path),
      ]),
    )
  }
  return make(global_value("Float32Array"), [
    call(prop(b, "buffer"), "slice", [
      prop(b, "byteOffset"),
      combine(prop(b, "byteOffset"), prop(b, "byteLength")),
    ]),
  ])
}

///|
fn compute() -> V {
  let geometry : V = invoke(json.val, [v("orientation/manifest.json")])
  let panel : V = invoke(json.val, [v("tracks/manifest.json")])
  let workflow : V = invoke(json.val, [v("workflow/manifest.json")])
  let tests : V = invoke(json.val, [v("orientation/controls.json")])
  if truthy(
      v(
        !truthy(
          call(sequence([panel, tests, workflow]), "every", [
            v((x : V) => {
              then_value(
                v(same(prop(x, "panel_sha256"), prop(geometry, "panel_sha256"))),
                () => v(same(prop(prop(x, "clips"), "length"), v(40))),
              )
            }),
          ]),
        ),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("Orientation specimens differ")]),
    )
  }
  let source_tests : V = invoke(json.val, [
    v("orientation/source-controls.json"),
  ])
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              fallback(
                v(
                  !same(
                    prop(source_tests, "geometry_sha256"),
                    invoke(file_sha.val, [v("orientation/manifest.json")]),
                  ),
                ),
                () => {
                  v(
                    !same(
                      prop(source_tests, "controls_sha256"),
                      invoke(file_sha.val, [v("orientation/controls.json")]),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !same(
                    prop(source_tests, "scene_sha256"),
                    prop(prop(prop(panel, "robots"), "e1"), "scene_sha256"),
                  ),
                )
              },
            ),
            () => {
              v(
                !truthy(
                  v(
                    number(prop(source_tests, "max_body_angle_discrepancy_rad")) <
                    0.00001,
                  ),
                ),
              )
            },
          ),
          () => v(!same(prop(prop(source_tests, "clips"), "length"), v(40))),
        ),
        () => v(!same(prop(prop(geometry, "clips"), "length"), v(40))),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [
        v("Source-target control provenance differs"),
      ]),
    )
  }
  let clips : V = call(prop(geometry, "clips"), "map", [
    v((c : V, i : V) => {
      let p : V = lookup(prop(panel, "clips"), i)
      let w : V = lookup(prop(workflow, "clips"), i)
      let t : V = lookup(prop(tests, "clips"), i)
      if truthy(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(v(!same(prop(c, "id"), prop(p, "id"))), () => {
                      v(!same(prop(c, "id"), prop(w, "id")))
                    }),
                    () => v(!same(prop(c, "id"), prop(t, "id"))),
                  ),
                  () => {
                    v(
                      !same(
                        prop(c, "steps"),
                        call(global_value("Math"), "min", [
                          prop(prop(p, "g1"), "steps"),
                          prop(prop(p, "e1"), "steps"),
                        ]),
                      ),
                    )
                  },
                ),
                () => {
                  v(!same(prop(c, "expected_steps"), prop(p, "expected_steps")))
                },
              ),
              () => {
                v(
                  !same(
                    prop(c, "e1_pose_sha256"),
                    prop(prop(p, "e1"), "sha256"),
                  ),
                )
              },
            ),
            () => {
              v(!same(prop(c, "g1_pose_sha256"), prop(prop(p, "g1"), "sha256")))
            },
          ),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("Orientation replay mismatch")]),
        )
      }
      let data : V = verified(
        combine(combine(v("orientation/"), i), v(".f32")),
        prop(c, "sha256"),
      )
      let metrics : V = call(global_value("Object"), "fromEntries", [
        call(sequence([v("g1"), v("e1")]), "map", [
          v((r : V) => {
            sequence([
              r,
              verified(
                combine(v("workflow/"), prop(lookup(w, r), "file")),
                prop(lookup(w, r), "sha256"),
              ),
            ])
          }),
        ]),
      ])
      let summary : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "summarizePoseStream"),
        [data, c, metrics],
      )
      if truthy(
          v(
            number(
              call(global_value("Math"), "abs", [
                v(
                  number(lookup(prop(summary, "scores"), v(3))) -
                  number(lookup(prop(summary, "scores"), v(1))) -
                  (
                    number(lookup(prop(prop(w, "g1"), "shared_terms"), v(1))) -
                    number(lookup(prop(prop(w, "e1"), "shared_terms"), v(1)))
                  ),
                ),
              ]),
            ) >
            0.000001,
          ),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("Published gap differs")]),
        )
      }
      let source : V = lookup(prop(source_tests, "clips"), i)
      if truthy(
          fallback(
            fallback(
              fallback(v(!same(prop(source, "id"), prop(p, "id"))), () => {
                v(!same(prop(source, "common"), prop(t, "common")))
              }),
              () => {
                v(
                  !same(
                    lookup(prop(source, "pose_sha256"), v(3)),
                    prop(prop(p, "e1"), "sha256"),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  prop(t, "common"),
                  call(
                    global_value("Math"),
                    "min",
                    spread([
                      sequence([prop(c, "steps")]),
                      v(call(global_value("Array"), "from", [prop(t, "steps")])),
                    ]).cast(),
                  ),
                ),
              )
            },
          ),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("Physical control window differs")]),
        )
      }
      if truthy(
          then_value(v(same(prop(t, "common"), prop(c, "steps"))), () => {
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(
                    number(lookup(prop(source, "source_scores"), v(3))) -
                    number(lookup(prop(summary, "scores"), v(2))),
                  ),
                ]),
              ) >
              1.0e-7,
            )
          }),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("Independent MuJoCo score differs")]),
        )
      }
      return merge([
        obj([]),
        c,
        obj([]),
        summary,
        obj([
          (
            "controls",
            merge([
              obj([]),
              t,
              obj([("sourceScores", prop(source, "source_scores"))]),
            ]),
          ),
        ]),
      ])
    }),
  ])
  return merge([
    obj([]),
    geometry,
    obj([("clips", clips), ("control_runs", prop(tests, "runs"))]),
  ])
}

///|
fn orientation_evidence() -> V {
  let mut cache : V = undef()
  return obj([
    ("name", v("paired-orientation-evidence")),
    (
      "resolveId",
      v((id : V) => {
        if truthy(v(same(id, v("virtual:orientation-evidence")))) {
          return combine(v("\u0000"), id)
        }
        undef()
      }),
    ),
    (
      "load",
      v((id : V) => {
        if truthy(v(same(id, v("\u0000virtual:orientation-evidence")))) {
          return combine(
            v("export default "),
            call(global_value("JSON"), "stringify", [
              {
                cache = coalesce(cache, () => compute())
                cache
              },
            ]),
          )
        }
        undef()
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  base.val = make(global_value("URL"), [
    v("../public/heldout/"),
    prop(prop(api_bindings, "meta"), "url"),
  ])
  file_sha.val = v((p : V) => {
    call(
      call(
        invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
          v("sha256"),
        ]),
        "update",
        [
          invoke(prop(prop(api_bindings, "dependency_0"), "readFileSync"), [
            make(global_value("URL"), [p, base.val]),
          ]),
        ],
      ),
      "digest",
      [v("hex")],
    )
  })
  json.val = v((p : V) => {
    call(global_value("JSON"), "parse", [
      invoke(prop(prop(api_bindings, "dependency_0"), "readFileSync"), [
        make(global_value("URL"), [p, base.val]),
      ]),
    ])
  })
  obj([("orientationEvidence", v(orientation_evidence))])
}
