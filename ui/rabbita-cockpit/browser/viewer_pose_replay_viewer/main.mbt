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
  then_value,
  default_value,
  optional_method,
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
let k_max_asset_bytes : Ref[V] = Ref(undef())

///|
let k_max_model_asset_bytes : Ref[V] = Ref(undef())

///|
let k_max_asset_vertices : Ref[V] = Ref(undef())

///|
let k_track_colors : Ref[V] = Ref(undef())

///|
fn aborted() -> V {
  return make(global_value("DOMException"), [
    v("Replay model load was superseded"),
    v("AbortError"),
  ])
}

///|
fn primitive_geometry(shape : V) -> V {
  let variant_code = prop(shape, "kind")
  if same(variant_code, v("box")) {
    return make(
      prop(prop(api_bindings, "dependency_0"), "BoxGeometry"),
      spread([v(call(global_value("Array"), "from", [prop(shape, "size")]))]).cast(),
    )
  } else if same(variant_code, v("sphere")) {
    return make(prop(prop(api_bindings, "dependency_0"), "SphereGeometry"), [
      prop(shape, "radius"),
      v(20),
      v(12),
    ])
  } else if same(variant_code, v("ellipsoid")) {
    return call(
      make(prop(prop(api_bindings, "dependency_0"), "SphereGeometry"), [
        v(1),
        v(20),
        v(12),
      ]),
      "scale",
      spread([v(call(global_value("Array"), "from", [prop(shape, "radii")]))]).cast(),
    )
  } else if same(variant_code, v("cylinder")) {
    return call(
      make(prop(prop(api_bindings, "dependency_0"), "CylinderGeometry"), [
        prop(shape, "radius"),
        prop(shape, "radius"),
        prop(shape, "length"),
        v(20),
      ]),
      "rotateX",
      [v(number(prop(global_value("Math"), "PI")) / 2.0)],
    )
  } else if same(variant_code, v("capsule")) {
    return call(
      make(prop(prop(api_bindings, "dependency_0"), "CapsuleGeometry"), [
        prop(shape, "radius"),
        prop(shape, "length"),
        v(8),
        v(16),
      ]),
      "rotateX",
      [v(number(prop(global_value("Math"), "PI")) / 2.0)],
    )
  } else if same(variant_code, v("plane")) {
    return make(prop(prop(api_bindings, "dependency_0"), "PlaneGeometry"), [
      fallback(lookup(prop(shape, "size"), v(0)), () => v(20)),
      fallback(lookup(prop(shape, "size"), v(1)), () => v(20)),
    ])
  } else {
    return throw_value(
      make(global_value("Error"), [
        v("Unsupported primitive " + string(prop(shape, "kind"))),
      ]),
    )
  }
  undef()
}

///|
fn dispose_materials(material : V) -> V {
  for
    entry in entries(
      if truthy(call(global_value("Array"), "isArray", [material])) {
        material
      } else {
        sequence([material])
      },
    ) {
    optional_method(entry, "dispose", []) |> ignore
  }
  undef()
}

///|
fn validate_mesh_geometry(geometry : V, vertex_budget : V) -> V {
  let position : V = call(geometry, "getAttribute", [v("position")])
  if truthy(
      fallback(
        fallback(v(!truthy(position)), () => {
          v(!same(prop(position, "itemSize"), v(3)))
        }),
        () => v(scalar(position, "count") < 3.0),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [v("Mesh contains no triangles")]),
    )
  }
  put(
    vertex_budget,
    "count",
    combine(prop(vertex_budget, "count"), prop(position, "count")),
  )
  |> ignore
  if truthy(
      v(scalar(vertex_budget, "count") > number(k_max_asset_vertices.val)),
    ) {
    return throw_value(
      make(global_value("Error"), [v("Mesh exceeds the vertex budget")]),
    )
  }
  for component in entries(prop(position, "array")) {
    if truthy(
        fallback(
          v(!truthy(call(global_value("Number"), "isFinite", [component]))),
          () => {
            v(
              number(call(global_value("Math"), "abs", [component])) > 1000000.0,
            )
          },
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [v("Mesh contains an invalid vertex")]),
      )
    }
  }
  let index : V = call(geometry, "getIndex", [])
  if truthy(
      v(
        !same(
          v(
            number(
              if truthy(index) {
                prop(index, "count")
              } else {
                prop(position, "count")
              },
            ).mod(3.0),
          ),
          v(0),
        ),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [v("Mesh triangle indices are incomplete")]),
    )
  }
  if truthy(index) {
    for entry in entries(prop(index, "array")) {
      if truthy(
          fallback(v(number(entry) < 0.0), () => {
            v(number(entry) >= scalar(position, "count"))
          }),
        ) {
        return throw_value(
          make(global_value("Error"), [v("Mesh triangle index is out of range")]),
        )
      }
    }
  }
  let normals : V = call(geometry, "getAttribute", [v("normal")])
  if truthy(
      fallback(
        fallback(v(!truthy(normals)), () => {
          v(!same(prop(normals, "count"), prop(position, "count")))
        }),
        () => {
          call(prop(normals, "array"), "some", [
            v((component : V) => {
              v(!truthy(call(global_value("Number"), "isFinite", [component])))
            }),
          ])
        },
      ),
    ) {
    call(geometry, "deleteAttribute", [v("normal")]) |> ignore
    call(geometry, "computeVertexNormals", []) |> ignore
  }
  for
    name in entries(
      call(global_value("Object"), "keys", [prop(geometry, "attributes")]),
    ) {
    if truthy(
        then_value(v(!same(name, v("position"))), () => {
          v(!same(name, v("normal")))
        }),
      ) {
      call(geometry, "deleteAttribute", [name]) |> ignore
    }
  }
  call(geometry, "computeBoundingBox", []) |> ignore
  call(geometry, "computeBoundingSphere", []) |> ignore
  return geometry
}

///|
fn parse_mesh(bytes : V, asset : V) -> V {
  let result_value : V = sequence([])
  let budget : V = obj([("count", v(0))])
  let mut parsed : V = absent
  defer optional_method(parsed, "traverse", [
      v((object_value : V) => {
        optional_method(prop(object_value, "geometry"), "dispose", []) |> ignore
        dispose_materials(prop(object_value, "material")) |> ignore
        undef()
      }),
    ])
    |> ignore
  let attempted = wrap_exception(() => {
    if truthy(call(asset, "endsWith", [v(".stl")])) {
      let geometry : V = call(
        make(prop(prop(api_bindings, "dependency_3"), "STLLoader"), []),
        "parse",
        [prop(bytes, "buffer")],
      )
      call(result_value, "push", [geometry]) |> ignore
      validate_mesh_geometry(geometry, budget) |> ignore
    } else {
      ({
        parsed = call(
          make(prop(prop(api_bindings, "dependency_2"), "OBJLoader"), []),
          "parse",
          [
            call(
              make(global_value("TextDecoder"), [
                v("utf-8"),
                obj([("fatal", v(true))]),
              ]),
              "decode",
              [bytes],
            ),
          ],
        )
        parsed
      })
      |> ignore
      call(parsed, "updateMatrixWorld", [v(true)]) |> ignore
      call(parsed, "traverse", [
        v((object_value : V) => {
          if truthy(v(!truthy(prop(object_value, "isMesh")))) {
            return undef()
          }
          let geometry : V = call(
            call(prop(object_value, "geometry"), "clone", []),
            "applyMatrix4",
            [prop(object_value, "matrixWorld")],
          )
          call(result_value, "push", [geometry]) |> ignore
          validate_mesh_geometry(geometry, budget) |> ignore
          undef()
        }),
      ])
      |> ignore
      if truthy(v(!truthy(prop(result_value, "length")))) {
        return throw_value(
          make(global_value("Error"), [v("OBJ contains no triangle mesh")]),
        )
      }
    }
    return result_value
  })
  match attempted {
    Ok(value) => return value
    Err(thrown) => {
      let error_value = thrown
      for geometry in entries(result_value) {
        call(geometry, "dispose", []) |> ignore
      }
      return throw_value(error_value)
    }
  }
}

///|
fn read_bounded_asset(response : V, budget : V, signal : V) -> V {
  promise(() => {
    let declared : V = @host.checked(() => {
      invoke(global_value("Number"), [
        call(prop(response, "headers"), "get", [v("content-length")]),
      ])
    })
    if truthy(
        @host.checked(() => {
          then_value(call(global_value("Number"), "isFinite", [declared]), () => {
            v(number(declared) > number(k_max_asset_bytes.val))
          })
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [v("Replay mesh exceeds 32 MiB")]),
      )
    }
    let mut count : V = v(0)
    let chunks : V = sequence([])
    let reader : V = optional_method(prop(response, "body"), "getReader", [])
    if truthy(reader) {
      defer @host.checked(() => call(reader, "releaseLock", [])) |> ignore
      let attempted = wrap_async(() => {
        while truthy(v(true)) {
          if truthy(prop(signal, "aborted")) {
            return @host.reject(aborted())
          }
          let group_4376 : V = wait(() => call(reader, "read", []))
          let done : V = prop(group_4376, "done")
          let value : V = prop(group_4376, "value")
          if truthy(done) {
            break
          }
          @host.checked(() => {
            count = combine(count, prop(value, "byteLength"))
            count
          })
          |> ignore
          @host.checked(() => {
            put(
              budget,
              "bytes",
              combine(prop(budget, "bytes"), prop(value, "byteLength")),
            )
          })
          |> ignore
          if truthy(
              fallback(v(number(count) > number(k_max_asset_bytes.val)), () => {
                v(
                  number(prop(budget, "bytes")) >
                  number(k_max_model_asset_bytes.val),
                )
              }),
            ) {
            return @host.reject(
              make(global_value("Error"), [
                v("Replay mesh byte budget exceeded"),
              ]),
            )
          }
          @host.checked(() => call(chunks, "push", [value])) |> ignore
        }
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          wait(() => {
            call(call(reader, "cancel", []), "catch", [v(() => undef())])
          })
          |> ignore
          return @host.reject(error_value)
        }
      }
    } else {
      let bytes : V = make(global_value("Uint8Array"), [
        wait(() => call(response, "arrayBuffer", [])),
      ])
      @host.checked(() => {
        count = prop(bytes, "byteLength")
        count
      })
      |> ignore
      @host.checked(() => {
        put(budget, "bytes", combine(prop(budget, "bytes"), count))
      })
      |> ignore
      if truthy(
          fallback(v(number(count) > number(k_max_asset_bytes.val)), () => {
            v(
              number(prop(budget, "bytes")) >
              number(k_max_model_asset_bytes.val),
            )
          }),
        ) {
        return @host.reject(
          make(global_value("Error"), [v("Replay mesh byte budget exceeded")]),
        )
      }
      @host.checked(() => call(chunks, "push", [bytes])) |> ignore
    }
    let bytes : V = @host.checked(() => {
      make(global_value("Uint8Array"), [count])
    })
    let mut offset : V = v(0)
    for chunk in entries(chunks) {
      @host.checked(() => call(bytes, "set", [chunk, offset])) |> ignore
      @host.checked(() => {
        offset = combine(offset, prop(chunk, "byteLength"))
        offset
      })
      |> ignore
    }
    return bytes
  })
}

///|
fn apply_pose(object_value : V, position : V, quaternion : V) -> V {
  call(
    prop(object_value, "position"),
    "set",
    spread([v(call(global_value("Array"), "from", [position]))]).cast(),
  )
  |> ignore
  call(prop(object_value, "quaternion"), "set", [
    lookup(quaternion, v(1)),
    lookup(quaternion, v(2)),
    lookup(quaternion, v(3)),
    lookup(quaternion, v(0)),
  ])
  |> ignore
  undef()
}

///|
fn create_pose_replay_viewer(arg_0 : V) -> V {
  let group_5677 : V = arg_0
  let mount : V = prop(group_5677, "mount")
  let resolve_asset_url : V = prop(group_5677, "resolveAssetUrl")
  let allowed_asset_origins : V = default_value(
    prop(group_5677, "allowedAssetOrigins"),
    () => sequence([]),
  )
  let on_status : V = default_value(prop(group_5677, "onStatus"), () => {
    v(() => undef())
  })
  let mut dark : V = default_value(prop(group_5677, "dark"), () => v(false))
  let follow_theme : V = default_value(prop(group_5677, "followTheme"), () => {
    v(false)
  })
  let mut clear : V = undef()
  let mut fit_camera : V = undef()
  if truthy(
      v(
        !truthy(
          call(
            prop(global_value("HTMLElement"), "prototype"),
            "isPrototypeOf",
            [mount],
          ),
        ),
      ),
    ) {
    return throw_value(
      make(global_value("TypeError"), [
        v("A replay viewer mount element is required"),
      ]),
    )
  }
  if truthy(v(!same(v(type_name(resolve_asset_url)), v("function")))) {
    return throw_value(
      make(global_value("TypeError"), [
        v("A replay mesh asset resolver is required"),
      ]),
    )
  }
  let approved_origins : V = make(global_value("Set"), [
    sequence([prop(prop(global_value("window"), "location"), "origin")]),
  ])
  for origin in entries(allowed_asset_origins) {
    call(approved_origins, "add", [
      prop(
        make(global_value("URL"), [
          origin,
          prop(prop(global_value("window"), "location"), "href"),
        ]),
        "origin",
      ),
    ])
    |> ignore
  }
  let renderer : V = make(
    prop(prop(api_bindings, "dependency_0"), "WebGLRenderer"),
    [
      obj([
        ("antialias", v(true)),
        ("alpha", v(false)),
        ("powerPreference", v("low-power")),
      ]),
    ],
  )
  call(renderer, "setPixelRatio", [
    call(global_value("Math"), "min", [
      fallback(prop(global_value("window"), "devicePixelRatio"), () => v(1)),
      v(2),
    ]),
  ])
  |> ignore
  put(
    renderer,
    "outputColorSpace",
    prop(prop(api_bindings, "dependency_0"), "SRGBColorSpace"),
  )
  |> ignore
  put(prop(renderer, "domElement"), "className", v("pose-replay-canvas"))
  |> ignore
  put(prop(renderer, "domElement"), "tabIndex", v(0)) |> ignore
  call(prop(renderer, "domElement"), "setAttribute", [v("role"), v("img")])
  |> ignore
  call(prop(renderer, "domElement"), "setAttribute", [
    v("aria-label"),
    v(
      "Experiment 3D replay. Drag to orbit, scroll to zoom, and use arrow keys to pan the camera.",
    ),
  ])
  |> ignore
  put(prop(prop(renderer, "domElement"), "style"), "display", v("block"))
  |> ignore
  put(prop(prop(renderer, "domElement"), "style"), "width", v("100%")) |> ignore
  put(prop(prop(renderer, "domElement"), "style"), "height", v("100%"))
  |> ignore
  call(mount, "appendChild", [prop(renderer, "domElement")]) |> ignore
  let scene : V = make(prop(prop(api_bindings, "dependency_0"), "Scene"), [])
  put(
    scene,
    "background",
    make(prop(prop(api_bindings, "dependency_0"), "Color"), [
      if truthy(dark) {
        v(527117)
      } else {
        v(16777215)
      },
    ]),
  )
  |> ignore
  call(scene, "add", [
    make(prop(prop(api_bindings, "dependency_0"), "HemisphereLight"), [
      v(16777215),
      v(11977405),
      v(2),
    ]),
  ])
  |> ignore
  let key : V = make(
    prop(prop(api_bindings, "dependency_0"), "DirectionalLight"),
    [v(16777215), v(2.4)],
  )
  call(prop(key, "position"), "set", [v(3), v(6), v(4)]) |> ignore
  call(scene, "add", [key]) |> ignore
  let mut grid : V = make(
    prop(prop(api_bindings, "dependency_0"), "GridHelper"),
    [
      v(20),
      v(40),
      if truthy(dark) {
        v(2634545)
      } else {
        v(14935013)
      },
      if truthy(dark) {
        v(1581343)
      } else {
        v(15790322)
      },
    ],
  )
  put(prop(grid, "position"), "y", v(-0.002)) |> ignore
  call(scene, "add", [grid]) |> ignore
  let world : V = make(prop(prop(api_bindings, "dependency_0"), "Group"), [])
  put(
    prop(world, "rotation"),
    "x",
    v(-number(prop(global_value("Math"), "PI")) / 2.0),
  )
  |> ignore
  call(scene, "add", [world]) |> ignore
  let camera : V = make(
    prop(prop(api_bindings, "dependency_0"), "PerspectiveCamera"),
    [v(42), v(1), v(0.005), v(1000)],
  )
  call(prop(camera, "position"), "set", [v(3.4), v(2.2), v(3.6)]) |> ignore
  let controls : V = make(
    prop(prop(api_bindings, "dependency_1"), "OrbitControls"),
    [camera, prop(renderer, "domElement")],
  )
  call(prop(controls, "target"), "set", [v(0), v(0.8), v(0)]) |> ignore
  put(controls, "enableDamping", v(false)) |> ignore
  put(controls, "minDistance", v(0.03)) |> ignore
  put(controls, "maxDistance", v(10000)) |> ignore
  call(controls, "listenToKeyEvents", [prop(renderer, "domElement")]) |> ignore
  let tracks : V = make(global_value("Map"), [])
  let geometries : V = make(global_value("Set"), [])
  let mut visual_geometries : V = make(global_value("Map"), [])
  let mut model : V = absent
  let mut disposed : V = v(false)
  let mut pending_render : V = v(0)
  let mut generation : V = v(0)
  let mut load_controller : V = absent
  let mut auto_fit : V = v(true)
  let mut context_lost : V = v(false)
  fn status(state : V, message : V, arg_2 : V) -> V {
    let extra : V = default_value(arg_2, () => obj([]))
    if truthy(v(!truthy(disposed))) {
      invoke(on_status, [
        merge([obj([("state", state), ("message", message)]), extra, obj([])]),
      ])
      |> ignore
    }
    undef()
  }
  fn schedule_render() -> V {
    if truthy(
        fallback(fallback(disposed, () => context_lost), () => pending_render),
      ) {
      return undef()
    }
    ({
      pending_render = call(global_value("window"), "requestAnimationFrame", [
        v(() => {
          ({
            pending_render = v(0)
            pending_render
          })
          |> ignore
          if truthy(fallback(disposed, () => context_lost)) {
            return undef()
          }
          if truthy(
              then_value(auto_fit, () => {
                call(
                  call(global_value("Array"), "from", [
                    call(tracks, "values", []),
                  ]),
                  "some",
                  [
                    v((track : V) => {
                      then_value(prop(track, "frame"), () => {
                        prop(track, "visible")
                      })
                    }),
                  ],
                )
              }),
            ) {
            invoke(fit_camera, []) |> ignore
            ({
              auto_fit = v(false)
              auto_fit
            })
            |> ignore
          }
          call(renderer, "render", [scene, camera]) |> ignore
          undef()
        }),
      ])
      pending_render
    })
    |> ignore
    undef()
  }
  fn resize() -> V {
    if truthy(disposed) {
      return undef()
    }
    let width : V = call(global_value("Math"), "max", [
      v(1),
      call(global_value("Math"), "floor", [prop(mount, "clientWidth")]),
    ])
    let height : V = call(global_value("Math"), "max", [
      v(1),
      call(global_value("Math"), "floor", [prop(mount, "clientHeight")]),
    ])
    call(renderer, "setSize", [width, height, v(false)]) |> ignore
    put(camera, "aspect", v(number(width) / number(height))) |> ignore
    call(camera, "updateProjectionMatrix", []) |> ignore
    schedule_render() |> ignore
    undef()
  }
  fn set_theme(is_dark : V) -> V {
    ({
      dark = is_dark
      dark
    })
    |> ignore
    call(prop(scene, "background"), "set", [
      if truthy(dark) {
        v(527117)
      } else {
        v(16251383)
      },
    ])
    |> ignore
    call(scene, "remove", [grid]) |> ignore
    call(prop(grid, "geometry"), "dispose", []) |> ignore
    dispose_materials(prop(grid, "material")) |> ignore
    ({
      grid = make(prop(prop(api_bindings, "dependency_0"), "GridHelper"), [
        v(20),
        v(40),
        if truthy(dark) {
          v(2634545)
        } else {
          v(13227213)
        },
        if truthy(dark) {
          v(1581343)
        } else {
          v(14936549)
        },
      ])
      grid
    })
    |> ignore
    put(prop(grid, "position"), "y", v(-0.002)) |> ignore
    call(scene, "add", [grid]) |> ignore
    for track in entries(call(tracks, "values", [])) {
      for element_9155 in entries(prop(track, "renderMaterials")) {
        let group_9155 : V = element_9155
        let material : V = prop(group_9155, "material")
        let floor : V = prop(group_9155, "floor")
        let original_color : V = prop(group_9155, "originalColor")
        if truthy(floor) {
          call(prop(material, "color"), "copy", [
            if truthy(dark) {
              make(prop(prop(api_bindings, "dependency_0"), "Color"), [
                v(1054485),
              ])
            } else {
              original_color
            },
          ])
          |> ignore
        }
      }
    }
    schedule_render() |> ignore
    undef()
  }
  let on_theme_change : V = v((event : V) => {
    set_theme(v(same(prop(prop(event, "detail"), "theme"), v("dark"))))
  })
  if truthy(follow_theme) {
    call(global_value("window"), "addEventListener", [
      v("moonrobo:theme-change"),
      on_theme_change,
    ])
    |> ignore
    set_theme(dark) |> ignore
  }
  fn clear_tracks() -> V {
    for track in entries(call(tracks, "values", [])) {
      call(world, "remove", [prop(track, "group")]) |> ignore
      for material in entries(prop(track, "materials")) {
        call(material, "dispose", []) |> ignore
      }
      call(prop(prop(track, "skeleton"), "geometry"), "dispose", []) |> ignore
    }
    call(tracks, "clear", []) |> ignore
    ({
      auto_fit = v(true)
      auto_fit
    })
    |> ignore
    schedule_render() |> ignore
    undef()
  }
  clear = v(() => {
    ({
      generation = combine(generation, v(1))
      generation
    })
    |> ignore
    optional_method(load_controller, "abort", []) |> ignore
    ({
      load_controller = absent
      load_controller
    })
    |> ignore
    clear_tracks() |> ignore
    for geometry in entries(geometries) {
      call(geometry, "dispose", []) |> ignore
    }
    call(geometries, "clear", []) |> ignore
    ({
      visual_geometries = make(global_value("Map"), [])
      visual_geometries
    })
    |> ignore
    ({
      model = absent
      model
    })
    |> ignore
    schedule_render() |> ignore
    undef()
  })
  fn create_track(track_id : V, kind : V) -> V {
    if truthy(
        v(
          number(prop(tracks, "size")) >=
          number(
            prop(
              prop(prop(api_bindings, "dependency_4"), "POSE_REPLAY_LIMITS"),
              "tracksPerClip",
            ),
          ),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [v("Replay viewer track budget exceeded")]),
      )
    }
    let group : V = make(prop(prop(api_bindings, "dependency_0"), "Group"), [])
    put(group, "visible", v(false)) |> ignore
    call(world, "add", [group]) |> ignore
    let bodies : V = make(global_value("Map"), [])
    for body in entries(prop(model, "bodies")) {
      let object_value : V = make(
        prop(prop(api_bindings, "dependency_0"), "Group"),
        [],
      )
      call(group, "add", [object_value]) |> ignore
      call(bodies, "set", [prop(body, "id"), object_value]) |> ignore
    }
    let materials : V = make(global_value("Set"), [])
    let render_materials : V = sequence([])
    let model_by_id : V = make(global_value("Map"), [
      call(prop(model, "bodies"), "map", [
        v((body : V) => sequence([prop(body, "id"), body])),
      ]),
    ])
    for visual in entries(prop(model, "visuals")) {
      if truthy(
          then_value(v(same(kind, v("reference"))), () => {
            v(
              same(
                prop(
                  call(model_by_id, "get", [prop(visual, "body_id")]),
                  "parent_id",
                ),
                absent,
              ),
            )
          }),
        ) {
        continue
      }
      let sources : V = call(visual_geometries, "get", [prop(visual, "id")])
      if truthy(v(!truthy(sources))) {
        continue
      }
      let local_value : V = make(
        prop(prop(api_bindings, "dependency_0"), "Group"),
        [],
      )
      apply_pose(
        local_value,
        prop(visual, "local_position"),
        prop(visual, "local_quaternion_wxyz"),
      )
      |> ignore
      if truthy(v(same(prop(prop(visual, "geometry"), "kind"), v("mesh")))) {
        call(
          prop(local_value, "scale"),
          "set",
          spread([
            v(
              call(global_value("Array"), "from", [
                prop(prop(visual, "geometry"), "scale"),
              ]),
            ),
          ]).cast(),
        )
        |> ignore
      }
      call(call(bodies, "get", [prop(visual, "body_id")]), "add", [local_value])
      |> ignore
      let environment : V = v(
        same(
          prop(call(model_by_id, "get", [prop(visual, "body_id")]), "parent_id"),
          absent,
        ),
      )
      let color : V = call(
        call(
          make(prop(prop(api_bindings, "dependency_0"), "Color"), []),
          "setRGB",
          spread([
            v(
              call(global_value("Array"), "from", [
                call(prop(visual, "rgba"), "slice", [v(0), v(3)]),
              ]),
            ),
          ]).cast(),
        ),
        "lerp",
        [
          make(prop(prop(api_bindings, "dependency_0"), "Color"), [
            lookup(k_track_colors.val, kind),
          ]),
          if truthy(v(same(kind, v("reference")))) {
            v(1)
          } else if truthy(environment) {
            v(0)
          } else {
            v(0.2)
          },
        ],
      )
      let floor : V = then_value(environment, () => {
        v(same(prop(prop(visual, "geometry"), "kind"), v("plane")))
      })
      let original_color : V = call(color, "clone", [])
      if truthy(then_value(dark, () => floor)) {
        call(color, "set", [v(1054485)]) |> ignore
      }
      let base_opacity : V = v(
        number(lookup(prop(visual, "rgba"), v(3))) *
        number(
          if truthy(v(same(kind, v("reference")))) {
            v(0.22)
          } else {
            v(1)
          },
        ),
      )
      let material : V = make(
        prop(prop(api_bindings, "dependency_0"), "MeshStandardMaterial"),
        [
          obj([
            ("color", color),
            ("metalness", v(0.12)),
            ("roughness", v(0.7)),
            ("transparent", v(true)),
            ("opacity", base_opacity),
            (
              "depthWrite",
              then_value(v(!same(kind, v("reference"))), () => {
                v(number(base_opacity) >= 0.99)
              }),
            ),
            ("wireframe", v(same(kind, v("reference")))),
            ("side", prop(prop(api_bindings, "dependency_0"), "DoubleSide")),
            (
              "polygonOffset",
              fallback(v(same(kind, v("reference"))), () => floor),
            ),
            ("polygonOffsetFactor", if truthy(floor) { v(1) } else { v(-1.0) }),
            ("polygonOffsetUnits", if truthy(floor) { v(1) } else { v(-1.0) }),
          ]),
        ],
      )
      call(materials, "add", [material]) |> ignore
      call(render_materials, "push", [
        obj([
          ("material", material),
          ("baseOpacity", base_opacity),
          ("floor", floor),
          ("originalColor", original_color),
        ]),
      ])
      |> ignore
      for geometry in entries(sources) {
        let mesh : V = make(prop(prop(api_bindings, "dependency_0"), "Mesh"), [
          geometry, material,
        ])
        put(
          mesh,
          "renderOrder",
          if truthy(v(same(kind, v("reference")))) {
            v(2)
          } else {
            v(1)
          },
        )
        |> ignore
        call(local_value, "add", [mesh]) |> ignore
      }
    }
    let edges : V = call(prop(model, "bodies"), "filter", [
      v((body : V) => {
        then_value(v(!same(prop(body, "parent_id"), absent)), () => {
          v(
            !same(
              opt(
                call(model_by_id, "get", [prop(body, "parent_id")]),
                "parent_id",
              ),
              absent,
            ),
          )
        })
      }),
    ])
    let skeleton_geometry : V = make(
      prop(prop(api_bindings, "dependency_0"), "BufferGeometry"),
      [],
    )
    call(skeleton_geometry, "setAttribute", [
      v("position"),
      make(prop(prop(api_bindings, "dependency_0"), "BufferAttribute"), [
        make(global_value("Float32Array"), [v(scalar(edges, "length") * 6.0)]),
        v(3),
      ]),
    ])
    |> ignore
    let skeleton_material : V = make(
      prop(prop(api_bindings, "dependency_0"), "LineBasicMaterial"),
      [
        obj([
          ("color", lookup(k_track_colors.val, kind)),
          ("transparent", v(true)),
          (
            "opacity",
            if truthy(v(same(kind, v("reference")))) {
              v(0.7)
            } else {
              v(0.45)
            },
          ),
          ("depthTest", v(true)),
        ]),
      ],
    )
    call(materials, "add", [skeleton_material]) |> ignore
    let skeleton : V = make(
      prop(prop(api_bindings, "dependency_0"), "LineSegments"),
      [skeleton_geometry, skeleton_material],
    )
    put(skeleton, "frustumCulled", v(false)) |> ignore
    call(group, "add", [skeleton]) |> ignore
    let track : V = obj([
      ("group", group),
      ("bodies", bodies),
      ("materials", materials),
      ("renderMaterials", render_materials),
      ("skeleton", skeleton),
      ("edges", edges),
      ("kind", kind),
      ("frame", absent),
      ("visible", v(true)),
      ("ended", v(false)),
    ])
    call(tracks, "set", [track_id, track]) |> ignore
    return track
  }
  fn set_frame(track_id : V, source_frame : V, arg_2 : V) -> V {
    let group_13454 : V = default_value(arg_2, () => obj([]))
    let kind : V = default_value(prop(group_13454, "kind"), () => v("physics"))
    let visible : V = default_value(prop(group_13454, "visible"), () => v(true))
    let ended : V = default_value(prop(group_13454, "ended"), () => v(false))
    if truthy(disposed) {
      return undef()
    }
    if truthy(v(!truthy(model))) {
      return throw_value(
        make(global_value("Error"), [
          v("Load a replay model before setting a frame"),
        ]),
      )
    }
    if truthy(
        fallback(
          fallback(v(!same(v(type_name(track_id)), v("string"))), () => {
            v(!truthy(prop(track_id, "length")))
          }),
          () => v(scalar(track_id, "length") > 128.0),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [v("Invalid replay track ID")]),
      )
    }
    if truthy(
        then_value(v(!same(kind, v("physics"))), () => {
          v(!same(kind, v("reference")))
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [v("Invalid replay track kind")]),
      )
    }
    let mut track : V = call(tracks, "get", [track_id])
    if truthy(then_value(track, () => v(!same(prop(track, "kind"), kind)))) {
      return throw_value(
        make(global_value("Error"), [
          v("A replay track cannot change kind without clearing tracks"),
        ]),
      )
    }
    if truthy(v(!truthy(track))) {
      ({
        track = create_track(track_id, kind)
        track
      })
      |> ignore
    }
    put(track, "visible", invoke(global_value("Boolean"), [visible])) |> ignore
    put(track, "ended", invoke(global_value("Boolean"), [ended])) |> ignore
    if truthy(v(!truthy(source_frame))) {
      put(prop(track, "group"), "visible", v(false)) |> ignore
      put(track, "frame", absent) |> ignore
      schedule_render() |> ignore
      return undef()
    }
    let frame : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "validatePoseFrame"),
      [source_frame, model],
    )
    put(track, "frame", frame) |> ignore
    put(prop(track, "group"), "visible", prop(track, "visible")) |> ignore
    for pose in entries(prop(frame, "bodies")) {
      apply_pose(
        call(prop(track, "bodies"), "get", [prop(pose, "body_id")]),
        prop(pose, "position"),
        prop(pose, "quaternion_wxyz"),
      )
      |> ignore
    }
    let poses : V = make(global_value("Map"), [
      call(prop(frame, "bodies"), "map", [
        v((pose : V) => sequence([prop(pose, "body_id"), pose])),
      ]),
    ])
    let positions : V = call(
      prop(prop(track, "skeleton"), "geometry"),
      "getAttribute",
      [v("position")],
    )
    call(prop(track, "edges"), "forEach", [
      v((body : V, index : V) => {
        call(
          positions,
          "setXYZ",
          spread([
            sequence([v(number(index) * 2.0)]),
            v(
              call(global_value("Array"), "from", [
                prop(call(poses, "get", [prop(body, "parent_id")]), "position"),
              ]),
            ),
          ]).cast(),
        )
        |> ignore
        call(
          positions,
          "setXYZ",
          spread([
            sequence([combine(v(number(index) * 2.0), v(1))]),
            v(
              call(global_value("Array"), "from", [
                prop(call(poses, "get", [prop(body, "id")]), "position"),
              ]),
            ),
          ]).cast(),
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
    put(positions, "needsUpdate", v(true)) |> ignore
    for element_14858 in entries(prop(track, "renderMaterials")) {
      let group_14858 : V = element_14858
      let material : V = prop(group_14858, "material")
      let base_opacity : V = prop(group_14858, "baseOpacity")
      put(
        material,
        "opacity",
        v(
          number(base_opacity) *
          number(if truthy(ended) { v(0.38) } else { v(1) }),
        ),
      )
      |> ignore
      put(
        material,
        "depthWrite",
        then_value(
          then_value(v(same(kind, v("physics"))), () => v(!truthy(ended))),
          () => v(number(base_opacity) >= 0.99),
        ),
      )
      |> ignore
    }
    put(
      prop(prop(track, "skeleton"), "material"),
      "opacity",
      if truthy(ended) {
        v(0.25)
      } else if truthy(v(same(kind, v("reference")))) {
        v(0.7)
      } else {
        v(0.45)
      },
    )
    |> ignore
    schedule_render() |> ignore
    undef()
  }
  fn set_track_visibility(track_id : V, visible : V) -> V {
    let track : V = call(tracks, "get", [track_id])
    if truthy(fallback(v(!truthy(track)), () => disposed)) {
      return undef()
    }
    put(track, "visible", invoke(global_value("Boolean"), [visible])) |> ignore
    put(
      prop(track, "group"),
      "visible",
      then_value(prop(track, "visible"), () => {
        v(!same(prop(track, "frame"), absent))
      }),
    )
    |> ignore
    schedule_render() |> ignore
    undef()
  }
  fit_camera = v(() => {
    if truthy(fallback(disposed, () => v(!truthy(model)))) {
      return undef()
    }
    let bounds : V = make(prop(prop(api_bindings, "dependency_0"), "Box3"), [])
    call(world, "updateMatrixWorld", [v(true)]) |> ignore
    for track in entries(call(tracks, "values", [])) {
      if truthy(
          fallback(v(!truthy(prop(track, "visible"))), () => {
            v(!truthy(prop(track, "frame")))
          }),
        ) {
        continue
      }
      for body in entries(prop(model, "bodies")) {
        if truthy(v(same(prop(body, "parent_id"), absent))) {
          continue
        }
        let object_value : V = call(prop(track, "bodies"), "get", [
          prop(body, "id"),
        ])
        let point : V = call(
          make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
          "setFromMatrixPosition",
          [prop(object_value, "matrixWorld")],
        )
        call(bounds, "expandByPoint", [point]) |> ignore
        call(object_value, "traverse", [
          v((child : V) => {
            if truthy(prop(child, "isMesh")) {
              call(bounds, "union", [
                call(
                  make(prop(prop(api_bindings, "dependency_0"), "Box3"), []),
                  "setFromObject",
                  [child],
                ),
              ])
              |> ignore
            }
            undef()
          }),
        ])
        |> ignore
      }
    }
    if truthy(call(bounds, "isEmpty", [])) {
      return undef()
    }
    let center : V = call(bounds, "getCenter", [
      make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
    ])
    let size : V = call(bounds, "getSize", [
      make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
    ])
    let radius : V = call(global_value("Math"), "max", [
      v(0.25),
      v(number(call(size, "length", [])) / 2.0),
    ])
    let vertical : V = v(
      number(prop(camera, "fov")) *
      number(prop(global_value("Math"), "PI")) /
      180.0,
    )
    let horizontal : V = v(
      2.0 *
      number(
        call(global_value("Math"), "atan", [
          v(
            number(
              call(global_value("Math"), "tan", [v(number(vertical) / 2.0)]),
            ) *
            number(prop(camera, "aspect")),
          ),
        ]),
      ),
    )
    let distance : V = v(
      1.25 *
      number(radius) /
      number(
        call(global_value("Math"), "sin", [
          v(
            number(call(global_value("Math"), "min", [vertical, horizontal])) /
            2.0,
          ),
        ]),
      ),
    )
    let direction : V = call(
      call(call(prop(camera, "position"), "clone", []), "sub", [
        prop(controls, "target"),
      ]),
      "normalize",
      [],
    )
    if truthy(v(number(call(direction, "lengthSq", [])) < 0.5)) {
      call(call(direction, "set", [v(1), v(0.6), v(1)]), "normalize", [])
      |> ignore
    }
    call(prop(controls, "target"), "copy", [center]) |> ignore
    call(call(prop(camera, "position"), "copy", [center]), "addScaledVector", [
      direction, distance,
    ])
    |> ignore
    put(
      camera,
      "near",
      call(global_value("Math"), "max", [
        v(0.001),
        v(number(distance) / 10000.0),
      ]),
    )
    |> ignore
    put(
      camera,
      "far",
      call(global_value("Math"), "max", [v(1000), v(number(distance) * 100.0)]),
    )
    |> ignore
    put(
      controls,
      "maxDistance",
      call(global_value("Math"), "max", [v(10000), v(number(distance) * 10.0)]),
    )
    |> ignore
    call(camera, "updateProjectionMatrix", []) |> ignore
    call(controls, "update", []) |> ignore
    schedule_render() |> ignore
    undef()
  })
  fn set_model(source_model : V) -> V {
    promise(() => {
      if truthy(disposed) {
        return @host.reject(
          make(global_value("Error"), [v("Replay viewer is disposed")]),
        )
      }
      let next_model : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_4"), "validatePoseModel"), [
          source_model,
        ])
      })
      @host.checked(() => invoke(clear, [])) |> ignore
      @host.checked(() => {
        model = next_model
        model
      })
      |> ignore
      let own_generation : V = generation
      let controller : V = @host.checked(() => {
        make(global_value("AbortController"), [])
      })
      @host.checked(() => {
        load_controller = controller
        load_controller
      })
      |> ignore
      let budget : V = obj([("bytes", v(0))])
      let promises : V = @host.checked(() => make(global_value("Map"), []))
      let loaded : V = @host.checked(() => make(global_value("Map"), []))
      let failures : V = sequence([])
      @host.checked(() => {
        status(v("loading"), v("Loading the recorded robot model…"), undef())
      })
      |> ignore
      fn assert_current() -> V {
        if truthy(
            fallback(
              fallback(disposed, () => v(!same(generation, own_generation))),
              () => prop(prop(controller, "signal"), "aborted"),
            ),
          ) {
          return throw_value(aborted())
        }
        undef()
      }
      fn load_geometry(visual : V) -> V {
        promise(() => {
          let shape : V = prop(visual, "geometry")
          let cache_key : V = @host.checked(() => {
            if truthy(v(same(prop(shape, "kind"), v("mesh")))) {
              prop(shape, "sha256")
            } else {
              call(global_value("JSON"), "stringify", [shape])
            }
          })
          if truthy(
              @host.checked(() => v(!truthy(call(promises, "has", [cache_key])))),
            ) {
            call(promises, "set", [
              cache_key,
              invoke(
                v(() => {
                  promise(() => {
                    let mut result_value : V = undef()
                    if truthy(v(!same(prop(shape, "kind"), v("mesh")))) {
                      @host.checked(() => {
                        result_value = sequence([primitive_geometry(shape)])
                        result_value
                      })
                      |> ignore
                    } else {
                      let resolved : V = wait(() => {
                        invoke(resolve_asset_url, [
                          shape,
                          visual,
                          next_model,
                          obj([("signal", prop(controller, "signal"))]),
                        ])
                      })
                      @host.checked(() => assert_current()) |> ignore
                      let url : V = @host.checked(() => {
                        make(global_value("URL"), [
                          resolved,
                          prop(prop(global_value("window"), "location"), "href"),
                        ])
                      })
                      if truthy(
                          @host.checked(() => {
                            fallback(
                              fallback(
                                fallback(
                                  v(
                                    !truthy(
                                      call(
                                        sequence([v("http:"), v("https:")]),
                                        "includes",
                                        [prop(url, "protocol")],
                                      ),
                                    ),
                                  ),
                                  () => prop(url, "username"),
                                ),
                                () => prop(url, "password"),
                              ),
                              () => {
                                v(
                                  !truthy(
                                    call(approved_origins, "has", [
                                      prop(url, "origin"),
                                    ]),
                                  ),
                                )
                              },
                            )
                          }),
                        ) {
                        return @host.reject(
                          make(global_value("Error"), [
                            v(
                              "Replay mesh resolver returned an unapproved asset origin",
                            ),
                          ]),
                        )
                      }
                      let response : V = wait(() => {
                        invoke(global_value("fetch"), [
                          prop(url, "href"),
                          obj([
                            ("signal", prop(controller, "signal")),
                            ("cache", v("no-store")),
                            ("redirect", v("error")),
                          ]),
                        ])
                      })
                      if truthy(v(!truthy(prop(response, "ok")))) {
                        return @host.reject(
                          make(global_value("Error"), [
                            v(
                              "Replay mesh fetch failed (" +
                              string(prop(response, "status")) +
                              ")",
                            ),
                          ]),
                        )
                      }
                      let bytes : V = wait(() => {
                        read_bounded_asset(
                          response,
                          budget,
                          prop(controller, "signal"),
                        )
                      })
                      @host.checked(() => assert_current()) |> ignore
                      if truthy(
                          v(
                            !truthy(
                              opt(
                                prop(global_value("globalThis"), "crypto"),
                                "subtle",
                              ),
                            ),
                          ),
                        ) {
                        return @host.reject(
                          make(global_value("Error"), [
                            v(
                              "Mesh integrity validation requires a secure browser context",
                            ),
                          ]),
                        )
                      }
                      let digest : V = wait(() => {
                        call(prop(global_value("crypto"), "subtle"), "digest", [
                          v("SHA-256"),
                          bytes,
                        ])
                      })
                      let hash : V = @host.checked(() => {
                        call(
                          call(global_value("Array"), "from", [
                            make(global_value("Uint8Array"), [digest]),
                            v((byte : V) => {
                              call(
                                call(byte, "toString", [v(16)]),
                                "padStart",
                                [v(2), v("0")],
                              )
                            }),
                          ]),
                          "join",
                          [v("")],
                        )
                      })
                      @host.checked(() => assert_current()) |> ignore
                      if truthy(v(!same(hash, prop(shape, "sha256")))) {
                        return @host.reject(
                          make(global_value("Error"), [
                            v("Replay mesh SHA-256 does not match its model"),
                          ]),
                        )
                      }
                      @host.checked(() => {
                        result_value = parse_mesh(bytes, prop(shape, "asset"))
                        result_value
                      })
                      |> ignore
                    }
                    let attempted = wrap_async(() => {
                      @host.checked(() => assert_current()) |> ignore
                      fallthrough
                    })
                    match attempted {
                      Ok(value) => if !same(value, fallthrough) { return value }
                      Err(thrown) => {
                        let error_value = thrown
                        for geometry in entries(result_value) {
                          @host.checked(() => call(geometry, "dispose", []))
                          |> ignore
                        }
                        return @host.reject(error_value)
                      }
                    }
                    for geometry in entries(result_value) {
                      @host.checked(() => call(geometries, "add", [geometry]))
                      |> ignore
                    }
                    return result_value
                  })
                }),
                [],
              ),
            ])
            |> ignore
          }
          return wait(() => call(promises, "get", [cache_key]))
        })
      }
      let mut next_index : V = v(0)
      fn worker() -> V {
        promise(() => {
          while truthy(
                  v(
                    number(next_index) <
                    scalar(prop(next_model, "visuals"), "length"),
                  ),
                ) {
            @host.checked(() => assert_current()) |> ignore
            let visual : V = lookup(
              prop(next_model, "visuals"),
              {
                let prior = next_index
                ({
                  next_index = combine(next_index, v(1))
                  next_index
                })
                |> ignore
                prior
              },
            )
            let attempted = wrap_async(() => {
              call(loaded, "set", [
                prop(visual, "id"),
                wait(() => load_geometry(visual)),
              ])
              |> ignore
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                @host.checked(() => assert_current()) |> ignore
                @host.checked(() => {
                  call(failures, "push", [
                    obj([
                      ("visualId", prop(visual, "id")),
                      (
                        "message",
                        invoke(global_value("String"), [
                          fallback(opt(error_value, "message"), () =>
                            error_value),
                        ]),
                      ),
                    ]),
                  ])
                })
                |> ignore
              }
            }
          }
          undef()
        })
      }
      wait(() => {
        call(global_value("Promise"), "all", [
          call(global_value("Array"), "from", [
            obj([
              (
                "length",
                call(global_value("Math"), "min", [
                  v(4),
                  prop(prop(next_model, "visuals"), "length"),
                ]),
              ),
            ]),
            v(worker),
          ]),
        ])
      })
      |> ignore
      @host.checked(() => assert_current()) |> ignore
      @host.checked(() => {
        visual_geometries = loaded
        visual_geometries
      })
      |> ignore
      let latest : V = @host.checked(() => {
        call(global_value("Array"), "from", [
          tracks,
          v((arg_0 : V) => {
            let group_20269 : V = arg_0
            let id : V = opt(group_20269, "0")
            let track : V = opt(group_20269, "1")
            merge([obj([("id", id)]), track, obj([])])
          }),
        ])
      })
      @host.checked(() => clear_tracks()) |> ignore
      for track in entries(latest) {
        @host.checked(() => {
          set_frame(
            prop(track, "id"),
            prop(track, "frame"),
            obj([
              ("kind", prop(track, "kind")),
              ("visible", prop(track, "visible")),
              ("ended", prop(track, "ended")),
            ]),
          )
        })
        |> ignore
      }
      @host.checked(() => {
        status(
          if truthy(prop(failures, "length")) {
            v("partial")
          } else {
            v("ready")
          },
          if truthy(prop(failures, "length")) {
            v(
              "Model loaded with " +
              string(prop(failures, "length")) +
              " missing geometries. The skeleton shows recorded body poses only.",
            )
          } else {
            v("Recorded robot model loaded.")
          },
          obj([
            ("failedMeshes", prop(failures, "length")),
            ("failures", failures),
          ]),
        )
      })
      |> ignore
      @host.checked(() => schedule_render()) |> ignore
      return next_model
    })
  }
  let on_context_lost : V = v((event : V) => {
    if truthy(disposed) {
      return undef()
    }
    call(event, "preventDefault", []) |> ignore
    ({
      context_lost = v(true)
      context_lost
    })
    |> ignore
    status(
      v("error"),
      v("The 3D graphics context was lost. Reopen the recording to restore it."),
      undef(),
    )
    |> ignore
    undef()
  })
  let on_context_restored : V = v(() => {
    if truthy(disposed) {
      return undef()
    }
    ({
      context_lost = v(false)
      context_lost
    })
    |> ignore
    status(v("ready"), v("The 3D graphics context has been restored."), undef())
    |> ignore
    schedule_render() |> ignore
    undef()
  })
  call(controls, "addEventListener", [v("change"), v(schedule_render)])
  |> ignore
  call(prop(renderer, "domElement"), "addEventListener", [
    v("webglcontextlost"),
    on_context_lost,
  ])
  |> ignore
  call(prop(renderer, "domElement"), "addEventListener", [
    v("webglcontextrestored"),
    on_context_restored,
  ])
  |> ignore
  let observer : V = if truthy(
      v(same(v(type_name(global_value("ResizeObserver"))), v("function"))),
    ) {
    make(global_value("ResizeObserver"), [v(resize)])
  } else {
    absent
  }
  if truthy(observer) {
    call(observer, "observe", [mount]) |> ignore
  } else {
    call(global_value("window"), "addEventListener", [v("resize"), v(resize)])
    |> ignore
  }
  resize() |> ignore
  call(controls, "update", []) |> ignore
  return call(global_value("Object"), "freeze", [
    obj([
      ("setModel", v(set_model)),
      ("setFrame", v(set_frame)),
      ("setTrackVisibility", v(set_track_visibility)),
      ("clearTracks", v(clear_tracks)),
      ("clear", clear),
      ("fitCamera", fit_camera),
      ("setTheme", v(set_theme)),
      (
        "dispose",
        v(() => {
          if truthy(disposed) {
            return undef()
          }
          invoke(clear, []) |> ignore
          ({
            disposed = v(true)
            disposed
          })
          |> ignore
          if truthy(pending_render) {
            call(global_value("window"), "cancelAnimationFrame", [
              pending_render,
            ])
            |> ignore
          }
          ({
            pending_render = v(0)
            pending_render
          })
          |> ignore
          optional_method(observer, "disconnect", []) |> ignore
          call(global_value("window"), "removeEventListener", [
            v("resize"),
            v(resize),
          ])
          |> ignore
          call(global_value("window"), "removeEventListener", [
            v("moonrobo:theme-change"),
            on_theme_change,
          ])
          |> ignore
          call(controls, "removeEventListener", [
            v("change"),
            v(schedule_render),
          ])
          |> ignore
          call(controls, "dispose", []) |> ignore
          call(prop(renderer, "domElement"), "removeEventListener", [
            v("webglcontextlost"),
            on_context_lost,
          ])
          |> ignore
          call(prop(renderer, "domElement"), "removeEventListener", [
            v("webglcontextrestored"),
            on_context_restored,
          ])
          |> ignore
          call(prop(grid, "geometry"), "dispose", []) |> ignore
          dispose_materials(prop(grid, "material")) |> ignore
          call(renderer, "dispose", []) |> ignore
          call(renderer, "forceContextLoss", []) |> ignore
          call(prop(renderer, "domElement"), "remove", []) |> ignore
          undef()
        }),
      ),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  k_max_asset_bytes.val = v(32.0 * 1024.0 * 1024.0)
  k_max_model_asset_bytes.val = v(128.0 * 1024.0 * 1024.0)
  k_max_asset_vertices.val = v(1500000)
  k_track_colors.val = obj([("physics", v(3238317)), ("reference", v(11889160))])
  obj([("createPoseReplayViewer", v(create_pose_replay_viewer))])
}
