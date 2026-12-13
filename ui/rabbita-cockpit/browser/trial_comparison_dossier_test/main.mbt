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
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  default_value,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let digest : Ref[V] = Ref(undef())

///|
fn source(id : V, arg_1 : V) -> V {
  let value : V = default_value(arg_1, () => v(0))
  let payload : V = obj([
    ("physical_execution_allowed", v(false)),
    ("automatic_retry_allowed", v(false)),
    ("binding_state", v("blocked")),
    ("acknowledgement_state", v("unknown")),
    ("retention_state", v("pending-book-review")),
    ("current_binding_blockers", sequence([v("Historical file differs")])),
    ("current_binding_unknowns", sequence([v("Calibration unknown")])),
    (
      "record",
      obj([
        ("contract_id", v("moonrobo.digital-trial.v1")),
        ("revision", v(1)),
        (
          "import_request",
          obj([
            ("trial_id", id),
            (
              "dossier_text",
              v("﻿exact\r\n世界\u0000<script>bad()</script>"),
            ),
            ("result_text", v(" result\r\n ")),
          ]),
        ),
        (
          "events",
          sequence([
            obj([
              ("kind", v("lost-ack")),
              ("event_id", v("lost")),
              ("reviewer", v("")),
              ("note", v("lost\u0000\n<img src=x onerror=evil()>")),
              ("proof_text", v("")),
              ("now_ms", v("17")),
            ]),
          ]),
        ),
        (
          "binding",
          obj([
            ("trial_id", id),
            ("digital_result", v("accepted")),
            ("result_digest", digest.val),
            ("baseline_digest", digest.val),
            ("blockers", sequence([])),
            ("limitations", sequence([v("Digital only")])),
            (
              "frozen_evidence",
              obj([
                ("contract_id", v("moonrobo.frozen-digital-evidence.v1")),
                ("physical_execution_allowed", v(false)),
                ("baseline_verified", v(true)),
                ("baseline_digest", digest.val),
                ("scenario_id", v("a\n# hostile\n<script>x()</script>")),
                (
                  "metrics",
                  sequence([
                    obj([
                      ("key", v("distance_m")),
                      ("unit", v("m")),
                      ("value", value),
                      ("available", v(true)),
                    ]),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
      ]),
    ),
  ])
  return merge([
    obj([]),
    invoke(prop(prop(api_bindings, "dependency_3"), "inspectRetainedTrial"), [
      payload, id,
    ]),
    obj([("observedAt", v(1700000000000.0)), ("host", v("same-origin host"))]),
  ])
}

///|
let sha : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    digest.val = combine(v("sha256:"), call(v("a"), "repeat", [v(64)]))
    sha.val = v((text : V) => {
      combine(
        v("sha256:"),
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_2"), "createHash"), [
              v("sha256"),
            ]),
            "update",
            [text, v("utf8")],
          ),
          "digest",
          [v("hex")],
        ),
      )
    })
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R50 exact payload strings and ordered events survive JSON UTF-8 export and inert reopen",
      ),
      v(() => {
        promise(() => {
          let a : V = @host.checked(() => source(v("a"), undef()))
          let b : V = @host.checked(() => source(v("b"), v(20)))
          @host.checked(() => {
            put(prop(b, "binding"), "digital_result", v("rejected"))
          })
          |> ignore
          @host.checked(() => {
            put(b, "observedAt", combine(prop(b, "observedAt"), v(50)))
          })
          |> ignore
          let files : V = wait(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_4"),
                "createTrialComparisonDossier",
              ),
              [a, b, v(1700000000100.0)],
            )
          })
          let verified : V = wait(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_4"),
                "verifyTrialComparisonDossier",
              ),
              [prop(files, "json"), prop(files, "markdown")],
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(verified, "markdown"),
              prop(files, "markdown"),
            ])
          })
          |> ignore
          let e : V = prop(verified, "envelope")
          for element_2235 in entries(call(sequence([a, b]), "entries", [])) {
            let group_2235 : V = element_2235
            let index : V = opt(group_2235, "0")
            let original : V = opt(group_2235, "1")
            let observation : V = lookup(prop(e, "observations"), index)
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(observation, "payload_digest"),
                  invoke(sha.val, [prop(observation, "payload_json")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(observation, "payload_json"),
                  ]),
                  prop(original, "payload"),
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
                      prop(
                        call(global_value("JSON"), "parse", [
                          prop(observation, "payload_json"),
                        ]),
                        "record",
                      ),
                      "import_request",
                    ),
                    "dossier_text",
                  ),
                  prop(
                    prop(prop(original, "record"), "import_request"),
                    "dossier_text",
                  ),
                ],
              )
            })
            |> ignore
          }
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(e, "manifest"), "readable_markdown_sha256"),
              invoke(sha.val, [prop(files, "markdown")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(e, "export_id"),
              invoke(sha.val, [
                call(global_value("JSON"), "stringify", [
                  sequence([
                    prop(e, "contract_id"),
                    prop(e, "exported_at_ms"),
                    call(prop(e, "observations"), "map", [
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
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(e, "comparison"),
                invoke(
                  prop(
                    prop(api_bindings, "dependency_3"),
                    "compareRetainedTrials",
                  ),
                  [a, b],
                ),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(prop(prop(e, "comparison"), "rows"), v(0)), "a"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(prop(prop(e, "comparison"), "rows"), v(0)), "delta"),
              v(20),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(prop(prop(e, "comparison"), "rows"), v(1)), "delta"),
              absent,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(files, "markdown"),
              make(global_value("RegExp"), [
                v("Historical host observation"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(files, "markdown"),
              make(global_value("RegExp"), [
                v("No atomic cross-trial snapshot"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(files, "markdown"),
              make(global_value("RegExp"), [v("not authorship or trust"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(files, "markdown"),
              make(global_value("RegExp"), [prop(e, "export_id")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(verified, "message"),
              make(global_value("RegExp"), [v("Self-consistency only"), v("")]),
            ])
          })
          |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_4"),
                    "verifyTrialComparisonDossier",
                  ),
                  [
                    prop(files, "json"),
                    combine(prop(files, "markdown"), v("\n")),
                  ],
                ),
                make(global_value("RegExp"), [v("Companion Markdown"), v("")]),
              ],
            )
          })
          |> ignore
          let other : V = wait(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_4"),
                "createTrialComparisonDossier",
              ),
              [a, b, v(1700000000200.0)],
            )
          })
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_4"),
                    "verifyTrialComparisonDossier",
                  ),
                  [prop(files, "json"), prop(other, "markdown")],
                ),
                make(global_value("RegExp"), [v("Companion Markdown"), v("")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                prop(files, "markdown"),
                make(global_value("RegExp"), [
                  v("<script>|<img|\\n# hostile"),
                  v(""),
                ]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(files, "markdown"),
              make(global_value("RegExp"), [v("&#60;script"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              v(
                number(
                  prop(lookup(prop(e, "observations"), v(1)), "observed_at_ms"),
                ) -
                number(
                  prop(lookup(prop(e, "observations"), v(0)), "observed_at_ms"),
                ),
              ),
              v(50),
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
        "R50 same trial twice, different and unverified baselines keep shared numeric semantics",
      ),
      v(() => {
        promise(() => {
          let a : V = @host.checked(() => source(v("a"), undef()))
          let b : V = @host.checked(() => source(v("b"), undef()))
          let same_value : V = wait(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_4"),
                "createTrialComparisonDossier",
              ),
              [a, a, v(1)],
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(
                  prop(prop(prop(same_value, "envelope"), "comparison"), "rows"),
                  v(0),
                ),
                "delta",
              ),
              v(0),
            ])
          })
          |> ignore
          for verified in entries(sequence([v(true), v(false)])) {
            @host.checked(() => {
              put(
                prop(b, "binding"),
                "baseline_digest",
                combine(v("sha256:"), call(v("b"), "repeat", [v(64)])),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                prop(b, "evidence"),
                "baseline_digest",
                prop(prop(b, "binding"), "baseline_digest"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(prop(b, "evidence"), "baseline_verified", verified)
            })
            |> ignore
            @host.checked(() => put(b, "verifiedBaseline", verified)) |> ignore
            let result_value : V = wait(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_4"),
                  "createTrialComparisonDossier",
                ),
                [a, b, v(1)],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    prop(prop(result_value, "envelope"), "comparison"),
                    "state",
                  ),
                  v("different-or-unverified-baseline"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(
                  prop(
                    prop(prop(result_value, "envelope"), "comparison"),
                    "rows",
                  ),
                  "every",
                  [v((row : V) => v(same(prop(row, "delta"), absent)))],
                ),
              ])
            })
            |> ignore
            wait(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_4"),
                  "verifyTrialComparisonDossier",
                ),
                [prop(result_value, "json")],
              )
            })
            |> ignore
          }
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R50 verification rejects digest tampering, changed summaries, authority, versions, selection and oversize",
      ),
      v(() => {
        promise(() => {
          let files : V = wait(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_4"),
                "createTrialComparisonDossier",
              ),
              [source(v("a"), undef()), source(v("b"), undef()), v(1)],
            )
          })
          for
            mutate in entries(
              sequence([
                v((e : V) => {
                  put(
                    lookup(prop(e, "observations"), v(0)),
                    "payload_json",
                    combine(
                      prop(
                        lookup(prop(e, "observations"), v(0)),
                        "payload_json",
                      ),
                      v(" "),
                    ),
                  )
                  |> ignore
                  undef()
                }),
                v((e : V) => {
                  put(
                    lookup(prop(e, "observations"), v(0)),
                    "payload_digest",
                    combine(v("sha256:"), call(v("0"), "repeat", [v(64)])),
                  )
                  |> ignore
                  undef()
                }),
                v((e : V) => {
                  put(lookup(prop(e, "observations"), v(1)), "side", v("A"))
                  |> ignore
                  undef()
                }),
                v((e : V) => {
                  put(
                    lookup(prop(e, "observations"), v(0)),
                    "trial_id",
                    v("wrong"),
                  )
                  |> ignore
                  undef()
                }),
                v((e : V) => {
                  put(
                    lookup(prop(prop(e, "comparison"), "rows"), v(0)),
                    "delta",
                    v(99),
                  )
                  |> ignore
                  undef()
                }),
                v((e : V) => {
                  put(
                    e,
                    "readable_markdown",
                    combine(prop(e, "readable_markdown"), v("\nAltered")),
                  )
                  |> ignore
                  undef()
                }),
                v((e : V) => {
                  put(
                    prop(e, "manifest"),
                    "readable_markdown_sha256",
                    digest.val,
                  )
                  |> ignore
                  undef()
                }),
                v((e : V) => {
                  put(e, "physical_execution_allowed", v(true)) |> ignore
                  undef()
                }),
                v((e : V) => {
                  put(
                    e,
                    "contract_id",
                    v("moonrobo.trial-comparison-dossier.v2"),
                  )
                  |> ignore
                  undef()
                }),
                v((e : V) => {
                  put(
                    lookup(prop(e, "observations"), v(0)),
                    "observed_at_ms",
                    v(-1.0),
                  )
                  |> ignore
                  undef()
                }),
                v((e : V) => {
                  put(e, "export_id", digest.val) |> ignore
                  undef()
                }),
              ]),
            ) {
            let changed : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [prop(files, "json")])
            })
            @host.checked(() => invoke(mutate, [changed])) |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_4"),
                      "verifyTrialComparisonDossier",
                    ),
                    [call(global_value("JSON"), "stringify", [changed])],
                  ),
                ],
              )
            })
            |> ignore
          }
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_4"),
                    "verifyTrialComparisonDossier",
                  ),
                  [
                    call(v("x"), "repeat", [
                      combine(
                        prop(
                          prop(api_bindings, "dependency_4"),
                          "DOSSIER_LIMIT",
                        ),
                        v(1),
                      ),
                    ]),
                  ],
                ),
                make(global_value("RegExp"), [v("size limit"), v("")]),
              ],
            )
          })
          |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_4"),
                    "createTrialComparisonDossier",
                  ),
                  [source(v("a"), undef()), absent, v(1)],
                ),
                make(global_value("RegExp"), [v("both trials"), v("")]),
              ],
            )
          })
          |> ignore
          let missing : V = @host.checked(() => source(v("b"), undef()))
          @host.checked(() => {
            call(global_value("Reflect"), "deleteProperty", [
              prop(prop(missing, "record"), "import_request"),
              v("result_text"),
            ])
          })
          |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_4"),
                    "createTrialComparisonDossier",
                  ),
                  [source(v("a"), undef()), missing, v(1)],
                ),
                make(global_value("RegExp"), [
                  v("original dossier and result"),
                  v(""),
                ]),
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
        "R50 snapshot is captured before asynchronous digest; downloads preserve exact files and MIME",
      ),
      v(() => {
        promise(() => {
          let a : V = @host.checked(() => source(v("a"), undef()))
          let b : V = @host.checked(() => source(v("b"), undef()))
          let original : V = @host.checked(() => {
            call(global_value("JSON"), "stringify", [prop(a, "payload")])
          })
          let pending : V = @host.checked(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_4"),
                "createTrialComparisonDossier",
              ),
              [a, b, v(1)],
            )
          })
          @host.checked(() => {
            put(
              prop(prop(a, "record"), "import_request"),
              "dossier_text",
              v("changed after export click"),
            )
          })
          |> ignore
          let files : V = wait(() => pending)
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(prop(prop(files, "envelope"), "observations"), v(0)),
                "payload_json",
              ),
              original,
            ])
          })
          |> ignore
          let blobs : V = sequence([])
          let clicks : V = sequence([])
          let revoked : V = sequence([])
          let document : V = @host.checked(() => {
            obj([
              ("body", obj([("appendChild", v(() => undef()))])),
              (
                "createElement",
                v(() => {
                  obj([
                    (
                      "click",
                      invoke(v(@host.bound_method), [
                        v((receiver : V) => {
                          call(clicks, "push", [prop(receiver, "download")])
                          |> ignore
                          undef()
                        }),
                      ]),
                    ),
                    ("remove", v(() => undef())),
                  ])
                }),
              ),
            ])
          })
          let url : V = @host.checked(() => {
            obj([
              (
                "createObjectURL",
                v((blob : V) => {
                  call(blobs, "push", [blob]) |> ignore
                  return v("blob:" + string(prop(blobs, "length")))
                }),
              ),
              (
                "revokeObjectURL",
                v((href : V) => {
                  call(revoked, "push", [href]) |> ignore
                  undef()
                }),
              ),
            ])
          })
          @host.checked(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_4"),
                "downloadComparisonDossier",
              ),
              [files, document, url],
            )
          })
          |> ignore
          let stem : V = @host.checked(() => {
            combine(
              v("trial-comparison-"),
              call(prop(prop(files, "envelope"), "export_id"), "slice", [
                v(7),
                v(23),
              ]),
            )
          })
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                clicks,
                sequence([v(string(stem) + ".md"), v(string(stem) + ".json")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [revoked, sequence([v("blob:1"), v("blob:2")])],
            )
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => call(lookup(blobs, v(0)), "text", [])),
            prop(files, "markdown"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => call(lookup(blobs, v(1)), "text", [])),
            prop(files, "json"),
          ])
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(blobs, v(1)), "type"),
              v("application/json"),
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
