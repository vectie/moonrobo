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
  obj,
  sequence,
  fallback,
  coalesce,
  then_value,
  default_value,
  wait,
  promise,
  throw_value,
  wrap_exception,
  fallthrough,
}

///|
let k_recorded_robot : Ref[V] = Ref(undef())

///|
let contexts : Ref[V] = Ref(undef())

///|
fn resolve_robot_context(arg_0 : V) -> V {
  let group_139 : V = default_value(arg_0, () => obj([]))
  let search : V = default_value(prop(group_139, "search"), () => v(""))
  let stored : V = default_value(prop(group_139, "stored"), () => v(""))
  let experiment_robot_ids : V = default_value(
    prop(group_139, "experimentRobotIds"),
    () => obj([]),
  )
  let query : V = make(global_value("URLSearchParams"), [search])
  let explicit : V = call(query, "get", [v("robot")])
  if truthy(call(contexts.val, "has", [explicit])) {
    return explicit
  }
  let owner : V = lookup(
    experiment_robot_ids,
    call(query, "get", [v("experiment")]),
  )
  if truthy(v(same(owner, k_recorded_robot.val))) {
    return owner
  }
  return if truthy(call(contexts.val, "has", [stored])) {
    stored
  } else {
    v("workspace")
  }
}

///|
fn experiments_for_robot(registry : V, robot_id : V) -> V {
  return call(
    fallback(prop(registry, "experiments"), () => sequence([])),
    "filter",
    [
      v((experiment : V) => {
        then_value(
          call(global_value("Object"), "hasOwn", [
            fallback(prop(registry, "experiment_robot_ids"), () => obj([])),
            prop(experiment, "experiment_id"),
          ]),
          () => {
            v(
              same(
                lookup(
                  prop(registry, "experiment_robot_ids"),
                  prop(experiment, "experiment_id"),
                ),
                robot_id,
              ),
            )
          },
        )
      }),
    ],
  )
}

///|
fn assert_robot_replay(replay : V, robot_id : V) -> V {
  if truthy(
      fallback(v(!same(robot_id, k_recorded_robot.val)), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [
                v("(?:^|:)unitree_g1\\/[^:]+\\.xml$"),
                v(""),
              ]),
              "test",
              [fallback(opt(prop(replay, "source"), "model_ref"), () => v(""))],
            ),
          ),
        )
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("This recording belongs to a different robot."),
      ]),
    )
  }
  return replay
}

///|
fn install_robot_context(arg_0 : V) -> V {
  let group_1132 : V = default_value(arg_0, () => obj([]))
  let host_url : V = default_value(prop(group_1132, "hostUrl"), () => v(""))
  let window : V = default_value(prop(group_1132, "window"), () => {
    global_value("globalThis")
  })
  let fetch_impl : V = default_value(prop(group_1132, "fetchImpl"), () => {
    call(prop(global_value("globalThis"), "fetch"), "bind", [
      global_value("globalThis"),
    ])
  })
  let mut stored : V = v("")
  let mut registry_request : V = undef()
  let attempted = wrap_exception(() => {
    ({
      stored = fallback(
        call(prop(window, "localStorage"), "getItem", [v("moonrobo.robot")]),
        () => v(""),
      )
      stored
    })
    |> ignore
    fallthrough
  })
  match attempted {
    Ok(value) => if !same(value, fallthrough) { return value }
    Err(thrown) => ignore(thrown)
  }
  let search : V = prop(prop(window, "location"), "search")
  let query : V = make(global_value("URLSearchParams"), [search])
  fn load_registry() -> V {
    ({
      registry_request = coalesce(registry_request, () => {
        call(
          invoke(
            v(() => {
              promise(() => {
                let response : V = wait(() => {
                  invoke(fetch_impl, [
                    v(
                      string(
                        call(host_url, "replace", [
                          make(global_value("RegExp"), [v("\\/$"), v("")]),
                          v(""),
                        ]),
                      ) +
                      "/api/moondata/learning-experiments",
                    ),
                    obj([
                      (
                        "signal",
                        call(global_value("AbortSignal"), "timeout", [v(6000)]),
                      ),
                    ]),
                  ])
                })
                if truthy(v(!truthy(prop(response, "ok")))) {
                  return @host.reject(
                    make(global_value("Error"), [
                      v("Could not load the experiment registry."),
                    ]),
                  )
                }
                return wait(() => call(response, "json", []))
              })
            }),
            [],
          ),
          "catch",
          [
            v((error_value : V) => {
              ({
                registry_request = undef()
                registry_request
              })
              |> ignore
              return throw_value(error_value)
            }),
          ],
        )
      })
      registry_request
    })
    |> ignore
    return registry_request
  }
  put(
    window,
    "__MOONROBO_ROBOT_CONTEXT",
    resolve_robot_context(obj([("search", search), ("stored", stored)])),
  )
  |> ignore
  put(
    window,
    "__moonroboRememberRobot",
    v((value : V) => {
      if truthy(v(!truthy(call(contexts.val, "has", [value])))) {
        return undef()
      }
      put(window, "__MOONROBO_ROBOT_CONTEXT", value) |> ignore
      let attempted = wrap_exception(() => {
        call(prop(window, "localStorage"), "setItem", [
          v("moonrobo.robot"),
          value,
        ])
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => ignore(thrown)
      }
      let url : V = make(global_value("URL"), [
        prop(prop(window, "location"), "href"),
      ])
      call(prop(url, "searchParams"), "set", [v("robot"), value]) |> ignore
      if truthy(
          then_value(v(!same(value, k_recorded_robot.val)), () => {
            call(prop(url, "searchParams"), "has", [v("experiment")])
          }),
        ) {
        call(prop(url, "searchParams"), "delete", [v("experiment")]) |> ignore
        call(prop(url, "searchParams"), "delete", [v("view")]) |> ignore
      }
      call(prop(window, "history"), "replaceState", [
        prop(prop(window, "history"), "state"),
        v(""),
        url,
      ])
      |> ignore
      undef()
    }),
  )
  |> ignore
  let ready : V = if truthy(
      then_value(call(query, "get", [v("experiment")]), () => {
        v(
          !truthy(call(contexts.val, "has", [call(query, "get", [v("robot")])])),
        )
      }),
    ) {
    call(
      call(load_registry(), "then", [
        v((registry : V) => {
          put(
            window,
            "__MOONROBO_ROBOT_CONTEXT",
            resolve_robot_context(
              obj([
                ("search", search),
                ("stored", stored),
                ("experimentRobotIds", prop(registry, "experiment_robot_ids")),
              ]),
            ),
          )
          |> ignore
          undef()
        }),
      ]),
      "catch",
      [v(() => undef())],
    )
  } else {
    call(global_value("Promise"), "resolve", [])
  }
  return obj([("loadRegistry", v(load_registry)), ("ready", ready)])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  k_recorded_robot.val = v("g1-simulation")
  contexts.val = make(global_value("Set"), [
    sequence([v("workspace"), k_recorded_robot.val]),
  ])
  obj([
    ("RECORDED_ROBOT", k_recorded_robot.val),
    ("resolveRobotContext", v(resolve_robot_context)),
    ("experimentsForRobot", v(experiments_for_robot)),
    ("assertRobotReplay", v(assert_robot_replay)),
    ("installRobotContext", v(install_robot_context)),
  ])
}
