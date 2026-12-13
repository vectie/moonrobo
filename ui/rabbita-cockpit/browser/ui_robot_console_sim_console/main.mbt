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
  sequence,
  entries,
  fallback,
  coalesce,
  then_value,
  optional_method,
  wait,
  promise,
  wrap_exception,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let node : Ref[V] = Ref(undef())

///|
let params : Ref[V] = Ref(undef())

///|
let embedded : Ref[V] = Ref(undef())

///|
let parent_appearance : Ref[V] = Ref(undef())

///|
let frame_label : Ref[V] = Ref(undef())

///|
let shown_text : Ref[V] = Ref(undef())

///|
fn set_text(id : V, value : V) -> V {
  if truthy(v(same(call(shown_text.val, "get", [id]), value))) {
    return undef()
  }
  call(shown_text.val, "set", [id, value]) |> ignore
  let text : V = if truthy(parent_appearance.val) {
    coalesce(
      optional_method(
        prop(prop(global_value("window"), "parent"), "MoonSuiteI18n"),
        "translateText",
        [value],
      ),
      () => value,
    )
  } else {
    value
  }
  if truthy(v(!same(prop(invoke(node.val, [id]), "textContent"), text))) {
    put(invoke(node.val, [id]), "textContent", text) |> ignore
  }
  undef()
}

///|
let keys : Ref[V] = Ref(undef())

///|
let control_keys : Ref[V] = Ref(undef())

///|
let drag : Ref[V] = Ref(undef())

///|
let active : Ref[V] = Ref(undef())

///|
let sequence_value : Ref[V] = Ref(undef())

///|
let paused : Ref[V] = Ref(undef())

///|
let video_fault : Ref[V] = Ref(undef())

///|
let input_fault : Ref[V] = Ref(undef())

///|
let hold : Ref[V] = Ref(undef())

///|
let grip_pulse : Ref[V] = Ref(undef())

///|
let last_capture : Ref[V] = Ref(undef())

///|
let encoding : Ref[V] = Ref(undef())

///|
let capture_epoch : Ref[V] = Ref(undef())

///|
let snapshot : Ref[V] = Ref(undef())

///|
let now : Ref[V] = Ref(undef())

///|
let source : Ref[V] = Ref(undef())

///|
let display : Ref[V] = Ref(undef())

///|
let screen : Ref[V] = Ref(undef())

///|
let press : Ref[V] = Ref(undef())

///|
fn neutralize() -> V {
  call(keys.val, "clear", []) |> ignore
  ({
    hold.val = v(false)
    hold.val
  })
  |> ignore
  put(drag.val, "left", sequence([v(0), v(0)])) |> ignore
  put(drag.val, "right", sequence([v(0), v(0)])) |> ignore
  ({
    grip_pulse.val = v(0)
    grip_pulse.val
  })
  |> ignore
  undef()
}

///|
fn report_target() -> V {
  if truthy(embedded.val) {
    call(prop(global_value("window"), "parent"), "postMessage", [
      obj([("type", v("moonrobo:console-target")), ("target", active.val)]),
      prop(global_value("location"), "origin"),
    ])
    |> ignore
  }
  undef()
}

///|
fn switch_target(target : V) -> V {
  if truthy(v(same(target, active.val))) {
    return undef()
  }
  ({
    active.val = target
    active.val
  })
  |> ignore
  call(prop(api_bindings, "dependency_0"), "select", [target]) |> ignore
  report_target() |> ignore
  ({
    snapshot.val = call(global_value("JSON"), "parse", [
      call(prop(api_bindings, "dependency_0"), "observe", [invoke(now.val, [])]),
    ])
    snapshot.val
  })
  |> ignore
  neutralize() |> ignore
  call(screen.val, "clearRect", [v(0), v(0), v(640), v(480)]) |> ignore
  ({
    last_capture.val = v(-100.0)
    last_capture.val
  })
  |> ignore
  invoke(press.val, [v("t1"), v(same(target, v("vectie-t1")))]) |> ignore
  invoke(press.val, [v("e1"), v(same(target, v("noetix-e1")))]) |> ignore
  put(
    invoke(node.val, [v("targetName")]),
    "textContent",
    if truthy(v(same(target, v("vectie-t1")))) {
      v("Vectie T1")
    } else {
      v("Noetix E1")
    },
  )
  |> ignore
  set_text(
    v("camera"),
    if truthy(v(same(target, v("vectie-t1")))) {
      v("Front camera · simulated")
    } else {
      v("Neck camera · simulated")
    },
  )
  |> ignore
  put(invoke(node.val, [v("grip")]), "hidden", v(!same(target, v("vectie-t1"))))
  |> ignore
  undef()
}

///|
let labels : Ref[V] = Ref(undef())

///|
fn axis(pos : V, neg : V, fallback_value : V) -> V {
  return if truthy(
      fallback(call(keys.val, "has", [pos]), () => call(keys.val, "has", [neg])),
    ) {
    v(
      1000.0 *
      (
        number(invoke(global_value("Number"), [call(keys.val, "has", [pos])])) -
        number(invoke(global_value("Number"), [call(keys.val, "has", [neg])]))
      ),
    )
  } else {
    fallback_value
  }
}

///|
fn capture(at : V, previous : V) -> V {
  let target : V = active.val
  let generation : V = prop(previous, "generation")
  let id : V = {
    sequence_value.val = combine(sequence_value.val, v(1))
    sequence_value.val
  }
  let epoch : V = capture_epoch.val
  let pose : V = if truthy(v(same(target, v("vectie-t1")))) {
    prop(previous, "t1")
  } else {
    prop(previous, "e1")
  }
  ({
    encoding.val = v(true)
    encoding.val
  })
  |> ignore
  ({
    last_capture.val = at
    last_capture.val
  })
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "cameraScene"), [
    source.val,
    pose,
    target,
  ])
  |> ignore
  call(source.val, "toBlob", [
    v((jpeg : V) => {
      promise(() => {
        {
          defer @host.checked(() => {
              encoding.val = v(false)
              encoding.val
            })
            |> ignore
          let attempted = wrap_async(() => {
            if truthy(v(!truthy(jpeg))) {
              return undef()
            }
            let image : V = wait(() => {
              invoke(global_value("createImageBitmap"), [jpeg])
            })
            if truthy(
                @host.checked(() => {
                  then_value(
                    then_value(v(same(epoch, capture_epoch.val)), () => {
                      v(!truthy(video_fault.val))
                    }),
                    () => {
                      call(prop(api_bindings, "dependency_0"), "frame", [
                        target,
                        generation,
                        id,
                        at,
                        invoke(now.val, []),
                      ])
                    },
                  )
                }),
              ) {
              @host.checked(() => {
                call(screen.val, "drawImage", [image, v(0), v(0)])
              })
              |> ignore
            }
            @host.checked(() => call(image, "close", [])) |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => ignore(thrown)
          }
        }
        undef()
      })
    }),
    v("image/jpeg"),
    v(0.82),
  ])
  |> ignore
  undef()
}

///|
fn tick() -> V {
  if truthy(prop(global_value("document"), "hidden")) {
    return undef()
  }
  let at : V = invoke(now.val, [])
  let previous : V = call(global_value("JSON"), "parse", [
    call(prop(api_bindings, "dependency_0"), "observe", [at]),
  ])
  if truthy(
      then_value(
        then_value(v(!truthy(video_fault.val)), () => v(!truthy(encoding.val))),
        () => v(number(at) - number(last_capture.val) >= 65.0),
      ),
    ) {
    capture(at, previous) |> ignore
  }
  let lx : V = axis(v("KeyD"), v("KeyA"), lookup(prop(drag.val, "left"), v(0)))
  let ly : V = axis(v("KeyW"), v("KeyS"), lookup(prop(drag.val, "left"), v(1)))
  let rx : V = axis(
    v("ArrowRight"),
    v("ArrowLeft"),
    lookup(prop(drag.val, "right"), v(0)),
  )
  let ry : V = axis(
    v("ArrowUp"),
    v("ArrowDown"),
    lookup(prop(drag.val, "right"), v(1)),
  )
  let enabled : V = fallback(hold.val, () => call(keys.val, "has", [v("Space")]))
  ({
    snapshot.val = call(global_value("JSON"), "parse", [
      call(prop(api_bindings, "dependency_0"), "step", [
        at,
        v(!truthy(input_fault.val)),
        lx,
        ly,
        rx,
        ry,
        v(
          number(
            v(
              number(
                if truthy(enabled) {
                  v(number(v(1)).to_int() << number(v(11)).to_int())
                } else {
                  v(0)
                },
              ).to_int() |
              number(
                if truthy(paused.val) {
                  v(number(v(1)).to_int() << number(v(8)).to_int())
                } else {
                  v(0)
                },
              ).to_int(),
            ),
          ).to_int() |
          number(grip_pulse.val).to_int(),
        ),
      ]),
    ])
    snapshot.val
  })
  |> ignore
  let pose : V = if truthy(v(same(active.val, v("vectie-t1")))) {
    prop(snapshot.val, "t1")
  } else {
    prop(snapshot.val, "e1")
  }
  put(
    prop(display.val, "dataset"),
    "pose",
    call(global_value("JSON"), "stringify", [pose]),
  )
  |> ignore
  ({
    grip_pulse.val = v(0)
    grip_pulse.val
  })
  |> ignore
  let grip : V = invoke(node.val, [v("grip")])
  put(grip, "disabled", v(!same(prop(snapshot.val, "status"), v("Enabled"))))
  |> ignore
  set_text(
    v("grip"),
    if truthy(prop(prop(snapshot.val, "t1"), "grip")) {
      v("Open T1 grip")
    } else {
      v("Close T1 grip")
    },
  )
  |> ignore
  invoke(press.val, [v("enable"), enabled]) |> ignore
  put(
    prop(prop(invoke(node.val, [v("left")]), "firstElementChild"), "style"),
    "transform",
    v(
      "translate(" +
      string(v(number(lx) * 0.021)) +
      "px," +
      string(v(-number(ly) * 0.021)) +
      "px)",
    ),
  )
  |> ignore
  put(
    prop(prop(invoke(node.val, [v("right")]), "firstElementChild"), "style"),
    "transform",
    v(
      "translate(" +
      string(v(number(rx) * 0.021)) +
      "px," +
      string(v(-number(ry) * 0.021)) +
      "px)",
    ),
  )
  |> ignore
  let gate : V = invoke(node.val, [v("gate")])
  let label : V = coalesce(lookup(labels.val, prop(snapshot.val, "status")), () => {
    prop(snapshot.val, "status")
  })
  set_text(v("gate"), label) |> ignore
  put(
    prop(gate, "dataset"),
    "fault",
    invoke(global_value("String"), [
      call(
        sequence([v("VideoLost"), v("InputLost"), v("Paused")]),
        "includes",
        [prop(snapshot.val, "status")],
      ),
    ]),
  )
  |> ignore
  put(
    invoke(node.val, [v("blank")]),
    "hidden",
    then_value(v(number(prop(snapshot.val, "frame_age_ms")) >= 0.0), () => {
      v(number(prop(snapshot.val, "frame_age_ms")) < 500.0)
    }),
  )
  |> ignore
  set_text(
    v("blank"),
    if truthy(video_fault.val) {
      v("Simulated camera offline")
    } else {
      v("Waiting for simulated video")
    },
  )
  |> ignore
  set_text(
    v("stats"),
    if truthy(prop(invoke(node.val, [v("blank")]), "hidden")) {
      v(
        "640 × 480 · " +
        string(frame_label.val) +
        " " +
        string(prop(snapshot.val, "frame_sequence")),
      )
    } else {
      v("No fresh frame")
    },
  )
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(@host.merge([api_bindings, bindings]))
  node.val = v((id : V) => {
    call(global_value("document"), "getElementById", [id])
  })
  params.val = make(global_value("URLSearchParams"), [
    prop(global_value("location"), "search"),
  ])
  embedded.val = then_value(
    v(same(call(params.val, "get", [v("embed")]), v("1"))),
    () => {
      v(!same(prop(global_value("window"), "parent"), global_value("window")))
    },
  )
  if truthy(v(same(call(params.val, "get", [v("display")]), v("screen")))) {
    call(prop(prop(global_value("document"), "body"), "classList"), "add", [
      v("center-display"),
    ])
    |> ignore
  }
  frame_label.val = v("Frame")
  if truthy(embedded.val) {
    call(prop(prop(global_value("document"), "body"), "classList"), "add", [
      v("embedded"),
    ])
    |> ignore
    let attempted = wrap_exception(() => {
      ({
        parent_appearance.val = prop(
          prop(prop(global_value("window"), "parent"), "document"),
          "documentElement",
        )
        parent_appearance.val
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => ignore(thrown)
    }
    let main_value : V = call(global_value("document"), "querySelector", [
      v("main"),
    ])
    call(
      make(global_value("ResizeObserver"), [
        v(() => {
          call(prop(global_value("window"), "parent"), "postMessage", [
            obj([
              ("type", v("moonrobo:console-resize")),
              (
                "height",
                prop(call(main_value, "getBoundingClientRect", []), "height"),
              ),
            ]),
            prop(global_value("location"), "origin"),
          ])
          |> ignore
          undef()
        }),
      ]),
      "observe",
      [main_value],
    )
    |> ignore
  }
  shown_text.val = make(global_value("Map"), [])
  if truthy(parent_appearance.val) {
    let sync_appearance : V = v(() => {
      put(
        prop(global_value("document"), "documentElement"),
        "lang",
        prop(parent_appearance.val, "lang"),
      )
      |> ignore
      put(
        prop(prop(global_value("document"), "documentElement"), "dataset"),
        "theme",
        fallback(prop(prop(parent_appearance.val, "dataset"), "theme"), () => {
          v("dark")
        }),
      )
      |> ignore
      ({
        frame_label.val = coalesce(
          optional_method(
            prop(prop(global_value("window"), "parent"), "MoonSuiteI18n"),
            "translateText",
            [v("Frame")],
          ),
          () => v("Frame"),
        )
        frame_label.val
      })
      |> ignore
      optional_method(
        prop(prop(global_value("window"), "parent"), "MoonSuiteI18n"),
        "translate",
        [prop(global_value("document"), "body")],
      )
      |> ignore
      undef()
    })
    let observer : V = make(global_value("MutationObserver"), [sync_appearance])
    let watch_appearance : V = v(() => {
      call(observer, "observe", [
        parent_appearance.val,
        obj([
          ("attributes", v(true)),
          ("attributeFilter", sequence([v("lang"), v("data-theme")])),
        ]),
      ])
      |> ignore
      invoke(sync_appearance, []) |> ignore
      undef()
    })
    call(global_value("window"), "addEventListener", [
      v("pageshow"),
      watch_appearance,
    ])
    |> ignore
    call(global_value("window"), "addEventListener", [
      v("pagehide"),
      v(() => call(observer, "disconnect", [])),
    ])
    |> ignore
    invoke(watch_appearance, []) |> ignore
  }
  keys.val = make(global_value("Set"), [])
  control_keys.val = make(global_value("Set"), [
    sequence([
      v("KeyW"),
      v("KeyA"),
      v("KeyS"),
      v("KeyD"),
      v("ArrowLeft"),
      v("ArrowRight"),
      v("ArrowUp"),
      v("ArrowDown"),
      v("Space"),
    ]),
  ])
  drag.val = obj([
    ("left", sequence([v(0), v(0)])),
    ("right", sequence([v(0), v(0)])),
  ])
  active.val = v("vectie-t1")
  sequence_value.val = v(0)
  paused.val = v(false)
  video_fault.val = v(false)
  input_fault.val = v(false)
  hold.val = v(false)
  grip_pulse.val = v(0)
  last_capture.val = v(-100.0)
  encoding.val = v(false)
  capture_epoch.val = v(0)
  now.val = v(() => {
    call(global_value("Math"), "floor", [
      call(global_value("performance"), "now", []),
    ])
  })
  source.val = call(global_value("document"), "createElement", [v("canvas")])
  put(source.val, "width", v(640)) |> ignore
  put(source.val, "height", v(480)) |> ignore
  display.val = invoke(node.val, [v("video")])
  screen.val = call(display.val, "getContext", [v("2d")])
  press.val = v((id : V, flag : V) => {
    call(invoke(node.val, [id]), "setAttribute", [
      v("aria-pressed"),
      invoke(global_value("String"), [flag]),
    ])
  })
  report_target() |> ignore
  put(
    invoke(node.val, [v("t1")]),
    "onclick",
    v(() => switch_target(v("vectie-t1"))),
  )
  |> ignore
  put(
    invoke(node.val, [v("e1")]),
    "onclick",
    v(() => switch_target(v("noetix-e1"))),
  )
  |> ignore
  put(
    invoke(node.val, [v("pause")]),
    "onclick",
    v(() => {
      ({
        paused.val = v(!truthy(paused.val))
        paused.val
      })
      |> ignore
      neutralize() |> ignore
      invoke(press.val, [v("pause"), paused.val]) |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    invoke(node.val, [v("grip")]),
    "onclick",
    v(() => {
      if truthy(v(same(opt(snapshot.val, "status"), v("Enabled")))) {
        ({
          grip_pulse.val = if truthy(prop(prop(snapshot.val, "t1"), "grip")) {
            v(number(v(1)).to_int() << number(v(6)).to_int())
          } else {
            v(number(v(1)).to_int() << number(v(5)).to_int())
          }
          grip_pulse.val
        })
        |> ignore
      }
      undef()
    }),
  )
  |> ignore
  put(
    invoke(node.val, [v("dropVideo")]),
    "onclick",
    v(() => {
      ({
        video_fault.val = v(!truthy(video_fault.val))
        video_fault.val
      })
      |> ignore
      ({
        capture_epoch.val = combine(capture_epoch.val, v(1))
        capture_epoch.val
      })
      |> ignore
      neutralize() |> ignore
      invoke(press.val, [v("dropVideo"), video_fault.val]) |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    invoke(node.val, [v("dropInput")]),
    "onclick",
    v(() => {
      ({
        input_fault.val = v(!truthy(input_fault.val))
        input_fault.val
      })
      |> ignore
      neutralize() |> ignore
      invoke(press.val, [v("dropInput"), input_fault.val]) |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    invoke(node.val, [v("lateFrame")]),
    "onclick",
    v(() => {
      let other : V = if truthy(v(same(active.val, v("noetix-e1")))) {
        v("vectie-t1")
      } else {
        v("noetix-e1")
      }
      let accepted : V = call(prop(api_bindings, "dependency_0"), "frame", [
        other,
        v(number(prop(snapshot.val, "generation")) - 1.0),
        combine(sequence_value.val, v(1)),
        invoke(now.val, []),
        invoke(now.val, []),
      ])
      set_text(
        v("result"),
        if truthy(accepted) {
          v("Unexpected frame accepted")
        } else {
          v("Old camera frame rejected")
        },
      )
      |> ignore
      undef()
    }),
  )
  |> ignore
  for key in entries(sequence([v("left"), v("right")])) {
    let stick : V = invoke(node.val, [key])
    fn pointer(e : V) -> V {
      let bounds : V = call(stick, "getBoundingClientRect", [])
      let scale : V = v(number(prop(bounds, "width")) * 0.37)
      let clamp : V = v((n : V) => {
        call(global_value("Math"), "round", [
          v(
            number(
              call(global_value("Math"), "max", [
                v(-1.0),
                call(global_value("Math"), "min", [v(1), n]),
              ]),
            ) *
            1000.0,
          ),
        ])
      })
      put(
        drag.val,
        string(key),
        sequence([
          invoke(clamp, [
            v(
              (
                number(prop(e, "clientX")) -
                number(prop(bounds, "left")) -
                number(prop(bounds, "width")) / 2.0
              ) /
              number(scale),
            ),
          ]),
          invoke(clamp, [
            v(
              (
                number(
                  combine(
                    prop(bounds, "top"),
                    v(number(prop(bounds, "height")) / 2.0),
                  ),
                ) -
                number(prop(e, "clientY"))
              ) /
              number(scale),
            ),
          ]),
        ]),
      )
      |> ignore
      undef()
    }
    put(
      stick,
      "onpointerdown",
      v((e : V) => {
        call(stick, "setPointerCapture", [prop(e, "pointerId")]) |> ignore
        pointer(e) |> ignore
        undef()
      }),
    )
    |> ignore
    put(
      stick,
      "onpointermove",
      v((e : V) => {
        if truthy(call(stick, "hasPointerCapture", [prop(e, "pointerId")])) {
          pointer(e) |> ignore
        }
        undef()
      }),
    )
    |> ignore
    for
      event in entries(
        sequence([v("pointerup"), v("pointercancel"), v("lostpointercapture")]),
      ) {
      call(stick, "addEventListener", [
        event,
        v(() => {
          put(drag.val, string(key), sequence([v(0), v(0)])) |> ignore
          undef()
        }),
      ])
      |> ignore
    }
  }
  put(
    invoke(node.val, [v("enable")]),
    "onpointerdown",
    v((e : V) => {
      call(invoke(node.val, [v("enable")]), "setPointerCapture", [
        prop(e, "pointerId"),
      ])
      |> ignore
      ({
        hold.val = v(true)
        hold.val
      })
      |> ignore
      undef()
    }),
  )
  |> ignore
  for
    event in entries(
      sequence([v("pointerup"), v("pointercancel"), v("lostpointercapture")]),
    ) {
    call(invoke(node.val, [v("enable")]), "addEventListener", [
      event,
      v(() => {
        ({
          hold.val = v(false)
          hold.val
        })
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  call(global_value("window"), "addEventListener", [
    v("keydown"),
    v((e : V) => {
      if truthy(
          fallback(fallback(prop(e, "ctrlKey"), () => prop(e, "altKey")), () => {
            prop(e, "metaKey")
          }),
        ) {
        return undef()
      }
      if truthy(
          fallback(
            v(!truthy(call(control_keys.val, "has", [prop(e, "code")]))),
            () => {
              then_value(
                then_value(v(same(prop(e, "code"), v("Space"))), () => {
                  v(
                    !same(
                      prop(global_value("document"), "activeElement"),
                      prop(global_value("document"), "body"),
                    ),
                  )
                }),
                () => {
                  v(
                    !same(
                      prop(global_value("document"), "activeElement"),
                      invoke(node.val, [v("enable")]),
                    ),
                  )
                },
              )
            },
          ),
        ) {
        return undef()
      }
      call(e, "preventDefault", []) |> ignore
      if truthy(v(!truthy(prop(e, "repeat")))) {
        call(keys.val, "add", [prop(e, "code")]) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(global_value("window"), "addEventListener", [
    v("keyup"),
    v((e : V) => call(keys.val, "delete", [prop(e, "code")])),
  ])
  |> ignore
  call(global_value("window"), "addEventListener", [v("blur"), v(neutralize)])
  |> ignore
  call(global_value("document"), "addEventListener", [
    v("visibilitychange"),
    v(() => {
      if truthy(prop(global_value("document"), "hidden")) {
        ({
          capture_epoch.val = combine(capture_epoch.val, v(1))
          capture_epoch.val
        })
        |> ignore
        neutralize() |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  labels.val = obj([
    ("Ready", v("Ready · press and hold enable")),
    ("Enabled", v("Enabled · simulation")),
    ("ViewOnly", v("View only · release and center controls")),
    ("VideoLost", v("Camera feed lost")),
    ("InputLost", v("Controller link lost")),
    ("Paused", v("Paused")),
  ])
  ({
    snapshot.val = call(global_value("JSON"), "parse", [
      call(prop(api_bindings, "dependency_0"), "observe", [invoke(now.val, [])]),
    ])
    snapshot.val
  })
  |> ignore
  tick() |> ignore
  call(global_value("window"), "setInterval", [v(tick), v(33)]) |> ignore
  obj([])
}
