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
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  default_value,
  optional_method,
  type_name,
  wait,
  promise,
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let replay_keys : Ref[V] = Ref(undef())

///|
fn view_reference(value : V, recorded : V) -> V {
  if truthy(v(!truthy(recorded))) {
    return if truthy(
        then_value(
          then_value(v(same(opt(value, "kind"), v("plan"))), () => {
            v(same(v(type_name(prop(value, "name"))), v("string")))
          }),
          () => call(prop(value, "name"), "trim", []),
        ),
      ) {
      obj([("kind", v("plan")), ("name", prop(value, "name"))])
    } else {
      absent
    }
  }
  if truthy(
      fallback(
        fallback(
          fallback(v(!same(opt(value, "kind"), v("g1"))), () => {
            v(!same(v(type_name(prop(value, "experimentId"))), v("string")))
          }),
          () => v(!truthy(prop(value, "experimentId"))),
        ),
        () => {
          v(
            !truthy(
              call(
                sequence([v("experiments"), v("results"), v("replay")]),
                "includes",
                [prop(value, "section")],
              ),
            ),
          )
        },
      ),
    ) {
    return absent
  }
  let ref_value : V = obj([
    ("kind", v("g1")),
    ("experimentId", prop(value, "experimentId")),
    ("section", prop(value, "section")),
  ])
  for key in entries(replay_keys.val) {
    if truthy(v(!truthy(call(global_value("Object"), "hasOwn", [value, key])))) {
      continue
    }
    let item : V = lookup(value, key)
    if truthy(
        then_value(
          then_value(v(!same(v(type_name(item)), v("string"))), () => {
            v(!truthy(call(global_value("Number"), "isFinite", [item])))
          }),
          () => v(!same(item, absent)),
        ),
      ) {
      return absent
    }
    put(ref_value, string(key), item) |> ignore
  }
  return ref_value
}

///|
fn draw(slot : V, summary : V, recorded : V, open_value : V) -> V {
  call(slot, "replaceChildren", []) |> ignore
  if truthy(v(!truthy(summary))) {
    call(global_value("Reflect"), "deleteProperty", [
      prop(slot, "dataset"),
      v("state"),
    ])
    |> ignore
    return undef()
  }
  let element : V = v((tag : V, value : V, arg_2 : V) => {
    let cls : V = default_value(arg_2, () => v(""))
    let node : V = call(prop(slot, "ownerDocument"), "createElement", [tag])
    put(node, "className", cls) |> ignore
    if truthy(value) {
      put(node, "textContent", value) |> ignore
    }
    return node
  })
  let row : V = invoke(element, [v("section"), v(""), v("saved-view")])
  let body : V = invoke(element, [v("div")])
  let title : V = invoke(element, [
    v("h2"),
    prop(summary, "name"),
    v("work-title"),
  ])
  call(title, "setAttribute", [v("translate"), v("no")]) |> ignore
  call(body, "append", [title]) |> ignore
  let ready : V = v(same(prop(summary, "status"), v("ready")))
  let copy : V = invoke(element, [v("p"), v(""), v("work-reason")])
  let mut label : V = undef()
  if truthy(v(!truthy(ready))) {
    ({
      label = if truthy(recorded) {
        v("View experiments")
      } else {
        v("Open library")
      }
      label
    })
    |> ignore
    put(
      copy,
      "textContent",
      if truthy(v(same(prop(summary, "status"), v("missing")))) {
        v("This saved view is no longer in this RoboBook.")
      } else {
        v("Could not check this saved view. Refresh to try again.")
      },
    )
    |> ignore
  } else if truthy(recorded) {
    ({
      label = v("Reopen experiment")
      label
    })
    |> ignore
    put(copy, "textContent", v("Recorded simulation")) |> ignore
  } else {
    ({
      label = if truthy(prop(summary, "complete")) {
        v("View completed comparison")
      } else {
        v("Continue comparison")
      }
      label
    })
    |> ignore
    call(copy, "append", [
      invoke(element, [v("span"), v("Missing reports")]),
      v(" · "),
      invoke(global_value("String"), [prop(summary, "missing")]),
      v("   /   "),
      invoke(element, [v("span"), v("Recorded attempts")]),
      v(" · "),
      invoke(global_value("String"), [prop(summary, "recorded")]),
    ])
    |> ignore
  }
  call(body, "append", [copy]) |> ignore
  let button : V = invoke(element, [v("button"), label, v("resume-action")])
  put(button, "type", v("button")) |> ignore
  put(button, "onclick", open_value) |> ignore
  call(row, "append", [body, button]) |> ignore
  put(prop(slot, "dataset"), "state", prop(summary, "status")) |> ignore
  call(slot, "append", [row]) |> ignore
  undef()
}

///|
fn work_memory(app : V, validate_g1 : V) -> V {
  let win : V = prop(prop(app, "ownerDocument"), "defaultView")
  let mut key : V = v("")
  let mut recorded : V = v(false)
  let mut slot : V = undef()
  let mut panels : V = undef()
  let mut ref_value : V = undef()
  let mut summary : V = undef()
  let mut generation : V = v(0)
  let mut checked : V = v(false)
  let mut available : V = v(false)
  let remember : V = v((value : V) => {
    if truthy(v(!truthy(available))) {
      return undef()
    }
    let bookmark : V = view_reference(value, recorded)
    if truthy(v(!truthy(bookmark))) {
      return undef()
    }
    ({
      ref_value = bookmark
      ref_value
    })
    |> ignore
    let attempted = wrap_exception(() => {
      call(prop(win, "localStorage"), "setItem", [
        key,
        call(global_value("JSON"), "stringify", [ref_value]),
      ])
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => ignore(thrown)
    }
    undef()
  })
  let open_value : V = v(() => {
    if truthy(
        fallback(
          fallback(
            fallback(v(!truthy(available)), () => {
              v(!truthy(opt(slot, "isConnected")))
            }),
            () => v(!truthy(ref_value)),
          ),
          () => v(!truthy(summary)),
        ),
      ) {
      return undef()
    }
    if truthy(v(same(prop(summary, "status"), v("ready")))) {
      if truthy(recorded) {
        call(win, "dispatchEvent", [
          make(prop(win, "CustomEvent"), [
            v("moonrobo:reopen-view"),
            obj([("detail", merge([obj([]), ref_value, obj([])]))]),
          ]),
        ])
        |> ignore
        return undef()
      }
      call(panels, "openPlan", [prop(ref_value, "name")]) |> ignore
    }
    optional_method(
      call(app, "querySelector", [v("[data-workspace=\"data\"]")]),
      "click",
      [],
    )
    |> ignore
    if truthy(recorded) {
      call(win, "requestAnimationFrame", [
        v(() => {
          optional_method(
            call(app, "querySelector", [v("#section-experiments")]),
            "click",
            [],
          )
        }),
      ])
      |> ignore
    }
    undef()
  })
  fn show(value : V) -> V {
    ({
      summary = value
      summary
    })
    |> ignore
    if truthy(then_value(available, () => opt(slot, "isConnected"))) {
      draw(slot, summary, recorded, open_value) |> ignore
    }
    undef()
  }
  call(win, "addEventListener", [
    v("moonrobo:view-changed"),
    v((event : V) => {
      if truthy(then_value(recorded, () => available)) {
        invoke(remember, [prop(event, "detail")]) |> ignore
        ({
          checked = v(false)
          checked
        })
        |> ignore
        ({
          let prior = generation
          ({
            generation = combine(generation, v(1))
            generation
          })
          |> ignore
          prior
        })
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  let hooks : V = obj([
    (
      "remember",
      v((name : V) => {
        invoke(remember, [obj([("kind", v("plan")), ("name", name)])]) |> ignore
        undef()
      }),
    ),
    (
      "changed",
      v((value : V) => {
        if truthy(
            then_value(then_value(v(!truthy(recorded)), () => ref_value), () => {
              v(same(prop(ref_value, "name"), opt(value, "name")))
            }),
          ) {
          show(value) |> ignore
        }
        undef()
      }),
    ),
  ])
  fn sync(controller : V) -> V {
    ({
      panels = controller
      panels
    })
    |> ignore
    let shell : V = call(app, "querySelector", [v(".app-shell")])
    if truthy(v(!truthy(shell))) {
      return undef()
    }
    let group_4120 : V = prop(shell, "dataset")
    let book : V = prop(group_4120, "book")
    let robot_id : V = prop(group_4120, "robotId")
    let robot_context : V = prop(group_4120, "robotContext")
    let snapshot_state : V = prop(group_4120, "snapshotState")
    let is_g1 : V = v(same(robot_context, v("g1-simulation")))
    let scope : V = then_value(then_value(book, () => robot_id), () => {
      call(global_value("JSON"), "stringify", [
        sequence([v("moonrobo.view.v1"), book, robot_id]),
      ])
    })
    if truthy(
        fallback(
          fallback(v(!truthy(scope)), () => {
            v(same(snapshot_state, v("loading")))
          }),
          () => {
            then_value(v(!truthy(is_g1)), () => {
              v(!same(snapshot_state, v("ready")))
            })
          },
        ),
      ) {
      if truthy(available) {
        ({
          let prior = generation
          ({
            generation = combine(generation, v(1))
            generation
          })
          |> ignore
          prior
        })
        |> ignore
        show(absent) |> ignore
        ({
          available = {
            checked = v(false)
            checked
          }
          available
        })
        |> ignore
        ({
          slot = absent
          slot
        })
        |> ignore
      }
      return undef()
    }
    ({
      available = v(true)
      available
    })
    |> ignore
    if truthy(v(!same(scope, key))) {
      ({
        let prior = generation
        ({
          generation = combine(generation, v(1))
          generation
        })
        |> ignore
        prior
      })
      |> ignore
      if truthy(key) {
        call(controller, "reset", []) |> ignore
      }
      ({
        key = scope
        key
      })
      |> ignore
      ({
        recorded = is_g1
        recorded
      })
      |> ignore
      ({
        summary = {
          ref_value = {
            slot = absent
            slot
          }
          ref_value
        }
        summary
      })
      |> ignore
      ({
        checked = v(false)
        checked
      })
      |> ignore
      let attempted = wrap_exception(() => {
        ({
          ref_value = view_reference(
            call(global_value("JSON"), "parse", [
              call(prop(win, "localStorage"), "getItem", [key]),
            ]),
            recorded,
          )
          ref_value
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => ignore(thrown)
      }
    }
    let next : V = call(shell, "querySelector", [v("#saved-work")])
    if truthy(v(!same(slot, next))) {
      ({
        slot = next
        slot
      })
      |> ignore
      if truthy(slot) {
        draw(slot, summary, recorded, open_value) |> ignore
      }
    }
    if truthy(
        fallback(fallback(v(!truthy(slot)), () => v(!truthy(ref_value))), () =>
          checked),
      ) {
      return undef()
    }
    ({
      checked = v(true)
      checked
    })
    |> ignore
    let revision : V = {
      generation = combine(generation, v(1))
      generation
    }
    show(absent) |> ignore
    let request : V = if truthy(recorded) {
      invoke(validate_g1, [ref_value])
    } else {
      call(controller, "restore", [prop(ref_value, "name")])
    }
    call(request, "then", [
      v((result_value : V) => {
        if truthy(
            then_value(
              then_value(
                then_value(v(same(revision, generation)), () => result_value),
                () => {
                  v(
                    same(
                      prop(result_value, "name"),
                      if truthy(recorded) {
                        prop(ref_value, "experimentId")
                      } else {
                        prop(ref_value, "name")
                      },
                    ),
                  )
                },
              ),
              () => v(!same(result_value, summary)),
            ),
          ) {
          show(result_value) |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    undef()
  }
  let mut confirmed : V = undef()
  fn guard_switch(event : V) -> V {
    promise(() => {
      if truthy(v(same(event, confirmed))) {
        return undef()
      }
      let picker : V = prop(event, "target")
      let select_value : V = then_value(
        v(same(prop(event, "type"), v("change"))),
        () => v(same(prop(picker, "id"), v("workspace-robot"))),
      )
      if truthy(
          then_value(v(!truthy(select_value)), () => {
            v(
              !truthy(
                then_value(v(same(prop(event, "type"), v("click"))), () => {
                  optional_method(picker, "closest", [
                    v(".robot-context-empty button"),
                  ])
                }),
              ),
            )
          }),
        ) {
        return undef()
      }
      if truthy(v(!truthy(optional_method(panels, "hasDraft", [])))) {
        return undef()
      }
      let current : V = @host.checked(() => {
        prop(
          prop(call(app, "querySelector", [v(".app-shell")]), "dataset"),
          "robotContext",
        )
      })
      if truthy(
          then_value(select_value, () => v(same(prop(picker, "value"), current))),
        ) {
        return undef()
      }
      let next : V = prop(picker, "value")
      if truthy(select_value) {
        @host.checked(() => put(picker, "value", current)) |> ignore
      }
      @host.checked(() => call(event, "stopImmediatePropagation", [])) |> ignore
      if truthy(
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_0"), "askToDiscard"), [
              prop(app, "ownerDocument"),
              v("Discard unsaved comparison entries and switch robots?"),
            ])
          }),
        ) {
        if truthy(select_value) {
          @host.checked(() => put(picker, "value", next)) |> ignore
        }
        @host.checked(() => {
          confirmed = make(prop(win, "Event"), [
            prop(event, "type"),
            obj([("bubbles", v(true))]),
          ])
          confirmed
        })
        |> ignore
        @host.checked(() => call(picker, "dispatchEvent", [confirmed]))
        |> ignore
        @host.checked(() => {
          confirmed = absent
          confirmed
        })
        |> ignore
      }
      undef()
    })
  }
  call(app, "addEventListener", [v("change"), v(guard_switch), v(true)])
  |> ignore
  call(app, "addEventListener", [v("click"), v(guard_switch), v(true)])
  |> ignore
  call(win, "addEventListener", [
    v("beforeunload"),
    v((event : V) => {
      if truthy(optional_method(panels, "hasDraft", [])) {
        call(event, "preventDefault", []) |> ignore
        put(event, "returnValue", v(true)) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  return obj([("hooks", hooks), ("sync", v(sync))])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  replay_keys.val = sequence([
    v("seed"),
    v("trialKey"),
    v("timeS"),
    v("mode"),
    v("checkpointChecksum"),
    v("physicsChecksum"),
    v("clipId"),
    v("clipTimeS"),
    v("modelChecksum"),
  ])
  obj([("viewReference", v(view_reference)), ("workMemory", v(work_memory))])
}
