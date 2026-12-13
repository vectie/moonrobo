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
  wait,
  promise,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let orbit_controls : Ref[V] = Ref(undef())

///|
let asset_u_r_l : Ref[V] = Ref(undef())

///|
fn load_file(file : V, arg_1 : V) -> V {
  promise(() => {
    let type_value : V = default_value(arg_1, () => v("json"))
    let response : V = wait(() => {
      invoke(global_value("fetch"), [invoke(asset_u_r_l.val, [file])])
    })
    if truthy(v(!truthy(prop(response, "ok")))) {
      return @host.reject(
        invoke(global_value("Error"), [
          v("资源载入失败 (" + string(prop(response, "status")) + ")"),
        ]),
      )
    }
    return @host.checked(() => call(response, string(type_value), []))
  })
}

///|
fn verify(buffer : V, expected : V) -> V {
  promise(() => {
    let digest : V = call(
      call(
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                make(global_value("Uint8Array"), [
                  wait(() => {
                    call(prop(global_value("crypto"), "subtle"), "digest", [
                      v("SHA-256"),
                      buffer,
                    ])
                  }),
                ]),
              ]),
            ),
          ]).cast(),
        ),
        "map",
        [
          v((v_value : V) => {
            call(call(v_value, "toString", [v(16)]), "padStart", [v(2), v("0")])
          }),
        ],
      ),
      "join",
      [v("")],
    )
    if truthy(v(!same(digest, expected))) {
      return @host.reject(
        invoke(global_value("Error"), [v("E1 资源完整性校验失败")]),
      )
    }
    undef()
  })
}

///|
fn decode_mesh(buffer : V) -> V {
  if truthy(v(number(prop(buffer, "byteLength")) < 8.0)) {
    return throw_value(invoke(global_value("Error"), [v("无效模型文件")]))
  }
  let header : V = make(global_value("DataView"), [buffer])
  let vertices : V = call(header, "getUint32", [v(0), v(true)])
  let indices : V = call(header, "getUint32", [v(4), v(true)])
  if truthy(
      fallback(
        fallback(v(number(vertices) < 3.0), () => v(number(indices).mod(3.0))),
        () => {
          v(
            !same(
              combine(
                combine(v(8), v(number(vertices) * 12.0)),
                v(number(indices) * 4.0),
              ),
              prop(buffer, "byteLength"),
            ),
          )
        },
      ),
    ) {
    return throw_value(invoke(global_value("Error"), [v("无效模型布局")]))
  }
  let geometry : V = make(
    prop(prop(api_bindings, "dependency_0"), "BufferGeometry"),
    [],
  )
  let positions : V = make(global_value("Float32Array"), [
    buffer,
    v(8),
    v(number(vertices) * 3.0),
  ])
  let faces : V = make(global_value("Uint32Array"), [
    buffer,
    combine(v(8), v(number(vertices) * 12.0)),
    indices,
  ])
  if truthy(
      fallback(
        call(positions, "some", [
          v((v_value : V) => {
            v(!truthy(call(global_value("Number"), "isFinite", [v_value])))
          }),
        ]),
        () => {
          call(faces, "some", [
            v((v_value : V) => v(number(v_value) >= number(vertices))),
          ])
        },
      ),
    ) {
    return throw_value(invoke(global_value("Error"), [v("无效模型坐标")]))
  }
  call(geometry, "setAttribute", [
    v("position"),
    make(prop(prop(api_bindings, "dependency_0"), "BufferAttribute"), [
      positions,
      v(3),
    ]),
  ])
  |> ignore
  call(geometry, "setIndex", [
    make(prop(prop(api_bindings, "dependency_0"), "BufferAttribute"), [
      faces,
      v(1),
    ]),
  ])
  |> ignore
  call(geometry, "computeVertexNormals", []) |> ignore
  return geometry
}

///|
fn load_assets() -> V {
  promise(() => {
    let manifest : V = wait(() => load_file(v("manifest.json"), undef()))
    if truthy(
        fallback(
          v(!same(prop(manifest, "format"), v("moonrobo.e1-showcase.v1"))),
          () => {
            v(
              !same(
                prop(prop(prop(manifest, "robot"), "joints"), "length"),
                v(23),
              ),
            )
          },
        ),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [v("E1 模型版本不匹配")]),
      )
    }
    return @host.checked(() => load_replay_assets(manifest, v(load_file)))
  })
}

///|
fn load_replay_assets(manifest : V, read_file : V) -> V {
  promise(() => {
    let xml_bytes : V = wait(() => {
      invoke(read_file, [v("scene.xml"), v("arrayBuffer")])
    })
    wait(() => verify(xml_bytes, prop(manifest, "scene_sha256"))) |> ignore
    let xml : V = @host.checked(() => {
      call(make(global_value("DOMParser"), []), "parseFromString", [
        call(make(global_value("TextDecoder"), []), "decode", [xml_bytes]),
        v("application/xml"),
      ])
    })
    if truthy(
        @host.checked(() => call(xml, "querySelector", [v("parsererror")])),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [v("E1 模型结构无法读取")]),
      )
    }
    let geometries : V = @host.checked(() => make(global_value("Map"), []))
    ({
      let pending_item = call(global_value("Promise"), "all", [
        call(
          call(global_value("Object"), "entries", [prop(manifest, "meshes")]),
          "map",
          [
            v((arg_0 : V) => {
              promise(() => {
                let group_2096 : V = arg_0
                let key : V = opt(group_2096, "0")
                let item : V = opt(group_2096, "1")
                let bytes : V = wait(() => {
                  invoke(read_file, [prop(item, "file"), v("arrayBuffer")])
                })
                wait(() => verify(bytes, prop(item, "sha256"))) |> ignore
                @host.checked(() => {
                  call(geometries, "set", [key, decode_mesh(bytes)])
                })
                |> ignore
                undef()
              })
            }),
          ],
        ),
      ])
      wait(() => pending_item)
    })
    |> ignore
    return obj([
      ("manifest", manifest),
      ("xml", xml),
      ("geometries", geometries),
    ])
  })
}

///|
let numbers : Ref[V] = Ref(undef())

///|
let children : Ref[V] = Ref(undef())

///|
fn transform(group : V, node : V) -> V {
  call(prop(group, "position"), "fromArray", [
    invoke(numbers.val, [node, v("pos"), sequence([v(0), v(0), v(0)])]),
  ])
  |> ignore
  let q : V = invoke(numbers.val, [
    node,
    v("quat"),
    sequence([v(1), v(0), v(0), v(0)]),
  ])
  call(
    call(prop(group, "quaternion"), "set", [
      lookup(q, v(1)),
      lookup(q, v(2)),
      lookup(q, v(3)),
      lookup(q, v(0)),
    ]),
    "normalize",
    [],
  )
  |> ignore
  if truthy(call(node, "hasAttribute", [v("euler")])) {
    return throw_value(
      invoke(global_value("Error"), [v("模型存在未支持的旋转表示")]),
    )
  }
  undef()
}

///|
#export_name("ctor__E1Viewer__Object__3")
pub fn e1_viewer_init(receiver : V, canvas : V, assets : V, input_2 : V) -> V {
  let group_2851 : V = default_value(input_2, () => obj([]))
  let hero : V = default_value(prop(group_2851, "hero"), () => v(false))
  let visual_group : V = default_value(prop(group_2851, "visualGroup"), () =>
    absent)
  put(receiver, "visualGroup", visual_group) |> ignore
  put(receiver, "canvas", canvas) |> ignore
  put(receiver, "hero", hero) |> ignore
  put(receiver, "visible", v(true)) |> ignore
  put(receiver, "assets", assets) |> ignore
  put(receiver, "joints", make(global_value("Map"), [])) |> ignore
  put(
    receiver,
    "renderer",
    make(prop(prop(api_bindings, "dependency_0"), "WebGLRenderer"), [
      obj([("canvas", canvas), ("antialias", v(true)), ("alpha", hero)]),
    ]),
  )
  |> ignore
  call(prop(receiver, "renderer"), "setPixelRatio", [
    call(global_value("Math"), "min", [global_value("devicePixelRatio"), v(1.7)]),
  ])
  |> ignore
  put(prop(prop(receiver, "renderer"), "shadowMap"), "enabled", v(true))
  |> ignore
  put(
    prop(prop(receiver, "renderer"), "shadowMap"),
    "type",
    prop(prop(api_bindings, "dependency_0"), "PCFSoftShadowMap"),
  )
  |> ignore
  call(prop(receiver, "renderer"), "setClearColor", [
    if truthy(hero) {
      v(16777215)
    } else {
      v(16185336)
    },
    if truthy(hero) {
      v(0)
    } else {
      v(1)
    },
  ])
  |> ignore
  put(
    receiver,
    "scene",
    make(prop(prop(api_bindings, "dependency_0"), "Scene"), []),
  )
  |> ignore
  put(
    receiver,
    "camera",
    make(prop(prop(api_bindings, "dependency_0"), "PerspectiveCamera"), [
      v(32),
      v(1),
      v(0.02),
      v(40),
    ]),
  )
  |> ignore
  call(prop(prop(receiver, "camera"), "up"), "set", [v(0), v(0), v(1)])
  |> ignore
  put(
    receiver,
    "controls",
    make(orbit_controls.val, [prop(receiver, "camera"), canvas]),
  )
  |> ignore
  put(prop(receiver, "controls"), "enablePan", v(false)) |> ignore
  put(prop(receiver, "controls"), "minDistance", v(1.3)) |> ignore
  put(prop(receiver, "controls"), "maxDistance", v(7)) |> ignore
  put(
    prop(receiver, "controls"),
    "maxPolarAngle",
    v(number(prop(global_value("Math"), "PI")) * 0.49),
  )
  |> ignore
  put(prop(receiver, "controls"), "autoRotateSpeed", v(0.65)) |> ignore
  call(prop(receiver, "controls"), "addEventListener", [
    v("change"),
    v(() => call(receiver, "render", [])),
  ])
  |> ignore
  call(prop(receiver, "canvas"), "addEventListener", [
    v("keydown"),
    v((event : V) => {
      if truthy(
          v(
            !truthy(
              call(
                sequence([
                  v("ArrowLeft"),
                  v("ArrowRight"),
                  v("ArrowUp"),
                  v("ArrowDown"),
                ]),
                "includes",
                [prop(event, "key")],
              ),
            ),
          ),
        ) {
        return undef()
      }
      call(event, "preventDefault", []) |> ignore
      let offset : V = call(
        call(prop(prop(receiver, "camera"), "position"), "clone", []),
        "sub",
        [prop(prop(receiver, "controls"), "target")],
      )
      let spherical : V = call(
        make(prop(prop(api_bindings, "dependency_0"), "Spherical"), []),
        "setFromVector3",
        [
          make(prop(prop(api_bindings, "dependency_0"), "Vector3"), [
            prop(offset, "x"),
            prop(offset, "z"),
            v(-scalar(offset, "y")),
          ]),
        ],
      )
      if truthy(v(same(prop(event, "key"), v("ArrowLeft")))) {
        put(
          spherical,
          "theta",
          v(number(prop(spherical, "theta")) - number(v(0.12))),
        )
        |> ignore
      }
      if truthy(v(same(prop(event, "key"), v("ArrowRight")))) {
        put(spherical, "theta", combine(prop(spherical, "theta"), v(0.12)))
        |> ignore
      }
      if truthy(v(same(prop(event, "key"), v("ArrowUp")))) {
        put(
          spherical,
          "radius",
          call(global_value("Math"), "max", [
            v(1.3),
            v(scalar(spherical, "radius") * 0.9),
          ]),
        )
        |> ignore
      }
      if truthy(v(same(prop(event, "key"), v("ArrowDown")))) {
        put(
          spherical,
          "radius",
          call(global_value("Math"), "min", [
            v(7),
            v(scalar(spherical, "radius") * 1.1),
          ]),
        )
        |> ignore
      }
      let v_value : V = call(
        make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
        "setFromSpherical",
        [spherical],
      )
      call(
        call(prop(prop(receiver, "camera"), "position"), "set", [
          prop(v_value, "x"),
          v(-scalar(v_value, "z")),
          prop(v_value, "y"),
        ]),
        "add",
        [prop(prop(receiver, "controls"), "target")],
      )
      |> ignore
      call(prop(receiver, "controls"), "update", []) |> ignore
      call(receiver, "render", []) |> ignore
      undef()
    }),
  ])
  |> ignore
  let sky : V = make(
    prop(prop(api_bindings, "dependency_0"), "HemisphereLight"),
    [v(16777215), v(10528411), v(2.05)],
  )
  call(prop(sky, "position"), "set", [v(0), v(0), v(1)]) |> ignore
  call(prop(receiver, "scene"), "add", [sky]) |> ignore
  let key : V = make(
    prop(prop(api_bindings, "dependency_0"), "DirectionalLight"),
    [v(16775406), v(2.7)],
  )
  call(prop(key, "position"), "set", [v(2), v(-3.0), v(5)]) |> ignore
  put(key, "castShadow", v(true)) |> ignore
  call(prop(prop(key, "shadow"), "mapSize"), "set", [v(1024), v(1024)])
  |> ignore
  call(global_value("Object"), "assign", [
    prop(prop(key, "shadow"), "camera"),
    obj([
      ("left", v(-2.0)),
      ("right", v(2)),
      ("top", v(2)),
      ("bottom", v(-2.0)),
      ("near", v(0.1)),
      ("far", v(12)),
    ]),
  ])
  |> ignore
  put(prop(key, "shadow"), "normalBias", v(0.006)) |> ignore
  call(prop(receiver, "scene"), "add", [key]) |> ignore
  let fill : V = make(
    prop(prop(api_bindings, "dependency_0"), "DirectionalLight"),
    [v(14216191), v(1.8)],
  )
  call(prop(fill, "position"), "set", [v(-2.0), v(2), v(2)]) |> ignore
  call(prop(receiver, "scene"), "add", [fill]) |> ignore
  let floor : V = make(prop(prop(api_bindings, "dependency_0"), "Mesh"), [
    make(prop(prop(api_bindings, "dependency_0"), "PlaneGeometry"), [
      v(100),
      v(100),
    ]),
    make(prop(prop(api_bindings, "dependency_0"), "ShadowMaterial"), [
      obj([("opacity", v(0.13))]),
    ]),
  ])
  put(prop(floor, "position"), "z", v(-0.003)) |> ignore
  put(floor, "receiveShadow", v(true)) |> ignore
  call(prop(receiver, "scene"), "add", [floor]) |> ignore
  if truthy(v(!truthy(hero))) {
    let grid : V = make(
      prop(prop(api_bindings, "dependency_0"), "GridHelper"),
      [v(6), v(24), v(13883353), v(14738405)],
    )
    put(
      prop(grid, "rotation"),
      "x",
      v(number(prop(global_value("Math"), "PI")) / 2.0),
    )
    |> ignore
    put(prop(grid, "position"), "z", v(-0.004)) |> ignore
    put(prop(grid, "material"), "transparent", v(true)) |> ignore
    put(prop(grid, "material"), "opacity", v(0.45)) |> ignore
    call(prop(receiver, "scene"), "add", [grid]) |> ignore
    put(
      prop(receiver, "scene"),
      "fog",
      make(prop(prop(api_bindings, "dependency_0"), "Fog"), [
        v(16185336),
        v(4),
        v(9),
      ]),
    )
    |> ignore
  }
  put(
    receiver,
    "root",
    call(receiver, "body", [
      lookup(
        invoke(children.val, [
          call(prop(assets, "xml"), "querySelector", [v("worldbody")]),
          v("body"),
        ]),
        v(0),
      ),
    ]),
  )
  |> ignore
  call(prop(receiver, "scene"), "add", [prop(receiver, "root")]) |> ignore
  put(receiver, "anchor", sequence([v(0), v(0)])) |> ignore
  call(receiver, "pose", [
    sequence(
      spread([
        sequence([v(0)]),
        sequence([v(0)]),
        sequence([v(0.85)]),
        sequence([v(0)]),
        sequence([v(0)]),
        sequence([v(0)]),
        sequence([v(1)]),
        v(
          call(global_value("Array"), "from", [
            prop(prop(prop(assets, "manifest"), "robot"), "default_q"),
          ]),
        ),
      ]).cast(),
    ),
  ])
  |> ignore
  if truthy(hero) {
    put(
      prop(prop(receiver, "root"), "position"),
      "z",
      v(
        number(prop(prop(prop(receiver, "root"), "position"), "z")) -
        number(
          prop(
            prop(
              call(
                make(prop(prop(api_bindings, "dependency_0"), "Box3"), []),
                "setFromObject",
                [prop(receiver, "root")],
              ),
              "min",
            ),
            "z",
          ),
        ),
      ),
    )
    |> ignore
  }
  call(receiver, "setView", [v("perspective")]) |> ignore
  put(
    receiver,
    "observer",
    make(global_value("ResizeObserver"), [v(() => call(receiver, "render", []))]),
  )
  |> ignore
  call(prop(receiver, "observer"), "observe", [canvas]) |> ignore
  put(
    receiver,
    "visibility",
    make(global_value("IntersectionObserver"), [
      v((arg_0 : V) => {
        let group_6362 : V = arg_0
        let entry : V = opt(group_6362, "0")
        put(receiver, "visible", prop(entry, "isIntersecting")) |> ignore
        if truthy(prop(receiver, "visible")) {
          call(receiver, "render", []) |> ignore
        }
        undef()
      }),
    ]),
  )
  |> ignore
  call(prop(receiver, "visibility"), "observe", [canvas]) |> ignore
  call(receiver, "render", []) |> ignore
  undef()
}

///|
#export_name("method__E1Viewer__body__1")
pub fn e1_viewer_body(receiver : V, node : V) -> V {
  let group : V = make(prop(prop(api_bindings, "dependency_0"), "Group"), [])
  transform(group, node) |> ignore
  let mut parent : V = group
  for joint in entries(invoke(children.val, [node, v("joint")])) {
    let name : V = call(joint, "getAttribute", [v("name")])
    let pivot : V = make(prop(prop(api_bindings, "dependency_0"), "Group"), [])
    let undo : V = make(prop(prop(api_bindings, "dependency_0"), "Group"), [])
    let pos : V = invoke(numbers.val, [
      joint,
      v("pos"),
      sequence([v(0), v(0), v(0)]),
    ])
    let axis : V = call(
      call(
        make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
        "fromArray",
        [invoke(numbers.val, [joint, v("axis"), sequence([v(0), v(0), v(1)])])],
      ),
      "normalize",
      [],
    )
    call(prop(pivot, "position"), "fromArray", [pos]) |> ignore
    call(call(prop(undo, "position"), "fromArray", [pos]), "multiplyScalar", [
      v(-1.0),
    ])
    |> ignore
    call(parent, "add", [pivot]) |> ignore
    call(pivot, "add", [undo]) |> ignore
    ({
      parent = undo
      parent
    })
    |> ignore
    call(prop(receiver, "joints"), "set", [
      name,
      obj([("pivot", pivot), ("axis", axis)]),
    ])
    |> ignore
  }
  for geom in entries(invoke(children.val, [node, v("geom")])) {
    if truthy(
        then_value(v(!same(prop(receiver, "visualGroup"), absent)), () => {
          v(
            !same(
              call(geom, "getAttribute", [v("group")]),
              prop(receiver, "visualGroup"),
            ),
          )
        }),
      ) {
      continue
    }
    let mut geometry : V = undef()
    if truthy(v(same(call(geom, "getAttribute", [v("type")]), v("mesh")))) {
      let name : V = call(geom, "getAttribute", [v("mesh")])
      let asset : V = call(
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                call(
                  prop(prop(receiver, "assets"), "xml"),
                  "querySelectorAll",
                  [v("asset > mesh")],
                ),
              ]),
            ),
          ]).cast(),
        ),
        "find",
        [v((m : V) => v(same(call(m, "getAttribute", [v("name")]), name)))],
      )
      ({
        geometry = call(prop(prop(receiver, "assets"), "geometries"), "get", [
          optional_method(
            optional_method(
              optional_method(asset, "getAttribute", [v("file")]),
              "split",
              [v("/")],
            ),
            "at",
            [v(-1.0)],
          ),
        ])
        geometry
      })
      |> ignore
      if truthy(v(!truthy(geometry))) {
        return throw_value(
          invoke(global_value("Error"), [
            combine(v("缺少 E1 网格："), name),
          ]),
        )
      }
    } else if truthy(v(same(call(geom, "getAttribute", [v("type")]), v("box")))) {
      let size : V = invoke(numbers.val, [
        geom,
        v("size"),
        sequence([v(0), v(0), v(0)]),
      ])
      ({
        geometry = make(
          prop(prop(api_bindings, "dependency_0"), "BoxGeometry"),
          spread([
            v(
              call(global_value("Array"), "from", [
                call(size, "map", [v((v_value : V) => v(number(v_value) * 2.0))]),
              ]),
            ),
          ]).cast(),
        )
        geometry
      })
      |> ignore
    } else {
      continue
    }
    let rgba : V = invoke(numbers.val, [
      geom,
      v("rgba"),
      sequence([v(0.7), v(0.72), v(0.73), v(1)]),
    ])
    let material : V = make(
      prop(prop(api_bindings, "dependency_0"), "MeshStandardMaterial"),
      [
        obj([
          (
            "color",
            make(
              prop(prop(api_bindings, "dependency_0"), "Color"),
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(rgba, "slice", [v(0), v(3)]),
                  ]),
                ),
              ]).cast(),
            ),
          ),
          ("metalness", v(0.3)),
          ("roughness", v(0.44)),
        ]),
      ],
    )
    let mesh : V = make(prop(prop(api_bindings, "dependency_0"), "Mesh"), [
      geometry, material,
    ])
    transform(mesh, geom) |> ignore
    put(mesh, "castShadow", v(true)) |> ignore
    put(mesh, "receiveShadow", v(true)) |> ignore
    call(parent, "add", [mesh]) |> ignore
  }
  for child in entries(invoke(children.val, [node, v("body")])) {
    call(parent, "add", [call(receiver, "body", [child])]) |> ignore
  }
  return group
}

///|
#export_name("method__E1Viewer__pose__1")
pub fn e1_viewer_pose(receiver : V, row : V) -> V {
  call(prop(prop(receiver, "root"), "position"), "set", [
    v(
      number(lookup(row, v(0))) - number(lookup(prop(receiver, "anchor"), v(0))),
    ),
    v(
      number(lookup(row, v(1))) - number(lookup(prop(receiver, "anchor"), v(1))),
    ),
    lookup(row, v(2)),
  ])
  |> ignore
  call(
    call(prop(prop(receiver, "root"), "quaternion"), "set", [
      lookup(row, v(3)),
      lookup(row, v(4)),
      lookup(row, v(5)),
      lookup(row, v(6)),
    ]),
    "normalize",
    [],
  )
  |> ignore
  call(
    prop(prop(prop(prop(receiver, "assets"), "manifest"), "robot"), "joints"),
    "forEach",
    [
      v((name : V, i : V) => {
        let joint : V = call(prop(receiver, "joints"), "get", [name])
        if truthy(v(!truthy(joint))) {
          return throw_value(
            invoke(global_value("Error"), [
              combine(v("缺少 E1 关节："), name),
            ]),
          )
        }
        call(prop(prop(joint, "pivot"), "quaternion"), "setFromAxisAngle", [
          prop(joint, "axis"),
          lookup(row, combine(v(7), i)),
        ])
        |> ignore
        undef()
      }),
    ],
  )
  |> ignore
  undef()
}

///|
#export_name("method__E1Viewer__setView__1")
pub fn e1_viewer_set_view(receiver : V, view : V) -> V {
  call(prop(prop(receiver, "controls"), "target"), "set", [v(0), v(0), v(0.73)])
  |> ignore
  call(
    prop(prop(receiver, "camera"), "position"),
    "set",
    spread([
      v(
        call(global_value("Array"), "from", [
          if truthy(v(same(view, v("front")))) {
            sequence([v(3.05), v(0), v(0.95)])
          } else if truthy(v(same(view, v("side")))) {
            sequence([v(0), v(-3.05), v(0.95)])
          } else {
            sequence([v(2.05), v(-3.15), v(1.28)])
          },
        ]),
      ),
    ]).cast(),
  )
  |> ignore
  call(prop(receiver, "controls"), "update", []) |> ignore
  call(receiver, "render", []) |> ignore
  undef()
}

///|
#export_name("method__E1Viewer__render__0")
pub fn e1_viewer_render(receiver : V) -> V {
  if truthy(
      fallback(v(!truthy(prop(receiver, "visible"))), () => {
        prop(global_value("document"), "hidden")
      }),
    ) {
    return undef()
  }
  let width : V = prop(prop(receiver, "canvas"), "clientWidth")
  let height : V = prop(prop(receiver, "canvas"), "clientHeight")
  if truthy(fallback(v(!truthy(width)), () => v(!truthy(height)))) {
    return undef()
  }
  if truthy(
      fallback(v(!same(width, prop(receiver, "width"))), () => {
        v(!same(height, prop(receiver, "height")))
      }),
    ) {
    put(receiver, "width", width) |> ignore
    put(receiver, "height", height) |> ignore
    call(prop(receiver, "renderer"), "setSize", [width, height, v(false)])
    |> ignore
    put(prop(receiver, "camera"), "aspect", v(number(width) / number(height)))
    |> ignore
    call(prop(receiver, "camera"), "updateProjectionMatrix", []) |> ignore
  }
  call(prop(receiver, "renderer"), "render", [
    prop(receiver, "scene"),
    prop(receiver, "camera"),
  ])
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  orbit_controls.val = prop(prop(api_bindings, "dependency_0"), "OrbitControls")
  asset_u_r_l.val = v((file : V) => {
    prop(
      make(global_value("URL"), [
        v("./e1/assets/" + string(file)),
        prop(global_value("document"), "baseURI"),
      ]),
      "href",
    )
  })
  numbers.val = v((node : V, attr : V, fallback_value : V) => {
    if truthy(call(node, "hasAttribute", [attr])) {
      call(
        call(call(call(node, "getAttribute", [attr]), "trim", []), "split", [
          make(global_value("RegExp"), [v("\\s+"), v("")]),
        ]),
        "map",
        [global_value("Number")],
      )
    } else {
      fallback_value
    }
  })
  children.val = v((node : V, tag : V) => {
    call(
      sequence(
        spread([
          v(call(global_value("Array"), "from", [prop(node, "children")])),
        ]).cast(),
      ),
      "filter",
      [v((n : V) => v(same(prop(n, "tagName"), tag)))],
    )
  })
  obj([
    ("assetURL", asset_u_r_l.val),
    ("loadFile", v(load_file)),
    ("verify", v(verify)),
    ("decodeMesh", v(decode_mesh)),
    ("loadAssets", v(load_assets)),
    ("loadReplayAssets", v(load_replay_assets)),
  ])
}
