///|
fn editor_test_document(source : String) -> UrdfEditorDocumentResult {
  let document = @urdf_editor.parse_document(source)
  {
    model_primary: "model/robot.urdf",
    model_path: "/book/model/robot.urdf",
    document,
    components: @urdf_editor.component_tree(document),
    session: @urdf_editor.start_session(source),
  }
}

///|
let editor_test_box =
  #|<robot name="test">
  #|  <link name="torso">
  #|    <visual>
  #|      <origin xyz="0 0 0.08" rpy="0 0 0"/>
  #|      <geometry><box size="0.22 0.16 0.18"/></geometry>
  #|    </visual>
  #|  </link>
  #|</robot>

///|
test "restoring a document reloads the selected visual in the form and session" {
  let send = (_ : Msg) => @rabbita.none
  let saved = editor_test_document(
    editor_test_box.replace(old="0.08", new="0.17"),
  )
  let (_, loaded) = update(
    send,
    UrdfEditorDocumentLoaded(Ok(saved)),
    init_model(),
  )
  let (_, selected) = update(
    send,
    SelectUrdfEditorNode("visual:torso:0"),
    loaded,
  )
  assert_eq(selected.urdf_editor_xyz, "0 0 0.17")
  let original = editor_test_document(editor_test_box)
  let (_, restored) = update(
    send,
    UrdfEditorDocumentLoaded(Ok(original)),
    selected,
  )
  assert_eq(restored.urdf_editor_xyz, "0 0 0.08")
  assert_eq(restored.urdf_editor_selected_node_id, "visual:torso:0")
  assert_eq(
    restored.urdf_editor_session.unwrap().selected_node_id,
    "visual:torso:0",
  )
  assert_eq(
    restored.latest_urdf_editor_document.unwrap().session.selected_node_id,
    "visual:torso:0",
  )
  let empty = editor_test_document(
    "<robot name=\"test\"><link name=\"base\"/></robot>",
  )
  let (_, missing) = update(send, UrdfEditorDocumentLoaded(Ok(empty)), restored)
  assert_eq(missing.urdf_editor_selected_node_id, "robot")
  assert_eq(missing.urdf_editor_command, "add-link")
}

///|
test "preview, undo and redo keep the chosen geometry command for the next save" {
  let send = (_ : Msg) => @rabbita.none
  let result = editor_test_document(editor_test_box)
  let (_, loaded) = update(
    send,
    UrdfEditorDocumentLoaded(Ok(result)),
    init_model(),
  )
  let (_, selected) = update(
    send,
    SelectUrdfEditorNode("visual:torso:0"),
    loaded,
  )
  let (_, form) = update(
    send,
    UpdateUrdfEditorCommand("update-visual-geometry"),
    selected,
  )
  let edit = @urdf_editor.update_visual_geometry(editor_test_box, "torso", 0, {
    kind: "box",
    size: Some("0.32 0.26 0.23"),
    mesh_filename: None,
    mesh_scale: None,
    radius: None,
    length: None,
  }).unwrap()
  let session = @urdf_editor.push_session_edit(
    form.urdf_editor_session.unwrap(),
    edit,
  )
  let (_, preview) = update(
    send,
    UrdfEditorEditSubmitted(
      Ok({
        persisted: false,
        model_primary: result.model_primary,
        model_path: result.model_path,
        receipt_path: "",
        edit,
        session,
        receipt: None,
      }),
    ),
    form,
  )
  assert_eq(preview.urdf_editor_command, "update-visual-geometry")
  let (_, undone) = update(send, UndoUrdfEditorSession, preview)
  assert_eq(undone.urdf_editor_geometry_size, "0.22 0.16 0.18")
  assert_eq(undone.urdf_editor_command, "update-visual-geometry")
  let (_, redone) = update(send, RedoUrdfEditorSession, undone)
  assert_eq(redone.urdf_editor_geometry_size, "0.32 0.26 0.23")
  let (_, revised) = update(
    send,
    UpdateUrdfEditorGeometrySize("0.38 0.26 0.23"),
    redone,
  )
  assert_true(
    urdf_editor_edit_body(revised, save=true)
    is {
      "command": "update-visual-geometry",
      "geometry": { "size": "0.38 0.26 0.23", .. },
      ..
    },
  )
}

///|
test "geometry refresh leaves the editor session and the rest of the snapshot intact" {
  let model = init_model()
  let viewport = { ..model.snapshot.model_viewport, visual_geometries: 37, }
  let fresh = {
    ..model.snapshot,
    model_viewport: viewport,
    read_only: !model.snapshot.read_only,
  }
  let session = @urdf_editor.start_session(
    editor_test_box,
    selected_node_id="visual:torso:0",
  )
  let (_, updated) = update(_ => @rabbita.none, UrdfViewportLoaded(Ok(fresh)), {
    ..model,
    urdf_editor_session: Some(session),
  })
  assert_eq(updated.snapshot.model_viewport.visual_geometries, 37)
  assert_eq(updated.snapshot.read_only, model.snapshot.read_only)
  assert_true(updated.urdf_editor_session == Some(session))
}

///|
test "editor dimensions support fractional steps while visual indices stay whole" {
  let model = {
    ..init_model(),
    urdf_editor_geometry_radius: "0.035",
    urdf_editor_inertial_ixx: "0.000027",
  }
  let page = test_pure_component(model~, update=(_ : Msg, model) => model, view=(
    emit,
    model,
  ) => render_urdf_editor(emit, model))
  let html = render_test_dom(page)
  let step = (label : String) => {
    html.split_once(">" + label + "<").unwrap().1
    .split_once("</label>")
    .unwrap().0
  }
  assert_true(step("Radius").contains("step=\"0.001\""))
  assert_true(step("Ixx").contains("step=\"1e-6\""))
  assert_true(step("Visual Index").contains("step=\"1\""))
}
