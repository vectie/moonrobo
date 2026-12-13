///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  exists,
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
  then_value,
}

///|
let api_bindings : V = obj([])

///|
let json : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  json.val = v((p : V) => {
    call(global_value("JSON"), "parse", [
      invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
        make(global_value("URL"), [
          combine(v("../public/heldout/"), p),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
      ]),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "frozen 14k IK trials reconcile to the published 40 pairs and common windows",
    ),
    v(() => {
      let report : V = invoke(json.val, [v("arm-ik/results.json")])
      let panel : V = invoke(json.val, [v("tracks/manifest.json")])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "panel_sha256"),
        prop(panel, "panel_sha256"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(report, "clips"), "length"),
        v(40),
      ])
      |> ignore
      for element_681 in entries(call(prop(report, "clips"), "entries", [])) {
        let group_681 : V = element_681
        let i : V = opt(group_681, "0")
        let c : V = opt(group_681, "1")
        let p : V = lookup(prop(panel, "clips"), i)
        let v_value : V = prop(c, "variants")
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(c, "id"),
          prop(p, "id"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          call(v_value, "map", [v((x : V) => prop(x, "mode"))]),
          prop(prop(api_bindings, "dependency_4"), "modes"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(lookup(v_value, v(0)), "physical_sha256"),
          prop(prop(p, "e1"), "sha256"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(lookup(v_value, v(0)), "normalized_return"),
          prop(prop(p, "e1"), "score"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(c, "shared_steps"),
          call(
            global_value("Math"),
            "min",
            spread([
              sequence([prop(prop(p, "g1"), "steps")]),
              v(
                call(global_value("Array"), "from", [
                  call(v_value, "map", [v((x : V) => prop(x, "steps"))]),
                ]),
              ),
            ]).cast(),
          ),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(call(v_value, "at", [v(-1.0)]), "reference_feet"),
          prop(lookup(v_value, v(0)), "reference_feet"),
        ])
        |> ignore
        let bytes : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "readFileSync"),
          [
            make(global_value("URL"), [
              combine(
                combine(v("../public/heldout/orientation/"), i),
                v(".f32"),
              ),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
          ],
        )
        let raw_value : V = make(global_value("Float32Array"), [
          prop(bytes, "buffer"),
          prop(bytes, "byteOffset"),
          v(number(prop(bytes, "byteLength")) / 4.0),
        ])
        let sum : V = sequence([v(0), v(0), v(0)])
        let e0 : V = lookup(
          invoke(prop(prop(api_bindings, "dependency_3"), "frameErrors"), [
            raw_value,
            v(0),
          ]),
          v(0),
        )
        for
          element_1322 in entries(call(sequence([v(9), v(12)]), "entries", [])) {
          let group_1322 : V = element_1322
          let k : V = opt(group_1322, "0")
          let b : V = opt(group_1322, "1")
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(
                    number(lookup(e0, b)) *
                    number(prop(prop(api_bindings, "dependency_3"), "radToDeg")) -
                    number(
                      lookup(prop(lookup(v_value, v(0)), "elbow_zero_deg"), k),
                    ),
                  ),
                ]),
              ) <
              0.0001,
            ),
          ])
          |> ignore
        }
        for f = v(1)
            truthy(v(number(f) <= number(prop(c, "shared_steps"))))
            f = v(number(f) + 1.0) {
          let channels : V = invoke(
            prop(prop(api_bindings, "dependency_3"), "frameErrors"),
            [raw_value, f],
          )
          for k = v(0); truthy(v(number(k) < 3.0)); k = v(number(k) + 1.0) {
            put(
              sum,
              string(k),
              combine(
                lookup(sum, k),
                v(
                  number(
                    call(global_value("Math"), "pow", [
                      lookup(lookup(channels, k), v(11)),
                      v(2),
                    ]),
                  ) /
                  number(prop(c, "shared_steps")),
                ),
              ),
            )
            |> ignore
          }
        }
        call(sum, "forEach", [
          v((x : V, k : V) => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(
                      number(x) -
                      number(
                        lookup(
                          prop(lookup(v_value, v(0)), "right_shoulder_mse_rad2"),
                          k,
                        ),
                      ),
                    ),
                  ]),
                ) <
                0.000001,
              ),
            ])
          }),
        ])
        |> ignore
        for r in entries(v_value) {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(r, "physical_feet"), "samples"),
            prop(prop(lookup(v_value, v(0)), "physical_feet"), "samples"),
          ])
          |> ignore
          for
            f in entries(
              sequence([
                prop(r, "reference_feet"),
                prop(r, "physical_feet"),
                prop(r, "whole_physical_feet"),
              ]),
            ) {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              then_value(
                then_value(
                  v(number(prop(f, "touching")) <= number(prop(f, "near"))),
                  () => {
                    v(
                      number(combine(prop(f, "near"), prop(f, "lifted"))) <=
                      number(prop(f, "samples")),
                    )
                  },
                ),
                () => {
                  v(number(prop(f, "slip_samples")) <= number(prop(f, "near")))
                },
              ),
            ])
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(prop(r, "right_shoulder_mse_rad2"), "every", [
              v((x : V) => {
                then_value(v(number(x) >= 0.0), () => {
                  v(
                    number(x) <=
                    number(
                      call(global_value("Math"), "pow", [
                        prop(global_value("Math"), "PI"),
                        v(2),
                      ]),
                    ),
                  )
                })
              }),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            then_value(v(number(prop(r, "steps")) > 0.0), () => {
              v(number(prop(r, "steps")) <= number(prop(c, "expected_steps")))
            }),
          ])
          |> ignore
          if truthy(prop(r, "completed")) {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(r, "steps"),
              prop(c, "expected_steps"),
            ])
            |> ignore
          }
        }
      }
      for
        bucket in entries(
          sequence([
            v("physical_feet"),
            v("whole_physical_feet"),
            v("reference_feet"),
          ]),
        ) {
        let stats : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "summarize"),
          [prop(report, "clips"), bucket],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(stats, "every", [
            v((s : V) => {
              then_value(
                then_value(v(number(prop(prop(s, "feet"), "speed")) >= 0.0), () => {
                  v(number(prop(prop(s, "feet"), "samples")) > 0.0)
                }),
                () => v(same(prop(prop(s, "angles"), "length"), v(3))),
              )
            }),
          ]),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "screened arm correction repairs the measured pair and retains the locked control elsewhere",
    ),
    v(() => {
      let report : V = invoke(json.val, [v("arm-ik/results.json")])
      let replay : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "guardedPanel"),
        [invoke(json.val, [v("tracks/manifest.json")]), report],
      )
      let refs : V = invoke(json.val, [v("arm-ik/arms-guarded/references.json")])
      let baseline : V = invoke(json.val, [v("arm-ik/original/references.json")])
      let observed : V = sequence([])
      for element_2728 in entries(call(prop(report, "clips"), "entries", [])) {
        let group_2728 : V = element_2728
        let i : V = opt(group_2728, "0")
        let c : V = opt(group_2728, "1")
        let original : V = lookup(prop(c, "variants"), v(0))
        let locked : V = lookup(prop(c, "variants"), v(4))
        let checked : V = lookup(prop(c, "variants"), v(5))
        let meta : V = lookup(prop(refs, "clips"), i)
        let repair : V = prop(meta, "arm_repair")
        let track : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "readFileSync"),
          [
            make(global_value("URL"), [
              combine(
                v("../public/heldout/arm-ik/arms-guarded/"),
                prop(prop(lookup(prop(replay, "clips"), i), "e1"), "file"),
              ),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_6"), "createHash"), [
                v("sha256"),
              ]),
              "update",
              [track],
            ),
            "digest",
            [v("hex")],
          ),
          prop(checked, "physical_sha256"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(
              invoke(prop(prop(api_bindings, "dependency_5"), "decodeTrack"), [
                call(prop(track, "buffer"), "slice", [
                  prop(track, "byteOffset"),
                  combine(prop(track, "byteOffset"), prop(track, "byteLength")),
                ]),
                prop(lookup(prop(replay, "clips"), i), "e1"),
                v(23),
              ]),
              [prop(checked, "steps")],
            ),
            "length",
          ),
          v(30),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(prop(checked, "reasons"), "every", [
            v((r : V) => call(prop(original, "reasons"), "includes", [r])),
          ]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(checked, "reference_feet"),
          prop(original, "reference_feet"),
        ])
        |> ignore
        if truthy(v(!exists(repair))) {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(checked, "reference_sha256"),
            prop(locked, "reference_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(checked, "physical_sha256"),
            prop(locked, "physical_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(checked, "normalized_return"),
            prop(locked, "normalized_return"),
          ])
          |> ignore
          continue
        }
        call(observed, "push", [prop(c, "id")]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          then_value(v(number(prop(repair, "fraction")) >= 0.0), () => {
            v(number(prop(repair, "fraction")) < 1.0)
          }),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          v(
            number(prop(prop(meta, "screen"), "maximum_self_penetration_m")) <=
            number(
              combine(
                prop(
                  prop(lookup(prop(baseline, "clips"), i), "screen"),
                  "maximum_self_penetration_m",
                ),
                v(1.0e-9),
              ),
            ),
          ),
        ])
        |> ignore
        let traces : V = prop(c, "pair_contact_traces")
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          call(traces, "map", [v((v_value : V) => prop(v_value, "mode"))]),
          sequence([v("original"), v("arms-only"), v("arms-guarded")]),
        ])
        |> ignore
        for t in entries(traces) {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(t, "reference_m"), "length"),
            combine(prop(c, "expected_steps"), v(1)),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(t, "recorded_pose_m"), "length"),
            combine(
              prop(
                lookup(
                  prop(c, "variants"),
                  call(
                    prop(prop(api_bindings, "dependency_4"), "modes"),
                    "indexOf",
                    [prop(t, "mode")],
                  ),
                ),
                "steps",
              ),
              v(1),
            ),
          ])
          |> ignore
        }
        let former : V = lookup(traces, v(1))
        let fixed : V = lookup(traces, v(2))
        let frame : V = prop(former, "peak_frame_before_repair")
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          v(
            number(
              call(global_value("Math"), "abs", [
                v(
                  number(lookup(prop(former, "reference_m"), frame)) -
                  number(prop(repair, "initial_peak_m")),
                ),
              ]),
            ) <
            1.0e-8,
          ),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          v(
            number(lookup(prop(fixed, "reference_m"), frame)) <
            number(lookup(prop(former, "reference_m"), frame)),
          ),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          v(
            number(
              call(
                global_value("Math"),
                "max",
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      prop(fixed, "reference_m"),
                    ]),
                  ),
                ]).cast(),
              ),
            ) <=
            number(
              combine(
                call(
                  global_value("Math"),
                  "max",
                  spread([
                    v(
                      call(global_value("Array"), "from", [
                        prop(lookup(traces, v(0)), "reference_m"),
                      ]),
                    ),
                  ]).cast(),
                ),
                v(1.0e-9),
              ),
            ),
          ),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(prop(repair, "attempts"), "some", [
            v((a : V) => {
              then_value(
                v(
                  number(prop(a, "peak_m")) <=
                  number(combine(prop(repair, "baseline_peak_m"), v(1.0e-9))),
                ),
                () => v(number(prop(a, "pair_excess_m")) > 1.0e-9),
              )
            }),
          ]),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        observed,
        sequence([v("dance/J_ShortDance14_Disco")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
