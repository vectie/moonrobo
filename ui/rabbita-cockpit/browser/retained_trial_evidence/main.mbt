///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  make,
  lookup,
  truthy,
  number,
  same,
  obj,
  sequence,
  fallback,
  then_value,
  type_name,
  throw_value,
  absent,
}

///|
let k_digest : Ref[V] = Ref(undef())

///|
let k_slug : Ref[V] = Ref(undef())

///|
let k_metrics : Ref[V] = Ref(undef())

///|
fn metric(evidence : V, key : V, unit : V) -> V {
  let matches : V = if truthy(
      call(global_value("Array"), "isArray", [opt(evidence, "metrics")]),
    ) {
    call(prop(evidence, "metrics"), "filter", [
      v((item : V) => v(same(opt(item, "key"), key))),
    ])
  } else {
    sequence([])
  }
  let item : V = if truthy(v(same(prop(matches, "length"), v(1)))) {
    lookup(matches, v(0))
  } else {
    absent
  }
  return if truthy(
      then_value(
        then_value(v(same(opt(item, "unit"), unit)), () => {
          v(same(prop(item, "available"), v(true)))
        }),
        () => call(global_value("Number"), "isFinite", [prop(item, "value")]),
      ),
    ) {
    prop(item, "value")
  } else {
    absent
  }
}

///|
fn inspect_retained_trial(payload : V, id : V) -> V {
  let record : V = opt(payload, "record")
  let binding : V = opt(record, "binding")
  let evidence : V = opt(binding, "frozen_evidence")
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            fallback(
                              fallback(
                                fallback(
                                  fallback(
                                    v(!truthy(call(k_slug.val, "test", [id]))),
                                    () => {
                                      v(
                                        !same(
                                          opt(record, "contract_id"),
                                          v("moonrobo.digital-trial.v1"),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        opt(
                                          prop(record, "import_request"),
                                          "trial_id",
                                        ),
                                        id,
                                      ),
                                    )
                                  },
                                ),
                                () => v(!same(opt(binding, "trial_id"), id)),
                              ),
                              () => {
                                v(
                                  !truthy(
                                    call(
                                      global_value("Number"),
                                      "isSafeInteger",
                                      [prop(record, "revision")],
                                    ),
                                  ),
                                )
                              },
                            ),
                            () => v(number(prop(record, "revision")) < 0.0),
                          ),
                          () => v(number(prop(record, "revision")) > 128.0),
                        ),
                        () => {
                          v(
                            !truthy(
                              call(global_value("Array"), "isArray", [
                                prop(record, "events"),
                              ]),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(
                            prop(prop(record, "events"), "length"),
                            prop(record, "revision"),
                          ),
                        )
                      },
                    ),
                    () => {
                      call(prop(record, "events"), "some", [
                        v((event : V) => {
                          fallback(
                            fallback(v(!truthy(event)), () => {
                              v(!same(v(type_name(event)), v("object")))
                            }),
                            () => {
                              v(
                                !truthy(
                                  call(
                                    sequence([
                                      v("lost-ack"),
                                      v("review"),
                                      v("reconcile"),
                                    ]),
                                    "includes",
                                    [prop(event, "kind")],
                                  ),
                                ),
                              )
                            },
                          )
                        }),
                      ])
                    },
                  ),
                  () => {
                    v(
                      !same(
                        prop(payload, "physical_execution_allowed"),
                        v(false),
                      ),
                    )
                  },
                ),
                () => {
                  v(!same(prop(payload, "automatic_retry_allowed"), v(false)))
                },
              ),
              () => {
                v(
                  !same(
                    opt(evidence, "contract_id"),
                    v("moonrobo.frozen-digital-evidence.v1"),
                  ),
                )
              },
            ),
            () => {
              v(!same(prop(evidence, "physical_execution_allowed"), v(false)))
            },
          ),
          () => {
            v(
              !truthy(
                call(sequence([v("accepted"), v("rejected")]), "includes", [
                  prop(binding, "digital_result"),
                ]),
              ),
            )
          },
        ),
        () => {
          v(
            !truthy(
              call(k_digest.val, "test", [prop(binding, "result_digest")]),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "Retained trial identity or native evidence is invalid or unsupported. No evidence was changed.",
        ),
      ]),
    )
  }
  return obj([
    ("id", id),
    ("payload", payload),
    ("record", record),
    ("binding", binding),
    ("evidence", evidence),
    (
      "verifiedBaseline",
      then_value(
        then_value(v(same(prop(evidence, "baseline_verified"), v(true))), () => {
          call(k_digest.val, "test", [prop(binding, "baseline_digest")])
        }),
        () => {
          v(
            same(
              prop(evidence, "baseline_digest"),
              prop(binding, "baseline_digest"),
            ),
          )
        },
      ),
    ),
  ])
}

///|
fn compare_retained_trials(left : V, right : V) -> V {
  let same_baseline : V = v(
    !truthy(
      v(
        !truthy(
          then_value(
            then_value(opt(left, "verifiedBaseline"), () => {
              opt(right, "verifiedBaseline")
            }),
            () => {
              v(
                same(
                  prop(prop(left, "binding"), "baseline_digest"),
                  prop(prop(right, "binding"), "baseline_digest"),
                ),
              )
            },
          ),
        ),
      ),
    ),
  )
  let complete : V = v(!truthy(v(!truthy(then_value(left, () => right)))))
  return obj([
    (
      "state",
      if truthy(v(!truthy(complete))) {
        v("incomplete")
      } else if truthy(same_baseline) {
        v("matching-verified-baseline")
      } else {
        v("different-or-unverified-baseline")
      },
    ),
    (
      "message",
      if truthy(v(!truthy(complete))) {
        v("Choose and load both trials. No comparison is available.")
      } else if truthy(same_baseline) {
        v(
          "Matching verified baseline. Deltas are B minus A, descriptive only. No ranking or readiness conclusion.",
        )
      } else {
        v(
          "Different or unverified baseline. Side-by-side evidence only; numeric deltas are unavailable. No ranking or readiness conclusion.",
        )
      },
    ),
    (
      "rows",
      call(k_metrics.val, "map", [
        v((arg_0 : V) => {
          let group_2893 : V = arg_0
          let key : V = opt(group_2893, "0")
          let label : V = opt(group_2893, "1")
          let unit : V = opt(group_2893, "2")
          let a : V = metric(opt(left, "evidence"), key, unit)
          let b : V = metric(opt(right, "evidence"), key, unit)
          let delta : V = if truthy(
              then_value(
                then_value(
                  then_value(same_baseline, () => v(!same(a, absent))),
                  () => v(!same(b, absent)),
                ),
                () => {
                  call(global_value("Number"), "isFinite", [
                    v(number(b) - number(a)),
                  ])
                },
              ),
            ) {
            v(number(b) - number(a))
          } else {
            absent
          }
          return obj([
            ("key", key),
            ("label", label),
            ("unit", unit),
            ("a", a),
            ("b", b),
            ("delta", delta),
          ])
        }),
      ]),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  k_digest.val = make(global_value("RegExp"), [
    v("^sha256:[a-f0-9]{64}$"),
    v(""),
  ])
  k_slug.val = make(global_value("RegExp"), [v("^[a-zA-Z0-9_-]{1,100}$"), v("")])
  k_metrics.val = sequence([
    sequence([v("distance_m"), v("Distance"), v("m")]),
    sequence([v("duration_s"), v("Duration"), v("s")]),
    sequence([
      v("maximum_measured_segment_slope_deg"),
      v("Maximum measured segment slope"),
      v("deg"),
    ]),
    sequence([v("waypoint_count"), v("Waypoints"), v("count")]),
    sequence([v("delivery_count"), v("Deliveries"), v("count")]),
    sequence([v("required_wh"), v("Required energy"), v("Wh")]),
    sequence([v("available_wh"), v("Available energy"), v("Wh")]),
    sequence([v("margin_wh"), v("Energy margin"), v("Wh")]),
  ])
  obj([
    ("METRICS", k_metrics.val),
    ("metric", v(metric)),
    ("inspectRetainedTrial", v(inspect_retained_trial)),
    ("compareRetainedTrials", v(compare_retained_trials)),
  ])
}
