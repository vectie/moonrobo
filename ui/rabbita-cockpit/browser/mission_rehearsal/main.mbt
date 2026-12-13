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
  type_name,
  scalar,
  throw_value,
  wrap_exception,
  fallthrough,
  absent,
}

///|
let k_rehearsal_panel : Ref[V] = Ref(undef())

///|
fn create_rehearsal(design : V) -> V {
  let speed : V = opt(opt(design, "constraints"), "commanded_speed_mps")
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
                          v(
                            !same(
                              opt(opt(design, "mission"), "authority"),
                              v("digital-only"),
                            ),
                          ),
                          () => {
                            v(
                              !same(
                                prop(prop(design, "mission"), "robot_class"),
                                v("excavation-haul-rover"),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !truthy(
                              call(global_value("Array"), "isArray", [
                                prop(design, "task_loop"),
                              ]),
                            ),
                          )
                        },
                      ),
                      () => v(scalar(prop(design, "task_loop"), "length") < 4.0),
                    ),
                    () => v(scalar(prop(design, "task_loop"), "length") > 24.0),
                  ),
                  () => {
                    call(prop(design, "task_loop"), "some", [
                      v((s : V) => {
                        fallback(v(!same(v(type_name(s)), v("string"))), () => {
                          v(!truthy(call(s, "trim", [])))
                        })
                      }),
                    ])
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(global_value("Number"), "isFinite", [
                        opt(speed, "min"),
                      ]),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !truthy(
                    call(global_value("Number"), "isFinite", [opt(speed, "max")]),
                  ),
                )
              },
            ),
            () => v(number(prop(speed, "min")) <= 0.0),
          ),
          () => v(number(prop(speed, "max")) < number(prop(speed, "min"))),
        ),
        () => v(number(prop(speed, "max")) > 0.5),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Load a valid bounded digital design first."),
      ]),
    )
  }
  return obj([
    (
      "identity",
      v(
        string(prop(design, "design_id")) +
        " / " +
        string(prop(design, "revision")),
      ),
    ),
    (
      "steps",
      sequence(
        spread([
          v(call(global_value("Array"), "from", [prop(design, "task_loop")])),
        ]).cast(),
      ),
    ),
    ("min", prop(speed, "min")),
    ("max", prop(speed, "max")),
    ("speed", prop(speed, "min")),
    ("cursor", v(0)),
    ("state", v("ready")),
    ("hazard", v(false)),
    ("connected", v(true)),
    ("unknown", v(false)),
    ("physical_execution_allowed", v(false)),
  ])
}

///|
fn transition_rehearsal(previous : V, action : V, value : V) -> V {
  let s : V = merge([obj([]), previous, obj([])])
  let require : V = v((condition : V, message : V) => {
    if truthy(v(!truthy(condition))) {
      return throw_value(make(global_value("Error"), [message]))
    }
    undef()
  })
  if truthy(v(same(action, v("reset")))) {
    return merge([
      obj([]),
      s,
      obj([
        ("cursor", v(0)),
        ("state", v("ready")),
        ("hazard", v(false)),
        ("connected", v(true)),
        ("unknown", v(false)),
      ]),
    ])
  }
  if truthy(v(same(action, v("speed")))) {
    invoke(require, [
      v(!same(prop(s, "state"), v("running"))),
      v("Hold the rehearsal before changing speed."),
    ])
    |> ignore
    invoke(require, [
      then_value(
        then_value(call(global_value("Number"), "isFinite", [value]), () => {
          v(number(value) >= number(prop(s, "min")))
        }),
        () => v(number(value) <= number(prop(s, "max"))),
      ),
      v(
        "Practice speed must be within " +
        string(prop(s, "min")) +
        "–" +
        string(prop(s, "max")) +
        " m/s.",
      ),
    ])
    |> ignore
    return merge([obj([]), s, obj([("speed", value)])])
  }
  if truthy(v(same(action, v("start")))) {
    invoke(require, [
      then_value(
        call(sequence([v("ready"), v("held")]), "includes", [prop(s, "state")]),
        () => v(number(prop(s, "cursor")) < scalar(prop(s, "steps"), "length")),
      ),
      v("Reset a finished rehearsal before starting again."),
    ])
    |> ignore
    invoke(require, [
      then_value(
        then_value(v(!truthy(prop(s, "hazard"))), () => prop(s, "connected")),
        () => v(!truthy(prop(s, "unknown"))),
      ),
      v(
        "Clear the hazard, restore telemetry and reconcile any unknown step first.",
      ),
    ])
    |> ignore
    put(s, "state", v("running")) |> ignore
  } else if truthy(v(same(action, v("next")))) {
    invoke(require, [
      then_value(
        then_value(
          then_value(v(same(prop(s, "state"), v("running"))), () => {
            v(!truthy(prop(s, "unknown")))
          }),
          () => v(!truthy(prop(s, "hazard"))),
        ),
        () => prop(s, "connected"),
      ),
      v("The rehearsal must be running with known conditions to advance."),
    ])
    |> ignore
    put(s, "cursor", combine(prop(s, "cursor"), v(1))) |> ignore
    if truthy(v(same(prop(s, "cursor"), prop(prop(s, "steps"), "length")))) {
      put(s, "state", v("completed")) |> ignore
    }
  } else if truthy(
      fallback(
        fallback(v(same(action, v("hold"))), () => v(same(action, v("hazard")))),
        () => v(same(action, v("gap"))),
      ),
    ) {
    invoke(require, [
      v(!same(prop(s, "state"), v("completed"))),
      v("Reset the finished rehearsal first."),
    ])
    |> ignore
    if truthy(v(same(action, v("hazard")))) {
      put(s, "hazard", v(true)) |> ignore
    }
    if truthy(v(same(action, v("gap")))) {
      put(s, "connected", v(false)) |> ignore
      put(
        s,
        "unknown",
        fallback(prop(s, "unknown"), () => {
          v(same(prop(s, "state"), v("running")))
        }),
      )
      |> ignore
    }
    put(s, "state", v("held")) |> ignore
  } else if truthy(v(same(action, v("clear")))) {
    invoke(require, [
      prop(s, "hazard"),
      v("There is no simulated hazard to clear."),
    ])
    |> ignore
    put(s, "hazard", v(false)) |> ignore
  } else if truthy(v(same(action, v("restore")))) {
    invoke(require, [
      v(!truthy(prop(s, "connected"))),
      v("The simulated link is already connected."),
    ])
    |> ignore
    put(s, "connected", v(true)) |> ignore
  } else if truthy(
      fallback(v(same(action, v("done"))), () => {
        v(same(action, v("not-started")))
      }),
    ) {
    invoke(require, [
      then_value(
        then_value(v(same(prop(s, "state"), v("held"))), () => {
          prop(s, "connected")
        }),
        () => prop(s, "unknown"),
      ),
      v("Restore telemetry for an unknown held step before reconciling it."),
    ])
    |> ignore
    put(s, "unknown", v(false)) |> ignore
    if truthy(v(same(action, v("done")))) {
      put(s, "cursor", combine(prop(s, "cursor"), v(1))) |> ignore
    }
    if truthy(v(same(prop(s, "cursor"), prop(prop(s, "steps"), "length")))) {
      put(s, "state", v("completed")) |> ignore
    }
  } else {
    return throw_value(
      make(global_value("Error"), [v("Unsupported rehearsal action.")]),
    )
  }
  return s
}

///|
fn mount_mission_rehearsal(arg_0 : V) -> V {
  let group_5024 : V = arg_0
  let root : V = prop(group_5024, "root")
  let dialog : V = prop(group_5024, "dialog")
  let read_design : V = prop(group_5024, "readDesign")
  let blocked : V = default_value(prop(group_5024, "blocked"), () => {
    v(() => v(false))
  })
  let el : V = v((id : V) => {
    call(root, "querySelector", [v("#mr-" + string(id))])
  })
  let actions : V = sequence([
    v("load"),
    v("start"),
    v("next"),
    v("hold"),
    v("hazard"),
    v("clear"),
    v("gap"),
    v("restore"),
    v("done"),
    v("not-started"),
    v("reset"),
  ])
  let mut state : V = absent
  let render : V = v((message : V) => {
    for id in entries(actions) {
      put(
        invoke(el, [id]),
        "disabled",
        fallback(invoke(blocked, []), () => {
          then_value(v(!same(id, v("load"))), () => v(!truthy(state)))
        }),
      )
      |> ignore
    }
    put(
      invoke(el, [v("speed")]),
      "disabled",
      fallback(fallback(invoke(blocked, []), () => v(!truthy(state))), () => {
        v(same(prop(state, "state"), v("running")))
      }),
    )
    |> ignore
    if truthy(state) {
      let s : V = state
      for
        element_5523 in entries(
          call(global_value("Object"), "entries", [
            obj([
              (
                "start",
                then_value(
                  then_value(
                    then_value(
                      call(sequence([v("ready"), v("held")]), "includes", [
                        prop(s, "state"),
                      ]),
                      () => v(!truthy(prop(s, "hazard"))),
                    ),
                    () => prop(s, "connected"),
                  ),
                  () => v(!truthy(prop(s, "unknown"))),
                ),
              ),
              ("next", v(same(prop(s, "state"), v("running")))),
              ("hold", v(same(prop(s, "state"), v("running")))),
              (
                "hazard",
                then_value(v(!same(prop(s, "state"), v("completed"))), () => {
                  v(!truthy(prop(s, "hazard")))
                }),
              ),
              ("clear", prop(s, "hazard")),
              (
                "gap",
                then_value(v(!same(prop(s, "state"), v("completed"))), () => {
                  prop(s, "connected")
                }),
              ),
              ("restore", v(!truthy(prop(s, "connected")))),
              (
                "done",
                then_value(prop(s, "unknown"), () => prop(s, "connected")),
              ),
              (
                "not-started",
                then_value(prop(s, "unknown"), () => prop(s, "connected")),
              ),
            ]),
          ]),
        ) {
        let group_5523 : V = element_5523
        let id : V = opt(group_5523, "0")
        let allowed : V = opt(group_5523, "1")
        put(
          invoke(el, [id]),
          "disabled",
          fallback(invoke(blocked, []), () => v(!truthy(allowed))),
        )
        |> ignore
      }
    }
    put(
      invoke(el, [v("status")]),
      "textContent",
      fallback(message, () => {
        if truthy(state) {
          v(
            string(prop(state, "identity")) +
            " · " +
            string(prop(state, "state")) +
            " · " +
            string(prop(state, "cursor")) +
            "/" +
            string(prop(prop(state, "steps"), "length")) +
            " steps · " +
            string(prop(state, "speed")) +
            " m/s (practice only)" +
            string(
              if truthy(prop(state, "hazard")) {
                v(" · HAZARD")
              } else {
                v("")
              },
            ) +
            string(
              if truthy(v(!truthy(prop(state, "connected")))) {
                v(" · telemetry missing")
              } else {
                v("")
              },
            ) +
            string(
              if truthy(prop(state, "unknown")) {
                v(" · current step UNKNOWN; reconcile before resume")
              } else {
                v("")
              },
            ) +
            string(
              if truthy(v(same(prop(state, "state"), v("completed")))) {
                v(
                  " · Tabletop sequence finished; no mission outcome was validated.",
                )
              } else {
                v("")
              },
            ),
          )
        } else {
          v("Load the current design to begin. No rehearsal is active.")
        }
      }),
    )
    |> ignore
    put(
      invoke(el, [v("progress")]),
      "value",
      fallback(opt(state, "cursor"), () => v(0)),
    )
    |> ignore
    put(
      invoke(el, [v("progress")]),
      "max",
      fallback(opt(opt(state, "steps"), "length"), () => v(1)),
    )
    |> ignore
    let document : V = fallback(prop(root, "ownerDocument"), () => {
      prop(global_value("globalThis"), "document")
    })
    call(
      invoke(el, [v("steps")]),
      "replaceChildren",
      spread([
        v(
          call(global_value("Array"), "from", [
            call(fallback(opt(state, "steps"), () => sequence([])), "map", [
              v((step : V, index : V) => {
                let li : V = call(document, "createElement", [v("li")])
                put(
                  li,
                  "textContent",
                  v(
                    string(
                      if truthy(
                          v(number(index) < number(prop(state, "cursor"))),
                        ) {
                        v("Completed in practice")
                      } else if truthy(v(same(index, prop(state, "cursor")))) {
                        if truthy(prop(state, "unknown")) {
                          v("Unknown")
                        } else {
                          v("Current")
                        }
                      } else {
                        v("Pending")
                      },
                    ) +
                    ": " +
                    string(step),
                  ),
                )
                |> ignore
                if truthy(v(same(index, prop(state, "cursor")))) {
                  call(li, "setAttribute", [v("aria-current"), v("step")])
                  |> ignore
                }
                return li
              }),
            ]),
          ]),
        ),
      ]).cast(),
    )
    |> ignore
    undef()
  })
  for action in entries(actions) {
    call(invoke(el, [action]), "addEventListener", [
      v("click"),
      v(() => {
        if truthy(
            fallback(invoke(blocked, []), () => {
              prop(invoke(el, [action]), "disabled")
            }),
          ) {
          return undef()
        }
        let attempted = wrap_exception(() => {
          if truthy(v(same(action, v("load")))) {
            ({
              state = create_rehearsal(invoke(read_design, []))
              state
            })
            |> ignore
            put(
              invoke(el, [v("speed")]),
              "value",
              invoke(global_value("String"), [prop(state, "speed")]),
            )
            |> ignore
          } else {
            if truthy(v(same(action, v("start")))) {
              ({
                state = transition_rehearsal(
                  state,
                  v("speed"),
                  invoke(global_value("Number"), [
                    prop(invoke(el, [v("speed")]), "value"),
                  ]),
                )
                state
              })
              |> ignore
            }
            ({
              state = transition_rehearsal(state, action, undef())
              state
            })
            |> ignore
          }
          invoke(render, []) |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            let error_value = thrown
            invoke(render, [prop(error_value, "message")]) |> ignore
          }
        }
        undef()
      }),
    ])
    |> ignore
  }
  call(invoke(el, [v("speed")]), "addEventListener", [
    v("input"),
    v(() => {
      if truthy(fallback(v(!truthy(state)), () => invoke(blocked, []))) {
        return undef()
      }
      let attempted = wrap_exception(() => {
        ({
          state = transition_rehearsal(
            state,
            v("speed"),
            invoke(global_value("Number"), [
              prop(invoke(el, [v("speed")]), "value"),
            ]),
          )
          state
        })
        |> ignore
        invoke(render, []) |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          invoke(render, [prop(error_value, "message")]) |> ignore
          put(invoke(el, [v("start")]), "disabled", v(true)) |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  let pause : V = v(() => {
    if truthy(v(same(opt(state, "state"), v("running")))) {
      ({
        state = transition_rehearsal(state, v("hold"), undef())
        state
      })
      |> ignore
      invoke(render, []) |> ignore
    }
    undef()
  })
  call(dialog, "addEventListener", [v("close"), pause]) |> ignore
  call(dialog, "addEventListener", [v("cancel"), pause]) |> ignore
  invoke(render, []) |> ignore
  return obj([
    ("refresh", v(() => invoke(render, []))),
    ("pause", pause),
    (
      "invalidate",
      v(() => {
        ({
          state = absent
          state
        })
        |> ignore
        invoke(render, []) |> ignore
        undef()
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  k_rehearsal_panel.val = v(
    "\n<section class=\"mission-rehearsal\" aria-labelledby=\"mr-title\">\n  <h3 id=\"mr-title\">Rehearse the task loop</h3>\n  <p>Practice sequencing and interruption recovery with the current editable design. This is a manual digital tabletop exercise, not physics, scenario validation, telemetry evidence or hardware readiness. Nothing is dispatched or saved.</p>\n  <button id=\"mr-load\" type=\"button\">Load current design into rehearsal</button>\n  <label for=\"mr-speed\">Practice speed (m/s, within this design’s bounds)</label><input id=\"mr-speed\" type=\"number\" step=\"0.01\" />\n  <p id=\"mr-status\" role=\"status\" aria-live=\"polite\">Load a design to begin.</p>\n  <progress id=\"mr-progress\" value=\"0\" max=\"1\" aria-label=\"Rehearsal steps completed\"></progress>\n  <ol id=\"mr-steps\" aria-label=\"Task loop rehearsal\"></ol>\n  <div class=\"digital-trials-actions\">\n    <button id=\"mr-start\" type=\"button\">Start / resume practice</button>\n    <button id=\"mr-next\" type=\"button\">Simulate current step completed</button>\n    <button id=\"mr-hold\" type=\"button\">Operator hold</button>\n    <button id=\"mr-hazard\" type=\"button\">Inject hazard</button>\n    <button id=\"mr-clear\" type=\"button\">Clear simulated hazard</button>\n    <button id=\"mr-gap\" type=\"button\">Inject telemetry gap</button>\n    <button id=\"mr-restore\" type=\"button\">Restore simulated telemetry</button>\n  </div>\n  <p>Lost telemetry leaves the current step unknown. After restoring the simulated link, choose what your practice evidence shows. Neither restoration nor reconciliation resumes the sequence.</p>\n  <button id=\"mr-done\" type=\"button\">Practice evidence: step completed</button>\n  <button id=\"mr-not-started\" type=\"button\">Practice evidence: step never started</button>\n  <button id=\"mr-reset\" type=\"button\">Reset rehearsal to beginning</button>\n  <p>Closing holds an active rehearsal. Editing the design clears it. Reloading the page clears all practice state. Simulation-only; physical authority remains false.</p>\n</section>",
  )
  obj([
    ("REHEARSAL_PANEL", k_rehearsal_panel.val),
    ("createRehearsal", v(create_rehearsal)),
    ("transitionRehearsal", v(transition_rehearsal)),
    ("mountMissionRehearsal", v(mount_mission_rehearsal)),
  ])
}
