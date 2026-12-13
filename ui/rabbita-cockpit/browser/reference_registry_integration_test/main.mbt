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
  then_value,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let host : Ref[V] = Ref(undef())

///|
fn check_review(evidence : V) -> V {
  let group_568 : V = evidence
  let report : V = prop(group_568, "report")
  let context : V = prop(group_568, "reference_context")
  call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
    prop(context, "status"),
    v("bound"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
    prop(prop(context, "training_ids"), "length"),
    v(9),
  ])
  |> ignore
  for
    element_718 in entries(
      call(prop(prop(report, "candidate"), "trials"), "entries", []),
    ) {
    let group_718 : V = element_718
    let i : V = opt(group_718, "0")
    let trial : V = opt(group_718, "1")
    let draft : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "reviewDraft"),
      [
        evidence,
        absent,
        i,
        invoke(
          prop(prop(api_bindings, "dependency_2"), "learningTrialQuality"),
          [report, trial],
        ),
      ],
    )
    call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
      prop(draft, "comparison"),
      v("provisional"),
    ])
    |> ignore
    call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
      prop(draft, "unknown"),
      sequence([v("body_sha256")]),
    ])
    |> ignore
    call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
      prop(prop(draft, "plan"), "reference_sha256"),
      lookup(prop(context, "clip_hashes"), prop(trial, "case_id")),
    ])
    |> ignore
    call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
      prop(prop(prop(draft, "plan"), "baseline_context"), "clock_hz"),
      v(50),
    ])
    |> ignore
    call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
      prop(prop(draft, "difference"), "index"),
      v(0),
    ])
    |> ignore
    if truthy(prop(trial, "failed")) {
      let at : V = prop(
        lookup(prop(trial, "replay"), prop(prop(draft, "window"), "start")),
        "time_s",
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        v(
          number(prop(call(prop(trial, "replay"), "at", [v(-1.0)]), "time_s")) -
          number(at) <=
          number(combine(v(2), v(1.0e-9))),
        ),
      ])
      |> ignore
      if truthy(v(exists(prop(prop(draft, "window"), "earlier")))) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          v(
            number(prop(prop(draft, "window"), "earlier")) <
            number(prop(prop(draft, "window"), "start")),
          ),
        ])
        |> ignore
      }
    } else {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(draft, "window"),
        absent,
      ])
      |> ignore
    }
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    host.val = prop(
      prop(global_value("process"), "env"),
      "MOONROBO_REFERENCE_HOST",
    )
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "registered experiments identify their robot and both archived viewers use the same G1 model",
      ),
      obj([("skip", v(!truthy(host.val)))]),
      v(() => {
        promise(() => {
          let group_1568 : V = wait(() => {
            invoke(prop(api_bindings, "load_0"), [])
          })
          let experiments_for_robot : V = prop(
            group_1568, "experimentsForRobot",
          )
          let assert_robot_replay : V = prop(group_1568, "assertRobotReplay")
          let listing : V = {
            let pending_item = call(
              wait(() => {
                invoke(global_value("fetch"), [
                  v(string(host.val) + "/api/moondata/learning-experiments"),
                ])
              }),
              "json",
              [],
            )
            wait(() => pending_item)
          }
          let g1 : V = @host.checked(() => {
            invoke(experiments_for_robot, [listing, v("g1-simulation")])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(g1, "length"),
              prop(prop(listing, "experiments"), "length"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                invoke(experiments_for_robot, [listing, v("noetix-e1-lab-01")]),
                "length",
              ),
              v(0),
            ])
          })
          |> ignore
          let hashes : V = @host.checked(() => make(global_value("Set"), []))
          for id in entries(prop(listing, "replay_experiment_ids")) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  lookup(prop(listing, "experiment_robot_ids"), id),
                  v("g1-simulation"),
                ],
              )
            })
            |> ignore
            let replay : V = {
              let arguments : FixedArray[V] = [
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "validatePoseReplay"),
                  [
                    {
                      let pending_item = call(
                        wait(() => {
                          invoke(global_value("fetch"), [
                            v(
                              string(host.val) +
                              "/api/moondata/learning-experiments/" +
                              string(id) +
                              "/replay",
                            ),
                          ])
                        }),
                        "json",
                        [],
                      )
                      wait(() => pending_item)
                    },
                  ],
                ),
                v("g1-simulation"),
              ]
              @host.checked(() => invoke(assert_robot_replay, arguments))
            }
            @host.checked(() => {
              call(hashes, "add", [prop(prop(replay, "model"), "sha256")])
            })
            |> ignore
          }
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(hashes, "size"),
              v(1),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "native replay JSON opens with root None omitted and a sealed mesh per replay resolves",
      ),
      obj([("skip", v(!truthy(host.val)))]),
      v(() => {
        promise(() => {
          let listing : V = {
            let pending_item = call(
              wait(() => {
                invoke(global_value("fetch"), [
                  v(string(host.val) + "/api/moondata/learning-experiments"),
                ])
              }),
              "json",
              [],
            )
            wait(() => pending_item)
          }
          for id in entries(prop(listing, "replay_experiment_ids")) {
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v(
                  string(host.val) +
                  "/api/moondata/learning-experiments/" +
                  string(id) +
                  "/replay",
                ),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(response, "ok"), v(true)],
              )
            })
            |> ignore
            let replay : V = {
              let arguments : FixedArray[V] = [
                wait(() => call(response, "json", [])),
              ]
              @host.checked(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "validatePoseReplay"),
                  arguments,
                )
              })
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(replay, "experiment_id"), id],
              )
            })
            |> ignore
            for clip in entries(prop(replay, "clips")) {
              let sampler : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_3"),
                    "createReplaySampler",
                  ),
                  [clip],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "ok",
                  [
                    v(
                      scalar(
                        call(sampler, "sample", [prop(sampler, "startTime")]),
                        "length",
                      ) >
                      0.0,
                    ),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "ok",
                  [
                    v(
                      scalar(
                        call(sampler, "sample", [prop(sampler, "endTime")]),
                        "length",
                      ) >
                      0.0,
                    ),
                  ],
                )
              })
              |> ignore
            }
            let mesh : V = @host.checked(() => {
              prop(
                call(prop(prop(replay, "model"), "visuals"), "find", [
                  v((value : V) => {
                    v(same(prop(prop(value, "geometry"), "kind"), v("mesh")))
                  }),
                ]),
                "geometry",
              )
            })
            let asset : V = wait(() => {
              invoke(global_value("fetch"), [
                v(
                  string(host.val) +
                  "/api/moondata/learning-experiments/" +
                  string(id) +
                  "/replay-assets/" +
                  string(prop(mesh, "sha256")),
                ),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(asset, "ok"), v(true)],
              )
            })
            |> ignore
            let group_3266 : V = wait(() => {
              invoke(prop(api_bindings, "load_1"), [])
            })
            let create_hash : V = prop(group_3266, "createHash")
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(
                call(invoke(create_hash, [v("sha256")]), "update", [
                  make(global_value("Uint8Array"), [
                    wait(() => call(asset, "arrayBuffer", [])),
                  ]),
                ]),
                "digest",
                [v("hex")],
              ),
              prop(mesh, "sha256"),
            ])
            |> ignore
          }
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "registered reference experiments pair all origins and retain full planned curves through the live API",
      ),
      obj([("skip", v(!truthy(host.val)))]),
      v(() => {
        promise(() => {
          for
            id in entries(
              sequence([
                v("reference-joint-initialization"),
                v("reference-feedforward-initialization"),
              ]),
            ) {
            for seed in entries(sequence([v(0), v(1), v(2)])) {
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v(
                    string(host.val) +
                    "/api/moondata/learning-experiments/" +
                    string(id) +
                    "/physics/" +
                    string(seed),
                  ),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(response, "ok"), v(true)],
                )
              })
              |> ignore
              let evidence : V = {
                let arguments : FixedArray[V] = [
                  wait(() => call(response, "json", [])),
                  id,
                  seed,
                ]
                @host.checked(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_2"),
                      "inspectLearningPhysics",
                    ),
                    arguments,
                  )
                })
              }
              @host.checked(() => check_review(evidence)) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(
                      prop(
                        prop(prop(evidence, "report"), "candidate"),
                        "trials",
                      ),
                      "length",
                    ),
                    v(27),
                  ],
                )
              })
              |> ignore
              let cells : V = @host.checked(() => make(global_value("Set"), []))
              for i = v(0); truthy(v(number(i) < 27.0)); i = v(number(i) + 1.0) {
                let pair : V = @host.checked(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_2"),
                      "pairLearningTrial",
                    ),
                    [prop(evidence, "report"), i],
                  )
                })
                let trial : V = prop(pair, "candidate")
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "ok",
                    [prop(pair, "baseline")],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [
                      prop(prop(pair, "baseline"), "reference_start_step"),
                      prop(trial, "reference_start_step"),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [
                      prop(trial, "requested_seconds"),
                      v(
                        30.0 -
                        number(prop(trial, "reference_start_step")) * 0.02,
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
                      prop(prop(trial, "reference_replay"), "length"),
                      call(global_value("Math"), "round", [
                        v(number(prop(trial, "requested_seconds")) / 0.02),
                      ]),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(cells, "add", [
                    v(
                      string(prop(trial, "case_id")) +
                      ":" +
                      string(prop(trial, "reference_start_step")),
                    ),
                  ])
                })
                |> ignore
                let svg : V = @host.checked(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "learningTraceSVG"),
                    [pair, v("root_height_m"), v("Root height"), v(0)],
                  )
                })
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "match",
                    [
                      svg,
                      make(global_value("RegExp"), [v("le-reference"), v("")]),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "doesNotMatch",
                    [
                      svg,
                      make(global_value("RegExp"), [v("NaN|Infinity"), v("")]),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "ok",
                    [
                      call(prop(trial, "replay"), "every", [
                        v((frame : V) => {
                          call(global_value("Number"), "isFinite", [
                            prop(frame, "body_position_error_m"),
                          ])
                        }),
                      ]),
                    ],
                  )
                })
                |> ignore
              }
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(cells, "size"), v(27)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(evidence, "physical_execution_allowed"), v(false)],
                )
              })
              |> ignore
            }
          }
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "registered reset/state-origin policies keep partial trial passes separate from policy qualification",
      ),
      obj([("skip", v(!truthy(host.val)))]),
      v(() => {
        promise(() => {
          for
            id in entries(
              sequence([
                v("reference-reset-origin"),
                v("reference-trajectory-origin"),
              ]),
            ) {
            for seed in entries(sequence([v(0), v(1), v(2)])) {
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v(
                    string(host.val) +
                    "/api/moondata/learning-experiments/" +
                    string(id) +
                    "/physics/" +
                    string(seed),
                  ),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(response, "ok"), v(true)],
                )
              })
              |> ignore
              let evidence : V = {
                let arguments : FixedArray[V] = [
                  wait(() => call(response, "json", [])),
                  id,
                  seed,
                ]
                @host.checked(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_2"),
                      "inspectLearningPhysics",
                    ),
                    arguments,
                  )
                })
              }
              @host.checked(() => check_review(evidence)) |> ignore
              let trials : V = prop(
                prop(prop(evidence, "report"), "candidate"),
                "trials",
              )
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(trials, "length"), v(27)],
                )
              })
              |> ignore
              let passing : V = @host.checked(() => {
                call(trials, "filter", [
                  v((trial : V) => {
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_2"),
                          "learningTrialQuality",
                        ),
                        [prop(evidence, "report"), trial],
                      ),
                      "passed",
                    )
                  }),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(passing, "length"),
                    if truthy(
                        then_value(
                          v(same(id, v("reference-trajectory-origin"))),
                          () => v(same(seed, v(2))),
                        ),
                      ) {
                      v(2)
                    } else {
                      v(0)
                    },
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(
                      prop(
                        prop(prop(evidence, "report"), "candidate"),
                        "quality",
                      ),
                      "quality_passed",
                    ),
                    v(false),
                  ],
                )
              })
              |> ignore
              for trial in entries(passing) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [prop(trial, "reference_start_step"), v(1000)],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [prop(trial, "requested_seconds"), v(10)],
                  )
                })
                |> ignore
              }
              for i = v(0); truthy(v(number(i) < 27.0)); i = v(number(i) + 1.0) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "ok",
                    [
                      prop(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_2"),
                            "pairLearningTrial",
                          ),
                          [prop(evidence, "report"), i],
                        ),
                        "baseline",
                      ),
                    ],
                  )
                })
                |> ignore
              }
              if truthy(v(same(id, v("reference-trajectory-origin")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "match",
                    [
                      prop(prop(evidence, "report"), "baseline_role"),
                      make(global_value("RegExp"), [
                        v("reset-only trained"),
                        v(""),
                      ]),
                    ],
                  )
                })
                |> ignore
              }
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "ok",
                  [
                    call(trials, "every", [
                      v((trial : V) => {
                        call(prop(trial, "replay"), "every", [
                          v((frame : V) => {
                            call(global_value("Number"), "isFinite", [
                              prop(frame, "root_orientation_error_rad"),
                            ])
                          }),
                        ])
                      }),
                    ]),
                  ],
                )
              })
              |> ignore
            }
          }
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "registered six-cycle replay comparison keeps full-duration passes and inaccurate completions distinct",
      ),
      obj([("skip", v(!truthy(host.val)))]),
      v(() => {
        promise(() => {
          let expected : V = obj([
            ("reference-recent-replay", sequence([v(0), v(5), v(0)])),
            ("reference-anchor-replay", sequence([v(3), v(9), v(0)])),
          ])
          let sources : V = obj([])
          let recent : V = obj([])
          for
            element_6542 in entries(
              call(global_value("Object"), "entries", [expected]),
            ) {
            let group_6542 : V = element_6542
            let id : V = opt(group_6542, "0")
            let counts : V = opt(group_6542, "1")
            for seed in entries(sequence([v(0), v(1), v(2)])) {
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v(
                    string(host.val) +
                    "/api/moondata/learning-experiments/" +
                    string(id) +
                    "/physics/" +
                    string(seed),
                  ),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(response, "ok"), v(true)],
                )
              })
              |> ignore
              let evidence : V = {
                let arguments : FixedArray[V] = [
                  wait(() => call(response, "json", [])),
                  id,
                  seed,
                ]
                @host.checked(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_2"),
                      "inspectLearningPhysics",
                    ),
                    arguments,
                  )
                })
              }
              @host.checked(() => check_review(evidence)) |> ignore
              let report : V = prop(evidence, "report")
              let trials : V = prop(prop(report, "candidate"), "trials")
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(trials, "length"), v(27)],
                )
              })
              |> ignore
              let passing : V = @host.checked(() => {
                call(trials, "filter", [
                  v((trial : V) => {
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_2"),
                          "learningTrialQuality",
                        ),
                        [report, trial],
                      ),
                      "passed",
                    )
                  }),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(passing, "length"), lookup(counts, seed)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(
                      prop(prop(report, "candidate"), "quality"),
                      "quality_passed",
                    ),
                    v(false),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(prop(report, "training"), "cycles"), v(6)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(
                      prop(report, "training"),
                      "model_replay_window_capacity",
                    ),
                    v(20000),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(prop(report, "training"), "physical_records_new"),
                    v(324),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(prop(report, "training"), "physical_records_reused"),
                    v(603),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(evidence, "physical_execution_allowed"), v(false)],
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  sources,
                  string(id),
                  prop(prop(report, "training"), "source_study_sha256"),
                )
              })
              |> ignore
              for i = v(0); truthy(v(number(i) < 27.0)); i = v(number(i) + 1.0) {
                let pair : V = @host.checked(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_2"),
                      "pairLearningTrial",
                    ),
                    [report, i],
                  )
                })
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "ok",
                    [prop(pair, "baseline")],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [
                      prop(prop(pair, "baseline"), "reference_start_step"),
                      prop(prop(pair, "candidate"), "reference_start_step"),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [
                      prop(
                        prop(prop(pair, "candidate"), "reference_replay"),
                        "length",
                      ),
                      call(global_value("Math"), "round", [
                        v(
                          number(
                            prop(prop(pair, "candidate"), "requested_seconds"),
                          ) /
                          0.02,
                        ),
                      ]),
                    ],
                  )
                })
                |> ignore
              }
              if truthy(v(same(id, v("reference-anchor-replay")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "deepEqual",
                    [
                      prop(prop(report, "baseline"), "summary"),
                      prop(prop(lookup(recent, seed), "candidate"), "summary"),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "deepEqual",
                    [
                      call(prop(prop(report, "baseline"), "trials"), "map", [
                        v((t : V) => prop(t, "episode_id")),
                      ]),
                      call(
                        prop(prop(lookup(recent, seed), "candidate"), "trials"),
                        "map",
                        [v((t : V) => prop(t, "episode_id"))],
                      ),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "match",
                    [
                      prop(report, "baseline_role"),
                      make(global_value("RegExp"), [
                        v("six-cycle recent-FIFO"),
                        v(""),
                      ]),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [
                      prop(prop(report, "training"), "model_replay_mode"),
                      v("initial-anchor"),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "ok",
                    [
                      v(
                        number(
                          prop(
                            prop(report, "training"),
                            "initial_anchor_windows",
                          ),
                        ) >
                        6000.0,
                      ),
                    ],
                  )
                })
                |> ignore
                if truthy(v(same(seed, v(1)))) {
                  @host.checked(() => {
                    call(
                      prop(prop(api_bindings, "dependency_1"), "default"),
                      "equal",
                      [
                        prop(
                          call(passing, "filter", [
                            v((t : V) => {
                              then_value(
                                v(same(prop(t, "reference_start_step"), v(0))),
                                () => {
                                  v(same(prop(t, "simulated_seconds"), v(30)))
                                },
                              )
                            }),
                          ]),
                          "length",
                        ),
                        v(3),
                      ],
                    )
                  })
                  |> ignore
                }
                if truthy(v(same(seed, v(2)))) {
                  @host.checked(() => {
                    call(
                      prop(prop(api_bindings, "dependency_1"), "default"),
                      "equal",
                      [
                        prop(
                          call(trials, "filter", [
                            v((t : V) => v(!truthy(prop(t, "failed")))),
                          ]),
                          "length",
                        ),
                        v(16),
                      ],
                    )
                  })
                  |> ignore
                }
              } else {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [
                      prop(prop(report, "training"), "model_replay_mode"),
                      v("recent-fifo"),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => put(recent, string(seed), report)) |> ignore
              }
            }
          }
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              lookup(sources, v("reference-recent-replay")),
              lookup(sources, v("reference-anchor-replay")),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    obj([])
  })
}
