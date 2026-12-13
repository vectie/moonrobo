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
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  optional_invoke,
  optional_lookup,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let escape : Ref[V] = Ref(undef())

///|
let number_value : Ref[V] = Ref(undef())

///|
let trial_key : Ref[V] = Ref(undef())

///|
let followups : Ref[V] = Ref(undef())

///|
let missing_trial : Ref[V] = Ref(undef())

///|
let origin_label : Ref[V] = Ref(undef())

///|
let quality_labels : Ref[V] = Ref(undef())

///|
fn learning_trial_quality(report : V, trial : V) -> V {
  let limits : V = opt(
    prop(report, "tracking_quality_target"),
    "maximum_per_trial",
  )
  if truthy(
      fallback(
        v(
          !same(
            opt(prop(report, "evaluation_protocol"), "kind"),
            v("reference-remainder"),
          ),
        ),
        () => v(!truthy(limits)),
      ),
    ) {
    return absent
  }
  if truthy(
      call(
        call(
          call(global_value("Object"), "keys", [quality_labels.val]),
          "filter",
          [v((key : V) => v(!same(key, v("completion"))))],
        ),
        "some",
        [
          v((key : V) => {
            fallback(
              v(
                !truthy(
                  call(global_value("Number"), "isFinite", [lookup(limits, key)]),
                ),
              ),
              () => v(number(lookup(limits, key)) < 0.0),
            )
          }),
        ],
      ),
    ) {
    return absent
  }
  let failures : V = sequence([])
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(prop(trial, "failed"), () => {
              v(same(prop(trial, "end_reason"), v("fall")))
            }),
            () => {
              v(
                !truthy(
                  call(global_value("Number"), "isFinite", [
                    prop(trial, "requested_seconds"),
                  ]),
                ),
              )
            },
          ),
          () => {
            v(
              !truthy(
                call(global_value("Number"), "isFinite", [
                  prop(trial, "simulated_seconds"),
                ]),
              ),
            )
          },
        ),
        () => {
          v(
            number(
              call(global_value("Math"), "abs", [
                v(
                  number(prop(trial, "simulated_seconds")) -
                  number(prop(trial, "requested_seconds")),
                ),
              ]),
            ) >
            1.0e-9,
          )
        },
      ),
    ) {
    call(failures, "push", [v("completion")]) |> ignore
  }
  for element_1967 in entries(call(global_value("Object"), "entries", [limits])) {
    let group_1967 : V = element_1967
    let metric : V = opt(group_1967, "0")
    let limit : V = opt(group_1967, "1")
    if truthy(
        fallback(
          fallback(
            v(!truthy(call(global_value("Number"), "isFinite", [limit]))),
            () => {
              v(
                !truthy(
                  call(global_value("Number"), "isFinite", [
                    lookup(trial, metric),
                  ]),
                ),
              )
            },
          ),
          () => v(number(lookup(trial, metric)) > number(limit)),
        ),
      ) {
      call(failures, "push", [metric]) |> ignore
    }
  }
  return obj([
    ("passed", v(same(prop(failures, "length"), v(0)))),
    ("failures", failures),
  ])
}

///|
fn inspect_learning_experiments(payload : V) -> V {
  if truthy(
      fallback(v(!same(opt(payload, "physical_execution_allowed"), v(false))), () => {
        v(
          !truthy(
            call(global_value("Array"), "isArray", [
              prop(payload, "experiments"),
            ]),
          ),
        )
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Learning experiment list is unavailable."),
      ]),
    )
  }
  for experiment in entries(prop(payload, "experiments")) {
    if truthy(
        fallback(
          fallback(
            v(
              !same(
                prop(experiment, "format"),
                v("moonrobo.learning-experiment.v1"),
              ),
            ),
            () => {
              v(!same(prop(experiment, "physical_execution_allowed"), v(false)))
            },
          ),
          () => {
            v(
              !truthy(
                call(global_value("Array"), "isArray", [
                  prop(experiment, "candidates"),
                ]),
              ),
            )
          },
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [v("Unsupported experiment summary.")]),
      )
    }
  }
  return prop(payload, "experiments")
}

///|
fn read_evidence(host_url : V, fetch_impl : V, arg_2 : V, arg_3 : V) -> V {
  promise(() => {
    let path : V = default_value(arg_2, () => v(""))
    let saved : V = default_value(arg_3, () => v(false))
    let response : V = wait(() => {
      invoke(fetch_impl, [
        v(
          string(
            call(host_url, "replace", [
              make(global_value("RegExp"), [v("\\/$"), v("")]),
              v(""),
            ]),
          ) +
          "/api/moondata/learning-experiments" +
          string(path),
        ),
        obj([("method", v("GET"))]),
      ])
    })
    if truthy(
        then_value(saved, () => v(same(prop(response, "status"), v(404)))),
      ) {
      return @host.reject(make(global_value("Error"), [missing_trial.val]))
    }
    if truthy(v(!truthy(prop(response, "ok")))) {
      return @host.reject(
        make(global_value("Error"), [
          v(
            "Cannot read registered evidence (HTTP " +
            string(prop(response, "status")) +
            ").",
          ),
        ]),
      )
    }
    return @host.checked(() => call(response, "json", []))
  })
}

///|
fn read_learning_registry(host_url : V, fetch_impl : V) -> V {
  promise(() => {
    let registry : V = wait(() => {
      read_evidence(host_url, fetch_impl, undef(), undef())
    })
    @host.checked(() => inspect_learning_experiments(registry)) |> ignore
    return registry
  })
}

///|
fn saved_candidate(experiment : V, view : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(
            v(
              !truthy(
                call(global_value("Number"), "isSafeInteger", [
                  prop(view, "seed"),
                ]),
              ),
            ),
            () => v(!truthy(prop(view, "trialKey"))),
          ),
          () => {
            v(
              !truthy(
                call(global_value("Number"), "isFinite", [prop(view, "timeS")]),
              ),
            )
          },
        ),
        () => {
          then_value(v(!same(prop(view, "mode"), v("original"))), () => {
            v(
              !truthy(
                call(global_value("Object"), "hasOwn", [
                  followups.val,
                  prop(view, "mode"),
                ]),
              ),
            )
          })
        },
      ),
    ) {
    return undef()
  }
  let matches : V = optional_method(opt(experiment, "candidates"), "filter", [
    v((candidate : V) => v(same(prop(candidate, "seed"), prop(view, "seed")))),
  ])
  if truthy(
      then_value(v(same(opt(matches, "length"), v(1))), () => {
        v(
          same(
            coalesce(
              opt(prop(lookup(matches, v(0)), "checkpoint_ref"), "checksum"),
              () => absent,
            ),
            prop(view, "checkpointChecksum"),
          ),
        )
      }),
    ) {
    return lookup(matches, v(0))
  }
  undef()
}

///|
fn inspect_learning_physics(
  payload : V,
  experiment_id : V,
  seed : V,
  arg_3 : V,
) -> V {
  let mode : V = default_value(arg_3, () => v("original"))
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              fallback(
                v(
                  !same(
                    opt(payload, "format"),
                    v("moonrobo.learning-physics.v1"),
                  ),
                ),
                () => v(!same(prop(payload, "experiment_id"), experiment_id)),
              ),
              () => v(!same(prop(payload, "seed"), seed)),
            ),
            () => {
              v(
                !same(
                  fallback(prop(payload, "evaluation_mode"), () => v("original")),
                  mode,
                ),
              )
            },
          ),
          () => v(!same(prop(payload, "physical_execution_allowed"), v(false))),
        ),
        () => v(!truthy(opt(prop(payload, "data_ref"), "checksum"))),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "Physics evidence does not match the selected candidate and evaluation.",
        ),
      ]),
    )
  }
  if truthy(
      then_value(v(exists(prop(payload, "followup"))), () => {
        fallback(
          fallback(
            v(
              !same(
                prop(prop(payload, "followup"), "format"),
                v("moonrobo.g1-candidate-followup.v1"),
              ),
            ),
            () => {
              v(
                !same(
                  prop(prop(payload, "followup"), "physical_execution_allowed"),
                  v(false),
                ),
              )
            },
          ),
          () => {
            v(
              !truthy(
                call(global_value("Array"), "isArray", [
                  prop(prop(payload, "followup"), "candidates"),
                ]),
              ),
            )
          },
        )
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [v("Unsupported follow-up evidence.")]),
    )
  }
  if truthy(
      then_value(v(exists(prop(payload, "original_duration_s"))), () => {
        fallback(
          v(
            !truthy(
              call(global_value("Number"), "isFinite", [
                prop(payload, "original_duration_s"),
              ]),
            ),
          ),
          () => v(number(prop(payload, "original_duration_s")) <= 0.0),
        )
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [v("Invalid original evaluation duration.")]),
    )
  }
  for group in entries(sequence([v("baseline"), v("candidate")])) {
    let trials : V = opt(
      optional_lookup(prop(payload, "report"), group),
      "trials",
    )
    if truthy(v(!truthy(call(global_value("Array"), "isArray", [trials])))) {
      return throw_value(
        make(global_value("Error"), [v("Missing " + string(group) + " trials.")]),
      )
    }
    let keys : V = make(global_value("Set"), [])
    for trial in entries(trials) {
      if truthy(
          fallback(
            fallback(
              v(!same(v(type_name(prop(trial, "case_id"))), v("string"))),
              () => v(!truthy(prop(trial, "case_id"))),
            ),
            () => {
              v(
                !truthy(
                  call(global_value("Number"), "isSafeInteger", [
                    prop(trial, "seed"),
                  ]),
                ),
              )
            },
          ),
        ) {
        return throw_value(
          make(global_value("Error"), [v("Invalid recorded trial identity.")]),
        )
      }
      let key : V = invoke(trial_key.val, [trial])
      if truthy(
          then_value(v(exists(prop(trial, "reference_start_step"))), () => {
            fallback(
              v(
                !truthy(
                  call(global_value("Number"), "isInteger", [
                    prop(trial, "reference_start_step"),
                  ]),
                ),
              ),
              () => v(number(prop(trial, "reference_start_step")) < 0.0),
            )
          }),
        ) {
        return throw_value(
          make(global_value("Error"), [v("Invalid reference origin.")]),
        )
      }
      if truthy(
          fallback(
            fallback(call(keys, "has", [key]), () => {
              v(
                !truthy(
                  call(global_value("Array"), "isArray", [prop(trial, "replay")]),
                ),
              )
            }),
            () => v(!truthy(prop(prop(trial, "replay"), "length"))),
          ),
        ) {
        return throw_value(
          make(global_value("Error"), [
            v("Missing or ambiguous recorded trial."),
          ]),
        )
      }
      call(keys, "add", [key]) |> ignore
      let mut time : V = v(-number(global_value("Infinity")))
      for frame in entries(prop(trial, "replay")) {
        if truthy(
            fallback(
              fallback(
                fallback(
                  fallback(
                    v(
                      !truthy(
                        call(global_value("Number"), "isFinite", [
                          prop(frame, "time_s"),
                        ]),
                      ),
                    ),
                    () => v(number(prop(frame, "time_s")) <= number(time)),
                  ),
                  () => {
                    v(
                      !truthy(
                        call(global_value("Number"), "isFinite", [
                          prop(frame, "root_height_m"),
                        ]),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(global_value("Number"), "isFinite", [
                        prop(frame, "upright_z"),
                      ]),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !truthy(
                    call(global_value("Number"), "isFinite", [
                      prop(frame, "contacts"),
                    ]),
                  ),
                )
              },
            ),
          ) {
          return throw_value(
            make(global_value("Error"), [v("Invalid recorded physics sample.")]),
          )
        }
        ({
          time = prop(frame, "time_s")
          time
        })
        |> ignore
      }
      if truthy(
          then_value(v(same(group, v("candidate"))), () => {
            v(
              same(
                opt(
                  prop(prop(payload, "report"), "evaluation_protocol"),
                  "kind",
                ),
                v("reference-remainder"),
              ),
            )
          }),
        ) {
        if truthy(
            fallback(
              fallback(
                v(
                  !truthy(
                    call(global_value("Array"), "isArray", [
                      prop(trial, "reference_replay"),
                    ]),
                  ),
                ),
                () => {
                  v(!truthy(prop(prop(trial, "reference_replay"), "length")))
                },
              ),
              () => {
                v(
                  !truthy(
                    call(global_value("Number"), "isFinite", [
                      prop(trial, "requested_seconds"),
                    ]),
                  ),
                )
              },
            ),
          ) {
          return throw_value(
            make(global_value("Error"), [
              v("Missing planned reference remainder."),
            ]),
          )
        }
        let mut previous : V = v(-number(global_value("Infinity")))
        for frame in entries(prop(trial, "reference_replay")) {
          if truthy(
              fallback(
                fallback(
                  fallback(
                    v(
                      !truthy(
                        call(global_value("Number"), "isFinite", [
                          prop(frame, "time_s"),
                        ]),
                      ),
                    ),
                    () => v(number(prop(frame, "time_s")) <= number(previous)),
                  ),
                  () => {
                    v(
                      !truthy(
                        call(global_value("Number"), "isFinite", [
                          prop(frame, "root_height_m"),
                        ]),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(global_value("Number"), "isFinite", [
                        prop(frame, "upright_z"),
                      ]),
                    ),
                  )
                },
              ),
            ) {
            return throw_value(
              make(global_value("Error"), [
                v("Invalid planned reference sample."),
              ]),
            )
          }
          ({
            previous = prop(frame, "time_s")
            previous
          })
          |> ignore
        }
        if truthy(
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(number(previous) - number(prop(trial, "requested_seconds"))),
                ]),
              ) >
              1.0e-9,
            ),
          ) {
          return throw_value(
            make(global_value("Error"), [
              v("Incomplete planned reference remainder."),
            ]),
          )
        }
      }
    }
  }
  if truthy(
      v(
        !truthy(
          prop(
            prop(prop(prop(payload, "report"), "candidate"), "trials"),
            "length",
          ),
        ),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [v("No candidate trials were recorded.")]),
    )
  }
  return payload
}

///|
fn learning_observation(trial : V, time : V) -> V {
  return fallback(
    optional_method(opt(trial, "replay"), "find", [
      v((frame : V) => {
        v(
          number(
            call(global_value("Math"), "abs", [
              v(number(prop(frame, "time_s")) - number(time)),
            ]),
          ) <
          1.0e-9,
        )
      }),
    ]),
    () => absent,
  )
}

///|
let trace_x : Ref[V] = Ref(undef())

///|
let cursor_path : Ref[V] = Ref(undef())

///|
fn learning_trace_s_v_g(pair : V, channel : V, label : V, cursor : V) -> V {
  let tracks : V = call(
    sequence([
      then_value(prop(pair, "baseline"), () => {
        obj([
          ("trial", prop(pair, "baseline")),
          ("name", v("Baseline")),
          ("style", v("le-baseline")),
        ])
      }),
      obj([
        ("trial", prop(pair, "candidate")),
        ("name", v("Candidate")),
        ("style", v("le-candidate")),
      ]),
    ]),
    "filter",
    [global_value("Boolean")],
  )
  let reference : V = prop(prop(pair, "candidate"), "reference_replay")
  if truthy(
      then_value(opt(reference, "length"), () => {
        call(reference, "every", [
          v((frame : V) => {
            call(global_value("Number"), "isFinite", [lookup(frame, channel)])
          }),
        ])
      }),
    ) {
    call(tracks, "push", [
      obj([
        (
          "trial",
          obj([("replay", reference), ("end_reason", v("reference_end"))]),
        ),
        ("name", v("Reference")),
        ("style", v("le-reference")),
      ]),
    ])
    |> ignore
  }
  let frames : V = call(tracks, "flatMap", [
    v((arg_0 : V) => {
      let group_7377 : V = arg_0
      let trial : V = prop(group_7377, "trial")
      prop(trial, "replay")
    }),
  ])
  let mut min : V = call(
    global_value("Math"),
    "min",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(frames, "map", [v((frame : V) => lookup(frame, channel))]),
        ]),
      ),
    ]).cast(),
  )
  let mut max : V = call(
    global_value("Math"),
    "max",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(frames, "map", [v((frame : V) => lookup(frame, channel))]),
        ]),
      ),
    ]).cast(),
  )
  let padding : V = v(
    number(
      fallback(v(number(max) - number(min)), () => {
        call(global_value("Math"), "max", [
          call(global_value("Math"), "abs", [max]),
          v(1),
        ])
      }),
    ) *
    0.12,
  )
  ({
    min = v(number(min) - number(padding))
    min
  })
  |> ignore
  ({
    max = combine(max, padding)
    max
  })
  |> ignore
  let end : V = call(
    global_value("Math"),
    "max",
    spread([
      sequence([
        coalesce(opt(optional_method(reference, "at", [v(-1.0)]), "time_s"), () => {
          v(0)
        }),
      ]),
      v(
        call(global_value("Array"), "from", [
          call(tracks, "map", [
            v((arg_0 : V) => {
              let group_7836 : V = arg_0
              let trial : V = prop(group_7836, "trial")
              prop(call(prop(trial, "replay"), "at", [v(-1.0)]), "time_s")
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let x : V = v((t : V) => invoke(trace_x.val, [t, end]))
  let y : V = v((value : V) => {
    v(
      176.0 -
      (number(value) - number(min)) / (number(max) - number(min)) * 168.0,
    )
  })
  let lines : V = call(
    call(tracks, "map", [
      v((arg_0 : V) => {
        let group_8000 : V = arg_0
        let trial : V = prop(group_8000, "trial")
        let name : V = prop(group_8000, "name")
        let style : V = prop(group_8000, "style")
        let points : V = call(
          call(prop(trial, "replay"), "map", [
            v((frame : V) => {
              v(
                string(invoke(x, [prop(frame, "time_s")])) +
                "," +
                string(invoke(y, [lookup(frame, channel)])),
              )
            }),
          ]),
          "join",
          [v(" ")],
        )
        let last : V = call(prop(trial, "replay"), "at", [v(-1.0)])
        return v(
          "<polyline class=\"" +
          string(style) +
          "\" points=\"" +
          string(points) +
          "\"/><circle class=\"" +
          string(style) +
          "-end\" cx=\"" +
          string(invoke(x, [prop(last, "time_s")])) +
          "\" cy=\"" +
          string(invoke(y, [lookup(last, channel)])) +
          "\" r=\"4\"><title>" +
          string(name) +
          " ended: " +
          string(invoke(escape.val, [prop(trial, "end_reason")])) +
          " at " +
          string(prop(last, "time_s")) +
          " s</title></circle>",
        )
      }),
    ]),
    "join",
    [v("")],
  )
  let current : V = lookup(prop(prop(pair, "candidate"), "replay"), cursor)
  return v(
    "<figure><figcaption>" +
    string(invoke(escape.val, [label])) +
    "</figcaption><div class=\"le-chart-body\"><div class=\"le-y-axis\"><span>" +
    string(invoke(number_value.val, [max])) +
    "</span><span>" +
    string(invoke(number_value.val, [min])) +
    "</span></div><svg viewBox=\"0 0 700 184\" preserveAspectRatio=\"none\" role=\"img\" aria-label=\"" +
    string(invoke(escape.val, [label])) +
    " by simulated time; dashed baseline and solid candidate\"><path class=\"le-axis\" d=\"M 4 8 V 176 H 696\"/>" +
    string(lines) +
    "<path class=\"le-cursor\" data-end=\"" +
    string(end) +
    "\" d=\"" +
    string(invoke(cursor_path.val, [prop(current, "time_s"), end])) +
    "\"/></svg></div><div class=\"le-chart-scale\"><span>0 s</span><span>" +
    string(invoke(number_value.val, [end])) +
    " s</span></div></figure>",
  )
}

///|
fn trial_plots(pair : V, cursor : V) -> V {
  let charts : V = sequence([
    sequence([v("root_height_m"), v("Root height (m)")]),
    sequence([v("upright_z"), v("Root upright Z (unitless)")]),
    sequence([v("root_position_error_m"), v("Root position error (m)")]),
    sequence([v("body_position_error_m"), v("Body position error (m)")]),
    sequence([v("root_orientation_error_rad"), v("Root angle error (rad)")]),
  ])
  return call(
    call(
      call(charts, "filter", [
        v((arg_0 : V) => {
          let group_9502 : V = arg_0
          let channel : V = opt(group_9502, "0")
          call(
            sequence([prop(pair, "baseline"), prop(pair, "candidate")]),
            "every",
            [
              v((trial : V) => {
                fallback(v(!truthy(trial)), () => {
                  call(prop(trial, "replay"), "every", [
                    v((frame : V) => {
                      call(global_value("Number"), "isFinite", [
                        lookup(frame, channel),
                      ])
                    }),
                  ])
                })
              }),
            ],
          )
        }),
      ]),
      "map",
      [
        v((arg_0 : V) => {
          let group_9650 : V = arg_0
          let channel : V = opt(group_9650, "0")
          let label : V = opt(group_9650, "1")
          learning_trace_s_v_g(pair, channel, label, cursor)
        }),
      ],
    ),
    "join",
    [v("")],
  )
}

///|
fn missing_plan_fields(plan : V) -> V {
  let missing : V = call(global_value("Object"), "fromEntries", [
    call(call(global_value("Object"), "entries", [plan]), "filter", [
      v((arg_0 : V) => {
        let group_9832 : V = arg_0
        let value : V = opt(group_9832, "1")
        fallback(v(same(value, v(""))), () => {
          then_value(call(global_value("Array"), "isArray", [value]), () => {
            v(!truthy(prop(value, "length")))
          })
        })
      }),
    ]),
  ])
  if truthy(prop(plan, "baseline_context")) {
    let baseline : V = missing_plan_fields(prop(plan, "baseline_context"))
    if truthy(prop(call(global_value("Object"), "keys", [baseline]), "length")) {
      put(missing, "baseline_context", baseline) |> ignore
    }
  }
  return missing
}

///|
fn mount_learning_experiments(arg_0 : V) -> V {
  let group_10140 : V = arg_0
  let root : V = prop(group_10140, "root")
  let dialog : V = prop(group_10140, "dialog")
  let embedded : V = default_value(prop(group_10140, "embedded"), () => v(false))
  let host_url : V = default_value(prop(group_10140, "hostUrl"), () => v(""))
  let fetch_impl : V = default_value(prop(group_10140, "fetchImpl"), () => {
    call(prop(global_value("globalThis"), "fetch"), "bind", [
      global_value("globalThis"),
    ])
  })
  let robot_id : V = default_value(prop(group_10140, "robotId"), () => v(""))
  let on_trial : V = prop(group_10140, "onTrial")
  let mut render_trial : V = undef()
  let mut seek : V = undef()
  if truthy(
      fallback(v(!truthy(root)), () => {
        then_value(v(!truthy(dialog)), () => v(!truthy(embedded)))
      }),
    ) {
    return absent
  }
  call(root, "setAttribute", [v("data-tool-workspace"), v("")]) |> ignore
  put(
    root,
    "innerHTML",
    v(
      "<header class=\"digital-trials-heading\"><div><p class=\"eyebrow\">MoonData / Learning</p><h2 id=\"learning-experiments-title\">Learning experiments</h2></div><button id=\"le-close\" type=\"button\">Close</button></header>\n    <div class=\"le-toolbar\"><span class=\"le-recorded-badge\">Recorded simulation</span><a href=\"./results.html\">Results overview ↗</a><button id=\"le-refresh\" type=\"button\" aria-label=\"Refresh experiments\" title=\"Refresh experiments\"><span class=\"robo-glyph glyph-refresh\" aria-hidden=\"true\"></span></button></div>\n    " +
      string(
        invoke(prop(prop(api_bindings, "dependency_2"), "toolTabs"), [
          v("le"),
          sequence([
            sequence([v("compare"), v("Compare"), v("compare")]),
            sequence([v("inspect"), v("Trial"), v("telemetry")]),
            sequence([v("replay"), v("3D replay"), v("replay")]),
          ]),
        ]),
      ) +
      "\n    <p id=\"le-status\" role=\"status\" aria-live=\"polite\">Open to load registered experiments.</p>\n    <section id=\"le-panel-compare\" role=\"tabpanel\" aria-labelledby=\"le-tab-compare\">\n    <label for=\"le-experiment\">Experiment</label><select id=\"le-experiment\"></select>\n    <div id=\"le-comparison\" class=\"le-table-wrap\" tabindex=\"0\" aria-label=\"Experiment comparison\"></div>\n    </section>\n    <section id=\"le-panel-inspect\" role=\"tabpanel\" aria-labelledby=\"le-tab-inspect\" hidden>\n    <p id=\"le-empty-inspector\">" +
      string(
        if truthy(embedded) {
          v("")
        } else {
          v("Choose a candidate in Compare to inspect its trials.")
        },
      ) +
      "</p>\n    <section id=\"le-inspector\" hidden aria-labelledby=\"le-selection\"><h3 id=\"le-selection\"></h3>\n      <label for=\"le-evaluation\">Recorded evaluation</label><select id=\"le-evaluation\"></select><details><summary>评测范围</summary><p id=\"le-scope\"></p></details>\n      <p id=\"le-quality-summary\" hidden></p><button id=\"le-first-passing\" type=\"button\" aria-controls=\"le-trial\" hidden>Inspect first trial meeting limits</button>\n      <label for=\"le-trial\">Recorded trial</label><select id=\"le-trial\"></select>\n      <p id=\"le-trial-quality\" role=\"status\" hidden></p>\n      <p id=\"le-limit\" hidden><span id=\"le-exceeded\">Limit exceeded</span> <code id=\"le-metrics\" translate=\"no\"></code></p>\n      <div class=\"trial-review\">\n        <button type=\"button\" id=\"le-first-failed\">Inspect first failure</button>\n        <button type=\"button\" id=\"le-tail\" hidden>Last 2 seconds</button>\n        <button type=\"button\" id=\"le-earlier\" hidden aria-describedby=\"le-bookmark\">Earlier tracking error</button>\n        <span id=\"le-bookmark\" hidden>First five consecutive samples above 5 cm of body error. Navigation only.</span>\n        <span>Current sample</span><code id=\"le-time\" translate=\"no\"></code>\n        <span id=\"le-match\" role=\"status\"></span>\n        <button type=\"button\" id=\"le-divergence\">First difference</button>\n        <span id=\"le-difference\" role=\"status\"></span><code id=\"le-values\" translate=\"no\"></code>\n        <details><summary>Before a long training run</summary>\n          <p>Review the frozen actor on this recorded trial. Fill in the missing comparison conditions and held-out cases.</p>\n          <details><summary>Saved conditions</summary><pre id=\"le-conditions\" translate=\"no\"></pre></details>\n          <label for=\"le-plan\">Evaluation plan · JSON</label><textarea rows=\"7\" id=\"le-plan\" spellcheck=\"false\" translate=\"no\"></textarea>\n          <button type=\"button\" id=\"le-assess\">Recheck trial</button>\n          <button type=\"button\" id=\"le-export\">Save comparison</button>\n          <p id=\"le-decision\" role=\"status\"></p><code id=\"le-reasons\" translate=\"no\"></code>\n        </details>\n      </div>\n      <details><summary>试验详情</summary><p id=\"le-trial-summary\"></p></details><p class=\"le-legend\"><span class=\"le-baseline-key\">Dashed: baseline physics</span><span class=\"le-candidate-key\">Solid: candidate physics</span><span id=\"le-reference-legend\" class=\"le-reference-key\" hidden>Dotted: planned reference</span></p>\n      <div id=\"le-plots\" class=\"le-plots\"></div>\n      <details><summary>How to read the chart</summary><p id=\"le-track-note\">Simulated time from reset. Lines connect recorded observations and stop when each trial ends. Reference and world-model tracks are not included in this report.</p></details>\n      <div class=\"le-toolbar\"><button id=\"le-prev\" type=\"button\">Previous sample</button><button id=\"le-next\" type=\"button\">Next sample</button><button id=\"le-end\" type=\"button\">Last sample</button></div>\n      <label for=\"le-cursor\">Candidate observation</label><input id=\"le-cursor\" type=\"range\" min=\"0\" max=\"0\" step=\"1\">\n      <details><summary>Sample details</summary><p id=\"le-observation\" role=\"status\" aria-live=\"polite\"></p></details>\n      <details><summary>Evidence and checkpoint references</summary><pre id=\"le-provenance\"></pre></details>\n    </section></section>\n    <section id=\"le-panel-replay\" role=\"tabpanel\" aria-labelledby=\"le-tab-replay\" hidden><div id=\"le-replay-mount\"></div></section>",
    ),
  )
  |> ignore
  let el : V = v((name : V) => {
    call(root, "querySelector", [v("#le-" + string(name))])
  })
  let mut experiments : V = sequence([])
  let mut evidence : V = absent
  let mut active : V = absent
  let mut cursor : V = v(0)
  let mut generation : V = v(0)
  let mut pending : V = call(global_value("Promise"), "resolve", [])
  let mut opener : V = absent
  let mut draft : V = undef()
  let mut plan_key : V = undef()
  let plans : V = make(global_value("Map"), [])
  fn clear_inspection() -> V {
    ({
      evidence = {
        active = {
          draft = {
            plan_key = absent
            plan_key
          }
          draft
        }
        active
      }
      evidence
    })
    |> ignore
    put(invoke(el, [v("inspector")]), "hidden", v(true)) |> ignore
    put(invoke(el, [v("empty-inspector")]), "hidden", v(false)) |> ignore
    call(invoke(el, [v("plots")]), "replaceChildren", []) |> ignore
    put(
      invoke(el, [v("provenance")]),
      "textContent",
      put(invoke(el, [v("scope")]), "textContent", v("")),
    )
    |> ignore
    put(
      invoke(el, [v("quality-summary")]),
      "hidden",
      put(
        invoke(el, [v("first-passing")]),
        "hidden",
        put(invoke(el, [v("trial-quality")]), "hidden", v(true)),
      ),
    )
    |> ignore
    undef()
  }
  fn render_comparison() -> V {
    let ei : V = call(global_value("Math"), "max", [
      v(0),
      call(experiments, "findIndex", [
        v((value : V) => {
          v(
            same(
              prop(value, "experiment_id"),
              prop(invoke(el, [v("experiment")]), "value"),
            ),
          )
        }),
      ]),
    ])
    let experiment : V = lookup(experiments, ei)
    if truthy(v(!truthy(experiment))) {
      put(
        invoke(el, [v("comparison")]),
        "innerHTML",
        v("<p>No learning experiments are registered in this workspace.</p>"),
      )
      |> ignore
      return undef()
    }
    if truthy(v(!truthy(prop(prop(experiment, "candidates"), "length")))) {
      put(
        invoke(el, [v("comparison")]),
        "innerHTML",
        v(
          "<p>This experiment uses a full-motion evaluation. <a href=\"./results.html?evaluation=" +
          string(
            invoke(global_value("encodeURIComponent"), [
              prop(experiment, "experiment_id"),
            ]),
          ) +
          "#motions\">View the recorded results ↗</a></p>",
        ),
      )
      |> ignore
      return undef()
    }
    put(
      invoke(el, [v("comparison")]),
      "innerHTML",
      v(
        "<table><caption>Baseline → candidate · recorded simulation</caption><thead><tr><th scope=\"col\">Seed</th><th scope=\"col\">Survival, s</th><th scope=\"col\">Falls / trials</th><th scope=\"col\">Joint RMSE, rad</th><th scope=\"col\">Result</th><th scope=\"col\">Trials</th></tr></thead><tbody>" +
        string(
          call(
            call(prop(experiment, "candidates"), "map", [
              v((candidate : V, ci : V) => {
                v(
                  "<tr><th scope=\"row\">" +
                  string(invoke(escape.val, [prop(candidate, "seed")])) +
                  "</th><td>" +
                  string(
                    invoke(number_value.val, [
                      prop(prop(candidate, "baseline"), "mean_survival_s"),
                    ]),
                  ) +
                  " → " +
                  string(
                    invoke(number_value.val, [
                      prop(prop(candidate, "candidate"), "mean_survival_s"),
                    ]),
                  ) +
                  "</td><td>" +
                  string(
                    invoke(escape.val, [
                      prop(prop(candidate, "candidate"), "falls"),
                    ]),
                  ) +
                  " / " +
                  string(
                    invoke(escape.val, [
                      prop(prop(candidate, "candidate"), "trials"),
                    ]),
                  ) +
                  "</td><td>" +
                  string(
                    invoke(number_value.val, [
                      prop(prop(candidate, "baseline"), "mean_joint_rmse_rad"),
                      v(4),
                    ]),
                  ) +
                  " → " +
                  string(
                    invoke(number_value.val, [
                      prop(prop(candidate, "candidate"), "mean_joint_rmse_rad"),
                      v(4),
                    ]),
                  ) +
                  "</td><td><span class=\"" +
                  string(
                    if truthy(prop(candidate, "producer_qualified")) {
                      v("le-reported-pass")
                    } else {
                      v("le-failed")
                    },
                  ) +
                  "\">" +
                  string(
                    if truthy(prop(candidate, "producer_qualified")) {
                      v("Provider reports pass")
                    } else {
                      v("Not qualified")
                    },
                  ) +
                  "</span></td><td><button type=\"button\" data-experiment=\"" +
                  string(ei) +
                  "\" data-candidate=\"" +
                  string(ci) +
                  "\" aria-label=\"Inspect " +
                  string(
                    invoke(escape.val, [prop(experiment, "experiment_id")]),
                  ) +
                  " training seed " +
                  string(invoke(escape.val, [prop(candidate, "seed")])) +
                  " trials\">Inspect trials</button></td></tr>",
                )
              }),
            ]),
            "join",
            [v("")],
          ),
        ) +
        "</tbody></table>",
      ),
    )
    |> ignore
    undef()
  }
  fn assess(arg_0 : V) -> V {
    let save : V = default_value(arg_0, () => v(false))
    if truthy(fallback(v(!truthy(evidence)), () => v(!truthy(draft)))) {
      return undef()
    }
    let attempted = wrap_exception(() => {
      let edits : V = call(global_value("JSON"), "parse", [
        prop(invoke(el, [v("plan")]), "value"),
      ])
      if truthy(
          fallback(
            fallback(v(!truthy(edits)), () => {
              v(!same(v(type_name(edits)), v("object")))
            }),
            () => call(global_value("Array"), "isArray", [edits]),
          ),
        ) {
        return throw_value(make(global_value("Error"), []))
      }
      let plan : V = merge([
        obj([]),
        prop(draft, "plan"),
        obj([]),
        edits,
        obj([
          (
            "baseline_context",
            merge([
              obj([]),
              prop(prop(draft, "plan"), "baseline_context"),
              obj([]),
              prop(edits, "baseline_context"),
              obj([]),
            ]),
          ),
        ]),
      ])
      let review : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "trainingReview"),
        [draft, plan],
      )
      put(
        invoke(el, [v("decision")]),
        "textContent",
        if truthy(prop(prop(review, "changed"), "length")) {
          v("Conditions changed. Repeat the frozen comparison.")
        } else if truthy(prop(review, "failed")) {
          v("Stop. The recorded candidate failed or ended early.")
        } else if truthy(prop(review, "reviewable")) {
          v("Ready for human review of held-out cases.")
        } else {
          v("Missing evidence. Keep the long run on hold.")
        },
      )
      |> ignore
      put(
        invoke(el, [v("reasons")]),
        "textContent",
        call(
          sequence(
            spread([
              v(call(global_value("Array"), "from", [prop(review, "changed")])),
              v(call(global_value("Array"), "from", [prop(review, "missing")])),
            ]).cast(),
          ),
          "join",
          [v(", ")],
        ),
      )
      |> ignore
      if truthy(save) {
        invoke(prop(prop(api_bindings, "dependency_0"), "downloadEvidence"), [
          prop(root, "ownerDocument"),
          v("trial-comparison.json"),
          merge([obj([]), draft, obj([("plan", plan), ("review", review)])]),
        ])
        |> ignore
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        ignore(thrown)
        put(
          invoke(el, [v("decision")]),
          "textContent",
          v("Check the evaluation plan JSON."),
        )
        |> ignore
        put(invoke(el, [v("reasons")]), "textContent", v("")) |> ignore
      }
    }
    undef()
  }
  fn select_trial(sample : V) -> V {
    if truthy(v(!truthy(evidence))) {
      return undef()
    }
    let index : V = invoke(global_value("Number"), [
      prop(invoke(el, [v("trial")]), "value"),
    ])
    let trial : V = lookup(
      prop(prop(prop(evidence, "report"), "candidate"), "trials"),
      index,
    )
    let checkpoint : V = prop(
      lookup(
        prop(lookup(experiments, prop(active, "ei")), "candidates"),
        prop(active, "ci"),
      ),
      "checkpoint_ref",
    )
    ({
      draft = invoke(prop(prop(api_bindings, "dependency_3"), "reviewDraft"), [
        evidence,
        checkpoint,
        index,
        lookup(prop(active, "assessed"), index),
      ])
      draft
    })
    |> ignore
    let diff : V = prop(draft, "difference")
    put(
      invoke(el, [v("match")]),
      "textContent",
      if truthy(v(same(prop(draft, "comparison"), v("unmatched")))) {
        v("Unmatched baseline")
      } else if truthy(
          call(prop(draft, "unknown"), "includes", [v("reference_context")]),
        ) {
        v("Unverified reference metadata.")
      } else if truthy(v(same(prop(draft, "comparison"), v("provisional")))) {
        v("Provisional comparison. Some conditions are unknown.")
      } else {
        v("Recorded conditions match.")
      },
    )
    |> ignore
    put(invoke(el, [v("tail")]), "hidden", v(!truthy(prop(draft, "window"))))
    |> ignore
    put(
      invoke(el, [v("earlier")]),
      "hidden",
      put(
        invoke(el, [v("bookmark")]),
        "hidden",
        v(!exists(opt(prop(draft, "window"), "earlier"))),
      ),
    )
    |> ignore
    put(invoke(el, [v("divergence")]), "disabled", v(!truthy(diff))) |> ignore
    put(
      invoke(el, [v("difference")]),
      "textContent",
      if truthy(v(!truthy(prop(draft, "baseline")))) {
        v("")
      } else if truthy(diff) {
        v("First shared sample with a difference")
      } else {
        v("No difference found at shared sample times.")
      },
    )
    |> ignore
    put(
      invoke(el, [v("values")]),
      "textContent",
      if truthy(diff) {
        v(
          " " +
          string(prop(diff, "time_s")) +
          " s · " +
          string(prop(diff, "channel")) +
          " · " +
          string(invoke(number_value.val, [prop(diff, "baseline"), v(6)])) +
          " → " +
          string(invoke(number_value.val, [prop(diff, "candidate"), v(6)])),
        )
      } else {
        call(prop(draft, "mismatch"), "join", [v(", ")])
      },
    )
    |> ignore
    put(
      invoke(el, [v("conditions")]),
      "textContent",
      call(global_value("JSON"), "stringify", [
        merge([
          obj([
            ("clip", prop(trial, "case_id")),
            ("seed", prop(trial, "seed")),
            (
              "start",
              coalesce(prop(trial, "reference_start_step"), () => absent),
            ),
            ("horizon_s", prop(draft, "horizon")),
            ("end", prop(prop(draft, "result"), "end_reason")),
          ]),
          prop(draft, "recorded"),
          obj([
            ("baseline_id", prop(prop(draft, "plan"), "baseline")),
            ("actor", opt(checkpoint, "checksum")),
            ("study", opt(prop(draft, "reference_context"), "study_sha256")),
            (
              "manifest",
              opt(prop(draft, "reference_context"), "reference_manifest_sha256"),
            ),
            (
              "reference_samples",
              prop(prop(draft, "plan"), "reference_samples"),
            ),
            ("training_ids", prop(draft, "training_ids")),
            ("evaluated_ids", prop(draft, "evaluated_ids")),
            ("limits", prop(prop(draft, "expected"), "limits")),
          ]),
        ]),
        absent,
        v(2),
      ]),
    )
    |> ignore
    ({
      plan_key = call(global_value("JSON"), "stringify", [
        sequence([
          prop(prop(evidence, "data_ref"), "checksum"),
          opt(checkpoint, "checksum"),
          prop(evidence, "evaluation_mode"),
          opt(prop(draft, "reference_context"), "study_sha256"),
          opt(prop(draft, "reference_context"), "reference_manifest_sha256"),
          invoke(trial_key.val, [trial]),
        ]),
      ])
      plan_key
    })
    |> ignore
    put(
      invoke(el, [v("plan")]),
      "value",
      coalesce(call(plans, "get", [plan_key]), () => {
        call(global_value("JSON"), "stringify", [
          missing_plan_fields(prop(draft, "plan")),
          absent,
          v(2),
        ])
      }),
    )
    |> ignore
    assess(undef()) |> ignore
    ({
      cursor = coalesce(
        coalesce(sample, () => opt(prop(draft, "window"), "start")),
        () => v(0),
      )
      cursor
    })
    |> ignore
    invoke(render_trial, []) |> ignore
    undef()
  }
  render_trial = v(() => {
    if truthy(v(!truthy(evidence))) {
      return undef()
    }
    let pair : V = draft
    let trial : V = prop(pair, "candidate")
    let tracking : V = if truthy(
        call(global_value("Number"), "isFinite", [
          prop(trial, "body_position_rmse_m"),
        ]),
      ) {
      v(
        " · body RMSE " +
        string(
          invoke(number_value.val, [prop(trial, "body_position_rmse_m"), v(4)]),
        ) +
        " m · root position RMSE " +
        string(
          invoke(number_value.val, [prop(trial, "root_position_rmse_m"), v(4)]),
        ) +
        " m · root angle RMSE " +
        string(
          invoke(number_value.val, [
            prop(trial, "root_orientation_rmse_rad"),
            v(4),
          ]),
        ) +
        " rad",
      )
    } else {
      v("")
    }
    put(
      invoke(el, [v("trial-summary")]),
      "textContent",
      v(
        "Case " +
        string(prop(trial, "case_id")) +
        " · evaluation seed " +
        string(prop(trial, "seed")) +
        string(invoke(origin_label.val, [trial])) +
        " · candidate ended: " +
        string(prop(trial, "end_reason")) +
        " at " +
        string(invoke(number_value.val, [prop(trial, "simulated_seconds")])) +
        " s · joint RMSE " +
        string(invoke(number_value.val, [prop(trial, "joint_rmse_rad"), v(4)])) +
        " rad" +
        string(tracking) +
        ". Baseline: " +
        string(
          if truthy(prop(pair, "baseline")) {
            v(
              string(prop(prop(pair, "baseline"), "end_reason")) +
              " at " +
              string(
                invoke(number_value.val, [
                  prop(prop(pair, "baseline"), "simulated_seconds"),
                ]),
              ) +
              " s",
            )
          } else {
            v("unavailable")
          },
        ) +
        ".",
      ),
    )
    |> ignore
    let quality : V = prop(draft, "quality")
    let failures : V = if truthy(prop(prop(draft, "result"), "completed")) {
      coalesce(opt(quality, "failures"), () => sequence([]))
    } else {
      sequence([])
    }
    put(
      invoke(el, [v("limit")]),
      "hidden",
      v(!truthy(prop(failures, "length"))),
    )
    |> ignore
    put(
      invoke(el, [v("exceeded")]),
      "hidden",
      v(
        !truthy(
          call(failures, "some", [
            v((key : V) => {
              call(global_value("Number"), "isFinite", [lookup(trial, key)])
            }),
          ]),
        ),
      ),
    )
    |> ignore
    put(
      invoke(el, [v("metrics")]),
      "textContent",
      call(
        call(failures, "map", [
          v((key : V) => {
            v(
              string(key) +
              "  " +
              string(invoke(number_value.val, [lookup(trial, key), v(5)])) +
              " / " +
              string(lookup(prop(prop(draft, "expected"), "limits"), key)),
            )
          }),
        ]),
        "join",
        [v(" · ")],
      ),
    )
    |> ignore
    put(invoke(el, [v("trial-quality")]), "hidden", v(!truthy(quality)))
    |> ignore
    if truthy(quality) {
      put(
        invoke(el, [v("trial-quality")]),
        "className",
        if truthy(prop(quality, "passed")) {
          v("le-reported-pass")
        } else {
          v("le-failed")
        },
      )
      |> ignore
      let suite : V = if truthy(
          prop(
            lookup(
              prop(lookup(experiments, prop(active, "ei")), "candidates"),
              prop(active, "ci"),
            ),
            "producer_qualified",
          ),
        ) {
        v("provider reports pass")
      } else {
        v("not qualified")
      }
      put(
        invoke(el, [v("trial-quality")]),
        "textContent",
        if truthy(prop(quality, "passed")) {
          v(
            "Individual trial meets the fixed tracking limits. Full recorded suite: " +
            string(suite) +
            ".",
          )
        } else {
          v(
            "Individual trial does not meet: " +
            string(
              call(
                call(prop(quality, "failures"), "map", [
                  v((key : V) => {
                    fallback(lookup(quality_labels.val, key), () => key)
                  }),
                ]),
                "join",
                [v(", ")],
              ),
            ) +
            ".",
          )
        },
      )
      |> ignore
      if truthy(embedded) {
        put(
          invoke(el, [v("trial-quality")]),
          "textContent",
          if truthy(prop(quality, "passed")) {
            v(
              "本条轨迹达标 · 完整候选" +
              string(
                if truthy(
                    prop(
                      lookup(
                        prop(
                          lookup(experiments, prop(active, "ei")),
                          "candidates",
                        ),
                        prop(active, "ci"),
                      ),
                      "producer_qualified",
                    ),
                  ) {
                  v("记录达标")
                } else {
                  v("未达标")
                },
              ),
            )
          } else {
            v(
              "本条轨迹未达标 · " +
              string(prop(prop(quality, "failures"), "length")) +
              " 项未满足跟踪限值",
            )
          },
        )
        |> ignore
      }
    }
    put(invoke(el, [v("plots")]), "innerHTML", trial_plots(pair, cursor))
    |> ignore
    put(
      invoke(el, [v("reference-legend")]),
      "hidden",
      v(!truthy(opt(prop(trial, "reference_replay"), "length"))),
    )
    |> ignore
    put(
      invoke(el, [v("track-note")]),
      "textContent",
      if truthy(opt(prop(trial, "reference_replay"), "length")) {
        v(
          "Time from the restored origin. Physics stops at each trial end; the planned reference continues to its full remainder. World-model predictions are not included.",
        )
      } else {
        v(
          "Simulated time from reset. Lines connect recorded observations and stop when each trial ends. Reference and world-model tracks are not included in this report.",
        )
      },
    )
    |> ignore
    put(
      invoke(el, [v("cursor")]),
      "max",
      invoke(global_value("String"), [
        v(scalar(prop(trial, "replay"), "length") - 1.0),
      ]),
    )
    |> ignore
    invoke(seek, [cursor]) |> ignore
    undef()
  })
  seek = v((index : V) => {
    if truthy(
        fallback(fallback(v(!truthy(evidence)), () => v(!truthy(draft))), () => {
          v(!truthy(call(global_value("Number"), "isInteger", [index])))
        }),
      ) {
      return undef()
    }
    let trial : V = prop(draft, "candidate")
    ({
      cursor = call(global_value("Math"), "max", [
        v(0),
        call(global_value("Math"), "min", [
          index,
          v(scalar(prop(trial, "replay"), "length") - 1.0),
        ]),
      ])
      cursor
    })
    |> ignore
    let frame : V = lookup(prop(trial, "replay"), cursor)
    let baseline : V = learning_observation(
      prop(draft, "baseline"),
      prop(frame, "time_s"),
    )
    let describe : V = v((sample : V) => {
      if truthy(sample) {
        v(
          "height " +
          string(invoke(number_value.val, [prop(sample, "root_height_m")])) +
          " m; upright Z " +
          string(invoke(number_value.val, [prop(sample, "upright_z")])) +
          "; contacts " +
          string(prop(sample, "contacts")),
        )
      } else {
        v("no observation at this time (not interpolated)")
      }
    })
    for
      path in entries(
        coalesce(
          optional_method(invoke(el, [v("plots")]), "querySelectorAll", [
            v(".le-cursor"),
          ]),
          () => sequence([]),
        ),
      ) {
      call(path, "setAttribute", [
        v("d"),
        invoke(cursor_path.val, [
          prop(frame, "time_s"),
          invoke(global_value("Number"), [prop(prop(path, "dataset"), "end")]),
        ]),
      ])
      |> ignore
    }
    put(
      invoke(el, [v("time")]),
      "textContent",
      v(
        string(invoke(number_value.val, [prop(frame, "time_s")])) +
        " / " +
        string(
          invoke(number_value.val, [
            prop(call(prop(trial, "replay"), "at", [v(-1.0)]), "time_s"),
          ]),
        ) +
        " s",
      ),
    )
    |> ignore
    put(
      invoke(el, [v("cursor")]),
      "value",
      invoke(global_value("String"), [cursor]),
    )
    |> ignore
    put(invoke(el, [v("prev")]), "disabled", v(same(cursor, v(0)))) |> ignore
    put(
      invoke(el, [v("next")]),
      "disabled",
      v(same(cursor, v(scalar(prop(trial, "replay"), "length") - 1.0))),
    )
    |> ignore
    put(
      invoke(el, [v("end")]),
      "disabled",
      prop(invoke(el, [v("next")]), "disabled"),
    )
    |> ignore
    let planned : V = learning_observation(
      obj([
        (
          "replay",
          fallback(prop(trial, "reference_replay"), () => sequence([])),
        ),
      ]),
      prop(frame, "time_s"),
    )
    put(
      invoke(el, [v("observation")]),
      "textContent",
      v(
        "Observation " +
        string(combine(cursor, v(1))) +
        "/" +
        string(prop(prop(trial, "replay"), "length")) +
        " · " +
        string(invoke(number_value.val, [prop(frame, "time_s")])) +
        " s. Candidate: " +
        string(invoke(describe, [frame])) +
        ". Baseline: " +
        string(invoke(describe, [baseline])) +
        "." +
        string(
          if truthy(planned) {
            v(
              " Reference: height " +
              string(invoke(number_value.val, [prop(planned, "root_height_m")])) +
              " m; upright Z " +
              string(invoke(number_value.val, [prop(planned, "upright_z")])) +
              ".",
            )
          } else {
            v("")
          },
        ),
      ),
    )
    |> ignore
    optional_invoke(on_trial, [
      obj([
        ("seed", prop(evidence, "seed")),
        (
          "mode",
          fallback(prop(evidence, "evaluation_mode"), () => v("original")),
        ),
        (
          "checkpointChecksum",
          coalesce(
            opt(
              prop(
                lookup(
                  prop(lookup(experiments, prop(active, "ei")), "candidates"),
                  prop(active, "ci"),
                ),
                "checkpoint_ref",
              ),
              "checksum",
            ),
            () => absent,
          ),
        ),
        ("physicsChecksum", prop(prop(evidence, "data_ref"), "checksum")),
        ("trialKey", invoke(trial_key.val, [trial])),
        ("timeS", prop(frame, "time_s")),
      ]),
    ])
    |> ignore
    undef()
  })
  fn inspect(ei : V, ci : V, arg_2 : V, saved : V) -> V {
    promise(() => {
      let mode : V = default_value(arg_2, () => v("original"))
      let experiment : V = lookup(experiments, ei)
      let candidate : V = optional_lookup(opt(experiment, "candidates"), ci)
      if truthy(v(!truthy(candidate))) {
        return undef()
      }
      let token : V = {
        generation = combine(generation, v(1))
        generation
      }
      @host.checked(() => clear_inspection()) |> ignore
      @host.checked(() => {
        put(
          invoke(el, [v("status")]),
          "textContent",
          v(
            "Loading " +
            string(prop(experiment, "experiment_id")) +
            ", training seed " +
            string(prop(candidate, "seed")) +
            "…",
          ),
        )
      })
      |> ignore
      let attempted = wrap_async(() => {
        let suffix : V = @host.checked(() => {
          if truthy(v(same(mode, v("original")))) {
            v("")
          } else {
            v("/" + string(invoke(global_value("encodeURIComponent"), [mode])))
          }
        })
        let path : V = @host.checked(() => {
          v(
            "/" +
            string(
              invoke(global_value("encodeURIComponent"), [
                prop(experiment, "experiment_id"),
              ]),
            ) +
            "/physics/" +
            string(prop(candidate, "seed")) +
            string(suffix),
          )
        })
        let result_value : V = inspect_learning_physics(
          wait(() => read_evidence(host_url, fetch_impl, path, saved)),
          prop(experiment, "experiment_id"),
          prop(candidate, "seed"),
          mode,
        )
        if truthy(v(!same(token, generation))) {
          return undef()
        }
        @host.checked(() => {
          evidence = result_value
          evidence
        })
        |> ignore
        let followup : V = optional_method(
          opt(prop(evidence, "followup"), "candidates"),
          "find",
          [
            v((value : V) => {
              v(same(prop(value, "seed"), prop(candidate, "seed")))
            }),
          ],
        )
        let original_duration : V = coalesce(
          prop(evidence, "original_duration_s"),
          () => opt(prop(evidence, "followup"), "original_duration_s"),
        )
        let protocol : V = prop(prop(evidence, "report"), "evaluation_protocol")
        let remainders : V = @host.checked(() => {
          if truthy(v(same(opt(protocol, "kind"), v("reference-remainder")))) {
            call(prop(protocol, "origins_s"), "map", [
              v((origin : V) => {
                v(number(prop(protocol, "clip_duration_s")) - number(origin))
              }),
            ])
          } else {
            absent
          }
        })
        let labels : V = @host.checked(() => {
          merge([
            obj([
              (
                "original",
                if truthy(remainders) {
                  v(
                    "Reference remainders (" +
                    string(call(remainders, "join", [v("/")])) +
                    " s)",
                  )
                } else if truthy(original_duration) {
                  v("Original " + string(original_duration) + " s trials")
                } else {
                  v("Original recorded trials")
                },
              ),
            ]),
            followups.val,
            obj([]),
          ])
        })
        let modes : V = @host.checked(() => {
          sequence(
            spread([
              sequence([v("original")]),
              v(
                call(global_value("Array"), "from", [
                  call(
                    call(
                      fallback(opt(followup, "evaluations"), () => sequence([])),
                      "map",
                      [v((value : V) => prop(value, "mode"))],
                    ),
                    "filter",
                    [
                      v((value : V) => {
                        call(global_value("Reflect"), "has", [labels, value])
                      }),
                    ],
                  ),
                ]),
              ),
            ]).cast(),
          )
        })
        @host.checked(() => {
          call(
            invoke(el, [v("evaluation")]),
            "replaceChildren",
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(modes, "map", [
                    v((value : V) => {
                      let option : V = call(
                        prop(root, "ownerDocument"),
                        "createElement",
                        [v("option")],
                      )
                      put(option, "value", value) |> ignore
                      put(option, "textContent", lookup(labels, value))
                      |> ignore
                      return option
                    }),
                  ]),
                ]),
              ),
            ]).cast(),
          )
        })
        |> ignore
        @host.checked(() => put(invoke(el, [v("evaluation")]), "value", mode))
        |> ignore
        @host.checked(() => {
          put(
            invoke(el, [v("scope")]),
            "textContent",
            if truthy(followup) {
              v(
                "Original reported pass applies to " +
                string(original_duration) +
                " s trials only. Follow-up: " +
                string(
                  call(
                    call(prop(followup, "evaluations"), "map", [
                      v((value : V) => {
                        v(
                          string(
                            fallback(lookup(labels, prop(value, "mode")), () => {
                              prop(value, "mode")
                            }),
                          ) +
                          ": " +
                          string(prop(prop(value, "summary"), "falls")) +
                          "/" +
                          string(prop(prop(value, "summary"), "trials")) +
                          " falls, mean survival " +
                          string(
                            invoke(number_value.val, [
                              prop(prop(value, "summary"), "mean_survival_s"),
                            ]),
                          ) +
                          " s",
                        )
                      }),
                    ]),
                    "join",
                    [v("; ")],
                  ),
                ) +
                ".",
              )
            } else if truthy(original_duration) {
              v(
                "Maximum trial duration: " +
                string(original_duration) +
                " s. Each recorded trial stops at its fall or time limit. Only the original evaluation is registered.",
              )
            } else {
              v(
                "Only the original recorded trials are registered for this candidate. Their duration does not establish longer-term stability.",
              )
            },
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(el, [v("selection")]),
            "textContent",
            v(
              string(prop(experiment, "experiment_id")) +
              " · training seed " +
              string(prop(candidate, "seed")),
            ),
          )
        })
        |> ignore
        if truthy(embedded) {
          @host.checked(() => {
            put(
              invoke(el, [v("selection")]),
              "textContent",
              v("候选 " + string(prop(candidate, "seed")) + " · 轨迹"),
            )
          })
          |> ignore
        }
        if truthy(remainders) {
          @host.checked(() => {
            put(
              invoke(el, [v("scope")]),
              "textContent",
              v(
                "Known training references · clips " +
                string(prop(protocol, "clip_duration_s")) +
                " s · origins " +
                string(call(prop(protocol, "origins_s"), "join", [v("/")])) +
                " s · remaining durations " +
                string(call(remainders, "join", [v("/")])) +
                " s. Qualification includes each trial's joint, body and root tracking limits.",
              ),
            )
          })
          |> ignore
        }
        if truthy(prop(prop(evidence, "report"), "baseline_role")) {
          @host.checked(() => {
            put(
              invoke(el, [v("scope")]),
              "textContent",
              combine(
                prop(invoke(el, [v("scope")]), "textContent"),
                v(
                  " Baseline: " +
                  string(prop(prop(evidence, "report"), "baseline_role")) +
                  ".",
                ),
              ),
            )
          })
          |> ignore
        }
        let trials : V = prop(
          prop(prop(evidence, "report"), "candidate"),
          "trials",
        )
        let mut restored : V = undef()
        let mut sample : V = undef()
        if truthy(saved) {
          @host.checked(() => {
            restored = call(trials, "findIndex", [
              v((trial : V) => {
                v(same(invoke(trial_key.val, [trial]), prop(saved, "trialKey")))
              }),
            ])
            restored
          })
          |> ignore
          @host.checked(() => {
            sample = coalesce(
              optional_method(
                opt(lookup(trials, restored), "replay"),
                "findIndex",
                [
                  v((frame : V) => {
                    v(same(prop(frame, "time_s"), prop(saved, "timeS")))
                  }),
                ],
              ),
              () => v(-1.0),
            )
            sample
          })
          |> ignore
          if truthy(
              @host.checked(() => {
                fallback(
                  fallback(
                    v(
                      !same(
                        prop(saved, "physicsChecksum"),
                        prop(prop(evidence, "data_ref"), "checksum"),
                      ),
                    ),
                    () => v(!truthy(call(modes, "includes", [mode]))),
                  ),
                  () => v(number(sample) < 0.0),
                )
              }),
            ) {
            return @host.reject(
              make(global_value("Error"), [missing_trial.val]),
            )
          }
        }
        let assessed : V = @host.checked(() => {
          call(trials, "map", [
            v((trial : V) => {
              learning_trial_quality(prop(evidence, "report"), trial)
            }),
          ])
        })
        let failed : V = @host.checked(() => {
          call(trials, "findIndex", [
            v((trial : V, i : V) => {
              fallback(
                invoke(prop(prop(api_bindings, "dependency_3"), "incomplete"), [
                  trial,
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "trialHorizon"),
                    [evidence, trial],
                  ),
                ]),
                () => v(same(opt(lookup(assessed, i), "passed"), v(false))),
              )
            }),
          ])
        })
        @host.checked(() => {
          active = obj([
            ("ei", ei),
            ("ci", ci),
            ("assessed", assessed),
            ("failed", failed),
          ])
          active
        })
        |> ignore
        if truthy(
            @host.checked(() => {
              call(assessed, "every", [global_value("Boolean")])
            }),
          ) {
          let passing : V = @host.checked(() => {
            prop(
              call(assessed, "filter", [v((value : V) => prop(value, "passed"))]),
              "length",
            )
          })
          @host.checked(() => {
            put(invoke(el, [v("quality-summary")]), "hidden", v(false))
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(el, [v("quality-summary")]),
              "textContent",
              v(
                string(passing) +
                "/" +
                string(prop(trials, "length")) +
                " individual trials meet all fixed tracking limits. Full recorded suite: " +
                string(
                  if truthy(prop(candidate, "producer_qualified")) {
                    v("provider reports pass")
                  } else {
                    v("not qualified")
                  },
                ) +
                ".",
              ),
            )
          })
          |> ignore
          if truthy(embedded) {
            @host.checked(() => {
              put(
                invoke(el, [v("quality-summary")]),
                "textContent",
                v(
                  string(passing) +
                  " / " +
                  string(prop(trials, "length")) +
                  " 条轨迹达标 · 完整候选" +
                  string(
                    if truthy(prop(candidate, "producer_qualified")) {
                      v("记录达标")
                    } else {
                      v("未达标")
                    },
                  ),
                ),
              )
            })
            |> ignore
          }
          @host.checked(() => {
            put(
              invoke(el, [v("first-passing")]),
              "hidden",
              v(same(passing, v(0))),
            )
          })
          |> ignore
        }
        @host.checked(() => {
          call(
            invoke(el, [v("trial")]),
            "replaceChildren",
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(trials, "map", [
                    v((trial : V, index : V) => {
                      let option : V = call(
                        prop(root, "ownerDocument"),
                        "createElement",
                        [v("option")],
                      )
                      put(
                        option,
                        "value",
                        invoke(global_value("String"), [index]),
                      )
                      |> ignore
                      put(
                        option,
                        "textContent",
                        v(
                          string(prop(trial, "case_id")) +
                          " · evaluation seed " +
                          string(prop(trial, "seed")) +
                          string(invoke(origin_label.val, [trial])) +
                          " · " +
                          string(prop(trial, "end_reason")) +
                          string(
                            if truthy(lookup(assessed, index)) {
                              if truthy(prop(lookup(assessed, index), "passed")) {
                                v(" · meets tracking limits")
                              } else {
                                v(" · outside tracking limits")
                              }
                            } else {
                              v("")
                            },
                          ),
                        ),
                      )
                      |> ignore
                      return option
                    }),
                  ]),
                ]),
              ),
            ]).cast(),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(el, [v("first-failed")]),
            "hidden",
            v(number(failed) < 0.0),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(el, [v("trial")]),
            "value",
            invoke(global_value("String"), [
              coalesce(restored, () => {
                call(global_value("Math"), "max", [v(0), failed])
              }),
            ]),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(el, [v("provenance")]),
            "textContent",
            v(
              "Experiment: " +
              string(prop(experiment, "experiment_id")) +
              "\nSelected update: " +
              string(prop(candidate, "selected_update")) +
              "\nEvaluation: " +
              string(fallback(lookup(labels, mode), () => mode)) +
              "\nCheckpoint: " +
              string(prop(prop(candidate, "checkpoint_ref"), "uri")) +
              "\nCheckpoint checksum: " +
              string(prop(prop(candidate, "checkpoint_ref"), "checksum")) +
              "\nPhysics evidence: " +
              string(prop(prop(evidence, "data_ref"), "uri")) +
              "\nPhysics checksum: " +
              string(prop(prop(evidence, "data_ref"), "checksum")) +
              "\nSource: MuJoCo physics simulation\nPhysical execution allowed: false",
            ),
          )
        })
        |> ignore
        if truthy(prop(prop(evidence, "report"), "training")) {
          @host.checked(() => {
            put(
              invoke(el, [v("provenance")]),
              "textContent",
              combine(
                prop(invoke(el, [v("provenance")]), "textContent"),
                v(
                  "\nActor origins: " +
                  string(
                    prop(
                      prop(prop(evidence, "report"), "training"),
                      "actor_origin_sampling",
                    ),
                  ) +
                  "\nStudy SHA-256: " +
                  string(
                    prop(
                      prop(prop(evidence, "report"), "training"),
                      "source_study_sha256",
                    ),
                  ) +
                  "\nPaired physical records: " +
                  string(
                    prop(
                      prop(prop(evidence, "report"), "training"),
                      "physical_records_new",
                    ),
                  ) +
                  " new / " +
                  string(
                    prop(
                      prop(prop(evidence, "report"), "training"),
                      "physical_records_reused",
                    ),
                  ) +
                  " reused",
                ),
              ),
            )
          })
          |> ignore
        }
        if truthy(
            opt(prop(prop(evidence, "report"), "training"), "model_replay_mode"),
          ) {
          @host.checked(() => {
            put(
              invoke(el, [v("provenance")]),
              "textContent",
              combine(
                prop(invoke(el, [v("provenance")]), "textContent"),
                v(
                  "\nTraining cycles: " +
                  string(
                    prop(prop(prop(evidence, "report"), "training"), "cycles"),
                  ) +
                  "\nDynamics replay: " +
                  string(
                    prop(
                      prop(prop(evidence, "report"), "training"),
                      "model_replay_mode",
                    ),
                  ) +
                  "\nInitial windows retained: " +
                  string(
                    prop(
                      prop(prop(evidence, "report"), "training"),
                      "initial_anchor_windows",
                    ),
                  ) +
                  " / " +
                  string(
                    prop(
                      prop(prop(evidence, "report"), "training"),
                      "model_replay_window_capacity",
                    ),
                  ) +
                  " window capacity",
                ),
              ),
            )
          })
          |> ignore
        }
        @host.checked(() => {
          put(invoke(el, [v("inspector")]), "hidden", v(false))
        })
        |> ignore
        @host.checked(() => {
          put(invoke(el, [v("empty-inspector")]), "hidden", v(true))
        })
        |> ignore
        @host.checked(() => select_trial(sample)) |> ignore
        if truthy(v(!truthy(embedded))) {
          @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "selectToolTab"), [
              root,
              v("le-panel-inspect"),
            ])
          })
          |> ignore
        }
        @host.checked(() => {
          put(
            invoke(el, [v("status")]),
            "textContent",
            v(
              string(prop(trials, "length")) +
              " candidate trials loaded. " +
              string(
                prop(
                  call(trials, "filter", [
                    v((trial : V) => prop(trial, "failed")),
                  ]),
                  "length",
                ),
              ) +
              " ended in falls.",
            ),
          )
        })
        |> ignore
        if truthy(embedded) {
          @host.checked(() => {
            put(
              invoke(el, [v("status")]),
              "textContent",
              v(
                string(prop(trials, "length")) +
                " 条试验 · " +
                string(
                  prop(
                    call(trials, "filter", [
                      v((trial : V) => prop(trial, "failed")),
                    ]),
                    "length",
                  ),
                ) +
                " 条因跌倒终止",
              ),
            )
          })
          |> ignore
        }
        @host.checked(() => {
          call(invoke(el, [v("selection")]), "setAttribute", [
            v("tabindex"),
            v("-1"),
          ])
        })
        |> ignore
        if truthy(v(!truthy(saved))) {
          @host.checked(() => call(invoke(el, [v("selection")]), "focus", []))
          |> ignore
        }
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          if truthy(v(same(token, generation))) {
            @host.checked(() => clear_inspection()) |> ignore
            @host.checked(() => {
              put(
                invoke(el, [v("status")]),
                "textContent",
                prop(error_value, "message"),
              )
            })
            |> ignore
          }
        }
      }
      undef()
    })
  }
  fn restore_trial(view : V) -> V {
    let ei : V = call(experiments, "findIndex", [
      v((value : V) => {
        v(same(prop(value, "experiment_id"), prop(view, "experimentId")))
      }),
    ])
    let candidate : V = saved_candidate(lookup(experiments, ei), view)
    if truthy(v(!truthy(candidate))) {
      put(invoke(el, [v("status")]), "textContent", missing_trial.val) |> ignore
      return undef()
    }
    ({
      pending = inspect(
        ei,
        call(prop(lookup(experiments, ei), "candidates"), "indexOf", [candidate]),
        prop(view, "mode"),
        view,
      )
      pending
    })
    |> ignore
    return pending
  }
  fn refresh() -> V {
    promise(() => {
      let token : V = {
        generation = combine(generation, v(1))
        generation
      }
      let selected_id : V = @host.checked(() => {
        prop(invoke(el, [v("experiment")]), "value")
      })
      @host.checked(() => clear_inspection()) |> ignore
      @host.checked(() => {
        experiments = sequence([])
        experiments
      })
      |> ignore
      @host.checked(() => {
        call(invoke(el, [v("comparison")]), "replaceChildren", [])
      })
      |> ignore
      @host.checked(() => put(invoke(el, [v("refresh")]), "disabled", v(true)))
      |> ignore
      @host.checked(() => {
        put(
          invoke(el, [v("status")]),
          "textContent",
          v("Loading registered experiments…"),
        )
      })
      |> ignore
      {
        defer @host.checked(() => {
            put(invoke(el, [v("refresh")]), "disabled", v(false))
          })
          |> ignore
        let attempted = wrap_async(() => {
          let result_payload : V = wait(() => {
            read_learning_registry(host_url, fetch_impl)
          })
          if truthy(v(!same(token, generation))) {
            return undef()
          }
          @host.checked(() => {
            experiments = if truthy(robot_id) {
              invoke(
                prop(prop(api_bindings, "dependency_1"), "experimentsForRobot"),
                [result_payload, robot_id],
              )
            } else {
              prop(result_payload, "experiments")
            }
            experiments
          })
          |> ignore
          @host.checked(() => {
            call(
              invoke(el, [v("experiment")]),
              "replaceChildren",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(experiments, "map", [
                      v((value : V) => {
                        let option : V = call(
                          prop(root, "ownerDocument"),
                          "createElement",
                          [v("option")],
                        )
                        put(option, "value", prop(value, "experiment_id"))
                        |> ignore
                        put(option, "textContent", prop(value, "experiment_id"))
                        |> ignore
                        return option
                      }),
                    ]),
                  ]),
                ),
              ]).cast(),
            )
          })
          |> ignore
          if truthy(
              @host.checked(() => {
                call(experiments, "some", [
                  v((value : V) => {
                    v(same(prop(value, "experiment_id"), selected_id))
                  }),
                ])
              }),
            ) {
            @host.checked(() => {
              put(invoke(el, [v("experiment")]), "value", selected_id)
            })
            |> ignore
          }
          @host.checked(() => render_comparison()) |> ignore
          @host.checked(() => {
            put(
              invoke(el, [v("status")]),
              "textContent",
              v(
                string(prop(experiments, "length")) +
                " experiments · recorded simulation only",
              ),
            )
          })
          |> ignore
          return @host.checked(() => {
            obj([
              ("experiments", experiments),
              (
                "experiment_robot_ids",
                fallback(prop(result_payload, "experiment_robot_ids"), () => {
                  obj([])
                }),
              ),
              (
                "replayIds",
                if truthy(
                    call(global_value("Array"), "isArray", [
                      prop(result_payload, "replay_experiment_ids"),
                    ]),
                  ) {
                  prop(result_payload, "replay_experiment_ids")
                } else {
                  sequence([])
                },
              ),
            ])
          })
        })
        match attempted {
          Ok(value) => return value
          Err(thrown) => {
            let error_value = thrown
            if truthy(v(same(token, generation))) {
              @host.checked(() => {
                put(
                  invoke(el, [v("comparison")]),
                  "textContent",
                  v("Experiment list unavailable."),
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(el, [v("status")]),
                  "textContent",
                  prop(error_value, "message"),
                )
              })
              |> ignore
            }
          }
        }
      }
      undef()
    })
  }
  if truthy(v(!truthy(embedded))) {
    call(prop(root, "ownerDocument"), "addEventListener", [
      v("click"),
      v((event : V) => {
        let button : V = optional_method(prop(event, "target"), "closest", [
          v("[data-open-learning-experiments]"),
        ])
        if truthy(button) {
          ({
            opener = button
            opener
          })
          |> ignore
          call(dialog, "showModal", []) |> ignore
          invoke(prop(prop(api_bindings, "dependency_2"), "selectToolTab"), [
            root,
            v("le-panel-compare"),
          ])
          |> ignore
          ({
            pending = refresh()
            pending
          })
          |> ignore
        }
        undef()
      }),
    ])
    |> ignore
  }
  call(invoke(el, [v("comparison")]), "addEventListener", [
    v("click"),
    v((event : V) => {
      let button : V = optional_method(prop(event, "target"), "closest", [
        v("[data-experiment]"),
      ])
      if truthy(button) {
        ({
          pending = inspect(
            invoke(global_value("Number"), [
              prop(prop(button, "dataset"), "experiment"),
            ]),
            invoke(global_value("Number"), [
              prop(prop(button, "dataset"), "candidate"),
            ]),
            undef(),
            undef(),
          )
          pending
        })
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("refresh")]), "addEventListener", [
    v("click"),
    v(() => {
      ({
        pending = refresh()
        pending
      })
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("experiment")]), "addEventListener", [
    v("change"),
    v(() => {
      ({
        generation = combine(generation, v(1))
        generation
      })
      |> ignore
      clear_inspection() |> ignore
      render_comparison() |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("evaluation")]), "addEventListener", [
    v("change"),
    v(() => {
      if truthy(active) {
        ({
          pending = inspect(
            prop(active, "ei"),
            prop(active, "ci"),
            prop(invoke(el, [v("evaluation")]), "value"),
            undef(),
          )
          pending
        })
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("trial")]), "addEventListener", [
    v("change"),
    v(() => select_trial(undef())),
  ])
  |> ignore
  call(invoke(el, [v("first-failed")]), "addEventListener", [
    v("click"),
    v(() => {
      if truthy(
          fallback(v(!truthy(active)), () => {
            v(number(prop(active, "failed")) < 0.0)
          }),
        ) {
        return undef()
      }
      put(
        invoke(el, [v("trial")]),
        "value",
        invoke(global_value("String"), [prop(active, "failed")]),
      )
      |> ignore
      select_trial(undef()) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("tail")]), "addEventListener", [
    v("click"),
    v(() => invoke(seek, [opt(opt(draft, "window"), "start")])),
  ])
  |> ignore
  call(invoke(el, [v("earlier")]), "addEventListener", [
    v("click"),
    v(() => invoke(seek, [opt(opt(draft, "window"), "earlier")])),
  ])
  |> ignore
  call(invoke(el, [v("divergence")]), "addEventListener", [
    v("click"),
    v(() => invoke(seek, [opt(opt(draft, "difference"), "index")])),
  ])
  |> ignore
  call(invoke(el, [v("assess")]), "addEventListener", [
    v("click"),
    v(() => assess(undef())),
  ])
  |> ignore
  call(invoke(el, [v("plan")]), "addEventListener", [
    v("input"),
    v(() => {
      call(plans, "set", [plan_key, prop(invoke(el, [v("plan")]), "value")])
      |> ignore
      put(
        invoke(el, [v("decision")]),
        "textContent",
        v("Recheck the edited plan."),
      )
      |> ignore
      put(invoke(el, [v("reasons")]), "textContent", v("")) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("export")]), "addEventListener", [
    v("click"),
    v(() => assess(v(true))),
  ])
  |> ignore
  call(invoke(el, [v("first-passing")]), "addEventListener", [
    v("click"),
    v(() => {
      if truthy(v(!truthy(evidence))) {
        return undef()
      }
      let index : V = call(prop(active, "assessed"), "findIndex", [
        v((quality : V) => opt(quality, "passed")),
      ])
      if truthy(v(number(index) >= 0.0)) {
        put(
          invoke(el, [v("trial")]),
          "value",
          invoke(global_value("String"), [index]),
        )
        |> ignore
        select_trial(undef()) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("cursor")]), "addEventListener", [
    v("input"),
    v(() => {
      invoke(seek, [
        invoke(global_value("Number"), [
          prop(invoke(el, [v("cursor")]), "value"),
        ]),
      ])
    }),
  ])
  |> ignore
  call(invoke(el, [v("prev")]), "addEventListener", [
    v("click"),
    v(() => invoke(seek, [v(number(cursor) - 1.0)])),
  ])
  |> ignore
  call(invoke(el, [v("next")]), "addEventListener", [
    v("click"),
    v(() => invoke(seek, [combine(cursor, v(1))])),
  ])
  |> ignore
  call(invoke(el, [v("end")]), "addEventListener", [
    v("click"),
    v(() => {
      invoke(seek, [
        v(number(opt(opt(opt(draft, "candidate"), "replay"), "length")) - 1.0),
      ])
    }),
  ])
  |> ignore
  call(invoke(el, [v("close")]), "addEventListener", [
    v("click"),
    v(() => optional_method(dialog, "close", [])),
  ])
  |> ignore
  optional_method(dialog, "addEventListener", [
    v("close"),
    v(() => {
      ({
        generation = combine(generation, v(1))
        generation
      })
      |> ignore
      put(invoke(el, [v("refresh")]), "disabled", v(false)) |> ignore
      optional_method(opener, "focus", []) |> ignore
      undef()
    }),
  ])
  |> ignore
  if truthy(embedded) {
    put(invoke(el, [v("panel-inspect")]), "hidden", v(false)) |> ignore
  }
  return obj([
    ("restoreTrial", v(restore_trial)),
    (
      "refresh",
      v(() => {
        ({
          pending = refresh()
          pending
        })
        |> ignore
        return pending
      }),
    ),
    (
      "inspect",
      v((ei : V, ci : V, mode : V) => {
        ({
          pending = inspect(ei, ci, mode, undef())
          pending
        })
        |> ignore
        return pending
      }),
    ),
    (
      "selectExperiment",
      v((id : V) => {
        if truthy(
            call(experiments, "some", [
              v((value : V) => v(same(prop(value, "experiment_id"), id))),
            ]),
          ) {
          put(invoke(el, [v("experiment")]), "value", id) |> ignore
          ({
            generation = combine(generation, v(1))
            generation
          })
          |> ignore
          clear_inspection() |> ignore
          render_comparison() |> ignore
          if truthy(embedded) {
            put(invoke(el, [v("status")]), "textContent", v("")) |> ignore
          }
        }
        undef()
      }),
    ),
    ("whenIdle", v(() => { return pending })),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  escape.val = v((value : V) => {
    call(invoke(global_value("String"), [value]), "replace", [
      make(global_value("RegExp"), [v("[&<>\"']"), v("g")]),
      v((c : V) => {
        lookup(
          obj([
            ("&", v("&amp;")),
            ("<", v("&lt;")),
            (">", v("&gt;")),
            ("\"", v("&quot;")),
            ("'", v("&#39;")),
          ]),
          c,
        )
      }),
    ])
  })
  number_value.val = v((value : V, arg_1 : V) => {
    let digits : V = default_value(arg_1, () => v(3))
    if truthy(call(global_value("Number"), "isFinite", [value])) {
      call(value, "toFixed", [digits])
    } else {
      v("Unavailable")
    }
  })
  trial_key.val = v((trial : V) => {
    call(global_value("JSON"), "stringify", [
      sequence([
        prop(trial, "case_id"),
        prop(trial, "seed"),
        coalesce(prop(trial, "reference_start_step"), () => absent),
      ]),
    ])
  })
  followups.val = obj([
    ("repeat-two-second", v("Repeat 2 s trials")),
    ("fresh-two-second", v("Fresh 2 s trials")),
    ("fresh-ten-second", v("Extended 10 s trials")),
  ])
  missing_trial.val = v(
    "The saved trial or sample has changed or is missing. Choose a candidate to inspect its current trials.",
  )
  origin_label.val = v((trial : V) => {
    if truthy(v(!exists(prop(trial, "reference_start_step")))) {
      v("")
    } else {
      v(
        " · reference origin " +
        string(
          invoke(number_value.val, [prop(trial, "reference_start_time_s")]),
        ) +
        " s · requested " +
        string(invoke(number_value.val, [prop(trial, "requested_seconds")])) +
        " s",
      )
    }
  })
  quality_labels.val = obj([
    ("completion", v("full duration")),
    ("joint_rmse_rad", v("joint RMSE")),
    ("body_position_rmse_m", v("body position RMSE")),
    ("root_position_rmse_m", v("root position RMSE")),
    ("root_orientation_rmse_rad", v("root angle RMSE")),
  ])
  trace_x.val = v((t : V, end : V) => {
    combine(
      v(4),
      v(
        number(
          if truthy(v(number(end) > 0.0)) {
            v(number(t) / number(end))
          } else {
            v(0)
          },
        ) *
        688.0,
      ),
    )
  })
  cursor_path.val = v((t : V, end : V) => {
    v("M " + string(invoke(trace_x.val, [t, end])) + " 8 V 176")
  })
  obj([
    (
      "pairLearningTrial",
      prop(prop(api_bindings, "dependency_4"), "pairLearningTrial"),
    ),
    ("learningTrialQuality", v(learning_trial_quality)),
    ("inspectLearningExperiments", v(inspect_learning_experiments)),
    ("readLearningRegistry", v(read_learning_registry)),
    ("savedCandidate", v(saved_candidate)),
    ("inspectLearningPhysics", v(inspect_learning_physics)),
    ("learningObservation", v(learning_observation)),
    ("learningTraceSVG", v(learning_trace_s_v_g)),
    ("mountLearningExperiments", v(mount_learning_experiments)),
  ])
}
