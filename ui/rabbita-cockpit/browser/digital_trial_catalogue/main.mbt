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
  default_value,
  optional_method,
  optional_lookup,
  type_name,
  wait,
  promise,
  scalar,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_api : Ref[V] = Ref(undef())

///|
let k_limit : Ref[V] = Ref(undef())

///|
let k_slug : Ref[V] = Ref(undef())

///|
let text : Ref[V] = Ref(undef())

///|
let list : Ref[V] = Ref(undef())

///|
let side_panel : Ref[V] = Ref(undef())

///|
let k_retained_trial_panel : Ref[V] = Ref(undef())

///|
fn mount_retained_trials(arg_0 : V) -> V {
  let group_3900 : V = arg_0
  let root : V = prop(group_3900, "root")
  let dialog : V = prop(group_3900, "dialog")
  let host_url : V = default_value(prop(group_3900, "hostUrl"), () => v(""))
  let fetch_impl : V = default_value(prop(group_3900, "fetchImpl"), () => {
    invoke(v(@host.collect_args), [
      v((args : V) => {
        call(
          global_value("globalThis"),
          "fetch",
          spread([v(call(global_value("Array"), "from", [args]))]).cast(),
        )
      }),
    ])
  })
  let now : V = default_value(prop(group_3900, "now"), () => {
    v(() => call(global_value("Date"), "now", []))
  })
  let download_dossier : V = default_value(
    prop(group_3900, "downloadDossier"),
    () => prop(prop(api_bindings, "dependency_0"), "downloadComparisonDossier"),
  )
  let continue_to_review : V = prop(group_3900, "continueToReview")
  let el : V = v((id : V) => {
    call(root, "querySelector", [v("#rt-" + string(id))])
  })
  let doc : V = fallback(prop(root, "ownerDocument"), () => {
    prop(global_value("globalThis"), "document")
  })
  let observed_host : V = v(() => {
    let attempted = wrap_exception(() => {
      return prop(
        make(global_value("URL"), [
          fallback(host_url, () => {
            opt(prop(global_value("globalThis"), "location"), "href")
          }),
        ]),
        "origin",
      )
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        ignore(thrown)
        return v("same-origin host (origin unavailable)")
      }
    }
  })
  let versions : V = obj([("left", v(0)), ("right", v(0))])
  let loaded : V = obj([("left", absent), ("right", absent)])
  let pending : V = make(global_value("Set"), [])
  let mut refresh_version : V = v(0)
  let mut selectable : V = make(global_value("Set"), [])
  let mut exporting : V = v(false)
  let mut file_version : V = v(0)
  let sections : V = sequence([
    v("outcome"),
    v("identity"),
    v("metrics"),
    v("binding"),
    v("history"),
    v("references"),
    v("raw"),
  ])
  let track : V = v((task : V) => {
    call(pending, "add", [task]) |> ignore
    call(task, "finally", [v(() => call(pending, "delete", [task]))]) |> ignore
    return task
  })
  let comparison : V = v(() => {
    for side in entries(sequence([v("left"), v("right")])) {
      put(
        invoke(el, [v(string(side) + "-continue")]),
        "disabled",
        fallback(v(!truthy(lookup(loaded, side))), () => {
          v(!truthy(continue_to_review))
        }),
      )
      |> ignore
    }
    let view : V = invoke(
      prop(prop(api_bindings, "dependency_1"), "compareRetainedTrials"),
      [prop(loaded, "left"), prop(loaded, "right")],
    )
    put(
      invoke(el, [v("comparison-status")]),
      "textContent",
      prop(view, "message"),
    )
    |> ignore
    put(
      invoke(el, [v("comparison")]),
      "textContent",
      if truthy(v(same(prop(view, "state"), v("incomplete")))) {
        v("Unavailable")
      } else {
        call(
          call(prop(view, "rows"), "map", [
            v((row : V) => {
              v(
                string(prop(row, "label")) +
                " (" +
                string(prop(row, "unit")) +
                ") · A: " +
                string(coalesce(prop(row, "a"), () => v("unavailable"))) +
                " · B: " +
                string(coalesce(prop(row, "b"), () => v("unavailable"))) +
                " · Δ B−A: " +
                string(coalesce(prop(row, "delta"), () => v("unavailable"))),
              )
            }),
          ]),
          "join",
          [v("\n")],
        )
      },
    )
    |> ignore
    put(
      invoke(el, [v("dossier-export")]),
      "disabled",
      fallback(fallback(exporting, () => v(!truthy(prop(loaded, "left")))), () => {
        v(!truthy(prop(loaded, "right")))
      }),
    )
    |> ignore
    undef()
  })
  let clear_side : V = v((side : V, status : V) => {
    put(versions, string(side), combine(lookup(versions, side), v(1))) |> ignore
    put(loaded, string(side), absent) |> ignore
    ({
      file_version = combine(file_version, v(1))
      file_version
    })
    |> ignore
    put(invoke(el, [v("dossier-preview")]), "textContent", v("")) |> ignore
    put(invoke(el, [v("dossier-file")]), "value", v("")) |> ignore
    put(invoke(el, [v("dossier-markdown-file")]), "value", v("")) |> ignore
    put(
      invoke(el, [v("dossier-file-status")]),
      "textContent",
      v(
        "Inspection changed. Choose portable files again to verify historical evidence.",
      ),
    )
    |> ignore
    put(
      invoke(el, [v("dossier-status")]),
      "textContent",
      v("Inspection changed. Load both trials before exporting."),
    )
    |> ignore
    put(invoke(el, [v(string(side) + "-status")]), "textContent", status)
    |> ignore
    for section in entries(sections) {
      put(
        invoke(el, [v(string(side) + "-" + string(section))]),
        "textContent",
        v("Unavailable"),
      )
      |> ignore
    }
    invoke(comparison, []) |> ignore
    undef()
  })
  let get_value : V = v((suffix : V, arg_1 : V) => {
    promise(() => {
      let capture_exact : V = default_value(arg_1, () => v(false))
      let response : V = wait(() => {
        invoke(fetch_impl, [
          combine(
            combine(
              call(host_url, "replace", [
                make(global_value("RegExp"), [v("\\/$"), v("")]),
                v(""),
              ]),
              k_api.val,
            ),
            suffix,
          ),
          obj([
            ("method", v("GET")),
            ("headers", obj([("Accept", v("application/json"))])),
            ("cache", v("no-store")),
          ]),
        ])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [
            v(
              "Host could not read retained evidence (HTTP " +
              string(prop(response, "status")) +
              ").",
            ),
          ]),
        )
      }
      if truthy(capture_exact) {
        let payload_text : V = wait(() => call(response, "text", []))
        return @host.checked(() => {
          obj([
            ("payload", call(global_value("JSON"), "parse", [payload_text])),
            ("payloadText", payload_text),
          ])
        })
      }
      return @host.checked(() => call(response, "json", []))
    })
  })
  let render : V = v((side : V, view : V) => {
    let group_6498 : V = view
    let payload : V = prop(group_6498, "payload")
    let record : V = prop(group_6498, "record")
    let b : V = prop(group_6498, "binding")
    let e : V = prop(group_6498, "evidence")
    put(
      invoke(el, [v(string(side) + "-status")]),
      "textContent",
      v(
        "Inspected " +
        string(prop(view, "id")) +
        " · retained revision " +
        string(prop(record, "revision")) +
        ". Digital evidence only; physical authority false.",
      ),
    )
    |> ignore
    put(
      invoke(el, [v(string(side) + "-outcome")]),
      "textContent",
      v(
        "Decision: " +
        string(prop(b, "digital_result")) +
        "\nScenario: " +
        string(invoke(text.val, [prop(e, "scenario_id")])) +
        " / " +
        string(invoke(text.val, [prop(e, "scenario_kind")])) +
        "\nOutcome: " +
        string(invoke(text.val, [prop(e, "scenario_outcome")])) +
        "\nFinal state: " +
        string(invoke(text.val, [prop(e, "final_state")])) +
        "\nClaim: " +
        string(invoke(text.val, [prop(e, "evidence_claim")])) +
        "\nWhole-grid status: " +
        string(invoke(text.val, [prop(e, "whole_grid_status")])) +
        "\nFrozen blockers:\n" +
        string(invoke(list.val, [prop(b, "blockers")])) +
        "\nFrozen limitations:\n" +
        string(invoke(list.val, [prop(b, "limitations")])),
      ),
    )
    |> ignore
    put(
      invoke(el, [v(string(side) + "-identity")]),
      "textContent",
      v(
        "Trial: " +
        string(prop(view, "id")) +
        "\nSession: " +
        string(invoke(text.val, [prop(b, "session_id")])) +
        "\nAttempt: " +
        string(invoke(text.val, [prop(b, "attempt_id")])) +
        "\nProof: " +
        string(invoke(text.val, [prop(b, "proof_id")])) +
        "\nRobot: " +
        string(invoke(text.val, [prop(b, "robot_id")])) +
        " / " +
        string(invoke(text.val, [prop(b, "robot_revision")])) +
        "\nDossier: " +
        string(invoke(text.val, [prop(b, "dossier_digest")])) +
        "\nResult: " +
        string(invoke(text.val, [prop(b, "result_digest")])) +
        "\nBaseline: " +
        string(invoke(text.val, [prop(b, "baseline_digest")])) +
        "\nBaseline binding: " +
        string(
          if truthy(prop(view, "verifiedBaseline")) {
            v("verified")
          } else {
            v("unavailable")
          },
        ) +
        "\nProfile: " +
        string(invoke(text.val, [prop(b, "profile_digest")])) +
        "\nURDF: " +
        string(invoke(text.val, [prop(b, "urdf_digest")])) +
        "\nValidation: " +
        string(invoke(text.val, [prop(b, "validation_digest")])) +
        "\nCalibration: " +
        string(invoke(text.val, [prop(b, "calibration_digest")])),
      ),
    )
    |> ignore
    put(
      invoke(el, [v(string(side) + "-metrics")]),
      "textContent",
      call(
        call(prop(prop(api_bindings, "dependency_1"), "METRICS"), "map", [
          v((arg_0 : V) => {
            let group_7671 : V = arg_0
            let key : V = opt(group_7671, "0")
            let label : V = opt(group_7671, "1")
            let unit : V = opt(group_7671, "2")
            v(
              string(label) +
              " (" +
              string(unit) +
              "): " +
              string(
                coalesce(
                  invoke(prop(prop(api_bindings, "dependency_1"), "metric"), [
                    e, key, unit,
                  ]),
                  () => v("unavailable"),
                ),
              ),
            )
          }),
        ]),
        "join",
        [v("\n")],
      ),
    )
    |> ignore
    put(
      invoke(el, [v(string(side) + "-binding")]),
      "textContent",
      v(
        "Current binding: " +
        string(invoke(text.val, [prop(payload, "binding_state")])) +
        "\nCurrent artifact blockers:\n" +
        string(invoke(list.val, [prop(payload, "current_binding_blockers")])) +
        "\nCurrent artifact unknowns:\n" +
        string(invoke(list.val, [prop(payload, "current_binding_unknowns")])) +
        "\nProfile path: " +
        string(invoke(text.val, [prop(b, "profile_path")])) +
        "\nURDF path: " +
        string(invoke(text.val, [prop(b, "urdf_path")])) +
        "\nValidation path: " +
        string(invoke(text.val, [prop(b, "validation_path")])) +
        "\nCalibration source digest: " +
        string(invoke(text.val, [prop(b, "calibration_source_digest")])) +
        "\nFrozen calibration evidence: " +
        string(
          call(global_value("JSON"), "stringify", [
            coalesce(prop(b, "calibration"), () => absent),
          ]),
        ) +
        "\nA file match never qualifies current hardware.",
      ),
    )
    |> ignore
    let reviews : V = call(prop(record, "events"), "filter", [
      v((event : V) => v(same(prop(event, "kind"), v("review")))),
    ])
    put(
      invoke(el, [v(string(side) + "-history")]),
      "textContent",
      v(
        "Import acknowledgement: " +
        string(invoke(text.val, [prop(payload, "acknowledgement_state")])) +
        "\nRetained revision: " +
        string(prop(record, "revision")) +
        "\nNamed reviews (" +
        string(prop(reviews, "length")) +
        "):\n" +
        string(
          fallback(
            call(
              call(reviews, "map", [
                v((event : V) => {
                  v(
                    string(prop(event, "reviewer")) +
                    ": " +
                    string(prop(event, "note")),
                  )
                }),
              ]),
              "join",
              [v("\n")],
            ),
            () => v("None recorded"),
          ),
        ) +
        "\nOrdered inert events (" +
        string(prop(prop(record, "events"), "length")) +
        "):\n" +
        string(
          fallback(
            call(
              call(prop(record, "events"), "map", [
                v((event : V, index : V) => {
                  v(
                    string(combine(index, v(1))) +
                    ". " +
                    string(invoke(text.val, [prop(event, "kind")])) +
                    " · " +
                    string(invoke(text.val, [prop(event, "event_id")])) +
                    " · time " +
                    string(
                      coalesce(prop(event, "now_ms"), () => v("unavailable")),
                    ) +
                    " · " +
                    string(
                      fallback(prop(event, "reviewer"), () => v("unattributed")),
                    ) +
                    "\n" +
                    string(fallback(prop(event, "note"), () => v(""))),
                  )
                }),
              ]),
              "join",
              [v("\n")],
            ),
            () => v("None recorded"),
          ),
        ) +
        "\nBook retention: " +
        string(invoke(text.val, [prop(payload, "retention_state")])) +
        ". This view does not confirm Book acceptance.",
      ),
    )
    |> ignore
    put(
      invoke(el, [v(string(side) + "-references")]),
      "textContent",
      v(
        "Design: " +
        string(invoke(text.val, [prop(e, "design_ref")])) +
        "\nResult: " +
        string(invoke(text.val, [prop(e, "result_ref")])) +
        "\nProvenance: " +
        string(invoke(text.val, [prop(e, "provenance_ref")])) +
        "\nReplay: " +
        string(invoke(text.val, [prop(e, "replay_ref")])) +
        "\nRecorded replays: " +
        string(coalesce(prop(e, "replay_completed"), () => v("unavailable"))) +
        " / " +
        string(coalesce(prop(e, "replay_required"), () => v("unavailable"))) +
        " required\nByte equivalence: " +
        string(
          if truthy(v(same(prop(e, "replay_byte_equivalent"), v(true)))) {
            v("verified frozen receipt")
          } else {
            v("unavailable")
          },
        ) +
        "\nProvenance digests:\n" +
        string(invoke(list.val, [prop(e, "provenance_source_digests")])) +
        "\nNo replay was run by this view.",
      ),
    )
    |> ignore
    put(
      invoke(el, [v(string(side) + "-raw")]),
      "textContent",
      call(global_value("JSON"), "stringify", [payload, absent, v(2)]),
    )
    |> ignore
    undef()
  })
  for side in entries(sequence([v("left"), v("right")])) {
    call(invoke(el, [v(string(side) + "-continue")]), "addEventListener", [
      v("click"),
      v(() => {
        let view : V = lookup(loaded, side)
        let version : V = lookup(versions, side)
        if truthy(
            fallback(v(!truthy(view)), () => v(!truthy(continue_to_review))),
          ) {
          return undef()
        }
        return invoke(track, [
          call(global_value("Promise"), "resolve", [
            invoke(continue_to_review, [
              prop(view, "id"),
              v(() => {
                then_value(v(same(lookup(loaded, side), view)), () => {
                  v(same(lookup(versions, side), version))
                })
              }),
            ]),
          ]),
        ])
      }),
    ])
    |> ignore
    call(invoke(el, [side]), "addEventListener", [
      v("change"),
      v(() => {
        let id : V = prop(invoke(el, [side]), "value")
        invoke(clear_side, [
          side,
          if truthy(id) {
            v("Loading selected retained evidence…")
          } else {
            v("No trial selected")
          },
        ])
        |> ignore
        if truthy(v(!truthy(id))) {
          return undef()
        }
        if truthy(v(!truthy(call(selectable, "has", [id])))) {
          put(
            invoke(el, [v(string(side) + "-status")]),
            "textContent",
            v("Selection is unavailable in the current catalogue"),
          )
          |> ignore
          return undef()
        }
        let version : V = lookup(versions, side)
        return invoke(track, [
          invoke(
            v(() => {
              promise(() => {
                let attempted = wrap_async(() => {
                  let group_10332 : V = wait(() => {
                    invoke(get_value, [
                      v(
                        "/" +
                        string(invoke(global_value("encodeURIComponent"), [id])),
                      ),
                      v(true),
                    ])
                  })
                  let payload : V = prop(group_10332, "payload")
                  let payload_text : V = prop(group_10332, "payloadText")
                  let view : V = @host.checked(() => {
                    merge([
                      obj([]),
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_1"),
                          "inspectRetainedTrial",
                        ),
                        [payload, id],
                      ),
                      obj([
                        ("observedAt", invoke(now, [])),
                        ("host", invoke(observed_host, [])),
                        ("payloadText", payload_text),
                      ]),
                    ])
                  })
                  if truthy(
                      @host.checked(() => {
                        fallback(v(!same(lookup(versions, side), version)), () => {
                          v(!same(prop(invoke(el, [side]), "value"), id))
                        })
                      }),
                    ) {
                    return undef()
                  }
                  @host.checked(() => invoke(render, [side, view])) |> ignore
                  @host.checked(() => put(loaded, string(side), view)) |> ignore
                  fallthrough
                })
                match attempted {
                  Ok(value) => if !same(value, fallthrough) { return value }
                  Err(thrown) => {
                    let error_value = thrown
                    if truthy(v(!same(lookup(versions, side), version))) {
                      return undef()
                    }
                    @host.checked(() => {
                      put(
                        invoke(el, [v(string(side) + "-status")]),
                        "textContent",
                        v(
                          "Unavailable: " +
                          string(prop(error_value, "message")) +
                          ". Select again or refresh; no repair or retry was attempted.",
                        ),
                      )
                    })
                    |> ignore
                  }
                }
                @host.checked(() => invoke(comparison, [])) |> ignore
                undef()
              })
            }),
            [],
          ),
        ])
      }),
    ])
    |> ignore
  }
  call(invoke(el, [v("refresh")]), "addEventListener", [
    v("click"),
    v(() => {
      let version : V = {
        refresh_version = combine(refresh_version, v(1))
        refresh_version
      }
      ({
        selectable = make(global_value("Set"), [])
        selectable
      })
      |> ignore
      for side in entries(sequence([v("left"), v("right")])) {
        put(invoke(el, [side]), "value", v("")) |> ignore
        put(invoke(el, [side]), "disabled", v(true)) |> ignore
        invoke(clear_side, [
          side,
          v("Refresh in progress; previous inspection cleared"),
        ])
        |> ignore
      }
      put(
        invoke(el, [v("status")]),
        "textContent",
        v("Reading retained trial catalogue…"),
      )
      |> ignore
      put(invoke(el, [v("issues")]), "textContent", v("")) |> ignore
      return invoke(track, [
        invoke(
          v(() => {
            promise(() => {
              let attempted = wrap_async(() => {
                let catalogue : V = wait(() => invoke(get_value, [v("")]))
                if truthy(v(!same(version, refresh_version))) {
                  return undef()
                }
                if truthy(
                    @host.checked(() => {
                      fallback(
                        fallback(
                          fallback(
                            fallback(
                              fallback(
                                fallback(
                                  fallback(
                                    v(
                                      !same(
                                        opt(catalogue, "contract_id"),
                                        v("moonrobo.digital-trial-catalogue.v1"),
                                      ),
                                    ),
                                    () => {
                                      v(
                                        !same(
                                          prop(
                                            catalogue, "physical_execution_allowed",
                                          ),
                                          v(false),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        prop(catalogue, "limit"),
                                        k_limit.val,
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  v(
                                    !truthy(
                                      call(global_value("Array"), "isArray", [
                                        prop(catalogue, "entries"),
                                      ]),
                                    ),
                                  )
                                },
                              ),
                              () => {
                                v(
                                  scalar(prop(catalogue, "entries"), "length") >
                                  number(k_limit.val),
                                )
                              },
                            ),
                            () => {
                              v(
                                !truthy(
                                  call(
                                    sequence([
                                      v("available"),
                                      v("missing"),
                                      v("empty"),
                                      v("unreadable"),
                                      v("truncated"),
                                    ]),
                                    "includes",
                                    [prop(catalogue, "state")],
                                  ),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !same(
                                v(type_name(prop(catalogue, "truncated"))),
                                v("boolean"),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !same(
                              prop(
                                make(global_value("Set"), [
                                  call(prop(catalogue, "entries"), "map", [
                                    v((entry : V) => prop(entry, "trial_id")),
                                  ]),
                                ]),
                                "size",
                              ),
                              prop(prop(catalogue, "entries"), "length"),
                            ),
                          )
                        },
                      )
                    }),
                  ) {
                  return @host.reject(
                    make(global_value("Error"), [
                      v("Invalid or over-limit catalogue response"),
                    ]),
                  )
                }
                let valid : V = @host.checked(() => {
                  call(prop(catalogue, "entries"), "filter", [
                    v((entry : V) => {
                      then_value(
                        then_value(
                          v(same(prop(entry, "state"), v("verified"))),
                          () => v(same(prop(entry, "selectable"), v(true))),
                        ),
                        () => {
                          call(k_slug.val, "test", [prop(entry, "trial_id")])
                        },
                      )
                    }),
                  ])
                })
                @host.checked(() => {
                  selectable = make(global_value("Set"), [
                    call(valid, "map", [
                      v((entry : V) => prop(entry, "trial_id")),
                    ]),
                  ])
                  selectable
                })
                |> ignore
                for side in entries(sequence([v("left"), v("right")])) {
                  let options : V = @host.checked(() => {
                    sequence(
                      spread([
                        sequence([call(doc, "createElement", [v("option")])]),
                        v(
                          call(global_value("Array"), "from", [
                            call(valid, "map", [
                              v((entry : V) => {
                                let option : V = call(doc, "createElement", [
                                  v("option"),
                                ])
                                put(option, "value", prop(entry, "trial_id"))
                                |> ignore
                                put(
                                  option,
                                  "textContent",
                                  v(
                                    string(prop(entry, "trial_id")) +
                                    " · " +
                                    string(
                                      invoke(text.val, [
                                        prop(entry, "digital_result"),
                                      ]),
                                    ) +
                                    " · " +
                                    string(
                                      invoke(text.val, [prop(entry, "robot_id")]),
                                    ) +
                                    " / " +
                                    string(
                                      invoke(text.val, [
                                        prop(entry, "robot_revision"),
                                      ]),
                                    ) +
                                    " · ack " +
                                    string(
                                      invoke(text.val, [
                                        prop(entry, "acknowledgement_state"),
                                      ]),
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
                  @host.checked(() => put(lookup(options, v(0)), "value", v("")))
                  |> ignore
                  @host.checked(() => {
                    put(
                      lookup(options, v(0)),
                      "textContent",
                      v("Choose a retained trial"),
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    call(
                      invoke(el, [side]),
                      "replaceChildren",
                      spread([v(call(global_value("Array"), "from", [options]))]).cast(),
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    put(invoke(el, [side]), "disabled", v(false))
                  })
                  |> ignore
                  @host.checked(() => {
                    put(
                      invoke(el, [v(string(side) + "-status")]),
                      "textContent",
                      v("No trial selected"),
                    )
                  })
                  |> ignore
                }
                @host.checked(() => {
                  put(
                    invoke(el, [v("status")]),
                    "textContent",
                    v(
                      "Catalogue: " +
                      string(prop(catalogue, "state")) +
                      ". " +
                      string(prop(valid, "length")) +
                      " selectable of " +
                      string(prop(prop(catalogue, "entries"), "length")) +
                      " shown; limit " +
                      string(k_limit.val) +
                      "." +
                      string(
                        if truthy(prop(catalogue, "truncated")) {
                          v(
                            " Truncated: additional trials were not inspected. No completeness claim.",
                          )
                        } else {
                          v("")
                        },
                      ),
                    ),
                  )
                })
                |> ignore
                @host.checked(() => {
                  put(
                    invoke(el, [v("issues")]),
                    "textContent",
                    fallback(
                      call(
                        call(
                          call(prop(catalogue, "entries"), "filter", [
                            v((entry : V) => {
                              v(
                                !truthy(
                                  call(selectable, "has", [
                                    prop(entry, "trial_id"),
                                  ]),
                                ),
                              )
                            }),
                          ]),
                          "map",
                          [
                            v((entry : V) => {
                              v(
                                string(
                                  invoke(text.val, [prop(entry, "trial_id")]),
                                ) +
                                " · " +
                                string(invoke(text.val, [prop(entry, "state")])) +
                                " · " +
                                string(
                                  invoke(text.val, [prop(entry, "message")]),
                                ),
                              )
                            }),
                          ],
                        ),
                        "join",
                        [v("\n")],
                      ),
                      () => v("No unavailable entries in this bounded listing"),
                    ),
                  )
                })
                |> ignore
                fallthrough
              })
              match attempted {
                Ok(value) => if !same(value, fallthrough) { return value }
                Err(thrown) => {
                  let error_value = thrown
                  if truthy(v(!same(version, refresh_version))) {
                    return undef()
                  }
                  @host.checked(() => {
                    put(
                      invoke(el, [v("status")]),
                      "textContent",
                      v(
                        "Catalogue unavailable: " +
                        string(prop(error_value, "message")) +
                        ". Previous selections and evidence were cleared.",
                      ),
                    )
                  })
                  |> ignore
                }
              }
              undef()
            })
          }),
          [],
        ),
      ])
    }),
  ])
  |> ignore
  call(invoke(el, [v("dossier-export")]), "addEventListener", [
    v("click"),
    v(() => {
      if truthy(
          fallback(
            fallback(exporting, () => v(!truthy(prop(loaded, "left")))),
            () => v(!truthy(prop(loaded, "right"))),
          ),
        ) {
        return undef()
      }
      let left : V = prop(loaded, "left")
      let right : V = prop(loaded, "right")
      ({
        exporting = v(true)
        exporting
      })
      |> ignore
      invoke(comparison, []) |> ignore
      put(
        invoke(el, [v("dossier-status")]),
        "textContent",
        v("Preparing exact inspected evidence and integrity digests…"),
      )
      |> ignore
      return invoke(track, [
        invoke(
          v(() => {
            promise(() => {
              {
                defer {
                  @host.checked(() => {
                    exporting = v(false)
                    exporting
                  })
                  |> ignore
                  @host.checked(() => invoke(comparison, [])) |> ignore
                }
                let attempted = wrap_async(() => {
                  let files : V = wait(() => {
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_0"),
                        "createTrialComparisonDossier",
                      ),
                      [left, right, invoke(now, [])],
                    )
                  })
                  if truthy(
                      fallback(v(!same(prop(loaded, "left"), left)), () => {
                        v(!same(prop(loaded, "right"), right))
                      }),
                    ) {
                    return undef()
                  }
                  @host.checked(() => invoke(download_dossier, [files]))
                  |> ignore
                  @host.checked(() => {
                    put(
                      invoke(el, [v("dossier-status")]),
                      "textContent",
                      v(
                        "Dossier " +
                        string(prop(prop(files, "envelope"), "export_id")) +
                        ". Two separate downloads requested; delivery is not atomic and your browser may block one. Save both matching filenames and use the optional Markdown check. Historical observations only; no new read, review, native import or Book acceptance.",
                      ),
                    )
                  })
                  |> ignore
                  fallthrough
                })
                match attempted {
                  Ok(value) => if !same(value, fallthrough) { return value }
                  Err(thrown) => {
                    let error_value = thrown
                    if truthy(
                        then_value(v(same(prop(loaded, "left"), left)), () => {
                          v(same(prop(loaded, "right"), right))
                        }),
                      ) {
                      @host.checked(() => {
                        put(
                          invoke(el, [v("dossier-status")]),
                          "textContent",
                          v(
                            "Dossier unavailable: " +
                            string(prop(error_value, "message")),
                          ),
                        )
                      })
                      |> ignore
                    }
                  }
                }
              }
              undef()
            })
          }),
          [],
        ),
      ])
    }),
  ])
  |> ignore
  let reopen : V = v(() => {
    let version : V = {
      file_version = combine(file_version, v(1))
      file_version
    }
    let file : V = optional_lookup(
      prop(invoke(el, [v("dossier-file")]), "files"),
      v(0),
    )
    let markdown_file : V = optional_lookup(
      prop(invoke(el, [v("dossier-markdown-file")]), "files"),
      v(0),
    )
    put(invoke(el, [v("dossier-preview")]), "textContent", v("")) |> ignore
    put(
      invoke(el, [v("dossier-file-status")]),
      "textContent",
      if truthy(file) {
        v("Verifying portable evidence locally…")
      } else {
        v("No portable dossier selected.")
      },
    )
    |> ignore
    if truthy(v(!truthy(file))) {
      return undef()
    }
    return invoke(track, [
      invoke(
        v(() => {
          promise(() => {
            let attempted = wrap_async(() => {
              if truthy(
                  v(
                    number(prop(file, "size")) >
                    number(
                      prop(prop(api_bindings, "dependency_0"), "DOSSIER_LIMIT"),
                    ),
                  ),
                ) {
                return @host.reject(
                  make(global_value("Error"), [
                    v("Portable dossier exceeds its size limit."),
                  ]),
                )
              }
              let text : V = call(
                make(global_value("TextDecoder"), [
                  v("utf-8"),
                  obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
                ]),
                "decode",
                [wait(() => call(file, "arrayBuffer", []))],
              )
              if truthy(
                  v(
                    number(opt(markdown_file, "size")) >
                    number(
                      prop(prop(api_bindings, "dependency_0"), "DOSSIER_LIMIT"),
                    ),
                  ),
                ) {
                return @host.reject(
                  make(global_value("Error"), [
                    v("Companion Markdown exceeds its size limit."),
                  ]),
                )
              }
              let markdown : V = if truthy(markdown_file) {
                call(
                  make(global_value("TextDecoder"), [
                    v("utf-8"),
                    obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
                  ]),
                  "decode",
                  [wait(() => call(markdown_file, "arrayBuffer", []))],
                )
              } else {
                undef()
              }
              let verified : V = wait(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_0"),
                    "verifyTrialComparisonDossier",
                  ),
                  [text, markdown],
                )
              })
              if truthy(v(!same(file_version, version))) {
                return undef()
              }
              @host.checked(() => {
                put(
                  invoke(el, [v("dossier-file-status")]),
                  "textContent",
                  prop(verified, "message"),
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(el, [v("dossier-preview")]),
                  "textContent",
                  prop(verified, "markdown"),
                )
              })
              |> ignore
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                if truthy(v(same(file_version, version))) {
                  @host.checked(() => {
                    put(
                      invoke(el, [v("dossier-file-status")]),
                      "textContent",
                      v(
                        "Portable dossier rejected: " +
                        string(prop(error_value, "message")),
                      ),
                    )
                  })
                  |> ignore
                }
              }
            }
            undef()
          })
        }),
        [],
      ),
    ])
  })
  call(invoke(el, [v("dossier-file")]), "addEventListener", [
    v("change"),
    reopen,
  ])
  |> ignore
  call(invoke(el, [v("dossier-markdown-file")]), "addEventListener", [
    v("change"),
    reopen,
  ])
  |> ignore
  let cancel : V = v(() => {
    ({
      refresh_version = combine(refresh_version, v(1))
      refresh_version
    })
    |> ignore
    ({
      file_version = combine(file_version, v(1))
      file_version
    })
    |> ignore
    put(invoke(el, [v("dossier-preview")]), "textContent", v("")) |> ignore
    put(
      invoke(el, [v("dossier-file-status")]),
      "textContent",
      v("Panel closed. Choose a file again to verify historical evidence."),
    )
    |> ignore
    for side in entries(sequence([v("left"), v("right")])) {
      invoke(clear_side, [
        side,
        v("Panel closed; select again for a fresh inspection"),
      ])
      |> ignore
    }
    put(
      invoke(el, [v("status")]),
      "textContent",
      v("Panel closed. Refresh or select again for current retained evidence."),
    )
    |> ignore
    undef()
  })
  optional_method(dialog, "addEventListener", [v("close"), cancel]) |> ignore
  optional_method(dialog, "addEventListener", [v("cancel"), cancel]) |> ignore
  invoke(comparison, []) |> ignore
  return obj([
    (
      "whenIdle",
      v(() => {
        promise(() => {
          while truthy(prop(pending, "size")) {
            wait(() => {
              call(global_value("Promise"), "all", [
                sequence(
                  spread([v(call(global_value("Array"), "from", [pending]))]).cast(),
                ),
              ])
            })
            |> ignore
          }
          undef()
        })
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  k_api.val = v("/api/moonrobo/digital-trials")
  k_limit.val = v(32)
  k_slug.val = make(global_value("RegExp"), [v("^[a-zA-Z0-9_-]{1,100}$"), v("")])
  text.val = v((value : V) => {
    if truthy(
        then_value(v(same(v(type_name(value)), v("string"))), () => {
          prop(value, "length")
        }),
      ) {
      value
    } else {
      v("unavailable")
    }
  })
  list.val = v((values : V) => {
    if truthy(call(global_value("Array"), "isArray", [values])) {
      fallback(
        call(
          call(values, "map", [
            v((value : V) => {
              if truthy(v(same(v(type_name(value)), v("string")))) {
                value
              } else {
                call(global_value("JSON"), "stringify", [value])
              }
            }),
          ]),
          "join",
          [v("\n")],
        ),
        () => v("None recorded"),
      )
    } else {
      v("unavailable")
    }
  })
  side_panel.val = v((side : V, label : V) => {
    v(
      "\n  <section class=\"retained-trial-side\" aria-labelledby=\"rt-" +
      string(side) +
      "-title\">\n    <h4 id=\"rt-" +
      string(side) +
      "-title\">Trial " +
      string(label) +
      "</h4>\n    <label for=\"rt-" +
      string(side) +
      "\">Choose retained trial " +
      string(label) +
      "</label>\n    <select id=\"rt-" +
      string(side) +
      "\"><option value=\"\">Refresh catalogue first</option></select>\n    <p id=\"rt-" +
      string(side) +
      "-status\" role=\"status\">No trial selected</p>\n    <button id=\"rt-" +
      string(side) +
      "-continue\" type=\"button\" disabled>Continue to review trial " +
      string(label) +
      "</button>\n    <h5>Frozen digital outcome</h5><pre id=\"rt-" +
      string(side) +
      "-outcome\">Unavailable</pre>\n    <h5>Frozen identity and digests</h5><pre id=\"rt-" +
      string(side) +
      "-identity\">Unavailable</pre>\n    <h5>Native recorded metrics</h5><pre id=\"rt-" +
      string(side) +
      "-metrics\">Unavailable</pre>\n    <h5>Current local artifact binding</h5><pre id=\"rt-" +
      string(side) +
      "-binding\">Unavailable</pre>\n    <h5>Import acknowledgement, reviews and events</h5><pre id=\"rt-" +
      string(side) +
      "-history\">Unavailable</pre>\n    <h5>Frozen provenance and replay receipts</h5><pre id=\"rt-" +
      string(side) +
      "-references\">Unavailable</pre>\n    <details><summary>Complete raw host evidence for trial " +
      string(label) +
      "</summary><pre id=\"rt-" +
      string(side) +
      "-raw\" tabindex=\"0\">No host evidence loaded</pre></details>\n  </section>",
    )
  })
  k_retained_trial_panel.val = v(
    "\n  <section class=\"retained-trials\" aria-labelledby=\"rt-title\">\n    <h3 id=\"rt-title\">Retained digital trial catalogue</h3>\n    <p>Read-only inspection and two-trial comparison. Frozen outcomes, current local files and inert event history are separate evidence. No re-simulation, repair, physical authority or Book acceptance.</p>\n    <button id=\"rt-refresh\" type=\"button\">Refresh retained trials</button>\n    <p id=\"rt-status\" role=\"status\" aria-live=\"polite\">Refresh to discover retained trials. Nothing is loaded automatically.</p>\n    <pre id=\"rt-issues\" aria-label=\"Unavailable retained trials\"></pre>\n    <div class=\"retained-trials-grid\">" +
    string(invoke(side_panel.val, [v("left"), v("A")])) +
    string(invoke(side_panel.val, [v("right"), v("B")])) +
    "</div>\n    <h4>Two-trial comparison</h4>\n    <p id=\"rt-comparison-status\" role=\"status\">Choose and load both trials. No comparison is available.</p>\n    <pre id=\"rt-comparison\" aria-label=\"Native metric comparison\">Unavailable</pre>\n    <button id=\"rt-dossier-export\" type=\"button\" disabled>Download comparison dossier (Markdown + JSON)</button>\n    <p id=\"rt-dossier-status\" role=\"status\">Load both trials to export the inspected evidence. No new host reads are made by export.</p>\n    <label for=\"rt-dossier-file\">Verify and reopen a portable dossier locally (no native import)</label>\n    <input id=\"rt-dossier-file\" type=\"file\" accept=\".json,application/json\" />\n    <label for=\"rt-dossier-markdown-file\">Optional companion Markdown (checks this exact pair)</label>\n    <input id=\"rt-dossier-markdown-file\" type=\"file\" accept=\".md,text/markdown,text/plain\" />\n    <p id=\"rt-dossier-file-status\" role=\"status\">No portable dossier selected.</p>\n    <pre id=\"rt-dossier-preview\" tabindex=\"0\" aria-label=\"Verified historical portable dossier\"></pre>\n  </section>",
  )
  obj([
    (
      "inspectRetainedTrial",
      prop(prop(api_bindings, "dependency_2"), "inspectRetainedTrial"),
    ),
    (
      "compareRetainedTrials",
      prop(prop(api_bindings, "dependency_2"), "compareRetainedTrials"),
    ),
    ("RETAINED_TRIAL_PANEL", k_retained_trial_panel.val),
    ("mountRetainedTrials", v(mount_retained_trials)),
  ])
}
