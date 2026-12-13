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
  spread,
  coalesce,
  then_value,
  optional_method,
  optional_lookup,
  wait,
  promise,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let element : Ref[V] = Ref(undef())

///|
fn update_text(id : V, value : V) -> V {
  let node : V = invoke(element.val, [id])
  if truthy(v(!same(prop(node, "textContent"), value))) {
    put(node, "textContent", value) |> ignore
  }
  undef()
}

///|
let preview : Ref[V] = Ref(undef())

///|
let camera : Ref[V] = Ref(undef())

///|
let camera_context : Ref[V] = Ref(undef())

///|
let xr_canvas : Ref[V] = Ref(undef())

///|
let xr_context : Ref[V] = Ref(undef())

///|
let enter : Ref[V] = Ref(undef())

///|
let test_button : Ref[V] = Ref(undef())

///|
let session : Ref[V] = Ref(undef())

///|
let test_pressed : Ref[V] = Ref(undef())

///|
let received : Ref[V] = Ref(undef())

///|
let camera_state : Ref[V] = Ref(undef())

///|
let xr_revision : Ref[V] = Ref(undef())

///|
let frame_revision : Ref[V] = Ref(undef())

///|
let displayed_revision : Ref[V] = Ref(undef())

///|
let hud : Ref[V] = Ref(undef())

///|
let stop_camera : Ref[V] = Ref(undef())

///|
fn camera_request(path : V, signal : V, read : V) -> V {
  promise(() => {
    let request : V = @host.checked(() => {
      make(global_value("AbortController"), [])
    })
    let cancel : V = v(() => call(request, "abort", []))
    @host.checked(() => {
      call(signal, "addEventListener", [
        v("abort"),
        cancel,
        obj([("once", v(true))]),
      ])
    })
    |> ignore
    let deadline : V = @host.checked(() => {
      invoke(global_value("setTimeout"), [cancel, v(1500)])
    })
    let attempted = wrap_async(() => {
      if truthy(prop(signal, "aborted")) {
        @host.checked(() => invoke(cancel, [])) |> ignore
      }
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          path,
          obj([("cache", v("no-store")), ("signal", prop(request, "signal"))]),
        ])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(make(global_value("Error"), [v("Camera offline")]))
      }
      return wait(() => invoke(read, [response]))
    })
    @host.checked(() => invoke(global_value("clearTimeout"), [deadline]))
    |> ignore
    @host.checked(() => {
      call(signal, "removeEventListener", [v("abort"), cancel])
    })
    |> ignore
    match attempted {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
fn disconnect_test_input() -> V {
  ({
    test_pressed.val = v(false)
    test_pressed.val
  })
  |> ignore
  call(test_button.val, "setAttribute", [v("aria-pressed"), v("false")])
  |> ignore
  put(test_button.val, "textContent", v("Enable preview input")) |> ignore
  call(preview.val, "reset", []) |> ignore
  undef()
}

///|
fn set_camera_state(state : V) -> V {
  ({
    camera_state.val = state
    camera_state.val
  })
  |> ignore
  let message : V = invoke(element.val, [v("camera-message")])
  put(message, "hidden", v(same(state, v("Live")))) |> ignore
  update_text(
    v("camera-message"),
    if truthy(v(same(state, v("Connecting")))) {
      v("Connecting to the camera…")
    } else {
      v("Waiting for the D455 camera feed.")
    },
  )
  |> ignore
  update_text(v("camera-status"), state) |> ignore
  undef()
}

///|
fn poll_camera(signal : V) -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let blob : V = wait(() => {
        camera_request(
          v("/snapshot.jpg"),
          signal,
          v((response : V) => call(response, "blob", [])),
        )
      })
      let image : V = wait(() => {
        invoke(global_value("createImageBitmap"), [blob])
      })
      let attempted = wrap_async(() => {
        if truthy(prop(signal, "aborted")) {
          return undef()
        }
        @host.checked(() => {
          call(camera_context.val, "drawImage", [
            image,
            v(0),
            v(0),
            prop(camera.val, "width"),
            prop(camera.val, "height"),
          ])
        })
        |> ignore
        @host.checked(() => {
          received.val = call(global_value("performance"), "now", [])
          received.val
        })
        |> ignore
        @host.checked(() => {
          frame_revision.val = combine(frame_revision.val, v(1))
          frame_revision.val
        })
        |> ignore
        @host.checked(() => set_camera_state(v("Live"))) |> ignore
        fallthrough
      })
      @host.checked(() => call(image, "close", [])) |> ignore
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => return @host.reject(thrown)
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        ignore(thrown)
        if truthy(prop(signal, "aborted")) {
          return undef()
        }
        @host.checked(() => set_camera_state(v("Camera offline"))) |> ignore
        @host.checked(() => update_text(v("camera-detail"), v(""))) |> ignore
      }
    }
    if truthy(v(!truthy(prop(signal, "aborted")))) {
      @host.checked(() => {
        invoke(global_value("setTimeout"), [
          v(() => poll_camera(signal)),
          if truthy(v(same(camera_state.val, v("Live")))) {
            v(55)
          } else {
            v(750)
          },
        ])
      })
      |> ignore
    }
    undef()
  })
}

///|
fn poll_status(signal : V) -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let status : V = wait(() => {
        camera_request(
          v("/status"),
          signal,
          v((response : V) => call(response, "json", [])),
        )
      })
      if truthy(
          then_value(
            then_value(v(!truthy(prop(signal, "aborted"))), () => {
              v(same(camera_state.val, v("Live")))
            }),
            () => prop(status, "live"),
          ),
        ) {
        @host.checked(() => {
          update_text(
            v("camera-detail"),
            v(
              "Source " +
              string(prop(status, "fps")) +
              " fps · frame age " +
              string(prop(status, "frame_age_ms")) +
              " ms",
            ),
          )
        })
        |> ignore
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        ignore(thrown)
        if truthy(v(!truthy(prop(signal, "aborted")))) {
          @host.checked(() => update_text(v("camera-detail"), v(""))) |> ignore
        }
      }
    }
    if truthy(v(!truthy(prop(signal, "aborted")))) {
      @host.checked(() => {
        invoke(global_value("setTimeout"), [
          v(() => poll_status(signal)),
          v(1000),
        ])
      })
      |> ignore
    }
    undef()
  })
}

///|
fn start_camera() -> V {
  optional_method(stop_camera.val, "abort", []) |> ignore
  ({
    stop_camera.val = make(global_value("AbortController"), [])
    stop_camera.val
  })
  |> ignore
  poll_camera(prop(stop_camera.val, "signal")) |> ignore
  poll_status(prop(stop_camera.val, "signal")) |> ignore
  undef()
}

///|
fn readout() -> V {
  let group_3219 : V = call(prop(preview.val, "position"), "map", [
    v((ticks : V) => {
      call(
        v(
          number(ticks) /
          number(prop(prop(api_bindings, "dependency_0"), "ticksPerDegree")),
        ),
        "toFixed",
        [v(1)],
      )
    }),
  ])
  let pan : V = opt(group_3219, "0")
  let tilt : V = opt(group_3219, "1")
  update_text(v("pan"), v(string(pan) + "°")) |> ignore
  update_text(v("tilt"), v(string(tilt) + "°")) |> ignore
  update_text(
    v("tracking-status"),
    if truthy(prop(preview.val, "active")) {
      v("Following head pose")
    } else {
      v("Holding")
    },
  )
  |> ignore
  return v("Pan " + string(pan) + "°    Tilt " + string(tilt) + "°")
}

///|
fn update_xr_texture(live : V, text : V, tracking : V) -> V {
  let next_hud : V = v(
    "Simulation   ·   " + string(text) + "   ·   " + string(tracking),
  )
  let revision : V = if truthy(live) { frame_revision.val } else { v(-2.0) }
  if truthy(
      then_value(v(same(next_hud, hud.val)), () => {
        v(same(revision, displayed_revision.val))
      }),
    ) {
    return undef()
  }
  ({
    hud.val = next_hud
    hud.val
  })
  |> ignore
  ({
    displayed_revision.val = revision
    displayed_revision.val
  })
  |> ignore
  put(xr_context.val, "fillStyle", v("#101317")) |> ignore
  call(xr_context.val, "fillRect", [v(0), v(0), v(640), v(500)]) |> ignore
  if truthy(live) {
    call(xr_context.val, "drawImage", [camera.val, v(16), v(6), v(608), v(456)])
    |> ignore
  } else {
    put(xr_context.val, "font", v("24px system-ui")) |> ignore
    put(xr_context.val, "fillStyle", v("#f1f5f8")) |> ignore
    call(xr_context.val, "fillText", [
      v("Waiting for D455 video"),
      v(24),
      v(238),
    ])
    |> ignore
  }
  put(xr_context.val, "font", v("17px system-ui")) |> ignore
  put(xr_context.val, "fillStyle", v("#a8dbc8")) |> ignore
  call(xr_context.val, "fillText", [hud.val, v(16), v(486), v(608)]) |> ignore
  ({
    xr_revision.val = combine(xr_revision.val, v(1))
    xr_revision.val
  })
  |> ignore
  undef()
}

///|
fn check_xr() -> V {
  promise(() => {
    if truthy(v(!truthy(prop(global_value("window"), "isSecureContext")))) {
      @host.checked(() => {
        update_text(
          v("xr-status"),
          v("Open this page over trusted HTTPS on PICO 4."),
        )
      })
      |> ignore
      return undef()
    }
    let attempted = wrap_async(() => {
      if truthy(
          wait(() => {
            optional_method(
              prop(global_value("navigator"), "xr"),
              "isSessionSupported",
              [v("immersive-vr")],
            )
          }),
        ) {
        @host.checked(() => put(enter.val, "disabled", v(false))) |> ignore
        @host.checked(() => {
          update_text(v("xr-status"), v("Ready for immersive VR."))
        })
        |> ignore
        return undef()
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        ignore(thrown)
        @host.checked(() => {
          update_text(
            v("xr-status"),
            v(
              "VR support could not be checked. Reopen the page in PICO Browser.",
            ),
          )
        })
        |> ignore
        return undef()
      }
    }
    @host.checked(() => {
      update_text(
        v("xr-status"),
        v("Immersive VR is unavailable in this browser."),
      )
    })
    |> ignore
    undef()
  })
}

///|
fn desktop_frame(now : V) -> V {
  if truthy(
      then_value(v(!truthy(session.val)), () => {
        v(!truthy(prop(global_value("document"), "hidden")))
      }),
    ) {
    call(preview.val, "update", [
      now,
      invoke(prop(prop(api_bindings, "dependency_0"), "testOrientation"), [
        prop(invoke(element.val, [v("yaw")]), "valueAsNumber"),
        prop(invoke(element.val, [v("pitch")]), "valueAsNumber"),
      ]),
      test_pressed.val,
    ])
    |> ignore
    readout() |> ignore
  }
  invoke(global_value("requestAnimationFrame"), [v(desktop_frame)]) |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    element.val = v((id : V) => {
      call(global_value("document"), "getElementById", [id])
    })
    preview.val = make(
      prop(prop(api_bindings, "dependency_0"), "NeckPreview"),
      [],
    )
    camera.val = invoke(element.val, [v("camera")])
    camera_context.val = call(camera.val, "getContext", [
      v("2d"),
      obj([("alpha", v(false))]),
    ])
    xr_canvas.val = call(global_value("document"), "createElement", [
      v("canvas"),
    ])
    put(xr_canvas.val, "width", v(640)) |> ignore
    put(xr_canvas.val, "height", v(500)) |> ignore
    xr_context.val = call(xr_canvas.val, "getContext", [
      v("2d"),
      obj([("alpha", v(false))]),
    ])
    enter.val = invoke(element.val, [v("enter")])
    test_button.val = invoke(element.val, [v("test-clutch")])
    session.val = absent
    test_pressed.val = v(false)
    received.val = v(-number(global_value("Infinity")))
    camera_state.val = v("Connecting")
    xr_revision.val = v(0)
    frame_revision.val = v(0)
    displayed_revision.val = v(-1.0)
    hud.val = v("")
    call(test_button.val, "addEventListener", [
      v("click"),
      v(() => {
        ({
          test_pressed.val = v(!truthy(test_pressed.val))
          test_pressed.val
        })
        |> ignore
        call(test_button.val, "setAttribute", [
          v("aria-pressed"),
          invoke(global_value("String"), [test_pressed.val]),
        ])
        |> ignore
        put(
          test_button.val,
          "textContent",
          if truthy(test_pressed.val) {
            v("Release preview input")
          } else {
            v("Enable preview input")
          },
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
    call(enter.val, "addEventListener", [
      v("click"),
      v(() => {
        promise(() => {
          @host.checked(() => put(enter.val, "disabled", v(true))) |> ignore
          @host.checked(() => disconnect_test_input()) |> ignore
          let mut renderer : V = undef()
          let mut problem : V = undef()
          let attempted = wrap_async(() => {
            let active : V = wait(() => {
              call(prop(global_value("navigator"), "xr"), "requestSession", [
                v("immersive-vr"),
                obj([("requiredFeatures", sequence([v("local")]))]),
              ])
            })
            @host.checked(() => {
              session.val = active
              session.val
            })
            |> ignore
            @host.checked(() => put(test_button.val, "disabled", v(true)))
            |> ignore
            @host.checked(() => {
              call(active, "addEventListener", [
                v("end"),
                v(() => {
                  optional_method(renderer, "dispose", []) |> ignore
                  ({
                    session.val = absent
                    session.val
                  })
                  |> ignore
                  put(test_button.val, "disabled", v(false)) |> ignore
                  disconnect_test_input() |> ignore
                  put(enter.val, "disabled", v(false)) |> ignore
                  update_text(
                    v("xr-status"),
                    coalesce(problem, () => {
                      v("VR session ended. Select Enter VR to start again.")
                    }),
                  )
                  |> ignore
                  undef()
                }),
                obj([("once", v(true))]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(active, "addEventListener", [
                v("visibilitychange"),
                v(() => call(preview.val, "reset", [])),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(active, "addEventListener", [
                v("inputsourceschange"),
                v(() => call(preview.val, "reset", [])),
              ])
            })
            |> ignore
            let space : V = wait(() => {
              call(active, "requestReferenceSpace", [v("local")])
            })
            @host.checked(() => {
              call(space, "addEventListener", [
                v("reset"),
                v(() => call(preview.val, "reset", [])),
              ])
            })
            |> ignore
            ({
              renderer = wait(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_1"), "createXrView"),
                  [active],
                )
              })
              renderer
            })
            |> ignore
            if truthy(v(!same(session.val, active))) {
              @host.checked(() => call(renderer, "dispose", [])) |> ignore
              return undef()
            }
            @host.checked(() => {
              update_text(v("xr-status"), v("Immersive VR active."))
            })
            |> ignore
            fn frame(time : V, xr_frame : V) -> V {
              let pose : V = call(xr_frame, "getViewerPose", [space])
              let right : V = call(
                sequence(
                  spread([
                    v(
                      call(global_value("Array"), "from", [
                        prop(active, "inputSources"),
                      ]),
                    ),
                  ]).cast(),
                ),
                "find",
                [
                  v((source : V) => {
                    then_value(
                      v(same(prop(source, "handedness"), v("right"))),
                      () => {
                        v(
                          same(
                            opt(prop(source, "gamepad"), "mapping"),
                            v("xr-standard"),
                          ),
                        )
                      },
                    )
                  }),
                ],
              )
              let trigger : V = optional_lookup(
                opt(opt(right, "gamepad"), "buttons"),
                v(0),
              )
              let live : V = then_value(v(same(camera_state.val, v("Live"))), () => {
                v(
                  number(call(global_value("performance"), "now", [])) -
                  number(received.val) <
                  1500.0,
                )
              })
              let tracking : V = then_value(
                then_value(
                  v(same(prop(active, "visibilityState"), v("visible"))),
                  () => pose,
                ),
                () => v(!truthy(prop(pose, "emulatedPosition"))),
              )
              call(preview.val, "update", [
                time,
                if truthy(then_value(tracking, () => live)) {
                  prop(prop(pose, "transform"), "orientation")
                } else {
                  absent
                },
                opt(trigger, "pressed"),
              ])
              |> ignore
              let message : V = if truthy(v(!truthy(live))) {
                v("Camera offline")
              } else if truthy(v(!truthy(tracking))) {
                v("Tracking lost")
              } else if truthy(v(!truthy(trigger))) {
                v("Right controller missing")
              } else if truthy(prop(preview.val, "active")) {
                v("Following")
              } else {
                v("Release, then hold right trigger")
              }
              update_xr_texture(live, readout(), message) |> ignore
              let attempted = wrap_exception(() => {
                call(renderer, "draw", [pose, xr_canvas.val, xr_revision.val])
                |> ignore
                call(active, "requestAnimationFrame", [v(frame)]) |> ignore
                fallthrough
              })
              match attempted {
                Ok(value) => if !same(value, fallthrough) { return value }
                Err(thrown) => {
                  ignore(thrown)
                  ({
                    problem = v(
                      "VR display disconnected. Select Enter VR to retry.",
                    )
                    problem
                  })
                  |> ignore
                  call(preview.val, "reset", []) |> ignore
                  call(call(active, "end", []), "catch", [v(() => undef())])
                  |> ignore
                }
              }
              undef()
            }
            @host.checked(() => {
              call(active, "requestAnimationFrame", [v(frame)])
            })
            |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              let error_value = thrown
              @host.checked(() => {
                problem = v(
                  "Could not enter VR. " + string(prop(error_value, "message")),
                )
                problem
              })
              |> ignore
              if truthy(session.val) {
                wait(() => {
                  call(call(session.val, "end", []), "catch", [v(() => undef())])
                })
                |> ignore
              }
              @host.checked(() => put(enter.val, "disabled", v(false)))
              |> ignore
              @host.checked(() => update_text(v("xr-status"), problem))
              |> ignore
            }
          }
          undef()
        })
      }),
    ])
    |> ignore
    call(global_value("document"), "addEventListener", [
      v("visibilitychange"),
      v(() => {
        if truthy(
            then_value(v(!truthy(session.val)), () => {
              prop(global_value("document"), "hidden")
            }),
          ) {
          disconnect_test_input() |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    call(global_value("window"), "addEventListener", [
      v("pagehide"),
      v(() => {
        disconnect_test_input() |> ignore
        optional_method(stop_camera.val, "abort", []) |> ignore
        optional_method(optional_method(session.val, "end", []), "catch", [
          v(() => undef()),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    call(global_value("window"), "addEventListener", [
      v("pageshow"),
      v((event : V) => {
        if truthy(prop(event, "persisted")) {
          start_camera() |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    start_camera() |> ignore
    check_xr() |> ignore
    invoke(global_value("requestAnimationFrame"), [v(desktop_frame)]) |> ignore
    obj([])
  })
}
