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
  fallback,
  coalesce,
  then_value,
  optional_lookup,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let root : Ref[V] = Ref(undef())

///|
let bench : Ref[V] = Ref(undef())

///|
let json : Ref[V] = Ref(undef())

///|
let hash : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    root.val = make(global_value("URL"), [
      v("../public/heldout/"),
      prop(prop(api_bindings, "meta"), "url"),
    ])
    bench.val = make(global_value("URL"), [
      v("../testdata/heldout-benchmark/"),
      prop(prop(api_bindings, "meta"), "url"),
    ])
    json.val = v((base : V, path : V) => {
      promise(() => {
        call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              make(global_value("URL"), [path, base]),
              v("utf8"),
            ])
          }),
        ])
      })
    })
    hash.val = v((b : V) => {
      call(
        call(
          invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [b],
        ),
        "digest",
        [v("hex")],
      )
    })
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "fine-tuned E1 recordings reproduce the paired outcomes and preserve the G1 track",
      ),
      v(() => {
        promise(() => {
          let prefix : V = v("arm-ik/finetune/")
          let group_692 : V = wait(() => {
            call(global_value("Promise"), "all", [
              call(
                sequence([
                  v("tracks/manifest.json"),
                  combine(prefix, v("result.json")),
                  combine(prefix, v("e1/poses.json")),
                  combine(prefix, v("final.json")),
                ]),
                "map",
                [v((p : V) => invoke(json.val, [root.val, p]))],
              ),
            ])
          })
          let original : V = opt(group_692, "0")
          let scores : V = opt(group_692, "1")
          let poses : V = opt(group_692, "2")
          let evaluation : V = opt(group_692, "3")
          let panel : V = @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "fineTunedPanel"), [
              original, scores, poses,
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(prop(panel, "robots"), "e1"), "actor_sha256"),
              prop(evaluation, "actor_archive_sha256"),
            ])
          })
          |> ignore
          for element_1031 in entries(call(prop(panel, "clips"), "entries", [])) {
            let group_1031 : V = element_1031
            let i : V = opt(group_1031, "0")
            let clip : V = opt(group_1031, "1")
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(clip, "g1"),
                  prop(lookup(prop(original, "clips"), i), "g1"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(prop(clip, "e1"), "score"),
                  prop(
                    lookup(prop(evaluation, "per_clip"), i),
                    "normalized_return",
                  ),
                ],
              )
            })
            |> ignore
            let bytes : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                make(global_value("URL"), [
                  combine(prefix, prop(prop(clip, "e1"), "file")),
                  root.val,
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [invoke(hash.val, [bytes]), prop(prop(clip, "e1"), "sha256")],
              )
            })
            |> ignore
            let at : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "decodeTrack"), [
                call(prop(bytes, "buffer"), "slice", [
                  prop(bytes, "byteOffset"),
                  combine(prop(bytes, "byteOffset"), prop(bytes, "byteLength")),
                ]),
                prop(clip, "e1"),
                prop(
                  prop(prop(prop(panel, "robots"), "e1"), "joints"),
                  "length",
                ),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "deepEqual",
                [
                  invoke(at, [combine(prop(prop(clip, "e1"), "steps"), v(1))]),
                  invoke(at, [prop(prop(clip, "e1"), "steps")]),
                ],
              )
            })
            |> ignore
          }
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "throws",
              [
                v(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "fineTunedPanel"),
                    [
                      original,
                      scores,
                      merge([
                        obj([]),
                        poses,
                        obj([
                          (
                            "clips",
                            call(prop(poses, "clips"), "toReversed", []),
                          ),
                        ]),
                      ]),
                    ],
                  )
                }),
              ],
            )
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "all 80 physical tracks match the benchmark and freeze on the recorded final pose",
      ),
      v(() => {
        promise(() => {
          let panel : V = {
            let arguments : FixedArray[V] = [
              wait(() => invoke(json.val, [root.val, v("tracks/manifest.json")])),
            ]
            @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_4"), "validatePanel"),
                arguments,
              )
            })
          }
          for
            robot in entries(prop(prop(api_bindings, "dependency_4"), "robots")) {
            let report : V = wait(() => {
              invoke(json.val, [bench.val, combine(robot, v(".json"))])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(report, "actor_archive_sha256"),
                  prop(lookup(prop(panel, "robots"), robot), "actor_sha256"),
                ],
              )
            })
            |> ignore
            let scores : V = @host.checked(() => {
              make(global_value("Map"), [
                call(prop(report, "per_clip"), "map", [
                  v((c : V) => sequence([prop(c, "clip_id"), c])),
                ]),
              ])
            })
            for clip in entries(prop(panel, "clips")) {
              let meta : V = lookup(clip, robot)
              let ref_value : V = @host.checked(() => {
                call(scores, "get", [prop(clip, "id")])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(meta, "steps"), prop(ref_value, "executed_steps")],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(meta, "score"), prop(ref_value, "normalized_return")],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(meta, "termination_frame"),
                    coalesce(
                      optional_lookup(
                        prop(ref_value, "termination_frame"),
                        v(0),
                      ),
                      () => absent,
                    ),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(meta, "completed"),
                    prop(ref_value, "completed_full_duration"),
                  ],
                )
              })
              |> ignore
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  make(global_value("URL"), [
                    combine(v("tracks/"), prop(meta, "file")),
                    root.val,
                  ]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [invoke(hash.val, [bytes]), prop(meta, "sha256")],
                )
              })
              |> ignore
              let pose : V = @host.checked(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "decodeTrack"),
                  [
                    call(prop(bytes, "buffer"), "slice", [
                      prop(bytes, "byteOffset"),
                      combine(
                        prop(bytes, "byteOffset"),
                        prop(bytes, "byteLength"),
                      ),
                    ]),
                    meta,
                    prop(
                      prop(lookup(prop(panel, "robots"), robot), "joints"),
                      "length",
                    ),
                  ],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "deepEqual",
                  [
                    invoke(pose, [combine(prop(meta, "steps"), v(1))]),
                    invoke(pose, [prop(meta, "steps")]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "notDeepEqual",
                  [invoke(pose, [v(0)]), invoke(pose, [prop(meta, "steps")])],
                )
              })
              |> ignore
              for
                n in entries(
                  sequence([
                    v(0),
                    call(global_value("Math"), "floor", [
                      v(number(prop(meta, "steps")) / 2.0),
                    ]),
                    prop(meta, "steps"),
                  ]),
                ) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "ok",
                    [
                      v(
                        number(
                          call(global_value("Math"), "abs", [
                            v(
                              number(
                                call(
                                  global_value("Math"),
                                  "hypot",
                                  spread([
                                    v(
                                      call(global_value("Array"), "from", [
                                        call(invoke(pose, [n]), "subarray", [
                                          v(3),
                                          v(7),
                                        ]),
                                      ]),
                                    ),
                                  ]).cast(),
                                ),
                              ) -
                              1.0,
                            ),
                          ]),
                        ) <
                        0.000002,
                      ),
                    ],
                  )
                })
                |> ignore
              }
            }
          }
          let clip : V = @host.checked(() => {
            call(prop(panel, "clips"), "find", [
              v((c : V) => v(same(prop(c, "id"), v("karate/M_Move3")))),
            ])
          })
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                sequence([
                  invoke(prop(prop(api_bindings, "dependency_4"), "frameAt"), [
                    v(636),
                    prop(clip, "g1"),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_4"), "frameAt"), [
                    v(636),
                    prop(clip, "e1"),
                  ]),
                ]),
                sequence([v(636), v(635)]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                sequence([
                  prop(prop(clip, "g1"), "steps"),
                  prop(prop(clip, "e1"), "steps"),
                  prop(clip, "expected_steps"),
                ]),
                sequence([v(1597), v(635), v(1597)]),
              ],
            )
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "all workflow time windows and reward components reproduce the frozen comparison",
      ),
      v(() => {
        promise(() => {
          let panel : V = {
            let arguments : FixedArray[V] = [
              wait(() => invoke(json.val, [root.val, v("tracks/manifest.json")])),
            ]
            @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_4"), "validatePanel"),
                arguments,
              )
            })
          }
          let wf : V = wait(() => {
            invoke(json.val, [root.val, v("workflow/manifest.json")])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(wf, "panel_sha256"),
              prop(panel, "panel_sha256"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(wf, "columns"), "length"),
              v(11),
            ])
          })
          |> ignore
          let close : V = v((x : V, y : V) => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              v(
                number(
                  call(global_value("Math"), "abs", [v(number(x) - number(y))]),
                ) <
                1.0e-7,
              ),
              combine(combine(x, v(" vs ")), y),
            ])
          })
          for element_3585 in entries(call(prop(panel, "clips"), "entries", [])) {
            let group_3585 : V = element_3585
            let i : V = opt(group_3585, "0")
            let c : V = opt(group_3585, "1")
            let d : V = lookup(prop(wf, "clips"), i)
            let common : V = @host.checked(() => {
              call(global_value("Math"), "min", [
                prop(prop(c, "g1"), "steps"),
                prop(prop(c, "e1"), "steps"),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(d, "id"), prop(c, "id")],
              )
            })
            |> ignore
            for
              robot in entries(
                prop(prop(api_bindings, "dependency_4"), "robots"),
              ) {
              let r : V = lookup(c, robot)
              let metrics : V = lookup(d, robot)
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  make(global_value("URL"), [
                    combine(v("workflow/"), prop(metrics, "file")),
                    root.val,
                  ]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [invoke(hash.val, [bytes]), prop(metrics, "sha256")],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(bytes, "length"), v(number(prop(r, "steps")) * 44.0)],
                )
              })
              |> ignore
              let terms : V = @host.checked(() => {
                call(invoke(global_value("Array"), [v(8)]), "fill", [v(0)])
              })
              let mut shared : V = v(0)
              let mut tail : V = v(0)
              for j = v(0)
                  truthy(v(number(j) < number(prop(r, "steps"))))
                  j = v(number(j) + 1.0) {
                let get_value : V = v((k : V) => {
                  call(bytes, "readFloatLE", [
                    combine(v(number(j) * 44.0), v(number(k) * 4.0)),
                  ])
                })
                let reward : V = @host.checked(() => invoke(get_value, [v(0)]))
                if truthy(v(number(j) < number(common))) {
                  @host.checked(() => {
                    shared = combine(shared, reward)
                    shared
                  })
                  |> ignore
                } else {
                  @host.checked(() => {
                    tail = combine(tail, reward)
                    tail
                  })
                  |> ignore
                }
                let z : V = @host.checked(() => invoke(get_value, [v(1)]))
                let tilt : V = @host.checked(() => invoke(get_value, [v(2)]))
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [
                      fallback(v(number(z) > 0.25), () => v(number(tilt) > 0.8)),
                      then_value(v(!truthy(prop(r, "completed"))), () => {
                        v(same(combine(j, v(1)), prop(r, "steps")))
                      }),
                    ],
                  )
                })
                |> ignore
                let mut sum : V = v(0)
                for k = v(0); truthy(v(number(k) < 8.0)); k = v(number(k) + 1.0) {
                  @host.checked(() => {
                    sum = combine(sum, invoke(get_value, [combine(k, v(3))]))
                    sum
                  })
                  |> ignore
                  if truthy(v(number(j) < number(common))) {
                    @host.checked(() => {
                      put(
                        terms,
                        string(k),
                        combine(
                          lookup(terms, k),
                          invoke(get_value, [combine(k, v(3))]),
                        ),
                      )
                    })
                    |> ignore
                  }
                }
                @host.checked(() => invoke(close, [sum, reward])) |> ignore
              }
              let full : V = v(number(prop(c, "expected_steps")) * 0.1)
              @host.checked(() => {
                invoke(close, [
                  v(number(shared) / number(full)),
                  prop(metrics, "shared"),
                ])
              })
              |> ignore
              @host.checked(() => {
                invoke(close, [
                  v(number(tail) / number(full)),
                  prop(metrics, "tail"),
                ])
              })
              |> ignore
              @host.checked(() => {
                invoke(close, [
                  v(number(combine(shared, tail)) / number(full)),
                  prop(r, "score"),
                ])
              })
              |> ignore
              @host.checked(() => {
                call(terms, "forEach", [
                  v((v_value : V, k : V) => {
                    invoke(close, [
                      v(number(v_value) / number(full)),
                      lookup(prop(metrics, "shared_terms"), k),
                    ])
                  }),
                ])
              })
              |> ignore
            }
          }
          undef()
        })
      }),
    ])
    |> ignore
    obj([])
  })
}
