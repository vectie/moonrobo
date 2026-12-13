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
  optional_lookup,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let alignment : Ref[V] = Ref(undef())

///|
let hashes : Ref[V] = Ref(undef())

///|
let basis : Ref[V] = Ref(undef())

///|
let channels : Ref[V] = Ref(undef())

///|
let tolerance : Ref[V] = Ref(undef())

///|
let filled : Ref[V] = Ref(undef())

///|
let digest : Ref[V] = Ref(undef())

///|
let bare : Ref[V] = Ref(undef())

///|
let valid : Ref[V] = Ref(undef())

///|
let unique_list : Ref[V] = Ref(undef())

///|
fn reference_context(report : V, source : V) -> V {
  let target : V = prop(report, "tracking_quality_target")
  let study : V = coalesce(
    opt(prop(report, "training"), "source_study_sha256"),
    () => prop(report, "source_study_sha256"),
  )
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(v(!same(opt(source, "status"), v("bound"))), () => {
                  v(
                    !truthy(
                      invoke(digest.val, [
                        prop(source, "reference_manifest_sha256"),
                      ]),
                    ),
                  )
                }),
                () => {
                  v(
                    !same(
                      invoke(bare.val, [
                        prop(source, "reference_manifest_sha256"),
                      ]),
                      invoke(bare.val, [
                        opt(target, "reference_manifest_sha256"),
                      ]),
                    ),
                  )
                },
              ),
              () => {
                v(!truthy(invoke(digest.val, [prop(source, "study_sha256")])))
              },
            ),
            () => {
              then_value(study, () => {
                v(
                  !same(
                    invoke(bare.val, [prop(source, "study_sha256")]),
                    invoke(bare.val, [study]),
                  ),
                )
              })
            },
          ),
          () => {
            then_value(v(exists(prop(target, "dt_s"))), () => {
              v(!same(prop(source, "dt_s"), prop(target, "dt_s")))
            })
          },
        ),
        () => {
          v(!truthy(invoke(unique_list.val, [prop(source, "training_ids")])))
        },
      ),
    ) {
    return absent
  }
  return source
}

///|
fn conditions(
  report : V,
  side : V,
  trial : V,
  evidence : V,
  reference : V,
) -> V {
  let target : V = prop(report, "tracking_quality_target")
  let dt : V = coalesce(opt(target, "dt_s"), () => opt(reference, "dt_s"))
  let loaded : V = optional_lookup(opt(reference, "models"), side)
  let shared : V = obj([
    ("task", opt(prop(report, "evaluation_protocol"), "kind")),
    (
      "evaluation_mode",
      coalesce(
        coalesce(prop(evidence, "evaluation_mode"), () => {
          prop(report, "evaluation_mode")
        }),
        () => v("original"),
      ),
    ),
    (
      "clock_hz",
      if truthy(
          then_value(call(global_value("Number"), "isFinite", [dt]), () => {
            v(number(dt) > 0.0)
          }),
        ) {
        v(1.0 / number(dt))
      } else {
        undef()
      },
    ),
    ("scoring", opt(target, "format")),
    (
      "reference_sha256",
      optional_lookup(opt(reference, "clip_hashes"), prop(trial, "case_id")),
    ),
    ("scene_sha256", opt(reference, "scene_sha256")),
    ("simulator_version", opt(reference, "simulator_version")),
    ("joints_sha256", opt(reference, "joints_sha256")),
  ])
  let values : V = obj([])
  let conflicts : V = sequence([])
  for key in entries(basis.val) {
    let shared_value : V = if truthy(v(same(key, v("body_sha256")))) {
      undef()
    } else {
      lookup(report, key)
    }
    let recorded : V = call(
      call(
        sequence([
          lookup(trial, key),
          lookup(lookup(report, side), key),
          optional_lookup(loaded, key),
          shared_value,
          lookup(shared, key),
        ]),
        "filter",
        [
          v((v_value : V) => {
            then_value(v(exists(v_value)), () => v(!same(v_value, v(""))))
          }),
        ],
      ),
      "map",
      [
        v((v_value : V) => {
          if truthy(call(hashes.val, "includes", [key])) {
            invoke(bare.val, [v_value])
          } else {
            v_value
          }
        }),
      ],
    )
    put(values, string(key), coalesce(lookup(recorded, v(0)), () => v("")))
    |> ignore
    if truthy(
        v(number(prop(make(global_value("Set"), [recorded]), "size")) > 1.0),
      ) {
      call(conflicts, "push", [key]) |> ignore
    }
  }
  return obj([("values", values), ("conflicts", conflicts)])
}

///|
fn pair_learning_trial(report : V, index : V, arg_2 : V) -> V {
  let evidence : V = default_value(arg_2, () => obj([]))
  let candidate : V = lookup(prop(prop(report, "candidate"), "trials"), index)
  if truthy(v(!truthy(candidate))) {
    return throw_value(
      make(global_value("Error"), [v("Select a recorded trial.")]),
    )
  }
  let reference : V = reference_context(
    report,
    prop(evidence, "reference_context"),
  )
  let left : V = conditions(
    report,
    v("candidate"),
    candidate,
    evidence,
    reference,
  )
  let same_case : V = call(prop(prop(report, "baseline"), "trials"), "filter", [
    v((row : V) => {
      then_value(v(same(prop(row, "case_id"), prop(candidate, "case_id"))), () => {
        v(same(prop(row, "seed"), prop(candidate, "seed")))
      })
    }),
  ])
  let matches : V = call(same_case, "filter", [
    v((row : V) => {
      call(alignment.val, "every", [
        v((key : V) => v(same(lookup(row, key), lookup(candidate, key)))),
      ])
    }),
  ])
  let prior : V = if truthy(v(same(prop(matches, "length"), v(1)))) {
    lookup(matches, v(0))
  } else {
    absent
  }
  let right : V = if truthy(prior) {
    conditions(report, v("baseline"), prior, evidence, reference)
  } else {
    absent
  }
  let mut mismatch : V = undef()
  if truthy(v(!truthy(prop(same_case, "length")))) {
    ({
      mismatch = sequence([v("case_id"), v("seed")])
      mismatch
    })
    |> ignore
  } else if truthy(v(scalar(matches, "length") > 1.0)) {
    ({
      mismatch = sequence([v("ambiguous_baseline")])
      mismatch
    })
    |> ignore
  } else if truthy(v(!truthy(prior))) {
    ({
      mismatch = call(alignment.val, "filter", [
        v((key : V) => {
          call(same_case, "some", [
            v((row : V) => v(!same(lookup(row, key), lookup(candidate, key)))),
          ])
        }),
      ])
      mismatch
    })
    |> ignore
  } else {
    let conflicts : V = make(global_value("Set"), [
      sequence(
        spread([
          v(call(global_value("Array"), "from", [prop(left, "conflicts")])),
          v(call(global_value("Array"), "from", [prop(right, "conflicts")])),
        ]).cast(),
      ),
    ])
    for key in entries(basis.val) {
      let a : V = lookup(prop(left, "values"), key)
      let b : V = lookup(prop(right, "values"), key)
      if truthy(
          fallback(
            fallback(
              then_value(v(!same(a, v(""))), () => {
                v(!truthy(invoke(valid.val, [key, a])))
              }),
              () => {
                then_value(v(!same(b, v(""))), () => {
                  v(!truthy(invoke(valid.val, [key, b])))
                })
              },
            ),
            () => {
              then_value(
                then_value(v(!same(a, v(""))), () => v(!same(b, v("")))),
                () => v(!same(a, b)),
              )
            },
          ),
        ) {
        call(conflicts, "add", [key]) |> ignore
      }
    }
    ({
      mismatch = sequence(
        spread([v(call(global_value("Array"), "from", [conflicts]))]).cast(),
      )
      mismatch
    })
    |> ignore
  }
  let unknown : V = call(basis.val, "filter", [
    v((key : V) => {
      fallback(
        v(!truthy(invoke(valid.val, [key, lookup(prop(left, "values"), key)]))),
        () => {
          v(
            !truthy(
              invoke(valid.val, [
                key,
                optional_lookup(opt(right, "values"), key),
              ]),
            ),
          )
        },
      )
    }),
  ])
  if truthy(v(!exists(prop(candidate, "reference_start_step")))) {
    call(unknown, "push", [v("reference_start_step")]) |> ignore
  }
  if truthy(
      v(
        !truthy(
          call(global_value("Number"), "isFinite", [
            trial_horizon(evidence, candidate),
          ]),
        ),
      ),
    ) {
    call(unknown, "push", [v("requested_seconds")]) |> ignore
  }
  if truthy(
      then_value(
        fallback(prop(evidence, "reference_context"), () => {
          opt(
            prop(report, "tracking_quality_target"),
            "reference_manifest_sha256",
          )
        }),
        () => {
          v(
            !truthy(
              optional_lookup(
                opt(reference, "clip_hashes"),
                prop(candidate, "case_id"),
              ),
            ),
          )
        },
      ),
    ) {
    call(unknown, "push", [v("reference_context")]) |> ignore
  }
  return obj([
    ("candidate", candidate),
    ("baseline", if truthy(prop(mismatch, "length")) { absent } else { prior }),
    ("mismatch", mismatch),
    ("unknown", unknown),
    (
      "comparison",
      if truthy(prop(mismatch, "length")) {
        v("unmatched")
      } else if truthy(prop(unknown, "length")) {
        v("provisional")
      } else {
        v("matched")
      },
    ),
    (
      "recorded",
      obj([
        ("candidate", prop(left, "values")),
        ("baseline", coalesce(opt(right, "values"), () => obj([]))),
      ]),
    ),
  ])
}

///|
fn first_difference(arg_0 : V) -> V {
  let group_5216 : V = arg_0
  let baseline : V = prop(group_5216, "baseline")
  let candidate : V = prop(group_5216, "candidate")
  if truthy(v(!truthy(baseline))) {
    return absent
  }
  let mut j : V = v(0)
  for element_5297 in entries(call(prop(candidate, "replay"), "entries", [])) {
    let group_5297 : V = element_5297
    let index : V = opt(group_5297, "0")
    let frame : V = opt(group_5297, "1")
    while truthy(
            v(
              number(opt(lookup(prop(baseline, "replay"), j), "time_s")) <
              number(prop(frame, "time_s")) - number(tolerance.val),
            ),
          ) {
      ({
        let prior = j
        ({
          j = combine(j, v(1))
          j
        })
        |> ignore
        prior
      })
      |> ignore
    }
    let other : V = lookup(prop(baseline, "replay"), j)
    if truthy(v(!truthy(other))) {
      break
    }
    if truthy(
        v(
          number(
            call(global_value("Math"), "abs", [
              v(number(prop(frame, "time_s")) - number(prop(other, "time_s"))),
            ]),
          ) >
          number(tolerance.val),
        ),
      ) {
      continue
    }
    let channel : V = call(channels.val, "find", [
      v((key : V) => {
        then_value(
          then_value(
            call(global_value("Number"), "isFinite", [lookup(frame, key)]),
            () => call(global_value("Number"), "isFinite", [lookup(other, key)]),
          ),
          () => {
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(number(lookup(frame, key)) - number(lookup(other, key))),
                ]),
              ) >
              number(tolerance.val),
            )
          },
        )
      }),
    ])
    if truthy(channel) {
      return obj([
        ("index", index),
        ("time_s", prop(frame, "time_s")),
        ("channel", channel),
        ("baseline", lookup(other, channel)),
        ("candidate", lookup(frame, channel)),
      ])
    }
  }
  return absent
}

///|
fn trial_horizon(evidence : V, trial : V) -> V {
  if truthy(
      call(global_value("Number"), "isFinite", [
        prop(trial, "requested_seconds"),
      ]),
    ) {
    return prop(trial, "requested_seconds")
  }
  if truthy(v(same(prop(evidence, "evaluation_mode"), v("fresh-ten-second")))) {
    return v(10)
  }
  if truthy(
      fallback(
        v(same(prop(evidence, "evaluation_mode"), v("repeat-two-second"))),
        () => v(same(prop(evidence, "evaluation_mode"), v("fresh-two-second"))),
      ),
    ) {
    return v(2)
  }
  if truthy(
      fallback(v(!truthy(prop(evidence, "evaluation_mode"))), () => {
        v(same(prop(evidence, "evaluation_mode"), v("original")))
      }),
    ) {
    return coalesce(
      coalesce(prop(evidence, "original_duration_s"), () => {
        opt(prop(evidence, "followup"), "original_duration_s")
      }),
      () => absent,
    )
  }
  return absent
}

///|
fn incomplete(trial : V, arg_1 : V) -> V {
  let horizon : V = default_value(arg_1, () => prop(trial, "requested_seconds"))
  return fallback(
    fallback(prop(trial, "failed"), () => {
      call(sequence([v("fall"), v("fallen")]), "includes", [
        prop(trial, "end_reason"),
      ])
    }),
    () => {
      then_value(call(global_value("Number"), "isFinite", [horizon]), () => {
        fallback(
          v(
            !truthy(
              call(global_value("Number"), "isFinite", [
                prop(trial, "simulated_seconds"),
              ]),
            ),
          ),
          () => {
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(number(prop(trial, "simulated_seconds")) - number(horizon)),
                ]),
              ) >
              number(tolerance.val),
            )
          },
        )
      })
    },
  )
}

///|
fn failure_window(trial : V, horizon : V, clock_hz : V) -> V {
  if truthy(v(!truthy(incomplete(trial, horizon)))) {
    return absent
  }
  let frames : V = prop(trial, "replay")
  let start : V = call(frames, "findIndex", [
    v((frame : V) => {
      v(
        number(prop(frame, "time_s")) >=
        number(prop(call(frames, "at", [v(-1.0)]), "time_s")) -
        2.0 -
        number(tolerance.val),
      )
    }),
  ])
  let mut streak : V = v(0)
  for i = v(0)
      truthy(
       then_value(v(number(i) < number(start)), () => {
         invoke(valid.val, [v("clock_hz"), clock_hz])
       }),
     )
      i = v(number(i) + 1.0) {
    let frame : V = lookup(frames, i)
    if truthy(
        then_value(i, () => {
          v(
            number(
              call(global_value("Math"), "abs", [
                v(
                  number(prop(frame, "time_s")) -
                  number(prop(lookup(frames, v(number(i) - 1.0)), "time_s")) -
                  1.0 / number(clock_hz),
                ),
              ]),
            ) >
            number(tolerance.val),
          )
        }),
      ) {
      ({
        streak = v(0)
        streak
      })
      |> ignore
    }
    ({
      streak = if truthy(
          then_value(
            call(global_value("Number"), "isFinite", [
              prop(frame, "body_position_error_m"),
            ]),
            () => v(number(prop(frame, "body_position_error_m")) > 0.05),
          ),
        ) {
        combine(streak, v(1))
      } else {
        v(0)
      }
      streak
    })
    |> ignore
    if truthy(v(same(streak, v(5)))) {
      return obj([("start", start), ("earlier", i)])
    }
  }
  return obj([("start", start), ("earlier", absent)])
}

///|
fn review_draft(evidence : V, checkpoint : V, index : V, quality : V) -> V {
  let group_7571 : V = evidence
  let report : V = prop(group_7571, "report")
  let pair : V = pair_learning_trial(report, index, evidence)
  let trial : V = prop(pair, "candidate")
  let horizon : V = trial_horizon(evidence, trial)
  let source : V = reference_context(
    report,
    prop(evidence, "reference_context"),
  )
  let target : V = prop(report, "tracking_quality_target")
  let known : V = sequence([
    opt(source, "training_ids"),
    opt(prop(report, "training"), "reference_ids"),
    opt(target, "reference_ids"),
  ])
  let training_ids : V = sequence(
    spread([
      v(
        call(global_value("Array"), "from", [
          make(global_value("Set"), [
            call(
              call(
                call(known, "filter", [prop(global_value("Array"), "isArray")]),
                "flat",
                [],
              ),
              "filter",
              [filled.val],
            ),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let seen : V = make(global_value("Set"), [
    call(
      sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              prop(prop(report, "candidate"), "trials"),
            ]),
          ),
          v(
            call(global_value("Array"), "from", [
              prop(prop(report, "baseline"), "trials"),
            ]),
          ),
        ]).cast(),
      ),
      "map",
      [v((t : V) => prop(t, "case_id"))],
    ),
  ])
  return merge([
    obj([
      ("format", v("moonrobo.trial-review.v1")),
      ("source", v("recorded-simulation")),
      ("experiment_id", prop(evidence, "experiment_id")),
      ("training_seed", prop(evidence, "seed")),
      ("physics", prop(evidence, "data_ref")),
      ("checkpoint", checkpoint),
    ]),
    pair,
    obj([
      ("horizon", horizon),
      ("reference_context", source),
      ("training_ids", training_ids),
      (
        "evaluated_ids",
        sequence(
          spread([v(call(global_value("Array"), "from", [seen]))]).cast(),
        ),
      ),
      ("quality", quality),
      ("difference", first_difference(pair)),
      (
        "window",
        failure_window(
          trial,
          horizon,
          prop(prop(prop(pair, "recorded"), "candidate"), "clock_hz"),
        ),
      ),
      (
        "expected",
        obj([
          ("completed", v(true)),
          ("requested_seconds", horizon),
          (
            "limits",
            fallback(
              opt(
                prop(prop(evidence, "report"), "tracking_quality_target"),
                "maximum_per_trial",
              ),
              () => absent,
            ),
          ),
        ]),
      ),
      (
        "result",
        obj([
          (
            "completed",
            then_value(v(!truthy(incomplete(trial, horizon))), () => {
              call(global_value("Number"), "isFinite", [horizon])
            }),
          ),
          ("end_reason", prop(trial, "end_reason")),
          ("last", call(prop(trial, "replay"), "at", [v(-1.0)])),
        ]),
      ),
      (
        "plan",
        merge([
          obj([]),
          prop(prop(pair, "recorded"), "candidate"),
          obj([
            (
              "baseline",
              fallback(opt(prop(pair, "baseline"), "episode_id"), () => v("")),
            ),
            (
              "reference_samples",
              if truthy(invoke(unique_list.val, [opt(target, "reference_ids")])) {
                sequence(
                  spread([
                    v(
                      call(global_value("Array"), "from", [
                        prop(target, "reference_ids"),
                      ]),
                    ),
                  ]).cast(),
                )
              } else {
                sequence([])
              },
            ),
            ("held_out", sequence([])),
            ("stopping_rule", v("")),
            (
              "frozen_actor_sha256",
              fallback(opt(checkpoint, "checksum"), () => v("")),
            ),
            (
              "baseline_context",
              merge([obj([]), prop(prop(pair, "recorded"), "baseline"), obj([])]),
            ),
          ]),
        ]),
      ),
    ]),
  ])
}

///|
fn training_review(draft : V, plan : V) -> V {
  let group_9212 : V = draft
  let candidate : V = prop(group_9212, "candidate")
  let baseline : V = prop(group_9212, "baseline")
  let horizon : V = prop(group_9212, "horizon")
  let checkpoint : V = prop(group_9212, "checkpoint")
  let missing : V = sequence([])
  let changed : V = sequence([])
  for key in entries(basis.val) {
    let current : V = lookup(plan, key)
    let prior : V = optional_lookup(prop(plan, "baseline_context"), key)
    if truthy(v(!truthy(invoke(valid.val, [key, current])))) {
      call(missing, "push", [key]) |> ignore
    }
    if truthy(v(!truthy(invoke(valid.val, [key, prior])))) {
      call(missing, "push", [combine(v("baseline_context."), key)]) |> ignore
    }
    let fixed : V = prop(draft, "recorded")
    if truthy(
        fallback(
          fallback(
            then_value(
              then_value(invoke(valid.val, [key, current]), () => {
                invoke(valid.val, [key, prior])
              }),
              () => {
                v(!same(invoke(bare.val, [current]), invoke(bare.val, [prior])))
              },
            ),
            () => {
              then_value(lookup(prop(fixed, "candidate"), key), () => {
                v(
                  !same(
                    invoke(bare.val, [lookup(prop(fixed, "candidate"), key)]),
                    invoke(bare.val, [current]),
                  ),
                )
              })
            },
          ),
          () => {
            then_value(lookup(prop(fixed, "baseline"), key), () => {
              v(
                !same(
                  invoke(bare.val, [lookup(prop(fixed, "baseline"), key)]),
                  invoke(bare.val, [prior]),
                ),
              )
            })
          },
        ),
      ) {
      call(changed, "push", [key]) |> ignore
    }
  }
  for key in entries(sequence([v("baseline"), v("stopping_rule")])) {
    if truthy(v(!truthy(invoke(filled.val, [lookup(plan, key)])))) {
      call(missing, "push", [key]) |> ignore
    }
  }
  if truthy(
      then_value(opt(baseline, "episode_id"), () => {
        v(!same(prop(plan, "baseline"), prop(baseline, "episode_id")))
      }),
    ) {
    call(changed, "push", [v("baseline")]) |> ignore
  }
  if truthy(
      v(!truthy(invoke(unique_list.val, [prop(plan, "reference_samples")]))),
    ) {
    call(missing, "push", [v("reference_samples")]) |> ignore
  }
  let seen : V = make(global_value("Set"), [
    sequence(
      spread([
        v(call(global_value("Array"), "from", [prop(draft, "training_ids")])),
        v(call(global_value("Array"), "from", [prop(draft, "evaluated_ids")])),
        v(
          call(global_value("Array"), "from", [
            if truthy(
                call(global_value("Array"), "isArray", [
                  prop(plan, "reference_samples"),
                ]),
              ) {
              prop(plan, "reference_samples")
            } else {
              sequence([])
            },
          ]),
        ),
      ]).cast(),
    ),
  ])
  if truthy(
      fallback(v(!truthy(invoke(unique_list.val, [prop(plan, "held_out")]))), () => {
        call(prop(plan, "held_out"), "some", [
          v((id : V) => call(seen, "has", [id])),
        ])
      }),
    ) {
    call(missing, "push", [v("held_out")]) |> ignore
  }
  if truthy(call(prop(draft, "unknown"), "includes", [v("reference_context")])) {
    call(missing, "push", [v("reference_context")]) |> ignore
  }
  if truthy(
      fallback(
        v(!truthy(invoke(digest.val, [prop(plan, "frozen_actor_sha256")]))),
        () => {
          v(
            !same(
              prop(plan, "frozen_actor_sha256"),
              opt(checkpoint, "checksum"),
            ),
          )
        },
      ),
    ) {
    call(missing, "push", [v("frozen_actor_sha256")]) |> ignore
  }
  if truthy(
      fallback(
        fallback(
          fallback(
            v(!truthy(invoke(filled.val, [prop(candidate, "case_id")]))),
            () => {
              v(
                !truthy(
                  call(global_value("Number"), "isSafeInteger", [
                    prop(candidate, "seed"),
                  ]),
                ),
              )
            },
          ),
          () => {
            v(
              !truthy(
                call(global_value("Number"), "isSafeInteger", [
                  prop(candidate, "reference_start_step"),
                ]),
              ),
            )
          },
        ),
        () => v(number(prop(candidate, "reference_start_step")) < 0.0),
      ),
    ) {
    call(missing, "push", [v("clip_seed_origin")]) |> ignore
  }
  if truthy(
      fallback(
        v(!truthy(call(global_value("Number"), "isFinite", [horizon]))),
        () => v(number(horizon) <= 0.0),
      ),
    ) {
    call(missing, "push", [v("requested_seconds")]) |> ignore
  }
  if truthy(v(!truthy(baseline))) {
    call(missing, "push", [v("matching_baseline")]) |> ignore
  }
  if truthy(
      fallback(v(!truthy(prop(prop(draft, "expected"), "limits"))), () => {
        v(!truthy(prop(draft, "quality")))
      }),
    ) {
    call(missing, "push", [v("tracking_limits")]) |> ignore
  }
  let failed : V = invoke(global_value("Boolean"), [
    fallback(incomplete(candidate, horizon), () => {
      v(same(opt(prop(draft, "quality"), "passed"), v(false)))
    }),
  ])
  return obj([
    ("missing", missing),
    ("changed", changed),
    ("failed", failed),
    (
      "reviewable",
      then_value(
        then_value(v(!truthy(prop(missing, "length"))), () => {
          v(!truthy(prop(changed, "length")))
        }),
        () => v(!truthy(failed)),
      ),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  alignment.val = sequence([
    v("reference_start_step"),
    v("reference_start_time_s"),
    v("requested_seconds"),
  ])
  hashes.val = sequence([
    v("body_sha256"),
    v("scene_sha256"),
    v("joints_sha256"),
    v("reference_sha256"),
  ])
  basis.val = sequence(
    spread([
      sequence([v("task")]),
      v(call(global_value("Array"), "from", [hashes.val])),
      sequence([v("simulator_version")]),
      sequence([v("clock_hz")]),
      sequence([v("scoring")]),
      sequence([v("evaluation_mode")]),
    ]).cast(),
  )
  channels.val = sequence([
    v("root_height_m"),
    v("upright_z"),
    v("contacts"),
    v("root_position_error_m"),
    v("body_position_error_m"),
    v("root_orientation_error_rad"),
  ])
  tolerance.val = v(1.0e-9)
  filled.val = v((value : V) => {
    then_value(v(same(v(type_name(value)), v("string"))), () => {
      invoke(global_value("Boolean"), [call(value, "trim", [])])
    })
  })
  digest.val = v((value : V) => {
    then_value(v(same(v(type_name(value)), v("string"))), () => {
      call(
        make(global_value("RegExp"), [v("^(sha256:)?[a-f0-9]{64}$"), v("")]),
        "test",
        [value],
      )
    })
  })
  bare.val = v((value : V) => {
    if truthy(invoke(digest.val, [value])) {
      call(value, "replace", [
        make(global_value("RegExp"), [v("^sha256:"), v("")]),
        v(""),
      ])
    } else {
      value
    }
  })
  valid.val = v((key : V, value : V) => {
    if truthy(v(same(key, v("clock_hz")))) {
      then_value(call(global_value("Number"), "isFinite", [value]), () => {
        v(number(value) > 0.0)
      })
    } else if truthy(call(hashes.val, "includes", [key])) {
      invoke(digest.val, [value])
    } else {
      invoke(filled.val, [value])
    }
  })
  unique_list.val = v((values : V) => {
    then_value(
      then_value(
        then_value(call(global_value("Array"), "isArray", [values]), () => {
          v(scalar(values, "length") > 0.0)
        }),
        () => {
          call(values, "every", [
            v((id : V) => {
              then_value(invoke(filled.val, [id]), () => {
                v(same(id, call(id, "trim", [])))
              })
            }),
          ])
        },
      ),
      () => {
        v(
          same(
            prop(make(global_value("Set"), [values]), "size"),
            prop(values, "length"),
          ),
        )
      },
    )
  })
  obj([
    ("pairLearningTrial", v(pair_learning_trial)),
    ("firstDifference", v(first_difference)),
    ("trialHorizon", v(trial_horizon)),
    ("incomplete", v(incomplete)),
    ("failureWindow", v(failure_window)),
    ("reviewDraft", v(review_draft)),
    ("trainingReview", v(training_review)),
  ])
}
