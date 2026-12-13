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
  optional_invoke,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let seconds : Ref[V] = Ref(undef())

///|
fn replay_asset_url(host_url : V, experiment_id : V, geometry : V) -> V {
  if truthy(
      v(
        !truthy(
          call(
            make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("")]),
            "test",
            [fallback(opt(geometry, "sha256"), () => v(""))],
          ),
        ),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Replay mesh has no valid content checksum."),
      ]),
    )
  }
  return v(
    string(
      call(host_url, "replace", [
        make(global_value("RegExp"), [v("\\/$"), v("")]),
        v(""),
      ]),
    ) +
    "/api/moondata/learning-experiments/" +
    string(invoke(global_value("encodeURIComponent"), [experiment_id])) +
    "/replay-assets/" +
    string(prop(geometry, "sha256")),
  )
}

///|
fn replay_sample_times(clip : V) -> V {
  return call(
    sequence(
      spread([
        v(
          call(global_value("Array"), "from", [
            make(global_value("Set"), [
              call(prop(clip, "tracks"), "flatMap", [
                v((track : V) => {
                  call(prop(track, "frames"), "map", [
                    v((frame : V) => prop(frame, "time_s")),
                  ])
                }),
              ]),
            ]),
          ]),
        ),
      ]).cast(),
    ),
    "sort",
    [v((a : V, b : V) => v(number(a) - number(b)))],
  )
}

///|
fn adjacent_replay_time(times : V, time : V, direction : V) -> V {
  if truthy(v(!truthy(prop(times, "length")))) {
    return time
  }
  let mut low : V = v(0)
  let mut high : V = prop(times, "length")
  while truthy(v(number(low) < number(high))) {
    let middle : V = v(
      (number(combine(low, high)).to_int().reinterpret_as_uint() >>
      number(v(1)).to_int()).to_double(),
    )
    if truthy(v(number(lookup(times, middle)) < number(time))) {
      ({
        low = combine(middle, v(1))
        low
      })
      |> ignore
    } else {
      ({
        high = middle
        high
      })
      |> ignore
    }
  }
  if truthy(v(number(direction) < 0.0)) {
    return lookup(
      times,
      call(global_value("Math"), "max", [v(0), v(number(low) - 1.0)]),
    )
  }
  return lookup(
    times,
    call(global_value("Math"), "min", [
      v(scalar(times, "length") - 1.0),
      if truthy(
          then_value(v(number(low) < scalar(times, "length")), () => {
            v(number(lookup(times, low)) <= number(combine(time, v(1.0e-9))))
          }),
        ) {
        combine(low, v(1))
      } else {
        low
      },
    ]),
  )
}

///|
fn mount_learning_replay(arg_0 : V) -> V {
  let group_1434 : V = arg_0
  let root : V = prop(group_1434, "root")
  let dialog : V = prop(group_1434, "dialog")
  let embedded : V = default_value(prop(group_1434, "embedded"), () => v(false))
  let host_url : V = default_value(prop(group_1434, "hostUrl"), () => v(""))
  let fetch_impl : V = default_value(prop(group_1434, "fetchImpl"), () => {
    call(prop(global_value("globalThis"), "fetch"), "bind", [
      global_value("globalThis"),
    ])
  })
  let robot_id : V = default_value(prop(group_1434, "robotId"), () => v(""))
  let on_clip : V = prop(group_1434, "onClip")
  let load_viewer : V = default_value(prop(group_1434, "loadViewer"), () => {
    v(() => invoke(prop(api_bindings, "load_0"), []))
  })
  let load_channel : V = default_value(prop(group_1434, "loadChannel"), () => {
    v(() => invoke(prop(api_bindings, "load_1"), []))
  })
  if truthy(
      fallback(v(!truthy(root)), () => {
        then_value(v(!truthy(dialog)), () => v(!truthy(embedded)))
      }),
    ) {
    return absent
  }
  let mut active : V = v(false)
  let is_visible : V = v(() => {
    if truthy(embedded) {
      active
    } else {
      prop(dialog, "open")
    }
  })
  let document : V = prop(root, "ownerDocument")
  let window : V = prop(document, "defaultView")
  let existing : V = call(root, "querySelector", [v("[data-learning-replay]")])
  if truthy(existing) {
    return absent
  }
  let pane : V = call(document, "createElement", [v("details")])
  put(pane, "className", v("learning-replay")) |> ignore
  put(prop(pane, "dataset"), "learningReplay", v("")) |> ignore
  put(
    pane,
    "innerHTML",
    v(
      "<summary>3D experiment replay <span>Recorded robot motion and reference comparison</span></summary>\n    <div class=\"lr-content\">\n      <p>Choose a registered experiment and an action to inspect its recorded full-body motion.</p>\n      <div class=\"lr-selectors\">\n        <div class=\"lr-experiment-field\"><label for=\"lr-experiment\">Experiment</label><select id=\"lr-experiment\" disabled aria-describedby=\"lr-status\"><option>Open replay to load experiments</option></select></div>\n        <div class=\"lr-action-field\"><label for=\"lr-action\">Action / recorded episode</label><select id=\"lr-action\" disabled><option>Select an experiment first</option></select></div>\n        <button id=\"lr-refresh\" type=\"button\">Refresh recordings</button>\n      </div>\n      <p id=\"lr-status\" class=\"lr-status\" role=\"status\" aria-live=\"polite\" aria-atomic=\"true\">Open replay to load registered experiments.</p>\n      <div id=\"lr-player\" hidden>\n        <p id=\"lr-selection\" class=\"lr-selection\"></p>\n        <div class=\"lr-stage\">\n        <div id=\"lr-viewport\" class=\"lr-viewport\" aria-label=\"Recorded robot pose viewport\" aria-describedby=\"lr-viewport-help\"></div>\n        <label class=\"lr-reference-toggle\" for=\"lr-reference\"><input id=\"lr-reference\" type=\"checkbox\" " +
      string(if truthy(embedded) { v("") } else { v("checked") }) +
      " disabled>" +
      string(
        if truthy(embedded) {
          v("参考动作")
        } else {
          v("Compare with reference motion")
        },
      ) +
      "</label>\n        <p id=\"lr-render-status\" class=\"lr-render-status\" role=\"status\" aria-live=\"polite\"></p>\n        <p id=\"lr-track-status\" class=\"lr-track-status\" role=\"status\" aria-live=\"polite\"></p>\n        </div>\n        <div class=\"lr-dock\">\n        <div class=\"lr-controls\">\n          <button id=\"lr-play\" type=\"button\" aria-controls=\"lr-viewport\" aria-pressed=\"false\" disabled>Play</button>\n          <button id=\"lr-prev\" type=\"button\" disabled>Previous sample</button>\n          <button id=\"lr-next\" type=\"button\" disabled>Next sample</button>\n          <button id=\"lr-restart\" type=\"button\" disabled>Restart</button>\n          <label class=\"lr-speed\" for=\"lr-speed\">Speed <select id=\"lr-speed\"><option value=\"0.25\">0.25×</option><option value=\"0.5\">0.5×</option><option value=\"1\" selected>1×</option><option value=\"2\">2×</option></select></label>\n          <button id=\"lr-fit\" type=\"button\" disabled>Fit robot in view</button>\n        </div>\n        <div class=\"lr-timeline-heading\"><label for=\"lr-time\">Time from episode start</label><output id=\"lr-clock\" for=\"lr-time\">0.000 s / 0.000 s</output></div>\n        <input id=\"lr-time\" type=\"range\" min=\"0\" max=\"0\" step=\"any\" value=\"0\" disabled aria-describedby=\"lr-time-help\">\n        </div>\n        " +
      string(
        if truthy(embedded) {
          v("<details class=\"lr-details\"><summary>回放详情</summary>")
        } else {
          v("")
        },
      ) +
      "\n        <details><summary>Playback help</summary><p id=\"lr-time-help\" class=\"lr-help\">Drag or click the timeline; use arrow keys or the sample buttons for precise steps. Seeking pauses playback.</p>\n        <p id=\"lr-viewport-help\" class=\"lr-help\">Drag the view to orbit; scroll to zoom. Recorded positions and rotations are interpolated between samples. A finished physics track holds its final recorded pose while the reference may continue.</p></details>\n        <ul id=\"lr-legend\" class=\"lr-legend\" aria-label=\"Motion tracks\"></ul>\n        <details class=\"lr-provenance\"><summary>Recording source</summary><pre id=\"lr-source\"></pre></details>\n        " +
      string(if truthy(embedded) { v("</details>") } else { v("") }) +
      "\n      </div>\n    </div>",
    ),
  )
  |> ignore
  call(root, "insertBefore", [
    pane,
    call(root, "querySelector", [v("#le-comparison")]),
  ])
  |> ignore
  let el : V = v((name : V) => {
    call(pane, "querySelector", [v("#lr-" + string(name))])
  })
  for
    element_5635 in entries(
      sequence([
        sequence([v("play"), v("Play")]),
        sequence([v("prev"), v("Previous sample")]),
        sequence([v("next"), v("Next sample")]),
        sequence([v("restart"), v("Restart")]),
        sequence([v("fit"), v("Fit robot in view")]),
      ]),
    ) {
    let group_5635 : V = element_5635
    let name : V = opt(group_5635, "0")
    let label : V = opt(group_5635, "1")
    put(invoke(el, [name]), "title", label) |> ignore
  }
  let api_url : V = v((path : V) => {
    v(
      string(
        call(host_url, "replace", [
          make(global_value("RegExp"), [v("\\/$"), v("")]),
          v(""),
        ]),
      ) +
      "/api/moondata/learning-experiments" +
      string(path),
    )
  })
  let events : V = make(prop(window, "AbortController"), [])
  let listen : V = v((target : V, name : V, listener : V) => {
    call(target, "addEventListener", [
      name,
      listener,
      obj([("signal", prop(events, "signal"))]),
    ])
  })
  let mut experiments : V = sequence([])
  let mut replay : V = absent
  let mut clip : V = absent
  let mut sampler : V = absent
  let mut sample_times : V = sequence([])
  let mut viewer : V = absent
  let mut channel_module : V = absent
  let mut viewer_module : V = absent
  let mut time : V = v(0)
  let mut playing : V = v(false)
  let mut animation : V = v(0)
  let mut anchor_wall : V = absent
  let mut anchor_time : V = v(0)
  let mut list_request : V = absent
  let mut replay_request : V = absent
  let mut generation : V = v(0)
  let mut disposed : V = v(false)
  let mut initialized : V = v(false)
  let mut pending : V = call(global_value("Promise"), "resolve", [])
  let mut legend_rows : V = sequence([])
  let mut last_track_status : V = v("")
  let mut last_announcement : V = v("")
  fn set_status(message : V, arg_1 : V) -> V {
    let failed : V = default_value(arg_1, () => v(false))
    put(
      prop(pane, "dataset"),
      "error",
      invoke(global_value("String"), [failed]),
    )
    |> ignore
    put(
      invoke(el, [v("status")]),
      "textContent",
      if truthy(embedded) {
        call(
          call(
            call(message, "replace", [
              make(global_value("RegExp"), [v("^Paused at (.+)\\.$"), v("")]),
              v("已暂停 · $1"),
            ]),
            "replace",
            [
              make(global_value("RegExp"), [
                v("^Replay finished at (.+)\\.$"),
                v(""),
              ]),
              v("回放结束 · $1"),
            ],
          ),
          "replace",
          [
            make(global_value("RegExp"), [v("^Playing .+\\.$"), v("")]),
            v("正在播放"),
          ],
        )
      } else {
        message
      },
    )
    |> ignore
    undef()
  }
  fn set_options(select_value : V, entries_value : V, placeholder : V) -> V {
    call(
      select_value,
      "replaceChildren",
      spread([
        v(
          call(global_value("Array"), "from", [
            call(
              if truthy(prop(entries_value, "length")) {
                entries_value
              } else {
                sequence([obj([("value", v("")), ("label", placeholder)])])
              },
              "map",
              [
                v((entry : V) => {
                  let option : V = call(document, "createElement", [v("option")])
                  put(option, "value", prop(entry, "value")) |> ignore
                  put(option, "textContent", prop(entry, "label")) |> ignore
                  return option
                }),
              ],
            ),
          ]),
        ),
      ]).cast(),
    )
    |> ignore
    put(select_value, "disabled", v(same(prop(entries_value, "length"), v(0))))
    |> ignore
    undef()
  }
  fn announce(message : V) -> V {
    if truthy(v(!same(message, last_announcement))) {
      ({
        last_announcement = message
        last_announcement
      })
      |> ignore
      set_status(message, undef()) |> ignore
    }
    undef()
  }
  fn remember_clip() -> V {
    if truthy(clip) {
      optional_invoke(on_clip, [
        obj([
          ("clipId", prop(clip, "id")),
          ("clipTimeS", time),
          ("modelChecksum", prop(prop(replay, "model"), "sha256")),
        ]),
      ])
      |> ignore
    }
    undef()
  }
  fn pause(arg_0 : V) -> V {
    let announce_pause : V = default_value(arg_0, () => v(false))
    let was_playing : V = playing
    ({
      playing = v(false)
      playing
    })
    |> ignore
    ({
      anchor_wall = absent
      anchor_wall
    })
    |> ignore
    if truthy(animation) {
      call(window, "cancelAnimationFrame", [animation]) |> ignore
    }
    ({
      animation = v(0)
      animation
    })
    |> ignore
    put(invoke(el, [v("play")]), "textContent", v("Play")) |> ignore
    put(invoke(el, [v("play")]), "title", v("Play")) |> ignore
    call(invoke(el, [v("play")]), "setAttribute", [
      v("aria-pressed"),
      v("false"),
    ])
    |> ignore
    if truthy(was_playing) {
      remember_clip() |> ignore
    }
    if truthy(then_value(announce_pause, () => was_playing)) {
      announce(v("Paused at " + string(invoke(seconds.val, [time])) + "."))
      |> ignore
    }
    undef()
  }
  fn dispose_viewer() -> V {
    let old_viewer : V = viewer
    ({
      viewer = absent
      viewer
    })
    |> ignore
    optional_method(old_viewer, "dispose", []) |> ignore
    call(invoke(el, [v("viewport")]), "replaceChildren", []) |> ignore
    undef()
  }
  fn clear_recording() -> V {
    pause(undef()) |> ignore
    dispose_viewer() |> ignore
    ({
      replay = absent
      replay
    })
    |> ignore
    ({
      clip = absent
      clip
    })
    |> ignore
    ({
      sampler = absent
      sampler
    })
    |> ignore
    ({
      sample_times = sequence([])
      sample_times
    })
    |> ignore
    ({
      time = v(0)
      time
    })
    |> ignore
    ({
      legend_rows = sequence([])
      legend_rows
    })
    |> ignore
    ({
      last_track_status = v("")
      last_track_status
    })
    |> ignore
    ({
      last_announcement = v("")
      last_announcement
    })
    |> ignore
    put(invoke(el, [v("player")]), "hidden", v(true)) |> ignore
    put(invoke(el, [v("render-status")]), "textContent", v("")) |> ignore
    put(invoke(el, [v("track-status")]), "textContent", v("")) |> ignore
    call(invoke(el, [v("legend")]), "replaceChildren", []) |> ignore
    put(invoke(el, [v("source")]), "textContent", v("")) |> ignore
    put(invoke(el, [v("selection")]), "textContent", v("")) |> ignore
    for
      name in entries(
        sequence([
          v("play"),
          v("prev"),
          v("next"),
          v("restart"),
          v("fit"),
          v("time"),
          v("reference"),
        ]),
      ) {
      put(invoke(el, [name]), "disabled", v(true)) |> ignore
    }
    set_options(
      invoke(el, [v("action")]),
      sequence([]),
      v("Select an experiment first"),
    )
    |> ignore
    undef()
  }
  fn get_value(path : V, signal : V) -> V {
    promise(() => {
      let response : V = wait(() => {
        invoke(fetch_impl, [
          invoke(api_url, [path]),
          obj([
            ("method", v("GET")),
            ("signal", signal),
            ("headers", obj([("Accept", v("application/json"))])),
          ]),
        ])
      })
      let mut payload : V = undef()
      let attempted = wrap_async(() => {
        ({
          payload = wait(() => call(response, "json", []))
          payload
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          ignore(thrown)
          return @host.reject(
            make(global_value("Error"), [
              v(
                "The replay service returned an unreadable response (HTTP " +
                string(prop(response, "status")) +
                ").",
              ),
            ]),
          )
        }
      }
      if truthy(v(!truthy(prop(response, "ok")))) {
        if truthy(
            @host.checked(() => {
              then_value(v(same(prop(response, "status"), v(404))), () => {
                call(path, "endsWith", [v("/replay")])
              })
            }),
          ) {
          return @host.reject(
            make(global_value("Error"), [
              v(
                "No full-body 3D recording is registered for this experiment yet. Scalar evaluation metrics alone cannot reconstruct robot motion. Choose another experiment or register a pose recording, then refresh.",
              ),
            ]),
          )
        }
        let reason : V = if truthy(
            v(same(v(type_name(opt(payload, "message"))), v("string"))),
          ) {
          v(" " + string(prop(payload, "message")))
        } else {
          v("")
        }
        return @host.reject(
          make(global_value("Error"), [
            v(
              "Cannot read the recorded replay (HTTP " +
              string(prop(response, "status")) +
              ")." +
              string(reason) +
              " Refresh to retry.",
            ),
          ]),
        )
      }
      return payload
    })
  }
  fn render_time() -> V {
    if truthy(
        fallback(fallback(v(!truthy(sampler)), () => v(!truthy(clip))), () => {
          v(!truthy(viewer))
        }),
      ) {
      return undef()
    }
    let samples : V = call(sampler, "sample", [time])
    let statuses : V = sequence([])
    for index = v(0)
        truthy(v(number(index) < scalar(samples, "length")))
        index = combine(index, v(1)) {
      let sample : V = lookup(samples, index)
      let visible : V = then_value(prop(sample, "visible"), () => {
        fallback(v(!same(prop(sample, "kind"), v("reference"))), () => {
          prop(invoke(el, [v("reference")]), "checked")
        })
      })
      if truthy(prop(sample, "frame")) {
        call(viewer, "setFrame", [
          prop(sample, "trackId"),
          prop(sample, "frame"),
          obj([
            ("kind", prop(sample, "kind")),
            ("visible", visible),
            ("ended", prop(sample, "ended")),
          ]),
        ])
        |> ignore
      } else {
        call(viewer, "setTrackVisibility", [prop(sample, "trackId"), v(false)])
        |> ignore
      }
      let track : V = call(prop(clip, "tracks"), "find", [
        v((value : V) => v(same(prop(value, "id"), prop(sample, "trackId")))),
      ])
      let end : V = opt(
        optional_method(opt(track, "frames"), "at", [v(-1.0)]),
        "time_s",
      )
      let end_reason : V = fallback(opt(track, "end_reason"), () => {
        then_value(v(same(prop(sample, "kind"), v("physics"))), () => {
          opt(prop(clip, "source"), "end_reason")
        })
      })
      let description : V = if truthy(
          v(same(prop(sample, "state"), v("ended"))),
        ) {
        v(
          "ended at " +
          string(invoke(seconds.val, [end])) +
          "; final pose held" +
          string(
            if truthy(end_reason) {
              v(" (" + string(end_reason) + ")")
            } else {
              v("")
            },
          ),
        )
      } else if truthy(v(same(prop(sample, "state"), v("waiting")))) {
        v("waiting for first recorded sample")
      } else {
        v("recorded motion")
      }
      let row : V = call(legend_rows, "find", [
        v((value : V) => v(same(prop(value, "id"), prop(sample, "trackId")))),
      ])
      let status : V = if truthy(
          then_value(v(same(prop(sample, "kind"), v("reference"))), () => {
            v(!truthy(prop(invoke(el, [v("reference")]), "checked")))
          }),
        ) {
        v("hidden")
      } else {
        description
      }
      if truthy(
          then_value(row, () => {
            v(!same(prop(prop(row, "status"), "textContent"), status))
          }),
        ) {
        put(prop(row, "status"), "textContent", status) |> ignore
      }
      if truthy(v(same(prop(sample, "state"), v("ended")))) {
        call(statuses, "push", [
          if truthy(embedded) {
            v(
              string(
                if truthy(v(same(prop(sample, "kind"), v("physics")))) {
                  v("仿真")
                } else {
                  v("参考")
                },
              ) +
              "结束于 " +
              string(invoke(seconds.val, [end])) +
              " · 保留末帧",
            )
          } else {
            v(
              string(
                fallback(prop(sample, "label"), () => prop(sample, "trackId")),
              ) +
              ": " +
              string(description) +
              ".",
            )
          },
        ])
        |> ignore
      }
    }
    let next_track_status : V = call(statuses, "join", [v(" ")])
    if truthy(v(!same(next_track_status, last_track_status))) {
      ({
        last_track_status = next_track_status
        last_track_status
      })
      |> ignore
      put(invoke(el, [v("track-status")]), "textContent", next_track_status)
      |> ignore
    }
    put(
      invoke(el, [v("time")]),
      "value",
      invoke(global_value("String"), [time]),
    )
    |> ignore
    call(invoke(el, [v("time")]), "setAttribute", [
      v("aria-valuetext"),
      v(
        string(invoke(seconds.val, [time])) +
        " / " +
        string(invoke(seconds.val, [prop(sampler, "endTime")])),
      ),
    ])
    |> ignore
    put(
      invoke(el, [v("clock")]),
      "textContent",
      v(
        string(invoke(seconds.val, [time])) +
        " / " +
        string(invoke(seconds.val, [prop(sampler, "endTime")])),
      ),
    )
    |> ignore
    put(
      invoke(el, [v("prev")]),
      "disabled",
      v(number(time) <= number(prop(sampler, "startTime"))),
    )
    |> ignore
    put(
      invoke(el, [v("next")]),
      "disabled",
      v(number(time) >= number(prop(sampler, "endTime"))),
    )
    |> ignore
    put(
      invoke(el, [v("restart")]),
      "disabled",
      then_value(v(number(time) <= number(prop(sampler, "startTime"))), () => {
        v(!truthy(playing))
      }),
    )
    |> ignore
    undef()
  }
  fn seek(next_time : V) -> V {
    if truthy(
        fallback(v(!truthy(sampler)), () => {
          v(!truthy(call(global_value("Number"), "isFinite", [next_time])))
        }),
      ) {
      return undef()
    }
    pause(undef()) |> ignore
    ({
      time = call(global_value("Math"), "max", [
        prop(sampler, "startTime"),
        call(global_value("Math"), "min", [prop(sampler, "endTime"), next_time]),
      ])
      time
    })
    |> ignore
    render_time() |> ignore
    announce(v("Paused at " + string(invoke(seconds.val, [time])) + "."))
    |> ignore
    remember_clip() |> ignore
    undef()
  }
  fn tick(wall_time : V) -> V {
    ({
      animation = v(0)
      animation
    })
    |> ignore
    if truthy(
        fallback(
          fallback(
            fallback(fallback(v(!truthy(playing)), () => v(!truthy(sampler))), () => {
              v(!truthy(invoke(is_visible, [])))
            }),
            () => v(!truthy(prop(pane, "open"))),
          ),
          () => prop(document, "hidden"),
        ),
      ) {
      pause(undef()) |> ignore
      return undef()
    }
    if truthy(v(same(anchor_wall, absent))) {
      ({
        anchor_wall = wall_time
        anchor_wall
      })
      |> ignore
      ({
        anchor_time = time
        anchor_time
      })
      |> ignore
    }
    ({
      time = call(global_value("Math"), "min", [
        prop(sampler, "endTime"),
        combine(
          anchor_time,
          v(
            (number(wall_time) - number(anchor_wall)) /
            1000.0 *
            number(
              invoke(global_value("Number"), [
                prop(invoke(el, [v("speed")]), "value"),
              ]),
            ),
          ),
        ),
      ])
      time
    })
    |> ignore
    render_time() |> ignore
    if truthy(v(number(time) >= number(prop(sampler, "endTime")))) {
      pause(undef()) |> ignore
      announce(
        v("Replay finished at " + string(invoke(seconds.val, [time])) + "."),
      )
      |> ignore
      return undef()
    }
    ({
      animation = call(window, "requestAnimationFrame", [v(tick)])
      animation
    })
    |> ignore
    undef()
  }
  fn play() -> V {
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(v(!truthy(sampler)), () => v(!truthy(viewer))),
                () => v(number(prop(sampler, "duration")) <= 0.0),
              ),
              () => v(!truthy(invoke(is_visible, []))),
            ),
            () => v(!truthy(prop(pane, "open"))),
          ),
          () => prop(document, "hidden"),
        ),
      ) {
      return undef()
    }
    if truthy(playing) {
      pause(v(true)) |> ignore
      return undef()
    }
    if truthy(v(number(time) >= number(prop(sampler, "endTime")))) {
      ({
        time = prop(sampler, "startTime")
        time
      })
      |> ignore
    }
    ({
      playing = v(true)
      playing
    })
    |> ignore
    ({
      anchor_wall = absent
      anchor_wall
    })
    |> ignore
    put(invoke(el, [v("play")]), "textContent", v("Pause")) |> ignore
    put(invoke(el, [v("play")]), "title", v("Pause")) |> ignore
    call(invoke(el, [v("play")]), "setAttribute", [v("aria-pressed"), v("true")])
    |> ignore
    announce(
      v(
        "Playing " +
        string(fallback(prop(clip, "label"), () => prop(clip, "id"))) +
        ".",
      ),
    )
    |> ignore
    ({
      animation = call(window, "requestAnimationFrame", [v(tick)])
      animation
    })
    |> ignore
    undef()
  }
  fn select_clip(id : V, saved : V) -> V {
    if truthy(
        fallback(fallback(v(!truthy(replay)), () => v(!truthy(viewer))), () => {
          v(!truthy(channel_module))
        }),
      ) {
      return undef()
    }
    let selected : V = call(prop(replay, "clips"), "find", [
      v((value : V) => v(same(prop(value, "id"), id))),
    ])
    let next : V = then_value(selected, () => {
      call(channel_module, "createReplaySampler", [selected])
    })
    if truthy(
        then_value(saved, () => {
          fallback(
            fallback(
              fallback(
                fallback(v(!truthy(next)), () => {
                  v(
                    !same(
                      prop(prop(replay, "model"), "sha256"),
                      prop(saved, "modelChecksum"),
                    ),
                  )
                }),
                () => {
                  v(
                    !truthy(
                      call(global_value("Number"), "isFinite", [
                        prop(saved, "clipTimeS"),
                      ]),
                    ),
                  )
                },
              ),
              () => {
                v(
                  number(prop(saved, "clipTimeS")) <
                  number(prop(next, "startTime")),
                )
              },
            ),
            () => {
              v(
                number(prop(saved, "clipTimeS")) > number(prop(next, "endTime")),
              )
            },
          )
        }),
      ) {
      put(invoke(el, [v("action")]), "selectedIndex", v(-1.0)) |> ignore
      put(invoke(el, [v("player")]), "hidden", v(true)) |> ignore
      set_status(
        v(
          "The saved recording or time is unavailable. Choose a recorded action to start again.",
        ),
        v(true),
      )
      |> ignore
      return undef()
    }
    if truthy(v(!truthy(selected))) {
      return undef()
    }
    pause(undef()) |> ignore
    call(viewer, "clearTracks", []) |> ignore
    put(invoke(el, [v("player")]), "hidden", v(false)) |> ignore
    ({
      clip = selected
      clip
    })
    |> ignore
    ({
      sampler = next
      sampler
    })
    |> ignore
    ({
      sample_times = replay_sample_times(clip)
      sample_times
    })
    |> ignore
    ({
      time = coalesce(opt(saved, "clipTimeS"), () => prop(sampler, "startTime"))
      time
    })
    |> ignore
    ({
      last_track_status = v("")
      last_track_status
    })
    |> ignore
    ({
      last_announcement = v("")
      last_announcement
    })
    |> ignore
    put(invoke(el, [v("action")]), "value", prop(clip, "id")) |> ignore
    put(
      invoke(el, [v("selection")]),
      "textContent",
      v(
        string(
          fallback(prop(replay, "experiment_id"), () => {
            prop(invoke(el, [v("experiment")]), "value")
          }),
        ) +
        " · " +
        string(fallback(prop(clip, "label"), () => prop(clip, "id"))) +
        string(
          if truthy(
              call(global_value("Number"), "isFinite", [
                prop(clip, "source_start_time_s"),
              ]),
            ) {
            v(
              " · reference origin " +
              string(invoke(seconds.val, [prop(clip, "source_start_time_s")])),
            )
          } else {
            v("")
          },
        ),
      ),
    )
    |> ignore
    put(
      invoke(el, [v("time")]),
      "min",
      invoke(global_value("String"), [prop(sampler, "startTime")]),
    )
    |> ignore
    put(
      invoke(el, [v("time")]),
      "max",
      invoke(global_value("String"), [prop(sampler, "endTime")]),
    )
    |> ignore
    put(
      invoke(el, [v("time")]),
      "disabled",
      v(number(prop(sampler, "duration")) <= 0.0),
    )
    |> ignore
    put(
      invoke(el, [v("play")]),
      "disabled",
      v(number(prop(sampler, "duration")) <= 0.0),
    )
    |> ignore
    put(invoke(el, [v("fit")]), "disabled", v(false)) |> ignore
    put(
      invoke(el, [v("reference")]),
      "disabled",
      v(
        !truthy(
          call(prop(clip, "tracks"), "some", [
            v((track : V) => v(same(prop(track, "kind"), v("reference")))),
          ]),
        ),
      ),
    )
    |> ignore
    ({
      legend_rows = call(prop(clip, "tracks"), "map", [
        v((track : V) => {
          let row : V = call(document, "createElement", [v("li")])
          let label : V = call(document, "createElement", [v("strong")])
          let status : V = call(document, "createElement", [v("span")])
          put(
            row,
            "className",
            v("lr-track lr-track-" + string(prop(track, "kind"))),
          )
          |> ignore
          put(
            label,
            "textContent",
            if truthy(v(same(prop(track, "kind"), v("physics")))) {
              v("Physics recording")
            } else {
              v("Reference motion")
            },
          )
          |> ignore
          call(row, "append", [label, status]) |> ignore
          return obj([
            ("id", prop(track, "id")),
            ("row", row),
            ("status", status),
          ])
        }),
      ])
      legend_rows
    })
    |> ignore
    call(
      invoke(el, [v("legend")]),
      "replaceChildren",
      spread([
        v(
          call(global_value("Array"), "from", [
            call(legend_rows, "map", [v((value : V) => prop(value, "row"))]),
          ]),
        ),
      ]).cast(),
    )
    |> ignore
    put(
      invoke(el, [v("source")]),
      "textContent",
      call(global_value("JSON"), "stringify", [
        obj([
          ("format", prop(replay, "format")),
          ("experiment_id", prop(replay, "experiment_id")),
          (
            "model",
            obj([
              ("id", opt(prop(replay, "model"), "id")),
              ("sha256", opt(prop(replay, "model"), "sha256")),
            ]),
          ),
          ("source", prop(replay, "source")),
          (
            "action",
            obj([
              ("id", prop(clip, "id")),
              ("source_start_time_s", prop(clip, "source_start_time_s")),
              ("source", prop(clip, "source")),
            ]),
          ),
        ]),
        absent,
        v(2),
      ]),
    )
    |> ignore
    render_time() |> ignore
    call(viewer, "fitCamera", []) |> ignore
    announce(
      if truthy(saved) {
        v("Paused at " + string(invoke(seconds.val, [time])) + ".")
      } else {
        v("Recording ready. Press Play to start.")
      },
    )
    |> ignore
    remember_clip() |> ignore
    undef()
  }
  fn select_experiment(id : V, arg_1 : V, saved : V) -> V {
    promise(() => {
      let force : V = default_value(arg_1, () => v(false))
      if truthy(
          then_value(
            then_value(v(!truthy(force)), () => {
              v(same(opt(replay, "experiment_id"), id))
            }),
            () => viewer,
          ),
        ) {
        return undef()
      }
      let token : V = {
        generation = combine(generation, v(1))
        generation
      }
      optional_method(replay_request, "abort", []) |> ignore
      @host.checked(() => {
        replay_request = make(global_value("AbortController"), [])
        replay_request
      })
      |> ignore
      let request : V = replay_request
      @host.checked(() => clear_recording()) |> ignore
      if truthy(v(!truthy(id))) {
        @host.checked(() => {
          call(pane, "setAttribute", [v("aria-busy"), v("false")])
        })
        |> ignore
        return undef()
      }
      if truthy(embedded) {
        @host.checked(() => {
          set_options(
            invoke(el, [v("experiment")]),
            sequence([obj([("value", id), ("label", id)])]),
            undef(),
          )
        })
        |> ignore
      }
      @host.checked(() => put(invoke(el, [v("experiment")]), "value", id))
      |> ignore
      @host.checked(() => {
        set_options(
          invoke(el, [v("action")]),
          sequence([]),
          v("Loading recorded actions…"),
        )
      })
      |> ignore
      @host.checked(() => set_status(v("Loading 3D recording…"), undef()))
      |> ignore
      @host.checked(() => {
        call(pane, "setAttribute", [v("aria-busy"), v("true")])
      })
      |> ignore
      {
        defer (if truthy(
            then_value(v(same(token, generation)), () => v(!truthy(disposed))),
          ) {
          @host.checked(() => {
            call(pane, "setAttribute", [v("aria-busy"), v("false")])
          })
          |> ignore
        })
        let attempted = wrap_async(() => {
          let group_15617 : V = wait(() => {
            call(global_value("Promise"), "all", [
              sequence([
                get_value(
                  v(
                    "/" +
                    string(invoke(global_value("encodeURIComponent"), [id])) +
                    "/replay",
                  ),
                  prop(request, "signal"),
                ),
                invoke(load_channel, []),
                invoke(load_viewer, []),
              ]),
            ])
          })
          let payload : V = opt(group_15617, "0")
          let channel : V = opt(group_15617, "1")
          let renderer : V = opt(group_15617, "2")
          if truthy(fallback(disposed, () => v(!same(token, generation)))) {
            return undef()
          }
          let result_value : V = @host.checked(() => {
            call(channel, "validatePoseReplay", [payload])
          })
          if truthy(robot_id) {
            @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_1"), "assertRobotReplay"),
                [result_value, robot_id],
              )
            })
            |> ignore
          }
          if truthy(v(!same(prop(result_value, "experiment_id"), id))) {
            return @host.reject(
              make(global_value("Error"), [
                v(
                  "This recording belongs to a different experiment. Refresh the registered evidence.",
                ),
              ]),
            )
          }
          if truthy(v(!truthy(prop(prop(result_value, "clips"), "length")))) {
            return @host.reject(
              make(global_value("Error"), [
                v(
                  "This experiment has no recorded actions with full-body poses.",
                ),
              ]),
            )
          }
          @host.checked(() => {
            channel_module = channel
            channel_module
          })
          |> ignore
          @host.checked(() => {
            viewer_module = renderer
            viewer_module
          })
          |> ignore
          @host.checked(() => {
            replay = result_value
            replay
          })
          |> ignore
          @host.checked(() => put(invoke(el, [v("player")]), "hidden", v(false)))
          |> ignore
          let created : V = @host.checked(() => {
            call(viewer_module, "createPoseReplayViewer", [
              obj([
                (
                  "dark",
                  then_value(embedded, () => {
                    v(
                      !same(
                        prop(
                          prop(prop(document, "documentElement"), "dataset"),
                          "theme",
                        ),
                        v("light"),
                      ),
                    )
                  }),
                ),
                ("followTheme", embedded),
                ("mount", invoke(el, [v("viewport")])),
                (
                  "allowedAssetOrigins",
                  sequence([
                    prop(
                      make(global_value("URL"), [
                        invoke(api_url, [v("")]),
                        prop(prop(window, "location"), "href"),
                      ]),
                      "origin",
                    ),
                  ]),
                ),
                (
                  "resolveAssetUrl",
                  v((geometry : V) => replay_asset_url(host_url, id, geometry)),
                ),
                (
                  "onStatus",
                  v((status : V) => {
                    if truthy(
                        then_value(v(same(token, generation)), () => {
                          v(!truthy(disposed))
                        }),
                      ) {
                      put(
                        invoke(el, [v("render-status")]),
                        "textContent",
                        fallback(prop(status, "message"), () => v("")),
                      )
                      |> ignore
                      put(
                        prop(invoke(el, [v("render-status")]), "dataset"),
                        "state",
                        prop(status, "state"),
                      )
                      |> ignore
                    }
                    undef()
                  }),
                ),
              ]),
            ])
          })
          @host.checked(() => {
            viewer = created
            viewer
          })
          |> ignore
          wait(() => call(created, "setModel", [prop(replay, "model")]))
          |> ignore
          if truthy(fallback(disposed, () => v(!same(token, generation)))) {
            @host.checked(() => call(created, "dispose", [])) |> ignore
            return undef()
          }
          @host.checked(() => {
            put(
              prop(invoke(el, [v("viewport")]), "dataset"),
              "modelSha256",
              prop(prop(replay, "model"), "sha256"),
            )
          })
          |> ignore
          let motion_names : V = obj([
            ("pose-offset", v("姿态偏移")),
            ("joint-sines-high", v("关节摆动")),
          ])
          @host.checked(() => {
            set_options(
              invoke(el, [v("action")]),
              call(prop(replay, "clips"), "map", [
                v((value : V) => {
                  obj([
                    ("value", prop(value, "id")),
                    (
                      "label",
                      fallback(
                        fallback(
                          then_value(embedded, () => {
                            lookup(
                              motion_names,
                              opt(prop(value, "source"), "reference_id"),
                            )
                          }),
                          () => prop(value, "label"),
                        ),
                        () => prop(value, "id"),
                      ),
                    ),
                  ])
                }),
              ]),
              undef(),
            )
          })
          |> ignore
          @host.checked(() => {
            select_clip(
              if truthy(saved) {
                prop(saved, "clipId")
              } else {
                prop(lookup(prop(replay, "clips"), v(0)), "id")
              },
              saved,
            )
          })
          |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            let error_value = thrown
            if truthy(
                fallback(
                  fallback(disposed, () => v(!same(token, generation))),
                  () => v(same(prop(error_value, "name"), v("AbortError"))),
                ),
              ) {
              return undef()
            }
            @host.checked(() => clear_recording()) |> ignore
            @host.checked(() => {
              set_options(
                invoke(el, [v("action")]),
                sequence([]),
                v("No 3D recording available"),
              )
            })
            |> ignore
            @host.checked(() => {
              set_status(prop(error_value, "message"), v(true))
            })
            |> ignore
          }
        }
      }
      undef()
    })
  }
  fn refresh() -> V {
    promise(() => {
      let selected_id : V = @host.checked(() => {
        prop(invoke(el, [v("experiment")]), "value")
      })
      let token : V = {
        generation = combine(generation, v(1))
        generation
      }
      optional_method(list_request, "abort", []) |> ignore
      optional_method(replay_request, "abort", []) |> ignore
      @host.checked(() => {
        list_request = make(global_value("AbortController"), [])
        list_request
      })
      |> ignore
      let request : V = list_request
      @host.checked(() => clear_recording()) |> ignore
      @host.checked(() => {
        experiments = sequence([])
        experiments
      })
      |> ignore
      @host.checked(() => put(invoke(el, [v("refresh")]), "disabled", v(true)))
      |> ignore
      @host.checked(() => {
        call(pane, "setAttribute", [v("aria-busy"), v("true")])
      })
      |> ignore
      @host.checked(() => {
        set_options(
          invoke(el, [v("experiment")]),
          sequence([]),
          v("Loading registered experiments…"),
        )
      })
      |> ignore
      @host.checked(() => {
        set_status(v("Loading registered experiments…"), undef())
      })
      |> ignore
      {
        defer (if truthy(
            then_value(v(!truthy(disposed)), () => {
              v(same(list_request, request))
            }),
          ) {
          @host.checked(() => {
            put(invoke(el, [v("refresh")]), "disabled", v(false))
          })
          |> ignore
          if truthy(v(same(token, generation))) {
            @host.checked(() => {
              call(pane, "setAttribute", [v("aria-busy"), v("false")])
            })
            |> ignore
          }
        })
        let attempted = wrap_async(() => {
          let payload : V = wait(() => get_value(v(""), prop(request, "signal")))
          let result_value : V = @host.checked(() => {
            invoke(
              prop(
                prop(api_bindings, "dependency_0"),
                "inspectLearningExperiments",
              ),
              [payload],
            )
          })
          if truthy(fallback(disposed, () => v(!same(token, generation)))) {
            return undef()
          }
          @host.checked(() => {
            initialized = v(true)
            initialized
          })
          |> ignore
          let available_ids : V = @host.checked(() => {
            make(global_value("Set"), [
              if truthy(
                  call(global_value("Array"), "isArray", [
                    prop(payload, "replay_experiment_ids"),
                  ]),
                ) {
                call(prop(payload, "replay_experiment_ids"), "filter", [
                  v((value : V) => v(same(v(type_name(value)), v("string")))),
                ])
              } else {
                sequence([])
              },
            ])
          })
          @host.checked(() => {
            experiments = call(
              call(result_value, "filter", [
                v((value : V) => {
                  call(available_ids, "has", [prop(value, "experiment_id")])
                }),
              ]),
              "sort",
              [
                v((a : V, b : V) => {
                  call(prop(a, "experiment_id"), "localeCompare", [
                    prop(b, "experiment_id"),
                  ])
                }),
              ],
            )
            experiments
          })
          |> ignore
          @host.checked(() => {
            set_options(
              invoke(el, [v("experiment")]),
              call(experiments, "map", [
                v((value : V) => {
                  obj([
                    ("value", prop(value, "experiment_id")),
                    (
                      "label",
                      fallback(prop(value, "title"), () => {
                        prop(value, "experiment_id")
                      }),
                    ),
                  ])
                }),
              ]),
              v("No recordings registered"),
            )
          })
          |> ignore
          if truthy(v(!truthy(prop(experiments, "length")))) {
            @host.checked(() => {
              set_status(v("No 3D recordings are registered yet."), undef())
            })
            |> ignore
            return undef()
          }
          let next_id_value : V = @host.checked(() => {
            if truthy(
                call(experiments, "some", [
                  v((value : V) => {
                    v(same(prop(value, "experiment_id"), selected_id))
                  }),
                ]),
              ) {
              selected_id
            } else {
              prop(
                fallback(
                  call(experiments, "find", [
                    v((value : V) => {
                      call(available_ids, "has", [prop(value, "experiment_id")])
                    }),
                  ]),
                  () => lookup(experiments, v(0)),
                ),
                "experiment_id",
              )
            }
          })
          wait(() => select_experiment(next_id_value, undef(), undef()))
          |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            let error_value = thrown
            if truthy(
                fallback(
                  fallback(disposed, () => v(!same(token, generation))),
                  () => v(same(prop(error_value, "name"), v("AbortError"))),
                ),
              ) {
              return undef()
            }
            @host.checked(() => {
              set_options(
                invoke(el, [v("experiment")]),
                sequence([]),
                v("Experiment list unavailable"),
              )
            })
            |> ignore
            @host.checked(() => {
              set_status(prop(error_value, "message"), v(true))
            })
            |> ignore
          }
        }
      }
      undef()
    })
  }
  fn start_refresh() -> V {
    ({
      pending = refresh()
      pending
    })
    |> ignore
    return pending
  }
  fn suspend() -> V {
    pause(undef()) |> ignore
    if truthy(v(same(call(pane, "getAttribute", [v("aria-busy")]), v("true")))) {
      ({
        generation = combine(generation, v(1))
        generation
      })
      |> ignore
      optional_method(list_request, "abort", []) |> ignore
      optional_method(replay_request, "abort", []) |> ignore
      clear_recording() |> ignore
      put(invoke(el, [v("refresh")]), "disabled", v(false)) |> ignore
      call(pane, "setAttribute", [v("aria-busy"), v("false")]) |> ignore
      ({
        initialized = v(false)
        initialized
      })
      |> ignore
      set_status(
        v(
          "Replay loading paused. Reopen the replay pane or refresh to load the recording.",
        ),
        undef(),
      )
      |> ignore
    }
    undef()
  }
  invoke(listen, [
    pane,
    v("toggle"),
    v(() => {
      if truthy(v(!truthy(prop(pane, "open")))) {
        suspend() |> ignore
        return undef()
      }
      if truthy(
          then_value(
            then_value(v(!truthy(embedded)), () => invoke(is_visible, [])),
            () => v(!truthy(initialized)),
          ),
        ) {
        start_refresh() |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(el, [v("refresh")]),
    v("click"),
    v(() => {
      ({
        pending = if truthy(embedded) {
          select_experiment(
            prop(invoke(el, [v("experiment")]), "value"),
            v(true),
            undef(),
          )
        } else {
          start_refresh()
        }
        pending
      })
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(el, [v("experiment")]),
    v("change"),
    v(() => {
      ({
        pending = select_experiment(
          prop(invoke(el, [v("experiment")]), "value"),
          undef(),
          undef(),
        )
        pending
      })
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(el, [v("action")]),
    v("change"),
    v(() => select_clip(prop(invoke(el, [v("action")]), "value"), undef())),
  ])
  |> ignore
  invoke(listen, [invoke(el, [v("play")]), v("click"), v(play)]) |> ignore
  invoke(listen, [
    invoke(el, [v("prev")]),
    v("click"),
    v(() => seek(adjacent_replay_time(sample_times, time, v(-1.0)))),
  ])
  |> ignore
  invoke(listen, [
    invoke(el, [v("next")]),
    v("click"),
    v(() => seek(adjacent_replay_time(sample_times, time, v(1)))),
  ])
  |> ignore
  invoke(listen, [
    invoke(el, [v("restart")]),
    v("click"),
    v(() => then_value(sampler, () => seek(prop(sampler, "startTime")))),
  ])
  |> ignore
  invoke(listen, [
    invoke(el, [v("time")]),
    v("pointerdown"),
    v(() => pause(v(true))),
  ])
  |> ignore
  invoke(listen, [
    invoke(el, [v("time")]),
    v("input"),
    v(() => {
      seek(
        invoke(global_value("Number"), [prop(invoke(el, [v("time")]), "value")]),
      )
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(el, [v("time")]),
    v("keydown"),
    v((event : V) => {
      if truthy(v(!truthy(sampler))) {
        return undef()
      }
      let directions : V = obj([
        ("ArrowLeft", v(-1.0)),
        ("ArrowDown", v(-1.0)),
        ("ArrowRight", v(1)),
        ("ArrowUp", v(1)),
      ])
      if truthy(
          call(global_value("Reflect"), "has", [directions, prop(event, "key")]),
        ) {
        call(event, "preventDefault", []) |> ignore
        seek(
          adjacent_replay_time(
            sample_times,
            time,
            lookup(directions, prop(event, "key")),
          ),
        )
        |> ignore
      } else if truthy(
          fallback(v(same(prop(event, "key"), v("Home"))), () => {
            v(same(prop(event, "key"), v("End")))
          }),
        ) {
        call(event, "preventDefault", []) |> ignore
        seek(
          if truthy(v(same(prop(event, "key"), v("Home")))) {
            prop(sampler, "startTime")
          } else {
            prop(sampler, "endTime")
          },
        )
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    invoke(el, [v("speed")]),
    v("change"),
    v(() => {
      ({
        anchor_wall = absent
        anchor_wall
      })
      |> ignore
      ({
        anchor_time = time
        anchor_time
      })
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [invoke(el, [v("reference")]), v("change"), v(render_time)])
  |> ignore
  invoke(listen, [
    invoke(el, [v("fit")]),
    v("click"),
    v(() => optional_method(viewer, "fitCamera", [])),
  ])
  |> ignore
  if truthy(dialog) {
    invoke(listen, [dialog, v("close"), v(suspend)]) |> ignore
  }
  invoke(listen, [
    document,
    v("visibilitychange"),
    v(() => {
      if truthy(prop(document, "hidden")) {
        pause(v(true)) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [window, v("pagehide"), v(() => pause(v(true)))]) |> ignore
  let open_observer : V = make(prop(window, "MutationObserver"), [
    v(() => {
      if truthy(v(!truthy(invoke(is_visible, [])))) {
        suspend() |> ignore
      } else if truthy(
          then_value(prop(pane, "open"), () => v(!truthy(initialized))),
        ) {
        start_refresh() |> ignore
      }
      undef()
    }),
  ])
  if truthy(dialog) {
    call(open_observer, "observe", [
      dialog,
      obj([("attributes", v(true)), ("attributeFilter", sequence([v("open")]))]),
    ])
    |> ignore
  }
  return obj([
    ("refresh", v(start_refresh)),
    (
      "selectExperiment",
      v((id : V, saved : V) => {
        ({
          pending = select_experiment(id, v(false), saved)
          pending
        })
        |> ignore
        return pending
      }),
    ),
    (
      "setActive",
      v((value : V) => {
        ({
          active = value
          active
        })
        |> ignore
        put(pane, "open", value) |> ignore
        if truthy(v(!truthy(value))) {
          suspend() |> ignore
        }
        undef()
      }),
    ),
    ("selectClip", v(select_clip)),
    ("seek", v(seek)),
    ("pause", v(pause)),
    ("whenIdle", v(() => { return pending })),
    (
      "dispose",
      v(() => {
        ({
          disposed = v(true)
          disposed
        })
        |> ignore
        ({
          generation = combine(generation, v(1))
          generation
        })
        |> ignore
        optional_method(list_request, "abort", []) |> ignore
        optional_method(replay_request, "abort", []) |> ignore
        pause(undef()) |> ignore
        dispose_viewer() |> ignore
        call(events, "abort", []) |> ignore
        call(open_observer, "disconnect", []) |> ignore
        call(pane, "remove", []) |> ignore
        undef()
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  seconds.val = v((value : V) => {
    v(string(call(value, "toFixed", [v(3)])) + " s")
  })
  obj([
    ("replayAssetUrl", v(replay_asset_url)),
    ("replaySampleTimes", v(replay_sample_times)),
    ("adjacentReplayTime", v(adjacent_replay_time)),
    ("mountLearningReplay", v(mount_learning_replay)),
  ])
}
