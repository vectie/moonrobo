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
  truthy,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "leaving recorded work clears only its deep link and keeps browser history state",
      ),
      v(() => {
        let state : V = obj([("moonroboView", v(true)), ("page", v(1))])
        let window : V = obj([
          (
            "location",
            make(global_value("URL"), [
              v(
                "http://localhost/?robot=g1-simulation&experiment=first&view=replay&lang=en",
              ),
            ]),
          ),
          (
            "history",
            obj([
              ("state", state),
              (
                "replaceState",
                v((next : V, __value : V, url : V) => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [next, state],
                  )
                  |> ignore
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [prop(url, "search"), v("?robot=workspace&lang=en")],
                  )
                  |> ignore
                  undef()
                }),
              ),
            ]),
          ),
        ])
        invoke(
          prop(prop(api_bindings, "dependency_2"), "installRobotContext"),
          [obj([("window", window)])],
        )
        |> ignore
        call(window, "__moonroboRememberRobot", [v("workspace")]) |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("ordinary and explicit robot launches do not wait for the registry"),
      v(() => {
        promise(() => {
          for
            search in entries(
              sequence([v(""), v("?robot=g1-simulation&experiment=recorded")]),
            ) {
            let window : V = obj([
              ("location", obj([("search", search)])),
              ("localStorage", obj([("getItem", v(() => v("")))])),
            ])
            let mut requests : V = v(0)
            let group_966 : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_2"), "installRobotContext"),
                [
                  obj([
                    ("window", window),
                    (
                      "fetchImpl",
                      v(() => {
                        promise(() => {
                          @host.checked(() => {
                            requests = combine(requests, v(1))
                            requests
                          })
                          |> ignore
                          undef()
                        })
                      }),
                    ),
                  ]),
                ],
              )
            })
            let ready : V = prop(group_966, "ready")
            wait(() => ready) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [requests, v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(window, "__MOONROBO_ROBOT_CONTEXT"),
                  if truthy(search) {
                    v("g1-simulation")
                  } else {
                    v("workspace")
                  },
                ],
              )
            })
            |> ignore
          }
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "legacy links resolve from the registry and failed registry requests can be retried",
      ),
      v(() => {
        promise(() => {
          let registry : V = obj([
            ("experiment_robot_ids", obj([("recorded", v("g1-simulation"))])),
          ])
          let window : V = obj([
            ("location", obj([("search", v("?experiment=recorded"))])),
            ("localStorage", obj([("getItem", v(() => v("")))])),
          ])
          let mut requests : V = v(0)
          let fetch_impl : V = v(() => {
            promise(() => {
              @host.checked(() => {
                requests = combine(requests, v(1))
                requests
              })
              |> ignore
              return obj([
                ("ok", v(true)),
                ("json", v(() => promise(() => { return registry }))),
              ])
            })
          })
          let context : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_2"), "installRobotContext"),
              [obj([("window", window), ("fetchImpl", fetch_impl)])],
            )
          })
          wait(() => prop(context, "ready")) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(window, "__MOONROBO_ROBOT_CONTEXT"),
              v("g1-simulation"),
            ])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => call(context, "loadRegistry", [])),
            registry,
          ])
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              requests,
              v(1),
            ])
          })
          |> ignore
          let retry : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_2"), "installRobotContext"),
              [
                obj([
                  ("window", window),
                  (
                    "fetchImpl",
                    v(() => {
                      promise(() => {
                        if truthy(
                            v(
                              same(
                                {
                                  requests = combine(requests, v(1))
                                  requests
                                },
                                v(2),
                              ),
                            ),
                          ) {
                          obj([("ok", v(false))])
                        } else {
                          obj([
                            ("ok", v(true)),
                            (
                              "json",
                              v(() => promise(() => { return registry })),
                            ),
                          ])
                        }
                      })
                    }),
                  ),
                ]),
              ],
            )
          })
          wait(() => prop(retry, "ready")) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(window, "__MOONROBO_ROBOT_CONTEXT"),
              v("workspace"),
            ])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => call(retry, "loadRegistry", [])),
            registry,
          ])
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              requests,
              v(3),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "explicit robot selection survives stale experiment links; shared links select their registered robot",
      ),
      v(() => {
        let experiment_robot_ids : V = obj([("recorded", v("g1-simulation"))])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(
            prop(prop(api_bindings, "dependency_2"), "resolveRobotContext"),
            [
              obj([
                ("search", v("?robot=workspace&experiment=recorded")),
                ("stored", v("g1-simulation")),
                ("experimentRobotIds", experiment_robot_ids),
              ]),
            ],
          ),
          v("workspace"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(
            prop(prop(api_bindings, "dependency_2"), "resolveRobotContext"),
            [
              obj([
                ("search", v("?experiment=recorded")),
                ("stored", v("workspace")),
                ("experimentRobotIds", experiment_robot_ids),
              ]),
            ],
          ),
          v("g1-simulation"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(
            prop(prop(api_bindings, "dependency_2"), "resolveRobotContext"),
            [obj([("stored", v("g1-simulation"))])],
          ),
          v("g1-simulation"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(
            prop(prop(api_bindings, "dependency_2"), "resolveRobotContext"),
            [
              obj([
                ("search", v("?robot=unknown&experiment=unregistered")),
                ("stored", v("unknown")),
              ]),
            ],
          ),
          v("workspace"),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "experiment ownership is derived from source manifests and missing ownership is excluded",
      ),
      v(() => {
        let registry : V = obj([
          (
            "experiments",
            call(sequence([v("g1"), v("e1"), v("missing")]), "map", [
              v((experiment_id : V) => obj([("experiment_id", experiment_id)])),
            ]),
          ),
          (
            "experiment_robot_ids",
            obj([("g1", v("g1-simulation")), ("e1", v("noetix-e1-lab-01"))]),
          ),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          call(
            invoke(
              prop(prop(api_bindings, "dependency_2"), "experimentsForRobot"),
              [registry, v("g1-simulation")],
            ),
            "map",
            [v((e : V) => prop(e, "experiment_id"))],
          ),
          sequence([v("g1")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          call(
            invoke(
              prop(prop(api_bindings, "dependency_2"), "experimentsForRobot"),
              [registry, v("noetix-e1-lab-01")],
            ),
            "map",
            [v((e : V) => prop(e, "experiment_id"))],
          ),
          sequence([v("e1")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          invoke(
            prop(prop(api_bindings, "dependency_2"), "experimentsForRobot"),
            [
              obj([("experiments", prop(registry, "experiments"))]),
              v("g1-simulation"),
            ],
          ),
          sequence([]),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "model and replay reject a foreign or unidentified robot instead of substituting geometry",
      ),
      v(() => {
        let g1 : V = obj([
          (
            "source",
            obj([
              (
                "model_ref",
                v("mujoco-menagerie:revision:unitree_g1/scene_mjx.xml"),
              ),
            ]),
          ),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(
            prop(prop(api_bindings, "dependency_2"), "assertRobotReplay"),
            [g1, v("g1-simulation")],
          ),
          g1,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_2"), "assertRobotReplay"),
              [g1, v("workspace")],
            )
          }),
          make(global_value("RegExp"), [v("different robot"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_2"), "assertRobotReplay"),
              [
                obj([
                  ("source", obj([("model_ref", v("unitree_h1/scene.xml"))])),
                ]),
                v("g1-simulation"),
              ],
            )
          }),
          make(global_value("RegExp"), [v("different robot"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_2"), "assertRobotReplay"),
              [obj([]), v("g1-simulation")],
            )
          }),
          make(global_value("RegExp"), [v("different robot"), v("")]),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    obj([])
  })
}
