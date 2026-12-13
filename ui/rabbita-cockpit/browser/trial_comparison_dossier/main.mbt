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
  default_value,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_dossier_contract : Ref[V] = Ref(undef())

///|
let k_dossier_limit : Ref[V] = Ref(undef())

///|
let k_digest : Ref[V] = Ref(undef())

///|
let boundary : Ref[V] = Ref(undef())

///|
let encoded : Ref[V] = Ref(undef())

///|
let safe : Ref[V] = Ref(undef())

///|
let describe : Ref[V] = Ref(undef())

///|
fn dossier_digest(text : V) -> V {
  promise(() => {
    let digest : V = wait(() => {
      call(
        prop(prop(global_value("globalThis"), "crypto"), "subtle"),
        "digest",
        [v("SHA-256"), invoke(encoded.val, [text])],
      )
    })
    return @host.checked(() => {
      combine(
        v("sha256:"),
        call(
          call(
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    make(global_value("Uint8Array"), [digest]),
                  ]),
                ),
              ]).cast(),
            ),
            "map",
            [
              v((byte : V) => {
                call(call(byte, "toString", [v(16)]), "padStart", [v(2), v("0")])
              }),
            ],
          ),
          "join",
          [v("")],
        ),
      )
    })
  })
}

///|
fn observation(value : V, side : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(v(!truthy(value)), () => {
                    v(!same(prop(value, "side"), side))
                  }),
                  () => {
                    v(
                      !same(
                        v(type_name(prop(value, "payload_json"))),
                        v("string"),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(global_value("Number"), "isSafeInteger", [
                        prop(value, "observed_at_ms"),
                      ]),
                    ),
                  )
                },
              ),
              () => v(number(prop(value, "observed_at_ms")) < 0.0),
            ),
            () => v(!same(v(type_name(prop(value, "host"))), v("string"))),
          ),
          () => v(scalar(prop(value, "host"), "length") > 4096.0),
        ),
        () => {
          v(
            !truthy(call(k_digest.val, "test", [prop(value, "payload_digest")])),
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Invalid portable observation identity or digest."),
      ]),
    )
  }
  let payload : V = call(global_value("JSON"), "parse", [
    prop(value, "payload_json"),
  ])
  let view : V = invoke(
    prop(prop(api_bindings, "dependency_0"), "inspectRetainedTrial"),
    [payload, prop(value, "trial_id")],
  )
  if truthy(
      fallback(
        v(
          !same(
            v(
              type_name(
                prop(
                  prop(prop(view, "record"), "import_request"),
                  "dossier_text",
                ),
              ),
            ),
            v("string"),
          ),
        ),
        () => {
          v(
            !same(
              v(
                type_name(
                  prop(
                    prop(prop(view, "record"), "import_request"),
                    "result_text",
                  ),
                ),
              ),
              v("string"),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Complete original dossier and result strings are required."),
      ]),
    )
  }
  return view
}

///|
fn report(envelope : V, views : V) -> V {
  let comparison : V = invoke(
    prop(prop(api_bindings, "dependency_0"), "compareRetainedTrials"),
    spread([v(call(global_value("Array"), "from", [views]))]).cast(),
  )
  let lines : V = sequence(
    spread([
      sequence([v("# Retained digital trial comparison")]),
      sequence([v("")]),
      sequence([boundary.val]),
      sequence([v("")]),
      sequence([v("Dossier ID: " + string(prop(envelope, "export_id")))]),
      sequence([v("")]),
      sequence([
        v(
          "Exported at client time: " +
          string(invoke(safe.val, [prop(envelope, "exported_at_ms")])) +
          " ms since Unix epoch.",
        ),
      ]),
      sequence([
        v(
          "Observation times are client receipt times, not authenticated host timestamps.",
        ),
      ]),
      sequence([v("")]),
      sequence([v("## Comparison")]),
      sequence([v("")]),
      sequence([prop(comparison, "message")]),
      sequence([v("")]),
      v(
        call(global_value("Array"), "from", [
          call(prop(comparison, "rows"), "map", [
            v((row : V) => {
              v(
                "- " +
                string(prop(row, "label")) +
                " (" +
                string(prop(row, "unit")) +
                "): A " +
                string(coalesce(prop(row, "a"), () => v("unavailable"))) +
                "; B " +
                string(coalesce(prop(row, "b"), () => v("unavailable"))) +
                "; B minus A " +
                string(coalesce(prop(row, "delta"), () => v("unavailable"))),
              )
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  for index = v(0)
      truthy(v(number(index) < scalar(views, "length")))
      index = v(number(index) + 1.0) {
    let view : V = lookup(views, index)
    let item : V = lookup(prop(envelope, "observations"), index)
    let group_2671 : V = view
    let b : V = prop(group_2671, "binding")
    let e : V = prop(group_2671, "evidence")
    let r : V = prop(group_2671, "record")
    let p : V = prop(group_2671, "payload")
    call(
      lines,
      "push",
      spread([
        sequence([v("")]),
        sequence([
          v(
            "## Trial " +
            string(prop(item, "side")) +
            ": " +
            string(invoke(safe.val, [prop(view, "id")])),
          ),
        ]),
        sequence([v("")]),
        sequence([
          v(
            "Observed at client time: " +
            string(prop(item, "observed_at_ms")) +
            "; host: " +
            string(invoke(safe.val, [prop(item, "host")])) +
            ".",
          ),
        ]),
        sequence([
          v("Complete payload SHA-256: " + string(prop(item, "payload_digest"))),
        ]),
        sequence([v("")]),
        sequence([v("### Frozen outcome and identity")]),
        sequence([v("")]),
        sequence([
          v(
            "Digital result: " +
            string(invoke(safe.val, [prop(b, "digital_result")])) +
            "; retained revision: " +
            string(prop(r, "revision")) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Session: " +
            string(invoke(safe.val, [prop(b, "session_id")])) +
            "; attempt: " +
            string(invoke(safe.val, [prop(b, "attempt_id")])) +
            "; proof: " +
            string(invoke(safe.val, [prop(b, "proof_id")])) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Robot: " +
            string(invoke(safe.val, [prop(b, "robot_id")])) +
            " / " +
            string(invoke(safe.val, [prop(b, "robot_revision")])) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Baseline: " +
            string(invoke(safe.val, [prop(b, "baseline_digest")])) +
            "; host-recorded verification: " +
            string(prop(view, "verifiedBaseline")) +
            " (an unauthenticated portable claim when reopened).",
          ),
        ]),
        sequence([
          v(
            "Dossier: " +
            string(invoke(safe.val, [prop(b, "dossier_digest")])) +
            "; result: " +
            string(invoke(safe.val, [prop(b, "result_digest")])) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Scenario: " +
            string(invoke(safe.val, [prop(e, "scenario_id")])) +
            " / " +
            string(invoke(safe.val, [prop(e, "scenario_kind")])) +
            "; outcome: " +
            string(invoke(safe.val, [prop(e, "scenario_outcome")])) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Final state: " +
            string(invoke(safe.val, [prop(e, "final_state")])) +
            "; claim: " +
            string(invoke(safe.val, [prop(e, "evidence_claim")])) +
            "; whole-grid status: " +
            string(invoke(safe.val, [prop(e, "whole_grid_status")])) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Frozen blockers: " +
            string(invoke(describe.val, [prop(b, "blockers")])) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Frozen limitations: " +
            string(invoke(describe.val, [prop(b, "limitations")])) +
            ".",
          ),
        ]),
        sequence([v("")]),
        sequence([
          v(
            "### Historical host observation, not current state on this computer",
          ),
        ]),
        sequence([v("")]),
        sequence([
          v(
            "Binding: " +
            string(invoke(safe.val, [prop(p, "binding_state")])) +
            "; acknowledgement: " +
            string(invoke(safe.val, [prop(p, "acknowledgement_state")])) +
            "; retention: " +
            string(invoke(safe.val, [prop(p, "retention_state")])) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Current-at-observation blockers: " +
            string(invoke(describe.val, [prop(p, "current_binding_blockers")])) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Current-at-observation unknowns: " +
            string(invoke(describe.val, [prop(p, "current_binding_unknowns")])) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Other blockers: " +
            string(invoke(describe.val, [prop(p, "blockers")])) +
            "; unknowns: " +
            string(invoke(describe.val, [prop(p, "unknowns")])) +
            ".",
          ),
        ]),
        sequence([v("")]),
        sequence([v("### Ordered inert event history")]),
        sequence([v("")]),
        v(
          call(global_value("Array"), "from", [
            call(prop(r, "events"), "map", [
              v((event : V, i : V) => {
                v(
                  string(combine(i, v(1))) +
                  ". " +
                  string(invoke(describe.val, [event])),
                )
              }),
            ]),
          ]),
        ),
        v(
          call(global_value("Array"), "from", [
            if truthy(prop(prop(r, "events"), "length")) {
              sequence([])
            } else {
              sequence([v("No events recorded.")])
            },
          ]),
        ),
        sequence([v("")]),
        sequence([v("### Frozen provenance")]),
        sequence([v("")]),
        sequence([
          v(
            "Design: " +
            string(invoke(safe.val, [prop(e, "design_ref")])) +
            "; result: " +
            string(invoke(safe.val, [prop(e, "result_ref")])) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Provenance: " +
            string(invoke(safe.val, [prop(e, "provenance_ref")])) +
            "; replay: " +
            string(invoke(safe.val, [prop(e, "replay_ref")])) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Replays: " +
            string(invoke(safe.val, [prop(e, "replay_completed")])) +
            " / " +
            string(invoke(safe.val, [prop(e, "replay_required")])) +
            "; byte equivalence: " +
            string(
              if truthy(v(same(prop(e, "replay_byte_equivalent"), v(true)))) {
                v("verified frozen receipt")
              } else {
                v("unavailable")
              },
            ) +
            ".",
          ),
        ]),
        sequence([
          v(
            "Source digests: " +
            string(invoke(describe.val, [prop(e, "provenance_source_digests")])) +
            ".",
          ),
        ]),
        sequence([
          v(
            "The companion JSON retains the complete native payload, original dossier/result strings, all binding fields, metrics and ordered event records unchanged.",
          ),
        ]),
      ]).cast(),
    )
    |> ignore
  }
  return combine(call(lines, "join", [v("\n")]), v("\n"))
}

///|
fn export_identity(envelope : V) -> V {
  promise(() => {
    return @host.checked(() => {
      dossier_digest(
        call(global_value("JSON"), "stringify", [
          sequence([
            k_dossier_contract.val,
            prop(envelope, "exported_at_ms"),
            call(prop(envelope, "observations"), "map", [
              v((item : V) => {
                sequence([
                  prop(item, "side"),
                  prop(item, "trial_id"),
                  prop(item, "observed_at_ms"),
                  prop(item, "host"),
                  prop(item, "payload_digest"),
                ])
              }),
            ]),
          ]),
        ]),
      )
    })
  })
}

///|
fn create_trial_comparison_dossier(left : V, right : V, exported_at : V) -> V {
  promise(() => {
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(fallback(v(!truthy(left)), () => v(!truthy(right))), () => {
              v(
                !truthy(
                  call(global_value("Number"), "isSafeInteger", [exported_at]),
                ),
              )
            }),
            () => v(number(exported_at) < 0.0),
          )
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [v("Load both trials before exporting.")]),
      )
    }
    let observations : V = sequence([])
    for element_5595 in entries(call(sequence([left, right]), "entries", [])) {
      let group_5595 : V = element_5595
      let index : V = opt(group_5595, "0")
      let source : V = opt(group_5595, "1")
      @host.checked(() => {
        call(observations, "push", [
          obj([
            ("side", if truthy(v(same(index, v(0)))) { v("A") } else { v("B") }),
            ("trial_id", prop(source, "id")),
            ("observed_at_ms", prop(source, "observedAt")),
            ("host", prop(source, "host")),
            (
              "payload_json",
              coalesce(prop(source, "payloadText"), () => {
                call(global_value("JSON"), "stringify", [
                  prop(source, "payload"),
                ])
              }),
            ),
          ]),
        ])
      })
      |> ignore
    }
    if truthy(
        @host.checked(() => {
          call(observations, "some", [
            v((item : V) => {
              v(
                scalar(
                  invoke(encoded.val, [prop(item, "payload_json")]),
                  "length",
                ) >
                number(k_dossier_limit.val) / 2.0,
              )
            }),
          ])
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("Selected evidence exceeds the portable dossier size limit."),
        ]),
      )
    }
    for item in entries(observations) {
      put(
        item,
        "payload_digest",
        wait(() => dossier_digest(prop(item, "payload_json"))),
      )
      |> ignore
    }
    let views : V = @host.checked(() => {
      call(observations, "map", [
        v((item : V, index : V) => {
          observation(
            item,
            if truthy(v(same(index, v(0)))) {
              v("A")
            } else {
              v("B")
            },
          )
        }),
      ])
    })
    let envelope : V = @host.checked(() => {
      obj([
        ("contract_id", k_dossier_contract.val),
        ("exported_at_ms", exported_at),
        ("physical_execution_allowed", v(false)),
        ("automatic_retry_allowed", v(false)),
        ("historical_observations_only", v(true)),
        ("atomic_snapshot", v(false)),
        ("observations", observations),
        (
          "comparison",
          invoke(
            prop(prop(api_bindings, "dependency_0"), "compareRetainedTrials"),
            spread([v(call(global_value("Array"), "from", [views]))]).cast(),
          ),
        ),
      ])
    })
    put(envelope, "export_id", wait(() => export_identity(envelope))) |> ignore
    @host.checked(() => {
      put(envelope, "readable_markdown", report(envelope, views))
    })
    |> ignore
    put(
      envelope,
      "manifest",
      obj([
        ("algorithm", v("SHA-256")),
        ("encoding", v("UTF-8")),
        (
          "payloads",
          @host.checked(() => {
            call(observations, "map", [
              v((item : V) => {
                obj([
                  ("side", prop(item, "side")),
                  ("sha256", prop(item, "payload_digest")),
                ])
              }),
            ])
          }),
        ),
        (
          "readable_markdown_sha256",
          wait(() => dossier_digest(prop(envelope, "readable_markdown"))),
        ),
      ]),
    )
    |> ignore
    let json : V = @host.checked(() => {
      combine(
        call(global_value("JSON"), "stringify", [envelope, absent, v(2)]),
        v("\n"),
      )
    })
    if truthy(
        @host.checked(() => {
          v(
            scalar(invoke(encoded.val, [json]), "length") >
            number(k_dossier_limit.val),
          )
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("Portable dossier exceeds its size limit."),
        ]),
      )
    }
    return obj([
      ("envelope", envelope),
      ("json", json),
      ("markdown", prop(envelope, "readable_markdown")),
    ])
  })
}

///|
fn verify_trial_comparison_dossier(text : V, companion_markdown : V) -> V {
  promise(() => {
    if truthy(
        @host.checked(() => {
          fallback(v(!same(v(type_name(text)), v("string"))), () => {
            v(
              scalar(invoke(encoded.val, [text]), "length") >
              number(k_dossier_limit.val),
            )
          })
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("Portable dossier is missing or exceeds its size limit."),
        ]),
      )
    }
    let e : V = @host.checked(() => call(global_value("JSON"), "parse", [text]))
    if truthy(
        @host.checked(() => {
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
                              v(
                                !same(
                                  opt(e, "contract_id"),
                                  k_dossier_contract.val,
                                ),
                              ),
                              () => {
                                v(
                                  !same(
                                    prop(e, "physical_execution_allowed"),
                                    v(false),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !same(
                                  prop(e, "automatic_retry_allowed"),
                                  v(false),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !same(
                                prop(e, "historical_observations_only"),
                                v(true),
                              ),
                            )
                          },
                        ),
                        () => v(!same(prop(e, "atomic_snapshot"), v(false))),
                      ),
                      () => {
                        v(
                          !truthy(
                            call(global_value("Number"), "isSafeInteger", [
                              prop(e, "exported_at_ms"),
                            ]),
                          ),
                        )
                      },
                    ),
                    () => v(number(prop(e, "exported_at_ms")) < 0.0),
                  ),
                  () => {
                    v(
                      !truthy(
                        call(global_value("Array"), "isArray", [
                          prop(e, "observations"),
                        ]),
                      ),
                    )
                  },
                ),
                () => v(!same(prop(prop(e, "observations"), "length"), v(2))),
              ),
              () => {
                v(!same(opt(prop(e, "manifest"), "algorithm"), v("SHA-256")))
              },
            ),
            () => v(!same(prop(prop(e, "manifest"), "encoding"), v("UTF-8"))),
          )
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("Unsupported or invalid portable dossier."),
        ]),
      )
    }
    let views : V = @host.checked(() => {
      call(prop(e, "observations"), "map", [
        v((item : V, index : V) => {
          observation(
            item,
            if truthy(v(same(index, v(0)))) {
              v("A")
            } else {
              v("B")
            },
          )
        }),
      ])
    })
    for item in entries(prop(e, "observations")) {
      if truthy(
          v(
            !same(
              wait(() => dossier_digest(prop(item, "payload_json"))),
              prop(item, "payload_digest"),
            ),
          ),
        ) {
        return @host.reject(
          make(global_value("Error"), [v("Payload digest mismatch.")]),
        )
      }
    }
    if truthy(v(!same(prop(e, "export_id"), wait(() => export_identity(e))))) {
      return @host.reject(
        make(global_value("Error"), [v("Dossier identity mismatch.")]),
      )
    }
    let expected_manifest : V = obj([
      ("algorithm", v("SHA-256")),
      ("encoding", v("UTF-8")),
      (
        "payloads",
        @host.checked(() => {
          call(prop(e, "observations"), "map", [
            v((item : V) => {
              obj([
                ("side", prop(item, "side")),
                ("sha256", prop(item, "payload_digest")),
              ])
            }),
          ])
        }),
      ),
      ("readable_markdown_sha256", wait(() => dossier_digest(report(e, views)))),
    ])
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(v(!same(prop(e, "readable_markdown"), report(e, views))), () => {
              v(
                !same(
                  call(global_value("JSON"), "stringify", [prop(e, "manifest")]),
                  call(global_value("JSON"), "stringify", [expected_manifest]),
                ),
              )
            }),
            () => {
              v(
                !same(
                  call(global_value("JSON"), "stringify", [
                    prop(e, "comparison"),
                  ]),
                  call(global_value("JSON"), "stringify", [
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_0"),
                        "compareRetainedTrials",
                      ),
                      spread([v(call(global_value("Array"), "from", [views]))]).cast(),
                    ),
                  ]),
                ),
              )
            },
          )
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("Report, comparison or manifest digest mismatch."),
        ]),
      )
    }
    if truthy(
        {
          let condition = v(!same(companion_markdown, undef()))
          if truthy(condition) {
            let condition = fallback(
              v(!same(v(type_name(companion_markdown)), v("string"))),
              () => v(!same(companion_markdown, prop(e, "readable_markdown"))),
            )
            if truthy(condition) {
              condition
            } else {
              v(
                !same(
                  wait(() => dossier_digest(companion_markdown)),
                  prop(prop(e, "manifest"), "readable_markdown_sha256"),
                ),
              )
            }
          } else {
            condition
          }
        },
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("Companion Markdown does not match this JSON dossier."),
        ]),
      )
    }
    return obj([
      ("envelope", e),
      ("markdown", prop(e, "readable_markdown")),
      (
        "message",
        v(
          "Portable dossier integrity verified" +
          string(
            if truthy(v(same(companion_markdown, undef()))) {
              v(" internally; companion Markdown not checked")
            } else {
              v(" with matching companion Markdown")
            },
          ) +
          ". Self-consistency only, not authenticated native-store verification. Historical, untrusted evidence only; no live host was read and no native trial was imported.",
        ),
      ),
    ])
  })
}

///|
fn download_comparison_dossier(files : V, arg_1 : V, arg_2 : V) -> V {
  let document : V = default_value(arg_1, () => {
    prop(global_value("globalThis"), "document")
  })
  let url : V = default_value(arg_2, () => {
    prop(global_value("globalThis"), "URL")
  })
  let stem : V = v(
    "trial-comparison-" +
    string(
      call(prop(prop(files, "envelope"), "export_id"), "slice", [v(7), v(23)]),
    ),
  )
  for
    element_9614 in entries(
      sequence([
        sequence([
          v(string(stem) + ".md"),
          prop(files, "markdown"),
          v("text/markdown;charset=utf-8"),
        ]),
        sequence([
          v(string(stem) + ".json"),
          prop(files, "json"),
          v("application/json"),
        ]),
      ]),
    ) {
    let group_9614 : V = element_9614
    let name : V = opt(group_9614, "0")
    let content : V = opt(group_9614, "1")
    let type_value : V = opt(group_9614, "2")
    let href : V = call(url, "createObjectURL", [
      make(global_value("Blob"), [
        sequence([content]),
        obj([("type", type_value)]),
      ]),
    ])
    let link : V = call(document, "createElement", [v("a")])
    put(link, "href", href) |> ignore
    put(link, "download", name) |> ignore
    call(prop(document, "body"), "appendChild", [link]) |> ignore
    let attempted = wrap_exception(() => {
      call(link, "click", []) |> ignore
      fallthrough
    })
    call(link, "remove", []) |> ignore
    call(url, "revokeObjectURL", [href]) |> ignore
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => return throw_value(thrown)
    }
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  k_dossier_contract.val = v("moonrobo.trial-comparison-dossier.v1")
  k_dossier_limit.val = v(16.0 * 1024.0 * 1024.0)
  k_digest.val = make(global_value("RegExp"), [
    v("^sha256:[a-f0-9]{64}$"),
    v(""),
  ])
  boundary.val = v(
    "Historical digital evidence only. No atomic cross-trial snapshot, current-file promise, physical authority, retry, simulation, review, provider action or Book acceptance. SHA-256 checks integrity, not authorship or trust.",
  )
  encoded.val = v((text : V) => {
    call(make(global_value("TextEncoder"), []), "encode", [text])
  })
  safe.val = v((value : V) => {
    call(
      call(
        invoke(global_value("String"), [coalesce(value, () => v("unavailable"))]),
        "replace",
        [
          make(global_value("RegExp"), [
            v("[&<>\"'`\\\\\\[\\]*_{}()#!|~]"),
            v("g"),
          ]),
          v((ch : V) => v("&#" + string(call(ch, "codePointAt", [v(0)])) + ";")),
        ],
      ),
      "replace",
      [
        make(global_value("RegExp"), [
          v("[\\u0000-\\u001f\\u007f\\u202a-\\u202e\\u2066-\\u2069]"),
          v("g"),
        ]),
        v((ch : V) => {
          v(
            "\\u" +
            string(
              call(
                call(call(ch, "charCodeAt", [v(0)]), "toString", [v(16)]),
                "padStart",
                [v(4), v("0")],
              ),
            ),
          )
        }),
      ],
    )
  })
  describe.val = v((value : V) => {
    invoke(safe.val, [
      if truthy(v(same(v(type_name(value)), v("string")))) {
        value
      } else {
        call(global_value("JSON"), "stringify", [coalesce(value, () => absent)])
      },
    ])
  })
  obj([
    ("DOSSIER_CONTRACT", k_dossier_contract.val),
    ("DOSSIER_LIMIT", k_dossier_limit.val),
    ("dossierDigest", v(dossier_digest)),
    ("createTrialComparisonDossier", v(create_trial_comparison_dossier)),
    ("verifyTrialComparisonDossier", v(verify_trial_comparison_dossier)),
    ("downloadComparisonDossier", v(download_comparison_dossier)),
  ])
}
