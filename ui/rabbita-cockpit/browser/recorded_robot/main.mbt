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
  fallback,
  then_value,
  default_value,
  optional_method,
  wait,
  promise,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
fn mount_recorded_robot(arg_0 : V) -> V {
  let group_405 : V = arg_0
  let app : V = prop(group_405, "app")
  let parking : V = prop(group_405, "parking")
  let load_registry : V = prop(group_405, "loadRegistry")
  let host_url : V = default_value(prop(group_405, "hostUrl"), () => v(""))
  let fetch_impl : V = default_value(prop(group_405, "fetchImpl"), () => {
    call(prop(global_value("globalThis"), "fetch"), "bind", [
      global_value("globalThis"),
    ])
  })
  let document : V = prop(app, "ownerDocument")
  let window : V = prop(document, "defaultView")
  let root : V = call(document, "createElement", [v("section")])
  put(root, "className", v("recorded-robot")) |> ignore
  put(
    root,
    "innerHTML",
    v(
      "<div class=\"recorded-robot-viewport\" aria-label=\"Robot model\"></div><p class=\"recorded-robot-status\" role=\"status\"></p><button class=\"recorded-robot-fit icon-action\" type=\"button\" title=\"Fit robot in view\" aria-label=\"Fit robot in view\" disabled><span class=\"robo-glyph glyph-focus\" aria-hidden=\"true\"></span></button>",
    ),
  )
  |> ignore
  call(parking, "append", [root]) |> ignore
  let viewport : V = call(root, "querySelector", [v(".recorded-robot-viewport")])
  let status : V = call(root, "querySelector", [v("[role=\"status\"]")])
  let fit : V = call(root, "querySelector", [v("button")])
  let mut viewer : V = undef()
  let mut experiment_id : V = v("")
  let mut preferred : V = call(
    make(global_value("URLSearchParams"), [
      prop(prop(window, "location"), "search"),
    ]),
    "get",
    [v("experiment")],
  )
  let mut generation : V = v(0)
  let mut disposed : V = v(false)
  fn load() -> V {
    promise(() => {
      let mut registry : V = undef()
      if truthy(v(!truthy(viewer))) {
        @host.checked(() => {
          put(status, "textContent", v("Loading 3D recording…"))
        })
        |> ignore
      }
      let attempted = wrap_async(() => {
        ({
          registry = wait(() => invoke(load_registry, []))
          registry
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          ignore(thrown)
          if truthy(v(!truthy(disposed))) {
            @host.checked(() => {
              put(
                status,
                "textContent",
                v("Could not load the experiment registry."),
              )
            })
            |> ignore
          }
          return undef()
        }
      }
      if truthy(disposed) {
        return undef()
      }
      let eligible : V = @host.checked(() => {
        call(
          call(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "experimentsForRobot"),
              [
                registry,
                prop(prop(api_bindings, "dependency_3"), "RECORDED_ROBOT"),
              ],
            ),
            "filter",
            [
              v((value : V) => {
                optional_method(
                  prop(registry, "replay_experiment_ids"),
                  "includes",
                  [prop(value, "experiment_id")],
                )
              }),
            ],
          ),
          "sort",
          [
            v((a : V, b : V) => {
              call(prop(a, "experiment_id"), "localeCompare", [
                prop(b, "experiment_id"),
              ])
            }),
          ],
        )
      })
      let id : V = @host.checked(() => {
        fallback(
          opt(
            call(eligible, "find", [
              v((value : V) => v(same(prop(value, "experiment_id"), preferred))),
            ]),
            "experiment_id",
          ),
          () => opt(lookup(eligible, v(0)), "experiment_id"),
        )
      })
      if truthy(then_value(id, () => v(same(id, experiment_id)))) {
        return undef()
      }
      let token : V = {
        generation = combine(generation, v(1))
        generation
      }
      optional_method(viewer, "dispose", []) |> ignore
      @host.checked(() => {
        viewer = undef()
        viewer
      })
      |> ignore
      @host.checked(() => put(fit, "disabled", v(true))) |> ignore
      @host.checked(() => {
        call(global_value("Reflect"), "deleteProperty", [
          prop(viewport, "dataset"),
          v("modelSha256"),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(global_value("Reflect"), "deleteProperty", [
          prop(viewport, "dataset"),
          v("experiment"),
        ])
      })
      |> ignore
      if truthy(v(!truthy(id))) {
        @host.checked(() => {
          put(status, "textContent", v("No 3D recordings are registered yet."))
        })
        |> ignore
        return undef()
      }
      @host.checked(() => {
        experiment_id = id
        experiment_id
      })
      |> ignore
      @host.checked(() => {
        put(status, "textContent", v("Loading 3D recording…"))
      })
      |> ignore
      let attempted = wrap_async(() => {
        let response : V = wait(() => {
          invoke(fetch_impl, [
            v(
              string(
                call(host_url, "replace", [
                  make(global_value("RegExp"), [v("\\/$"), v("")]),
                  v(""),
                ]),
              ) +
              "/api/moondata/learning-experiments/" +
              string(invoke(global_value("encodeURIComponent"), [id])) +
              "/replay",
            ),
          ])
        })
        if truthy(v(!truthy(prop(response, "ok")))) {
          return @host.reject(
            make(global_value("Error"), [v("No 3D recording available")]),
          )
        }
        let replay : V = {
          let arguments : FixedArray[V] = [
            invoke(
              prop(prop(api_bindings, "dependency_1"), "validatePoseReplay"),
              [wait(() => call(response, "json", []))],
            ),
            prop(prop(api_bindings, "dependency_3"), "RECORDED_ROBOT"),
          ]
          @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_3"), "assertRobotReplay"),
              arguments,
            )
          })
        }
        if truthy(v(!same(prop(replay, "experiment_id"), id))) {
          return @host.reject(
            make(global_value("Error"), [
              v("This recording belongs to a different experiment."),
            ]),
          )
        }
        if truthy(fallback(disposed, () => v(!same(token, generation)))) {
          return undef()
        }
        let track : V = optional_method(
          opt(lookup(prop(replay, "clips"), v(0)), "tracks"),
          "find",
          [v((value : V) => v(same(prop(value, "kind"), v("physics"))))],
        )
        if truthy(v(!truthy(track))) {
          return @host.reject(
            make(global_value("Error"), [v("No 3D recording available")]),
          )
        }
        let created : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_0"), "createPoseReplayViewer"),
            [
              obj([
                ("mount", viewport),
                ("followTheme", v(true)),
                (
                  "dark",
                  v(
                    !same(
                      prop(
                        prop(prop(document, "documentElement"), "dataset"),
                        "theme",
                      ),
                      v("light"),
                    ),
                  ),
                ),
                (
                  "allowedAssetOrigins",
                  sequence([
                    prop(
                      make(global_value("URL"), [
                        fallback(host_url, () => {
                          prop(prop(window, "location"), "origin")
                        }),
                        prop(prop(window, "location"), "href"),
                      ]),
                      "origin",
                    ),
                  ]),
                ),
                (
                  "resolveAssetUrl",
                  v((geometry : V) => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "replayAssetUrl"),
                      [host_url, id, geometry],
                    )
                  }),
                ),
                (
                  "onStatus",
                  v((value : V) => {
                    if truthy(v(same(token, generation))) {
                      put(
                        status,
                        "textContent",
                        if truthy(v(same(prop(value, "state"), v("ready")))) {
                          v("")
                        } else {
                          fallback(prop(value, "message"), () => v(""))
                        },
                      )
                      |> ignore
                    }
                    undef()
                  }),
                ),
              ]),
            ],
          )
        })
        @host.checked(() => {
          viewer = created
          viewer
        })
        |> ignore
        wait(() => call(created, "setModel", [prop(replay, "model")])) |> ignore
        if truthy(fallback(disposed, () => v(!same(token, generation)))) {
          @host.checked(() => call(created, "dispose", [])) |> ignore
          return undef()
        }
        @host.checked(() => {
          call(created, "setFrame", [
            prop(track, "id"),
            lookup(prop(track, "frames"), v(0)),
            obj([("kind", v("physics")), ("visible", v(true))]),
          ])
        })
        |> ignore
        @host.checked(() => call(created, "fitCamera", [])) |> ignore
        @host.checked(() => put(fit, "disabled", v(false))) |> ignore
        @host.checked(() => {
          put(
            prop(viewport, "dataset"),
            "modelSha256",
            prop(prop(replay, "model"), "sha256"),
          )
        })
        |> ignore
        @host.checked(() => put(prop(viewport, "dataset"), "experiment", id))
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          if truthy(fallback(disposed, () => v(!same(token, generation)))) {
            return undef()
          }
          optional_method(viewer, "dispose", []) |> ignore
          @host.checked(() => {
            viewer = undef()
            viewer
          })
          |> ignore
          @host.checked(() => {
            experiment_id = v("")
            experiment_id
          })
          |> ignore
          @host.checked(() => {
            put(status, "textContent", prop(error_value, "message"))
          })
          |> ignore
        }
      }
      undef()
    })
  }
  fn sync() -> V {
    let slot : V = call(app, "querySelector", [v("#recorded-robot-slot")])
    let destination : V = fallback(slot, () => parking)
    if truthy(v(same(prop(root, "parentNode"), destination))) {
      return undef()
    }
    call(destination, "append", [root]) |> ignore
    if truthy(slot) {
      call(window, "scrollTo", [v(0), v(0)]) |> ignore
      ({
        load() |> ignore
        undef()
      })
      |> ignore
    }
    undef()
  }
  let observer : V = make(prop(window, "MutationObserver"), [v(sync)])
  call(observer, "observe", [
    app,
    obj([("childList", v(true)), ("subtree", v(true))]),
  ])
  |> ignore
  let select_value : V = v((event : V) => {
    ({
      preferred = opt(prop(event, "detail"), "experimentId")
      preferred
    })
    |> ignore
    if truthy(call(app, "querySelector", [v("#recorded-robot-slot")])) {
      ({
        load() |> ignore
        undef()
      })
      |> ignore
    }
    undef()
  })
  call(window, "addEventListener", [
    v("moonrobo:experiment-selected"),
    select_value,
  ])
  |> ignore
  call(fit, "addEventListener", [
    v("click"),
    v(() => optional_method(viewer, "fitCamera", [])),
  ])
  |> ignore
  sync() |> ignore
  return obj([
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
        call(observer, "disconnect", []) |> ignore
        call(window, "removeEventListener", [
          v("moonrobo:experiment-selected"),
          select_value,
        ])
        |> ignore
        optional_method(viewer, "dispose", []) |> ignore
        call(root, "remove", []) |> ignore
        undef()
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("mountRecordedRobot", v(mount_recorded_robot))])
}
