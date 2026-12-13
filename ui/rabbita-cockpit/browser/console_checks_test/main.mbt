///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  make,
  put,
  lookup,
  truthy,
  same,
  obj,
  merge,
  sequence,
  entries,
  default_value,
  wait,
  promise,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let check : Ref[V] = Ref(undef())

///|
fn handset(id : V, board : V, firmware : V, time : V) -> V {
  let row : V = invoke(check.val, [id, v("R2")])
  call(global_value("Object"), "assign", [
    prop(prop(row, "receipt"), "inventory"),
    obj([("board_id", board), ("firmware", firmware), ("host", v("bench"))]),
  ])
  |> ignore
  put(
    prop(row, "receipt"),
    "started_ms",
    invoke(global_value("String"), [time]),
  )
  |> ignore
  return row
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    check.val = v((id : V, revision : V, arg_2 : V) => {
      let terminal : V = default_value(arg_2, () => v("closed"))
      obj([
        ("id", id),
        (
          "receipt",
          obj([
            (
              "inventory",
              obj([
                ("revision", revision),
                ("enumeration", v("present")),
                ("board_id", id),
              ]),
            ),
            ("evidence", obj([("handshake_verified", v(true))])),
            ("samples", v(1)),
            ("terminal", terminal),
            ("last_sample", obj([("event", v("sample"))])),
          ]),
        ),
      ])
    })
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "T1B2 never implies a panel and a previous observation cannot clear a new build",
      ),
      v(() => {
        let records : V = sequence([
          invoke(check.val, [v("new"), v("R01")]),
          invoke(check.val, [v("old"), v("R2")]),
          invoke(check.val, [v("first"), v("R1")]),
        ])
        let observations : V = sequence([
          obj([
            ("check_id", v("old")),
            ("sent", v("Ready")),
            ("observed", v("Blank")),
          ]),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
              [records, observations, v(0)],
            ),
            "panel",
          ),
          v("Input only"),
        ])
        |> ignore
        let prior : V = invoke(
          prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
          [records, observations, v(1)],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prior, "panel"),
          v("TFT"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          prop(prior, "display"),
          make(global_value("RegExp"), [v("differs"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(prior, "changed"),
          sequence([]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
              [records, observations, v(2)],
            ),
            "panel",
          ),
          v("OLED"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
              [records, observations, v(2)],
            ),
            "display",
          ),
          make(global_value("RegExp"), [v("unverified"), v("")]),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("compare only a named board against its own newest inventory"),
      v(() => {
        let first : V = handset(
          v("a1"),
          v("000000000000000a"),
          v("v1"),
          v(1000),
        )
        let other : V = handset(
          v("b2"),
          v("000000000000000b"),
          v("v2"),
          v(2000),
        )
        let latest : V = handset(
          v("a2"),
          v("000000000000000a"),
          v("v2"),
          v(3000),
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
              [sequence([other, first]), sequence([]), v(1)],
            ),
            "changed",
          ),
          sequence([]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
              [sequence([latest, other, first]), sequence([]), v(2)],
            ),
            "changed",
          ),
          sequence([v("firmware")]),
        ])
        |> ignore
        put(prop(latest, "receipt"), "terminal", v("wrong-device")) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
              [sequence([latest, other, first]), sequence([]), v(2)],
            ),
            "changed",
          ),
          sequence([]),
        ])
        |> ignore
        put(
          prop(prop(latest, "receipt"), "inventory"),
          "board_id",
          put(prop(prop(first, "receipt"), "inventory"), "board_id", v("")),
        )
        |> ignore
        put(prop(latest, "receipt"), "terminal", v("closed")) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
              [sequence([latest, first]), sequence([]), v(1)],
            ),
            "changed",
          ),
          sequence([]),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "a missing handshake, wrong USB identity or unverified panel cannot establish a match",
      ),
      v(() => {
        let row : V = handset(v("a1"), v("000000000000000a"), v("v1"), v(1000))
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
              [sequence([row]), sequence([]), v(0)],
            ),
            "matched",
          ),
          v(true),
        ])
        |> ignore
        put(
          prop(prop(row, "receipt"), "evidence"),
          "usb",
          obj([("status", v("mismatch"))]),
        )
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
              [sequence([row]), sequence([]), v(0)],
            ),
            "matched",
          ),
          v(false),
        ])
        |> ignore
        call(global_value("Reflect"), "deleteProperty", [
          prop(row, "receipt"),
          v("evidence"),
        ])
        |> ignore
        let selected : V = invoke(
          prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
          [
            sequence([row]),
            sequence([
              obj([
                ("check_id", v("a1")),
                ("sent", v("Unverified")),
                ("observed", v("Unverified")),
              ]),
            ]),
            v(0),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(selected, "matched"),
          v(false),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          prop(selected, "display"),
          make(global_value("RegExp"), [v("unverified"), v("")]),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "saved checks reopen input coverage and the selected panel poll using only GET",
      ),
      v(() => {
        promise(() => {
          let dom : V = @host.checked(() => {
            make(prop(prop(api_bindings, "dependency_2"), "JSDOM"), [
              v("<div id=\"checks\"></div>"),
            ])
          })
          let attempted = wrap_async(() => {
            let slot : V = @host.checked(() => {
              call(prop(prop(dom, "window"), "document"), "querySelector", [
                v("#checks"),
              ])
            })
            let first : V = @host.checked(() => {
              handset(v("a1"), v("000000000000000a"), v("v1"), v(1000))
            })
            let other : V = @host.checked(() => {
              handset(v("b2"), v("000000000000000b"), v("v2"), v(2000))
            })
            @host.checked(() => {
              call(global_value("Object"), "assign", [
                prop(prop(first, "receipt"), "evidence"),
                obj([
                  (
                    "usb",
                    obj([
                      ("status", v("matched")),
                      ("identity", v("2e8a:000a")),
                      ("product", v("T1 R2")),
                    ]),
                  ),
                  ("hello", v("T1B2 HELLO 000000000000000a")),
                  (
                    "axes",
                    sequence([
                      obj([("name", v("x")), ("neutral", v(true))]),
                      obj([
                        ("name", v("y")),
                        ("neutral", v(true)),
                        ("positive", v(true)),
                        ("negative", v(true)),
                        ("returned", v(true)),
                      ]),
                    ]),
                  ),
                  (
                    "buttons",
                    sequence([
                      obj([
                        ("name", v("L1")),
                        ("pressed", v(true)),
                        ("released", v(true)),
                      ]),
                    ]),
                  ),
                ]),
              ])
            })
            |> ignore
            let calls : V = sequence([])
            let fetch_impl : V = v((url : V, options : V) => {
              promise(() => {
                @host.checked(() => {
                  call(calls, "push", [sequence([url, prop(options, "method")])])
                })
                |> ignore
                return obj([
                  ("ok", v(true)),
                  (
                    "json",
                    v(() => {
                      promise(() => {
                        obj([
                          ("checks", sequence([first, other])),
                          (
                            "observations",
                            sequence([
                              obj([
                                ("check_id", v("a1")),
                                ("sequence", v(11)),
                                ("sent_at_ms", v(82)),
                                ("at_ms", v(90)),
                                ("sent", v("Ready")),
                                ("observed", v("Blank")),
                              ]),
                            ]),
                          ),
                        ])
                      })
                    }),
                  ),
                ])
              })
            })
            @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_3"), "mountConsoleChecks"),
                [
                  obj([
                    ("app", slot),
                    ("slot", slot),
                    ("hostUrl", v("")),
                    ("frames", sequence([])),
                    ("fetchImpl", fetch_impl),
                  ]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                call(slot, "querySelector", [v("[data-refresh]")]),
                "onclick",
                [],
              )
            })
            |> ignore
            let select_value : V = @host.checked(() => {
              call(slot, "querySelector", [v("[data-record]")])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(
                    lookup(prop(select_value, "options"), v(0)),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [v("000000000000000b"), v("")]),
                ],
              )
            })
            |> ignore
            let area : V = @host.checked(() => {
              call(slot, "querySelector", [v("[data-evidence]")])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "doesNotMatch",
                [
                  prop(area, "textContent"),
                  make(global_value("RegExp"), [v("Blank"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(select_value, "value", v("1"))) |> ignore
            @host.checked(() => call(select_value, "onchange", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(area, "textContent"),
                  make(global_value("RegExp"), [
                    v("T1B2 HELLO 000000000000000a"),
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
                  prop(area, "textContent"),
                  make(global_value("RegExp"), [v("2e8a:000a"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(area, "textContent"),
                  make(global_value("RegExp"), [
                    v("Control coverage 2 \\/ 3"),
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
                  prop(area, "textContent"),
                  make(global_value("RegExp"), [v("Still to check x"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(area, "textContent"),
                  make(global_value("RegExp"), [
                    v("#11 · \\+82 ms · Ready \\/ Blank"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "doesNotMatch",
                [
                  prop(area, "textContent"),
                  make(global_value("RegExp"), [
                    v("Configuration changed"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "deepEqual",
                [
                  calls,
                  sequence([
                    sequence([v("/api/moonrobo/console-checks"), v("GET")]),
                  ]),
                ],
              )
            })
            |> ignore
            fallthrough
          })
          @host.checked(() => call(prop(dom, "window"), "close", [])) |> ignore
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => return @host.reject(thrown)
          }
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "terminal faults, unknown assemblies and zero samples cannot pass input",
      ),
      v(() => {
        for
          reason in entries(
            sequence([
              v("DeviceMismatch"),
              v("absent"),
              v("bootloader"),
              v("wrong-device"),
              v("ResponseTimeout"),
              v("LinkLost"),
            ]),
          ) {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
                [
                  sequence([invoke(check.val, [v("id"), v("R2"), reason])]),
                  sequence([]),
                  v(0),
                ],
              ),
              "matched",
            ),
            v(false),
          ])
          |> ignore
        }
        let empty : V = invoke(check.val, [v("id"), v("R2")])
        put(prop(empty, "receipt"), "samples", v(0)) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
              [sequence([empty]), sequence([]), v(0)],
            ),
            "matched",
          ),
          v(false),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "consoleEvidence"),
              [
                sequence([invoke(check.val, [v("id"), v("unknown")])]),
                sequence([]),
                v(0),
              ],
            ),
            "matched",
          ),
          v(false),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "expected timeout cannot hide a changed endpoint or repeated nonce accepted after timeout",
      ),
      v(() => {
        let frames : V = sequence([obj([("nonce", v("0123456789abcde0"))])])
        let run : V = v((x_um : V, repeated : V) => {
          invoke(prop(prop(api_bindings, "dependency_3"), "replayCheck"), [
            v((value : V) => {
              if truthy(
                  v(
                    same(
                      prop(
                        call(global_value("JSON"), "parse", [value]),
                        "length",
                      ),
                      v(1),
                    ),
                  ),
                ) {
                call(global_value("JSON"), "stringify", [
                  sequence([
                    obj([("planar", obj([("dx_um", v(600))]))]),
                    obj([
                      (
                        "planar",
                        obj([
                          ("dx_um", v(320)),
                          ("y_um", v(0)),
                          ("x_um", x_um),
                          ("status", v("TimedOut")),
                        ]),
                      ),
                    ]),
                  ]),
                ])
              } else {
                repeated
              }
            }),
            frames,
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(invoke(run, [v(920), v("RejectedSequence")]), "passed"),
          v(true),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(invoke(run, [v(919), v("RejectedSequence")]), "passed"),
          v(false),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(invoke(run, [v(920), v("[]")]), "passed"),
          v(false),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(frames, "length"),
          v(1),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    obj([])
  })
}
