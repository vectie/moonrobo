///|
#cfg(target="js")
fn register_mesh_pick_bridge(handler : (String) -> Unit) -> Unit {
  let dispatch = (value : @host.V) => {
    let id = mesh_label(value)
    if !id.is_empty() {
      handler(id)
    }
  }
  let listener = (event : @host.V) => {
    dispatch(@host.get(event, "detail.nodeId"))
  }
  install_mesh_listener(
    "moonrobo:urdf-editor-select", "__moonroboUrdfEditorMeshPickListener", listener,
  )
  ignore(
    @host.put(
      @host.global_value("globalThis"),
      "__moonroboSelectUrdfEditorNode",
      @host.v(dispatch),
    ),
  )
}

///|
#cfg(target="js")
fn notify_mesh_viewer_selection(node_id : String) -> Unit {
  let selected = node_id.trim().to_owned()
  if selected.is_empty() {
    return
  }
  let detail = @host.obj([
    ("nodeId", @host.v(selected)),
    ("focus", @host.v(true)),
  ])
  let event = @host.create("CustomEvent", [
    @host.v("moonrobo:urdf-editor-selection-changed"),
    @host.obj([("detail", detail)]),
  ])
  ignore(@host.call(@host.global_value("globalThis"), "dispatchEvent", [event]))
}

///|
#cfg(target="js")
fn register_transform_commit_bridge(
  handler : (String, String, String, String, String, String, String, String) -> Unit,
) -> Unit {
  let listener = (event : @host.V) => {
    let detail = @host.opt(event, "detail")
    if @host.same(@host.opt(detail, "editable"), @host.v(false)) {
      return
    }
    fn read(key : String) -> String {
      mesh_label(@host.opt(detail, key))
    }
    let source = read("sourceNodeId")
    let id = if source.is_empty() { read("nodeId") } else { source }
    let parts = id.split(":").map(s => s.trim().to_owned()).to_array()
    let index = if parts.length() >= 3 { parts[2] } else { "0" }
    let link = read("linkName")
    let xyz = mesh_vector(@host.get(detail, "local.xyz"), ["x", "y", "z"])
    let rpy = mesh_vector(@host.get(detail, "local.rpy"), [
      "roll", "pitch", "yaw",
    ])
    match read("kind") {
      "joint-origin" => {
        let explicit = read("jointName")
        let joint = if !explicit.is_empty() {
          explicit
        } else if parts is ["joint", name, ..] {
          name
        } else {
          ""
        }
        if !joint.is_empty() {
          handler(
            "update-joint-origin",
            "joint:" + joint,
            link,
            joint,
            "",
            "",
            xyz,
            rpy,
          )
        }
      }
      "visual-origin" if !id.is_empty() =>
        handler("update-visual-origin", id, link, "", index, "", xyz, rpy)
      "collision-origin" if !id.is_empty() => {
        let explicit = read("collisionIndex")
        handler(
          "update-collision-origin",
          id,
          link,
          "",
          "",
          if !explicit.is_empty() {
            explicit
          } else {
            index
          },
          xyz,
          rpy,
        )
      }
      "inertial-origin" if !id.is_empty() =>
        handler("update-inertial", id, link, "", "", "", xyz, rpy)
      _ => ()
    }
  }
  install_mesh_listener(
    "moonrobo:urdf-editor-transform-commit", "__moonroboUrdfTransformCommitListener",
    listener,
  )
}

///|
#cfg(target="js")
fn register_urdf_mesh_pick_bridge(emit : (Msg) -> @rabbita.Cmd) -> @rabbita.Cmd {
  @cmd.custom_cmd(
    scheduler => {
      register_mesh_pick_bridge(node_id => {
        scheduler.add(emit(SelectUrdfEditorNode(node_id)))
      })
    },
    kind=@cmd.after_render,
  )
}

///|
#cfg(target="js")
fn notify_urdf_mesh_viewer_selection(node_id : String) -> @rabbita.Cmd {
  @cmd.custom_cmd(
    _ => notify_mesh_viewer_selection(node_id),
    kind=@cmd.after_render,
  )
}

///|
#cfg(target="js")
fn register_urdf_transform_commit_bridge(
  emit : (Msg) -> @rabbita.Cmd,
) -> @rabbita.Cmd {
  @cmd.custom_cmd(
    scheduler => {
      register_transform_commit_bridge((
        command,
        selected_node_id,
        link_name,
        joint_name,
        visual_index,
        collision_index,
        xyz,
        rpy,
      ) => {
        scheduler.add(
          emit(
            UrdfEditorTransformCommitted({
              command,
              selected_node_id,
              link_name,
              joint_name,
              visual_index,
              collision_index,
              xyz,
              rpy,
            }),
          ),
        )
      })
    },
    kind=@cmd.after_render,
  )
}

///|
fn mesh_label(value : @host.V) -> String {
  if value.is_string() {
    @host.string(value).trim().to_owned()
  } else {
    ""
  }
}

///|
fn mesh_vector(value : @host.V, keys : Array[String]) -> String {
  keys
  .map(key => {
    let n = @host.number(@host.opt(value, key))
    if !n.is_finite() {
      "0"
    } else {
      let rounded = @host.call(@host.v(n), "toFixed", [@host.v(6)])
      @host.string(@host.v(@host.number(rounded)))
    }
  })
  .join(" ")
}

///|
fn install_mesh_listener(
  event : String,
  key : String,
  listener : (@host.V) -> Unit,
) -> Unit {
  let window = @host.global_value("globalThis")
  let previous = @host.prop(window, key)
  if @host.type_name(previous) == "function" {
    ignore(
      @host.call(window, "removeEventListener", [@host.v(event), previous]),
    )
  }
  ignore(@host.put(window, key, @host.v(listener)))
  ignore(
    @host.call(window, "addEventListener", [@host.v(event), @host.v(listener)]),
  )
}
