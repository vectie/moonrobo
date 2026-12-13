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
  wait,
  promise,
  scalar,
  wrap_exception,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
fn replay_check(decode : V, frames : V) -> V {
  let simulation : V = call(global_value("JSON"), "parse", [
    invoke(decode, [call(global_value("JSON"), "stringify", [frames])]),
  ])
  let steps : V = prop(
    call(simulation, "filter", [
      v((arg_0 : V) => {
        let group_360 : V = arg_0
        let p : V = prop(group_360, "planar")
        fallback(prop(p, "dx_um"), () => prop(p, "dy_um"))
      }),
    ]),
    "length",
  )
  let end : V = opt(call(simulation, "at", [v(-1.0)]), "planar")
  let nonce : V = prop(lookup(frames, v(0)), "nonce")
  let repeated : V = obj([
    ("at_ms", v(220)),
    ("nonce", nonce),
    (
      "reply",
      v("T1B2 R " + string(nonce) + " 6 0 0 0 0 2048 2048 2048 2048 0 3"),
    ),
  ])
  let rejection : V = invoke(decode, [
    call(global_value("JSON"), "stringify", [
      sequence(
        spread([
          v(call(global_value("Array"), "from", [frames])),
          sequence([repeated]),
        ]).cast(),
      ),
    ]),
  ])
  let expected : V = obj([
    ("steps", v(2)),
    ("x_um", v(920)),
    ("y_um", v(0)),
    ("status", v("TimedOut")),
    ("repeated", v("RejectedSequence")),
  ])
  let result_value : V = obj([
    ("steps", steps),
    ("x_um", opt(end, "x_um")),
    ("y_um", opt(end, "y_um")),
    ("status", opt(end, "status")),
    ("repeated", rejection),
  ])
  return obj([
    ("source", v("offline-replay")),
    ("fixture", v("T1B2")),
    ("frames", frames),
    ("repeated", repeated),
    ("expected", expected),
    ("result", result_value),
    ("simulation", simulation),
    (
      "passed",
      call(call(global_value("Object"), "keys", [expected]), "every", [
        v((key : V) => v(same(lookup(expected, key), lookup(result_value, key)))),
      ]),
    ),
  ])
}

///|
fn changed_inventory(checks : V, current : V) -> V {
  if truthy(
      v(
        !truthy(
          call(
            make(global_value("RegExp"), [v("^[a-f0-9]{16}$"), v("")]),
            "test",
            [prop(current, "board_id")],
          ),
        ),
      ),
    ) {
    return sequence([])
  }
  let other : V = call(checks, "find", [
    v((arg_0 : V) => {
      let group_1244 : V = arg_0
      let receipt : V = prop(group_1244, "receipt")
      then_value(
        then_value(
          then_value(
            then_value(
              v(
                same(
                  prop(prop(receipt, "inventory"), "board_id"),
                  prop(current, "board_id"),
                ),
              ),
              () => {
                v(
                  same(
                    prop(prop(receipt, "inventory"), "enumeration"),
                    v("present"),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  prop(prop(receipt, "inventory"), "revision"),
                  v("unknown"),
                ),
              )
            },
          ),
          () => {
            v(
              !truthy(
                call(
                  sequence([v("absent"), v("wrong-device"), v("DeviceMismatch")]),
                  "includes",
                  [prop(receipt, "terminal")],
                ),
              ),
            )
          },
        ),
        () => {
          v(
            !same(
              opt(prop(receipt, "evidence"), "handshake_verified"),
              v(false),
            ),
          )
        },
      )
    }),
  ])
  if truthy(v(!truthy(other))) {
    return sequence([])
  }
  return call(
    sequence([
      v("host"),
      v("revision"),
      v("firmware"),
      v("moonlink_build"),
      v("usb_identity"),
    ]),
    "filter",
    [
      v((key : V) => {
        v(
          !same(
            lookup(current, key),
            lookup(prop(prop(other, "receipt"), "inventory"), key),
          ),
        )
      }),
    ],
  )
}

///|
let usb_labels : Ref[V] = Ref(undef())

///|
fn console_evidence(checks : V, observations : V, index : V) -> V {
  let group_1955 : V = lookup(checks, index)
  let id : V = prop(group_1955, "id")
  let receipt : V = prop(group_1955, "receipt")
  let group_1995 : V = receipt
  let inventory : V = prop(group_1995, "inventory")
  let samples : V = prop(group_1995, "samples")
  let terminal : V = prop(group_1995, "terminal")
  let evidence : V = prop(group_1995, "evidence")
  let changed : V = changed_inventory(checks, inventory)
  let panel : V = fallback(
    lookup(
      obj([("R1", v("OLED")), ("R2", v("TFT")), ("R01", v("Input only"))]),
      prop(inventory, "revision"),
    ),
    () => v("Unknown revision"),
  )
  let observed : V = call(observations, "filter", [
    v((entry : V) => v(same(prop(entry, "check_id"), id))),
  ])
  let matched : V = then_value(
    then_value(
      then_value(
        then_value(
          then_value(
            then_value(v(same(prop(inventory, "enumeration"), v("present"))), () => {
              call(sequence([v("R1"), v("R2"), v("R01")]), "includes", [
                prop(inventory, "revision"),
              ])
            }),
            () => v(same(terminal, v("closed"))),
          ),
          () => v(number(samples) > 0.0),
        ),
        () => v(same(opt(prop(receipt, "last_sample"), "event"), v("sample"))),
      ),
      () => v(same(opt(evidence, "handshake_verified"), v(true))),
    ),
    () => {
      v(
        !truthy(
          call(sequence([v("mismatch"), v("absent")]), "includes", [
            opt(prop(evidence, "usb"), "status"),
          ]),
        ),
      )
    },
  )
  let display : V = if truthy(v(same(prop(inventory, "revision"), v("R01")))) {
    v("No Feather panel. Check video separately.")
  } else if truthy(v(same(prop(inventory, "revision"), v("unknown")))) {
    v("Identify the assembly before checking its display.")
  } else if truthy(
      call(observed, "some", [
        v((entry : V) => {
          then_value(v(!same(prop(entry, "observed"), v("Unverified"))), () => {
            v(!same(prop(entry, "sent"), prop(entry, "observed")))
          })
        }),
      ]),
    ) {
    v("Panel differs from sent status.")
  } else if truthy(
      fallback(v(!truthy(prop(observed, "length"))), () => {
        call(observed, "some", [
          v((entry : V) => {
            v(
              !truthy(
                call(sequence([v("Ready"), v("Enabled")]), "includes", [
                  prop(entry, "observed"),
                ]),
              ),
            )
          }),
        ])
      }),
    ) {
    v("Panel unverified. Record a timed observation.")
  } else {
    v("Observed status matches the selected polls.")
  }
  return obj([
    ("id", id),
    ("receipt", receipt),
    ("inventory", inventory),
    ("panel", panel),
    ("observed", observed),
    ("matched", matched),
    ("changed", changed),
    ("display", display),
  ])
}

///|
fn show_coverage(doc : V, area : V, evidence : V, row : V) -> V {
  if truthy(v(!truthy(opt(opt(evidence, "axes"), "length")))) {
    return undef()
  }
  let group_3270 : V = evidence
  let axes : V = prop(group_3270, "axes")
  let buttons : V = prop(group_3270, "buttons")
  let details : V = call(doc, "createElement", [v("details")])
  let summary : V = call(doc, "createElement", [v("summary")])
  put(summary, "textContent", v("Control coverage")) |> ignore
  let count : V = call(doc, "createElement", [v("code")])
  let remaining : V = sequence(
    spread([
      v(
        call(global_value("Array"), "from", [
          call(axes, "filter", [
            v((a : V) => {
              fallback(
                fallback(
                  fallback(v(!truthy(prop(a, "neutral"))), () => {
                    v(!truthy(prop(a, "negative")))
                  }),
                  () => v(!truthy(prop(a, "positive"))),
                ),
                () => v(!truthy(prop(a, "returned"))),
              )
            }),
          ]),
        ]),
      ),
      v(
        call(global_value("Array"), "from", [
          call(buttons, "filter", [
            v((b : V) => {
              fallback(v(!truthy(prop(b, "pressed"))), () => {
                v(!truthy(prop(b, "released")))
              })
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let total : V = combine(prop(axes, "length"), prop(buttons, "length"))
  put(
    count,
    "textContent",
    combine(
      combine(v(number(total) - scalar(remaining, "length")), v(" / ")),
      total,
    ),
  )
  |> ignore
  call(summary, "append", [v(" "), count]) |> ignore
  call(details, "append", [summary]) |> ignore
  let list : V = v((label : V, controls : V, key : V) => {
    let names : V = call(
      call(controls, "filter", [v((control : V) => lookup(control, key))]),
      "map",
      [v((control : V) => prop(control, "name"))],
    )
    invoke(row, [
      label,
      fallback(call(names, "join", [v(" · ")]), () => v("—")),
      details,
    ])
    |> ignore
    undef()
  })
  invoke(list, [v("Neutral"), axes, v("neutral")]) |> ignore
  invoke(list, [v("Negative travel"), axes, v("negative")]) |> ignore
  invoke(list, [v("Positive travel"), axes, v("positive")]) |> ignore
  invoke(list, [v("Returned to neutral"), axes, v("returned")]) |> ignore
  invoke(list, [v("Pressed"), buttons, v("pressed")]) |> ignore
  invoke(list, [v("Released"), buttons, v("released")]) |> ignore
  if truthy(prop(remaining, "length")) {
    invoke(row, [
      v("Still to check"),
      call(call(remaining, "map", [v((c : V) => prop(c, "name"))]), "join", [
        v(" · "),
      ]),
      details,
    ])
    |> ignore
  }
  invoke(row, [
    if truthy(prop(evidence, "pause_fault")) {
      v("Pause stopped the session.")
    } else {
      v("Pause requires a separate stop check.")
    },
    undef(),
    details,
  ])
  |> ignore
  call(area, "append", [details]) |> ignore
  undef()
}

///|
fn mount_console_checks(arg_0 : V) -> V {
  let group_4508 : V = arg_0
  let app : V = prop(group_4508, "app")
  let host_url : V = prop(group_4508, "hostUrl")
  let frames : V = prop(group_4508, "frames")
  let fetch_impl : V = default_value(prop(group_4508, "fetchImpl"), () => {
    global_value("fetch")
  })
  let slot : V = prop(group_4508, "slot")
  let doc : V = prop(app, "ownerDocument")
  put(
    slot,
    "innerHTML",
    v(
      "<details class=\"console-check\"><summary>Check console</summary>\n    <div class=\"console-columns\"><section><h3>T1 · Offline replay</h3><p data-replay role=\"status\"></p>\n    <p>USB and display remain unverified.</p><button type=\"button\" data-run>Run offline check</button>\n    <button type=\"button\" data-save hidden>Save comparison</button></section>\n    <section><h3>Saved bench checks</h3><p data-status role=\"status\"></p>\n    <select data-record aria-label=\"Saved bench checks\" hidden></select><div data-evidence></div>\n    <button type=\"button\" data-refresh>Refresh checks</button>\n    <details><summary>How to record a check</summary>\n    <p>Identify the assembly and USB device on the bench host. Use the native tool with your inventory.</p>\n    <code translate=\"no\">moon run --target native cmd/t1_console_bench -- --record BOOK inventory.json</code>\n    <p>See the inventory example in</p><code translate=\"no\">examples/t1-console/README.md</code></details>\n    </section></div></details>",
    ),
  )
  |> ignore
  let el : V = v((name : V) => {
    call(slot, "querySelector", [combine(combine(v("[data-"), name), v("]"))])
  })
  let mut report : V = undef()
  fn run() -> V {
    let attempted = wrap_exception(() => {
      ({
        report = replay_check(prop(app, "replayConsole"), frames)
        report
      })
      |> ignore
      put(
        invoke(el, [v("replay")]),
        "textContent",
        if truthy(prop(report, "passed")) {
          v(
            "Passed. Two simulated steps ended at 920 µm. Expected timeout and repeated nonce rejection confirmed.",
          )
        } else {
          v("Replay differs from the fixture. Inspect the comparison.")
        },
      )
      |> ignore
      put(invoke(el, [v("save")]), "hidden", v(false)) |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        ignore(thrown)
        put(invoke(el, [v("save")]), "hidden", v(true)) |> ignore
        put(
          invoke(el, [v("replay")]),
          "textContent",
          v("Replay unavailable. Check the bundled fixture."),
        )
        |> ignore
      }
    }
    undef()
  }
  fn show(checks : V, observations : V) -> V {
    let evidence : V = console_evidence(
      checks,
      observations,
      invoke(global_value("Number"), [prop(invoke(el, [v("record")]), "value")]),
    )
    let group_6287 : V = evidence
    let receipt : V = prop(group_6287, "receipt")
    let inventory : V = prop(group_6287, "inventory")
    let matched : V = prop(group_6287, "matched")
    let observed : V = prop(group_6287, "observed")
    let changed : V = prop(group_6287, "changed")
    let display : V = prop(group_6287, "display")
    let panel : V = prop(group_6287, "panel")
    let area : V = invoke(el, [v("evidence")])
    call(area, "replaceChildren", []) |> ignore
    fn row(label : V, value : V, arg_2 : V) -> V {
      let parent : V = default_value(arg_2, () => area)
      let p : V = call(doc, "createElement", [v("p")])
      let title : V = call(doc, "createElement", [v("span")])
      put(title, "textContent", label) |> ignore
      call(p, "append", [title]) |> ignore
      if truthy(v(!same(value, undef()))) {
        let raw_value : V = call(doc, "createElement", [v("code")])
        call(raw_value, "setAttribute", [v("translate"), v("no")]) |> ignore
        put(raw_value, "textContent", value) |> ignore
        call(p, "append", [v(" "), raw_value]) |> ignore
      }
      call(parent, "append", [p]) |> ignore
      undef()
    }
    row(
      v("Recorded on"),
      combine(
        combine(prop(inventory, "host"), v(" · ")),
        call(
          make(global_value("Date"), [
            invoke(global_value("Number"), [prop(receipt, "started_ms")]),
          ]),
          "toLocaleString",
          [],
        ),
      ),
      undef(),
    )
    |> ignore
    if truthy(prop(changed, "length")) {
      row(
        v("Configuration changed. Recheck affected evidence."),
        call(changed, "join", [v(", ")]),
        undef(),
      )
      |> ignore
    }
    row(
      v("Declared USB inventory"),
      call(
        call(
          sequence([
            prop(inventory, "enumeration"),
            prop(inventory, "usb_identity"),
            prop(inventory, "board_id"),
          ]),
          "filter",
          [global_value("Boolean")],
        ),
        "join",
        [v(" · ")],
      ),
      undef(),
    )
    |> ignore
    let usb : V = opt(prop(receipt, "evidence"), "usb")
    row(
      fallback(lookup(usb_labels.val, opt(usb, "status")), () => {
        v("USB identity unverified")
      }),
      fallback(
        call(
          call(
            sequence([
              opt(usb, "identity"),
              opt(usb, "product"),
              prop(inventory, "port"),
            ]),
            "filter",
            [global_value("Boolean")],
          ),
          "join",
          [v(" · ")],
        ),
        () => undef(),
      ),
      undef(),
    )
    |> ignore
    row(
      if truthy(opt(prop(receipt, "evidence"), "handshake_verified")) {
        v("Board ID and protocol matched")
      } else {
        v("Handshake unverified")
      },
      fallback(opt(prop(receipt, "evidence"), "hello"), () => undef()),
      undef(),
    )
    |> ignore
    row(
      if truthy(matched) {
        v("Input samples recorded")
      } else {
        v("Input unconfirmed")
      },
      combine(
        combine(prop(receipt, "samples"), v(" · ")),
        prop(receipt, "terminal"),
      ),
      undef(),
    )
    |> ignore
    if truthy(prop(receipt, "last_sample")) {
      row(
        v("Last sample"),
        combine(
          combine(
            combine(
              combine(v("#"), prop(prop(receipt, "last_sample"), "sequence")),
              v(" · "),
            ),
            prop(prop(receipt, "last_sample"), "at_ms"),
          ),
          v(" ms"),
        ),
        undef(),
      )
      |> ignore
    }
    show_coverage(doc, area, prop(receipt, "evidence"), v(row)) |> ignore
    row(panel, undef(), undef()) |> ignore
    row(display, undef(), undef()) |> ignore
    for entry in entries(observed) {
      row(
        v("Sent / observed"),
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(combine(v("#"), prop(entry, "sequence")), v(" · +")),
                  coalesce(prop(entry, "sent_at_ms"), () => prop(entry, "at_ms")),
                ),
                v(" ms · "),
              ),
              prop(entry, "sent"),
            ),
            v(" / "),
          ),
          prop(entry, "observed"),
        ),
        undef(),
      )
      |> ignore
    }
    row(
      v("Firmware / MoonLink build"),
      fallback(
        call(
          call(
            sequence([
              prop(inventory, "firmware"),
              prop(inventory, "moonlink_build"),
            ]),
            "filter",
            [global_value("Boolean")],
          ),
          "join",
          [v(" · ")],
        ),
        () => v("—"),
      ),
      undef(),
    )
    |> ignore
    let refs : V = call(doc, "createElement", [v("details")])
    put(
      refs,
      "innerHTML",
      v("<summary>Evidence references</summary><code translate=\"no\"></code>"),
    )
    |> ignore
    put(
      call(refs, "querySelector", [v("code")]),
      "textContent",
      combine(combine(prop(evidence, "id"), v("\n")), prop(receipt, "raw_uri")),
    )
    |> ignore
    call(area, "append", [refs]) |> ignore
    undef()
  }
  fn refresh() -> V {
    promise(() => {
      @host.checked(() => put(invoke(el, [v("refresh")]), "disabled", v(true)))
      |> ignore
      @host.checked(() => put(invoke(el, [v("record")]), "hidden", v(true)))
      |> ignore
      @host.checked(() => {
        call(invoke(el, [v("evidence")]), "replaceChildren", [])
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el, [v("status")]),
          "textContent",
          v("Reading saved checks…"),
        )
      })
      |> ignore
      {
        defer @host.checked(() => {
            put(invoke(el, [v("refresh")]), "disabled", v(false))
          })
          |> ignore
        let attempted = wrap_async(() => {
          let response : V = wait(() => {
            invoke(fetch_impl, [
              combine(host_url, v("/api/moonrobo/console-checks")),
              obj([("method", v("GET")), ("cache", v("no-store"))]),
            ])
          })
          if truthy(v(!truthy(prop(response, "ok")))) {
            return @host.reject(make(global_value("Error"), []))
          }
          let group_8740 : V = wait(() => call(response, "json", []))
          let checks : V = prop(group_8740, "checks")
          let observations : V = prop(group_8740, "observations")
          let damaged : V = prop(group_8740, "damaged")
          @host.checked(() => {
            call(checks, "sort", [
              v((a : V, b : V) => {
                v(
                  number(
                    invoke(global_value("Number"), [
                      prop(prop(b, "receipt"), "started_ms"),
                    ]),
                  ) -
                  number(
                    invoke(global_value("Number"), [
                      prop(prop(a, "receipt"), "started_ms"),
                    ]),
                  ),
                )
              }),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(el, [v("status")]),
              "textContent",
              if truthy(damaged) {
                v("Damaged records excluded. Check the original capture.")
              } else if truthy(prop(checks, "length")) {
                v("Historical evidence only. No device connected by this view.")
              } else {
                v("No saved checks in this RoboBook.")
              },
            )
          })
          |> ignore
          if truthy(v(!truthy(prop(checks, "length")))) {
            return undef()
          }
          @host.checked(() => {
            call(
              invoke(el, [v("record")]),
              "replaceChildren",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(checks, "map", [
                      v((arg_0 : V, index : V) => {
                        let group_9195 : V = arg_0
                        let receipt : V = prop(group_9195, "receipt")
                        let opt_value : V = call(doc, "createElement", [
                          v("option"),
                        ])
                        put(
                          opt_value,
                          "value",
                          invoke(global_value("String"), [index]),
                        )
                        |> ignore
                        put(
                          opt_value,
                          "textContent",
                          call(
                            call(
                              sequence([
                                prop(prop(receipt, "inventory"), "host"),
                                prop(prop(receipt, "inventory"), "revision"),
                                prop(prop(receipt, "inventory"), "board_id"),
                                call(
                                  make(global_value("Date"), [
                                    invoke(global_value("Number"), [
                                      prop(receipt, "started_ms"),
                                    ]),
                                  ]),
                                  "toLocaleString",
                                  [],
                                ),
                              ]),
                              "filter",
                              [global_value("Boolean")],
                            ),
                            "join",
                            [v(" · ")],
                          ),
                        )
                        |> ignore
                        return opt_value
                      }),
                    ]),
                  ]),
                ),
              ]).cast(),
            )
          })
          |> ignore
          @host.checked(() => put(invoke(el, [v("record")]), "hidden", v(false)))
          |> ignore
          @host.checked(() => {
            put(
              invoke(el, [v("record")]),
              "onchange",
              v(() => show(checks, observations)),
            )
          })
          |> ignore
          @host.checked(() => show(checks, observations)) |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            ignore(thrown)
            @host.checked(() => {
              put(
                invoke(el, [v("status")]),
                "textContent",
                v("Saved checks unavailable. Refresh to retry."),
              )
            })
            |> ignore
          }
        }
      }
      undef()
    })
  }
  put(
    invoke(el, [v("save")]),
    "onclick",
    v(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "downloadEvidence"), [
        doc,
        v("t1-offline-replay.json"),
        report,
      ])
    }),
  )
  |> ignore
  put(invoke(el, [v("run")]), "onclick", v(run)) |> ignore
  put(invoke(el, [v("refresh")]), "onclick", v(refresh)) |> ignore
  call(call(slot, "querySelector", [v("details")]), "addEventListener", [
    v("toggle"),
    v((event : V) => {
      if truthy(
          then_value(prop(prop(event, "target"), "open"), () => {
            v(!truthy(report))
          }),
        ) {
        run() |> ignore
        ({
          refresh() |> ignore
          undef()
        })
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  usb_labels.val = obj([
    ("matched", v("USB VID/PID matches")),
    ("mismatch", v("USB identity or assembly mismatch")),
    ("observed", v("Observed USB identity")),
    ("absent", v("Selected port absent")),
  ])
  obj([
    ("replayCheck", v(replay_check)),
    ("consoleEvidence", v(console_evidence)),
    ("mountConsoleChecks", v(mount_console_checks)),
  ])
}
