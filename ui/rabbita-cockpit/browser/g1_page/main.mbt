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
  optional_method,
  optional_lookup,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let query_node : Ref[V] = Ref(undef())

///|
let status : Ref[V] = Ref(undef())

///|
let url : Ref[V] = Ref(undef())

///|
fn get_value(address : V, arg_1 : V, signal : V) -> V {
  promise(() => {
    let type_value : V = default_value(arg_1, () => v("json"))
    let response : V = wait(() => {
      invoke(global_value("fetch"), [address, obj([("signal", signal)])])
    })
    if truthy(v(!truthy(prop(response, "ok")))) {
      return @host.reject(
        invoke(global_value("Error"), [
          combine(
            combine(combine(v("HTTP "), prop(response, "status")), v(" for ")),
            prop(make(global_value("URL"), [prop(response, "url")]), "pathname"),
          ),
        ]),
      )
    }
    return @host.checked(() => call(response, string(type_value), []))
  })
}

///|
let panel : Ref[V] = Ref(undef())

///|
let lab : Ref[V] = Ref(undef())

///|
let viewer : Ref[V] = Ref(undef())

///|
let catalog : Ref[V] = Ref(undef())

///|
let kernel : Ref[V] = Ref(undef())

///|
let api : Ref[V] = Ref(undef())

///|
let launch : Ref[V] = Ref(undef())

///|
let busy : Ref[V] = Ref(undef())

///|
let ticket : Ref[V] = Ref(undef())

///|
let playing : Ref[V] = Ref(undef())

///|
let last : Ref[V] = Ref(undef())

///|
let debt : Ref[V] = Ref(undef())

///|
let chosen : Ref[V] = Ref(undef())

///|
let frame_request : Ref[V] = Ref(undef())

///|
let resume_at : Ref[V] = Ref(undef())

///|
let deck : Ref[V] = Ref(undef())

///|
let bag : Ref[V] = Ref(undef())

///|
let experiment_id : Ref[V] = Ref(undef())

///|
let in_view : Ref[V] = Ref(undef())

///|
let animation_frame : Ref[V] = Ref(undef())

///|
let packs : Ref[V] = Ref(undef())

///|
let clips : Ref[V] = Ref(undef())

///|
fn play(on : V) -> V {
  ({
    playing.val = on
    playing.val
  })
  |> ignore
  ({
    last.val = {
      debt.val = v(0)
      debt.val
    }
    last.val
  })
  |> ignore
  ({
    resume_at.val = v(0)
    resume_at.val
  })
  |> ignore
  put(
    invoke(query_node.val, [v("play")]),
    "textContent",
    if truthy(on) {
      v("Ⅱ")
    } else {
      v("▶")
    },
  )
  |> ignore
  call(invoke(query_node.val, [v("play")]), "setAttribute", [
    v("aria-label"),
    if truthy(on) {
      v("Pause simulation")
    } else {
      v("Play simulation")
    },
  ])
  |> ignore
  undef()
}

///|
fn telemetry() -> V {
  put(
    invoke(query_node.val, [v("step-count")]),
    "textContent",
    combine(
      combine(
        v("Step "),
        call(prop(lab.val, "i"), "toLocaleString", [v("en-US")]),
      ),
      v(" since reset"),
    ),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("clock")]),
    "textContent",
    combine(
      combine(
        combine(
          call(v(number(prop(lab.val, "i")) * 0.02), "toFixed", [v(2)]),
          v(" / "),
        ),
        call(
          v((scalar(prop(lab.val, "clip"), "length") - 1.0) * 0.02),
          "toFixed",
          [v(2)],
        ),
      ),
      v(" s"),
    ),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("drift")]),
    "textContent",
    if truthy(prop(lab.val, "prediction")) {
      combine(
        combine(
          v("Δ root "),
          call(v(100.0 * number(prop(lab.val, "drift"))), "toFixed", [v(1)]),
        ),
        v(" cm"),
      )
    } else {
      v("Prediction off")
    },
  )
  |> ignore
  undef()
}

///|
fn advance() -> V {
  call(lab.val, "step", []) |> ignore
  if truthy(prop(lab.val, "end")) {
    let repeat : V = then_value(playing.val, () => {
      prop(invoke(query_node.val, [v("repeat")]), "checked")
    })
    play(v(false)) |> ignore
    if truthy(repeat) {
      ({
        resume_at.val = combine(
          call(global_value("performance"), "now", []),
          v(1300),
        )
        resume_at.val
      })
      |> ignore
    }
    invoke(status.val, [
      combine(
        combine(prop(lab.val, "end"), v(" · frame ")),
        prop(lab.val, "i"),
      ),
    ])
    |> ignore
  }
  undef()
}

///|
fn animate(time : V) -> V {
  if truthy(
      then_value(
        then_value(
          then_value(
            then_value(resume_at.val, () => {
              v(number(time) >= number(resume_at.val))
            }),
            () => v(!truthy(prop(global_value("document"), "hidden"))),
          ),
          () => in_view.val,
        ),
        () => v(!truthy(busy.val)),
      ),
    ) {
    ({
      resume_at.val = v(0)
      resume_at.val
    })
    |> ignore
    if truthy(prop(deck.val, "length")) {
      ({
        chosen.val = next_in_folder()
        chosen.val
      })
      |> ignore
    }
    call(change(undef()), "catch", [
      v((e : V) => invoke(status.val, [prop(e, "message")])),
    ])
    |> ignore
  }
  if truthy(
      then_value(
        then_value(then_value(playing.val, () => v(!truthy(busy.val))), () => {
          v(!truthy(prop(global_value("document"), "hidden")))
        }),
        () => in_view.val,
      ),
    ) {
    if truthy(last.val) {
      ({
        debt.val = call(global_value("Math"), "min", [
          v(0.06),
          combine(debt.val, v((number(time) - number(last.val)) / 1000.0)),
        ])
        debt.val
      })
      |> ignore
    }
    ({
      last.val = time
      last.val
    })
    |> ignore
    let attempted = wrap_exception(() => {
      while truthy(then_value(v(number(debt.val) >= 0.02), () => playing.val)) {
        ({
          debt.val = v(number(debt.val) - number(v(0.02)))
          debt.val
        })
        |> ignore
        advance() |> ignore
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let e = thrown
        play(v(false)) |> ignore
        invoke(status.val, [prop(e, "message")]) |> ignore
      }
    }
  } else {
    ({
      last.val = v(0)
      last.val
    })
    |> ignore
  }
  if truthy(
      then_value(
        then_value(then_value(lab.val, () => v(!truthy(busy.val))), () => {
          v(!truthy(prop(global_value("document"), "hidden")))
        }),
        () => in_view.val,
      ),
    ) {
    call(viewer.val, "update", [lab.val]) |> ignore
    telemetry() |> ignore
  }
  ({
    animation_frame.val = invoke(global_value("requestAnimationFrame"), [
      v(animate),
    ])
    animation_frame.val
  })
  |> ignore
  undef()
}

///|
fn pack(tag : V) -> V {
  promise(() => {
    if truthy(@host.checked(() => v(!truthy(call(packs.val, "has", [tag]))))) {
      let work : V = invoke(
        v(() => {
          promise(() => {
            let meta : V = wait(() => {
              get_value(
                invoke(url.val, [combine(tag, v("/model.json"))]),
                undef(),
                undef(),
              )
            })
            let bytes : V = wait(() => {
              get_value(
                invoke(url.val, [combine(tag, v("/weights.f32"))]),
                v("arrayBuffer"),
                undef(),
              )
            })
            return @host.checked(() => {
              call(api.val, "modelFromBytes", [meta, bytes, kernel.val])
            })
          })
        }),
        [],
      )
      @host.checked(() => call(packs.val, "set", [tag, work])) |> ignore
      @host.checked(() => {
        call(work, "catch", [v(() => call(packs.val, "delete", [tag]))])
      })
      |> ignore
    }
    return @host.checked(() => call(packs.val, "get", [tag]))
  })
}

///|
fn motion(idx : V, signal : V) -> V {
  promise(() => {
    if truthy(@host.checked(() => call(clips.val, "has", [idx]))) {
      return @host.checked(() => call(clips.val, "get", [idx]))
    }
    let info : V = @host.checked(() => {
      call(prop(catalog.val, "clips"), "find", [
        v((c : V) => v(same(prop(c, "index"), idx))),
      ])
    })
    if truthy(v(!truthy(info))) {
      return @host.reject(invoke(global_value("Error"), [v("Unknown motion")]))
    }
    let buf : V = wait(() => {
      get_value(invoke(url.val, [prop(info, "url")]), v("arrayBuffer"), signal)
    })
    if truthy(
        {
          let condition = v(
            !same(
              prop(buf, "byteLength"),
              v(number(prop(info, "frames")) * 608.0),
            ),
          )
          if truthy(condition) {
            condition
          } else {
            v(
              !same(
                wait(() => call(api.val, "digest", [buf])),
                prop(info, "sha256"),
              ),
            )
          }
        },
      ) {
      return @host.reject(
        invoke(global_value("Error"), [v("Reference checksum mismatch")]),
      )
    }
    @host.checked(() => call(signal, "throwIfAborted", [])) |> ignore
    let data : V = @host.checked(() => make(global_value("Float64Array"), [buf]))
    let window : V = @host.checked(() => make(global_value("Map"), []))
    let clip : V = @host.checked(() => {
      make(global_value("Proxy"), [
        obj([("length", prop(info, "frames"))]),
        obj([
          (
            "get",
            v((target : V, key : V) => {
              if truthy(
                  fallback(v(!same(v(type_name(key)), v("string"))), () => {
                    v(
                      !truthy(
                        call(
                          make(global_value("RegExp"), [v("^\\d+$"), v("")]),
                          "test",
                          [key],
                        ),
                      ),
                    )
                  }),
                ) {
                return lookup(target, key)
              }
              let i : V = invoke(global_value("Number"), [key])
              if truthy(v(number(i) >= number(prop(info, "frames")))) {
                return undef()
              }
              if truthy(v(!truthy(call(window, "has", [i])))) {
                if truthy(v(number(prop(window, "size")) >= 24.0)) {
                  call(window, "delete", [
                    prop(call(call(window, "keys", []), "next", []), "value"),
                  ])
                  |> ignore
                }
                call(window, "set", [
                  i,
                  call(api.val, "frame", [
                    call(data, "subarray", [
                      v(number(i) * 76.0),
                      v(number(combine(i, v(1))) * 76.0),
                    ]),
                  ]),
                ])
                |> ignore
              }
              return call(window, "get", [i])
            }),
          ),
        ]),
      ])
    })
    if truthy(v(number(prop(clips.val, "size")) >= 2.0)) {
      @host.checked(() => {
        call(clips.val, "delete", [
          prop(call(call(clips.val, "keys", []), "next", []), "value"),
        ])
      })
      |> ignore
    }
    @host.checked(() => call(clips.val, "set", [idx, clip])) |> ignore
    return clip
  })
}

///|
fn change(arg_0 : V) -> V {
  promise(() => {
    let auto : V = default_value(arg_0, () => v(true))
    let token : V = {
      ticket.val = combine(ticket.val, v(1))
      ticket.val
    }
    optional_method(frame_request.val, "abort", []) |> ignore
    @host.checked(() => {
      frame_request.val = make(global_value("AbortController"), [])
      frame_request.val
    })
    |> ignore
    @host.checked(() => {
      busy.val = v(true)
      busy.val
    })
    |> ignore
    @host.checked(() => play(v(false))) |> ignore
    @host.checked(() => invoke(status.val, [v("Loading motion…")])) |> ignore
    {
      defer (if truthy(v(same(token, ticket.val))) {
        @host.checked(() => {
          busy.val = v(false)
          busy.val
        })
        |> ignore
      })
      let attempted = wrap_async(() => {
        let group_4167 : V = wait(() => {
          call(global_value("Promise"), "all", [
            sequence([
              pack(prop(invoke(query_node.val, [v("policy")]), "value")),
              motion(chosen.val, prop(frame_request.val, "signal")),
            ]),
          ])
        })
        let policy : V = opt(group_4167, "0")
        let clip : V = opt(group_4167, "1")
        if truthy(v(!same(token, ticket.val))) {
          return undef()
        }
        @host.checked(() => put(lab.val, "policy", policy)) |> ignore
        @host.checked(() => call(lab.val, "reset", [clip])) |> ignore
        @host.checked(() => {
          call(lab.val, "setFriction", [
            invoke(global_value("Number"), [
              prop(invoke(query_node.val, [v("mu")]), "value"),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(
            lab.val,
            "noise",
            invoke(global_value("Number"), [
              prop(invoke(query_node.val, [v("noise")]), "value"),
            ]),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            lab.val,
            "power",
            prop(invoke(query_node.val, [v("power")]), "checked"),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            lab.val,
            "prediction",
            prop(invoke(query_node.val, [v("prediction")]), "checked"),
          )
        })
        |> ignore
        if truthy(v(!same(prop(viewer.val, "clipIndex"), chosen.val))) {
          @host.checked(() => call(viewer.val, "frameClip", [lab.val]))
          |> ignore
          @host.checked(() => put(viewer.val, "clipIndex", chosen.val))
          |> ignore
        }
        if truthy(v(same(experiment_id.val, v("push")))) {
          @host.checked(() => call(lab.val, "push", [])) |> ignore
        }
        @host.checked(() => title()) |> ignore
        @host.checked(() => call(viewer.val, "update", [lab.val])) |> ignore
        @host.checked(() => telemetry()) |> ignore
        @host.checked(() => invoke(status.val, [v("")])) |> ignore
        @host.checked(() => play(auto)) |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let e = thrown
          if truthy(v(same(token, ticket.val))) {
            return @host.reject(e)
          }
        }
      }
    }
    undef()
  })
}

///|
fn init_value() -> V {
  promise(() => {
    @host.checked(() => {
      put(invoke(query_node.val, [v("start")]), "disabled", v(true))
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("start")]),
        "textContent",
        v("Opening lab…"),
      )
    })
    |> ignore
    @host.checked(() => {
      invoke(status.val, [v("Loading G1 model and physics…")])
    })
    |> ignore
    let group_5031 : V = wait(() => {
      call(global_value("Promise"), "all", [
        sequence([
          invoke(prop(api_bindings, "load_0"), []),
          invoke(prop(api_bindings, "load_1"), []),
          invoke(prop(api_bindings, "load_2"), []),
          invoke(prop(api_bindings, "load_3"), []),
          invoke(prop(api_bindings, "load_4"), []),
          get_value(invoke(url.val, [v("manifest.json")]), undef(), undef()),
        ]),
      ])
    })
    let math : V = opt(group_5031, "0")
    let dense : V = opt(group_5031, "1")
    let backend : V = opt(group_5031, "2")
    let sim : V = opt(group_5031, "3")
    let view : V = opt(group_5031, "4")
    let manifest : V = opt(group_5031, "5")
    @host.checked(() => {
      api.val = math
      api.val
    })
    |> ignore
    @host.checked(() => {
      catalog.val = manifest
      catalog.val
    })
    |> ignore
    ({
      kernel.val = {
        let pending_item = call(global_value("WebAssembly"), "compile", [
          wait(() => {
            get_value(prop(dense, "default"), v("arrayBuffer"), undef())
          }),
        ])
        wait(() => pending_item)
      }
      kernel.val
    })
    |> ignore
    let group_5401 : V = wait(() => {
      call(global_value("Promise"), "all", [
        sequence([
          pack(v("final")),
          get_value(invoke(url.val, [v("scene.xml")]), v("text"), undef()),
        ]),
      ])
    })
    let policy : V = opt(group_5401, "0")
    let xml : V = opt(group_5401, "1")
    if truthy(
        v(
          !same(
            wait(() => {
              call(api.val, "digest", [
                call(make(global_value("TextEncoder"), []), "encode", [xml]),
              ])
            }),
            prop(prop(policy, "meta"), "sceneSha256"),
          ),
        ),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [v("Wrong G1 scene or engine")]),
      )
    }
    let dynamics : V = @host.checked(() => call(backend, "dynamics", [xml]))
    let meshes : V = @host.checked(() => make(global_value("Map"), []))
    let files : V = @host.checked(() => {
      sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              make(global_value("Set"), [
                sequence(
                  spread([
                    v(
                      call(global_value("Array"), "from", [
                        prop(dynamics, "meshes"),
                      ]),
                    ),
                    v(
                      call(global_value("Array"), "from", [
                        prop(dynamics, "colliders"),
                      ]),
                    ),
                  ]).cast(),
                ),
              ]),
            ]),
          ),
        ]).cast(),
      )
    })
    if truthy(
        @host.checked(() => {
          v(
            !truthy(
              call(files, "every", [
                v((file : V) => {
                  call(prop(manifest, "meshes"), "includes", [file])
                }),
              ]),
            ),
          )
        }),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [v("G1 mesh catalog mismatch")]),
      )
    }
    for i = v(0)
        truthy(v(number(i) < scalar(files, "length")))
        i = combine(i, v(5)) {
      ({
        let pending_item = call(global_value("Promise"), "all", [
          call(call(files, "slice", [i, combine(i, v(5))]), "map", [
            v((name : V) => {
              promise(() => {
                call(meshes, "set", [
                  name,
                  make(global_value("Uint8Array"), [
                    wait(() => {
                      get_value(
                        invoke(url.val, [name]),
                        v("arrayBuffer"),
                        undef(),
                      )
                    }),
                  ]),
                ])
              })
            }),
          ]),
        ])
        wait(() => pending_item)
      })
      |> ignore
    }
    @host.checked(() => call(dynamics, "attach", [meshes])) |> ignore
    let model : V = @host.checked(() => {
      call(backend, "visuals", [dynamics, meshes])
    })
    @host.checked(() => {
      lab.val = make(prop(sim, "Simulation"), [dynamics, policy, policy])
      lab.val
    })
    |> ignore
    @host.checked(() => {
      viewer.val = make(prop(view, "Viewer"), [
        invoke(query_node.val, [v("scene")]),
        model,
        v((x : V, y : V) => call(lab.val, "push", [x, y])),
        obj([("lane", selected_lane.val)]),
      ])
      viewer.val
    })
    |> ignore
    @host.checked(() => {
      put(viewer.val, "overlay", merge([obj([]), overlays.val, obj([])]))
    })
    |> ignore
    @host.checked(() => call(picker.val, "setClips", [prop(manifest, "clips")]))
    |> ignore
    if truthy(v(same(chosen.val, absent))) {
      let q : V = @host.checked(() => {
        call(
          make(global_value("URLSearchParams"), [
            prop(global_value("location"), "search"),
          ]),
          "get",
          [v("motion")],
        )
      })
      @host.checked(() => {
        chosen.val = if truthy(
            then_value(v(!same(q, absent)), () => {
              call(prop(manifest, "clips"), "some", [
                v((c : V) => {
                  v(same(prop(c, "index"), invoke(global_value("Number"), [q])))
                }),
              ])
            }),
          ) {
          invoke(global_value("Number"), [q])
        } else {
          coalesce(
            opt(
              call(prop(manifest, "clips"), "find", [
                v((c : V) => v(same(prop(c, "label"), v("frog jump")))),
              ]),
              "index",
            ),
            () => v(7040),
          )
        }
        chosen.val
      })
      |> ignore
    }
    wait(() => {
      change(
        v(
          !truthy(
            prop(
              call(global_value("window"), "matchMedia", [
                v("(prefers-reduced-motion: reduce)"),
              ]),
              "matches",
            ),
          ),
        ),
      )
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("poster")]), "hidden", v(true))
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("legend")]), "hidden", v(false))
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("settings")]), "disabled", v(false))
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("settings")]), "hidden", v(false))
    })
    |> ignore
    @host.checked(() => {
      animation_frame.val = invoke(global_value("requestAnimationFrame"), [
        v(animate),
      ])
      animation_frame.val
    })
    |> ignore
    undef()
  })
}

///|
fn release_lab() -> V {
  invoke(global_value("cancelAnimationFrame"), [animation_frame.val]) |> ignore
  play(v(false)) |> ignore
  optional_method(viewer.val, "dispose", []) |> ignore
  optional_method(lab.val, "dispose", []) |> ignore
  ({
    viewer.val = {
      lab.val = {
        launch.val = absent
        launch.val
      }
      lab.val
    }
    viewer.val
  })
  |> ignore
  call(packs.val, "clear", []) |> ignore
  call(clips.val, "clear", []) |> ignore
  put(invoke(query_node.val, [v("legend")]), "hidden", v(true)) |> ignore
  put(invoke(query_node.val, [v("settings")]), "disabled", v(true)) |> ignore
  put(invoke(query_node.val, [v("settings")]), "hidden", v(true)) |> ignore
  popup(absent) |> ignore
  call(picker.val, "clearSearch", []) |> ignore
  ({
    deck.val = sequence([])
    deck.val
  })
  |> ignore
  ({
    bag.val = sequence([])
    bag.val
  })
  |> ignore
  put(invoke(query_node.val, [v("clock")]), "textContent", v("0.00 s"))
  |> ignore
  put(invoke(query_node.val, [v("drift")]), "textContent", v("Δ root —"))
  |> ignore
  put(invoke(query_node.val, [v("start")]), "disabled", v(false)) |> ignore
  put(invoke(query_node.val, [v("poster")]), "hidden", v(false)) |> ignore
  undef()
}

///|
fn start() -> V {
  return {
    launch.val = fallback(launch.val, () => {
      call(init_value(), "catch", [
        v((e : V) => {
          release_lab() |> ignore
          put(
            invoke(query_node.val, [v("start")]),
            "textContent",
            v("Retry simulation"),
          )
          |> ignore
          put(invoke(query_node.val, [v("start")]), "disabled", v(false))
          |> ignore
          invoke(status.val, [
            combine(v("Local demo unavailable · "), prop(e, "message")),
          ])
          |> ignore
          return throw_value(e)
        }),
      ])
    })
    launch.val
  }
}

///|
fn table() -> V {
  let term : V = call(
    prop(invoke(query_node.val, [v("search")]), "value"),
    "toLowerCase",
    [],
  )
  let mode : V = prop(invoke(query_node.val, [v("filter")]), "value")
  let rows : V = call(prop(panel.val, "per_clip"), "filter", [
    v((r : V) => {
      then_value(
        call(call(prop(r, "clip"), "toLowerCase", []), "includes", [term]),
        () => {
          fallback(v(same(mode, v("all"))), () => {
            v(same(v(same(mode, v("fail"))), prop(r, "final_failed")))
          })
        },
      )
    }),
  ])
  put(
    invoke(query_node.val, [v("count")]),
    "textContent",
    combine(
      combine(
        combine(prop(rows, "length"), v(" of ")),
        prop(prop(panel.val, "per_clip"), "length"),
      ),
      v(" panel motions"),
    ),
  )
  |> ignore
  call(
    invoke(query_node.val, [v("rows")]),
    "replaceChildren",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(rows, "map", [
            v((r : V) => {
              let tr : V = call(global_value("document"), "createElement", [
                v("tr"),
              ])
              let cell : V = v((s : V) => {
                let td : V = call(global_value("document"), "createElement", [
                  v("td"),
                ])
                put(td, "textContent", s) |> ignore
                call(tr, "append", [td]) |> ignore
                return td
              })
              let c : V = invoke(cell, [
                call(call(prop(r, "clip"), "split", [v("/")]), "at", [v(-1.0)]),
              ])
              let s : V = call(global_value("document"), "createElement", [
                v("small"),
              ])
              put(
                s,
                "textContent",
                if truthy(prop(r, "final_failed")) {
                  v("Early termination")
                } else {
                  v("Completed")
                },
              )
              |> ignore
              put(
                s,
                "className",
                if truthy(prop(r, "final_failed")) {
                  v("fail")
                } else {
                  v("pass")
                },
              )
              |> ignore
              call(c, "append", [s]) |> ignore
              invoke(cell, [call(prop(r, "early_return"), "toFixed", [v(4)])])
              |> ignore
              invoke(cell, [call(prop(r, "final_return"), "toFixed", [v(4)])])
              |> ignore
              invoke(cell, [
                combine(
                  combine(prop(r, "final_steps"), v(" / ")),
                  prop(r, "expected_steps"),
                ),
              ])
              |> ignore
              let btn : V = call(global_value("document"), "createElement", [
                v("button"),
              ])
              put(btn, "textContent", v("Try ↗")) |> ignore
              call(btn, "setAttribute", [
                v("aria-label"),
                combine(v("Try "), prop(r, "clip")),
              ])
              |> ignore
              call(invoke(cell, [v("")]), "append", [btn]) |> ignore
              put(
                btn,
                "onclick",
                v(() => {
                  promise(() => {
                    @host.checked(() => {
                      chosen.val = prop(r, "index")
                      chosen.val
                    })
                    |> ignore
                    @host.checked(() => {
                      put(global_value("location"), "hash", v("lab"))
                    })
                    |> ignore
                    let attempted = wrap_async(() => {
                      wait(() => start()) |> ignore
                      @host.checked(() => {
                        deck.val = sequence([])
                        deck.val
                      })
                      |> ignore
                      @host.checked(() => {
                        bag.val = sequence([])
                        bag.val
                      })
                      |> ignore
                      wait(() => run_experiment(v("nominal"), undef()))
                      |> ignore
                      fallthrough
                    })
                    match attempted {
                      Ok(value) => if !same(value, fallthrough) { return value }
                      Err(thrown) => {
                        let e = thrown
                        @host.checked(() => {
                          invoke(status.val, [prop(e, "message")])
                        })
                        |> ignore
                      }
                    }
                    undef()
                  })
                }),
              )
              |> ignore
              return tr
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  |> ignore
  undef()
}

///|
let films : Ref[V] = Ref(undef())

///|
let selected_lane : Ref[V] = Ref(undef())

///|
let initial_layers : Ref[V] = Ref(undef())

///|
let overlays : Ref[V] = Ref(undef())

///|
fn sync_view() -> V {
  let split : V = prop(invoke(query_node.val, [v("split-view")]), "checked")
  let world : V = prop(invoke(query_node.val, [v("prediction")]), "checked")
  ({
    selected_lane.val = if truthy(split) {
      v("all")
    } else if truthy(world) {
      v("world")
    } else {
      v("physics")
    }
    selected_lane.val
  })
  |> ignore
  if truthy(viewer.val) {
    put(viewer.val, "lane", selected_lane.val) |> ignore
    put(viewer.val, "overlay", merge([obj([]), overlays.val, obj([])]))
    |> ignore
    call(viewer.val, "update", [lab.val]) |> ignore
  }
  for
    b in entries(
      call(global_value("document"), "querySelectorAll", [v("[data-lane]")]),
    ) {
    let k : V = prop(prop(b, "dataset"), "lane")
    let prediction_ghost : V = then_value(
      then_value(world, () => prop(overlays.val, "physics")),
      () => v(!truthy(split)),
    )
    put(
      prop(b, "dataset"),
      "style",
      if truthy(split) {
        v("split")
      } else if truthy(
          then_value(v(same(k, v("world"))), () => prediction_ghost),
        ) {
        v("ghost")
      } else {
        v("normal")
      },
    )
    |> ignore
    put(
      b,
      "title",
      if truthy(split) {
        v("Side-by-side view")
      } else {
        lookup(
          obj([
            (
              "world",
              if truthy(prediction_ghost) {
                v("Predicted pose · translucent blue")
              } else {
                v("Predicted pose · solid")
              },
            ),
            ("goal", v("Reference pose · translucent gray (G)")),
            ("physics", v("MoonPhys pose · solid (S)")),
          ]),
          k,
        )
      },
    )
    |> ignore
    put(
      b,
      "disabled",
      then_value(
        then_value(v(same(k, v("physics"))), () => v(!truthy(world))),
        () => v(!truthy(split)),
      ),
    )
    |> ignore
    call(b, "setAttribute", [
      v("aria-pressed"),
      invoke(global_value("String"), [
        if truthy(v(same(k, v("world")))) {
          world
        } else {
          fallback(fallback(split, () => lookup(overlays.val, k)), () => {
            then_value(v(!truthy(world)), () => v(same(k, v("physics"))))
          })
        },
      ]),
    ])
    |> ignore
  }
  undef()
}

///|
fn popup(which : V) -> V {
  for
    element_14253 in entries(
      sequence([
        sequence([v("motions-drawer"), v("motions-open")]),
        sequence([v("lab-options"), v("options-open")]),
      ]),
    ) {
    let group_14253 : V = element_14253
    let id : V = opt(group_14253, "0")
    let toggle : V = opt(group_14253, "1")
    let open_value : V = v(same(id, which))
    put(invoke(query_node.val, [id]), "hidden", v(!truthy(open_value)))
    |> ignore
    call(invoke(query_node.val, [toggle]), "setAttribute", [
      v("aria-expanded"),
      invoke(global_value("String"), [open_value]),
    ])
    |> ignore
  }
  undef()
}

///|
fn title() -> V {
  let c : V = call(prop(catalog.val, "clips"), "find", [
    v((c : V) => v(same(prop(c, "index"), chosen.val))),
  ])
  if truthy(v(!truthy(c))) {
    return undef()
  }
  let group : V = call(global_value("document"), "createElement", [v("span")])
  put(group, "textContent", combine(prop(c, "group"), v(" · "))) |> ignore
  call(invoke(query_node.val, [v("motion-title")]), "replaceChildren", [
    group,
    call(global_value("document"), "createTextNode", [prop(c, "label")]),
  ])
  |> ignore
  put(
    invoke(query_node.val, [v("motions-open")]),
    "title",
    combine(
      combine(prop(c, "name"), v(" · ")),
      prop(
        lookup(
          prop(invoke(query_node.val, [v("policy")]), "selectedOptions"),
          v(0),
        ),
        "textContent",
      ),
    ),
  )
  |> ignore
  call(picker.val, "select", [chosen.val]) |> ignore
  undef()
}

///|
fn next_in_folder() -> V {
  if truthy(v(!truthy(prop(bag.val, "length")))) {
    ({
      bag.val = sequence(
        spread([v(call(global_value("Array"), "from", [deck.val]))]).cast(),
      )
      bag.val
    })
    |> ignore
    for i = v(scalar(bag.val, "length") - 1.0)
        truthy(v(number(i) > 0.0))
        i = v(number(i) - 1.0) {
      let j : V = call(global_value("Math"), "floor", [
        v(
          number(call(global_value("Math"), "random", [])) *
          number(combine(i, v(1))),
        ),
      ])
      ({
        let assigned = sequence([lookup(bag.val, j), lookup(bag.val, i)])
        put(bag.val, string(i), prop(assigned, "0")) |> ignore
        put(bag.val, string(j), prop(assigned, "1")) |> ignore
        assigned
      })
      |> ignore
    }
    if truthy(
        then_value(v(scalar(bag.val, "length") > 1.0), () => {
          v(same(call(bag.val, "at", [v(-1.0)]), chosen.val))
        }),
      ) {
      ({
        let assigned = sequence([
          call(bag.val, "at", [v(-1.0)]),
          lookup(bag.val, v(0)),
        ])
        put(bag.val, string(v(0)), prop(assigned, "0")) |> ignore
        put(
          bag.val,
          string(v(scalar(bag.val, "length") - 1.0)),
          prop(assigned, "1"),
        )
        |> ignore
        assigned
      })
      |> ignore
    }
  }
  return call(bag.val, "pop", [])
}

///|
fn run_experiment(id : V, arg_1 : V) -> V {
  promise(() => {
    let compare : V = default_value(arg_1, () => v(false))
    @host.checked(() => {
      experiment_id.val = id
      experiment_id.val
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("policy")]),
        "value",
        if truthy(v(same(id, v("early")))) {
          v("early")
        } else {
          v("final")
        },
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("power")]),
        "checked",
        v(!same(id, v("off"))),
      )
    })
    |> ignore
    @host.checked(() => {
      put(invoke(query_node.val, [v("prediction")]), "checked", v(true))
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("mu")]),
        "value",
        if truthy(v(same(id, v("slip")))) {
          v(0.2)
        } else {
          v(1)
        },
      )
    })
    |> ignore
    @host.checked(() => call(invoke(query_node.val, [v("mu")]), "oninput", []))
    |> ignore
    @host.checked(() => {
      put(
        invoke(query_node.val, [v("noise")]),
        "value",
        if truthy(v(same(id, v("noise")))) {
          v(0.12)
        } else {
          v(0)
        },
      )
    })
    |> ignore
    @host.checked(() => {
      call(invoke(query_node.val, [v("noise")]), "oninput", [])
    })
    |> ignore
    if truthy(compare) {
      @host.checked(() => put(overlays.val, "physics", v(true))) |> ignore
    }
    @host.checked(() => {
      put(invoke(query_node.val, [v("split-view")]), "checked", v(false))
    })
    |> ignore
    @host.checked(() => sync_view()) |> ignore
    wait(() => change(undef())) |> ignore
    @host.checked(() => {
      invoke(status.val, [
        fallback(
          optional_lookup(
            call(
              prop(prop(api_bindings, "dependency_0"), "experiments"),
              "find",
              [
                v((arg_0 : V) => {
                  let group_16956 : V = arg_0
                  let k : V = opt(group_16956, "0")
                  v(same(k, id))
                }),
              ],
            ),
            v(1),
          ),
          () => v(""),
        ),
      ])
    })
    |> ignore
    undef()
  })
}

///|
let picker : Ref[V] = Ref(undef())

///|
let compact : Ref[V] = Ref(undef())

///|
let conditions : Ref[V] = Ref(undef())

///|
let mobile_conditions : Ref[V] = Ref(undef())

///|
fn fit_conditions() -> V {
  for el in entries(conditions.val) {
    if truthy(prop(compact.val, "matches")) {
      call(mobile_conditions.val, "append", [el]) |> ignore
    } else {
      call(invoke(query_node.val, [v("motions-open")]), "before", [el])
      |> ignore
    }
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    query_node.val = v((id : V) => {
      call(global_value("document"), "getElementById", [id])
    })
    status.val = v((text : V) => {
      put(invoke(query_node.val, [v("stage-info")]), "textContent", text)
      |> ignore
      undef()
    })
    url.val = v((key : V) => {
      make(global_value("URL"), [
        combine(v("g1-data/"), key),
        prop(global_value("document"), "baseURI"),
      ])
    })
    busy.val = v(false)
    ticket.val = v(0)
    playing.val = v(false)
    last.val = v(0)
    debt.val = v(0)
    chosen.val = absent
    resume_at.val = v(0)
    deck.val = sequence([])
    bag.val = sequence([])
    experiment_id.val = v("nominal")
    in_view.val = v(true)
    animation_frame.val = v(0)
    call(
      make(global_value("IntersectionObserver"), [
        v((entries_value : V) => {
          ({
            in_view.val = prop(lookup(entries_value, v(0)), "isIntersecting")
            in_view.val
          })
          |> ignore
          if truthy(v(!truthy(in_view.val))) {
            ({
              last.val = {
                debt.val = v(0)
                debt.val
              }
              last.val
            })
            |> ignore
          }
          undef()
        }),
      ]),
      "observe",
      [invoke(query_node.val, [v("stage")])],
    )
    |> ignore
    packs.val = make(global_value("Map"), [])
    clips.val = make(global_value("Map"), [])
    put(
      invoke(query_node.val, [v("start")]),
      "onclick",
      v(() => call(start(), "catch", [v(() => undef())])),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("stop-lab")]),
      "onclick",
      v(() => {
        if truthy(busy.val) {
          return undef()
        }
        release_lab() |> ignore
        put(
          invoke(query_node.val, [v("start")]),
          "textContent",
          v("Start the demo ▶"),
        )
        |> ignore
        invoke(status.val, [v("")]) |> ignore
        call(invoke(query_node.val, [v("start")]), "focus", []) |> ignore
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("policy")]),
      "onchange",
      v(() => {
        ({
          experiment_id.val = v("custom")
          experiment_id.val
        })
        |> ignore
        call(change(undef()), "catch", [
          v((e : V) => invoke(status.val, [prop(e, "message")])),
        ])
        |> ignore
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("mu")]),
      "oninput",
      v(() => {
        let v_value : V = invoke(global_value("Number"), [
          prop(invoke(query_node.val, [v("mu")]), "value"),
        ])
        let pct : V = call(global_value("Math"), "round", [
          v((number(v_value) - 0.1) / 1.8 * 100.0),
        ])
        put(
          invoke(query_node.val, [v("mu-out")]),
          "value",
          combine(pct, v("%")),
        )
        |> ignore
        put(
          invoke(query_node.val, [v("mu-out")]),
          "title",
          combine(v("Friction coefficient "), call(v_value, "toFixed", [v(2)])),
        )
        |> ignore
        call(prop(invoke(query_node.val, [v("mu")]), "style"), "setProperty", [
          v("--fill"),
          combine(pct, v("%")),
        ])
        |> ignore
        call(invoke(query_node.val, [v("mu")]), "setAttribute", [
          v("aria-valuetext"),
          combine(
            combine(pct, v("%, coefficient ")),
            call(v_value, "toFixed", [v(2)]),
          ),
        ])
        |> ignore
        optional_method(lab.val, "setFriction", [v_value]) |> ignore
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("noise")]),
      "oninput",
      v(() => {
        let v_value : V = invoke(global_value("Number"), [
          prop(invoke(query_node.val, [v("noise")]), "value"),
        ])
        put(
          invoke(query_node.val, [v("noise-out")]),
          "value",
          call(v_value, "toFixed", [v(2)]),
        )
        |> ignore
        call(
          prop(invoke(query_node.val, [v("noise")]), "style"),
          "setProperty",
          [v("--fill"), combine(v(100.0 * number(v_value) / 0.25), v("%"))],
        )
        |> ignore
        if truthy(lab.val) {
          put(lab.val, "noise", v_value) |> ignore
        }
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("prediction")]),
      "onchange",
      v(() => {
        if truthy(lab.val) {
          put(
            lab.val,
            "prediction",
            prop(invoke(query_node.val, [v("prediction")]), "checked"),
          )
          |> ignore
          put(lab.val, "tick", v(0)) |> ignore
          sync_view() |> ignore
        }
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("power")]),
      "onchange",
      v(() => {
        if truthy(lab.val) {
          put(
            lab.val,
            "power",
            prop(invoke(query_node.val, [v("power")]), "checked"),
          )
          |> ignore
        }
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("reset")]),
      "onclick",
      v(() => {
        call(change(undef()), "catch", [
          v((e : V) => invoke(status.val, [prop(e, "message")])),
        ])
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("push")]),
      "onclick",
      v(() => {
        if truthy(
            then_value(then_value(lab.val, () => v(!truthy(busy.val))), () => {
              v(!truthy(prop(lab.val, "end")))
            }),
          ) {
          call(lab.val, "push", []) |> ignore
          invoke(status.val, [v("100 N push · 0.1 s")]) |> ignore
          play(v(true)) |> ignore
        }
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("play")]),
      "onclick",
      v(() => {
        if truthy(fallback(v(!truthy(lab.val)), () => busy.val)) {
          return undef()
        }
        if truthy(prop(lab.val, "end")) {
          call(change(undef()), "catch", [
            v((e : V) => invoke(status.val, [prop(e, "message")])),
          ])
          |> ignore
          return undef()
        }
        play(v(!truthy(playing.val))) |> ignore
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("step")]),
      "onclick",
      v(() => {
        if truthy(
            fallback(fallback(v(!truthy(lab.val)), () => busy.val), () => {
              prop(lab.val, "end")
            }),
          ) {
          return undef()
        }
        play(v(false)) |> ignore
        let attempted = wrap_exception(() => {
          advance() |> ignore
          call(viewer.val, "update", [lab.val]) |> ignore
          telemetry() |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            let e = thrown
            invoke(status.val, [prop(e, "message")]) |> ignore
          }
        }
        undef()
      }),
    )
    |> ignore
    for
      b in entries(
        call(global_value("document"), "querySelectorAll", [v("[data-preset]")]),
      ) {
      put(
        b,
        "onclick",
        v(() => {
          promise(() => {
            @host.checked(() => put(global_value("location"), "hash", v("lab")))
            |> ignore
            let attempted = wrap_async(() => {
              wait(() => start()) |> ignore
              wait(() => {
                run_experiment(prop(prop(b, "dataset"), "preset"), v(true))
              })
              |> ignore
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let e = thrown
                @host.checked(() => invoke(status.val, [prop(e, "message")]))
                |> ignore
              }
            }
            undef()
          })
        }),
      )
      |> ignore
    }
    put(
      invoke(query_node.val, [v("search")]),
      "oninput",
      v(() => then_value(panel.val, () => table())),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("filter")]),
      "onchange",
      v(() => then_value(panel.val, () => table())),
    )
    |> ignore
    call(
      call(
        get_value(
          make(global_value("URL"), [
            v("g1/panel.json"),
            prop(global_value("document"), "baseURI"),
          ]),
          undef(),
          undef(),
        ),
        "then",
        [
          v((value : V) => {
            ({
              panel.val = value
              panel.val
            })
            |> ignore
            invoke(prop(prop(api_bindings, "dependency_1"), "drawReturns"), [
              prop(panel.val, "per_clip"),
            ])
            |> ignore
            table() |> ignore
            undef()
          }),
        ],
      ),
      "catch",
      [
        v((e : V) => {
          put(
            invoke(query_node.val, [v("count")]),
            "textContent",
            prop(e, "message"),
          )
          |> ignore
          undef()
        }),
      ],
    )
    |> ignore
    films.val = obj([
      (
        "jog",
        sequence([
          v("Sideways jog · iteration 14,000"),
          v(
            "The simulated robot reaches frame 167 of 167. Green is the reference, ivory is MuJoCo, and copper is the learned prediction.",
          ),
        ]),
      ),
      (
        "early",
        sequence([
          v("Sideways jog · iteration 4"),
          v(
            "The same reference triggers early termination at frame 41 in browser physics.",
          ),
        ]),
      ),
      (
        "turn",
        sequence([
          v("360° turn · iteration 14,000"),
          v(
            "The browser rollout terminates at frame 207 of 518. The recorded APIC evaluation reaches frame 237.",
          ),
        ]),
      ),
    ])
    for
      b in entries(
        call(global_value("document"), "querySelectorAll", [v("[data-film]")]),
      ) {
      put(
        b,
        "onclick",
        v(() => {
          let key : V = prop(prop(b, "dataset"), "film")
          let v_value : V = invoke(query_node.val, [v("film")])
          call(v_value, "pause", []) |> ignore
          put(v_value, "poster", combine(combine(v("./g1/"), key), v(".webp")))
          |> ignore
          put(v_value, "src", combine(combine(v("./g1/"), key), v(".mp4")))
          |> ignore
          call(v_value, "load", []) |> ignore
          put(
            invoke(query_node.val, [v("film-title")]),
            "textContent",
            lookup(lookup(films.val, key), v(0)),
          )
          |> ignore
          put(
            invoke(query_node.val, [v("film-detail")]),
            "textContent",
            lookup(lookup(films.val, key), v(1)),
          )
          |> ignore
          for
            other in entries(
              call(global_value("document"), "querySelectorAll", [
                v("[data-film]"),
              ]),
            ) {
            call(other, "setAttribute", [
              v("aria-pressed"),
              invoke(global_value("String"), [v(same(other, b))]),
            ])
            |> ignore
          }
          call(call(v_value, "play", []), "catch", [v(() => undef())]) |> ignore
          undef()
        }),
      )
      |> ignore
    }
    selected_lane.val = v("world")
    initial_layers.val = coalesce(
      optional_method(
        call(
          make(global_value("URLSearchParams"), [
            prop(global_value("location"), "search"),
          ]),
          "get",
          [v("overlay")],
        ),
        "split",
        [v(",")],
      ),
      () => sequence([v("moonphys")]),
    )
    overlays.val = obj([
      ("goal", call(initial_layers.val, "includes", [v("goal")])),
      (
        "physics",
        fallback(call(initial_layers.val, "includes", [v("moonphys")]), () => {
          call(initial_layers.val, "includes", [v("mujoco")])
        }),
      ),
    ])
    for
      b in entries(
        call(global_value("document"), "querySelectorAll", [v("[data-lane]")]),
      ) {
      put(
        b,
        "onclick",
        v(() => {
          if truthy(v(!truthy(lab.val))) {
            return undef()
          }
          let k : V = prop(prop(b, "dataset"), "lane")
          if truthy(v(same(k, v("world")))) {
            put(invoke(query_node.val, [v("prediction")]), "checked", v(true))
            |> ignore
            if truthy(v(!truthy(prop(lab.val, "prediction")))) {
              put(lab.val, "tick", v(0)) |> ignore
            }
            put(lab.val, "prediction", v(true)) |> ignore
            put(overlays.val, "goal", put(overlays.val, "physics", v(false)))
            |> ignore
          } else {
            put(overlays.val, string(k), v(!truthy(lookup(overlays.val, k))))
            |> ignore
          }
          put(invoke(query_node.val, [v("split-view")]), "checked", v(false))
          |> ignore
          sync_view() |> ignore
          undef()
        }),
      )
      |> ignore
    }
    put(invoke(query_node.val, [v("split-view")]), "onchange", v(sync_view))
    |> ignore
    put(
      invoke(query_node.val, [v("repeat")]),
      "onchange",
      v(() => {
        if truthy(
            v(!truthy(prop(invoke(query_node.val, [v("repeat")]), "checked"))),
          ) {
          ({
            resume_at.val = v(0)
            resume_at.val
          })
          |> ignore
        }
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("motions-open")]),
      "onclick",
      v(() => {
        let open_value : V = prop(
          invoke(query_node.val, [v("motions-drawer")]),
          "hidden",
        )
        popup(if truthy(open_value) { v("motions-drawer") } else { absent })
        |> ignore
        if truthy(open_value) {
          call(invoke(query_node.val, [v("motion-search")]), "focus", [
            obj([("preventScroll", v(true))]),
          ])
          |> ignore
        }
        undef()
      }),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("options-open")]),
      "onclick",
      v(() => {
        popup(
          if truthy(prop(invoke(query_node.val, [v("lab-options")]), "hidden")) {
            v("lab-options")
          } else {
            absent
          },
        )
      }),
    )
    |> ignore
    call(global_value("document"), "addEventListener", [
      v("pointerdown"),
      v((e : V) => {
        if truthy(
            v(
              !truthy(
                call(prop(e, "target"), "closest", [
                  v(".drawer,#motions-open,#options-open,.dock label"),
                ]),
              ),
            ),
          ) {
          popup(absent) |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    call(global_value("document"), "addEventListener", [
      v("keydown"),
      v((e : V) => {
        if truthy(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(v(!truthy(lab.val)), () => {
                        v(!truthy(in_view.val))
                      }),
                      () => prop(global_value("document"), "hidden"),
                    ),
                    () => prop(e, "repeat"),
                  ),
                  () => prop(e, "metaKey"),
                ),
                () => prop(e, "ctrlKey"),
              ),
              () => prop(e, "altKey"),
            ),
          ) {
          return undef()
        }
        if truthy(v(same(prop(e, "key"), v("Escape")))) {
          let toggle : V = if truthy(
              v(
                !truthy(
                  prop(invoke(query_node.val, [v("motions-drawer")]), "hidden"),
                ),
              ),
            ) {
            v("motions-open")
          } else if truthy(
              v(
                !truthy(
                  prop(invoke(query_node.val, [v("lab-options")]), "hidden"),
                ),
              ),
            ) {
            v("options-open")
          } else {
            absent
          }
          if truthy(toggle) {
            popup(absent) |> ignore
            call(invoke(query_node.val, [toggle]), "focus", []) |> ignore
          }
          return undef()
        }
        if truthy(
            call(prop(e, "target"), "closest", [
              v("input,select,textarea,button,a,summary,[contenteditable]"),
            ]),
          ) {
          return undef()
        }
        let btn : V = lookup(
          obj([("r", v("reset")), ("p", v("power")), (" ", v("play"))]),
          call(prop(e, "key"), "toLowerCase", []),
        )
        if truthy(btn) {
          call(e, "preventDefault", []) |> ignore
          call(invoke(query_node.val, [btn]), "click", []) |> ignore
        }
        if truthy(
            fallback(v(same(prop(e, "key"), v("g"))), () => {
              v(same(prop(e, "key"), v("s")))
            }),
          ) {
          call(
            call(global_value("document"), "querySelector", [
              combine(
                combine(
                  v("[data-lane=\""),
                  if truthy(v(same(prop(e, "key"), v("g")))) {
                    v("goal")
                  } else {
                    v("physics")
                  },
                ),
                v("\"]"),
              ),
            ]),
            "click",
            [],
          )
          |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    picker.val = invoke(
      prop(prop(api_bindings, "dependency_0"), "motionPicker"),
      [
        obj([
          ("list", invoke(query_node.val, [v("motion-folders")])),
          ("search", invoke(query_node.val, [v("motion-search")])),
          ("summary", invoke(query_node.val, [v("library-size")])),
          (
            "choose",
            v((i : V) => {
              ({
                chosen.val = i
                chosen.val
              })
              |> ignore
              ({
                deck.val = sequence([])
                deck.val
              })
              |> ignore
              ({
                bag.val = sequence([])
                bag.val
              })
              |> ignore
              call(change(undef()), "catch", [
                v((e : V) => invoke(status.val, [prop(e, "message")])),
              ])
              |> ignore
              undef()
            }),
          ),
          (
            "shuffle",
            v((matches : V) => {
              ({
                deck.val = call(matches, "map", [v((c : V) => prop(c, "index"))])
                deck.val
              })
              |> ignore
              ({
                bag.val = sequence([])
                bag.val
              })
              |> ignore
              ({
                chosen.val = next_in_folder()
                chosen.val
              })
              |> ignore
              put(invoke(query_node.val, [v("repeat")]), "checked", v(true))
              |> ignore
              call(change(undef()), "catch", [
                v((e : V) => invoke(status.val, [prop(e, "message")])),
              ])
              |> ignore
              undef()
            }),
          ),
          (
            "experiment",
            v((id : V) => {
              popup(absent) |> ignore
              call(run_experiment(id, undef()), "catch", [
                v((e : V) => invoke(status.val, [prop(e, "message")])),
              ])
              |> ignore
              undef()
            }),
          ),
          ("settings", v(() => popup(v("lab-options")))),
        ]),
      ],
    )
    compact.val = invoke(global_value("matchMedia"), [v("(max-width:800px)")])
    conditions.val = call(sequence([v("power"), v("noise"), v("mu")]), "map", [
      v((id : V) => call(invoke(query_node.val, [id]), "closest", [v("label")])),
    ])
    mobile_conditions.val = call(global_value("document"), "createElement", [
      v("div"),
    ])
    put(mobile_conditions.val, "className", v("mobile-conditions")) |> ignore
    call(invoke(query_node.val, [v("lab-options")]), "prepend", [
      mobile_conditions.val,
    ])
    |> ignore
    call(compact.val, "addEventListener", [v("change"), v(fit_conditions)])
    |> ignore
    fit_conditions() |> ignore
    sync_view() |> ignore
    if truthy(prop(prop(api_bindings, "dependency_1"), "standalone")) {
      call(start(), "catch", [v(() => undef())]) |> ignore
    }
    obj([])
  })
}
