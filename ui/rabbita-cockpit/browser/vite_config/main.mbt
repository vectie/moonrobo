///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  put,
  lookup,
  truthy,
  same,
  obj,
  merge,
  sequence,
  spread,
  fallback,
  coalesce,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let moonrobo_host : Ref[V] = Ref(undef())

///|
let cockpit : Ref[V] = Ref(undef())

///|
let resolve_cockpit_entry : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  moonrobo_host.val = coalesce(
    coalesce(
      prop(prop(global_value("process"), "env"), "VITE_MOONROBO_HOST_URL"),
      () => prop(prop(global_value("process"), "env"), "MOONROBO_HOST_URL"),
    ),
    () => v("http://127.0.0.1:5290"),
  )
  cockpit.val = invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    obj([("mainPkgDir", v("main"))]),
  ])
  resolve_cockpit_entry.val = prop(cockpit.val, "resolveId")
  put(
    cockpit.val,
    "resolveId",
    invoke(v(@host.method_tail), [
      v((receiver : V, source : V, args : V) => {
        return if truthy(
            v(
              same(
                lookup(call(source, "split", [v("?"), v(1)]), v(0)),
                v("/main.js"),
              ),
            ),
          ) {
          call(
            resolve_cockpit_entry.val,
            "call",
            spread([
              sequence([receiver]),
              sequence([source]),
              v(call(global_value("Array"), "from", [args])),
            ]).cast(),
          )
        } else {
          absent
        }
      }),
    ]),
  )
  |> ignore
  obj([
    (
      "default",
      invoke(prop(prop(api_bindings, "dependency_0"), "defineConfig"), [
        v((arg_0 : V) => {
          let group_1014 : V = arg_0
          let mode : V = prop(group_1014, "mode")
          let e1_env : V = invoke(
            prop(prop(api_bindings, "dependency_0"), "loadEnv"),
            [mode, call(global_value("process"), "cwd", []), v("MOONROBO_E1_")],
          )
          return obj([
            (
              "base",
              fallback(
                prop(
                  prop(global_value("process"), "env"),
                  "MOONROBO_PUBLIC_BASE",
                ),
                () => v("/"),
              ),
            ),
            (
              "build",
              obj([
                ("chunkSizeWarningLimit", v(1200)),
                (
                  "rollupOptions",
                  obj([
                    (
                      "input",
                      obj([
                        ("cockpit", v("index.html")),
                        ("results", v("results.html")),
                        ("g1", v("g1.html")),
                        ("e1", v("e1.html")),
                        ("e1Live", v("e1-live.html")),
                        ("compare", v("compare.html")),
                        ("workflow", v("workflow.html")),
                        ("orientation", v("orientation.html")),
                        ("armIk", v("arm-ik.html")),
                      ]),
                    ),
                  ]),
                ),
              ]),
            ),
            (
              "server",
              obj([
                (
                  "proxy",
                  obj([
                    ("/__moonrobo_health", moonrobo_host.val),
                    ("/api", moonrobo_host.val),
                    ("/lepus-project.json", moonrobo_host.val),
                  ]),
                ),
              ]),
            ),
            (
              "plugins",
              sequence([
                invoke(
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "orientationEvidence",
                  ),
                  [],
                ),
                cockpit.val,
                invoke(
                  prop(prop(api_bindings, "dependency_5"), "robotConsoleAsset"),
                  [],
                ),
                invoke(
                  prop(prop(api_bindings, "dependency_2"), "localModelData"),
                  [
                    prop(
                      prop(global_value("process"), "env"),
                      "MOONROBO_G1_DEMO_ROOT",
                    ),
                  ],
                ),
                invoke(prop(prop(api_bindings, "dependency_4"), "e1LivePose"), [
                  prop(e1_env, "MOONROBO_E1_LIVE_FILE"),
                ]),
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "e1TrainingStatus"),
                  [
                    obj([
                      ("host", prop(e1_env, "MOONROBO_E1_SSH_HOST")),
                      ("socket", prop(e1_env, "MOONROBO_E1_SSH_SOCKET")),
                    ]),
                  ],
                ),
              ]),
            ),
          ])
        }),
      ]),
    ),
  ])
}
