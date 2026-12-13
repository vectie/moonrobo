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
  string,
  number,
  same,
  combine,
  obj,
  sequence,
  entries,
  spread,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(@host.merge([api_bindings, bindings]))
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_rend_probe_0",
      v(() => {
        promise(() => {
          let r : V = wait(() => invoke(prop(api_bindings, "load_0"), []))
          let group_2269 : V = wait(() => {
            invoke(prop(api_bindings, "load_1"), [])
          })
          let create_urdf_transform_editor : V = prop(
            group_2269, "createUrdfTransformEditor",
          )
          let k_urdf_transform_commit_event : V = prop(
            group_2269, "URDF_TRANSFORM_COMMIT_EVENT",
          )
          let canvas : V = @host.checked(() => {
            call(global_value("document"), "querySelector", [v("canvas")])
          })
          let renderer : V = @host.checked(() => {
            make(prop(r, "WebGLRenderer"), [obj([("canvas", canvas)])])
          })
          @host.checked(() => call(renderer, "setSize", [v(780), v(520)]))
          |> ignore
          let camera : V = @host.checked(() => {
            make(prop(r, "PerspectiveCamera"), [v(45), v(1.5), v(0.1), v(100)])
          })
          @host.checked(() => put(prop(camera, "position"), "z", v(5)))
          |> ignore
          let scene : V = @host.checked(() => make(prop(r, "Scene"), []))
          let robot_group : V = @host.checked(() => make(prop(r, "Group"), []))
          let part : V = @host.checked(() => {
            make(prop(r, "Mesh"), [
              make(prop(r, "BoxGeometry"), [v(0.35), v(0.35), v(0.35)]),
              make(prop(r, "MeshBasicMaterial"), [obj([("color", v(12303291))])]),
            ])
          })
          @host.checked(() => put(part, "matrixAutoUpdate", v(false))) |> ignore
          @host.checked(() => call(robot_group, "add", [part])) |> ignore
          @host.checked(() => call(scene, "add", [robot_group])) |> ignore
          let orbit_controls : V = @host.checked(() => {
            make(prop(r, "OrbitControls"), [camera, canvas])
          })
          @host.checked(() => call(orbit_controls, "update", [])) |> ignore
          let editor : V = @host.checked(() => {
            invoke(create_urdf_transform_editor, [
              obj([
                ("mount", prop(global_value("document"), "body")),
                ("scene", scene),
                ("camera", camera),
                ("renderer", renderer),
                ("robotGroup", robot_group),
                ("orbitControls", orbit_controls),
              ]),
            ])
          })
          let visual : V = obj([("link_name", v("test")), ("index", v(0))])
          @host.checked(() => {
            call(editor, "setViewport", [
              obj([
                ("links", sequence([obj([("name", v("test"))])])),
                ("visuals", sequence([visual])),
                ("visual_instances", sequence([visual])),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(editor, "setSelection", [v("visual:test:0"), part])
          })
          |> ignore
          @host.checked(() => {
            call(global_value("window"), "addEventListener", [
              k_urdf_transform_commit_event,
              v((e : V) => {
                put(global_value("window"), "commit", prop(e, "detail"))
                |> ignore
                undef()
              }),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(
              global_value("window"),
              "redraw",
              v(() => call(renderer, "render", [scene, camera])),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              global_value("window"),
              "teardown",
              v(() => {
                call(editor, "dispose", []) |> ignore
                call(orbit_controls, "dispose", []) |> ignore
                call(renderer, "dispose", []) |> ignore
                return prop(prop(renderer, "resources"), "size")
              }),
            )
          })
          |> ignore
          @host.checked(() => call(global_value("window"), "redraw", []))
          |> ignore
          undef()
        })
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_rend_probe_1",
      v(() => call(global_value("window"), "redraw", [])),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_rend_probe_2",
      v(() => {
        call(global_value("JSON"), "parse", [
          prop(
            prop(prop(global_value("document"), "body"), "dataset"),
            "meshViewerTransformDraft",
          ),
        ])
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_rend_probe_3",
      v(() => {
        prop(
          prop(
            prop(
              call(global_value("JSON"), "parse", [
                prop(
                  prop(prop(global_value("document"), "body"), "dataset"),
                  "meshViewerTransformDraft",
                ),
              ]),
              "local",
            ),
            "xyz",
          ),
          "x",
        )
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_rend_probe_4",
      v(() => call(global_value("window"), "redraw", [])),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_rend_probe_5",
      v(() => prop(global_value("window"), "commit")),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_rend_probe_6",
      v(() => call(global_value("window"), "teardown", [])),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_rend_probe_7",
      v(() => {
        v(
          !same(
            prop(
              call(global_value("document"), "querySelector", [v("output")]),
              "value",
            ),
            v("starting"),
          ),
        )
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_rend_probe_8",
      v(() => {
        promise(() => {
          let group_5639 : V = wait(() => {
            invoke(prop(api_bindings, "load_2"), [])
          })
          let viewer : V = prop(group_5639, "Viewer")
          let group_5694 : V = wait(() => {
            invoke(prop(api_bindings, "load_3"), [])
          })
          let dynamics : V = prop(group_5694, "dynamics")
          let visuals : V = prop(group_5694, "visuals")
          let engine : V = {
            let arguments : FixedArray[V] = [
              {
                let pending_item = call(
                  wait(() => {
                    invoke(global_value("fetch"), [
                      v("../public/heldout/g1-model/scene.xml"),
                    ])
                  }),
                  "text",
                  [],
                )
                wait(() => pending_item)
              },
            ]
            @host.checked(() => invoke(dynamics, arguments))
          }
          let files : V = @host.checked(() => make(global_value("Map"), []))
          for
            name in entries(
              make(global_value("Set"), [
                sequence(
                  spread([
                    v(
                      call(global_value("Array"), "from", [
                        prop(engine, "meshes"),
                      ]),
                    ),
                    v(
                      call(global_value("Array"), "from", [
                        prop(engine, "colliders"),
                      ]),
                    ),
                  ]).cast(),
                ),
              ]),
            ) {
            call(files, "set", [
              name,
              make(global_value("Uint8Array"), [
                {
                  let pending_item = call(
                    wait(() => {
                      invoke(global_value("fetch"), [combine(v("/"), name)])
                    }),
                    "arrayBuffer",
                    [],
                  )
                  wait(() => pending_item)
                },
              ]),
            ])
            |> ignore
          }
          @host.checked(() => call(engine, "attach", [files])) |> ignore
          let data : V = @host.checked(() => call(engine, "createState", []))
          @host.checked(() => put(prop(data, "qpos"), string(v(2)), v(0.8)))
          |> ignore
          @host.checked(() => put(prop(data, "qpos"), string(v(3)), v(1)))
          |> ignore
          @host.checked(() => call(engine, "evaluate", [data, v(4)])) |> ignore
          let model : V = @host.checked(() => invoke(visuals, [engine, files]))
          let viewer : V = @host.checked(() => {
            make(viewer, [
              call(global_value("document"), "querySelector", [v("canvas")]),
              model,
              v(() => undef()),
            ])
          })
          let sim : V = obj([
            ("clip", sequence([obj([("p", sequence([v(0), v(0), v(0.8)]))])])),
            ("data", data),
            ("refData", data),
            ("wmData", data),
            ("prediction", v(true)),
          ])
          @host.checked(() => call(viewer, "update", [sim])) |> ignore
          let gl : V = @host.checked(() => {
            call(prop(viewer, "renderer"), "getContext", [])
          })
          let all : V = prop(
            prop(prop(prop(viewer, "renderer"), "info"), "render"),
            "triangles",
          )
          @host.checked(() => put(viewer, "lane", v("physics"))) |> ignore
          @host.checked(() => call(viewer, "update", [sim])) |> ignore
          let solo : V = prop(
            prop(prop(prop(viewer, "renderer"), "info"), "render"),
            "triangles",
          )
          @host.checked(() => put(prop(viewer, "overlay"), "goal", v(true)))
          |> ignore
          @host.checked(() => call(viewer, "update", [sim])) |> ignore
          let ghost : V = prop(
            prop(prop(prop(viewer, "renderer"), "info"), "render"),
            "triangles",
          )
          let pixels : V = @host.checked(() => {
            make(global_value("Uint8Array"), [
              v(
                number(prop(gl, "drawingBufferWidth")) *
                number(prop(gl, "drawingBufferHeight")) *
                4.0,
              ),
            ])
          })
          @host.checked(() => {
            call(gl, "readPixels", [
              v(0),
              v(0),
              prop(gl, "drawingBufferWidth"),
              prop(gl, "drawingBufferHeight"),
              prop(gl, "RGBA"),
              prop(gl, "UNSIGNED_BYTE"),
              pixels,
            ])
          })
          |> ignore
          let colors : V = @host.checked(() => {
            prop(
              make(global_value("Set"), [
                make(global_value("Uint32Array"), [prop(pixels, "buffer")]),
              ]),
              "size",
            )
          })
          @host.checked(() => put(global_value("window"), "checkViewer", viewer))
          |> ignore
          return @host.checked(() => {
            obj([
              ("all", all),
              ("solo", solo),
              ("ghost", ghost),
              ("colors", colors),
              ("gl", call(gl, "getError", [])),
              ("meshes", prop(model, "ngeom")),
            ])
          })
        })
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_rend_probe_9",
      v(() => call(prop(global_value("window"), "checkViewer"), "dispose", [])),
    ),
  )
  undef()
}
