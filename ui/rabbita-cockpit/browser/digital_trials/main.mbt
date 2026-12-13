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
  then_value,
  default_value,
  optional_method,
  optional_lookup,
  type_name,
  wait,
  promise,
  throw_value,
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
let k_states : Ref[V] = Ref(undef())

///|
fn read_exact_trial_file(file : V) -> V {
  promise(() => {
    if truthy(v(!truthy(file))) {
      return @host.reject(
        make(global_value("Error"), [v("Choose a file first.")]),
      )
    }
    let payload = wait(() => call(file, "arrayBuffer", []))
    let decoder = make(global_value("TextDecoder"), [
      v("utf-8"),
      obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
    ])
    return @host.checked(() => call(decoder, "decode", [payload]))
  })
}

///|
fn inspect_digital_trial(payload : V, trial_id : V) -> V {
  let record : V = opt(payload, "record")
  if truthy(
      fallback(
        fallback(v(!truthy(record)), () => {
          v(!same(v(type_name(record)), v("object")))
        }),
        () => call(global_value("Array"), "isArray", [record]),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "The host response has no digital-trial record. Re-open the trial to inspect its outcome.",
        ),
      ]),
    )
  }
  if truthy(
      v(!same(prop(record, "contract_id"), v("moonrobo.digital-trial.v1"))),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "The host returned an unsupported digital-trial contract. Re-open is required.",
        ),
      ]),
    )
  }
  if truthy(
      fallback(
        v(!same(opt(prop(record, "import_request"), "trial_id"), trial_id)),
        () => v(!same(opt(prop(record, "binding"), "trial_id"), trial_id)),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "The host returned a different trial. Re-open the requested trial before continuing.",
        ),
      ]),
    )
  }
  let revision : V = prop(record, "revision")
  if truthy(
      fallback(
        v(!truthy(call(global_value("Number"), "isSafeInteger", [revision]))),
        () => v(number(revision) < 0.0),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "The host response has no usable revision. Re-open the trial before continuing.",
        ),
      ]),
    )
  }
  let claimed_state : V = prop(payload, "state")
  return obj([
    ("record", record),
    ("trialId", trial_id),
    ("revision", revision),
    (
      "state",
      if truthy(call(k_states.val, "has", [claimed_state])) {
        claimed_state
      } else {
        v("unknown")
      },
    ),
    (
      "digitalResultState",
      if truthy(
          call(k_states.val, "has", [prop(payload, "digital_result_state")]),
        ) {
        prop(payload, "digital_result_state")
      } else {
        v("unknown")
      },
    ),
    (
      "bindingState",
      if truthy(
          call(
            sequence([v("matched"), v("blocked"), v("unknown")]),
            "includes",
            [prop(payload, "binding_state")],
          ),
        ) {
        prop(payload, "binding_state")
      } else {
        v("unknown")
      },
    ),
    (
      "acknowledgementState",
      if truthy(v(same(prop(payload, "acknowledgement_state"), v("confirmed")))) {
        v("confirmed")
      } else {
        v("unknown")
      },
    ),
    ("physicalAuthority", v(false)),
  ])
}

///|
fn download_trial_export(payload : V, trial_id : V, arg_2 : V, arg_3 : V) -> V {
  let document : V = default_value(arg_2, () => {
    prop(global_value("globalThis"), "document")
  })
  let url : V = default_value(arg_3, () => {
    prop(global_value("globalThis"), "URL")
  })
  let blob : V = make(global_value("Blob"), [
    sequence([
      combine(
        call(global_value("JSON"), "stringify", [payload, absent, v(2)]),
        v("\n"),
      ),
    ]),
    obj([("type", v("application/json"))]),
  ])
  let href : V = call(url, "createObjectURL", [blob])
  let link : V = call(document, "createElement", [v("a")])
  put(link, "href", href) |> ignore
  put(
    link,
    "download",
    v(
      "digital-trial-" +
      string(
        call(trial_id, "replace", [
          make(global_value("RegExp"), [v("[^a-zA-Z0-9_-]"), v("g")]),
          v("_"),
        ]),
      ) +
      "-pending-book.json",
    ),
  )
  |> ignore
  call(prop(document, "body"), "appendChild", [link]) |> ignore
  {
    defer {
      call(link, "remove", []) |> ignore
      call(url, "revokeObjectURL", [href]) |> ignore
    }
    let attempted = wrap_exception(() => {
      call(link, "click", []) |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => return throw_value(thrown)
    }
  }
  undef()
}

///|
let k_panel : Ref[V] = Ref(undef())

///|
fn mount_digital_trials(arg_0 : V) -> V {
  let group_8433 : V = default_value(arg_0, () => obj([]))
  let root : V = prop(group_8433, "root")
  let dialog : V = prop(group_8433, "dialog")
  let launcher : V = prop(group_8433, "launcher")
  let host_url : V = default_value(prop(group_8433, "hostUrl"), () => v(""))
  let fetch_impl : V = default_value(prop(group_8433, "fetchImpl"), () => {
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
  let now : V = default_value(prop(group_8433, "now"), () => {
    v(() => call(global_value("Date"), "now", []))
  })
  let download : V = default_value(prop(group_8433, "download"), () => {
    v(download_trial_export)
  })
  let download_dossier : V = prop(group_8433, "downloadDossier")
  let confirm_replace : V = default_value(prop(group_8433, "confirmReplace"), () => {
    v((text : V) => {
      invoke(prop(prop(api_bindings, "dependency_0"), "askToDiscard"), [
        prop(root, "ownerDocument"),
        text,
      ])
    })
  })
  if truthy(
      fallback(fallback(v(!truthy(root)), () => v(!truthy(dialog))), () => {
        v(!truthy(launcher))
      }),
    ) {
    return absent
  }
  put(root, "innerHTML", k_panel.val) |> ignore
  let mut continue_to_review : V = undef()
  let retained : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "mountRetainedTrials"),
    [
      obj([
        ("root", root),
        ("dialog", dialog),
        ("hostUrl", host_url),
        ("fetchImpl", fetch_impl),
        ("now", now),
        ("downloadDossier", download_dossier),
        (
          "continueToReview",
          v((id : V, still_selected : V) => {
            invoke(continue_to_review, [id, still_selected])
          }),
        ),
      ]),
    ],
  )
  let find : V = v((id : V) => {
    call(root, "querySelector", [v("#dt-" + string(id))])
  })
  let fields : V = call(global_value("Object"), "fromEntries", [
    call(
      sequence([
        v("trial-id"),
        v("session-id"),
        v("dossier-file"),
        v("result-file"),
        v("proof-file"),
        v("event-id"),
        v("reviewer"),
        v("note"),
      ]),
      "map",
      [v((id : V) => sequence([id, invoke(find, [id])]))],
    ),
  ])
  let buttons : V = call(global_value("Object"), "fromEntries", [
    call(
      sequence([
        v("import"),
        v("reopen"),
        v("lost-ack"),
        v("reconcile"),
        v("review"),
        v("export"),
      ]),
      "map",
      [v((id : V) => sequence([id, invoke(find, [id])]))],
    ),
  ])
  let base : V = combine(
    call(host_url, "replace", [
      make(global_value("RegExp"), [v("\\/$"), v("")]),
      v(""),
    ]),
    k_api.val,
  )
  let files : V = obj([
    ("dossier", absent),
    ("result", absent),
    ("proof", absent),
  ])
  let file_versions : V = obj([
    ("dossier", v(0)),
    ("result", v(0)),
    ("proof", v(0)),
  ])
  let uncertain_trials : V = make(global_value("Set"), [])
  let mut inspection : V = absent
  let mut busy : V = v(false)
  let mut last_task : V = call(global_value("Promise"), "resolve", [])
  let mut file_reads : V = v(0)
  let mut handoff_generation : V = v(0)
  let trial_id : V = v(() => {
    call(prop(lookup(fields, v("trial-id")), "value"), "trim", [])
  })
  let message : V = v((value : V, arg_1 : V) => {
    let error_value : V = default_value(arg_1, () => v(false))
    put(invoke(find, [v("status")]), "textContent", value) |> ignore
    put(
      prop(invoke(find, [v("status")]), "dataset"),
      "error",
      invoke(global_value("String"), [error_value]),
    )
    |> ignore
    undef()
  })
  let update_buttons : V = v(() => {
    let blocked : V = fallback(busy, () => v(number(file_reads) > 0.0))
    let current : V = v(same(opt(inspection, "trialId"), invoke(trial_id, [])))
    let uncertain : V = call(uncertain_trials, "has", [invoke(trial_id, [])])
    put(prop(buttons, "import"), "disabled", fallback(blocked, () => uncertain))
    |> ignore
    put(prop(buttons, "reopen"), "disabled", blocked) |> ignore
    for
      id in entries(
        sequence([v("lost-ack"), v("reconcile"), v("review"), v("export")]),
      ) {
      put(
        lookup(buttons, id),
        "disabled",
        fallback(fallback(blocked, () => v(!truthy(current))), () => uncertain),
      )
      |> ignore
    }
    if truthy(
        then_value(current, () => {
          v(same(prop(inspection, "acknowledgementState"), v("unknown")))
        }),
      ) {
      put(lookup(buttons, v("lost-ack")), "disabled", v(true)) |> ignore
    }
    if truthy(
        then_value(current, () => {
          v(!same(prop(inspection, "acknowledgementState"), v("unknown")))
        }),
      ) {
      put(prop(buttons, "reconcile"), "disabled", v(true)) |> ignore
    }
    for field in entries(call(global_value("Object"), "values", [fields])) {
      put(field, "disabled", busy) |> ignore
    }
    call(root, "setAttribute", [
      v("aria-busy"),
      invoke(global_value("String"), [busy]),
    ])
    |> ignore
    undef()
  })
  let reset_inspection : V = v(() => {
    ({
      inspection = absent
      inspection
    })
    |> ignore
    put(
      invoke(find, [v("state")]),
      "textContent",
      v("Digital-only state: unknown"),
    )
    |> ignore
    put(prop(invoke(find, [v("state")]), "dataset"), "state", v("unknown"))
    |> ignore
    put(
      invoke(find, [v("evidence-state")]),
      "textContent",
      v(
        "Digital result: unknown · binding: unknown · import acknowledgement: unknown",
      ),
    )
    |> ignore
    put(
      invoke(find, [v("revision")]),
      "textContent",
      v("Revision: unavailable"),
    )
    |> ignore
    put(
      invoke(find, [v("inspection")]),
      "textContent",
      v("No host record loaded for this trial."),
    )
    |> ignore
    put(
      invoke(find, [v("calibration")]),
      "textContent",
      v(
        "Calibration evidence is absent or unqualified until inspected. Digital readiness does not qualify physical calibration.",
      ),
    )
    |> ignore
    put(
      invoke(find, [v("export-preview")]),
      "textContent",
      v("No export requested for this trial."),
    )
    |> ignore
    put(
      invoke(find, [v("export-status")]),
      "textContent",
      v("Book retention is pending. A download is not a Book acknowledgement."),
    )
    |> ignore
    undef()
  })
  let display : V = v((payload : V, id : V) => {
    ({
      inspection = inspect_digital_trial(payload, id)
      inspection
    })
    |> ignore
    put(
      invoke(find, [v("state")]),
      "textContent",
      v("Digital-only state: " + string(prop(inspection, "state"))),
    )
    |> ignore
    put(
      prop(invoke(find, [v("state")]), "dataset"),
      "state",
      prop(inspection, "state"),
    )
    |> ignore
    put(
      invoke(find, [v("evidence-state")]),
      "textContent",
      v(
        "Digital result: " +
        string(prop(inspection, "digitalResultState")) +
        " · binding: " +
        string(prop(inspection, "bindingState")) +
        " · import acknowledgement: " +
        string(prop(inspection, "acknowledgementState")),
      ),
    )
    |> ignore
    put(
      invoke(find, [v("revision")]),
      "textContent",
      v("Revision: " + string(prop(inspection, "revision"))),
    )
    |> ignore
    put(
      invoke(find, [v("inspection")]),
      "textContent",
      call(global_value("JSON"), "stringify", [payload, absent, v(2)]),
    )
    |> ignore
    let warnings : V = sequence(
      spread([
        v(
          call(global_value("Array"), "from", [
            if truthy(
                call(global_value("Array"), "isArray", [
                  prop(payload, "blockers"),
                ]),
              ) {
              prop(payload, "blockers")
            } else {
              sequence([])
            },
          ]),
        ),
        v(
          call(global_value("Array"), "from", [
            if truthy(
                call(global_value("Array"), "isArray", [
                  prop(payload, "unknowns"),
                ]),
              ) {
              prop(payload, "unknowns")
            } else {
              sequence([])
            },
          ]),
        ),
      ]).cast(),
    )
    put(
      invoke(find, [v("calibration")]),
      "textContent",
      if truthy(prop(warnings, "length")) {
        v(
          "Evidence warnings: " +
          string(
            call(
              call(warnings, "map", [
                v((warning : V) => {
                  if truthy(v(same(v(type_name(warning)), v("string")))) {
                    warning
                  } else {
                    call(global_value("JSON"), "stringify", [warning])
                  }
                }),
              ]),
              "join",
              [v("; ")],
            ),
          ) +
          ". Digital-ready is digital evidence only; this panel never qualifies physical calibration.",
        )
      } else {
        v(
          "Check calibration in the host record. Any absent or unqualified calibration remains a warning. Digital-ready is digital evidence only; this panel never qualifies physical calibration.",
        )
      },
    )
    |> ignore
    put(
      invoke(find, [v("export-status")]),
      "textContent",
      v("Book retention is pending. A download is not a Book acknowledgement."),
    )
    |> ignore
    put(
      invoke(find, [v("export-preview")]),
      "textContent",
      v("No export requested for this revision."),
    )
    |> ignore
    undef()
  })
  let request : V = v((path : V, body : V) => {
    promise(() => {
      let response : V = wait(() => {
        invoke(fetch_impl, [
          combine(base, path),
          merge([
            obj([
              (
                "method",
                if truthy(v(same(body, undef()))) {
                  v("GET")
                } else {
                  v("POST")
                },
              ),
              (
                "headers",
                if truthy(v(same(body, undef()))) {
                  obj([("Accept", v("application/json"))])
                } else {
                  obj([
                    ("Accept", v("application/json")),
                    ("Content-Type", v("application/json")),
                  ])
                },
              ),
            ]),
            if truthy(v(same(body, undef()))) {
              obj([])
            } else {
              obj([("body", call(global_value("JSON"), "stringify", [body]))])
            },
            obj([("cache", v("no-store"))]),
          ]),
        ])
      })
      let mut payload : V = undef()
      let attempted = wrap_async(() => {
        ({
          payload = wait(() => call(response, "json", []))
          payload
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          ignore(thrown)
          return @host.reject(
            make(global_value("Error"), [
              v(
                "Host response was not readable JSON (HTTP " +
                string(prop(response, "status")) +
                ").",
              ),
            ]),
          )
        }
      }
      if truthy(v(!truthy(prop(response, "ok")))) {
        let detail : V = if truthy(
            v(same(v(type_name(opt(payload, "message"))), v("string"))),
          ) {
          prop(payload, "message")
        } else if truthy(
            v(same(v(type_name(opt(payload, "error"))), v("string"))),
          ) {
          prop(payload, "error")
        } else {
          v("Host rejected the request.")
        }
        return @host.reject(
          make(global_value("Error"), [
            v(
              "HTTP " + string(prop(response, "status")) + ": " + string(detail),
            ),
          ]),
        )
      }
      return payload
    })
  })
  let require_id : V = v(() => {
    let id : V = invoke(trial_id, [])
    if truthy(v(!truthy(id))) {
      return throw_value(make(global_value("Error"), [v("Enter a trial ID.")]))
    }
    return id
  })
  let require_current : V = v(() => {
    let id : V = invoke(require_id, [])
    if truthy(
        fallback(
          fallback(v(!truthy(inspection)), () => {
            v(!same(prop(inspection, "trialId"), id))
          }),
          () => call(uncertain_trials, "has", [id]),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v("Re-open this trial to load its current host revision first."),
        ]),
      )
    }
    return id
  })
  let run : V = v((action : V) => {
    if truthy(fallback(busy, () => v(number(file_reads) > 0.0))) {
      return last_task
    }
    ({
      busy = v(true)
      busy
    })
    |> ignore
    invoke(update_buttons, []) |> ignore
    ({
      last_task = call(
        call(
          call(call(global_value("Promise"), "resolve", []), "then", [action]),
          "catch",
          [
            v((error_value : V) => {
              invoke(message, [
                fallback(prop(error_value, "message"), () => {
                  v("The request failed. Your draft has been kept.")
                }),
                v(true),
              ])
              |> ignore
              undef()
            }),
          ],
        ),
        "finally",
        [
          v(() => {
            ({
              busy = v(false)
              busy
            })
            |> ignore
            invoke(update_buttons, []) |> ignore
            undef()
          }),
        ],
      )
      last_task
    })
    |> ignore
    return last_task
  })
  let mutate : V = v((id : V, path : V, body : V) => {
    promise(() => {
      let attempted = wrap_async(() => {
        let payload : V = wait(() => invoke(request, [path, body]))
        @host.checked(() => invoke(display, [payload, id])) |> ignore
        @host.checked(() => call(uncertain_trials, "delete", [id])) |> ignore
        return payload
      })
      match attempted {
        Ok(value) => return value
        Err(thrown) => {
          let error_value = thrown
          @host.checked(() => call(uncertain_trials, "add", [id])) |> ignore
          @host.checked(() => {
            put(
              invoke(find, [v("state")]),
              "textContent",
              v("Digital-only state: unknown"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              prop(invoke(find, [v("state")]), "dataset"),
              "state",
              v("unknown"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(find, [v("revision")]),
              "textContent",
              v("Revision: uncertain; re-open required"),
            )
          })
          |> ignore
          return @host.reject(
            make(global_value("Error"), [
              v(
                string(prop(error_value, "message")) +
                " Outcome unconfirmed; draft kept. Re-open this trial before another action. No automatic retry was made.",
              ),
            ]),
          )
        }
      }
    })
  })
  call(launcher, "addEventListener", [
    v("click"),
    v(() => call(dialog, "showModal", [])),
  ])
  |> ignore
  call(invoke(find, [v("close")]), "addEventListener", [
    v("click"),
    v(() => call(dialog, "close", [])),
  ])
  |> ignore
  call(lookup(fields, v("trial-id")), "addEventListener", [
    v("input"),
    v(() => {
      if truthy(v(!same(opt(inspection, "trialId"), invoke(trial_id, [])))) {
        invoke(reset_inspection, []) |> ignore
      }
      if truthy(call(uncertain_trials, "has", [invoke(trial_id, [])])) {
        invoke(message, [
          v(
            "This trial has an unconfirmed request. Re-open it before another action.",
          ),
          v(true),
        ])
        |> ignore
      }
      invoke(update_buttons, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  for kind in entries(sequence([v("dossier"), v("result"), v("proof")])) {
    call(lookup(fields, v(string(kind) + "-file")), "addEventListener", [
      v("change"),
      v(() => {
        promise(() => {
          let version : V = put(
            file_versions,
            string(kind),
            combine(lookup(file_versions, kind), v(1)),
          )
          let file : V = optional_lookup(
            prop(lookup(fields, v(string(kind) + "-file")), "files"),
            v(0),
          )
          @host.checked(() => put(files, string(kind), absent)) |> ignore
          let status : V = @host.checked(() => {
            invoke(find, [v(string(kind) + "-file-status")])
          })
          @host.checked(() => {
            put(
              status,
              "textContent",
              if truthy(file) {
                v("Reading " + string(prop(file, "name")) + "…")
              } else {
                v("No file chosen")
              },
            )
          })
          |> ignore
          if truthy(v(!truthy(file))) {
            @host.checked(() => invoke(update_buttons, [])) |> ignore
            return undef()
          }
          @host.checked(() => {
            file_reads = combine(file_reads, v(1))
            file_reads
          })
          |> ignore
          @host.checked(() => invoke(update_buttons, [])) |> ignore
          {
            defer {
              @host.checked(() => {
                file_reads = v(number(file_reads) - number(v(1)))
                file_reads
              })
              |> ignore
              @host.checked(() => invoke(update_buttons, [])) |> ignore
            }
            let attempted = wrap_async(() => {
              let text : V = wait(() => read_exact_trial_file(file))
              if truthy(v(!same(version, lookup(file_versions, kind)))) {
                return undef()
              }
              if truthy(v(!truthy(text))) {
                return @host.reject(
                  make(global_value("Error"), [v("The selected file is empty.")]),
                )
              }
              @host.checked(() => put(files, string(kind), text)) |> ignore
              @host.checked(() => {
                put(
                  status,
                  "textContent",
                  v(string(prop(file, "name")) + " · exact UTF-8 text loaded"),
                )
              })
              |> ignore
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                if truthy(v(!same(version, lookup(file_versions, kind)))) {
                  return undef()
                }
                @host.checked(() => {
                  put(
                    status,
                    "textContent",
                    v(
                      string(prop(file, "name")) +
                      " · could not read exact UTF-8 text",
                    ),
                  )
                })
                |> ignore
                @host.checked(() => {
                  invoke(message, [
                    fallback(prop(error_value, "message"), () => {
                      v("The file could not be read.")
                    }),
                    v(true),
                  ])
                })
                |> ignore
              }
            }
          }
          undef()
        })
      }),
    ])
    |> ignore
  }
  call(prop(buttons, "import"), "addEventListener", [
    v("click"),
    v(() => {
      invoke(run, [
        v(() => {
          promise(() => {
            let id : V = @host.checked(() => invoke(require_id, []))
            if truthy(@host.checked(() => call(uncertain_trials, "has", [id]))) {
              return @host.reject(
                make(global_value("Error"), [
                  v(
                    "Re-open this trial before repeating an unconfirmed import.",
                  ),
                ]),
              )
            }
            let session_id : V = @host.checked(() => {
              call(prop(lookup(fields, v("session-id")), "value"), "trim", [])
            })
            if truthy(v(!truthy(session_id))) {
              return @host.reject(
                make(global_value("Error"), [
                  v("Enter the MoonMoon session ID."),
                ]),
              )
            }
            if truthy(
                fallback(v(!truthy(prop(files, "dossier"))), () => {
                  v(!truthy(prop(files, "result")))
                }),
              ) {
              return @host.reject(
                make(global_value("Error"), [
                  v(
                    "Choose both the exact dossier envelope and digital result files.",
                  ),
                ]),
              )
            }
            wait(() => {
              invoke(mutate, [
                id,
                v("/import"),
                obj([
                  ("trial_id", id),
                  ("session_id", session_id),
                  ("dossier_text", prop(files, "dossier")),
                  ("result_text", prop(files, "result")),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_2"), "selectToolTab"),
                [root, v("dt-panel-inspect")],
              )
            })
            |> ignore
            @host.checked(() => {
              invoke(message, [
                v(
                  "Digital evidence imported. Inspect the state and warnings; physical authority remains false.",
                ),
              ])
            })
            |> ignore
            undef()
          })
        }),
      ])
    }),
  ])
  |> ignore
  let reopen : V = v((id : V, arg_1 : V, arg_2 : V) => {
    promise(() => {
      let still_current : V = default_value(arg_1, () => v(() => v(true)))
      let replace_draft : V = default_value(arg_2, () => v(false))
      @host.checked(() => invoke(reset_inspection, [])) |> ignore
      let payload : V = wait(() => {
        invoke(request, [
          v("/" + string(invoke(global_value("encodeURIComponent"), [id]))),
        ])
      })
      if truthy(@host.checked(() => v(!truthy(invoke(still_current, []))))) {
        @host.checked(() => {
          invoke(message, [
            v(
              "Review handoff cancelled because the selection or panel changed. Your editor draft has been kept.",
            ),
          ])
        })
        |> ignore
        return undef()
      }
      let verified : V = @host.checked(() => inspect_digital_trial(payload, id))
      if truthy(replace_draft) {
        for field in entries(call(global_value("Object"), "values", [fields])) {
          @host.checked(() => put(field, "value", v(""))) |> ignore
        }
        for kind in entries(sequence([v("dossier"), v("result"), v("proof")])) {
          @host.checked(() => put(files, string(kind), absent)) |> ignore
          @host.checked(() => {
            put(
              file_versions,
              string(kind),
              combine(lookup(file_versions, kind), v(1)),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(find, [v(string(kind) + "-file-status")]),
              "textContent",
              v("No file chosen"),
            )
          })
          |> ignore
        }
        @host.checked(() => put(lookup(fields, v("trial-id")), "value", id))
        |> ignore
        @host.checked(() => {
          put(
            lookup(fields, v("session-id")),
            "value",
            fallback(
              prop(
                prop(prop(verified, "record"), "import_request"),
                "session_id",
              ),
              () => v(""),
            ),
          )
        })
        |> ignore
      }
      @host.checked(() => invoke(display, [payload, id])) |> ignore
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "selectToolTab"), [
          root,
          v("dt-panel-review"),
        ])
      })
      |> ignore
      optional_method(prop(fields, "reviewer"), "scrollIntoView", [
        obj([("block", v("center"))]),
      ])
      |> ignore
      optional_method(prop(fields, "reviewer"), "focus", []) |> ignore
      @host.checked(() => call(uncertain_trials, "delete", [id])) |> ignore
      @host.checked(() => {
        invoke(message, [
          if truthy(
              v(same(prop(inspection, "acknowledgementState"), v("unknown"))),
            ) {
            v(
              "Re-opened with an unknown import acknowledgement. Reconcile the same attempt with manual proof; nothing retries automatically.",
            )
          } else if truthy(v(same(prop(inspection, "state"), v("unknown")))) {
            v(
              "Re-opened with unknown evidence or binding. Inspect the warnings; a review note cannot resolve missing calibration or grant authority.",
            )
          } else if truthy(replace_draft) {
            v(
              "Opened the selected trial at its current host revision. Enter a named review or choose matching reconciliation proof; nothing was recorded automatically.",
            )
          } else {
            v(
              "Re-opened the host record. Your file selections and review draft have been kept.",
            )
          },
        ])
      })
      |> ignore
      undef()
    })
  })
  call(prop(buttons, "reopen"), "addEventListener", [
    v("click"),
    v(() => invoke(run, [v(() => invoke(reopen, [invoke(require_id, [])]))])),
  ])
  |> ignore
  continue_to_review = v((id : V, still_selected : V) => {
    promise(() => {
      if truthy(
          @host.checked(() => {
            fallback(fallback(busy, () => v(number(file_reads) > 0.0)), () => {
              v(!truthy(invoke(still_selected, [])))
            })
          }),
        ) {
        return last_task
      }
      let replacing : V = @host.checked(() => v(!same(invoke(trial_id, []), id)))
      let has_draft : V = @host.checked(() => {
        fallback(
          call(call(global_value("Object"), "values", [fields]), "some", [
            v((field : V) => prop(field, "value")),
          ]),
          () => {
            call(call(global_value("Object"), "values", [files]), "some", [
              global_value("Boolean"),
            ])
          },
        )
      })
      if truthy(
          {
            let condition = then_value(replacing, () => has_draft)
            if truthy(condition) {
              v(
                !truthy(
                  wait(() => {
                    invoke(confirm_replace, [
                      v(
                        "Open this trial and discard the current fields, files and review draft? Saved trials will stay unchanged.",
                      ),
                    ])
                  }),
                ),
              )
            } else {
              condition
            }
          },
        ) {
        return last_task
      }
      let generation : V = {
        handoff_generation = combine(handoff_generation, v(1))
        handoff_generation
      }
      return @host.checked(() => {
        invoke(run, [
          v(() => {
            invoke(reopen, [
              id,
              v(() => {
                then_value(v(same(generation, handoff_generation)), () => {
                  invoke(still_selected, [])
                })
              }),
              replacing,
            ])
          }),
        ])
      })
    })
  })
  let cancel_handoff : V = v(() => {
    ({
      handoff_generation = combine(handoff_generation, v(1))
      handoff_generation
    })
    |> ignore
    undef()
  })
  call(dialog, "addEventListener", [v("close"), cancel_handoff]) |> ignore
  call(dialog, "addEventListener", [v("cancel"), cancel_handoff]) |> ignore
  for kind in entries(sequence([v("lost-ack"), v("reconcile"), v("review")])) {
    call(lookup(buttons, kind), "addEventListener", [
      v("click"),
      v(() => {
        invoke(run, [
          v(() => {
            promise(() => {
              let id : V = @host.checked(() => invoke(require_current, []))
              if truthy(
                  then_value(
                    v(
                      same(
                        prop(inspection, "acknowledgementState"),
                        v("unknown"),
                      ),
                    ),
                    () => v(same(kind, v("lost-ack"))),
                  ),
                ) {
                return @host.reject(
                  make(global_value("Error"), [
                    v(
                      "The import acknowledgement is already unknown. Reconcile the same attempt with manual proof.",
                    ),
                  ]),
                )
              }
              if truthy(
                  then_value(
                    v(
                      !same(
                        prop(inspection, "acknowledgementState"),
                        v("unknown"),
                      ),
                    ),
                    () => v(same(kind, v("reconcile"))),
                  ),
                ) {
                return @host.reject(
                  make(global_value("Error"), [
                    v(
                      "Manual reconciliation is only for an unknown import acknowledgement.",
                    ),
                  ]),
                )
              }
              let event_id : V = @host.checked(() => {
                call(prop(lookup(fields, v("event-id")), "value"), "trim", [])
              })
              if truthy(v(!truthy(event_id))) {
                return @host.reject(
                  make(global_value("Error"), [v("Enter a unique event ID.")]),
                )
              }
              if truthy(
                  then_value(v(same(kind, v("reconcile"))), () => {
                    v(!truthy(prop(files, "proof")))
                  }),
                ) {
                return @host.reject(
                  make(global_value("Error"), [
                    v(
                      "Choose the exact frozen result file from this attempt as manual proof.",
                    ),
                  ]),
                )
              }
              let reviewer : V = @host.checked(() => {
                call(prop(prop(fields, "reviewer"), "value"), "trim", [])
              })
              let note : V = prop(prop(fields, "note"), "value")
              if truthy(
                  @host.checked(() => {
                    then_value(
                      fallback(v(same(kind, v("review"))), () => {
                        v(same(kind, v("reconcile")))
                      }),
                      () => {
                        fallback(v(!truthy(reviewer)), () => {
                          v(!truthy(call(note, "trim", [])))
                        })
                      },
                    )
                  }),
                ) {
                return @host.reject(
                  make(global_value("Error"), [
                    v("Enter both a reviewer name and a review note."),
                  ]),
                )
              }
              if truthy(@host.checked(() => v(!truthy(call(note, "trim", []))))) {
                return @host.reject(
                  make(global_value("Error"), [
                    v(
                      "Enter an explanation for the lost inert import acknowledgement.",
                    ),
                  ]),
                )
              }
              wait(() => {
                invoke(mutate, [
                  id,
                  v("/event"),
                  obj([
                    ("trial_id", id),
                    ("expected_revision", prop(inspection, "revision")),
                    ("event_id", event_id),
                    ("kind", kind),
                    (
                      "proof_text",
                      if truthy(v(same(kind, v("reconcile")))) {
                        prop(files, "proof")
                      } else {
                        v("")
                      },
                    ),
                    (
                      "reviewer",
                      if truthy(v(same(kind, v("lost-ack")))) {
                        v("")
                      } else {
                        reviewer
                      },
                    ),
                    ("note", note),
                    (
                      "now_ms",
                      invoke(global_value("String"), [invoke(now, [])]),
                    ),
                  ]),
                ])
              })
              |> ignore
              @host.checked(() => {
                invoke(message, [
                  if truthy(v(same(kind, v("lost-ack")))) {
                    v(
                      "Recorded loss of the inert import acknowledgement. Reconcile the same attempt with its exact frozen result; no retry was made.",
                    )
                  } else if truthy(v(same(kind, v("review")))) {
                    v(
                      "Named review recorded as a note. No authority was granted.",
                    )
                  } else {
                    v(
                      "Manual reconciliation recorded for this attempt. Inspect the returned digital-only state.",
                    )
                  },
                ])
              })
              |> ignore
              undef()
            })
          }),
        ])
      }),
    ])
    |> ignore
  }
  call(prop(buttons, "export"), "addEventListener", [
    v("click"),
    v(() => {
      invoke(run, [
        v(() => {
          promise(() => {
            let id : V = @host.checked(() => invoke(require_current, []))
            let payload : V = wait(() => {
              invoke(request, [v("/export"), obj([("trial_id", id)])])
            })
            if truthy(
                @host.checked(() => {
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          v(
                            !same(
                              opt(payload, "contract_id"),
                              v("moonrobo.digital-incident-export.v1"),
                            ),
                          ),
                          () => {
                            v(
                              !same(
                                prop(payload, "retention_state"),
                                v("pending-book-review"),
                              ),
                            )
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
                      () => v(!truthy(prop(payload, "submission"))),
                    ),
                    () => {
                      v(
                        !truthy(
                          call(global_value("Array"), "isArray", [
                            prop(payload, "evidence"),
                          ]),
                        ),
                      )
                    },
                  )
                }),
              ) {
              return @host.reject(
                make(global_value("Error"), [
                  v(
                    "The host did not return a valid pending Book incident export. No download or Book acknowledgement was created.",
                  ),
                ]),
              )
            }
            @host.checked(() => {
              put(
                invoke(find, [v("export-preview")]),
                "textContent",
                call(global_value("JSON"), "stringify", [payload, absent, v(2)]),
              )
            })
            |> ignore
            @host.checked(() => invoke(download, [payload, id])) |> ignore
            @host.checked(() => {
              put(
                invoke(find, [v("export-status")]),
                "textContent",
                v(
                  "Export download prepared. Book retention remains pending; no Book acknowledgement has been received here.",
                ),
              )
            })
            |> ignore
            @host.checked(() => {
              invoke(message, [
                v(
                  "Pending Book export prepared for download. This does not confirm Book retention.",
                ),
              ])
            })
            |> ignore
            undef()
          })
        }),
      ])
    }),
  ])
  |> ignore
  invoke(update_buttons, []) |> ignore
  return obj([
    (
      "whenIdle",
      v(() => {
        promise(() => {
          wait(() => last_task) |> ignore
          wait(() => call(retained, "whenIdle", [])) |> ignore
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
  k_states.val = make(global_value("Set"), [
    sequence([v("digital-ready"), v("blocked"), v("unknown")]),
  ])
  k_panel.val = v(
    "\n  <header class=\"digital-trials-heading\">\n    <div><h2 id=\"digital-trials-title\">Digital trials</h2></div>\n    <button id=\"dt-close\" class=\"dialog-close\" type=\"button\" aria-label=\"Close digital trial inspection\"><span class=\"close-mark\" aria-hidden=\"true\">×</span></button>\n  </header>\n  <p class=\"digital-trials-boundary\">Simulation records · no robot control</p>\n  <p id=\"dt-status\" role=\"status\" aria-live=\"polite\">No trial loaded. Choose your MoonMoon files or re-open an existing trial.</p>\n  <div data-tool-workspace>\n  " +
    string(
      invoke(prop(prop(api_bindings, "dependency_2"), "toolTabs"), [
        v("dt"),
        sequence([
          sequence([v("import"), v("Import"), v("data")]),
          sequence([v("inspect"), v("Results"), v("observe")]),
          sequence([v("review"), v("Review"), v("shield")]),
          sequence([v("compare"), v("Compare"), v("flask")]),
          sequence([v("export"), v("Export"), v("data")]),
        ]),
      ]),
    ) +
    "\n  <div id=\"dt-panel-compare\" role=\"tabpanel\" aria-labelledby=\"dt-tab-compare\" tabindex=\"0\" hidden>" +
    string(prop(prop(api_bindings, "dependency_1"), "RETAINED_TRIAL_PANEL")) +
    "</div>\n  <div class=\"digital-trials-grid\">\n    <section id=\"dt-panel-import\" role=\"tabpanel\" aria-labelledby=\"dt-tab-import\" tabindex=\"0\">\n      <h3 id=\"dt-import-title\">1. Import or re-open</h3>\n      <label for=\"dt-trial-id\">Trial ID</label>\n      <input id=\"dt-trial-id\" type=\"text\" autocomplete=\"off\" spellcheck=\"false\" />\n      <label for=\"dt-session-id\">Session ID</label>\n      <input id=\"dt-session-id\" type=\"text\" autocomplete=\"off\" spellcheck=\"false\" />\n      <label for=\"dt-dossier-file\">Exact MoonMoon dossier envelope file</label>\n      <input id=\"dt-dossier-file\" type=\"file\" accept=\".json,application/json\" />\n      <small id=\"dt-dossier-file-status\">No file chosen</small>\n      <label for=\"dt-result-file\">Exact MoonMoon digital result file</label>\n      <input id=\"dt-result-file\" type=\"file\" accept=\".json,application/json\" />\n      <small id=\"dt-result-file-status\">No file chosen</small>\n      <p class=\"digital-trials-help\">Files stay unmodified. No example trial is preloaded. Drafts stay in this panel when it closes or a request fails; a page reload clears them.</p>\n      <div class=\"digital-trials-actions\">\n        <button id=\"dt-import\" type=\"button\">Import digital evidence</button>\n        <button id=\"dt-reopen\" type=\"button\">Re-open trial</button>\n      </div>\n    </section>\n    <section id=\"dt-panel-inspect\" role=\"tabpanel\" aria-labelledby=\"dt-tab-inspect\" tabindex=\"0\" hidden>\n      <h3 id=\"dt-inspection-title\">2. Inspect evidence</h3>\n      <p id=\"dt-state\" class=\"digital-trials-state\" data-state=\"unknown\">Digital-only state: unknown</p>\n      <p id=\"dt-evidence-state\">Digital result: unknown · binding: unknown · import acknowledgement: unknown</p>\n      <p id=\"dt-revision\">Revision: unavailable</p>\n      <p id=\"dt-calibration\" class=\"digital-trials-warning\">Calibration evidence is absent or unqualified until inspected. Digital readiness does not qualify physical calibration.</p>\n      <details><summary>Record details</summary><pre id=\"dt-inspection\" tabindex=\"0\" aria-label=\"Digital trial host record\">No host record loaded.</pre></details>\n    </section>\n    <section id=\"dt-panel-review\" role=\"tabpanel\" aria-labelledby=\"dt-tab-review\" tabindex=\"0\" hidden>\n      <h3 id=\"dt-event-title\">3. Record an inert event</h3>\n      <label for=\"dt-event-id\">Unique event ID</label>\n      <input id=\"dt-event-id\" type=\"text\" autocomplete=\"off\" spellcheck=\"false\" />\n      <label for=\"dt-reviewer\">Reviewer name (required for reconciliation and review)</label>\n      <input id=\"dt-reviewer\" type=\"text\" autocomplete=\"off\" />\n      <label for=\"dt-note\">Event explanation or review note (required for every event)</label>\n      <textarea id=\"dt-note\" rows=\"3\"></textarea>\n      <p class=\"digital-trials-help\">Every event uses the loaded revision. Nothing retries automatically. If a request has an uncertain outcome, re-open the trial before taking another action.</p>\n      <details><summary>Reconcile an interrupted import</summary>\n      <button id=\"dt-lost-ack\" type=\"button\">Record lost import acknowledgement</button>\n      <p class=\"digital-trials-help\">This records only loss of an inert import acknowledgement. It does not simulate a robot command, dispatch, or retry.</p>\n      <label for=\"dt-proof-file\">Manual reconciliation: exact frozen result file</label>\n      <input id=\"dt-proof-file\" type=\"file\" accept=\".json,application/json\" />\n      <small id=\"dt-proof-file-status\">No proof chosen</small>\n      <p class=\"digital-trials-help\">For an unknown import acknowledgement only: select the same frozen result bytes from this attempt and supply a reviewer name and note. Reconciliation cannot start a new attempt or execute anything.</p>\n      <button id=\"dt-reconcile\" type=\"button\">Reconcile this attempt</button>\n      </details>\n      <button id=\"dt-review\" type=\"button\">Record named review</button>\n      <p class=\"digital-trials-help\">A review is an attributed note only. It does not grant execution, calibration, or physical authority.</p>\n    </section>\n    <section id=\"dt-panel-export\" role=\"tabpanel\" aria-labelledby=\"dt-tab-export\" tabindex=\"0\" hidden>\n      <h3 id=\"dt-export-title\">4. Export for Book retention</h3>\n      <p>After a failed digital result or inert acknowledgement-loss incident, record a named review of the latest revision, then download the host export as JSON for later Book retention.</p>\n      <button id=\"dt-export\" type=\"button\">Download pending Book export</button>\n      <p id=\"dt-export-status\" class=\"digital-trials-warning\">Book retention is pending. A download is not a Book acknowledgement.</p>\n      <details><summary>Export details</summary><pre id=\"dt-export-preview\" tabindex=\"0\" aria-label=\"Pending Book export\">No export requested.</pre></details>\n    </section>\n  </div>\n  </div>",
  )
  obj([
    ("readExactTrialFile", v(read_exact_trial_file)),
    ("inspectDigitalTrial", v(inspect_digital_trial)),
    ("downloadTrialExport", v(download_trial_export)),
    ("mountDigitalTrials", v(mount_digital_trials)),
  ])
}
