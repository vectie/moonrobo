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
  string,
  number,
  same,
  combine,
  obj,
  sequence,
  fallback,
  then_value,
  optional_method,
  wait,
  promise,
  scalar,
  wrap_async,
  fallthrough,
  absent,
}

///|
let query_node : Ref[V] = Ref(undef())

///|
let canvas : Ref[V] = Ref(undef())

///|
let context : Ref[V] = Ref(undef())

///|
let paused : Ref[V] = Ref(undef())

///|
let active : Ref[V] = Ref(undef())

///|
let generation : Ref[V] = Ref(undef())

///|
let received_at : Ref[V] = Ref(undef())

///|
let controller : Ref[V] = Ref(undef())

///|
let last_sequence : Ref[V] = Ref(undef())

///|
let last_status_at : Ref[V] = Ref(undef())

///|
fn start_stream() -> V {
  promise(() => {
    let token : V = {
      generation.val = combine(generation.val, v(1))
      generation.val
    }
    optional_method(controller.val, "abort", []) |> ignore
    @host.checked(() => {
      controller.val = make(global_value("AbortController"), [])
      controller.val
    })
    |> ignore
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/stream.mjpg"),
          obj([
            ("cache", v("no-store")),
            ("signal", prop(controller.val, "signal")),
          ]),
        ])
      })
      if truthy(
          fallback(v(!truthy(prop(response, "ok"))), () => {
            v(!truthy(prop(response, "body")))
          }),
        ) {
        return @host.reject(
          make(global_value("Error"), [v("Camera stream unavailable")]),
        )
      }
      let reader : V = @host.checked(() => {
        call(prop(response, "body"), "getReader", [])
      })
      let mut bytes : V = @host.checked(() => {
        make(global_value("Uint8Array"), [v(0)])
      })
      while truthy(
              then_value(v(same(token, generation.val)), () => {
                v(!truthy(paused.val))
              }),
            ) {
        let group_911 : V = wait(() => call(reader, "read", []))
        let value : V = prop(group_911, "value")
        let done : V = prop(group_911, "done")
        if truthy(done) {
          break
        }
        let combined : V = @host.checked(() => {
          make(global_value("Uint8Array"), [
            combine(prop(bytes, "length"), prop(value, "length")),
          ])
        })
        @host.checked(() => call(combined, "set", [bytes])) |> ignore
        @host.checked(() => {
          call(combined, "set", [value, prop(bytes, "length")])
        })
        |> ignore
        @host.checked(() => {
          bytes = combined
          bytes
        })
        |> ignore
        let mut start : V = v(-1.0)
        let mut end : V = v(-1.0)
        let mut frame : V = absent
        let mut i = v(0)
        while number(i) < scalar(bytes, "length") - 1.0 {
          if truthy(
              then_value(
                then_value(v(number(start) < 0.0), () => {
                  v(same(lookup(bytes, i), v(255)))
                }),
                () => v(same(lookup(bytes, combine(i, v(1))), v(216))),
              ),
            ) {
            @host.checked(() => {
              start = i
              start
            })
            |> ignore
          }
          if truthy(
              then_value(
                then_value(v(number(start) >= 0.0), () => {
                  v(same(lookup(bytes, i), v(255)))
                }),
                () => v(same(lookup(bytes, combine(i, v(1))), v(217))),
              ),
            ) {
            @host.checked(() => {
              end = combine(i, v(2))
              end
            })
            |> ignore
            @host.checked(() => {
              frame = call(bytes, "slice", [start, end])
              frame
            })
            |> ignore
            @host.checked(() => {
              start = v(-1.0)
              start
            })
            |> ignore
            i = combine(i, v(1))
          }
          i = combine(i, v(1))
        }
        if truthy(frame) {
          @host.checked(() => {
            bytes = call(bytes, "slice", [end])
            bytes
          })
          |> ignore
          let bitmap : V = wait(() => {
            invoke(global_value("createImageBitmap"), [
              make(global_value("Blob"), [
                sequence([frame]),
                obj([("type", v("image/jpeg"))]),
              ]),
            ])
          })
          if truthy(
              then_value(v(same(token, generation.val)), () => {
                v(!truthy(paused.val))
              }),
            ) {
            @host.checked(() => {
              call(context.val, "drawImage", [
                bitmap,
                v(0),
                v(0),
                v(640),
                v(480),
              ])
            })
            |> ignore
            @host.checked(() => {
              received_at.val = call(global_value("performance"), "now", [])
              received_at.val
            })
            |> ignore
            @host.checked(() => {
              active.val = v(true)
              active.val
            })
            |> ignore
            @host.checked(() => {
              put(invoke(query_node.val, [v("waiting")]), "hidden", v(true))
            })
            |> ignore
          }
          @host.checked(() => call(bitmap, "close", [])) |> ignore
        }
        if truthy(v(scalar(bytes, "length") > 2000000.0)) {
          return @host.reject(
            make(global_value("Error"), [v("Invalid stream frame")]),
          )
        }
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        if truthy(v(!same(prop(error_value, "name"), v("AbortError")))) {
          @host.checked(() => {
            call(global_value("console"), "warn", [
              v("Camera reconnecting:"),
              prop(error_value, "message"),
            ])
          })
          |> ignore
        }
      }
    }
    if truthy(
        then_value(v(same(token, generation.val)), () => v(!truthy(paused.val))),
      ) {
      @host.checked(() => {
        invoke(global_value("setTimeout"), [v(start_stream), v(1000)])
      })
      |> ignore
    }
    undef()
  })
}

///|
fn connection_state(state : V, label : V) -> V {
  put(prop(invoke(query_node.val, [v("status")]), "dataset"), "state", state)
  |> ignore
  put(invoke(query_node.val, [v("status-text")]), "textContent", label)
  |> ignore
  undef()
}

///|
fn health() -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/status"),
          obj([
            ("cache", v("no-store")),
            ("signal", call(global_value("AbortSignal"), "timeout", [v(2000)])),
          ]),
        ])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [v("Status unavailable")]),
        )
      }
      let data : V = wait(() => call(response, "json", []))
      if truthy(v(!same(prop(data, "sequence"), last_sequence.val))) {
        @host.checked(() => {
          last_sequence.val = prop(data, "sequence")
          last_sequence.val
        })
        |> ignore
        @host.checked(() => {
          last_status_at.val = call(global_value("performance"), "now", [])
          last_status_at.val
        })
        |> ignore
      }
      let fresh : V = @host.checked(() => {
        then_value(prop(data, "live"), () => {
          v(
            number(call(global_value("performance"), "now", [])) -
            number(last_status_at.val) <
            2000.0,
          )
        })
      })
      @host.checked(() => {
        put(
          invoke(query_node.val, [v("fps")]),
          "textContent",
          if truthy(fresh) {
            prop(data, "fps")
          } else {
            v("0")
          },
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(query_node.val, [v("age")]),
          "textContent",
          if truthy(v(number(prop(data, "frame_age_ms")) < 0.0)) {
            v("—")
          } else {
            v(string(prop(data, "frame_age_ms")) + " ms")
          },
        )
      })
      |> ignore
      if truthy(paused.val) {
        @host.checked(() => connection_state(v("paused"), v("Paused")))
        |> ignore
      } else if truthy(
          @host.checked(() => {
            then_value(then_value(fresh, () => active.val), () => {
              v(
                number(call(global_value("performance"), "now", [])) -
                number(received_at.val) <
                2000.0,
              )
            })
          }),
        ) {
        @host.checked(() => connection_state(v("live"), v("Live"))) |> ignore
      } else {
        @host.checked(() => {
          connection_state(
            v("connecting"),
            if truthy(active.val) {
              v("Reconnecting")
            } else {
              v("Connecting")
            },
          )
        })
        |> ignore
        @host.checked(() => {
          put(invoke(query_node.val, [v("waiting")]), "hidden", v(false))
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("waiting-title")]),
            "textContent",
            if truthy(active.val) {
              v("Video interrupted")
            } else {
              v("Connecting to the camera")
            },
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("waiting-detail")]),
            "textContent",
            v("Waiting for a live frame from ELF."),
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
        if truthy(v(!truthy(paused.val))) {
          @host.checked(() => connection_state(v("offline"), v("Disconnected")))
          |> ignore
          @host.checked(() => {
            put(invoke(query_node.val, [v("waiting")]), "hidden", v(false))
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(query_node.val, [v("waiting-title")]),
              "textContent",
              v("Connection interrupted"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(query_node.val, [v("waiting-detail")]),
              "textContent",
              v("Reconnecting automatically. Check the ELF connection."),
            )
          })
          |> ignore
        }
        @host.checked(() => {
          put(invoke(query_node.val, [v("fps")]), "textContent", v("—"))
        })
        |> ignore
        @host.checked(() => {
          put(invoke(query_node.val, [v("age")]), "textContent", v("—"))
        })
        |> ignore
      }
    }
    @host.checked(() => invoke(global_value("setTimeout"), [v(health), v(750)]))
    |> ignore
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  promise(() => {
    query_node.val = v((id : V) => {
      call(global_value("document"), "getElementById", [id])
    })
    canvas.val = invoke(query_node.val, [v("video")])
    context.val = call(canvas.val, "getContext", [
      v("2d"),
      obj([("alpha", v(false))]),
    ])
    paused.val = v(false)
    active.val = v(false)
    generation.val = v(0)
    received_at.val = v(0)
    controller.val = absent
    last_sequence.val = v(-1.0)
    last_status_at.val = v(0)
    put(
      invoke(query_node.val, [v("pause")]),
      "onclick",
      v(() => {
        ({
          paused.val = v(!truthy(paused.val))
          paused.val
        })
        |> ignore
        put(
          invoke(query_node.val, [v("paused-label")]),
          "hidden",
          v(!truthy(paused.val)),
        )
        |> ignore
        put(
          invoke(query_node.val, [v("pause-text")]),
          "textContent",
          if truthy(paused.val) {
            v("Resume")
          } else {
            v("Pause")
          },
        )
        |> ignore
        call(invoke(query_node.val, [v("pause-symbol")]), "setAttribute", [
          v("href"),
          if truthy(paused.val) {
            v("#play-icon")
          } else {
            v("#pause-icon")
          },
        ])
        |> ignore
        if truthy(paused.val) {
          ({
            let prior = generation.val
            ({
              generation.val = combine(generation.val, v(1))
              generation.val
            })
            |> ignore
            prior
          })
          |> ignore
          optional_method(controller.val, "abort", []) |> ignore
          connection_state(v("paused"), v("Paused")) |> ignore
        } else {
          start_stream() |> ignore
        }
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("cross")]),
      "onclick",
      v(() => {
        let enabled : V = v(
          !same(
            call(invoke(query_node.val, [v("cross")]), "getAttribute", [
              v("aria-pressed"),
            ]),
            v("true"),
          ),
        )
        call(invoke(query_node.val, [v("cross")]), "setAttribute", [
          v("aria-pressed"),
          invoke(global_value("String"), [enabled]),
        ])
        |> ignore
        call(
          prop(invoke(query_node.val, [v("crosshair")]), "classList"),
          "toggle",
          [v("visible"), enabled],
        )
        |> ignore
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("snapshot")]),
      "onclick",
      v(() => {
        if truthy(v(!truthy(active.val))) {
          put(
            invoke(query_node.val, [v("notice")]),
            "textContent",
            v("Wait for a camera frame before taking a snapshot."),
          )
          |> ignore
          return undef()
        }
        call(canvas.val, "toBlob", [
          v((blob : V) => {
            if truthy(v(!truthy(blob))) {
              return undef()
            }
            let url : V = call(global_value("URL"), "createObjectURL", [blob])
            let link : V = call(global_value("document"), "createElement", [
              v("a"),
            ])
            put(link, "href", url) |> ignore
            put(
              link,
              "download",
              v(
                "e1-camera-" +
                string(
                  call(
                    call(make(global_value("Date"), []), "toISOString", []),
                    "replace",
                    [make(global_value("RegExp"), [v("[:.]"), v("g")]), v("-")],
                  ),
                ) +
                ".jpg",
              ),
            )
            |> ignore
            call(link, "click", []) |> ignore
            invoke(global_value("setTimeout"), [
              v(() => call(global_value("URL"), "revokeObjectURL", [url])),
              v(1000),
            ])
            |> ignore
            put(
              invoke(query_node.val, [v("notice")]),
              "textContent",
              v("Snapshot saved."),
            )
            |> ignore
            undef()
          }),
          v("image/jpeg"),
          v(0.94),
        ])
        |> ignore
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("fullscreen")]),
      "onclick",
      v(() => {
        promise(() => {
          let attempted = wrap_async(() => {
            if truthy(prop(global_value("document"), "fullscreenElement")) {
              wait(() => call(global_value("document"), "exitFullscreen", []))
              |> ignore
            } else {
              wait(() => {
                call(
                  invoke(query_node.val, [v("viewer")]),
                  "requestFullscreen",
                  [],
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
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("notice")]),
                  "textContent",
                  v("Fullscreen is unavailable in this browser."),
                )
              })
              |> ignore
            }
          }
          undef()
        })
      }),
    )
    |> ignore
    call(global_value("window"), "addEventListener", [
      v("pagehide"),
      v(() => {
        ({
          let prior = generation.val
          ({
            generation.val = combine(generation.val, v(1))
            generation.val
          })
          |> ignore
          prior
        })
        |> ignore
        optional_method(controller.val, "abort", []) |> ignore
        undef()
      }),
    ])
    |> ignore
    start_stream() |> ignore
    health() |> ignore
    obj([])
  })
}
