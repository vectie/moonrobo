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
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let orbit_controls : Ref[V] = Ref(undef())

///|
let rot : Ref[V] = Ref(undef())

///|
let goal_ghost : Ref[V] = Ref(undef())

///|
let world_ghost : Ref[V] = Ref(undef())

///|
#export_name("ctor__Viewer__Object__4")
pub fn viewer_init(
  receiver : V,
  canvas : V,
  model : V,
  on_push : V,
  input_3 : V,
) -> V {
  let group_447 : V = default_value(input_3, () => obj([]))
  let studio : V = default_value(prop(group_447, "studio"), () => v(false))
  let lane : V = default_value(prop(group_447, "lane"), () => v("all"))
  put(receiver, "lane", lane) |> ignore
  put(receiver, "overlay", obj([("goal", v(false)), ("physics", v(false))]))
  |> ignore
  put(receiver, "studio", studio) |> ignore
  put(
    receiver,
    "renderer",
    make(prop(prop(api_bindings, "dependency_0"), "WebGLRenderer"), [
      obj([
        ("canvas", canvas),
        ("antialias", v(true)),
        ("alpha", v(false)),
        ("preserveDrawingBuffer", v(true)),
      ]),
    ]),
  )
  |> ignore
  call(prop(receiver, "renderer"), "setPixelRatio", [
    call(global_value("Math"), "min", [global_value("devicePixelRatio"), v(1.8)]),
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
  put(
    receiver,
    "scene",
    make(prop(prop(api_bindings, "dependency_0"), "Scene"), []),
  )
  |> ignore
  put(
    prop(receiver, "scene"),
    "background",
    make(prop(prop(api_bindings, "dependency_0"), "Color"), [
      if truthy(studio) {
        v(16777215)
      } else {
        v(16250874)
      },
    ]),
  )
  |> ignore
  put(
    prop(receiver, "scene"),
    "fog",
    make(prop(prop(api_bindings, "dependency_0"), "FogExp2"), [
      prop(prop(receiver, "scene"), "background"),
      v(0.075),
    ]),
  )
  |> ignore
  put(
    receiver,
    "camera",
    make(prop(prop(api_bindings, "dependency_0"), "PerspectiveCamera"), [
      v(32),
      v(1),
      v(0.03),
      v(80),
    ]),
  )
  |> ignore
  call(prop(prop(receiver, "camera"), "up"), "set", [v(0), v(0), v(1)])
  |> ignore
  call(
    prop(prop(receiver, "camera"), "position"),
    "set",
    spread([
      v(
        call(global_value("Array"), "from", [
          if truthy(studio) {
            sequence([v(1.85), v(-3.35), v(1.26)])
          } else {
            sequence([v(3.45), v(-2.05), v(1.55)])
          },
        ]),
      ),
    ]).cast(),
  )
  |> ignore
  put(
    receiver,
    "controls",
    make(orbit_controls.val, [prop(receiver, "camera"), canvas]),
  )
  |> ignore
  call(prop(prop(receiver, "controls"), "target"), "set", [
    v(0),
    v(0),
    if truthy(studio) {
      v(0.64)
    } else {
      v(0.77)
    },
  ])
  |> ignore
  put(
    prop(receiver, "controls"),
    "maxPolarAngle",
    v(number(prop(global_value("Math"), "PI")) * 0.48),
  )
  |> ignore
  put(prop(receiver, "controls"), "minDistance", v(1.35)) |> ignore
  put(prop(receiver, "controls"), "maxDistance", v(12)) |> ignore
  let sky : V = make(
    prop(prop(api_bindings, "dependency_0"), "HemisphereLight"),
    [
      v(16777215),
      if truthy(studio) {
        v(9867646)
      } else {
        v(9605782)
      },
      if truthy(studio) {
        v(2.5)
      } else {
        v(1.9)
      },
    ],
  )
  call(prop(sky, "up"), "set", [v(0), v(0), v(1)]) |> ignore
  call(prop(sky, "position"), "set", [v(0), v(0), v(4)]) |> ignore
  call(prop(receiver, "scene"), "add", [sky]) |> ignore
  put(
    receiver,
    "key",
    make(prop(prop(api_bindings, "dependency_0"), "DirectionalLight"), [
      v(16777215),
      v(3.15),
    ]),
  )
  |> ignore
  call(prop(prop(receiver, "key"), "position"), "set", [v(3), v(-4.0), v(7)])
  |> ignore
  put(prop(receiver, "key"), "castShadow", v(true)) |> ignore
  call(prop(prop(prop(receiver, "key"), "shadow"), "mapSize"), "set", [
    v(2048),
    v(2048),
  ])
  |> ignore
  put(prop(prop(prop(receiver, "key"), "shadow"), "camera"), "left", v(-5.0))
  |> ignore
  put(prop(prop(prop(receiver, "key"), "shadow"), "camera"), "right", v(5))
  |> ignore
  put(prop(prop(prop(receiver, "key"), "shadow"), "camera"), "top", v(5))
  |> ignore
  put(prop(prop(prop(receiver, "key"), "shadow"), "camera"), "bottom", v(-5.0))
  |> ignore
  put(prop(prop(receiver, "key"), "shadow"), "normalBias", v(0.018)) |> ignore
  call(prop(receiver, "scene"), "add", [
    prop(receiver, "key"),
    prop(prop(receiver, "key"), "target"),
  ])
  |> ignore
  let floor : V = make(prop(prop(api_bindings, "dependency_0"), "Mesh"), [
    make(prop(prop(api_bindings, "dependency_0"), "PlaneGeometry"), [
      v(140),
      v(140),
    ]),
    make(prop(prop(api_bindings, "dependency_0"), "ShadowMaterial"), [
      obj([("opacity", if truthy(studio) { v(0.12) } else { v(0.14) })]),
    ]),
  ])
  put(floor, "receiveShadow", v(true)) |> ignore
  put(prop(floor, "position"), "z", v(-0.006)) |> ignore
  call(prop(receiver, "scene"), "add", [floor]) |> ignore
  let grid : V = make(prop(prop(api_bindings, "dependency_0"), "GridHelper"), [
    v(100),
    v(100),
    v(12171711),
    v(12171711),
  ])
  put(
    prop(grid, "rotation"),
    "x",
    v(number(prop(global_value("Math"), "PI")) / 2.0),
  )
  |> ignore
  put(prop(grid, "material"), "transparent", v(true)) |> ignore
  put(prop(grid, "material"), "opacity", v(0.22)) |> ignore
  put(grid, "visible", v(!truthy(studio))) |> ignore
  put(prop(grid, "position"), "z", v(-0.003)) |> ignore
  call(prop(receiver, "scene"), "add", [grid]) |> ignore
  if truthy(v(!truthy(studio))) {
    put(grid, "visible", v(false)) |> ignore
    put(
      receiver,
      "floorGrid",
      make(prop(prop(api_bindings, "dependency_0"), "Mesh"), [
        make(prop(prop(api_bindings, "dependency_0"), "PlaneGeometry"), [
          v(100),
          v(100),
        ]),
        make(prop(prop(api_bindings, "dependency_0"), "ShaderMaterial"), [
          obj([
            ("transparent", v(true)),
            ("depthWrite", v(false)),
            (
              "uniforms",
              obj([
                (
                  "center",
                  obj([
                    (
                      "value",
                      make(
                        prop(prop(api_bindings, "dependency_0"), "Vector2"),
                        [],
                      ),
                    ),
                  ]),
                ),
                ("angle", obj([("value", v(0))])),
              ]),
            ),
            (
              "vertexShader",
              v(
                "varying vec2 floorXY; void main(){vec4 w=modelMatrix*vec4(position,1.);floorXY=w.xy;gl_Position=projectionMatrix*viewMatrix*w;}",
              ),
            ),
            (
              "fragmentShader",
              v(
                "varying vec2 floorXY; uniform vec2 center; uniform float angle;\n        void main(){float c=cos(angle),s=sin(angle);vec2 uv=mat2(c,-s,s,c)*floorXY;\n        vec2 d=abs(fract(uv+.5)-.5)/max(fwidth(uv),vec2(.0001));\n        float line=1.-smoothstep(.25,1.4,min(d.x,d.y));\n        gl_FragColor=vec4(.58,.58,.61,.35*line*(1.-smoothstep(.6,3.8,distance(floorXY,center))));}",
              ),
            ),
          ]),
        ]),
      ]),
    )
    |> ignore
    put(prop(prop(receiver, "floorGrid"), "position"), "z", v(-0.002)) |> ignore
    call(prop(receiver, "scene"), "add", [prop(receiver, "floorGrid")])
    |> ignore
    let texture_canvas : V = call(global_value("document"), "createElement", [
      v("canvas"),
    ])
    put(texture_canvas, "width", put(texture_canvas, "height", v(128)))
    |> ignore
    let ctx : V = call(texture_canvas, "getContext", [v("2d")])
    let fade : V = call(ctx, "createRadialGradient", [
      v(64),
      v(64),
      v(0),
      v(64),
      v(64),
      v(64),
    ])
    call(fade, "addColorStop", [v(0), v("rgba(0,0,0,.21)")]) |> ignore
    call(fade, "addColorStop", [v(0.4), v("rgba(0,0,0,.11)")]) |> ignore
    call(fade, "addColorStop", [v(1), v("rgba(0,0,0,0)")]) |> ignore
    put(ctx, "fillStyle", fade) |> ignore
    call(ctx, "fillRect", [v(0), v(0), v(128), v(128)]) |> ignore
    put(
      receiver,
      "contact",
      make(prop(prop(api_bindings, "dependency_0"), "Mesh"), [
        make(prop(prop(api_bindings, "dependency_0"), "PlaneGeometry"), [
          v(1.15),
          v(0.91),
        ]),
        make(prop(prop(api_bindings, "dependency_0"), "MeshBasicMaterial"), [
          obj([
            (
              "map",
              make(prop(prop(api_bindings, "dependency_0"), "CanvasTexture"), [
                texture_canvas,
              ]),
            ),
            ("transparent", v(true)),
            ("depthWrite", v(false)),
          ]),
        ]),
      ]),
    )
    |> ignore
    call(prop(receiver, "scene"), "add", [prop(receiver, "contact")]) |> ignore
    put(prop(floor, "material"), "opacity", v(0.045)) |> ignore
  }
  put(receiver, "robots", sequence([])) |> ignore
  put(
    receiver,
    "geometries",
    sequence([prop(floor, "geometry"), prop(grid, "geometry")]),
  )
  |> ignore
  put(
    receiver,
    "materials",
    sequence([prop(floor, "material"), prop(grid, "material")]),
  )
  |> ignore
  let ghost_depth : V = make(
    prop(prop(api_bindings, "dependency_0"), "MeshBasicMaterial"),
    [
      obj([
        ("colorWrite", v(false)),
        ("depthWrite", v(true)),
        ("transparent", v(true)),
      ]),
    ],
  )
  call(prop(receiver, "materials"), "push", [ghost_depth]) |> ignore
  let cache : V = make(global_value("Map"), [])
  for lane = v(0); truthy(v(number(lane) < 3.0)); lane = v(number(lane) + 1.0) {
    let group : V = make(prop(prop(api_bindings, "dependency_0"), "Group"), [])
    let items : V = sequence([])
    call(prop(receiver, "scene"), "add", [group]) |> ignore
    call(prop(receiver, "robots"), "push", [
      obj([("group", group), ("items", items)]),
    ])
    |> ignore
    for g = v(0)
        truthy(v(number(g) < number(prop(model, "ngeom"))))
        g = v(number(g) + 1.0) {
      let id : V = lookup(prop(model, "geom_dataid"), g)
      if truthy(
          fallback(
            fallback(v(!same(lookup(prop(model, "geom_type"), g), v(7))), () => {
              v(number(id) < 0.0)
            }),
            () => v(!same(lookup(prop(model, "geom_group"), g), v(1))),
          ),
        ) {
        continue
      }
      if truthy(v(!truthy(call(cache, "has", [id])))) {
        let geo : V = make(
          prop(prop(api_bindings, "dependency_0"), "BufferGeometry"),
          [],
        )
        let v_value : V = lookup(prop(model, "mesh_vertadr"), id)
        let n : V = lookup(prop(model, "mesh_vertnum"), id)
        let fi : V = lookup(prop(model, "mesh_faceadr"), id)
        let fn_value : V = lookup(prop(model, "mesh_facenum"), id)
        call(geo, "setAttribute", [
          v("position"),
          make(
            prop(prop(api_bindings, "dependency_0"), "Float32BufferAttribute"),
            [
              call(prop(model, "mesh_vert"), "slice", [
                v(3.0 * number(v_value)),
                v(3.0 * number(combine(v_value, n))),
              ]),
              v(3),
            ],
          ),
        ])
        |> ignore
        call(geo, "setIndex", [
          make(
            prop(prop(api_bindings, "dependency_0"), "Uint32BufferAttribute"),
            [
              make(global_value("Uint32Array"), [
                call(prop(model, "mesh_face"), "slice", [
                  v(3.0 * number(fi)),
                  v(3.0 * number(combine(fi, fn_value))),
                ]),
              ]),
              v(1),
            ],
          ),
        ])
        |> ignore
        call(geo, "computeVertexNormals", []) |> ignore
        call(cache, "set", [id, geo]) |> ignore
        call(prop(receiver, "geometries"), "push", [geo]) |> ignore
      }
      let shade : V = lookup(prop(model, "geom_rgba"), v(4.0 * number(g)))
      let dark : V = v(number(shade) < 0.32)
      let color : V = if truthy(v(same(lane, v(1)))) {
        if truthy(dark) {
          v(2698545)
        } else {
          v(14935518)
        }
      } else if truthy(v(same(lane, v(0)))) {
        if truthy(dark) {
          v(1592649)
        } else {
          v(7644826)
        }
      } else if truthy(dark) {
        v(9325107)
      } else {
        v(14588023)
      }
      let material : V = make(
        prop(prop(api_bindings, "dependency_0"), "MeshStandardMaterial"),
        [
          obj([("color", color), ("metalness", v(0.23)), ("roughness", v(0.44))]),
        ],
      )
      call(prop(receiver, "materials"), "push", [material]) |> ignore
      let mesh : V = make(prop(prop(api_bindings, "dependency_0"), "Mesh"), [
        call(cache, "get", [id]),
        material,
      ])
      put(mesh, "castShadow", v(true)) |> ignore
      put(mesh, "receiveShadow", v(true)) |> ignore
      let mut depth : V = undef()
      if truthy(then_value(v(!truthy(studio)), () => v(!same(lane, v(1))))) {
        ({
          depth = make(prop(prop(api_bindings, "dependency_0"), "Mesh"), [
            prop(mesh, "geometry"),
            ghost_depth,
          ])
          depth
        })
        |> ignore
        put(depth, "visible", v(false)) |> ignore
        call(mesh, "add", [depth]) |> ignore
      }
      call(group, "add", [mesh]) |> ignore
      call(items, "push", [
        obj([
          ("g", g),
          ("mesh", mesh),
          ("depth", depth),
          ("color", color),
          ("soloColor", if truthy(dark) { v(2698545) } else { v(14935518) }),
        ]),
      ])
      |> ignore
    }
  }
  put(receiver, "pointer", absent) |> ignore
  let ray : V = make(prop(prop(api_bindings, "dependency_0"), "Raycaster"), [])
  put(
    receiver,
    "down",
    v((e : V) => {
      if truthy(v(!same(prop(e, "button"), v(0)))) {
        return undef()
      }
      let b : V = call(canvas, "getBoundingClientRect", [])
      call(ray, "setFromCamera", [
        make(prop(prop(api_bindings, "dependency_0"), "Vector2"), [
          v(
            (number(prop(e, "clientX")) - scalar(b, "x")) /
            number(prop(b, "width")) *
            2.0 -
            1.0,
          ),
          v(
            1.0 -
            (number(prop(e, "clientY")) - scalar(b, "y")) /
            number(prop(b, "height")) *
            2.0,
          ),
        ]),
        prop(receiver, "camera"),
      ])
      |> ignore
      if truthy(
          call(prop(receiver, "robots"), "some", [
            v((r : V) => {
              then_value(prop(prop(r, "group"), "visible"), () => {
                prop(
                  call(ray, "intersectObjects", [
                    prop(prop(r, "group"), "children"),
                    v(false),
                  ]),
                  "length",
                )
              })
            }),
          ]),
        ) {
        put(
          receiver,
          "pointer",
          sequence([prop(e, "clientX"), prop(e, "clientY")]),
        )
        |> ignore
        put(prop(receiver, "controls"), "enabled", v(false)) |> ignore
        call(canvas, "setPointerCapture", [prop(e, "pointerId")]) |> ignore
      }
      undef()
    }),
  )
  |> ignore
  put(
    receiver,
    "up",
    v((e : V) => {
      if truthy(v(!truthy(prop(receiver, "pointer")))) {
        return undef()
      }
      let dx : V = v(
        number(prop(e, "clientX")) -
        number(lookup(prop(receiver, "pointer"), v(0))),
      )
      let dy : V = v(
        number(prop(e, "clientY")) -
        number(lookup(prop(receiver, "pointer"), v(1))),
      )
      put(receiver, "pointer", absent) |> ignore
      put(prop(receiver, "controls"), "enabled", v(true)) |> ignore
      if truthy(v(number(call(global_value("Math"), "hypot", [dx, dy])) > 4.0)) {
        let right : V = call(
          make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
          "setFromMatrixColumn",
          [prop(prop(receiver, "camera"), "matrixWorld"), v(0)],
        )
        let fwd : V = make(
          prop(prop(api_bindings, "dependency_0"), "Vector3"),
          [],
        )
        call(prop(receiver, "camera"), "getWorldDirection", [fwd]) |> ignore
        put(fwd, "z", v(0)) |> ignore
        call(fwd, "normalize", []) |> ignore
        call(
          call(call(right, "multiplyScalar", [dx]), "addScaledVector", [
            fwd,
            v(-number(dy)),
          ]),
          "normalize",
          [],
        )
        |> ignore
        invoke(on_push, [prop(right, "x"), prop(right, "y")]) |> ignore
      }
      undef()
    }),
  )
  |> ignore
  call(canvas, "addEventListener", [
    v("pointerdown"),
    prop(receiver, "down"),
    v(true),
  ])
  |> ignore
  call(canvas, "addEventListener", [v("pointerup"), prop(receiver, "up")])
  |> ignore
  put(
    receiver,
    "cancel",
    v(() => {
      put(receiver, "pointer", absent) |> ignore
      put(prop(receiver, "controls"), "enabled", v(true)) |> ignore
      undef()
    }),
  )
  |> ignore
  call(canvas, "addEventListener", [
    v("pointercancel"),
    prop(receiver, "cancel"),
  ])
  |> ignore
  put(
    receiver,
    "resize",
    make(global_value("ResizeObserver"), [v(() => call(receiver, "render", []))]),
  )
  |> ignore
  call(prop(receiver, "resize"), "observe", [canvas]) |> ignore
  put(receiver, "canvas", canvas) |> ignore
  undef()
}

///|
#export_name("method__Viewer__frameClip__1")
pub fn viewer_frame_clip(receiver : V, sim : V) -> V {
  if truthy(prop(receiver, "studio")) {
    return undef()
  }
  let r : V = prop(lookup(prop(sim, "clip"), v(0)), "r")
  let a : V = combine(
    call(global_value("Math"), "atan2", [lookup(r, v(3)), lookup(r, v(0))]),
    v(1.06),
  )
  call(prop(prop(receiver, "controls"), "target"), "set", [v(0), v(0), v(0.45)])
  |> ignore
  call(prop(prop(receiver, "camera"), "position"), "set", [
    v(4.05 * number(call(global_value("Math"), "cos", [a]))),
    v(4.05 * number(call(global_value("Math"), "sin", [a]))),
    v(2.18),
  ])
  |> ignore
  put(
    prop(
      prop(prop(prop(receiver, "floorGrid"), "material"), "uniforms"),
      "angle",
    ),
    "value",
    v(number(a) - number(prop(global_value("Math"), "PI")) / 4.0),
  )
  |> ignore
  put(receiver, "focus", sequence([v(0), v(0)])) |> ignore
  call(prop(receiver, "controls"), "update", []) |> ignore
  undef()
}

///|
#export_name("method__Viewer__update__1")
pub fn viewer_update(receiver : V, sim : V) -> V {
  let origin : V = prop(lookup(prop(sim, "clip"), v(0)), "p")
  let p : V = prop(prop(sim, "data"), "qpos")
  let focus : V = sequence([
    v(number(lookup(p, v(0))) - number(lookup(origin, v(0)))),
    v(number(lookup(p, v(1))) - number(lookup(origin, v(1)))),
  ])
  let before : V = fallback(prop(receiver, "focus"), () => {
    sequence([v(0), v(0)])
  })
  put(
    prop(prop(receiver, "camera"), "position"),
    "x",
    combine(
      prop(prop(prop(receiver, "camera"), "position"), "x"),
      v(number(lookup(focus, v(0))) - number(lookup(before, v(0)))),
    ),
  )
  |> ignore
  put(
    prop(prop(receiver, "camera"), "position"),
    "y",
    combine(
      prop(prop(prop(receiver, "camera"), "position"), "y"),
      v(number(lookup(focus, v(1))) - number(lookup(before, v(1)))),
    ),
  )
  |> ignore
  put(
    prop(prop(receiver, "controls"), "target"),
    "x",
    combine(
      prop(prop(prop(receiver, "controls"), "target"), "x"),
      v(number(lookup(focus, v(0))) - number(lookup(before, v(0)))),
    ),
  )
  |> ignore
  put(
    prop(prop(receiver, "controls"), "target"),
    "y",
    combine(
      prop(prop(prop(receiver, "controls"), "target"), "y"),
      v(number(lookup(focus, v(1))) - number(lookup(before, v(1)))),
    ),
  )
  |> ignore
  put(receiver, "focus", focus) |> ignore
  if truthy(prop(receiver, "floorGrid")) {
    call(
      prop(
        prop(
          prop(prop(prop(receiver, "floorGrid"), "material"), "uniforms"),
          "center",
        ),
        "value",
      ),
      "set",
      spread([v(call(global_value("Array"), "from", [focus]))]).cast(),
    )
    |> ignore
    call(
      prop(prop(receiver, "floorGrid"), "position"),
      "set",
      spread([
        v(call(global_value("Array"), "from", [focus])),
        sequence([v(-0.002)]),
      ]).cast(),
    )
    |> ignore
    call(
      prop(prop(receiver, "contact"), "position"),
      "set",
      spread([
        v(call(global_value("Array"), "from", [focus])),
        sequence([v(-0.001)]),
      ]).cast(),
    )
    |> ignore
    put(
      prop(receiver, "contact"),
      "visible",
      v(!same(prop(receiver, "lane"), v("all"))),
    )
    |> ignore
  }
  for
    element_9710 in entries(
      call(
        sequence([prop(sim, "refData"), prop(sim, "data"), prop(sim, "wmData")]),
        "entries",
        [],
      ),
    ) {
    let group_9710 : V = element_9710
    let lane : V = opt(group_9710, "0")
    let data : V = opt(group_9710, "1")
    let robot : V = lookup(prop(receiver, "robots"), lane)
    let split : V = v(same(prop(receiver, "lane"), v("all")))
    let show_goal : V = then_value(prop(prop(receiver, "overlay"), "goal"), () => {
      v(same(lane, v(0)))
    })
    let show_physics : V = then_value(
      then_value(v(same(prop(receiver, "lane"), v("world"))), () => {
        prop(prop(receiver, "overlay"), "physics")
      }),
      () => v(same(lane, v(1))),
    )
    put(
      prop(robot, "group"),
      "visible",
      then_value(
        fallback(v(!same(lane, v(2))), () => prop(sim, "prediction")),
        () => {
          fallback(
            fallback(
              fallback(split, () => {
                v(
                  same(
                    prop(receiver, "lane"),
                    lookup(
                      sequence([v("goal"), v("physics"), v("world")]),
                      lane,
                    ),
                  ),
                )
              }),
              () => show_goal,
            ),
            () => show_physics,
          )
        },
      ),
    )
    |> ignore
    if truthy(v(!truthy(prop(prop(robot, "group"), "visible")))) {
      continue
    }
    let mut ghost : V = absent
    if truthy(
        then_value(v(!truthy(split)), () => {
          v(!same(prop(receiver, "lane"), v("goal")))
        }),
      ) {
      if truthy(v(same(lane, v(0)))) {
        ({
          ghost = goal_ghost.val
          ghost
        })
        |> ignore
      }
      if truthy(
          then_value(v(same(lane, v(2))), () => {
            prop(prop(receiver, "overlay"), "physics")
          }),
        ) {
        ({
          ghost = world_ghost.val
          ghost
        })
        |> ignore
      }
    }
    let offset : V = if truthy(split) {
      v((number(lane) - 1.0) * 1.18)
    } else {
      v(0)
    }
    let basis : V = prop(
      prop(prop(receiver, "camera"), "matrixWorld"),
      "elements",
    )
    call(prop(prop(robot, "group"), "position"), "set", [
      combine(
        v(-number(lookup(origin, v(0)))),
        v(number(offset) * number(lookup(basis, v(0)))),
      ),
      combine(
        v(-number(lookup(origin, v(1)))),
        v(number(offset) * number(lookup(basis, v(1)))),
      ),
      v(0),
    ])
    |> ignore
    let x : V = prop(data, "geom_xpos")
    let r : V = prop(data, "geom_xmat")
    if truthy(
        fallback(v(!same(prop(robot, "ghost"), ghost)), () => {
          v(!same(prop(robot, "split"), split))
        }),
      ) {
      for element_10804 in entries(prop(robot, "items")) {
        let group_10804 : V = element_10804
        let mesh : V = prop(group_10804, "mesh")
        let depth : V = prop(group_10804, "depth")
        let color : V = prop(group_10804, "color")
        let solo_color : V = prop(group_10804, "soloColor")
        call(prop(prop(mesh, "material"), "color"), "setHex", [
          coalesce(opt(ghost, "color"), () => {
            if truthy(split) {
              color
            } else {
              solo_color
            }
          }),
        ])
        |> ignore
        put(
          prop(mesh, "material"),
          "transparent",
          v(!truthy(v(!truthy(ghost)))),
        )
        |> ignore
        put(
          prop(mesh, "material"),
          "opacity",
          coalesce(opt(ghost, "opacity"), () => v(1)),
        )
        |> ignore
        put(prop(mesh, "material"), "depthWrite", v(!truthy(ghost))) |> ignore
        put(mesh, "castShadow", v(!truthy(ghost))) |> ignore
        put(mesh, "renderOrder", coalesce(opt(ghost, "order"), () => v(0)))
        |> ignore
        if truthy(depth) {
          put(depth, "visible", v(!truthy(v(!truthy(ghost))))) |> ignore
          put(depth, "renderOrder", v(number(prop(mesh, "renderOrder")) - 1.0))
          |> ignore
        }
      }
      put(robot, "ghost", ghost) |> ignore
      put(robot, "split", split) |> ignore
    }
    for element_11414 in entries(prop(robot, "items")) {
      let group_11414 : V = element_11414
      let g : V = prop(group_11414, "g")
      let mesh : V = prop(group_11414, "mesh")
      let i : V = v(number(g) * 9.0)
      call(rot.val, "set", [
        lookup(r, i),
        lookup(r, combine(i, v(1))),
        lookup(r, combine(i, v(2))),
        v(0),
        lookup(r, combine(i, v(3))),
        lookup(r, combine(i, v(4))),
        lookup(r, combine(i, v(5))),
        v(0),
        lookup(r, combine(i, v(6))),
        lookup(r, combine(i, v(7))),
        lookup(r, combine(i, v(8))),
        v(0),
        v(0),
        v(0),
        v(0),
        v(1),
      ])
      |> ignore
      call(prop(mesh, "quaternion"), "setFromRotationMatrix", [rot.val])
      |> ignore
      call(prop(mesh, "position"), "fromArray", [x, v(number(g) * 3.0)])
      |> ignore
    }
  }
  call(receiver, "render", []) |> ignore
  undef()
}

///|
#export_name("method__Viewer__render__0")
pub fn viewer_render(receiver : V) -> V {
  let c : V = prop(prop(receiver, "renderer"), "domElement")
  let w : V = prop(c, "clientWidth")
  let h : V = prop(c, "clientHeight")
  if truthy(fallback(v(!truthy(w)), () => v(!truthy(h)))) {
    return undef()
  }
  let pixel : V = call(prop(receiver, "renderer"), "getPixelRatio", [])
  if truthy(
      fallback(
        v(
          number(
            call(global_value("Math"), "abs", [
              v(number(prop(c, "width")) - number(w) * number(pixel)),
            ]),
          ) >
          1.0,
        ),
        () => {
          v(
            number(
              call(global_value("Math"), "abs", [
                v(number(prop(c, "height")) - number(h) * number(pixel)),
              ]),
            ) >
            1.0,
          )
        },
      ),
    ) {
    call(prop(receiver, "renderer"), "setSize", [w, h, v(false)]) |> ignore
  }
  put(prop(receiver, "camera"), "aspect", v(number(w) / number(h))) |> ignore
  put(
    prop(receiver, "camera"),
    "zoom",
    if truthy(prop(receiver, "studio")) {
      v(1)
    } else {
      v(
        0.73 *
        number(
          if truthy(v(same(prop(receiver, "lane"), v("all")))) {
            call(global_value("Math"), "min", [
              v(1),
              v(number(prop(prop(receiver, "camera"), "aspect")) / 1.08),
            ])
          } else {
            v(1)
          },
        ),
      )
    },
  )
  |> ignore
  call(prop(receiver, "camera"), "updateProjectionMatrix", []) |> ignore
  call(prop(receiver, "controls"), "update", []) |> ignore
  call(prop(receiver, "renderer"), "render", [
    prop(receiver, "scene"),
    prop(receiver, "camera"),
  ])
  |> ignore
  undef()
}

///|
#export_name("method__Viewer__dispose__0")
pub fn viewer_dispose(receiver : V) -> V {
  if truthy(prop(receiver, "floorGrid")) {
    call(prop(prop(receiver, "floorGrid"), "geometry"), "dispose", []) |> ignore
    call(prop(prop(receiver, "floorGrid"), "material"), "dispose", []) |> ignore
    call(prop(prop(receiver, "contact"), "geometry"), "dispose", []) |> ignore
    call(prop(prop(prop(receiver, "contact"), "material"), "map"), "dispose", [])
    |> ignore
    call(prop(prop(receiver, "contact"), "material"), "dispose", []) |> ignore
  }
  call(prop(receiver, "resize"), "disconnect", []) |> ignore
  call(prop(receiver, "canvas"), "removeEventListener", [
    v("pointerdown"),
    prop(receiver, "down"),
    v(true),
  ])
  |> ignore
  call(prop(receiver, "canvas"), "removeEventListener", [
    v("pointerup"),
    prop(receiver, "up"),
  ])
  |> ignore
  call(prop(receiver, "canvas"), "removeEventListener", [
    v("pointercancel"),
    prop(receiver, "cancel"),
  ])
  |> ignore
  call(prop(receiver, "controls"), "dispose", []) |> ignore
  for g in entries(prop(receiver, "geometries")) {
    call(g, "dispose", []) |> ignore
  }
  for m in entries(prop(receiver, "materials")) {
    call(m, "dispose", []) |> ignore
  }
  call(prop(prop(receiver, "key"), "shadow"), "dispose", []) |> ignore
  call(prop(receiver, "renderer"), "dispose", []) |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  orbit_controls.val = prop(prop(api_bindings, "dependency_0"), "OrbitControls")
  rot.val = make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), [])
  goal_ghost.val = obj([
    ("color", v(9342611)),
    ("opacity", v(0.38)),
    ("order", v(2)),
  ])
  world_ghost.val = obj([
    ("color", v(6136293)),
    ("opacity", v(0.55)),
    ("order", v(4)),
  ])
  obj([])
}
