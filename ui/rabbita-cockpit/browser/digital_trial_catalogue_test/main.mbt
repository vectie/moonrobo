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
  optional_lookup,
  type_name,
  wait,
  promise,
  throw_value,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
#export_name("base__Element__Object__0")
pub fn element_init(receiver : V) -> V {
  put(receiver, "listeners", make(global_value("Map"), [])) |> ignore
  put(receiver, "value", v("")) |> ignore
  put(receiver, "textContent", v("")) |> ignore
  put(receiver, "dataset", obj([])) |> ignore
  put(receiver, "disabled", v(false)) |> ignore
  put(receiver, "files", sequence([])) |> ignore
  put(receiver, "children", sequence([])) |> ignore
  undef()
}

///|
#export_name("get__Element__value__0")
pub fn element_get_value(receiver : V) -> V {
  return prop(receiver, "_value")
}

///|
#export_name("set__Element__value__1")
pub fn element_set_value(receiver : V, value : V) -> V {
  put(receiver, "_value", value) |> ignore
  if truthy(then_value(v(same(value, v(""))), () => prop(receiver, "files"))) {
    put(receiver, "files", sequence([])) |> ignore
  }
  undef()
}

///|
#export_name("method__Element__addEventListener__2")
pub fn element_add_event_listener(receiver : V, name : V, fn_value : V) -> V {
  call(prop(receiver, "listeners"), "set", [
    name,
    sequence(
      spread([
        v(
          call(global_value("Array"), "from", [
            fallback(call(prop(receiver, "listeners"), "get", [name]), () => {
              sequence([])
            }),
          ]),
        ),
        sequence([fn_value]),
      ]).cast(),
    ),
  ])
  |> ignore
  undef()
}

///|
#export_name("method__Element__dispatch__1")
pub fn element_dispatch(receiver : V, name : V) -> V {
  promise(() => {
    for
      fn_value in entries(
        fallback(call(prop(receiver, "listeners"), "get", [name]), () => {
          sequence([])
        }),
      ) {
      wait(() => invoke(fn_value, [obj([("target", receiver)])])) |> ignore
    }
    undef()
  })
}

///|
#export_name("method__Element__replaceChildren__rest")
pub fn element_replace_children(receiver : V, children : V) -> V {
  put(receiver, "children", children) |> ignore
  put(
    receiver,
    "value",
    fallback(opt(lookup(children, v(0)), "value"), () => v("")),
  )
  |> ignore
  undef()
}

///|
#export_name("method__Element__setAttribute__0")
pub fn element_set_attribute(_receiver : V) -> V {
  undef()
}

///|
#export_name("method__Element__showModal__0")
pub fn element_show_modal(receiver : V) -> V {
  put(receiver, "open", v(true)) |> ignore
  undef()
}

///|
#export_name("method__Element__close__0")
pub fn element_close(receiver : V) -> V {
  put(receiver, "open", v(false)) |> ignore
  return call(receiver, "dispatch", [v("close")])
}

///|
#export_name("base__Root__Element__0")
pub fn root_init(receiver : V) -> V {
  element_init(receiver) |> ignore
  put(
    receiver,
    "ownerDocument",
    obj([("createElement", v(() => make(prop(api_bindings, "Element"), [])))]),
  )
  |> ignore
  undef()
}

///|
#export_name("set__Root__innerHTML__1")
pub fn root_set_inner_h_t_m_l(receiver : V, markup : V) -> V {
  put(receiver, "markup", markup) |> ignore
  put(
    receiver,
    "elements",
    make(global_value("Map"), [
      call(
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                call(markup, "matchAll", [
                  make(global_value("RegExp"), [v("id=\"([^\"]+)\""), v("g")]),
                ]),
              ]),
            ),
          ]).cast(),
        ),
        "map",
        [
          v((arg_0 : V) => {
            let group_1556 : V = arg_0
            let id : V = opt(group_1556, "1")
            sequence([id, make(prop(api_bindings, "Element"), [])])
          }),
        ],
      ),
    ]),
  )
  |> ignore
  undef()
}

///|
#export_name("method__Root__querySelector__1")
pub fn root_query_selector(receiver : V, selector : V) -> V {
  let el : V = call(prop(receiver, "elements"), "get", [
    call(selector, "slice", [v(1)]),
  ])
  call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [el, selector])
  |> ignore
  return el
}

///|
fn harness(fetch_impl : V, arg_1 : V, arg_2 : V) -> V {
  let host_url : V = default_value(arg_1, () => v(""))
  let options : V = default_value(arg_2, () => obj([]))
  let root : V = make(prop(api_bindings, "Root"), [])
  let dialog : V = make(prop(api_bindings, "Element"), [])
  let requests : V = sequence([])
  let downloads : V = sequence([])
  let api : V = invoke(
    prop(prop(api_bindings, "dependency_8"), "mountDigitalTrials"),
    [
      merge([
        obj([
          ("root", root),
          ("dialog", dialog),
          ("launcher", make(prop(api_bindings, "Element"), [])),
          ("hostUrl", host_url),
          (
            "fetchImpl",
            v((url : V, options : V) => {
              promise(() => {
                @host.checked(() => {
                  call(requests, "push", [
                    merge([obj([("url", url)]), options, obj([])]),
                  ])
                })
                |> ignore
                return @host.checked(() => invoke(fetch_impl, [url, options]))
              })
            }),
          ),
          (
            "downloadDossier",
            v((files : V) => call(downloads, "push", [files])),
          ),
        ]),
        options,
        obj([]),
      ]),
    ],
  )
  let el : V = v((id : V) => {
    call(root, "querySelector", [v("#rt-" + string(id))])
  })
  return obj([
    ("root", root),
    ("dialog", dialog),
    ("requests", requests),
    ("downloads", downloads),
    ("api", api),
    ("el", el),
    (
      "refresh",
      v(() => call(invoke(el, [v("refresh")]), "dispatch", [v("click")])),
    ),
    (
      "select",
      v((side : V, value : V) => {
        put(invoke(el, [side]), "value", value) |> ignore
        return call(invoke(el, [side]), "dispatch", [v("change")])
      }),
    ),
  ])
}

///|
let hash : Ref[V] = Ref(undef())

///|
let digest : Ref[V] = Ref(undef())

///|
fn payload(id : V, arg_1 : V) -> V {
  let decision : V = default_value(arg_1, () => v("accepted"))
  return obj([
    ("physical_execution_allowed", v(false)),
    ("automatic_retry_allowed", v(false)),
    ("state", v("unknown")),
    ("binding_state", v("unknown")),
    ("acknowledgement_state", v("confirmed")),
    ("retention_state", v("pending-book-review")),
    ("blockers", sequence([])),
    ("unknowns", sequence([v("Calibration unqualified")])),
    (
      "record",
      obj([
        ("contract_id", v("moonrobo.digital-trial.v1")),
        ("revision", v(0)),
        ("events", sequence([])),
        (
          "import_request",
          obj([
            ("trial_id", id),
            ("dossier_text", v("exact dossier\r\n")),
            ("result_text", v("exact result\u0000")),
          ]),
        ),
        (
          "binding",
          obj([
            ("trial_id", id),
            ("digital_result", decision),
            ("result_digest", digest.val),
            ("baseline_digest", digest.val),
            ("robot_id", v("rover")),
            ("robot_revision", v("r1")),
            (
              "blockers",
              if truthy(v(same(decision, v("rejected")))) {
                sequence([v("Digital result rejected")])
              } else {
                sequence([])
              },
            ),
            ("limitations", sequence([v("Digital only")])),
            (
              "frozen_evidence",
              obj([
                ("contract_id", v("moonrobo.frozen-digital-evidence.v1")),
                ("physical_execution_allowed", v(false)),
                ("baseline_verified", v(true)),
                ("baseline_digest", digest.val),
                (
                  "metrics",
                  sequence([
                    obj([
                      ("key", v("distance_m")),
                      ("value", v(60)),
                      ("unit", v("m")),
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
}

///|
let catalogue : Ref[V] = Ref(undef())

///|
let response : Ref[V] = Ref(undef())

///|
let queue : Ref[V] = Ref(undef())

///|
fn files_snapshot(root : V) -> V {
  promise(() => {
    let result_value : V = obj([])
    fn visit(relative : V) -> V {
      promise(() => {
        for
          entry in entries(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readdir"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [root, relative],
                ),
                obj([("withFileTypes", v(true))]),
              ])
            }),
          ) {
          let name : V = @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
              relative,
              prop(entry, "name"),
            ])
          })
          if truthy(@host.checked(() => call(entry, "isDirectory", []))) {
            wait(() => visit(name)) |> ignore
          } else {
            put(
              result_value,
              string(name),
              invoke(hash.val, [
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    call(
                      prop(prop(api_bindings, "dependency_6"), "default"),
                      "join",
                      [root, name],
                    ),
                  ])
                }),
              ]),
            )
            |> ignore
          }
        }
        undef()
      })
    }
    wait(() => visit(v(""))) |> ignore
    return result_value
  })
}

///|
let k_api : Ref[V] = Ref(undef())

///|
let editor : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    hash.val = v((bytes : V) => {
      call(
        call(
          invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [bytes],
        ),
        "digest",
        [v("hex")],
      )
    })
    digest.val = combine(v("sha256:"), call(v("a"), "repeat", [v(64)]))
    catalogue.val = v((arg_0 : V) => {
      let entries_value : V = default_value(arg_0, () => {
        call(sequence([v("a"), v("b")]), "map", [
          v((trial_id : V) => {
            obj([
              ("trial_id", trial_id),
              ("state", v("verified")),
              ("selectable", v(true)),
            ])
          }),
        ])
      })
      obj([
        ("contract_id", v("moonrobo.digital-trial-catalogue.v1")),
        ("physical_execution_allowed", v(false)),
        ("state", v("available")),
        ("limit", v(32)),
        ("truncated", v(false)),
        ("entries", entries_value),
      ])
    })
    response.val = v((data : V, arg_1 : V) => {
      let status : V = default_value(arg_1, () => v(200))
      obj([
        ("ok", v(same(status, v(200)))),
        ("status", status),
        ("json", v(() => promise(() => { return data }))),
        (
          "text",
          v(() => promise(() => call(global_value("JSON"), "stringify", [data]))),
        ),
      ])
    })
    queue.val = invoke(v(@host.collect_args), [
      v((items : V) => {
        v(() => {
          promise(() => {
            let item : V = @host.checked(() => call(items, "shift", []))
            if truthy(v(same(v(type_name(item)), v("function")))) {
              return @host.checked(() => invoke(item, []))
            }
            if truthy(
                @host.checked(() => {
                  call(
                    prop(global_value("Error"), "prototype"),
                    "isPrototypeOf",
                    [item],
                  )
                }),
              ) {
              return @host.reject(item)
            }
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                item,
              ])
            })
            |> ignore
            return item
          })
        })
      }),
    ])
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R37 matching verified baseline permits descriptive numeric deltas only",
      ),
      v(() => {
        let a : V = payload(v("a"), undef())
        let b : V = payload(v("b"), v("rejected"))
        put(
          lookup(
            prop(
              prop(prop(prop(b, "record"), "binding"), "frozen_evidence"),
              "metrics",
            ),
            v(0),
          ),
          "value",
          v(70),
        )
        |> ignore
        let mut view : V = invoke(
          prop(prop(api_bindings, "dependency_9"), "compareRetainedTrials"),
          [
            invoke(
              prop(prop(api_bindings, "dependency_9"), "inspectRetainedTrial"),
              [a, v("a")],
            ),
            invoke(
              prop(prop(api_bindings, "dependency_9"), "inspectRetainedTrial"),
              [b, v("b")],
            ),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(lookup(prop(view, "rows"), v(0)), "delta"),
          v(10),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(lookup(prop(view, "rows"), v(1)), "delta"),
          absent,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          prop(view, "message"),
          make(global_value("RegExp"), [v("No ranking or readiness"), v("")]),
        ])
        |> ignore
        put(
          prop(prop(b, "record"), "binding"),
          "baseline_digest",
          combine(v("sha256:"), call(v("b"), "repeat", [v(64)])),
        )
        |> ignore
        put(
          prop(prop(prop(b, "record"), "binding"), "frozen_evidence"),
          "baseline_digest",
          prop(prop(prop(b, "record"), "binding"), "baseline_digest"),
        )
        |> ignore
        ({
          view = invoke(
            prop(prop(api_bindings, "dependency_9"), "compareRetainedTrials"),
            [
              invoke(
                prop(prop(api_bindings, "dependency_9"), "inspectRetainedTrial"),
                [a, v("a")],
              ),
              invoke(
                prop(prop(api_bindings, "dependency_9"), "inspectRetainedTrial"),
                [b, v("b")],
              ),
            ],
          )
          view
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(view, "state"),
          v("different-or-unverified-baseline"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(prop(view, "rows"), "every", [
            v((row : V) => v(same(prop(row, "delta"), absent))),
          ]),
        ])
        |> ignore
        put(prop(prop(b, "record"), "binding"), "baseline_digest", digest.val)
        |> ignore
        put(
          prop(prop(prop(b, "record"), "binding"), "frozen_evidence"),
          "baseline_digest",
          digest.val,
        )
        |> ignore
        put(
          prop(prop(prop(b, "record"), "binding"), "frozen_evidence"),
          "baseline_verified",
          v(false),
        )
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            lookup(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "compareRetainedTrials",
                  ),
                  [
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_9"),
                        "inspectRetainedTrial",
                      ),
                      [a, v("a")],
                    ),
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_9"),
                        "inspectRetainedTrial",
                      ),
                      [b, v("b")],
                    ),
                  ],
                ),
                "rows",
              ),
              v(0),
            ),
            "delta",
          ),
          absent,
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R37 missing nonfinite wrong-unit string duplicate and unsupported metrics are unavailable",
      ),
      v(() => {
        for
          value in entries(
            sequence([
              absent,
              undef(),
              global_value("NaN"),
              global_value("Infinity"),
              v(-number(global_value("Infinity"))),
              v("4"),
            ]),
          ) {
          let a : V = payload(v("a"), undef())
          put(
            lookup(
              prop(
                prop(prop(prop(a, "record"), "binding"), "frozen_evidence"),
                "metrics",
              ),
              v(0),
            ),
            "value",
            value,
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "compareRetainedTrials",
                    ),
                    [
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_9"),
                          "inspectRetainedTrial",
                        ),
                        [a, v("a")],
                      ),
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_9"),
                          "inspectRetainedTrial",
                        ),
                        [a, v("a")],
                      ),
                    ],
                  ),
                  "rows",
                ),
                v(0),
              ),
              "delta",
            ),
            absent,
          ])
          |> ignore
        }
        let a : V = payload(v("a"), undef())
        put(
          lookup(
            prop(
              prop(prop(prop(a, "record"), "binding"), "frozen_evidence"),
              "metrics",
            ),
            v(0),
          ),
          "unit",
          v("km"),
        )
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            lookup(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "compareRetainedTrials",
                  ),
                  [
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_9"),
                        "inspectRetainedTrial",
                      ),
                      [a, v("a")],
                    ),
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_9"),
                        "inspectRetainedTrial",
                      ),
                      [a, v("a")],
                    ),
                  ],
                ),
                "rows",
              ),
              v(0),
            ),
            "a",
          ),
          absent,
        ])
        |> ignore
        put(
          prop(prop(prop(a, "record"), "binding"), "frozen_evidence"),
          "metrics",
          sequence([
            obj([
              ("key", v("science_score")),
              ("value", v(99)),
              ("unit", v("score")),
              ("available", v(true)),
            ]),
          ]),
        )
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_9"),
                  "compareRetainedTrials",
                ),
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "inspectRetainedTrial",
                    ),
                    [a, v("a")],
                  ),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "inspectRetainedTrial",
                    ),
                    [a, v("a")],
                  ),
                ],
              ),
              "rows",
            ),
            "every",
            [v((row : V) => v(same(prop(row, "a"), absent)))],
          ),
        ])
        |> ignore
        put(
          prop(prop(prop(a, "record"), "binding"), "frozen_evidence"),
          "metrics",
          sequence([
            lookup(
              prop(
                prop(
                  prop(prop(payload(v("a"), undef()), "record"), "binding"),
                  "frozen_evidence",
                ),
                "metrics",
              ),
              v(0),
            ),
            lookup(
              prop(
                prop(
                  prop(prop(payload(v("a"), undef()), "record"), "binding"),
                  "frozen_evidence",
                ),
                "metrics",
              ),
              v(0),
            ),
          ]),
        )
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            lookup(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "compareRetainedTrials",
                  ),
                  [
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_9"),
                        "inspectRetainedTrial",
                      ),
                      [a, v("a")],
                    ),
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_9"),
                        "inspectRetainedTrial",
                      ),
                      [a, v("a")],
                    ),
                  ],
                ),
                "rows",
              ),
              v(0),
            ),
            "a",
          ),
          absent,
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R37 actual panel keeps frozen outcome, current binding, acknowledgement, reviews and raw history distinct",
      ),
      v(() => {
        promise(() => {
          let a : V = @host.checked(() => payload(v("a"), undef()))
          let b : V = @host.checked(() => payload(v("b"), v("rejected")))
          @host.checked(() => put(a, "binding_state", v("blocked"))) |> ignore
          @host.checked(() => {
            put(
              a,
              "current_binding_blockers",
              sequence([v("Current profile differs")]),
            )
          })
          |> ignore
          @host.checked(() => put(a, "acknowledgement_state", v("unknown")))
          |> ignore
          @host.checked(() => put(prop(a, "record"), "revision", v(2)))
          |> ignore
          @host.checked(() => {
            put(
              prop(a, "record"),
              "events",
              sequence([
                obj([
                  ("kind", v("lost-ack")),
                  ("event_id", v("lost")),
                  ("note", v("Unknown receipt")),
                  ("now_ms", v("1")),
                ]),
                obj([
                  ("kind", v("review")),
                  ("event_id", v("review")),
                  ("reviewer", v("<img src=x onerror=alert(1)>")),
                  ("note", v("<script>hostile()</script>")),
                  ("now_ms", v("2")),
                ]),
              ]),
            )
          })
          |> ignore
          let h : V = @host.checked(() => {
            harness(
              invoke(queue.val, [
                invoke(response.val, [invoke(catalogue.val, [])]),
                invoke(response.val, [a]),
                invoke(response.val, [b]),
              ]),
              undef(),
              undef(),
            )
          })
          wait(() => call(h, "refresh", [])) |> ignore
          wait(() => call(h, "select", [v("left"), v("a")])) |> ignore
          wait(() => call(h, "select", [v("right"), v("b")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("left-outcome")]), "textContent"),
              make(global_value("RegExp"), [v("Decision: accepted"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("left-binding")]), "textContent"),
              make(global_value("RegExp"), [v("Current profile differs"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("left-history")]), "textContent"),
              make(global_value("RegExp"), [
                v("Import acknowledgement: unknown"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("left-history")]), "textContent"),
              make(global_value("RegExp"), [v("Named reviews \\(1\\)"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("left-history")]), "textContent"),
              make(global_value("RegExp"), [
                v("<script>hostile\\(\\)<\\/script>"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("left-raw")]), "textContent"),
              call(global_value("JSON"), "stringify", [a, absent, v(2)]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("right-outcome")]), "textContent"),
              make(global_value("RegExp"), [v("Decision: rejected"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(prop(h, "requests"), "every", [
                v((item : V) => {
                  then_value(v(same(prop(item, "method"), v("GET"))), () => {
                    v(!truthy(prop(item, "body")))
                  })
                }),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                prop(prop(h, "root"), "markup"),
                make(global_value("RegExp"), [v("hostile\\(\\)"), v("")]),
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
        "R37 rapid selection, failed second side, refresh and close suppress stale evidence",
      ),
      v(() => {
        promise(() => {
          let mut release : V = undef()
          let h : V = @host.checked(() => {
            harness(
              invoke(queue.val, [
                invoke(response.val, [invoke(catalogue.val, [])]),
                v(() => {
                  make(global_value("Promise"), [
                    v((resolve : V) => {
                      ({
                        release = resolve
                        release
                      })
                      |> ignore
                      undef()
                    }),
                  ])
                }),
                invoke(response.val, [payload(v("b"), undef())]),
                invoke(response.val, [obj([]), v(409)]),
              ]),
              undef(),
              undef(),
            )
          })
          wait(() => call(h, "refresh", [])) |> ignore
          let old : V = @host.checked(() => {
            call(h, "select", [v("left"), v("a")])
          })
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(h, "select", [v("left"), v("b")])) |> ignore
          @host.checked(() => {
            invoke(release, [invoke(response.val, [payload(v("a"), undef())])])
          })
          |> ignore
          wait(() => old) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("left-status")]), "textContent"),
              make(global_value("RegExp"), [v("Inspected b"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "select", [v("right"), v("a")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("right-status")]), "textContent"),
              make(global_value("RegExp"), [v("Unavailable"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("right-raw")]), "textContent"),
              v("Unavailable"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("comparison")]), "textContent"),
              v("Unavailable"),
            ])
          })
          |> ignore
          let mut late : V = undef()
          let closed : V = @host.checked(() => {
            harness(
              invoke(queue.val, [
                invoke(response.val, [invoke(catalogue.val, [])]),
                v(() => {
                  make(global_value("Promise"), [
                    v((resolve : V) => {
                      ({
                        late = resolve
                        late
                      })
                      |> ignore
                      undef()
                    }),
                  ])
                }),
              ]),
              undef(),
              undef(),
            )
          })
          wait(() => call(closed, "refresh", [])) |> ignore
          let pending : V = @host.checked(() => {
            call(closed, "select", [v("left"), v("a")])
          })
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(prop(closed, "dialog"), "close", [])) |> ignore
          @host.checked(() => {
            invoke(late, [invoke(response.val, [payload(v("a"), undef())])])
          })
          |> ignore
          wait(() => pending) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(closed, "el", [v("left-raw")]), "textContent"),
              v("Unavailable"),
            ])
          })
          |> ignore
          let mut refresh_late : V = undef()
          let newer : V = @host.checked(() => {
            harness(
              invoke(queue.val, [
                v(() => {
                  make(global_value("Promise"), [
                    v((resolve : V) => {
                      ({
                        refresh_late = resolve
                        refresh_late
                      })
                      |> ignore
                      undef()
                    }),
                  ])
                }),
                invoke(response.val, [
                  merge([
                    obj([]),
                    invoke(catalogue.val, [sequence([])]),
                    obj([("state", v("empty"))]),
                  ]),
                ]),
              ]),
              undef(),
              undef(),
            )
          })
          let initial : V = @host.checked(() => call(newer, "refresh", []))
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(newer, "refresh", [])) |> ignore
          @host.checked(() => {
            invoke(refresh_late, [
              invoke(response.val, [invoke(catalogue.val, [])]),
            ])
          })
          |> ignore
          wait(() => initial) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(newer, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("Catalogue: empty"), v("")]),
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
        "R37 missing invalid truncated catalogue and count overflow fail closed",
      ),
      v(() => {
        promise(() => {
          let entries_value : V = @host.checked(() => {
            call(
              sequence([
                v("missing-evidence"),
                v("invalid-evidence"),
                v("truncated-history"),
                v("invalid-name"),
              ]),
              "map",
              [
                v((state : V, index : V) => {
                  obj([
                    ("trial_id", v("bad-" + string(index))),
                    ("state", state),
                    ("selectable", v(false)),
                    ("message", v("<b>preserve</b>")),
                  ])
                }),
              ],
            )
          })
          let h : V = @host.checked(() => {
            harness(
              invoke(queue.val, [
                invoke(response.val, [
                  merge([
                    obj([]),
                    invoke(catalogue.val, [sequence([])]),
                    obj([("state", v("missing"))]),
                  ]),
                ]),
                invoke(response.val, [
                  merge([
                    obj([]),
                    invoke(catalogue.val, [entries_value]),
                    obj([("state", v("truncated")), ("truncated", v(true))]),
                  ]),
                ]),
                invoke(response.val, [
                  invoke(catalogue.val, [
                    call(global_value("Array"), "from", [
                      obj([("length", v(33))]),
                      v((__value : V, index : V) => {
                        obj([
                          ("trial_id", v("trial-" + string(index))),
                          ("state", v("verified")),
                          ("selectable", v(true)),
                        ])
                      }),
                    ]),
                  ]),
                ]),
              ]),
              undef(),
              undef(),
            )
          })
          wait(() => call(h, "refresh", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("missing"), v("")]),
            ])
          })
          |> ignore
          wait(() => call(h, "refresh", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("Truncated"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("issues")]), "textContent"),
              make(global_value("RegExp"), [v("invalid-evidence"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(call(h, "el", [v("left")]), "children"), "length"),
              v(1),
            ])
          })
          |> ignore
          wait(() => call(h, "refresh", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("over-limit"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("left")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "throws",
              [
                v(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "inspectRetainedTrial",
                    ),
                    [payload(v("a"), undef()), v("b")],
                  )
                }),
                make(global_value("RegExp"), [v("invalid"), v("")]),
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
        "R50 controller exports only inspected evidence and suppresses loading error refresh close and stale exports",
      ),
      v(() => {
        promise(() => {
          let mut release : V = undef()
          let h : V = @host.checked(() => {
            harness(
              invoke(queue.val, [
                invoke(response.val, [invoke(catalogue.val, [])]),
                invoke(response.val, [payload(v("a"), undef())]),
                invoke(response.val, [payload(v("b"), undef())]),
                v(() => {
                  make(global_value("Promise"), [
                    v((resolve : V) => {
                      ({
                        release = resolve
                        release
                      })
                      |> ignore
                      undef()
                    }),
                  ])
                }),
                invoke(response.val, [obj([]), v(409)]),
                invoke(response.val, [invoke(catalogue.val, [])]),
              ]),
              undef(),
              undef(),
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("dossier-export")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "refresh", [])) |> ignore
          wait(() => call(h, "select", [v("left"), v("a")])) |> ignore
          wait(() => call(h, "select", [v("right"), v("b")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("dossier-export")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          let requests : V = prop(prop(h, "requests"), "length")
          wait(() => {
            call(call(h, "el", [v("dossier-export")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "downloads"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              requests,
            ])
          })
          |> ignore
          let verified : V = wait(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_10"),
                "verifyTrialComparisonDossier",
              ),
              [prop(lookup(prop(h, "downloads"), v(0)), "json")],
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(prop(prop(verified, "envelope"), "observations"), v(0)),
                "payload_json",
              ),
              call(global_value("JSON"), "stringify", [payload(v("a"), undef())]),
            ])
          })
          |> ignore
          let file : V = @host.checked(() => {
            call(make(global_value("TextEncoder"), []), "encode", [
              prop(lookup(prop(h, "downloads"), v(0)), "json"),
            ])
          })
          @host.checked(() => {
            put(
              call(h, "el", [v("dossier-file")]),
              "files",
              sequence([
                obj([
                  ("size", prop(file, "length")),
                  ("arrayBuffer", v(() => promise(() => prop(file, "buffer")))),
                ]),
              ]),
            )
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("dossier-file")]), "dispatch", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("dossier-file-status")]), "textContent"),
              make(global_value("RegExp"), [v("integrity verified"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              requests,
            ])
          })
          |> ignore
          let corrupt : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [
              prop(lookup(prop(h, "downloads"), v(0)), "json"),
            ])
          })
          @host.checked(() => {
            put(
              lookup(prop(corrupt, "observations"), v(0)),
              "payload_json",
              combine(
                prop(
                  lookup(prop(corrupt, "observations"), v(0)),
                  "payload_json",
                ),
                v(" "),
              ),
            )
          })
          |> ignore
          let corrupt_bytes : V = @host.checked(() => {
            call(make(global_value("TextEncoder"), []), "encode", [
              call(global_value("JSON"), "stringify", [corrupt]),
            ])
          })
          @host.checked(() => {
            put(
              call(h, "el", [v("dossier-file")]),
              "files",
              sequence([
                obj([
                  ("size", prop(corrupt_bytes, "length")),
                  (
                    "arrayBuffer",
                    v(() => promise(() => prop(corrupt_bytes, "buffer"))),
                  ),
                ]),
              ]),
            )
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("dossier-file")]), "dispatch", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("dossier-file-status")]), "textContent"),
              make(global_value("RegExp"), [
                v("rejected: Payload digest mismatch"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("dossier-preview")]), "textContent"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              requests,
            ])
          })
          |> ignore
          let loading : V = @host.checked(() => {
            call(h, "select", [v("right"), v("a")])
          })
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("dossier-export")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("dossier-export")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "downloads"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(release, [invoke(response.val, [payload(v("a"), undef())])])
          })
          |> ignore
          wait(() => loading) |> ignore
          let pending_export : V = @host.checked(() => {
            call(call(h, "el", [v("dossier-export")]), "dispatch", [v("click")])
          })
          wait(() => call(prop(h, "dialog"), "close", [])) |> ignore
          wait(() => pending_export) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "downloads"), "length"),
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("dossier-export")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "select", [v("right"), v("b")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("dossier-export")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "refresh", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("dossier-export")]), "disabled"),
              v(true),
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
        "R50 controller preserves exact native response JSON lexemes including signed zero and whitespace",
      ),
      v(() => {
        promise(() => {
          let raw_value : V = @host.checked(() => {
            combine(
              combine(
                v("\r\n "),
                call(
                  call(global_value("JSON"), "stringify", [
                    payload(v("a"), undef()),
                  ]),
                  "replace",
                  [v("\"value\":60"), v("\"value\":-0")],
                ),
              ),
              v("\n"),
            )
          })
          let mut reads : V = v(0)
          let exact : V = v(() => {
            obj([
              ("ok", v(true)),
              ("status", v(200)),
              (
                "text",
                v(() => {
                  promise(() => {
                    ({
                      let prior = reads
                      ({
                        reads = combine(reads, v(1))
                        reads
                      })
                      |> ignore
                      prior
                    })
                    |> ignore
                    return raw_value
                  })
                }),
              ),
              (
                "json",
                v(() => {
                  promise(() => call(global_value("JSON"), "parse", [raw_value]))
                }),
              ),
            ])
          })
          let h : V = @host.checked(() => {
            harness(
              invoke(queue.val, [
                invoke(response.val, [invoke(catalogue.val, [])]),
                invoke(exact, []),
                invoke(exact, []),
              ]),
              undef(),
              undef(),
            )
          })
          wait(() => call(h, "refresh", [])) |> ignore
          wait(() => call(h, "select", [v("left"), v("a")])) |> ignore
          wait(() => call(h, "select", [v("right"), v("a")])) |> ignore
          wait(() => {
            call(call(h, "el", [v("dossier-export")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "downloads"), "length"),
              v(1),
            ])
          })
          |> ignore
          for
            item in entries(
              prop(
                prop(lookup(prop(h, "downloads"), v(0)), "envelope"),
                "observations",
              ),
            ) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(item, "payload_json"), raw_value],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(item, "payload_digest"),
                  combine(v("sha256:"), invoke(hash.val, [raw_value])),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(global_value("Object"), "is", [
                  prop(
                    lookup(
                      prop(
                        prop(
                          prop(
                            prop(
                              call(global_value("JSON"), "parse", [
                                prop(item, "payload_json"),
                              ]),
                              "record",
                            ),
                            "binding",
                          ),
                          "frozen_evidence",
                        ),
                        "metrics",
                      ),
                      v(0),
                    ),
                    "value",
                  ),
                  v(-0.0),
                ]),
              ])
            })
            |> ignore
          }
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              reads,
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(3),
            ])
          })
          |> ignore
          wait(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_10"),
                "verifyTrialComparisonDossier",
              ),
              [prop(lookup(prop(h, "downloads"), v(0)), "json")],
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
        "R50 file reads and WebCrypto verification cannot publish after close or refresh",
      ),
      v(() => {
        promise(() => {
          let a : V = @host.checked(() => {
            merge([
              obj([]),
              invoke(
                prop(prop(api_bindings, "dependency_9"), "inspectRetainedTrial"),
                [payload(v("a"), undef()), v("a")],
              ),
              obj([("observedAt", v(1)), ("host", v("local"))]),
            ])
          })
          let files : V = wait(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_10"),
                "createTrialComparisonDossier",
              ),
              [a, a, v(2)],
            )
          })
          let bytes : V = @host.checked(() => {
            call(make(global_value("TextEncoder"), []), "encode", [
              prop(files, "json"),
            ])
          })
          let markdown : V = @host.checked(() => {
            call(make(global_value("TextEncoder"), []), "encode", [
              prop(files, "markdown"),
            ])
          })
          let h : V = @host.checked(() => {
            harness(
              invoke(queue.val, [
                invoke(response.val, [invoke(catalogue.val, [])]),
              ]),
              undef(),
              undef(),
            )
          })
          let mut release_read : V = undef()
          @host.checked(() => {
            put(
              call(h, "el", [v("dossier-file")]),
              "files",
              sequence([
                obj([
                  ("size", prop(bytes, "length")),
                  (
                    "arrayBuffer",
                    v(() => {
                      make(global_value("Promise"), [
                        v((resolve : V) => {
                          ({
                            release_read = resolve
                            release_read
                          })
                          |> ignore
                          undef()
                        }),
                      ])
                    }),
                  ),
                ]),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              call(h, "el", [v("dossier-file")]),
              "value",
              v("C:\\fakepath\\comparison.json"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              call(h, "el", [v("dossier-markdown-file")]),
              "value",
              v("C:\\fakepath\\comparison.md"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              call(h, "el", [v("dossier-markdown-file")]),
              "files",
              sequence([
                obj([
                  ("size", prop(markdown, "length")),
                  (
                    "arrayBuffer",
                    v(() => promise(() => prop(markdown, "buffer"))),
                  ),
                ]),
              ]),
            )
          })
          |> ignore
          let reading : V = @host.checked(() => {
            call(call(h, "el", [v("dossier-file")]), "dispatch", [v("change")])
          })
          wait(() => call(h, "refresh", [])) |> ignore
          @host.checked(() => invoke(release_read, [prop(bytes, "buffer")]))
          |> ignore
          wait(() => reading) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("dossier-preview")]), "textContent"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "doesNotMatch",
              [
                prop(call(h, "el", [v("dossier-file-status")]), "textContent"),
                make(global_value("RegExp"), [v("integrity verified"), v("")]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("dossier-file")]), "value"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("dossier-markdown-file")]), "value"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(call(h, "el", [v("dossier-file")]), "files"), sequence([])],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(call(h, "el", [v("dossier-markdown-file")]), "files"),
                sequence([]),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              call(h, "el", [v("dossier-file")]),
              "files",
              sequence([
                obj([
                  ("size", prop(bytes, "length")),
                  ("arrayBuffer", v(() => promise(() => prop(bytes, "buffer")))),
                ]),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              call(h, "el", [v("dossier-file")]),
              "value",
              v("C:\\fakepath\\comparison.json"),
            )
          })
          |> ignore
          let original_digest : V = prop(
            prop(prop(global_value("globalThis"), "crypto"), "subtle"),
            "digest",
          )
          let mut release_digest : V = undef()
          let mut notify_digest : V = undef()
          let started : V = @host.checked(() => {
            make(global_value("Promise"), [
              v((resolve : V) => {
                ({
                  notify_digest = resolve
                  notify_digest
                })
                |> ignore
                undef()
              }),
            ])
          })
          let gate : V = @host.checked(() => {
            make(global_value("Promise"), [
              v((resolve : V) => {
                ({
                  release_digest = resolve
                  release_digest
                })
                |> ignore
                undef()
              }),
            ])
          })
          put(
            prop(prop(global_value("globalThis"), "crypto"), "subtle"),
            "digest",
            invoke(v(@host.method_args), [
              v((receiver : V, args : V) => {
                promise(() => {
                  @host.checked(() => invoke(notify_digest, [])) |> ignore
                  wait(() => gate) |> ignore
                  return @host.checked(() => {
                    call(original_digest, "apply", [receiver, args])
                  })
                })
              }),
            ]),
          )
          |> ignore
          let attempted = wrap_async(() => {
            let verifying : V = @host.checked(() => {
              call(call(h, "el", [v("dossier-file")]), "dispatch", [v("change")])
            })
            wait(() => started) |> ignore
            wait(() => call(prop(h, "dialog"), "close", [])) |> ignore
            @host.checked(() => invoke(release_digest, [])) |> ignore
            wait(() => verifying) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("dossier-preview")]), "textContent"),
                  v(""),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "doesNotMatch",
                [
                  prop(call(h, "el", [v("dossier-file-status")]), "textContent"),
                  make(global_value("RegExp"), [v("integrity verified"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(call(h, "el", [v("dossier-file")]), "value"), v("")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "deepEqual",
                [
                  prop(call(h, "el", [v("dossier-file")]), "files"),
                  sequence([]),
                ],
              )
            })
            |> ignore
            fallthrough
          })
          @host.checked(() => {
            put(
              prop(prop(global_value("globalThis"), "crypto"), "subtle"),
              "digest",
              original_digest,
            )
          })
          |> ignore
          @host.checked(() => invoke(release_digest, [])) |> ignore
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => return @host.reject(thrown)
          }
          @host.checked(() => {
            put(
              call(h, "el", [v("dossier-file")]),
              "files",
              sequence([
                obj([
                  ("size", prop(bytes, "length")),
                  ("arrayBuffer", v(() => promise(() => prop(bytes, "buffer")))),
                ]),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              call(h, "el", [v("dossier-file")]),
              "value",
              v("C:\\fakepath\\comparison.json"),
            )
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("dossier-file")]), "dispatch", [v("change")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(call(h, "el", [v("dossier-file-status")]), "textContent"),
              make(global_value("RegExp"), [v("integrity verified"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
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
        "R37 native HTTP serves the production cockpit and drives its actual read-only controller with preserved store bytes",
      ),
      obj([
        (
          "skip",
          v(
            !truthy(
              prop(prop(global_value("process"), "env"), "MOONROBO_NATIVE_HOST"),
            ),
          ),
        ),
      ]),
      v(() => {
        promise(() => {
          let host : V = prop(
            prop(global_value("process"), "env"),
            "MOONROBO_NATIVE_HOST",
          )
          let cli : V = prop(
            prop(global_value("process"), "env"),
            "MOONROBO_NATIVE_TRIAL",
          )
          let dist : V = prop(
            prop(global_value("process"), "env"),
            "MOONROBO_BUILD_DIST",
          )
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              then_value(cli, () => dist),
            ])
          })
          |> ignore
          let journey : V = @host.checked(() => {
            fallback(
              prop(
                prop(global_value("process"), "env"),
                "MOONROBO_TRIAL_JOURNEY_DIR",
              ),
              () => {
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [
                    invoke(prop(prop(api_bindings, "dependency_5"), "tmpdir"), []),
                    v("moonrobo-r37-http"),
                  ],
                )
              },
            )
          })
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
              journey,
              obj([("recursive", v(true))]),
            ])
          })
          |> ignore
          let root : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [journey, v("run-")],
              ),
            ])
          })
          let envelope_text : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              make(global_value("URL"), [
                v("../../fixtures/moonmoon-study.json"),
                prop(prop(api_bindings, "meta"), "url"),
              ]),
              v("utf8"),
            ])
          })
          let dossier : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [
              prop(
                call(global_value("JSON"), "parse", [envelope_text]),
                "dossier_json",
              ),
            ])
          })
          for
            source in entries(
              call(prop(dossier, "sources"), "filter", [
                v((source : V) => {
                  call(prop(source, "artifact_ref"), "startsWith", [
                    v("books/test-rover/"),
                  ])
                }),
              ]),
            ) {
            let relative : V = @host.checked(() => {
              call(prop(source, "artifact_ref"), "slice", [
                prop(v("books/test-rover/"), "length"),
              ])
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "dirname",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_6"), "default"),
                      "join",
                      [root, relative],
                    ),
                  ],
                ),
                obj([("recursive", v(true))]),
              ])
            })
            |> ignore
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [root, relative],
                ),
                prop(source, "text"),
              ])
            })
            |> ignore
          }
          let run : V = v((args : V) => {
            let result_value : V = invoke(
              prop(prop(api_bindings, "dependency_4"), "spawnSync"),
              [cli, args, obj([("encoding", v("utf8"))])],
            )
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(result_value, "status"),
              v(0),
              combine(
                prop(result_value, "stderr"),
                prop(result_value, "stdout"),
              ),
            ])
            |> ignore
            return call(global_value("JSON"), "parse", [
              prop(result_value, "stdout"),
            ])
          })
          for
            element_17747 in entries(
              sequence([
                sequence([v("a"), v("q11-a")]),
                sequence([v("b"), v("q11-b")]),
              ]),
            ) {
            let group_17747 : V = element_17747
            let id : V = opt(group_17747, "0")
            let session : V = opt(group_17747, "1")
            let result_text : V = @host.checked(() => {
              prop(
                call(prop(dossier, "sources"), "find", [
                  v((source : V) => {
                    call(prop(source, "artifact_ref"), "endsWith", [
                      v("/" + string(session) + "/mission-result.json"),
                    ])
                  }),
                ]),
                "text",
              )
            })
            let request_path : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [root, v(string(id) + "-request.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                request_path,
                call(global_value("JSON"), "stringify", [
                  obj([
                    ("trial_id", id),
                    ("session_id", session),
                    ("dossier_text", envelope_text),
                    ("result_text", result_text),
                  ]),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => {
              invoke(run, [sequence([v("import"), root, request_path])])
            })
            |> ignore
          }
          let different : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [dossier])
          })
          @host.checked(() => {
            put(
              prop(different, "site"),
              "revision",
              v("different-site-baseline"),
            )
          })
          |> ignore
          for alternative in entries(prop(different, "alternatives")) {
            let baseline : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [
                prop(alternative, "baseline_json"),
              ])
            })
            @host.checked(() => put(baseline, "site", prop(different, "site")))
            |> ignore
            @host.checked(() => {
              put(
                alternative,
                "baseline_json",
                call(global_value("JSON"), "stringify", [baseline]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                alternative,
                "baseline_digest",
                combine(
                  v("sha256:"),
                  invoke(hash.val, [prop(alternative, "baseline_json")]),
                ),
              )
            })
            |> ignore
          }
          let different_text : V = @host.checked(() => {
            call(global_value("JSON"), "stringify", [different])
          })
          let different_request : V = @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
              root,
              v("c-request.json"),
            ])
          })
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              different_request,
              call(global_value("JSON"), "stringify", [
                obj([
                  ("trial_id", v("c")),
                  ("session_id", v("q11-a")),
                  (
                    "dossier_text",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("contract_id", v("moonmoon.mission-study-envelope.v1")),
                        ("dossier_json", different_text),
                        (
                          "dossier_digest",
                          combine(
                            v("sha256:"),
                            invoke(hash.val, [different_text]),
                          ),
                        ),
                      ]),
                    ]),
                  ),
                  (
                    "result_text",
                    prop(
                      call(prop(dossier, "sources"), "find", [
                        v((source : V) => {
                          call(prop(source, "artifact_ref"), "endsWith", [
                            v("/q11-a/mission-result.json"),
                          ])
                        }),
                      ]),
                      "text",
                    ),
                  ),
                ]),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(run, [sequence([v("import"), root, different_request])])
          })
          |> ignore
          let event_path : V = @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
              root,
              v("event-request.json"),
            ])
          })
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              event_path,
              call(global_value("JSON"), "stringify", [
                obj([
                  ("trial_id", v("a")),
                  ("expected_revision", v(0)),
                  ("event_id", v("lost-ack")),
                  ("kind", v("lost-ack")),
                  ("proof_text", v("")),
                  ("reviewer", v("")),
                  ("note", v("Lost inert acknowledgement")),
                  ("now_ms", v("1")),
                ]),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(run, [sequence([v("event"), root, event_path])])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              event_path,
              call(global_value("JSON"), "stringify", [
                obj([
                  ("trial_id", v("a")),
                  ("expected_revision", v(1)),
                  ("event_id", v("named-review")),
                  ("kind", v("review")),
                  ("proof_text", v("")),
                  ("reviewer", v("Fixture reviewer")),
                  ("note", v("<script>retained hostile text</script>")),
                  ("now_ms", v("2")),
                ]),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(run, [sequence([v("event"), root, event_path])])
          })
          |> ignore
          let initial : V = wait(() => files_snapshot(root))
          let socket : V = @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_7"), "default"),
              "createServer",
              [],
            )
          })
          wait(() => {
            make(global_value("Promise"), [
              v((resolve : V) => {
                call(socket, "listen", [v(0), v("127.0.0.1"), resolve])
              }),
            ])
          })
          |> ignore
          let port : V = @host.checked(() => {
            prop(call(socket, "address", []), "port")
          })
          wait(() => {
            make(global_value("Promise"), [
              v((resolve : V) => call(socket, "close", [resolve])),
            ])
          })
          |> ignore
          let child : V = @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "spawn"), [
              host,
              sequence([
                v("serve"),
                root,
                dist,
                v("127.0.0.1"),
                invoke(global_value("String"), [port]),
              ]),
              obj([("stdio", sequence([v("ignore"), v("pipe"), v("pipe")]))]),
            ])
          })
          let mut output : V = v("")
          @host.checked(() => {
            call(prop(child, "stdout"), "on", [
              v("data"),
              v((data : V) => {
                ({
                  output = combine(output, data)
                  output
                })
                |> ignore
                undef()
              }),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(child, "stderr"), "on", [
              v("data"),
              v((data : V) => {
                ({
                  output = combine(output, data)
                  output
                })
                |> ignore
                undef()
              }),
            ])
          })
          |> ignore
          let origin : V = v("http://127.0.0.1:" + string(port))
          let attempted = wrap_async(() => {
            let mut ready : V = v(false)
            for i = v(0); truthy(v(number(i) < 100.0)); i = v(number(i) + 1.0) {
              let attempted = wrap_async(() => {
                let result_value : V = wait(() => {
                  invoke(global_value("fetch"), [combine(origin, k_api.val)])
                })
                if truthy(prop(result_value, "ok")) {
                  @host.checked(() => {
                    ready = v(true)
                    ready
                  })
                  |> ignore
                }
                fallthrough
              })
              match attempted {
                Ok(value) => if !same(value, fallthrough) { return value }
                Err(thrown) => ignore(thrown)
              }
              if truthy(ready) {
                break
              }
              wait(() => {
                make(global_value("Promise"), [
                  v((resolve : V) => {
                    invoke(global_value("setTimeout"), [resolve, v(50)])
                  }),
                ])
              })
              |> ignore
            }
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                ready, output,
              ])
            })
            |> ignore
            let html : V = {
              let pending_item = call(
                wait(() => invoke(global_value("fetch"), [origin])),
                "text",
                [],
              )
              wait(() => pending_item)
            }
            let entry : V = @host.checked(() => {
              optional_lookup(
                call(html, "match", [
                  make(global_value("RegExp"), [
                    v(
                      "<script(?=[^>]*type=\"module\")[^>]+src=\"([^\"]*\\/cockpit-[^\"]+\\.js)\"",
                    ),
                    v(""),
                  ]),
                ]),
                v(1),
              )
            })
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                entry,
                v("Expected the production cockpit module in the served HTML"),
              ])
            })
            |> ignore
            let asset : V = {
              let pending_item = call(
                wait(() => {
                  invoke(global_value("fetch"), [
                    make(global_value("URL"), [entry, origin]),
                  ])
                }),
                "text",
                [],
              )
              wait(() => pending_item)
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  asset,
                  make(global_value("RegExp"), [
                    v("Retained digital trial catalogue"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  asset,
                  make(global_value("RegExp"), [
                    v("Matching verified baseline"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  asset,
                  make(global_value("RegExp"), [
                    v("moonrobo.trial-comparison-dossier.v1"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let native_bodies : V = @host.checked(() => {
              make(global_value("Map"), [])
            })
            let h : V = harness(
              v((url : V, options : V) => {
                promise(() => {
                  let response : V = wait(() => {
                    invoke(global_value("fetch"), [url, options])
                  })
                  call(native_bodies, "set", [
                    url,
                    wait(() => call(call(response, "clone", []), "text", [])),
                  ])
                  |> ignore
                  return response
                })
              }),
              origin,
              undef(),
            )
            wait(() => call(h, "refresh", [])) |> ignore
            wait(() => call(h, "select", [v("left"), v("a")])) |> ignore
            wait(() => call(h, "select", [v("right"), v("b")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("left-outcome")]), "textContent"),
                  make(global_value("RegExp"), [v("Decision: accepted"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("right-outcome")]), "textContent"),
                  make(global_value("RegExp"), [v("Decision: rejected"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("left-history")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Import acknowledgement: unknown"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("left-history")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Named reviews \\(1\\)"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("comparison-status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Matching verified baseline"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("comparison")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Distance \\(m\\).*A: 60"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let requests_before_export : V = prop(prop(h, "requests"), "length")
            let inspected_a : V = @host.checked(() => {
              prop(call(h, "el", [v("left-raw")]), "textContent")
            })
            let inspected_b : V = @host.checked(() => {
              prop(call(h, "el", [v("right-raw")]), "textContent")
            })
            wait(() => {
              call(call(h, "el", [v("dossier-export")]), "dispatch", [
                v("click"),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(h, "requests"), "length"), requests_before_export],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(h, "downloads"), "length"), v(1)],
              )
            })
            |> ignore
            let portable : V = wait(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "verifyTrialComparisonDossier",
                ),
                [prop(lookup(prop(h, "downloads"), v(0)), "json")],
              )
            })
            for
              element_22076 in entries(
                call(sequence([inspected_a, inspected_b]), "entries", []),
              ) {
              let group_22076 : V = element_22076
              let index : V = opt(group_22076, "0")
              let exact : V = opt(group_22076, "1")
              let item : V = lookup(
                prop(prop(portable, "envelope"), "observations"),
                index,
              )
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "deepEqual",
                  [
                    call(global_value("JSON"), "parse", [
                      prop(item, "payload_json"),
                    ]),
                    call(global_value("JSON"), "parse", [exact]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(item, "payload_json"),
                    call(native_bodies, "get", [
                      combine(
                        combine(combine(origin, k_api.val), v("/")),
                        prop(item, "trial_id"),
                      ),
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
                    prop(item, "payload_digest"),
                    combine(
                      v("sha256:"),
                      invoke(hash.val, [prop(item, "payload_json")]),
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
                    prop(
                      prop(
                        prop(
                          call(global_value("JSON"), "parse", [
                            prop(item, "payload_json"),
                          ]),
                          "record",
                        ),
                        "import_request",
                      ),
                      "dossier_text",
                    ),
                    envelope_text,
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    prop(prop(portable, "envelope"), "manifest"),
                    "readable_markdown_sha256",
                  ),
                  combine(
                    v("sha256:"),
                    invoke(hash.val, [
                      prop(lookup(prop(h, "downloads"), v(0)), "markdown"),
                    ]),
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
                  prop(
                    lookup(
                      prop(prop(portable, "envelope"), "observations"),
                      v(0),
                    ),
                    "trial_id",
                  ),
                  v("a"),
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
                          prop(
                            lookup(
                              prop(prop(portable, "envelope"), "observations"),
                              v(0),
                            ),
                            "payload_json",
                          ),
                        ]),
                        "record",
                      ),
                      "events",
                    ),
                    "length",
                  ),
                  v(2),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [wait(() => files_snapshot(root)), initial],
            )
            |> ignore
            if truthy(
                prop(
                  prop(global_value("process"), "env"),
                  "MOONROBO_TRIAL_PROOF",
                ),
              ) {
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  call(
                    prop(prop(api_bindings, "dependency_6"), "default"),
                    "join",
                    [journey, v("comparison.json")],
                  ),
                  prop(lookup(prop(h, "downloads"), v(0)), "json"),
                ])
              })
              |> ignore
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  call(
                    prop(prop(api_bindings, "dependency_6"), "default"),
                    "join",
                    [journey, v("comparison.md")],
                  ),
                  prop(lookup(prop(h, "downloads"), v(0)), "markdown"),
                ])
              })
              |> ignore
            }
            wait(() => call(h, "select", [v("right"), v("c")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("comparison-status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Different or unverified baseline"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(
                  call(
                    prop(call(h, "el", [v("comparison")]), "textContent"),
                    "split",
                    [v("\n")],
                  ),
                  "every",
                  [
                    v((line : V) => {
                      call(line, "endsWith", [v("Δ B−A: unavailable")])
                    }),
                  ],
                ),
              ])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [wait(() => files_snapshot(root)), initial],
            )
            |> ignore
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [root, v("robot.json")],
                ),
                v("Current artifact intentionally changed by test setup"),
              ])
            })
            |> ignore
            let changed : V = wait(() => files_snapshot(root))
            let old_report : V = prop(
              lookup(prop(h, "downloads"), v(0)),
              "markdown",
            )
            wait(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "verifyTrialComparisonDossier",
                ),
                [prop(lookup(prop(h, "downloads"), v(0)), "json")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(lookup(prop(h, "downloads"), v(0)), "markdown"),
                  old_report,
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [wait(() => files_snapshot(root)), changed],
            )
            |> ignore
            wait(() => call(h, "select", [v("left"), v("a")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("left-binding")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Current binding: blocked"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("left-outcome")]), "textContent"),
                  make(global_value("RegExp"), [v("Decision: accepted"), v("")]),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [wait(() => files_snapshot(root)), changed],
            )
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(prop(h, "requests"), "every", [
                  v((request : V) => {
                    then_value(v(same(prop(request, "method"), v("GET"))), () => {
                      v(!truthy(prop(request, "body")))
                    })
                  }),
                ]),
              ])
            })
            |> ignore
            let retained : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [
                  root,
                  v(
                    ".moonsuite/products/moonrobo/proof-sessions/digital-trials",
                  ),
                ],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [retained, v("b/head.json")],
                ),
                v("corrupt head retained by fixture"),
              ])
            })
            |> ignore
            let corrupt : V = wait(() => files_snapshot(root))
            wait(() => call(h, "select", [v("right"), v("b")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("right-status")]), "textContent"),
                  make(global_value("RegExp"), [v("Unavailable"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("right-raw")]), "textContent"),
                  v("Unavailable"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("comparison")]), "textContent"),
                  v("Unavailable"),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [wait(() => files_snapshot(root)), corrupt],
            )
            |> ignore
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [retained, v("d-missing")],
                ),
              ])
            })
            |> ignore
            for i = v(0); truthy(v(number(i) < 35.0)); i = v(number(i) + 1.0) {
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
                  call(
                    prop(prop(api_bindings, "dependency_6"), "default"),
                    "join",
                    [retained, v("z-missing-" + string(i))],
                  ),
                ])
              })
              |> ignore
            }
            let overflow : V = wait(() => files_snapshot(root))
            wait(() => call(h, "refresh", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("Truncated"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("32 shown"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("issues")]), "textContent"),
                  make(global_value("RegExp"), [v("invalid-evidence"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("issues")]), "textContent"),
                  make(global_value("RegExp"), [v("missing-evidence"), v("")]),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [wait(() => files_snapshot(root)), overflow],
            )
            |> ignore
            let proof : V = @host.checked(() => {
              obj([
                ("native_http", v(true)),
                ("production_asset", entry),
                ("production_asset_sha256", invoke(hash.val, [asset])),
                (
                  "source_controller",
                  v(
                    "mountDigitalTrials → mountRetainedTrials → createTrialComparisonDossier",
                  ),
                ),
                ("requests", prop(h, "requests")),
                ("fixture_root", root),
                ("store_bytes_preserved", v(true)),
                ("changed_current_artifact_preserved", v(true)),
                ("frozen_outcome_history_separate", v(true)),
                ("different_verified_baseline_no_deltas", v(true)),
                ("failed_second_side_cleared", v(true)),
                ("native_count_limit_and_invalid_missing", v(true)),
                ("portable_exact_native_payloads", v(true)),
                ("portable_original_dossier_result_and_all_events", v(true)),
                ("independent_node_sha256_payload_and_markdown", v(true)),
                ("export_extra_requests", v(0)),
                ("portable_reopen_no_current_reads", v(true)),
                ("browser_pixels", v(false)),
                ("os_save_dialog", v(false)),
              ])
            })
            if truthy(
                prop(
                  prop(global_value("process"), "env"),
                  "MOONROBO_TRIAL_PROOF",
                ),
              ) {
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONROBO_TRIAL_PROOF",
                  ),
                  combine(
                    call(global_value("JSON"), "stringify", [
                      proof,
                      absent,
                      v(2),
                    ]),
                    v("\n"),
                  ),
                ])
              })
              |> ignore
            }
            fallthrough
          })
          @host.checked(() => call(child, "kill", [v("SIGTERM")])) |> ignore
          wait(() => {
            make(global_value("Promise"), [
              v((resolve : V) => {
                if truthy(v(!same(prop(child, "exitCode"), absent))) {
                  invoke(resolve, []) |> ignore
                } else {
                  call(child, "once", [v("exit"), resolve]) |> ignore
                }
                undef()
              }),
            ])
          })
          |> ignore
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => return @host.reject(thrown)
          }
          undef()
        })
      }),
    ])
    |> ignore
    k_api.val = v("/api/moonrobo/digital-trials")
    editor.val = v((h : V, id : V) => {
      call(prop(h, "root"), "querySelector", [v("#dt-" + string(id))])
    })
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "R449 inspected rejected trial continues with a fresh GET; named review uses the fresh revision",
      ),
      v(() => {
        promise(() => {
          let fresh : V = @host.checked(() => payload(v("a"), v("rejected")))
          @host.checked(() => put(prop(fresh, "record"), "revision", v(7)))
          |> ignore
          @host.checked(() => {
            put(
              prop(prop(fresh, "record"), "import_request"),
              "session_id",
              v("session-a"),
            )
          })
          |> ignore
          let reviewed : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [fresh])
          })
          @host.checked(() => put(prop(reviewed, "record"), "revision", v(8)))
          |> ignore
          let h : V = @host.checked(() => {
            harness(
              invoke(queue.val, [
                invoke(response.val, [invoke(catalogue.val, [])]),
                invoke(response.val, [payload(v("a"), v("rejected"))]),
                invoke(response.val, [fresh]),
                invoke(response.val, [reviewed]),
              ]),
              undef(),
              undef(),
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(call(h, "el", [v("left-continue")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          wait(() => call(h, "refresh", [])) |> ignore
          wait(() => call(h, "select", [v("left"), v("a")])) |> ignore
          wait(() => {
            call(call(h, "el", [v("left-continue")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(editor.val, [h, v("trial-id")]), "value"),
              v("a"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(editor.val, [h, v("session-id")]), "value"),
              v("session-a"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(editor.val, [h, v("revision")]), "textContent"),
              make(global_value("RegExp"), [v("7"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(3),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(prop(h, "requests"), "every", [
                v((r : V) => v(same(prop(r, "method"), v("GET")))),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(lookup(prop(h, "requests"), v(2)), "url"),
              v("/api/moonrobo/digital-trials/a"),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(invoke(editor.val, [h, v("event-id")]), "value", v("review-a"))
          })
          |> ignore
          @host.checked(() => {
            put(invoke(editor.val, [h, v("reviewer")]), "value", v("Operator"))
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(editor.val, [h, v("note")]),
              "value",
              v("Reviewed digital rejection only"),
            )
          })
          |> ignore
          wait(() => {
            call(invoke(editor.val, [h, v("review")]), "dispatch", [v("click")])
          })
          |> ignore
          let event : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [
              prop(lookup(prop(h, "requests"), v(3)), "body"),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(event, "trial_id"),
              v("a"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(event, "expected_revision"),
              v(7),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(event, "kind"),
              v("review"),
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
        "R449 cancel keeps the unrelated editor draft; confirmed switch clears old files and notes only after a successful read",
      ),
      v(() => {
        promise(() => {
          let mut allow : V = v(false)
          let mut confirmations : V = v(0)
          let h : V = @host.checked(() => {
            harness(
              invoke(queue.val, [
                invoke(response.val, [invoke(catalogue.val, [])]),
                invoke(response.val, [payload(v("a"), undef())]),
                invoke(response.val, [payload(v("a"), undef())]),
              ]),
              v(""),
              obj([
                (
                  "confirmReplace",
                  v(() => {
                    ({
                      let prior = confirmations
                      ({
                        confirmations = combine(confirmations, v(1))
                        confirmations
                      })
                      |> ignore
                      prior
                    })
                    |> ignore
                    return allow
                  }),
                ),
              ]),
            )
          })
          @host.checked(() => {
            put(invoke(editor.val, [h, v("trial-id")]), "value", v("old"))
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(editor.val, [h, v("note")]),
              "value",
              v("Keep this draft"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(editor.val, [h, v("reviewer")]),
              "value",
              v("Old reviewer"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(editor.val, [h, v("proof-file")]),
              "files",
              sequence([
                obj([
                  ("name", v("old.json")),
                  (
                    "arrayBuffer",
                    v(() => {
                      promise(() => {
                        prop(
                          call(
                            make(global_value("TextEncoder"), []),
                            "encode",
                            [v("old proof")],
                          ),
                          "buffer",
                        )
                      })
                    }),
                  ),
                ]),
              ]),
            )
          })
          |> ignore
          wait(() => {
            call(invoke(editor.val, [h, v("proof-file")]), "dispatch", [
              v("change"),
            ])
          })
          |> ignore
          wait(() => call(h, "refresh", [])) |> ignore
          wait(() => call(h, "select", [v("left"), v("a")])) |> ignore
          wait(() => {
            call(call(h, "el", [v("left-continue")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              confirmations,
              v(1),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(editor.val, [h, v("trial-id")]), "value"),
              v("old"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(editor.val, [h, v("note")]), "value"),
              v("Keep this draft"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(
                invoke(editor.val, [h, v("proof-file-status")]),
                "textContent",
              ),
              make(global_value("RegExp"), [v("loaded"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            allow = v(true)
            allow
          })
          |> ignore
          wait(() => {
            call(call(h, "el", [v("left-continue")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              confirmations,
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(editor.val, [h, v("trial-id")]), "value"),
              v("a"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(editor.val, [h, v("note")]), "value"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(editor.val, [h, v("reviewer")]), "value"),
              v(""),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(invoke(editor.val, [h, v("proof-file")]), "files"),
                "length",
              ),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                invoke(editor.val, [h, v("proof-file-status")]),
                "textContent",
              ),
              v("No file chosen"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(prop(h, "requests"), "every", [
                v((r : V) => v(same(prop(r, "method"), v("GET")))),
              ]),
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
        "R449 same-trial handoff keeps its draft and unknown acknowledgement requires explicit proof",
      ),
      v(() => {
        promise(() => {
          let fresh : V = @host.checked(() => payload(v("a"), undef()))
          @host.checked(() => put(fresh, "acknowledgement_state", v("unknown")))
          |> ignore
          @host.checked(() => put(prop(fresh, "record"), "revision", v(4)))
          |> ignore
          let h : V = @host.checked(() => {
            harness(
              invoke(queue.val, [
                invoke(response.val, [invoke(catalogue.val, [])]),
                invoke(response.val, [payload(v("a"), undef())]),
                invoke(response.val, [fresh]),
              ]),
              v(""),
              obj([
                (
                  "confirmReplace",
                  v(() => {
                    return throw_value(
                      make(global_value("Error"), [
                        v("Same trial must not discard its draft"),
                      ]),
                    )
                  }),
                ),
              ]),
            )
          })
          @host.checked(() => {
            put(invoke(editor.val, [h, v("trial-id")]), "value", v("a"))
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(editor.val, [h, v("note")]),
              "value",
              v("My pending note"),
            )
          })
          |> ignore
          wait(() => call(h, "refresh", [])) |> ignore
          wait(() => call(h, "select", [v("right"), v("a")])) |> ignore
          wait(() => {
            call(call(h, "el", [v("right-continue")]), "dispatch", [v("click")])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(editor.val, [h, v("note")]), "value"),
              v("My pending note"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(invoke(editor.val, [h, v("status")]), "textContent"),
              make(global_value("RegExp"), [
                v("unknown import acknowledgement"),
                v(""),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(editor.val, [h, v("reconcile")]), "disabled"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(editor.val, [h, v("lost-ack")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(prop(h, "requests"), "every", [
                v((r : V) => v(same(prop(r, "method"), v("GET")))),
              ]),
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
        "R449 failed or wrong-identity handoff keeps drafts and disables stale event actions",
      ),
      v(() => {
        promise(() => {
          for
            result_value in entries(
              sequence([
                invoke(response.val, [obj([]), v(503)]),
                invoke(response.val, [payload(v("wrong"), undef())]),
              ]),
            ) {
            let h : V = @host.checked(() => {
              harness(
                invoke(queue.val, [
                  invoke(response.val, [payload(v("old"), undef())]),
                  invoke(response.val, [invoke(catalogue.val, [])]),
                  invoke(response.val, [payload(v("a"), undef())]),
                  result_value,
                ]),
                v(""),
                obj([("confirmReplace", v(() => v(true)))]),
              )
            })
            @host.checked(() => {
              put(invoke(editor.val, [h, v("trial-id")]), "value", v("old"))
            })
            |> ignore
            @host.checked(() => {
              put(invoke(editor.val, [h, v("note")]), "value", v("Preserve"))
            })
            |> ignore
            wait(() => {
              call(invoke(editor.val, [h, v("reopen")]), "dispatch", [
                v("click"),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(invoke(editor.val, [h, v("review")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            wait(() => call(h, "refresh", [])) |> ignore
            wait(() => call(h, "select", [v("left"), v("a")])) |> ignore
            wait(() => {
              call(call(h, "el", [v("left-continue")]), "dispatch", [v("click")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(invoke(editor.val, [h, v("trial-id")]), "value"),
                  v("old"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(invoke(editor.val, [h, v("note")]), "value"),
                  v("Preserve"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(invoke(editor.val, [h, v("review")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(invoke(editor.val, [h, v("export")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(invoke(editor.val, [h, v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("503|different trial"), v("")]),
                ],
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
        "R449 closing or changing selected evidence during handoff cannot replace the editor",
      ),
      v(() => {
        promise(() => {
          for
            cancel in entries(
              sequence([v("close"), v("cancel"), v("selection"), v("refresh")]),
            ) {
            let mut release : V = undef()
            let h : V = @host.checked(() => {
              harness(
                invoke(queue.val, [
                  invoke(response.val, [invoke(catalogue.val, [])]),
                  invoke(response.val, [payload(v("a"), undef())]),
                  v(() => {
                    make(global_value("Promise"), [
                      v((resolve : V) => {
                        ({
                          release = resolve
                          release
                        })
                        |> ignore
                        undef()
                      }),
                    ])
                  }),
                  invoke(response.val, [invoke(catalogue.val, [])]),
                ]),
                undef(),
                undef(),
              )
            })
            wait(() => call(h, "refresh", [])) |> ignore
            wait(() => call(h, "select", [v("left"), v("a")])) |> ignore
            let pending : V = @host.checked(() => {
              call(call(h, "el", [v("left-continue")]), "dispatch", [v("click")])
            })
            wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
            wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [v(type_name(release)), v("function")],
              )
            })
            |> ignore
            if truthy(v(same(cancel, v("selection")))) {
              wait(() => call(h, "select", [v("left"), v("")])) |> ignore
            } else if truthy(v(same(cancel, v("refresh")))) {
              wait(() => call(h, "refresh", [])) |> ignore
            } else {
              wait(() => call(prop(h, "dialog"), "dispatch", [cancel]))
              |> ignore
            }
            @host.checked(() => {
              invoke(release, [invoke(response.val, [payload(v("a"), undef())])])
            })
            |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(invoke(editor.val, [h, v("trial-id")]), "value"), v("")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(invoke(editor.val, [h, v("review")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(invoke(editor.val, [h, v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("cancelled"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(prop(h, "requests"), "every", [
                  v((r : V) => v(same(prop(r, "method"), v("GET")))),
                ]),
              ])
            })
            |> ignore
          }
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("R449 repeated continue while reading performs only one fresh request"),
      v(() => {
        promise(() => {
          let mut release : V = undef()
          let h : V = @host.checked(() => {
            harness(
              invoke(queue.val, [
                invoke(response.val, [invoke(catalogue.val, [])]),
                invoke(response.val, [payload(v("a"), undef())]),
                v(() => {
                  make(global_value("Promise"), [
                    v((resolve : V) => {
                      ({
                        release = resolve
                        release
                      })
                      |> ignore
                      undef()
                    }),
                  ])
                }),
              ]),
              undef(),
              undef(),
            )
          })
          wait(() => call(h, "refresh", [])) |> ignore
          wait(() => call(h, "select", [v("left"), v("a")])) |> ignore
          let first : V = @host.checked(() => {
            call(call(h, "el", [v("left-continue")]), "dispatch", [v("click")])
          })
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          wait(() => call(global_value("Promise"), "resolve", [])) |> ignore
          let second : V = @host.checked(() => {
            call(call(h, "el", [v("left-continue")]), "dispatch", [v("click")])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(3),
            ])
          })
          |> ignore
          @host.checked(() => {
            invoke(release, [invoke(response.val, [payload(v("a"), undef())])])
          })
          |> ignore
          wait(() => {
            call(global_value("Promise"), "all", [sequence([first, second])])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(h, "requests"), "length"),
              v(3),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(invoke(editor.val, [h, v("trial-id")]), "value"),
              v("a"),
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
