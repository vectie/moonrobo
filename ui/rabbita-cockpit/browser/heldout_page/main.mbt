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
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  wait,
  promise,
  scalar,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let el : Ref[V] = Ref(undef())

///|
let name_of : Ref[V] = Ref(undef())

///|
let units : Ref[V] = Ref(undef())

///|
let base : Ref[V] = Ref(undef())

///|
let picker : Ref[V] = Ref(undef())

///|
let slider : Ref[V] = Ref(undef())

///|
let play : Ref[V] = Ref(undef())

///|
let panel : Ref[V] = Ref(undef())

///|
let active : Ref[V] = Ref(undef())

///|
let viewers : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let timeline_step : Ref[V] = Ref(undef())

///|
let shown_step : Ref[V] = Ref(undef())

///|
let playing : Ref[V] = Ref(undef())

///|
let previous_time : Ref[V] = Ref(undef())

///|
let resume_on_select : Ref[V] = Ref(undef())

///|
let stage : Ref[V] = Ref(undef())

///|
let variant : Ref[V] = Ref(undef())

///|
let guarded : Ref[V] = Ref(undef())

///|
let fine_tuned : Ref[V] = Ref(undef())

///|
let e1_directory : Ref[V] = Ref(undef())

///|
fn read(path : V, arg_1 : V, signal : V) -> V {
  promise(() => {
    let type_value : V = default_value(arg_1, () => v("json"))
    let response : V = wait(() => {
      invoke(global_value("fetch"), [
        make(global_value("URL"), [path, base.val]),
        obj([("signal", signal)]),
      ])
    })
    if truthy(v(!truthy(prop(response, "ok")))) {
      return @host.reject(
        invoke(global_value("Error"), [combine(v("Could not load "), path)]),
      )
    }
    return @host.checked(() => call(response, string(type_value), []))
  })
}

///|
fn create_viewers() -> V {
  promise(() => {
    let group_1191 : V = {
      let pending_item = call(global_value("Promise"), "all", [
        sequence([
          invoke(
            v(() => {
              promise(() => {
                let source : V = v((name : V, type_value : V) => {
                  read(combine(v("g1-model/"), name), type_value, undef())
                })
                let manifest : V = wait(() => {
                  invoke(source, [v("manifest.json")])
                })
                if truthy(
                    v(
                      !same(
                        prop(manifest, "format"),
                        v("moonrobo.g1-replay-meshes.v1"),
                      ),
                    ),
                  ) {
                  return @host.reject(
                    invoke(global_value("Error"), [v("Unknown G1 model.")]),
                  )
                }
                @host.checked(() => {
                  put(
                    manifest,
                    "robot",
                    obj([
                      (
                        "joints",
                        prop(prop(prop(panel.val, "robots"), "g1"), "joints"),
                      ),
                      (
                        "default_q",
                        call(invoke(global_value("Array"), [v(29)]), "fill", [
                          v(0),
                        ]),
                      ),
                    ]),
                  )
                })
                |> ignore
                return @host.checked(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_0"), "loadReplayAssets"),
                    [manifest, source],
                  )
                })
              })
            }),
            [],
          ),
          invoke(prop(prop(api_bindings, "dependency_0"), "loadAssets"), []),
        ]),
      ])
      wait(() => pending_item)
    }
    let g1 : V = opt(group_1191, "0")
    let e1 : V = opt(group_1191, "1")
    let result_value : V = obj([])
    for
      element_1664 in entries(
        call(prop(prop(api_bindings, "dependency_1"), "robots"), "entries", []),
      ) {
      let group_1664 : V = element_1664
      let i : V = opt(group_1664, "0")
      let key : V = opt(group_1664, "1")
      let assets : V = lookup(sequence([g1, e1]), i)
      if truthy(
          @host.checked(() => {
            fallback(
              v(
                !same(
                  prop(prop(assets, "manifest"), "scene_sha256"),
                  prop(lookup(prop(panel.val, "robots"), key), "scene_sha256"),
                ),
              ),
              () => {
                v(
                  !same(
                    call(global_value("JSON"), "stringify", [
                      prop(prop(prop(assets, "manifest"), "robot"), "joints"),
                    ]),
                    call(global_value("JSON"), "stringify", [
                      prop(lookup(prop(panel.val, "robots"), key), "joints"),
                    ]),
                  ),
                )
              },
            )
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("Model and recording joint layout differ."),
          ]),
        )
      }
      @host.checked(() => {
        put(
          result_value,
          string(key),
          make(prop(prop(api_bindings, "dependency_0"), "E1Viewer"), [
            invoke(el.val, [combine(key, v("-canvas"))]),
            assets,
            obj([
              (
                "visualGroup",
                if truthy(v(same(key, v("g1")))) {
                  v("1")
                } else {
                  absent
                },
              ),
            ]),
          ]),
        )
      })
      |> ignore
      @host.checked(() => {
        put(prop(lookup(result_value, key), "controls"), "enablePan", v(false))
      })
      |> ignore
    }
    let mut syncing : V = v(false)
    for key in entries(prop(prop(api_bindings, "dependency_1"), "robots")) {
      let a : V = lookup(result_value, key)
      let b : V = lookup(
        result_value,
        if truthy(v(same(key, v("g1")))) {
          v("e1")
        } else {
          v("g1")
        },
      )
      @host.checked(() => {
        call(prop(a, "controls"), "addEventListener", [
          v("change"),
          v(() => {
            if truthy(syncing) {
              return undef()
            }
            ({
              syncing = v(true)
              syncing
            })
            |> ignore
            call(
              call(
                call(prop(prop(b, "camera"), "position"), "copy", [
                  prop(prop(a, "camera"), "position"),
                ]),
                "sub",
                [prop(prop(a, "controls"), "target")],
              ),
              "add",
              [prop(prop(b, "controls"), "target")],
            )
            |> ignore
            call(prop(b, "controls"), "update", []) |> ignore
            call(b, "render", []) |> ignore
            ({
              syncing = v(false)
              syncing
            })
            |> ignore
            undef()
          }),
        ])
      })
      |> ignore
    }
    return result_value
  })
}

///|
fn set_playing(on : V) -> V {
  ({
    playing.val = on
    playing.val
  })
  |> ignore
  ({
    previous_time.val = absent
    previous_time.val
  })
  |> ignore
  put(
    play.val,
    "textContent",
    if truthy(on) {
      v("Pause")
    } else if truthy(
        v(
          number(timeline_step.val) >=
          number(
            coalesce(opt(opt(active.val, "clip"), "expected_steps"), () => {
              global_value("Infinity")
            }),
          ),
        ),
      ) {
      v("Replay")
    } else {
      v("Play")
    },
  )
  |> ignore
  undef()
}

///|
fn draw(arg_0 : V) -> V {
  let force : V = default_value(arg_0, () => v(false))
  if truthy(v(!truthy(active.val))) {
    return undef()
  }
  let step : V = call(global_value("Math"), "floor", [timeline_step.val])
  if truthy(then_value(v(!truthy(force)), () => v(same(step, shown_step.val)))) {
    return undef()
  }
  ({
    shown_step.val = step
    shown_step.val
  })
  |> ignore
  let group_2966 : V = active.val
  let clip : V = prop(group_2966, "clip")
  let tracks : V = prop(group_2966, "tracks")
  for key in entries(prop(prop(api_bindings, "dependency_1"), "robots")) {
    let meta : V = lookup(clip, key)
    let actual : V = invoke(
      prop(prop(api_bindings, "dependency_1"), "frameAt"),
      [step, meta],
    )
    let viewer : V = lookup(viewers.val, key)
    call(viewer, "pose", [call(tracks, string(key), [step])]) |> ignore
    let group_3148 : V = prop(prop(viewer, "root"), "position")
    let x : V = prop(group_3148, "x")
    let y : V = prop(group_3148, "y")
    let target : V = prop(prop(viewer, "controls"), "target")
    put(
      prop(prop(viewer, "camera"), "position"),
      "x",
      combine(
        prop(prop(prop(viewer, "camera"), "position"), "x"),
        v(number(x) - scalar(target, "x")),
      ),
    )
    |> ignore
    put(
      prop(prop(viewer, "camera"), "position"),
      "y",
      combine(
        prop(prop(prop(viewer, "camera"), "position"), "y"),
        v(number(y) - scalar(target, "y")),
      ),
    )
    |> ignore
    put(target, "x", x) |> ignore
    put(target, "y", y) |> ignore
    call(viewer, "render", []) |> ignore
    put(
      invoke(el.val, [combine(key, v("-state"))]),
      "textContent",
      if truthy(v(number(step) >= number(prop(meta, "steps")))) {
        if truthy(prop(meta, "completed")) {
          v("Completed")
        } else {
          v("Stopped · final pose")
        }
      } else {
        v("Tracking")
      },
    )
    |> ignore
    put(
      invoke(el.val, [combine(key, v("-step"))]),
      "textContent",
      combine(v("Step "), call(actual, "toLocaleString", [v("en-US")])),
    )
    |> ignore
  }
  put(slider.val, "value", step) |> ignore
  call(slider.val, "setAttribute", [
    v("aria-valuetext"),
    combine(combine(invoke(units.val, [step]), v(" seconds, step ")), step),
  ])
  |> ignore
  put(
    invoke(el.val, [v("clock")]),
    "textContent",
    combine(
      combine(
        combine(invoke(units.val, [step]), v(" / ")),
        invoke(units.val, [prop(clip, "expected_steps")]),
      ),
      v(" s"),
    ),
  )
  |> ignore
  undef()
}

///|
fn seek(step : V) -> V {
  if truthy(v(!truthy(active.val))) {
    return undef()
  }
  ({
    timeline_step.val = call(global_value("Math"), "min", [
      prop(prop(active.val, "clip"), "expected_steps"),
      call(global_value("Math"), "max", [v(0), step]),
    ])
    timeline_step.val
  })
  |> ignore
  set_playing(v(false)) |> ignore
  draw(undef()) |> ignore
  undef()
}

///|
fn tick(now : V) -> V {
  if truthy(
      then_value(then_value(active.val, () => playing.val), () => {
        v(!truthy(prop(global_value("document"), "hidden")))
      }),
    ) {
    if truthy(v(!same(previous_time.val, absent))) {
      ({
        timeline_step.val = call(global_value("Math"), "min", [
          prop(prop(active.val, "clip"), "expected_steps"),
          combine(
            timeline_step.val,
            v(
              (number(now) - number(previous_time.val)) *
              number(prop(panel.val, "control_hz")) *
              number(
                invoke(global_value("Number"), [
                  prop(invoke(el.val, [v("speed")]), "value"),
                ]),
              ) /
              1000.0,
            ),
          ),
        ])
        timeline_step.val
      })
      |> ignore
    }
    ({
      previous_time.val = now
      previous_time.val
    })
    |> ignore
    draw(undef()) |> ignore
    if truthy(
        v(
          number(timeline_step.val) >=
          number(prop(prop(active.val, "clip"), "expected_steps")),
        ),
      ) {
      set_playing(v(false)) |> ignore
    }
  }
  invoke(global_value("requestAnimationFrame"), [v(tick)]) |> ignore
  undef()
}

///|
fn render_outcomes(clip : V) -> V {
  call(invoke(el.val, [v("ends")]), "replaceChildren", []) |> ignore
  call(invoke(el.val, [v("markers")]), "replaceChildren", []) |> ignore
  for key in entries(prop(prop(api_bindings, "dependency_1"), "robots")) {
    let r : V = lookup(clip, key)
    let time : V = combine(invoke(units.val, [prop(r, "steps")]), v(" s"))
    put(
      invoke(el.val, [combine(key, v("-score"))]),
      "textContent",
      call(prop(r, "score"), "toFixed", [v(4)]),
    )
    |> ignore
    put(
      invoke(el.val, [combine(key, v("-end"))]),
      "textContent",
      combine(
        combine(
          combine(
            combine(
              if truthy(prop(r, "completed")) {
                v("Full motion")
              } else {
                v("Early stop")
              },
              v(" · "),
            ),
            time,
          ),
          v(" · step "),
        ),
        call(prop(r, "steps"), "toLocaleString", [v("en-US")]),
      ),
    )
    |> ignore
    let button : V = call(global_value("document"), "createElement", [
      v("button"),
    ])
    put(prop(button, "dataset"), "robot", key) |> ignore
    put(
      button,
      "textContent",
      combine(
        combine(
          combine(
            combine(
              call(key, "toUpperCase", []),
              if truthy(prop(r, "completed")) {
                v(" finish")
              } else {
                v(" stop")
              },
            ),
            v(" · "),
          ),
          time,
        ),
        v(" ↗"),
      ),
    )
    |> ignore
    put(
      button,
      "title",
      combine(
        combine(combine(v("Jump to step "), prop(r, "steps")), v(" of ")),
        prop(clip, "expected_steps"),
      ),
    )
    |> ignore
    put(button, "onclick", v(() => seek(prop(r, "steps")))) |> ignore
    call(invoke(el.val, [v("ends")]), "append", [button]) |> ignore
    let marker : V = call(global_value("document"), "createElement", [v("i")])
    put(marker, "className", key) |> ignore
    put(
      prop(marker, "style"),
      "left",
      combine(
        v(
          number(prop(r, "steps")) /
          number(prop(clip, "expected_steps")) *
          100.0,
        ),
        v("%"),
      ),
    )
    |> ignore
    call(invoke(el.val, [v("markers")]), "append", [marker]) |> ignore
  }
  undef()
}

///|
fn choose(clip : V, autoplay : V, arg_2 : V) -> V {
  promise(() => {
    let start_step : V = default_value(arg_2, () => v(0))
    optional_method(request.val, "abort", []) |> ignore
    let controller : V = @host.checked(() => {
      make(global_value("AbortController"), [])
    })
    @host.checked(() => {
      request.val = controller
      request.val
    })
    |> ignore
    @host.checked(() => set_playing(v(false))) |> ignore
    @host.checked(() => {
      active.val = absent
      active.val
    })
    |> ignore
    @host.checked(() => {
      timeline_step.val = v(0)
      timeline_step.val
    })
    |> ignore
    @host.checked(() => {
      shown_step.val = v(-1.0)
      shown_step.val
    })
    |> ignore
    @host.checked(() => put(picker.val, "value", prop(clip, "id"))) |> ignore
    let url : V = @host.checked(() => {
      make(global_value("URL"), [prop(global_value("location"), "href")])
    })
    @host.checked(() => {
      call(prop(url, "searchParams"), "set", [
        v("motion"),
        invoke(name_of.val, [prop(clip, "id")]),
      ])
    })
    |> ignore
    if truthy(v(!truthy(start_step))) {
      @host.checked(() => call(prop(url, "searchParams"), "delete", [v("step")]))
      |> ignore
    }
    @host.checked(() => {
      call(global_value("history"), "replaceState", [absent, v(""), url])
    })
    |> ignore
    let alternate : V = @host.checked(() => make(global_value("URL"), [url]))
    if truthy(guarded.val) {
      @host.checked(() => {
        call(prop(alternate, "searchParams"), "delete", [v("e1")])
      })
      |> ignore
    } else {
      @host.checked(() => {
        call(prop(alternate, "searchParams"), "set", [
          v("e1"),
          v("arms-guarded"),
        ])
      })
      |> ignore
    }
    @host.checked(() => {
      put(invoke(el.val, [v("alternate-e1")]), "href", alternate)
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(el.val, [v("study-link")]),
        "href",
        combine(
          combine(
            v("./arm-ik.html?motion="),
            invoke(global_value("encodeURIComponent"), [
              invoke(name_of.val, [prop(clip, "id")]),
            ]),
          ),
          if truthy(fine_tuned.val) {
            v("#finetune")
          } else {
            v("")
          },
        ),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(el.val, [v("orientation-link")]),
        "href",
        combine(
          v("./orientation.html?motion="),
          invoke(global_value("encodeURIComponent"), [
            invoke(name_of.val, [prop(clip, "id")]),
          ]),
        ),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(el.val, [v("workflow-link")]),
        "href",
        combine(
          v("./workflow.html?motion="),
          invoke(global_value("encodeURIComponent"), [
            invoke(name_of.val, [prop(clip, "id")]),
          ]),
        ),
      )
    })
    |> ignore
    @host.checked(() => {
      put(play.val, "disabled", put(slider.val, "disabled", v(true)))
    })
    |> ignore
    @host.checked(() => {
      call(stage.val, "setAttribute", [v("aria-busy"), v("true")])
    })
    |> ignore
    @host.checked(() => put(slider.val, "max", prop(clip, "expected_steps")))
    |> ignore
    @host.checked(() => put(slider.val, "value", v(0))) |> ignore
    @host.checked(() => render_outcomes(clip)) |> ignore
    @host.checked(() => {
      put(
        invoke(el.val, [v("clock")]),
        "textContent",
        combine(
          combine(
            v("0.00 / "),
            invoke(units.val, [prop(clip, "expected_steps")]),
          ),
          v(" s"),
        ),
      )
    })
    |> ignore
    for key in entries(prop(prop(api_bindings, "dependency_1"), "robots")) {
      @host.checked(() => {
        put(
          invoke(el.val, [combine(key, v("-state"))]),
          "textContent",
          v("Loading"),
        )
      })
      |> ignore
      @host.checked(() => {
        put(invoke(el.val, [combine(key, v("-step"))]), "textContent", v(""))
      })
      |> ignore
    }
    @host.checked(() => {
      put(
        invoke(el.val, [v("notice")]),
        "textContent",
        v("Loading both recordings…"),
      )
    })
    |> ignore
    let attempted = wrap_async(() => {
      let tracks : V = obj([])
      ({
        let pending_item = call(global_value("Promise"), "all", [
          call(prop(prop(api_bindings, "dependency_1"), "robots"), "map", [
            v((key : V) => {
              promise(() => {
                let meta : V = lookup(clip, key)
                let prefix : V = if truthy(v(same(key, v("e1")))) {
                  e1_directory.val
                } else {
                  v("tracks/")
                }
                let data : V = wait(() => {
                  read(
                    combine(prefix, prop(meta, "file")),
                    v("arrayBuffer"),
                    prop(controller, "signal"),
                  )
                })
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_0"), "verify"), [
                    data,
                    prop(meta, "sha256"),
                  ])
                })
                |> ignore
                @host.checked(() => {
                  put(
                    tracks,
                    string(key),
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "decodeTrack"),
                      [
                        data,
                        meta,
                        prop(
                          prop(lookup(prop(panel.val, "robots"), key), "joints"),
                          "length",
                        ),
                      ],
                    ),
                  )
                })
                |> ignore
                undef()
              })
            }),
          ]),
        ])
        wait(() => pending_item)
      })
      |> ignore
      if truthy(prop(prop(controller, "signal"), "aborted")) {
        return undef()
      }
      for key in entries(prop(prop(api_bindings, "dependency_1"), "robots")) {
        @host.checked(() => {
          put(
            lookup(viewers.val, key),
            "anchor",
            call(call(tracks, string(key), [v(0)]), "subarray", [v(0), v(2)]),
          )
        })
        |> ignore
      }
      @host.checked(() => {
        active.val = obj([("clip", clip), ("tracks", tracks)])
        active.val
      })
      |> ignore
      @host.checked(() => {
        call(stage.val, "setAttribute", [v("aria-busy"), v("false")])
      })
      |> ignore
      @host.checked(() => {
        put(play.val, "disabled", put(slider.val, "disabled", v(false)))
      })
      |> ignore
      @host.checked(() => {
        put(invoke(el.val, [v("notice")]), "textContent", v(""))
      })
      |> ignore
      @host.checked(() => {
        timeline_step.val = call(global_value("Math"), "min", [
          prop(clip, "expected_steps"),
          call(global_value("Math"), "max", [v(0), start_step]),
        ])
        timeline_step.val
      })
      |> ignore
      @host.checked(() => draw(v(true))) |> ignore
      @host.checked(() => set_playing(autoplay)) |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        if truthy(v(!truthy(prop(prop(controller, "signal"), "aborted")))) {
          @host.checked(() => {
            put(
              invoke(el.val, [v("notice")]),
              "textContent",
              combine(v("Replay unavailable. "), prop(error_value, "message")),
            )
          })
          |> ignore
          for key in entries(prop(prop(api_bindings, "dependency_1"), "robots")) {
            @host.checked(() => {
              put(
                invoke(el.val, [combine(key, v("-state"))]),
                "textContent",
                v("Unavailable"),
              )
            })
            |> ignore
          }
        }
      }
    }
    undef()
  })
}

///|
fn start() -> V {
  promise(() => {
    ({
      panel.val = invoke(
        prop(prop(api_bindings, "dependency_1"), "validatePanel"),
        [wait(() => read(v("tracks/manifest.json"), undef(), undef()))],
      )
      panel.val
    })
    |> ignore
    if truthy(fine_tuned.val) {
      let group_7669 : V = wait(() => {
        call(global_value("Promise"), "all", [
          sequence([
            read(v("arm-ik/finetune/result.json"), undef(), undef()),
            read(v("arm-ik/finetune/e1/poses.json"), undef(), undef()),
          ]),
        ])
      })
      let scores : V = opt(group_7669, "0")
      let poses : V = opt(group_7669, "1")
      @host.checked(() => {
        panel.val = invoke(
          prop(prop(api_bindings, "dependency_1"), "fineTunedPanel"),
          [panel.val, scores, poses],
        )
        panel.val
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("replay-protocol")]),
          "textContent",
          v(
            "40 regression motions · G1 14k and fine-tuned E1 · MuJoCo replay",
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("e1-title")]),
          "textContent",
          v("Noetix E1 · 14k + 100 updates"),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("alternate-e1")]),
          "textContent",
          v("View frozen 14k on the same reference"),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("orientation-link")]),
          "textContent",
          v("原版身体朝向"),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("workflow-link")]),
          "textContent",
          v("原版差距分析"),
        )
      })
      |> ignore
    }
    if truthy(guarded.val) {
      ({
        panel.val = invoke(
          prop(prop(api_bindings, "dependency_1"), "guardedPanel"),
          [
            panel.val,
            wait(() => read(v("arm-ik/results.json"), undef(), undef())),
          ],
        )
        panel.val
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("e1-title")]),
          "textContent",
          v("Noetix E1 · Geometry-checked IK"),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("alternate-e1")]),
          "textContent",
          v("View original E1"),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("orientation-link")]),
          "textContent",
          v("原版身体朝向"),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("workflow-link")]),
          "textContent",
          v("原版差距分析"),
        )
      })
      |> ignore
    }
    @host.checked(() => call(picker.val, "replaceChildren", [])) |> ignore
    for name in entries(sequence([v("dance"), v("karate")])) {
      let group : V = @host.checked(() => {
        call(global_value("document"), "createElement", [v("optgroup")])
      })
      @host.checked(() => {
        put(
          group,
          "label",
          if truthy(v(same(name, v("dance")))) {
            v("Dance")
          } else {
            v("Karate")
          },
        )
      })
      |> ignore
      for
        clip in entries(
          call(prop(panel.val, "clips"), "filter", [
            v((c : V) => {
              call(prop(c, "id"), "startsWith", [combine(name, v("/"))])
            }),
          ]),
        ) {
        @host.checked(() => {
          call(group, "append", [
            make(global_value("Option"), [
              invoke(name_of.val, [prop(clip, "id")]),
              prop(clip, "id"),
            ]),
          ])
        })
        |> ignore
      }
      @host.checked(() => call(picker.val, "append", [group])) |> ignore
    }
    let requested : V = @host.checked(() => {
      call(
        make(global_value("URLSearchParams"), [
          prop(global_value("location"), "search"),
        ]),
        "get",
        [v("motion")],
      )
    })
    let first : V = @host.checked(() => {
      fallback(
        call(prop(panel.val, "clips"), "find", [
          v((c : V) => {
            fallback(v(same(prop(c, "id"), requested)), () => {
              v(same(invoke(name_of.val, [prop(c, "id")]), requested))
            })
          }),
        ]),
        () => {
          call(prop(panel.val, "clips"), "find", [
            v((c : V) => {
              v(same(invoke(name_of.val, [prop(c, "id")]), v("M_Move3")))
            }),
          ])
        },
      )
    })
    @host.checked(() => put(picker.val, "value", prop(first, "id"))) |> ignore
    @host.checked(() => {
      put(
        invoke(el.val, [v("notice")]),
        "textContent",
        v("Loading robot models…"),
      )
    })
    |> ignore
    ({
      viewers.val = wait(() => create_viewers())
      viewers.val
    })
    |> ignore
    @host.checked(() => put(picker.val, "disabled", v(false))) |> ignore
    @host.checked(() => {
      put(
        picker.val,
        "onchange",
        v(() => {
          choose(
            call(prop(panel.val, "clips"), "find", [
              v((c : V) => v(same(prop(c, "id"), prop(picker.val, "value")))),
            ]),
            resume_on_select.val,
            undef(),
          )
        }),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        play.val,
        "onclick",
        v(() => {
          if truthy(
              v(
                number(timeline_step.val) >=
                number(prop(prop(active.val, "clip"), "expected_steps")),
              ),
            ) {
            seek(v(0)) |> ignore
          }
          ({
            resume_on_select.val = v(!truthy(playing.val))
            resume_on_select.val
          })
          |> ignore
          set_playing(resume_on_select.val) |> ignore
          undef()
        }),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        slider.val,
        "oninput",
        v(() => {
          seek(invoke(global_value("Number"), [prop(slider.val, "value")]))
        }),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(el.val, [v("view")]),
        "onchange",
        v(() => {
          call(prop(viewers.val, "g1"), "setView", [
            prop(invoke(el.val, [v("view")]), "value"),
          ])
          |> ignore
          if truthy(active.val) {
            draw(v(true)) |> ignore
          }
          undef()
        }),
      )
    })
    |> ignore
    @host.checked(() => {
      call(global_value("document"), "addEventListener", [
        v("visibilitychange"),
        v(() => {
          ({
            previous_time.val = absent
            previous_time.val
          })
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => invoke(global_value("requestAnimationFrame"), [v(tick)]))
    |> ignore
    let step : V = @host.checked(() => {
      call(
        make(global_value("URLSearchParams"), [
          prop(global_value("location"), "search"),
        ]),
        "get",
        [v("step")],
      )
    })
    let has_step : V = @host.checked(() => {
      then_value(v(!same(step, absent)), () => {
        call(make(global_value("RegExp"), [v("^\\d{1,7}$"), v("")]), "test", [
          step,
        ])
      })
    })
    wait(() => {
      choose(
        first,
        if truthy(has_step) {
          v(false)
        } else {
          resume_on_select.val
        },
        if truthy(has_step) {
          invoke(global_value("Number"), [step])
        } else {
          v(0)
        },
      )
    })
    |> ignore
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  el.val = v((id : V) => call(global_value("document"), "getElementById", [id]))
  name_of.val = v((id : V) => lookup(call(id, "split", [v("/")]), v(1)))
  units.val = v((step : V) => {
    call(v(number(step) / number(prop(panel.val, "control_hz"))), "toFixed", [
      v(2),
    ])
  })
  base.val = make(global_value("URL"), [
    v("./heldout/"),
    prop(global_value("document"), "baseURI"),
  ])
  picker.val = invoke(el.val, [v("motion")])
  slider.val = invoke(el.val, [v("timeline")])
  play.val = invoke(el.val, [v("play")])
  timeline_step.val = v(0)
  shown_step.val = v(-1.0)
  playing.val = v(false)
  previous_time.val = absent
  resume_on_select.val = v(
    !truthy(
      prop(
        invoke(global_value("matchMedia"), [
          v("(prefers-reduced-motion: reduce)"),
        ]),
        "matches",
      ),
    ),
  )
  stage.val = call(global_value("document"), "querySelector", [v(".lanes")])
  variant.val = call(
    prop(
      make(global_value("URL"), [prop(global_value("location"), "href")]),
      "searchParams",
    ),
    "get",
    [v("e1")],
  )
  guarded.val = v(same(variant.val, v("arms-guarded")))
  fine_tuned.val = v(same(variant.val, v("arm-ft100")))
  e1_directory.val = if truthy(fine_tuned.val) {
    v("arm-ik/finetune/")
  } else if truthy(guarded.val) {
    v("arm-ik/arms-guarded/")
  } else {
    v("tracks/")
  }
  call(start(), "catch", [
    v((error_value : V) => {
      put(
        invoke(el.val, [v("notice")]),
        "textContent",
        combine(
          v("Could not open the motion comparison. "),
          prop(error_value, "message"),
        ),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
