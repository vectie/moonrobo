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
  obj,
  merge,
  sequence,
  entries,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_urdf_transform_draft_event : Ref[V] = Ref(undef())

///|
let k_urdf_transform_commit_event : Ref[V] = Ref(undef())

///|
let moon_to_viewer_matrix : Ref[V] = Ref(undef())

///|
fn clean_number(value : V) -> V {
  return if truthy(call(global_value("Number"), "isFinite", [value])) {
    invoke(global_value("Number"), [call(value, "toFixed", [v(6)])])
  } else {
    v(0)
  }
}

///|
fn format_number(value : V) -> V {
  return call(call(clean_number(value), "toFixed", [v(3)]), "replace", [
    make(global_value("RegExp"), [v("\\.?0+$"), v("u")]),
    v(""),
  ])
}

///|
fn format_vector(value : V) -> V {
  return v(
    string(format_number(prop(value, "x"))) +
    " " +
    string(format_number(prop(value, "y"))) +
    " " +
    string(format_number(prop(value, "z"))),
  )
}

///|
fn format_rpy(value : V) -> V {
  return v(
    string(format_number(prop(value, "roll"))) +
    " " +
    string(format_number(prop(value, "pitch"))) +
    " " +
    string(format_number(prop(value, "yaw"))),
  )
}

///|
fn vec_payload(value : V) -> V {
  return obj([
    ("x", clean_number(prop(value, "x"))),
    ("y", clean_number(prop(value, "y"))),
    ("z", clean_number(prop(value, "z"))),
  ])
}

///|
fn rpy_payload(quaternion : V) -> V {
  let euler : V = call(
    make(prop(prop(api_bindings, "dependency_0"), "Euler"), [
      v(0),
      v(0),
      v(0),
      v("ZYX"),
    ]),
    "setFromQuaternion",
    [quaternion, v("ZYX")],
  )
  return obj([
    ("roll", clean_number(prop(euler, "x"))),
    ("pitch", clean_number(prop(euler, "y"))),
    ("yaw", clean_number(prop(euler, "z"))),
  ])
}

///|
fn basis_pose_matrix(pose : V) -> V {
  if truthy(v(!truthy(pose))) {
    return absent
  }
  let b : V = fallback(prop(pose, "world_basis"), () => obj([]))
  let moon_matrix : V = call(
    make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
    "set",
    [
      invoke(global_value("Number"), [coalesce(prop(b, "xx"), () => v(1))]),
      invoke(global_value("Number"), [coalesce(prop(b, "xy"), () => v(0))]),
      invoke(global_value("Number"), [coalesce(prop(b, "xz"), () => v(0))]),
      invoke(global_value("Number"), [fallback(prop(pose, "x"), () => v(0))]),
      invoke(global_value("Number"), [coalesce(prop(b, "yx"), () => v(0))]),
      invoke(global_value("Number"), [coalesce(prop(b, "yy"), () => v(1))]),
      invoke(global_value("Number"), [coalesce(prop(b, "yz"), () => v(0))]),
      invoke(global_value("Number"), [fallback(prop(pose, "y"), () => v(0))]),
      invoke(global_value("Number"), [coalesce(prop(b, "zx"), () => v(0))]),
      invoke(global_value("Number"), [coalesce(prop(b, "zy"), () => v(0))]),
      invoke(global_value("Number"), [coalesce(prop(b, "zz"), () => v(1))]),
      invoke(global_value("Number"), [fallback(prop(pose, "z"), () => v(0))]),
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
fn visual_node_id(visual : V) -> V {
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
fn collision_node_id(collision : V) -> V {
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
fn inertial_node_id(inertial : V) -> V {
  return v(
    "inertial:" +
    string(
      invoke(global_value("String"), [
        fallback(prop(inertial, "link_name"), () => v("")),
      ]),
    ),
  )
}

///|
fn selected_node_kind(node_id : V) -> V {
  let group_2479 : V = call(
    invoke(global_value("String"), [fallback(node_id, () => v(""))]),
    "split",
    [v(":")],
  )
  let kind : V = opt(group_2479, "0")
  return fallback(kind, () => v(""))
}

///|
fn selected_node_name(node_id : V) -> V {
  let parts : V = call(
    invoke(global_value("String"), [fallback(node_id, () => v(""))]),
    "split",
    [v(":")],
  )
  return if truthy(v(scalar(parts, "length") >= 2.0)) {
    lookup(parts, v(1))
  } else {
    v("")
  }
}

///|
fn find_rendered_visual(robot_group : V, node_id : V) -> V {
  for child in entries(prop(robot_group, "children")) {
    if truthy(
        v(same(opt(prop(child, "userData"), "moonroboEditorNodeId"), node_id)),
      ) {
      return child
    }
  }
  return absent
}

///|
fn make_button(label : V, title : V, on_click : V) -> V {
  let button : V = call(global_value("document"), "createElement", [v("button")])
  put(button, "type", v("button")) |> ignore
  put(button, "textContent", label) |> ignore
  put(button, "title", title) |> ignore
  call(button, "addEventListener", [v("click"), on_click]) |> ignore
  return button
}

///|
fn make_readout() -> V {
  let readout : V = call(global_value("document"), "createElement", [v("span")])
  put(readout, "className", v("mesh-viewer-transform-readout")) |> ignore
  put(readout, "textContent", v("No transform target")) |> ignore
  return readout
}

///|
fn make_toolbar(
  mount : V,
  set_mode : V,
  reset : V,
  apply_value : V,
  revert : V,
) -> V {
  let toolbar : V = call(global_value("document"), "createElement", [v("div")])
  put(toolbar, "className", v("mesh-viewer-transform-tools")) |> ignore
  let move_btn : V = make_button(
    v("Move"),
    v("Move selected URDF origin"),
    v(() => invoke(set_mode, [v("translate")])),
  )
  let rotate : V = make_button(
    v("Rotate"),
    v("Rotate selected URDF origin"),
    v(() => invoke(set_mode, [v("rotate")])),
  )
  let reset_button : V = make_button(
    v("Reset"),
    v("Reset transform preview"),
    reset,
  )
  let apply_button : V = make_button(
    v("Apply"),
    v("Apply transform preview to the URDF edit session"),
    apply_value,
  )
  let revert_button : V = make_button(
    v("Revert"),
    v("Revert transform preview in the viewport"),
    revert,
  )
  let readout : V = make_readout()
  call(toolbar, "append", [
    move_btn, rotate, reset_button, apply_button, revert_button, readout,
  ])
  |> ignore
  call(mount, "appendChild", [toolbar]) |> ignore
  return obj([
    ("toolbar", toolbar),
    ("move", move_btn),
    ("rotate", rotate),
    ("resetButton", reset_button),
    ("applyButton", apply_button),
    ("revertButton", revert_button),
    ("readout", readout),
  ])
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
fn create_urdf_transform_editor(arg_0 : V) -> V {
  let group_4622 : V = arg_0
  let mount : V = prop(group_4622, "mount")
  let scene : V = prop(group_4622, "scene")
  let camera : V = prop(group_4622, "camera")
  let renderer : V = prop(group_4622, "renderer")
  let orbit_controls : V = prop(group_4622, "orbitControls")
  let robot_group : V = prop(group_4622, "robotGroup")
  let mut viewport : V = obj([
    ("links", sequence([])),
    ("joints", sequence([])),
    ("visuals", sequence([])),
    ("visual_instances", sequence([])),
  ])
  let mut active_target : V = absent
  let mut mode : V = v("translate")
  let mut pending_transform : V = v(false)
  let proxy : V = make(prop(prop(api_bindings, "dependency_0"), "Group"), [])
  put(proxy, "name", v("moonrobo-urdf-origin-proxy")) |> ignore
  put(proxy, "visible", v(false)) |> ignore
  call(scene, "add", [proxy]) |> ignore
  let controls : V = make(
    prop(prop(api_bindings, "dependency_1"), "TransformControls"),
    [camera, prop(renderer, "domElement")],
  )
  call(controls, "setMode", [mode]) |> ignore
  call(controls, "setSpace", [v("local")]) |> ignore
  put(controls, "size", v(0.58)) |> ignore
  put(controls, "enabled", v(false)) |> ignore
  put(controls, "visible", v(false)) |> ignore
  let helper : V = call(controls, "getHelper", [])
  put(helper, "visible", v(false)) |> ignore
  call(scene, "add", [helper]) |> ignore
  let mut buttons : V = undef()
  fn set_toolbar_mode(next_mode : V) -> V {
    ({
      mode = if truthy(v(same(next_mode, v("rotate")))) {
        v("rotate")
      } else {
        v("translate")
      }
      mode
    })
    |> ignore
    call(controls, "setMode", [mode]) |> ignore
    put(prop(mount, "dataset"), "meshViewerTransformMode", mode) |> ignore
    call(prop(prop(buttons, "move"), "classList"), "toggle", [
      v("active"),
      v(same(mode, v("translate"))),
    ])
    |> ignore
    call(prop(prop(buttons, "rotate"), "classList"), "toggle", [
      v("active"),
      v(same(mode, v("rotate"))),
    ])
    |> ignore
    undef()
  }
  fn set_status(status : V) -> V {
    put(prop(mount, "dataset"), "meshViewerTransformStatus", status) |> ignore
    undef()
  }
  fn set_pending_transform(next_pending : V) -> V {
    ({
      pending_transform = invoke(global_value("Boolean"), [
        then_value(next_pending, () => opt(active_target, "editable")),
      ])
      pending_transform
    })
    |> ignore
    put(
      prop(mount, "dataset"),
      "meshViewerTransformPending",
      invoke(global_value("String"), [pending_transform]),
    )
    |> ignore
    put(prop(buttons, "applyButton"), "disabled", v(!truthy(pending_transform)))
    |> ignore
    put(
      prop(buttons, "revertButton"),
      "disabled",
      v(!truthy(pending_transform)),
    )
    |> ignore
    undef()
  }
  fn set_toolbar_enabled(enabled : V) -> V {
    put(prop(buttons, "move"), "disabled", v(!truthy(enabled))) |> ignore
    put(prop(buttons, "rotate"), "disabled", v(!truthy(enabled))) |> ignore
    put(prop(buttons, "resetButton"), "disabled", v(!truthy(enabled))) |> ignore
    if truthy(v(!truthy(enabled))) {
      set_pending_transform(v(false)) |> ignore
    }
    undef()
  }
  fn set_proxy_matrix(matrix : V) -> V {
    let position : V = make(
      prop(prop(api_bindings, "dependency_0"), "Vector3"),
      [],
    )
    let quaternion : V = make(
      prop(prop(api_bindings, "dependency_0"), "Quaternion"),
      [],
    )
    let scale : V = make(prop(prop(api_bindings, "dependency_0"), "Vector3"), [])
    call(matrix, "decompose", [position, quaternion, scale]) |> ignore
    call(prop(proxy, "position"), "copy", [position]) |> ignore
    call(prop(proxy, "quaternion"), "copy", [quaternion]) |> ignore
    call(prop(proxy, "scale"), "set", [v(1), v(1), v(1)]) |> ignore
    call(proxy, "updateMatrixWorld", [v(true)]) |> ignore
    undef()
  }
  fn payload_for_target(phase : V) -> V {
    if truthy(v(!truthy(active_target))) {
      return absent
    }
    call(proxy, "updateMatrixWorld", [v(true)]) |> ignore
    let local_matrix : V = call(
      make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
      "copy",
      [prop(proxy, "matrixWorld")],
    )
    if truthy(prop(active_target, "parentWorldMatrix")) {
      call(local_matrix, "premultiply", [
        call(
          call(
            make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
            "copy",
            [prop(active_target, "parentWorldMatrix")],
          ),
          "invert",
          [],
        ),
      ])
      |> ignore
    }
    let local_position : V = make(
      prop(prop(api_bindings, "dependency_0"), "Vector3"),
      [],
    )
    let local_quaternion : V = make(
      prop(prop(api_bindings, "dependency_0"), "Quaternion"),
      [],
    )
    let local_scale : V = make(
      prop(prop(api_bindings, "dependency_0"), "Vector3"),
      [],
    )
    call(local_matrix, "decompose", [
      local_position, local_quaternion, local_scale,
    ])
    |> ignore
    let world_position : V = make(
      prop(prop(api_bindings, "dependency_0"), "Vector3"),
      [],
    )
    let world_quaternion : V = make(
      prop(prop(api_bindings, "dependency_0"), "Quaternion"),
      [],
    )
    let world_scale : V = make(
      prop(prop(api_bindings, "dependency_0"), "Vector3"),
      [],
    )
    call(prop(proxy, "matrixWorld"), "decompose", [
      world_position, world_quaternion, world_scale,
    ])
    |> ignore
    return obj([
      ("phase", phase),
      ("nodeId", prop(active_target, "nodeId")),
      ("sourceNodeId", prop(active_target, "sourceNodeId")),
      ("kind", prop(active_target, "kind")),
      ("mode", mode),
      ("editable", prop(active_target, "editable")),
      ("linkName", prop(active_target, "linkName")),
      ("jointName", prop(active_target, "jointName")),
      ("collisionIndex", prop(active_target, "collisionIndex")),
      (
        "local",
        obj([
          ("xyz", vec_payload(local_position)),
          ("rpy", rpy_payload(local_quaternion)),
        ]),
      ),
      (
        "world",
        obj([
          ("xyz", vec_payload(world_position)),
          ("rpy", rpy_payload(world_quaternion)),
        ]),
      ),
    ])
  }
  fn emit_transform(event_name : V, phase : V) -> V {
    let payload : V = payload_for_target(phase)
    if truthy(v(!truthy(payload))) {
      return undef()
    }
    put(
      prop(mount, "dataset"),
      "meshViewerTransformDraft",
      call(global_value("JSON"), "stringify", [payload]),
    )
    |> ignore
    call(global_value("window"), "dispatchEvent", [
      make(global_value("CustomEvent"), [event_name, obj([("detail", payload)])]),
    ])
    |> ignore
    undef()
  }
  fn update_readout(arg_0 : V) -> V {
    let phase : V = default_value(arg_0, () => v("readout"))
    let payload : V = payload_for_target(phase)
    let text : V = if truthy(payload) {
      v(
        "xyz " +
        string(format_vector(prop(prop(payload, "local"), "xyz"))) +
        " rpy " +
        string(format_rpy(prop(prop(payload, "local"), "rpy"))),
      )
    } else {
      v("No transform target")
    }
    put(prop(buttons, "readout"), "textContent", text) |> ignore
    put(prop(mount, "dataset"), "meshViewerTransformReadout", text) |> ignore
    undef()
  }
  fn apply_proxy_to_preview_object() -> V {
    if truthy(
        fallback(v(!truthy(opt(active_target, "previewObject"))), () => {
          v(!truthy(prop(active_target, "scaleMatrix")))
        }),
      ) {
      return undef()
    }
    call(proxy, "updateMatrixWorld", [v(true)]) |> ignore
    let parent_world : V = opt(
      prop(prop(active_target, "previewObject"), "parent"),
      "matrixWorld",
    )
    let local_pose : V = if truthy(parent_world) {
      call(
        call(
          call(
            make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
            "copy",
            [parent_world],
          ),
          "invert",
          [],
        ),
        "multiply",
        [prop(proxy, "matrixWorld")],
      )
    } else {
      call(
        make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
        "copy",
        [prop(proxy, "matrixWorld")],
      )
    }
    call(prop(prop(active_target, "previewObject"), "matrix"), "copy", [
      call(local_pose, "multiply", [prop(active_target, "scaleMatrix")]),
    ])
    |> ignore
    put(prop(active_target, "previewObject"), "matrixWorldNeedsUpdate", v(true))
    |> ignore
    call(prop(active_target, "previewObject"), "updateMatrixWorld", [v(true)])
    |> ignore
    undef()
  }
  fn detach() -> V {
    call(controls, "detach", []) |> ignore
    put(controls, "enabled", v(false)) |> ignore
    put(controls, "visible", v(false)) |> ignore
    put(helper, "visible", v(false)) |> ignore
    put(proxy, "visible", v(false)) |> ignore
    ({
      active_target = absent
      active_target
    })
    |> ignore
    put(prop(mount, "dataset"), "meshViewerTransformTargetNodeId", v(""))
    |> ignore
    put(prop(mount, "dataset"), "meshViewerTransformTargetKind", v(""))
    |> ignore
    put(prop(mount, "dataset"), "meshViewerTransformEditable", v("false"))
    |> ignore
    set_toolbar_enabled(v(false)) |> ignore
    update_readout(undef()) |> ignore
    undef()
  }
  fn reset_preview() -> V {
    if truthy(v(!truthy(active_target))) {
      return undef()
    }
    set_proxy_matrix(prop(active_target, "initialWorldMatrix")) |> ignore
    apply_proxy_to_preview_object() |> ignore
    set_pending_transform(v(false)) |> ignore
    update_readout(v("reset")) |> ignore
    emit_transform(k_urdf_transform_draft_event.val, v("reset")) |> ignore
    undef()
  }
  fn apply_transform() -> V {
    if truthy(
        fallback(v(!truthy(pending_transform)), () => {
          v(!truthy(opt(active_target, "editable")))
        }),
      ) {
      return undef()
    }
    update_readout(v("commit")) |> ignore
    emit_transform(k_urdf_transform_commit_event.val, v("commit")) |> ignore
    put(
      active_target,
      "initialWorldMatrix",
      call(
        make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
        "copy",
        [prop(proxy, "matrixWorld")],
      ),
    )
    |> ignore
    set_pending_transform(v(false)) |> ignore
    set_status(v("applied")) |> ignore
    undef()
  }
  fn revert_preview() -> V {
    if truthy(v(!truthy(active_target))) {
      return undef()
    }
    reset_preview() |> ignore
    set_status(
      if truthy(prop(active_target, "editable")) {
        v("ready")
      } else {
        v("read-only")
      },
    )
    |> ignore
    undef()
  }
  buttons = make_toolbar(
    mount,
    v(set_toolbar_mode),
    v(reset_preview),
    v(apply_transform),
    v(revert_preview),
  )
  set_toolbar_mode(mode) |> ignore
  set_toolbar_enabled(v(false)) |> ignore
  fn link_map() -> V {
    return make(global_value("Map"), [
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
  }
  fn joint_map() -> V {
    return make(global_value("Map"), [
      call(fallback(prop(viewport, "joints"), () => sequence([])), "map", [
        v((joint : V) => {
          sequence([
            invoke(global_value("String"), [
              fallback(prop(joint, "name"), () => v("")),
            ]),
            joint,
          ])
        }),
      ]),
    ])
  }
  fn link_world_matrix(link_name : V) -> V {
    return basis_pose_matrix(
      call(link_map(), "get", [
        invoke(global_value("String"), [fallback(link_name, () => v(""))]),
      ]),
    )
  }
  fn visual_target(node_id : V, selected_object : V) -> V {
    let visual : V = call(
      fallback(prop(viewport, "visuals"), () => sequence([])),
      "find",
      [v((item : V) => v(same(visual_node_id(item), node_id)))],
    )
    let instance : V = call(
      fallback(prop(viewport, "visual_instances"), () => sequence([])),
      "find",
      [v((item : V) => v(same(visual_node_id(item), node_id)))],
    )
    if truthy(fallback(v(!truthy(visual)), () => v(!truthy(instance)))) {
      return absent
    }
    let links : V = link_map()
    let parent_world_matrix : V = basis_pose_matrix(
      call(links, "get", [
        invoke(global_value("String"), [
          fallback(prop(visual, "link_name"), () => v("")),
        ]),
      ]),
    )
    let initial_world_matrix : V = basis_pose_matrix(instance)
    if truthy(v(!truthy(initial_world_matrix))) {
      return absent
    }
    let scale : V = parse_scale(prop(visual, "mesh_scale"))
    return obj([
      ("nodeId", node_id),
      ("sourceNodeId", node_id),
      ("kind", v("visual-origin")),
      ("editable", v(true)),
      (
        "linkName",
        invoke(global_value("String"), [
          fallback(prop(visual, "link_name"), () => v("")),
        ]),
      ),
      ("jointName", v("")),
      ("initialWorldMatrix", initial_world_matrix),
      ("parentWorldMatrix", parent_world_matrix),
      (
        "previewObject",
        fallback(selected_object, () => {
          find_rendered_visual(robot_group, node_id)
        }),
      ),
      (
        "scaleMatrix",
        call(
          make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
          "makeScale",
          [prop(scale, "x"), prop(scale, "y"), prop(scale, "z")],
        ),
      ),
    ])
  }
  fn link_target(node_id : V) -> V {
    let name : V = selected_node_name(node_id)
    let links : V = link_map()
    let link : V = call(links, "get", [name])
    if truthy(v(!truthy(link))) {
      return absent
    }
    let initial_world_matrix : V = basis_pose_matrix(link)
    if truthy(v(!truthy(initial_world_matrix))) {
      return absent
    }
    let parent : V = if truthy(prop(link, "parent_link")) {
      call(links, "get", [
        invoke(global_value("String"), [
          fallback(prop(link, "parent_link"), () => v("")),
        ]),
      ])
    } else {
      absent
    }
    let parent_world_matrix : V = if truthy(parent) {
      basis_pose_matrix(parent)
    } else {
      absent
    }
    let parent_joint : V = invoke(global_value("String"), [
      fallback(prop(link, "parent_joint"), () => v("")),
    ])
    return obj([
      ("nodeId", node_id),
      (
        "sourceNodeId",
        if truthy(parent_joint) {
          v("joint:" + string(parent_joint))
        } else {
          node_id
        },
      ),
      (
        "kind",
        if truthy(parent_joint) {
          v("joint-origin")
        } else {
          v("link-origin")
        },
      ),
      (
        "editable",
        invoke(global_value("Boolean"), [
          then_value(parent_joint, () => parent_world_matrix),
        ]),
      ),
      ("linkName", name),
      ("jointName", parent_joint),
      ("initialWorldMatrix", initial_world_matrix),
      ("parentWorldMatrix", parent_world_matrix),
      ("previewObject", absent),
      ("scaleMatrix", absent),
    ])
  }
  fn joint_target(node_id : V) -> V {
    let name : V = selected_node_name(node_id)
    let joint : V = call(joint_map(), "get", [name])
    if truthy(v(!truthy(opt(joint, "child_link")))) {
      return absent
    }
    return merge([
      obj([]),
      link_target(v("link:" + string(prop(joint, "child_link")))),
      obj([
        ("nodeId", node_id),
        ("sourceNodeId", node_id),
        ("kind", v("joint-origin")),
        ("editable", v(true)),
        ("jointName", name),
      ]),
    ])
  }
  fn collision_target(node_id : V, selected_object : V) -> V {
    let collision : V = call(
      fallback(prop(viewport, "collisions"), () => sequence([])),
      "find",
      [v((item : V) => v(same(collision_node_id(item), node_id)))],
    )
    if truthy(v(!truthy(collision))) {
      return absent
    }
    let parent_world_matrix : V = link_world_matrix(
      prop(collision, "link_name"),
    )
    if truthy(v(!truthy(parent_world_matrix))) {
      return absent
    }
    let initial_world_matrix : V = call(
      call(
        make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
        "copy",
        [parent_world_matrix],
      ),
      "multiply",
      [origin_matrix(prop(collision, "origin"))],
    )
    let scale : V = parse_scale(prop(collision, "mesh_scale"))
    return obj([
      ("nodeId", node_id),
      ("sourceNodeId", node_id),
      ("kind", v("collision-origin")),
      ("editable", v(true)),
      (
        "linkName",
        invoke(global_value("String"), [
          fallback(prop(collision, "link_name"), () => v("")),
        ]),
      ),
      ("jointName", v("")),
      (
        "collisionIndex",
        invoke(global_value("String"), [
          invoke(global_value("Number"), [
            fallback(prop(collision, "index"), () => v(0)),
          ]),
        ]),
      ),
      ("initialWorldMatrix", initial_world_matrix),
      ("parentWorldMatrix", parent_world_matrix),
      (
        "previewObject",
        fallback(selected_object, () => {
          find_rendered_visual(robot_group, node_id)
        }),
      ),
      (
        "scaleMatrix",
        if truthy(v(same(prop(collision, "geometry_kind"), v("mesh")))) {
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
        },
      ),
    ])
  }
  fn inertial_target(node_id : V) -> V {
    let inertial : V = call(
      fallback(prop(viewport, "inertials"), () => sequence([])),
      "find",
      [v((item : V) => v(same(inertial_node_id(item), node_id)))],
    )
    if truthy(v(!truthy(inertial))) {
      return absent
    }
    let parent_world_matrix : V = link_world_matrix(prop(inertial, "link_name"))
    if truthy(v(!truthy(parent_world_matrix))) {
      return absent
    }
    let initial_world_matrix : V = call(
      call(
        make(prop(prop(api_bindings, "dependency_0"), "Matrix4"), []),
        "copy",
        [parent_world_matrix],
      ),
      "multiply",
      [origin_matrix(prop(inertial, "origin"))],
    )
    return obj([
      ("nodeId", node_id),
      ("sourceNodeId", node_id),
      ("kind", v("inertial-origin")),
      ("editable", v(true)),
      (
        "linkName",
        invoke(global_value("String"), [
          fallback(prop(inertial, "link_name"), () => v("")),
        ]),
      ),
      ("jointName", v("")),
      ("collisionIndex", v("")),
      ("initialWorldMatrix", initial_world_matrix),
      ("parentWorldMatrix", parent_world_matrix),
      ("previewObject", absent),
      ("scaleMatrix", absent),
    ])
  }
  fn resolve_target(node_id : V, selected_object : V) -> V {
    let kind : V = selected_node_kind(node_id)
    if truthy(v(same(kind, v("visual")))) {
      return visual_target(node_id, selected_object)
    }
    if truthy(v(same(kind, v("link")))) {
      return link_target(node_id)
    }
    if truthy(v(same(kind, v("joint")))) {
      return joint_target(node_id)
    }
    if truthy(v(same(kind, v("collision")))) {
      return collision_target(node_id, selected_object)
    }
    if truthy(v(same(kind, v("inertial")))) {
      return inertial_target(node_id)
    }
    return absent
  }
  fn set_selection(node_id : V, arg_1 : V) -> V {
    let selected_object : V = default_value(arg_1, () => absent)
    let target : V = resolve_target(
      call(
        invoke(global_value("String"), [fallback(node_id, () => v(""))]),
        "trim",
        [],
      ),
      selected_object,
    )
    if truthy(v(!truthy(opt(target, "initialWorldMatrix")))) {
      detach() |> ignore
      set_status(
        if truthy(node_id) {
          v("unsupported-selection")
        } else {
          v("idle")
        },
      )
      |> ignore
      return absent
    }
    ({
      active_target = target
      active_target
    })
    |> ignore
    set_proxy_matrix(prop(target, "initialWorldMatrix")) |> ignore
    put(proxy, "visible", v(true)) |> ignore
    call(controls, "attach", [proxy]) |> ignore
    put(controls, "enabled", v(true)) |> ignore
    put(controls, "visible", v(true)) |> ignore
    put(helper, "visible", v(true)) |> ignore
    put(
      prop(mount, "dataset"),
      "meshViewerTransformTargetNodeId",
      prop(target, "nodeId"),
    )
    |> ignore
    put(
      prop(mount, "dataset"),
      "meshViewerTransformSourceNodeId",
      prop(target, "sourceNodeId"),
    )
    |> ignore
    put(
      prop(mount, "dataset"),
      "meshViewerTransformTargetKind",
      prop(target, "kind"),
    )
    |> ignore
    put(
      prop(mount, "dataset"),
      "meshViewerTransformEditable",
      invoke(global_value("String"), [prop(target, "editable")]),
    )
    |> ignore
    set_status(
      if truthy(prop(target, "editable")) {
        v("ready")
      } else {
        v("read-only")
      },
    )
    |> ignore
    set_toolbar_enabled(v(true)) |> ignore
    set_pending_transform(v(false)) |> ignore
    update_readout(v("select")) |> ignore
    emit_transform(k_urdf_transform_draft_event.val, v("select")) |> ignore
    return target
  }
  call(controls, "addEventListener", [
    v("dragging-changed"),
    v((event : V) => {
      let dragging : V = invoke(global_value("Boolean"), [prop(event, "value")])
      put(orbit_controls, "enabled", v(!truthy(dragging))) |> ignore
      put(
        prop(mount, "dataset"),
        "meshViewerTransformDragging",
        invoke(global_value("String"), [dragging]),
      )
      |> ignore
      if truthy(then_value(v(!truthy(dragging)), () => active_target)) {
        set_status(
          if truthy(prop(active_target, "editable")) {
            v("preview-pending")
          } else {
            v("read-only")
          },
        )
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(controls, "addEventListener", [
    v("objectChange"),
    v(() => {
      if truthy(v(!truthy(active_target))) {
        return undef()
      }
      apply_proxy_to_preview_object() |> ignore
      set_pending_transform(v(true)) |> ignore
      update_readout(v("preview")) |> ignore
      emit_transform(k_urdf_transform_draft_event.val, v("preview")) |> ignore
      undef()
    }),
  ])
  |> ignore
  return obj([
    (
      "setViewport",
      v((next_viewport : V) => {
        ({
          viewport = fallback(next_viewport, () => viewport)
          viewport
        })
        |> ignore
        undef()
      }),
    ),
    ("setSelection", v(set_selection)),
    (
      "isDragging",
      v(() => {
        return invoke(global_value("Boolean"), [prop(controls, "dragging")])
      }),
    ),
    (
      "dispose",
      v(() => {
        detach() |> ignore
        optional_method(prop(helper, "parent"), "remove", [helper]) |> ignore
        optional_method(prop(proxy, "parent"), "remove", [proxy]) |> ignore
        call(prop(buttons, "toolbar"), "remove", []) |> ignore
        call(controls, "dispose", []) |> ignore
        undef()
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  k_urdf_transform_draft_event.val = v("moonrobo:urdf-editor-transform-draft")
  k_urdf_transform_commit_event.val = v("moonrobo:urdf-editor-transform-commit")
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
  obj([
    ("URDF_TRANSFORM_DRAFT_EVENT", k_urdf_transform_draft_event.val),
    ("URDF_TRANSFORM_COMMIT_EVENT", k_urdf_transform_commit_event.val),
    ("createUrdfTransformEditor", v(create_urdf_transform_editor)),
  ])
}
