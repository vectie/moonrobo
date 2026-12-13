///|
using @host {
  type V,
  v,
  prop,
  global_value,
  call,
  invoke,
  obj,
  merge,
  sequence,
  coalesce,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([
    (
      "default",
      invoke(prop(prop(api_bindings, "dependency_0"), "defineConfig"), [
        v((arg_0 : V) => {
          let group_127 : V = arg_0
          let mode : V = prop(group_127, "mode")
          let env : V = invoke(
            prop(prop(api_bindings, "dependency_0"), "loadEnv"),
            [mode, call(global_value("process"), "cwd", []), v("MOONROBO_E1_")],
          )
          return obj([
            (
              "server",
              obj([
                ("host", v("127.0.0.1")),
                ("port", v(5300)),
                ("strictPort", v(true)),
              ]),
            ),
            (
              "preview",
              obj([
                ("host", v("127.0.0.1")),
                ("port", v(4300)),
                ("strictPort", v(true)),
              ]),
            ),
            (
              "plugins",
              sequence([
                invoke(prop(prop(api_bindings, "dependency_1"), "e1LivePose"), [
                  coalesce(
                    prop(
                      prop(global_value("process"), "env"),
                      "MOONROBO_E1_LIVE_FILE",
                    ),
                    () => prop(env, "MOONROBO_E1_LIVE_FILE"),
                  ),
                  coalesce(
                    prop(
                      prop(global_value("process"), "env"),
                      "MOONROBO_E1_REPLAY_FILE",
                    ),
                    () => prop(env, "MOONROBO_E1_REPLAY_FILE"),
                  ),
                  coalesce(
                    prop(
                      prop(global_value("process"), "env"),
                      "MOONROBO_E1_POLICY_FILE",
                    ),
                    () => prop(env, "MOONROBO_E1_POLICY_FILE"),
                  ),
                ]),
              ]),
            ),
            (
              "build",
              obj([
                ("outDir", v("dist-e1-live")),
                ("rollupOptions", obj([("input", v("e1-live.html"))])),
              ]),
            ),
          ])
        }),
      ]),
    ),
  ])
}
