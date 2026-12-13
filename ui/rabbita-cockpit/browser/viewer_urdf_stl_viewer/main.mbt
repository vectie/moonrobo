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
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let viewer_registry : Ref[V] = Ref(undef())

///|
let active_viewer : Ref[V] = Ref(undef())

///|
let active_run_id : Ref[V] = Ref(undef())

///|
let k_editor_select_event : Ref[V] = Ref(undef())

///|
let k_editor_selection_changed_event : Ref[V] = Ref(undef())

///|
let k_layer_storage_key : Ref[V] = Ref(undef())

///|
let state : Ref[V] = Ref(undef())

///|
fn set_status(mount : V, text : V) -> V {
  put(state.val, "status", text) |> ignore
  put(prop(mount, "dataset"), "meshViewerStatus", text) |> ignore
  let mut node : V = call(mount, "querySelector", [v(".mesh-viewer-status")])
  if truthy(v(!truthy(node))) {
    ({
      node = call(global_value("document"), "createElement", [v("div")])
      node
    })
    |> ignore
    put(node, "className", v("mesh-viewer-status")) |> ignore
    call(mount, "appendChild", [node]) |> ignore
  }
  put(node, "textContent", text) |> ignore
  undef()
}

///|
fn parse_scale(value : V) -> V {
  let parts : V = call(
    call(
      call(
        call(
          invoke(global_value("String"), [fallback(value, () => v(""))]),
          "trim",
          [],
        ),
        "split",
        [make(global_value("RegExp"), [v("\\s+"), v("")])],
      ),
      "map",
      [v((part : V) => invoke(global_value("Number"), [part]))],
    ),
    "filter",
    [
      v((part : V) => {
        then_value(call(global_value("Number"), "isFinite", [part]), () => {
          v(number(part) > 0.0)
        })
      }),
    ],
  )
  if truthy(v(same(prop(parts, "length"), v(1)))) {
    return make(prop(prop(api_bindings, "dependency_0"), "Vector3"), [
      lookup(parts, v(0)),
      lookup(parts, v(0)),
      lookup(parts, v(0)),
    ])
  }
  if truthy(v(scalar(parts, "length") >= 3.0)) {
    return make(prop(prop(api_bindings, "dependency_0"), "Vector3"), [
      lookup(parts, v(0)),
      lookup(parts, v(1)),
      lookup(parts, v(2)),
    ])
  }
  return make(prop(prop(api_bindings, "dependency_0"), "Vector3"), [
    v(1),
    v(1),
    v(1),
  ])
}

///|
let moon_to_viewer_matrix : Ref[V] = Ref(undef())

///|
fn pose_matrix(pose : V) -> V {
  let b : V = fallback(opt(pose, "world_basis"), () => obj([]))
  let moon_matrix : V = call(
    make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
    "set",
    [
      invoke(global_value("Number"), [coalesce(prop(b, "xx"), () => v(1))]),
      invoke(global_value("Number"), [coalesce(prop(b, "xy"), () => v(0))]),
      invoke(global_value("Number"), [coalesce(prop(b, "xz"), () => v(0))]),
      invoke(global_value("Number"), [fallback(opt(pose, "x"), () => v(0))]),
      invoke(global_value("Number"), [coalesce(prop(b, "yx"), () => v(0))]),
      invoke(global_value("Number"), [coalesce(prop(b, "yy"), () => v(1))]),
      invoke(global_value("Number"), [coalesce(prop(b, "yz"), () => v(0))]),
      invoke(global_value("Number"), [fallback(opt(pose, "y"), () => v(0))]),
      invoke(global_value("Number"), [coalesce(prop(b, "zx"), () => v(0))]),
      invoke(global_value("Number"), [coalesce(prop(b, "zy"), () => v(0))]),
      invoke(global_value("Number"), [coalesce(prop(b, "zz"), () => v(1))]),
      invoke(global_value("Number"), [fallback(opt(pose, "z"), () => v(0))]),
      v(0),
      v(0),
      v(0),
      v(1),
    ],
  )
  return call(
    make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
    "multiplyMatrices",
    [moon_to_viewer_matrix.val, moon_matrix],
  )
}

///|
fn origin_matrix(origin : V) -> V {
  let position : V = make(prop(prop(api_bindings, "dependency_0"), "Vector3"), [
    invoke(global_value("Number"), [fallback(opt(origin, "x"), () => v(0))]),
    invoke(global_value("Number"), [fallback(opt(origin, "y"), () => v(0))]),
    invoke(global_value("Number"), [fallback(opt(origin, "z"), () => v(0))]),
  ])
  let quaternion : V = call(
    make(prop(prop(api_bindings, "dependency_0"), "Quaternion"), []),
    "setFromEuler",
    [
      make(prop(prop(api_bindings, "dependency_0"), "Euler"), [
        invoke(global_value("Number"), [
          fallback(opt(origin, "roll"), () => v(0)),
        ]),
        invoke(global_value("Number"), [
          fallback(opt(origin, "pitch"), () => v(0)),
        ]),
        invoke(global_value("Number"), [
          fallback(opt(origin, "yaw"), () => v(0)),
        ]),
        v("ZYX"),
      ]),
    ],
  )
  return call(
    make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
    "compose",
    [
      position,
      quaternion,
      make(prop(prop(api_bindings, "dependency_0"), "Vector3"), [
        v(1),
        v(1),
        v(1),
      ]),
    ],
  )
}

///|
fn visual_transform_matrix(instance : V, scale : V) -> V {
  let scale_matrix : V = call(
    make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
    "makeScale",
    [prop(scale, "x"), prop(scale, "y"), prop(scale, "z")],
  )
  return call(pose_matrix(instance), "multiply", [scale_matrix])
}

///|
fn collision_transform_matrix(link : V, collision : V, scale : V) -> V {
  let scale_matrix : V = if truthy(scale) {
    call(
      make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
      "makeScale",
      [prop(scale, "x"), prop(scale, "y"), prop(scale, "z")],
    )
  } else {
    call(
      make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
      "identity",
      [],
    )
  }
  return call(
    call(pose_matrix(link), "multiply", [
      origin_matrix(prop(collision, "origin")),
    ]),
    "multiply",
    [scale_matrix],
  )
}

///|
fn build_visuals(viewport : V) -> V {
  let instances : V = make(global_value("Map"), [])
  for
    instance in entries(
      fallback(prop(viewport, "visual_instances"), () => sequence([])),
    ) {
    call(instances, "set", [
      invoke(global_value("Number"), [prop(instance, "index")]),
      instance,
    ])
    |> ignore
  }
  return call(
    call(fallback(prop(viewport, "visuals"), () => sequence([])), "map", [
      v((visual : V) => {
        obj([
          ("visual", visual),
          (
            "instance",
            call(instances, "get", [
              invoke(global_value("Number"), [prop(visual, "index")]),
            ]),
          ),
          (
            "url",
            if truthy(v(same(prop(visual, "geometry_kind"), v("mesh")))) {
              invoke(
                prop(prop(api_bindings, "dependency_2"), "meshAssetPath"),
                [viewport, visual],
              )
            } else {
              v("")
            },
          ),
        ])
      }),
    ]),
    "filter",
    [
      v((arg_0 : V) => {
        let group_3454 : V = arg_0
        let visual : V = prop(group_3454, "visual")
        let instance : V = prop(group_3454, "instance")
        let url : V = prop(group_3454, "url")
        return then_value(instance, () => {
          if truthy(v(same(prop(visual, "geometry_kind"), v("mesh")))) {
            then_value(v(same(prop(visual, "asset_status"), v("resolved"))), () =>
              url)
          } else {
            v(same(prop(visual, "asset_status"), v("primitive")))
          }
        })
      }),
    ],
  )
}

///|
fn build_collisions(viewport : V) -> V {
  let links : V = make(global_value("Map"), [
    call(fallback(prop(viewport, "links"), () => sequence([])), "map", [
      v((link : V) => {
        sequence([
          invoke(global_value("String"), [
            fallback(prop(link, "name"), () => v("")),
          ]),
          link,
        ])
      }),
    ]),
  ])
  return call(
    call(fallback(prop(viewport, "collisions"), () => sequence([])), "map", [
      v((collision : V) => {
        obj([
          ("collision", collision),
          (
            "link",
            call(links, "get", [
              invoke(global_value("String"), [
                fallback(prop(collision, "link_name"), () => v("")),
              ]),
            ]),
          ),
          (
            "url",
            if truthy(v(same(prop(collision, "geometry_kind"), v("mesh")))) {
              invoke(
                prop(prop(api_bindings, "dependency_2"), "meshAssetPath"),
                [viewport, collision],
              )
            } else {
              v("")
            },
          ),
        ])
      }),
    ]),
    "filter",
    [
      v((arg_0 : V) => {
        let group_4018 : V = arg_0
        let collision : V = prop(group_4018, "collision")
        let link : V = prop(group_4018, "link")
        let url : V = prop(group_4018, "url")
        if truthy(v(!truthy(link))) {
          return v(false)
        }
        if truthy(v(same(prop(collision, "geometry_kind"), v("mesh")))) {
          return then_value(
            v(same(prop(collision, "asset_status"), v("resolved"))),
            () => url,
          )
        }
        return v(same(prop(collision, "asset_status"), v("primitive")))
      }),
    ],
  )
}

///|
fn visual_editor_node_id(visual : V) -> V {
  return v(
    "visual:" +
    string(
      invoke(global_value("String"), [
        fallback(prop(visual, "link_name"), () => v("")),
      ]),
    ) +
    ":" +
    string(
      invoke(global_value("Number"), [
        fallback(prop(visual, "index"), () => v(0)),
      ]),
    ),
  )
}

///|
fn collision_editor_node_id(collision : V) -> V {
  return v(
    "collision:" +
    string(
      invoke(global_value("String"), [
        fallback(prop(collision, "link_name"), () => v("")),
      ]),
    ) +
    ":" +
    string(
      invoke(global_value("Number"), [
        fallback(prop(collision, "index"), () => v(0)),
      ]),
    ),
  )
}

///|
fn tag_visual_object(object_value : V, visual : V) -> V {
  put(
    prop(object_value, "userData"),
    "moonroboEditorNodeId",
    visual_editor_node_id(visual),
  )
  |> ignore
  put(
    prop(object_value, "userData"),
    "parentLinkName",
    invoke(global_value("String"), [
      fallback(prop(visual, "link_name"), () => v("")),
    ]),
  )
  |> ignore
  put(prop(object_value, "userData"), "geometryRole", v("visual")) |> ignore
  put(prop(object_value, "userData"), "isVisualMesh", v(true)) |> ignore
  put(
    prop(object_value, "userData"),
    "visualObjectIndex",
    invoke(global_value("Number"), [fallback(prop(visual, "index"), () => v(0))]),
  )
  |> ignore
  undef()
}

///|
fn tag_collision_object(object_value : V, collision : V) -> V {
  put(
    prop(object_value, "userData"),
    "moonroboEditorNodeId",
    collision_editor_node_id(collision),
  )
  |> ignore
  put(
    prop(object_value, "userData"),
    "parentLinkName",
    invoke(global_value("String"), [
      fallback(prop(collision, "link_name"), () => v("")),
    ]),
  )
  |> ignore
  put(prop(object_value, "userData"), "geometryRole", v("collision")) |> ignore
  put(prop(object_value, "userData"), "isCollisionMesh", v(true)) |> ignore
  put(
    prop(object_value, "userData"),
    "collisionObjectIndex",
    invoke(global_value("Number"), [
      fallback(prop(collision, "index"), () => v(0)),
    ]),
  )
  |> ignore
  undef()
}

///|
fn object_geometry_role(object_value : V) -> V {
  let mut current : V = object_value
  while truthy(current) {
    let role : V = opt(prop(current, "userData"), "geometryRole")
    if truthy(
        fallback(v(same(role, v("visual"))), () => v(same(role, v("collision")))),
      ) {
      return role
    }
    ({
      current = prop(current, "parent")
      current
    })
    |> ignore
  }
  return v("")
}

///|
fn is_visible_in_hierarchy(object_value : V) -> V {
  let mut current : V = object_value
  while truthy(current) {
    if truthy(v(same(prop(current, "visible"), v(false)))) {
      return v(false)
    }
    ({
      current = prop(current, "parent")
      current
    })
    |> ignore
  }
  return v(true)
}

///|
fn editor_node_id_for_object(object_value : V) -> V {
  let mut current : V = object_value
  while truthy(current) {
    let node_id : V = opt(prop(current, "userData"), "moonroboEditorNodeId")
    if truthy(
        then_value(v(same(v(type_name(node_id)), v("string"))), () => {
          call(node_id, "trim", [])
        }),
      ) {
      return node_id
    }
    ({
      current = prop(current, "parent")
      current
    })
    |> ignore
  }
  return v("")
}

///|
fn is_pickable_hit(hit : V) -> V {
  let role : V = object_geometry_role(prop(hit, "object"))
  return invoke(global_value("Boolean"), [
    then_value(role, () => is_visible_in_hierarchy(prop(hit, "object"))),
  ])
}

///|
fn pick_editor_node_id(hits : V) -> V {
  let mut first_node_id : V = v("")
  for hit in entries(hits) {
    let node_id : V = editor_node_id_for_object(prop(hit, "object"))
    if truthy(v(!truthy(node_id))) {
      continue
    }
    if truthy(v(!truthy(first_node_id))) {
      ({
        first_node_id = node_id
        first_node_id
      })
      |> ignore
    }
    if truthy(call(node_id, "startsWith", [v("collision:")])) {
      return node_id
    }
  }
  return first_node_id
}

///|
fn read_layer_settings() -> V {
  let attempted = wrap_exception(() => {
    let raw_value : V = call(global_value("JSON"), "parse", [
      fallback(
        call(prop(global_value("window"), "localStorage"), "getItem", [
          k_layer_storage_key.val,
        ]),
        () => v("null"),
      ),
    ])
    return obj([
      ("visuals", v(!same(opt(raw_value, "visuals"), v(false)))),
      ("collisions", v(same(opt(raw_value, "collisions"), v(true)))),
    ])
  })
  match attempted {
    Ok(value) => return value
    Err(thrown) => {
      let _error = thrown
      return obj([("visuals", v(true)), ("collisions", v(false))])
    }
  }
}

///|
fn write_layer_settings(settings : V) -> V {
  let attempted = wrap_exception(() => {
    call(prop(global_value("window"), "localStorage"), "setItem", [
      k_layer_storage_key.val,
      call(global_value("JSON"), "stringify", [settings]),
    ])
    |> ignore
    fallthrough
  })
  match attempted {
    Ok(value) => if !same(value, fallthrough) { return value }
    Err(thrown) => {
      let _error = thrown
    }
  }
  undef()
}

///|
fn set_object_layer_visibility(object_value : V, settings : V) -> V {
  let role : V = object_geometry_role(object_value)
  if truthy(v(same(role, v("visual")))) {
    put(object_value, "visible", prop(settings, "visuals")) |> ignore
  }
  if truthy(v(same(role, v("collision")))) {
    put(object_value, "visible", prop(settings, "collisions")) |> ignore
  }
  undef()
}

///|
fn apply_layer_visibility(mount : V, robot_group : V, settings : V) -> V {
  let mut visible_visuals : V = v(0)
  let mut visible_collisions : V = v(0)
  for child in entries(prop(robot_group, "children")) {
    set_object_layer_visibility(child, settings) |> ignore
    let role : V = object_geometry_role(child)
    if truthy(
        then_value(v(same(role, v("visual"))), () => prop(child, "visible")),
      ) {
      ({
        visible_visuals = combine(visible_visuals, v(1))
        visible_visuals
      })
      |> ignore
    }
    if truthy(
        then_value(v(same(role, v("collision"))), () => prop(child, "visible")),
      ) {
      ({
        visible_collisions = combine(visible_collisions, v(1))
        visible_collisions
      })
      |> ignore
    }
  }
  put(state.val, "showVisuals", prop(settings, "visuals")) |> ignore
  put(state.val, "showCollisions", prop(settings, "collisions")) |> ignore
  put(
    prop(mount, "dataset"),
    "meshViewerShowVisuals",
    invoke(global_value("String"), [prop(settings, "visuals")]),
  )
  |> ignore
  put(
    prop(mount, "dataset"),
    "meshViewerShowCollisions",
    invoke(global_value("String"), [prop(settings, "collisions")]),
  )
  |> ignore
  put(
    prop(mount, "dataset"),
    "meshViewerVisibleVisuals",
    invoke(global_value("String"), [visible_visuals]),
  )
  |> ignore
  put(
    prop(mount, "dataset"),
    "meshViewerVisibleCollisions",
    invoke(global_value("String"), [visible_collisions]),
  )
  |> ignore
  undef()
}

///|
fn layer_button(label : V, title : V, on_click : V) -> V {
  let button : V = call(global_value("document"), "createElement", [v("button")])
  put(button, "type", v("button")) |> ignore
  put(button, "textContent", label) |> ignore
  put(button, "title", title) |> ignore
  call(button, "addEventListener", [v("click"), on_click]) |> ignore
  return button
}

///|
fn make_layer_toolbar(mount : V, robot_group : V, on_change : V) -> V {
  let mut settings : V = read_layer_settings()
  let toolbar : V = call(global_value("document"), "createElement", [v("div")])
  put(toolbar, "className", v("mesh-viewer-layer-tools")) |> ignore
  let mut visual_button : V = undef()
  let mut collision_button : V = undef()
  fn update_buttons() -> V {
    call(prop(visual_button, "classList"), "toggle", [
      v("active"),
      prop(settings, "visuals"),
    ])
    |> ignore
    call(prop(collision_button, "classList"), "toggle", [
      v("active"),
      prop(settings, "collisions"),
    ])
    |> ignore
    call(visual_button, "setAttribute", [
      v("aria-pressed"),
      invoke(global_value("String"), [prop(settings, "visuals")]),
    ])
    |> ignore
    call(collision_button, "setAttribute", [
      v("aria-pressed"),
      invoke(global_value("String"), [prop(settings, "collisions")]),
    ])
    |> ignore
    undef()
  }
  fn set_layer(next_settings : V) -> V {
    ({
      settings = obj([
        ("visuals", v(!same(prop(next_settings, "visuals"), v(false)))),
        ("collisions", v(!same(prop(next_settings, "collisions"), v(false)))),
      ])
      settings
    })
    |> ignore
    write_layer_settings(settings) |> ignore
    apply_layer_visibility(mount, robot_group, settings) |> ignore
    update_buttons() |> ignore
    optional_invoke(on_change, []) |> ignore
    undef()
  }
  visual_button = layer_button(
    v("Visuals"),
    v("Show or hide visual geometry"),
    v(() => {
      set_layer(
        merge([
          obj([]),
          settings,
          obj([("visuals", v(!truthy(prop(settings, "visuals"))))]),
        ]),
      )
      |> ignore
      undef()
    }),
  )
  collision_button = layer_button(
    v("Collisions"),
    v("Show or hide collision overlays"),
    v(() => {
      set_layer(
        merge([
          obj([]),
          settings,
          obj([("collisions", v(!truthy(prop(settings, "collisions"))))]),
        ]),
      )
      |> ignore
      undef()
    }),
  )
  call(toolbar, "append", [visual_button, collision_button]) |> ignore
  call(mount, "appendChild", [toolbar]) |> ignore
  update_buttons() |> ignore
  apply_layer_visibility(mount, robot_group, settings) |> ignore
  return obj([
    ("settings", v(() => { return settings })),
    (
      "applyObject",
      v((object_value : V) => {
        set_object_layer_visibility(object_value, settings) |> ignore
        undef()
      }),
    ),
    (
      "refresh",
      v(() => {
        apply_layer_visibility(mount, robot_group, settings) |> ignore
        update_buttons() |> ignore
        undef()
      }),
    ),
    (
      "dispose",
      v(() => {
        call(toolbar, "remove", []) |> ignore
        undef()
      }),
    ),
  ])
}

///|
fn material_list(material : V) -> V {
  return if truthy(call(global_value("Array"), "isArray", [material])) {
    material
  } else {
    sequence([material])
  }
}

///|
fn set_material_selected(material : V, selected : V) -> V {
  if truthy(v(!truthy(material))) {
    return undef()
  }
  let role : V = fallback(opt(prop(material, "userData"), "geometryRole"), () => {
    v("")
  })
  let data : V = fallback(prop(material, "userData"), () => {
    put(material, "userData", obj([]))
  })
  if truthy(v(!truthy(prop(data, "moonroboBaseMaterial")))) {
    put(
      data,
      "moonroboBaseMaterial",
      obj([
        (
          "color",
          if truthy(opt(prop(material, "color"), "isColor")) {
            call(prop(material, "color"), "getHex", [])
          } else {
            absent
          },
        ),
        (
          "emissive",
          if truthy(opt(prop(material, "emissive"), "isColor")) {
            call(prop(material, "emissive"), "getHex", [])
          } else {
            absent
          },
        ),
        (
          "emissiveIntensity",
          invoke(global_value("Number"), [
            fallback(prop(material, "emissiveIntensity"), () => v(0)),
          ]),
        ),
        (
          "opacity",
          invoke(global_value("Number"), [
            coalesce(prop(material, "opacity"), () => v(1)),
          ]),
        ),
        (
          "transparent",
          invoke(global_value("Boolean"), [prop(material, "transparent")]),
        ),
        ("depthWrite", v(!same(prop(material, "depthWrite"), v(false)))),
      ]),
    )
    |> ignore
  }
  let base : V = prop(data, "moonroboBaseMaterial")
  if truthy(selected) {
    if truthy(opt(prop(material, "color"), "isColor")) {
      call(prop(material, "color"), "set", [
        if truthy(v(same(role, v("collision")))) {
          v(16436245)
        } else {
          v(16234571)
        },
      ])
      |> ignore
    }
    if truthy(opt(prop(material, "emissive"), "isColor")) {
      call(prop(material, "emissive"), "set", [
        if truthy(v(same(role, v("collision")))) {
          v(561586)
        } else {
          v(2450411)
        },
      ])
      |> ignore
      put(
        material,
        "emissiveIntensity",
        if truthy(v(same(role, v("collision")))) {
          v(0.22)
        } else {
          v(0.46)
        },
      )
      |> ignore
    }
    put(material, "transparent", v(true)) |> ignore
    put(
      material,
      "opacity",
      call(global_value("Math"), "max", [
        if truthy(v(same(role, v("collision")))) {
          v(0.72)
        } else {
          v(0.92)
        },
        fallback(prop(base, "opacity"), () => v(1)),
      ]),
    )
    |> ignore
    put(
      material,
      "depthWrite",
      if truthy(v(same(role, v("collision")))) {
        prop(base, "depthWrite")
      } else {
        v(true)
      },
    )
    |> ignore
  } else {
    if truthy(
        then_value(v(!same(prop(base, "color"), absent)), () => {
          opt(prop(material, "color"), "isColor")
        }),
      ) {
      call(prop(material, "color"), "setHex", [prop(base, "color")]) |> ignore
    }
    if truthy(
        then_value(v(!same(prop(base, "emissive"), absent)), () => {
          opt(prop(material, "emissive"), "isColor")
        }),
      ) {
      call(prop(material, "emissive"), "setHex", [prop(base, "emissive")])
      |> ignore
    }
    if truthy(
        call(global_value("Reflect"), "has", [material, v("emissiveIntensity")]),
      ) {
      put(material, "emissiveIntensity", prop(base, "emissiveIntensity"))
      |> ignore
    }
    put(material, "opacity", prop(base, "opacity")) |> ignore
    put(material, "transparent", prop(base, "transparent")) |> ignore
    put(material, "depthWrite", prop(base, "depthWrite")) |> ignore
  }
  put(material, "needsUpdate", v(true)) |> ignore
  undef()
}

///|
fn set_object_selected(object_value : V, selected : V) -> V {
  put(prop(object_value, "userData"), "moonroboSelected", selected) |> ignore
  call(object_value, "traverse", [
    v((child : V) => {
      if truthy(v(!truthy(prop(child, "isMesh")))) {
        return undef()
      }
      for material in entries(material_list(prop(child, "material"))) {
        set_material_selected(material, selected) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  undef()
}

///|
fn selected_box_for_object(object_value : V) -> V {
  if truthy(v(!truthy(is_visible_in_hierarchy(object_value)))) {
    return absent
  }
  call(object_value, "updateMatrixWorld", [v(true)]) |> ignore
  let box : V = call(
    make(prop(prop(api_bindings, "dependency_0"), "Box3"), []),
    "setFromObject",
    [object_value],
  )
  return if truthy(call(box, "isEmpty", [])) { absent } else { box }
}

///|
fn apply_editor_selection(mount : V, robot_group : V, node_id : V) -> V {
  let selected_node_id : V = call(
    invoke(global_value("String"), [fallback(node_id, () => v(""))]),
    "trim",
    [],
  )
  let selected_box : V = make(
    prop(prop(api_bindings, "dependency_0"), "Box3"),
    [],
  )
  let mut selected_count : V = v(0)
  let mut selected_object : V = absent
  for child in entries(prop(robot_group, "children")) {
    let selected : V = v(
      same(editor_node_id_for_object(child), selected_node_id),
    )
    set_object_selected(child, selected) |> ignore
    if truthy(selected) {
      let box : V = selected_box_for_object(child)
      if truthy(box) {
        call(selected_box, "union", [box]) |> ignore
      }
      if truthy(is_visible_in_hierarchy(child)) {
        ({
          selected_count = combine(selected_count, v(1))
          selected_count
        })
        |> ignore
        ({
          selected_object = child
          selected_object
        })
        |> ignore
      }
    }
  }
  put(state.val, "selectedNodeId", selected_node_id) |> ignore
  put(prop(mount, "dataset"), "meshViewerSelectedNodeId", selected_node_id)
  |> ignore
  put(
    prop(mount, "dataset"),
    "meshViewerSelectedMeshes",
    invoke(global_value("String"), [selected_count]),
  )
  |> ignore
  return obj([
    (
      "box",
      if truthy(call(selected_box, "isEmpty", [])) {
        absent
      } else {
        selected_box
      },
    ),
    ("object", selected_object),
    ("selectedCount", selected_count),
  ])
}

///|
fn focus_camera_on_box(camera : V, controls : V, box : V) -> V {
  if truthy(fallback(v(!truthy(box)), () => call(box, "isEmpty", []))) {
    return undef()
  }
  let center : V = call(box, "getCenter", [
    make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
  ])
  let size : V = call(box, "getSize", [
    make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
  ])
  let current_offset : V = call(
    call(prop(camera, "position"), "clone", []),
    "sub",
    [prop(controls, "target")],
  )
  let radius : V = call(global_value("Math"), "max", [
    prop(size, "x"),
    prop(size, "y"),
    prop(size, "z"),
    v(0.08),
  ])
  if truthy(v(number(call(current_offset, "length", [])) < 0.1)) {
    call(current_offset, "set", [v(1.4), v(-2.4), v(1.2)]) |> ignore
  }
  call(current_offset, "setLength", [
    call(global_value("Math"), "max", [
      call(current_offset, "length", []),
      v(number(radius) * 3.8),
    ]),
  ])
  |> ignore
  call(prop(controls, "target"), "copy", [center]) |> ignore
  call(call(prop(camera, "position"), "copy", [center]), "add", [current_offset])
  |> ignore
  call(camera, "updateProjectionMatrix", []) |> ignore
  call(controls, "update", []) |> ignore
  undef()
}

///|
fn material_for(_index : V) -> V {
  let material : V = make(
    prop(prop(api_bindings, "dependency_0"), "MeshStandardMaterial"),
    [
      obj([
        ("color", v(11910840)),
        ("roughness", v(0.62)),
        ("metalness", v(0.08)),
        ("side", prop(prop(api_bindings, "dependency_0"), "DoubleSide")),
      ]),
    ],
  )
  put(prop(material, "userData"), "geometryRole", v("visual")) |> ignore
  return material
}

///|
fn collision_material_for(index : V) -> V {
  let colors : V = sequence([v(959977), v(1357990), v(2278750), v(15381256)])
  let material : V = make(
    prop(prop(api_bindings, "dependency_0"), "MeshBasicMaterial"),
    [
      obj([
        (
          "color",
          lookup(colors, v(number(index).mod(scalar(colors, "length")))),
        ),
        ("wireframe", v(true)),
        ("transparent", v(true)),
        ("opacity", v(0.38)),
        ("depthTest", v(false)),
        ("depthWrite", v(false)),
        ("side", prop(prop(api_bindings, "dependency_0"), "DoubleSide")),
      ]),
    ],
  )
  put(prop(material, "userData"), "geometryRole", v("collision")) |> ignore
  return material
}

///|
fn make_renderer(mount : V) -> V {
  let renderer : V = make(
    prop(prop(api_bindings, "dependency_0"), "WebGLRenderer"),
    [obj([("antialias", v(true)), ("preserveDrawingBuffer", v(true))])],
  )
  call(renderer, "setClearColor", [v(527117), v(1)]) |> ignore
  put(
    renderer,
    "outputColorSpace",
    prop(prop(api_bindings, "dependency_0"), "SRGBColorSpace"),
  )
  |> ignore
  put(
    renderer,
    "toneMapping",
    prop(prop(api_bindings, "dependency_0"), "NeutralToneMapping"),
  )
  |> ignore
  call(mount, "appendChild", [prop(renderer, "domElement")]) |> ignore
  return renderer
}

///|
fn resize(mount : V, renderer : V, camera : V) -> V {
  let width : V = call(global_value("Math"), "max", [
    v(1),
    prop(mount, "clientWidth"),
  ])
  let height : V = call(global_value("Math"), "max", [
    v(1),
    prop(mount, "clientHeight"),
  ])
  call(renderer, "setPixelRatio", [
    call(global_value("Math"), "min", [
      fallback(prop(global_value("window"), "devicePixelRatio"), () => v(1)),
      v(2),
    ]),
  ])
  |> ignore
  call(renderer, "setSize", [width, height, v(false)]) |> ignore
  put(camera, "aspect", v(number(width) / number(height))) |> ignore
  call(camera, "updateProjectionMatrix", []) |> ignore
  undef()
}

///|
fn add_scene_basics(scene : V) -> V {
  call(scene, "add", [
    make(prop(prop(api_bindings, "dependency_0"), "HemisphereLight"), [
      v(16777215),
      v(11977405),
      v(1.7),
    ]),
  ])
  |> ignore
  let key : V = make(
    prop(prop(api_bindings, "dependency_0"), "DirectionalLight"),
    [v(16777215), v(2.2)],
  )
  call(prop(key, "position"), "set", [v(4), v(-5.0), v(6)]) |> ignore
  call(scene, "add", [key]) |> ignore
  let fill : V = make(
    prop(prop(api_bindings, "dependency_0"), "DirectionalLight"),
    [v(14479093), v(0.8)],
  )
  call(prop(fill, "position"), "set", [v(-4.0), v(3), v(3)]) |> ignore
  call(scene, "add", [fill]) |> ignore
  let grid : V = make(prop(prop(api_bindings, "dependency_0"), "GridHelper"), [
    v(6),
    v(36),
    v(3359036),
    v(1713185),
  ])
  put(grid, "name", v("display-grid")) |> ignore
  put(prop(grid, "material"), "transparent", v(true)) |> ignore
  put(prop(grid, "material"), "opacity", v(0.55)) |> ignore
  call(scene, "add", [grid]) |> ignore
  let axes : V = make(prop(prop(api_bindings, "dependency_0"), "AxesHelper"), [
    v(0.35),
  ])
  call(prop(axes, "position"), "set", [v(-0.45), v(0.01), v(0.45)]) |> ignore
  call(scene, "add", [axes]) |> ignore
  undef()
}

///|
fn fit_camera_to_box(camera : V, controls : V, box : V, target : V) -> V {
  if truthy(call(box, "isEmpty", [])) {
    put(state.val, "bounds", absent) |> ignore
    call(prop(camera, "position"), "set", [v(1.4), v(-2.4), v(1.2)]) |> ignore
    call(prop(controls, "target"), "set", [v(0), v(0), v(0.2)]) |> ignore
    call(controls, "update", []) |> ignore
    return v(false)
  }
  let size : V = call(box, "getSize", [
    make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
  ])
  let center : V = call(box, "getCenter", [
    make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
  ])
  put(
    state.val,
    "bounds",
    obj([
      ("min", call(prop(box, "min"), "toArray", [])),
      ("max", call(prop(box, "max"), "toArray", [])),
      ("size", call(size, "toArray", [])),
      ("center", call(center, "toArray", [])),
    ]),
  )
  |> ignore
  if truthy(target) {
    put(prop(target, "userData"), "bounds", prop(state.val, "bounds")) |> ignore
  }
  let radius : V = call(global_value("Math"), "max", [
    prop(size, "x"),
    prop(size, "y"),
    prop(size, "z"),
    v(0.2),
  ])
  put(
    camera,
    "near",
    call(global_value("Math"), "max", [v(number(radius) / 500.0), v(0.001)]),
  )
  |> ignore
  put(
    camera,
    "far",
    call(global_value("Math"), "max", [v(number(radius) * 80.0), v(50)]),
  )
  |> ignore
  call(prop(camera, "position"), "set", [
    combine(prop(center, "x"), v(number(radius) * 0.7)),
    combine(prop(center, "y"), v(number(radius) * 0.55)),
    combine(prop(center, "z"), v(number(radius) * 1.45)),
  ])
  |> ignore
  call(prop(controls, "target"), "copy", [center]) |> ignore
  call(camera, "updateProjectionMatrix", []) |> ignore
  call(controls, "update", []) |> ignore
  let camera_state : V = obj([
    ("position", call(prop(camera, "position"), "toArray", [])),
    ("target", call(prop(controls, "target"), "toArray", [])),
    ("near", prop(camera, "near")),
    ("far", prop(camera, "far")),
  ])
  if truthy(target) {
    put(prop(target, "userData"), "camera", camera_state) |> ignore
  }
  return v(true)
}

///|
fn fit_camera(camera : V, controls : V, object_value : V) -> V {
  call(object_value, "updateMatrixWorld", [v(true)]) |> ignore
  let box : V = call(
    make(prop(prop(api_bindings, "dependency_0"), "Box3"), []),
    "setFromObject",
    [object_value],
  )
  return fit_camera_to_box(camera, controls, box, object_value)
}

///|
fn camera_cache_key(viewport : V) -> V {
  return call(
    sequence([
      v("moonrobo.meshViewer.bounds"),
      invoke(global_value("String"), [
        fallback(prop(viewport, "source_path"), () => v("")),
      ]),
      invoke(global_value("String"), [
        fallback(prop(viewport, "root_link"), () => v("")),
      ]),
      invoke(global_value("String"), [
        prop(fallback(prop(viewport, "visuals"), () => sequence([])), "length"),
      ]),
    ]),
    "join",
    [v(":")],
  )
}

///|
fn box_from_bounds(bounds : V) -> V {
  if truthy(
      fallback(v(!truthy(opt(bounds, "min"))), () => {
        v(!truthy(opt(bounds, "max")))
      }),
    ) {
    return absent
  }
  let box : V = make(prop(prop(api_bindings, "dependency_0"), "Box3"), [
    call(
      make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
      "fromArray",
      [prop(bounds, "min")],
    ),
    call(
      make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
      "fromArray",
      [prop(bounds, "max")],
    ),
  ])
  return if truthy(call(box, "isEmpty", [])) { absent } else { box }
}

///|
fn read_cached_bounds(viewport : V) -> V {
  let attempted = wrap_exception(() => {
    return box_from_bounds(
      call(global_value("JSON"), "parse", [
        fallback(
          call(prop(global_value("window"), "localStorage"), "getItem", [
            camera_cache_key(viewport),
          ]),
          () => v("null"),
        ),
      ]),
    )
  })
  match attempted {
    Ok(value) => return value
    Err(thrown) => {
      let _error = thrown
      return absent
    }
  }
}

///|
fn write_cached_bounds(viewport : V, bounds : V) -> V {
  if truthy(v(!truthy(bounds))) {
    return undef()
  }
  let attempted = wrap_exception(() => {
    call(prop(global_value("window"), "localStorage"), "setItem", [
      camera_cache_key(viewport),
      call(global_value("JSON"), "stringify", [bounds]),
    ])
    |> ignore
    fallthrough
  })
  match attempted {
    Ok(value) => if !same(value, fallthrough) { return value }
    Err(thrown) => {
      let _error = thrown
    }
  }
  undef()
}

///|
fn estimate_viewport_box(viewport : V) -> V {
  let box : V = make(prop(prop(api_bindings, "dependency_0"), "Box3"), [])
  let add_instance : V = v((instance : V, scale : V) => {
    if truthy(v(!truthy(instance))) {
      return undef()
    }
    let matrix : V = visual_transform_matrix(
      instance,
      fallback(scale, () => {
        make(prop(prop(api_bindings, "dependency_0"), "Vector3"), [
          v(1),
          v(1),
          v(1),
        ])
      }),
    )
    call(box, "expandByPoint", [
      call(
        make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
        "setFromMatrixPosition",
        [matrix],
      ),
    ])
    |> ignore
    undef()
  })
  for element_17553 in entries(build_visuals(viewport)) {
    let group_17553 : V = element_17553
    let visual : V = prop(group_17553, "visual")
    let instance : V = prop(group_17553, "instance")
    invoke(add_instance, [instance, parse_scale(prop(visual, "mesh_scale"))])
    |> ignore
  }
  for link in entries(fallback(prop(viewport, "links"), () => sequence([]))) {
    invoke(add_instance, [link]) |> ignore
  }
  if truthy(call(box, "isEmpty", [])) {
    return absent
  }
  call(box, "expandByScalar", [v(0.32)]) |> ignore
  return box
}

///|
fn fit_initial_camera(
  mount : V,
  camera : V,
  controls : V,
  viewport : V,
  robot_group : V,
) -> V {
  let cached : V = read_cached_bounds(viewport)
  let box : V = fallback(cached, () => estimate_viewport_box(viewport))
  let fitted : V = if truthy(box) {
    fit_camera_to_box(camera, controls, box, robot_group)
  } else {
    fit_camera(camera, controls, robot_group)
  }
  put(
    prop(mount, "dataset"),
    "meshViewerCameraReady",
    invoke(global_value("String"), [fitted]),
  )
  |> ignore
  put(
    prop(mount, "dataset"),
    "meshViewerCameraSource",
    if truthy(cached) {
      v("cache")
    } else {
      v("estimate")
    },
  )
  |> ignore
  put(
    prop(mount, "dataset"),
    "meshViewerBounds",
    call(global_value("JSON"), "stringify", [
      fallback(prop(prop(robot_group, "userData"), "bounds"), () => absent),
    ]),
  )
  |> ignore
  put(
    prop(mount, "dataset"),
    "meshViewerCamera",
    call(global_value("JSON"), "stringify", [
      fallback(prop(prop(robot_group, "userData"), "camera"), () => absent),
    ]),
  )
  |> ignore
  return fitted
}

///|
fn dispose(viewer : V) -> V {
  if truthy(fallback(v(!truthy(viewer)), () => prop(viewer, "disposed"))) {
    return undef()
  }
  put(viewer, "disposed", v(true)) |> ignore
  call(global_value("window"), "removeEventListener", [
    v("moonrobo:theme-change"),
    prop(viewer, "themeChanged"),
  ])
  |> ignore
  if truthy(
      then_value(prop(viewer, "canvas"), () => prop(viewer, "clickHandler")),
    ) {
    call(prop(viewer, "canvas"), "removeEventListener", [
      v("click"),
      prop(viewer, "clickHandler"),
    ])
    |> ignore
  }
  if truthy(prop(viewer, "selectionChangedHandler")) {
    call(global_value("window"), "removeEventListener", [
      k_editor_selection_changed_event.val,
      prop(viewer, "selectionChangedHandler"),
    ])
    |> ignore
  }
  optional_method(prop(viewer, "transformEditor"), "dispose", []) |> ignore
  optional_method(prop(viewer, "layerControls"), "dispose", []) |> ignore
  call(prop(viewer, "resizeObserver"), "disconnect", []) |> ignore
  call(prop(viewer, "controls"), "dispose", []) |> ignore
  call(prop(viewer, "renderer"), "dispose", []) |> ignore
  undef()
}

///|
fn load_meshes(
  mount : V,
  robot_group : V,
  viewport : V,
  run_id : V,
  layer_controls : V,
) -> V {
  promise(() => {
    let visuals : V = @host.checked(() => build_visuals(viewport))
    let collisions : V = @host.checked(() => build_collisions(viewport))
    let items : V = @host.checked(() => {
      sequence(
        spread([
          v(call(global_value("Array"), "from", [visuals])),
          v(call(global_value("Array"), "from", [collisions])),
        ]).cast(),
      )
    })
    @host.checked(() => put(state.val, "loadedMeshes", v(0))) |> ignore
    @host.checked(() => put(state.val, "failedMeshes", v(0))) |> ignore
    @host.checked(() => put(state.val, "collisionObjects", v(0))) |> ignore
    @host.checked(() => put(state.val, "removedTriangles", v(0))) |> ignore
    @host.checked(() => put(state.val, "totalMeshes", prop(items, "length")))
    |> ignore
    @host.checked(() => put(state.val, "error", v(""))) |> ignore
    @host.checked(() => {
      put(prop(mount, "dataset"), "meshViewerRevealed", v("0"))
    })
    |> ignore
    @host.checked(() => {
      put(prop(mount, "dataset"), "meshViewerCollisionObjects", v("0"))
    })
    |> ignore
    for element_19485 in entries(items) {
      let group_19485 : V = element_19485
      let visual : V = prop(group_19485, "visual")
      let instance : V = prop(group_19485, "instance")
      let collision : V = prop(group_19485, "collision")
      let link : V = prop(group_19485, "link")
      let url : V = prop(group_19485, "url")
      if truthy(v(!same(run_id, active_run_id.val))) {
        return undef()
      }
      let item : V = fallback(visual, () => collision)
      @host.checked(() => {
        set_status(
          mount,
          v(
            "Loading geometry " +
            string(prop(state.val, "loadedMeshes")) +
            "/" +
            string(prop(items, "length")),
          ),
        )
      })
      |> ignore
      let attempted = wrap_async(() => {
        let group_19716 : V = if truthy(url) {
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_2"), "loadMeshGeometry"),
              [url],
            )
          })
        } else {
          obj([
            (
              "geometry",
              invoke(
                prop(prop(api_bindings, "dependency_2"), "primitiveGeometry"),
                [item],
              ),
            ),
            ("removedTriangles", v(0)),
          ])
        }
        let geometry : V = prop(group_19716, "geometry")
        let removed_triangles : V = prop(group_19716, "removedTriangles")
        if truthy(v(!same(run_id, active_run_id.val))) {
          @host.checked(() => call(geometry, "dispose", [])) |> ignore
          return undef()
        }
        @host.checked(() => {
          put(
            state.val,
            "removedTriangles",
            combine(prop(state.val, "removedTriangles"), removed_triangles),
          )
        })
        |> ignore
        let material : V = @host.checked(() => {
          invoke(
            if truthy(visual) {
              v(material_for)
            } else {
              v(collision_material_for)
            },
            [invoke(global_value("Number"), [prop(item, "index")])],
          )
        })
        let mesh : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_0"), "Mesh"), [
            geometry, material,
          ])
        })
        let group : V = @host.checked(() => {
          make(prop(prop(api_bindings, "dependency_0"), "Group"), [])
        })
        @host.checked(() => put(group, "matrixAutoUpdate", v(false))) |> ignore
        let tag : V = if truthy(visual) {
          v(tag_visual_object)
        } else {
          v(tag_collision_object)
        }
        @host.checked(() => invoke(tag, [mesh, item])) |> ignore
        @host.checked(() => invoke(tag, [group, item])) |> ignore
        let node_id : V = if truthy(visual) {
          visual_editor_node_id(visual)
        } else {
          collision_editor_node_id(collision)
        }
        @host.checked(() => {
          set_material_selected(
            material,
            v(same(node_id, prop(state.val, "selectedNodeId"))),
          )
        })
        |> ignore
        let scale : V = @host.checked(() => {
          parse_scale(prop(item, "mesh_scale"))
        })
        if truthy(visual) {
          @host.checked(() => {
            put(mesh, "castShadow", put(mesh, "receiveShadow", v(true)))
          })
          |> ignore
          @host.checked(() => {
            call(prop(group, "matrix"), "copy", [
              visual_transform_matrix(instance, scale),
            ])
          })
          |> ignore
        } else {
          @host.checked(() => put(group, "renderOrder", v(8))) |> ignore
          @host.checked(() => {
            call(prop(group, "matrix"), "copy", [
              collision_transform_matrix(link, collision, scale),
            ])
          })
          |> ignore
          ({
            let prior = prop(state.val, "collisionObjects")
            put(
              state.val,
              "collisionObjects",
              combine(prop(state.val, "collisionObjects"), v(1)),
            )
            |> ignore
            prior
          })
          |> ignore
        }
        @host.checked(() => call(group, "add", [mesh])) |> ignore
        optional_method(layer_controls, "applyObject", [group]) |> ignore
        @host.checked(() => call(robot_group, "add", [group])) |> ignore
        ({
          let prior = prop(state.val, "loadedMeshes")
          put(
            state.val,
            "loadedMeshes",
            combine(prop(state.val, "loadedMeshes"), v(1)),
          )
          |> ignore
          prior
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(mount, "dataset"),
            "meshViewerRevealed",
            invoke(global_value("String"), [prop(state.val, "loadedMeshes")]),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(mount, "dataset"),
            "meshViewerLoaded",
            invoke(global_value("String"), [prop(state.val, "loadedMeshes")]),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(mount, "dataset"),
            "meshViewerCollisionObjects",
            invoke(global_value("String"), [prop(state.val, "collisionObjects")]),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(mount, "dataset"),
            "meshViewerRepaired",
            invoke(global_value("String"), [prop(state.val, "removedTriangles")]),
          )
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          if truthy(v(!same(run_id, active_run_id.val))) {
            return undef()
          }
          ({
            let prior = prop(state.val, "failedMeshes")
            put(
              state.val,
              "failedMeshes",
              combine(prop(state.val, "failedMeshes"), v(1)),
            )
            |> ignore
            prior
          })
          |> ignore
          @host.checked(() => {
            put(
              state.val,
              "error",
              if truthy(
                  call(
                    prop(global_value("Error"), "prototype"),
                    "isPrototypeOf",
                    [error_value],
                  ),
                ) {
                prop(error_value, "message")
              } else {
                invoke(global_value("String"), [error_value])
              },
            )
          })
          |> ignore
        }
      }
    }
    if truthy(v(!truthy(prop(state.val, "loadedMeshes")))) {
      return @host.reject(
        make(global_value("Error"), [
          fallback(prop(state.val, "error"), () => v("No renderable geometry")),
        ]),
      )
    }
    @host.checked(() => {
      set_status(
        mount,
        v(
          "Geometry " +
          string(prop(state.val, "loadedMeshes")) +
          "/" +
          string(prop(state.val, "totalMeshes")) +
          " · collisions " +
          string(prop(state.val, "collisionObjects")),
        ),
      )
    })
    |> ignore
    optional_method(layer_controls, "refresh", []) |> ignore
    @host.checked(() => {
      put(
        prop(mount, "dataset"),
        "loadState",
        if truthy(prop(state.val, "failedMeshes")) {
          v("partial")
        } else {
          v("ready")
        },
      )
    })
    |> ignore
    undef()
  })
}

///|
fn mount_viewer(mount : V) -> V {
  promise(() => {
    if truthy(@host.checked(() => call(viewer_registry.val, "has", [mount]))) {
      return undef()
    }
    @host.checked(() => {
      active_run_id.val = combine(active_run_id.val, v(1))
      active_run_id.val
    })
    |> ignore
    let run_id : V = active_run_id.val
    @host.checked(() => dispose(active_viewer.val)) |> ignore
    @host.checked(() => call(prop(mount, "classList"), "add", [v("is-loading")]))
    |> ignore
    @host.checked(() => set_status(mount, v("Loading snapshot"))) |> ignore
    let renderer : V = @host.checked(() => make_renderer(mount))
    let scene : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_0"), "Scene"), [])
    })
    @host.checked(() => {
      put(
        scene,
        "background",
        make(prop(prop(api_bindings, "dependency_0"), "Color"), [v(527117)]),
      )
    })
    |> ignore
    @host.checked(() => add_scene_basics(scene)) |> ignore
    let camera : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_0"), "PerspectiveCamera"), [
        v(42),
        v(1),
        v(0.001),
        v(100),
      ])
    })
    let controls : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_1"), "OrbitControls"), [
        camera,
        prop(renderer, "domElement"),
      ])
    })
    @host.checked(() => put(controls, "enableDamping", v(true))) |> ignore
    @host.checked(() => put(controls, "dampingFactor", v(0.06))) |> ignore
    @host.checked(() => put(controls, "screenSpacePanning", v(true))) |> ignore
    let robot_group : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_0"), "Group"), [])
    })
    let raycaster : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_0"), "Raycaster"), [])
    })
    let pointer : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_0"), "Vector2"), [])
    })
    @host.checked(() => {
      put(
        prop(mount, "dataset"),
        "meshViewerRevealMode",
        v("camera-first-progressive-stl"),
      )
    })
    |> ignore
    @host.checked(() => {
      put(prop(mount, "dataset"), "meshViewerCameraReady", v("false"))
    })
    |> ignore
    @host.checked(() => call(scene, "add", [robot_group])) |> ignore
    let resize_observer : V = @host.checked(() => {
      make(global_value("ResizeObserver"), [
        v(() => resize(mount, renderer, camera)),
      ])
    })
    @host.checked(() => call(resize_observer, "observe", [mount])) |> ignore
    @host.checked(() => resize(mount, renderer, camera)) |> ignore
    let transform_editor : V = @host.checked(() => {
      invoke(
        prop(prop(api_bindings, "dependency_3"), "createUrdfTransformEditor"),
        [
          obj([
            ("mount", mount),
            ("scene", scene),
            ("camera", camera),
            ("renderer", renderer),
            ("orbitControls", controls),
            ("robotGroup", robot_group),
          ]),
        ],
      )
    })
    let viewer : V = obj([
      ("renderer", renderer),
      ("controls", controls),
      ("resizeObserver", resize_observer),
      ("transformEditor", transform_editor),
      ("layerControls", absent),
      ("disposed", v(false)),
    ])
    @host.checked(() => {
      put(
        viewer,
        "themeChanged",
        v(() => {
          let dark : V = v(
            !same(
              prop(
                prop(
                  prop(global_value("document"), "documentElement"),
                  "dataset",
                ),
                "theme",
              ),
              v("light"),
            ),
          )
          call(prop(scene, "background"), "set", [
            if truthy(dark) {
              v(527117)
            } else {
              v(16251383)
            },
          ])
          |> ignore
          let previous : V = call(scene, "getObjectByName", [v("display-grid")])
          call(scene, "remove", [previous]) |> ignore
          call(prop(previous, "geometry"), "dispose", []) |> ignore
          call(prop(previous, "material"), "dispose", []) |> ignore
          let grid : V = make(
            prop(prop(api_bindings, "dependency_0"), "GridHelper"),
            [
              v(6),
              v(36),
              if truthy(dark) {
                v(3359036)
              } else {
                v(11648950)
              },
              if truthy(dark) {
                v(1713185)
              } else {
                v(14082009)
              },
            ],
          )
          put(grid, "name", v("display-grid")) |> ignore
          put(prop(grid, "material"), "transparent", v(true)) |> ignore
          put(prop(grid, "material"), "opacity", v(0.55)) |> ignore
          call(scene, "add", [grid]) |> ignore
          undef()
        }),
      )
    })
    |> ignore
    @host.checked(() => call(viewer, "themeChanged", [])) |> ignore
    @host.checked(() => {
      call(global_value("window"), "addEventListener", [
        v("moonrobo:theme-change"),
        prop(viewer, "themeChanged"),
      ])
    })
    |> ignore
    @host.checked(() => {
      active_viewer.val = viewer
      active_viewer.val
    })
    |> ignore
    @host.checked(() => call(viewer_registry.val, "set", [mount, viewer]))
    |> ignore
    fn apply_selection(node_id : V, arg_1 : V) -> V {
      let focus : V = default_value(arg_1, () => v(false))
      let selection : V = apply_editor_selection(mount, robot_group, node_id)
      call(transform_editor, "setSelection", [
        node_id,
        prop(selection, "object"),
      ])
      |> ignore
      if truthy(focus) {
        focus_camera_on_box(camera, controls, prop(selection, "box")) |> ignore
      }
      undef()
    }
    let layer_controls : V = @host.checked(() => {
      make_layer_toolbar(
        mount,
        robot_group,
        v(() => {
          apply_selection(prop(state.val, "selectedNodeId"), v(false)) |> ignore
          undef()
        }),
      )
    })
    @host.checked(() => put(viewer, "layerControls", layer_controls)) |> ignore
    fn on_selection_changed(event : V) -> V {
      let node_id : V = opt(opt(event, "detail"), "nodeId")
      apply_selection(
        node_id,
        v(!same(opt(opt(event, "detail"), "focus"), v(false))),
      )
      |> ignore
      undef()
    }
    @host.checked(() => {
      call(global_value("window"), "addEventListener", [
        k_editor_selection_changed_event.val,
        v(on_selection_changed),
      ])
    })
    |> ignore
    @host.checked(() => {
      put(viewer, "selectionChangedHandler", v(on_selection_changed))
    })
    |> ignore
    fn select_from_pointer(event : V) -> V {
      if truthy(call(transform_editor, "isDragging", [])) {
        return undef()
      }
      let rect : V = call(
        prop(renderer, "domElement"),
        "getBoundingClientRect",
        [],
      )
      if truthy(
          fallback(v(number(prop(rect, "width")) <= 0.0), () => {
            v(number(prop(rect, "height")) <= 0.0)
          }),
        ) {
        return undef()
      }
      put(
        pointer,
        "x",
        v(
          (number(prop(event, "clientX")) - number(prop(rect, "left"))) /
          number(prop(rect, "width")) *
          2.0 -
          1.0,
        ),
      )
      |> ignore
      put(
        pointer,
        "y",
        combine(
          v(
            -((number(prop(event, "clientY")) - number(prop(rect, "top"))) /
            number(prop(rect, "height"))) *
            2.0,
          ),
          v(1),
        ),
      )
      |> ignore
      call(raycaster, "setFromCamera", [pointer, camera]) |> ignore
      let hits : V = call(
        call(raycaster, "intersectObjects", [
          prop(robot_group, "children"),
          v(true),
        ]),
        "filter",
        [v(is_pickable_hit)],
      )
      let node_id : V = pick_editor_node_id(hits)
      if truthy(node_id) {
        put(state.val, "selectedNodeId", node_id) |> ignore
        put(prop(mount, "dataset"), "meshViewerSelectedNodeId", node_id)
        |> ignore
        apply_selection(node_id, v(false)) |> ignore
        call(global_value("window"), "dispatchEvent", [
          make(global_value("CustomEvent"), [
            k_editor_select_event.val,
            obj([("detail", obj([("nodeId", node_id)]))]),
          ]),
        ])
        |> ignore
      }
      undef()
    }
    @host.checked(() => {
      call(prop(renderer, "domElement"), "addEventListener", [
        v("click"),
        v(select_from_pointer),
      ])
    })
    |> ignore
    @host.checked(() => put(viewer, "canvas", prop(renderer, "domElement")))
    |> ignore
    @host.checked(() => put(viewer, "clickHandler", v(select_from_pointer)))
    |> ignore
    fn frame() -> V {
      if truthy(
          fallback(
            fallback(prop(viewer, "disposed"), () => {
              v(!same(run_id, active_run_id.val))
            }),
            () => {
              v(
                !truthy(
                  call(prop(global_value("document"), "body"), "contains", [
                    mount,
                  ]),
                ),
              )
            },
          ),
        ) {
        dispose(viewer) |> ignore
        return undef()
      }
      call(controls, "update", []) |> ignore
      call(renderer, "render", [scene, camera]) |> ignore
      put(
        prop(mount, "dataset"),
        "meshViewerTriangles",
        invoke(global_value("String"), [
          prop(prop(prop(renderer, "info"), "render"), "triangles"),
        ]),
      )
      |> ignore
      put(
        prop(mount, "dataset"),
        "meshViewerCalls",
        invoke(global_value("String"), [
          prop(prop(prop(renderer, "info"), "render"), "calls"),
        ]),
      )
      |> ignore
      put(
        state.val,
        "renderedFrames",
        combine(prop(state.val, "renderedFrames"), v(1)),
      )
      |> ignore
      invoke(global_value("requestAnimationFrame"), [v(frame)]) |> ignore
      undef()
    }
    @host.checked(() => {
      invoke(global_value("requestAnimationFrame"), [v(frame)])
    })
    |> ignore
    let attempted = wrap_async(() => {
      let prefix : V = @host.checked(() => {
        call(
          prop(prop(prop(api_bindings, "meta"), "env"), "BASE_URL"),
          "replace",
          [make(global_value("RegExp"), [v("\\/$"), v("")]), v("")],
        )
      })
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v(string(prefix) + "/api/cockpit/snapshot"),
          obj([("cache", v("no-store"))]),
        ])
      })
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [
            v("snapshot " + string(prop(response, "status"))),
          ]),
        )
      }
      let snapshot : V = wait(() => call(response, "json", []))
      let viewport : V = fallback(prop(snapshot, "model_viewport"), () => {
        obj([])
      })
      @host.checked(() => call(transform_editor, "setViewport", [viewport]))
      |> ignore
      @host.checked(() => {
        fit_initial_camera(mount, camera, controls, viewport, robot_group)
      })
      |> ignore
      @host.checked(() => call(renderer, "render", [scene, camera])) |> ignore
      wait(() => {
        load_meshes(mount, robot_group, viewport, run_id, layer_controls)
      })
      |> ignore
      @host.checked(() => {
        apply_selection(prop(state.val, "selectedNodeId"), v(false))
      })
      |> ignore
      if truthy(v(!same(run_id, active_run_id.val))) {
        return undef()
      }
      @host.checked(() => call(robot_group, "updateMatrixWorld", [v(true)]))
      |> ignore
      let actual_box : V = @host.checked(() => {
        call(
          make(prop(prop(api_bindings, "dependency_0"), "Box3"), []),
          "setFromObject",
          [robot_group],
        )
      })
      if truthy(
          @host.checked(() => v(!truthy(call(actual_box, "isEmpty", [])))),
        ) {
        let size : V = @host.checked(() => {
          call(actual_box, "getSize", [
            make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
          ])
        })
        let center : V = @host.checked(() => {
          call(actual_box, "getCenter", [
            make(prop(prop(api_bindings, "dependency_0"), "Vector3"), []),
          ])
        })
        @host.checked(() => {
          put(
            prop(robot_group, "userData"),
            "actualBounds",
            obj([
              ("min", call(prop(actual_box, "min"), "toArray", [])),
              ("max", call(prop(actual_box, "max"), "toArray", [])),
              ("size", call(size, "toArray", [])),
              ("center", call(center, "toArray", [])),
            ]),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(mount, "dataset"),
            "meshViewerActualBounds",
            call(global_value("JSON"), "stringify", [
              prop(prop(robot_group, "userData"), "actualBounds"),
            ]),
          )
        })
        |> ignore
        @host.checked(() => {
          write_cached_bounds(
            viewport,
            prop(prop(robot_group, "userData"), "actualBounds"),
          )
        })
        |> ignore
      }
      @host.checked(() => call(renderer, "render", [scene, camera])) |> ignore
      @host.checked(() => {
        call(prop(mount, "classList"), "remove", [v("is-loading")])
      })
      |> ignore
      @host.checked(() => call(prop(mount, "classList"), "add", [v("is-ready")]))
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          put(
            state.val,
            "error",
            if truthy(
                call(
                  prop(global_value("Error"), "prototype"),
                  "isPrototypeOf",
                  [error_value],
                ),
              ) {
              prop(error_value, "message")
            } else {
              invoke(global_value("String"), [error_value])
            },
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(mount, "classList"), "remove", [v("is-loading")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(mount, "classList"), "add", [v("is-error")])
        })
        |> ignore
        @host.checked(() => {
          set_status(
            mount,
            v("Robot preview unavailable. Check your connection."),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            call(mount, "querySelector", [v(".mesh-viewer-status")]),
            "title",
            prop(state.val, "error"),
          )
        })
        |> ignore
      }
    }
    undef()
  })
}

///|
fn mount_all_viewers() -> V {
  call(
    call(global_value("document"), "querySelectorAll", [
      v(".moonrobo-mesh-viewer"),
    ]),
    "forEach",
    [v((mount : V) => mount_viewer(mount))],
  )
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  viewer_registry.val = make(global_value("WeakMap"), [])
  active_viewer.val = absent
  active_run_id.val = v(0)
  k_editor_select_event.val = v("moonrobo:urdf-editor-select")
  k_editor_selection_changed_event.val = v(
    "moonrobo:urdf-editor-selection-changed",
  )
  k_layer_storage_key.val = v("moonrobo.meshViewer.layers")
  state.val = obj([
    ("loadedMeshes", v(0)),
    ("totalMeshes", v(0)),
    ("failedMeshes", v(0)),
    ("removedTriangles", v(0)),
    ("renderedFrames", v(0)),
    ("status", v("idle")),
    ("error", v("")),
    ("bounds", absent),
    ("selectedNodeId", v("")),
    ("collisionObjects", v(0)),
    ("showVisuals", v(true)),
    ("showCollisions", v(true)),
  ])
  put(global_value("window"), "__moonroboMeshViewerState", state.val) |> ignore
  moon_to_viewer_matrix.val = call(
    make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
    "set",
    [
      v(1),
      v(0),
      v(0),
      v(0),
      v(0),
      v(0),
      v(1),
      v(0),
      v(0),
      v(-1.0),
      v(0),
      v(0),
      v(0),
      v(0),
      v(0),
      v(1),
    ],
  )
  if truthy(v(same(prop(global_value("document"), "readyState"), v("loading")))) {
    call(global_value("document"), "addEventListener", [
      v("DOMContentLoaded"),
      v(mount_all_viewers),
      obj([("once", v(true))]),
    ])
    |> ignore
  } else {
    mount_all_viewers() |> ignore
  }
  call(
    make(global_value("MutationObserver"), [v(mount_all_viewers)]),
    "observe",
    [
      prop(global_value("document"), "documentElement"),
      obj([("childList", v(true)), ("subtree", v(true))]),
    ],
  )
  |> ignore
  obj([])
}
