///|
using @html {button, div, h1, h2, header, input, label, main_, p, section, span}

///|
using @rabbita {type Html}

///|
fn badge(label : String, tone : String) -> Html {
  span(class="badge \{tone}", label)
}

///|
fn metric(label : String, value : String) -> Html {
  div(class="metric", [
    span(class="metric-label", label),
    span(class="metric-value", value),
  ])
}

///|
fn key_value(label : String, value : String) -> Html {
  div(class="key-value", [
    span(class="key-label", label),
    span(class="key-text", value),
  ])
}

///|
fn compact_route(value : String) -> String {
  if value == "" {
    "-"
  } else {
    value
  }
}

///|
fn command_field(
  label_text : String,
  value : String,
  step : Int32,
  on_change : (String) -> @rabbita.Cmd,
) -> Html {
  label(class="command-field", [
    span(class="key-label", label_text),
    input(input_type=Number, value~, step~, on_input=on_change),
  ])
}

///|
fn text_field(
  label_text : String,
  value : String,
  on_change : (String) -> @rabbita.Cmd,
) -> Html {
  label(class="command-field", [
    span(class="key-label", label_text),
    input(input_type=Text, value~, on_input=on_change),
  ])
}

///|
fn plugin_schema_issue_class(
  issue : @urdf_editor.UrdfPluginSchemaIssue,
) -> String {
  match issue.severity {
    Error => "urdf-editor-issue error"
    Warning => "urdf-editor-issue warning"
    Info => "urdf-editor-issue"
  }
}

///|
fn plugin_schema_issue_rows(model : AppModel) -> Array[Html] {
  let rows : Array[Html] = []
  for issue in plugin_schema_issues_for_model(model) {
    rows.push(
      div(class=plugin_schema_issue_class(issue), [
        span(class="urdf-editor-node-detail", issue.parameter_name),
        span(class="urdf-editor-node-detail", issue.message),
      ]),
    )
  }
  rows
}

///|
fn plugin_parameter_name_display(
  parameter_schema : @urdf_editor.UrdfPluginParameterSchema,
) -> Html {
  div(class="plugin-parameter-name", [
    span(class="key-label", parameter_schema.label),
    span(class="key-text", parameter_schema.name),
    span(class="urdf-editor-node-detail", parameter_schema.value_kind),
  ])
}

///|
fn plugin_bool_button_class(value : String, target : String) -> String {
  let clean = value.trim()
  let active = if target == "true" {
    clean == "true" || clean == "1"
  } else {
    clean == "false" || clean == "0"
  }
  if active {
    "command-button active"
  } else {
    "command-button"
  }
}

///|
fn schema_plugin_parameter_value_field(
  dispatch : @rabbita.Emit[Msg],
  index : Int32,
  parameter_schema : @urdf_editor.UrdfPluginParameterSchema,
  value : String,
) -> Html {
  match parameter_schema.value_kind {
    "bool" =>
      div(class="plugin-bool-control", [
        span(class="key-label", "Value"),
        div(class="plugin-bool-options", [
          button(
            class=plugin_bool_button_class(value, "true"),
            type_="button",
            on_click=dispatch(
              UpdateUrdfEditorPluginParameterValueAt(index, "true"),
            ),
            "True",
          ),
          button(
            class=plugin_bool_button_class(value, "false"),
            type_="button",
            on_click=dispatch(
              UpdateUrdfEditorPluginParameterValueAt(index, "false"),
            ),
            "False",
          ),
        ]),
      ])
    "number" =>
      command_field("Value", value, 1, next => {
        dispatch(UpdateUrdfEditorPluginParameterValueAt(index, next))
      })
    _ =>
      text_field("Value", value, next => {
        dispatch(UpdateUrdfEditorPluginParameterValueAt(index, next))
      })
  }
}

///|
fn schema_plugin_parameter_row(
  dispatch : @rabbita.Emit[Msg],
  index : Int32,
  parameter : UrdfEditorPluginParameterForm,
  parameter_schema : @urdf_editor.UrdfPluginParameterSchema,
) -> Html {
  div(class="plugin-parameter-row", [
    plugin_parameter_name_display(parameter_schema),
    schema_plugin_parameter_value_field(
      dispatch,
      index,
      parameter_schema,
      parameter.value,
    ),
    button(
      class="command-button",
      type_="button",
      on_click=dispatch(RemoveUrdfEditorPluginParameter(index)),
      "Remove",
    ),
  ])
}

///|
fn missing_schema_plugin_parameter_row(
  dispatch : @rabbita.Emit[Msg],
  parameter_schema : @urdf_editor.UrdfPluginParameterSchema,
) -> Html {
  let default_label = if parameter_schema.default_value == "" {
    if parameter_schema.required {
      "required"
    } else {
      "optional"
    }
  } else {
    parameter_schema.default_value
  }
  div(class="plugin-parameter-row missing", [
    plugin_parameter_name_display(parameter_schema),
    key_value("Default", default_label),
    button(
      class="command-button",
      type_="button",
      on_click=dispatch(
        AddUrdfEditorPluginSchemaParameter(parameter_schema.name),
      ),
      "Add",
    ),
  ])
}

///|
fn generic_plugin_parameter_row(
  dispatch : @rabbita.Emit[Msg],
  index : Int32,
  parameter : UrdfEditorPluginParameterForm,
) -> Html {
  div(class="plugin-parameter-row", [
    text_field("Plugin Param", parameter.name, value => {
      dispatch(UpdateUrdfEditorPluginParameterNameAt(index, value))
    }),
    text_field("Plugin Value", parameter.value, value => {
      dispatch(UpdateUrdfEditorPluginParameterValueAt(index, value))
    }),
    button(
      class="command-button",
      type_="button",
      on_click=dispatch(RemoveUrdfEditorPluginParameter(index)),
      "Remove",
    ),
  ])
}

///|
fn push_schema_plugin_parameter_rows(
  rows : Array[Html],
  dispatch : @rabbita.Emit[Msg],
  schema : @urdf_editor.UrdfPluginSchema,
  parameters : Array[UrdfEditorPluginParameterForm],
) -> Unit {
  for parameter_schema in schema.parameters {
    match plugin_parameter_form_index(parameters, parameter_schema.name) {
      Some(index) =>
        rows.push(
          schema_plugin_parameter_row(
            dispatch,
            index,
            parameters[index],
            parameter_schema,
          ),
        )
      None =>
        rows.push(
          missing_schema_plugin_parameter_row(dispatch, parameter_schema),
        )
    }
  }
  for index in 0..<parameters.length() {
    let parameter = parameters[index]
    if !plugin_parameter_has_schema_name(schema, parameter.name) {
      rows.push(generic_plugin_parameter_row(dispatch, index, parameter))
    }
  }
}

///|
fn render_urdf_editor_plugin_parameters(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Html {
  let rows : Array[Html] = []
  let active_schema = active_plugin_schema(model)
  let schema_buttons : Array[Html] = []
  for schema in @urdf_editor.gazebo_plugin_schemas() {
    let active = schema.plugin_name == model.urdf_editor_plugin_name ||
      schema.plugin_filename == model.urdf_editor_plugin_filename
    schema_buttons.push(
      button(
        class=if active { "command-button active" } else { "command-button" },
        type_="button",
        on_click=dispatch(ApplyUrdfEditorPluginSchema(schema.schema_id)),
        schema.label,
      ),
    )
  }
  rows.push(div(class="plugin-schema-list", schema_buttons))
  for issue_row in plugin_schema_issue_rows(model) {
    rows.push(issue_row)
  }
  if model.urdf_editor_plugin_parameters.is_empty() {
    match active_schema {
      Some(schema) =>
        push_schema_plugin_parameter_rows(
          rows,
          dispatch,
          schema,
          plugin_parameters_from_single_fields(
            model.urdf_editor_plugin_parameter_name,
            model.urdf_editor_plugin_parameter_value,
          ),
        )
      None =>
        rows.push(
          div(class="plugin-parameter-row", [
            text_field(
              "Plugin Param",
              model.urdf_editor_plugin_parameter_name,
              value => dispatch(UpdateUrdfEditorPluginParameterName(value)),
            ),
            text_field(
              "Plugin Value",
              model.urdf_editor_plugin_parameter_value,
              value => dispatch(UpdateUrdfEditorPluginParameterValue(value)),
            ),
          ]),
        )
    }
  } else {
    match active_schema {
      Some(schema) =>
        push_schema_plugin_parameter_rows(
          rows,
          dispatch,
          schema,
          model.urdf_editor_plugin_parameters,
        )
      None =>
        for index in 0..<model.urdf_editor_plugin_parameters.length() {
          rows.push(
            generic_plugin_parameter_row(
              dispatch,
              index,
              model.urdf_editor_plugin_parameters[index],
            ),
          )
        }
    }
  }
  rows.push(
    button(
      class="command-button",
      type_="button",
      on_click=dispatch(AddUrdfEditorPluginParameter),
      "Add Plugin Param",
    ),
  )
  div(class="plugin-parameter-list", rows)
}

///|
fn panel(
  klass : String,
  eyebrow : String,
  title : String,
  chip : Html,
  body : Array[Html],
) -> Html {
  section(class="panel \{klass}", [
    div(class="panel-heading", [
      div([span(class="visually-hidden", eyebrow), h2(title)]),
      chip,
    ]),
    div(class="panel-body", body),
  ])
}

///|
fn pose_class(joint : @cockpit.CockpitViewportJoint) -> String {
  if !joint.mapped {
    "missing"
  } else if joint.limit_state == "below-limit" ||
    joint.limit_state == "above-limit" {
    "error"
  } else {
    match joint.error {
      Some(_) => "error"
      None =>
        if joint.position > 0.05 {
          "positive"
        } else if joint.position < -0.05 {
          "negative"
        } else {
          "neutral"
        }
    }
  }
}

///|
fn viewport_issue_rows(viewport : @cockpit.CockpitModelViewport) -> Array[Html] {
  let rows : Array[Html] = []
  for issue in viewport.issues {
    rows.push(p(class="viewport-issue", issue))
  }
  rows
}

///|
fn viewport_selection_class(
  model : AppModel,
  node_id : String,
  base_class : String,
) -> String {
  if node_id == urdf_editor_selected_node_id(model) {
    "\{base_class} viewport-select-row selected"
  } else {
    "\{base_class} viewport-select-row"
  }
}

///|
fn viewport_joint_rows(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  viewport : @cockpit.CockpitModelViewport,
) -> Array[Html] {
  let rows : Array[Html] = []
  for joint in viewport.joints {
    let target = @urdf_editor.viewport_joint_target(
      joint.name,
      joint.model_joint_type,
      joint.parent_link,
      joint.child_link,
      joint.limit_state,
    )
    rows.push(
      button(
        class=viewport_selection_class(
          model,
          target.node_id,
          "viewport-joint \{joint.role} \{joint.side} \{pose_class(joint)}",
        ),
        type_="button",
        on_click=dispatch(SelectUrdfEditorNode(target.node_id)),
        [
          span(class="viewport-joint-name", joint.name),
          span(
            class="viewport-joint-pose",
            "\{joint.model_joint_type} \{joint.parent_link}->\{joint.child_link} \{joint.limit_state}",
          ),
          span(class="viewport-joint-pose", "\{joint.position}"),
        ],
      ),
    )
  }
  rows
}

///|
fn viewport_link_rows(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  viewport : @cockpit.CockpitModelViewport,
) -> Array[Html] {
  let rows : Array[Html] = []
  for link in viewport.links {
    rows.push(
      button(
        class=viewport_selection_class(
          model,
          @urdf_editor.urdf_link_node_id(link.name),
          "viewport-link \{link.status}",
        ),
        type_="button",
        on_click=dispatch(
          SelectUrdfEditorNode(@urdf_editor.urdf_link_node_id(link.name)),
        ),
        [
          span(class="viewport-link-name", "\{link.depth} / \{link.name}"),
          span(
            class="viewport-link-parent",
            if link.parent_joint == "" {
              "root"
            } else {
              "\{link.parent_link} -> \{link.parent_joint}"
            },
          ),
          span(
            class="viewport-link-pose",
            "x \{link.x} y \{link.y} z \{link.z}",
          ),
          span(class="viewport-link-transform", link.transform),
        ],
      ),
    )
  }
  rows
}

///|
fn visual_size_text(visual : @cockpit.CockpitViewportVisual) -> String {
  if visual.size != "" {
    visual.size
  } else {
    match (visual.radius, visual.length) {
      (Some(radius), Some(length)) => "r \{radius} l \{length}"
      (Some(radius), None) => "r \{radius}"
      _ => visual.mesh_scale
    }
  }
}

///|
fn collision_size_text(collision : @cockpit.CockpitViewportCollision) -> String {
  if collision.size != "" {
    collision.size
  } else {
    match (collision.radius, collision.length) {
      (Some(radius), Some(length)) => "r \{radius} l \{length}"
      (Some(radius), None) => "r \{radius}"
      _ => collision.mesh_scale
    }
  }
}

///|
fn viewport_visual_rows(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  viewport : @cockpit.CockpitModelViewport,
) -> Array[Html] {
  let rows : Array[Html] = []
  for visual in viewport.visuals {
    let target = @urdf_editor.viewport_visual_target(
      visual.link_name,
      visual.index,
      visual.geometry_kind,
      visual.asset_status,
    )
    rows.push(
      button(
        class=viewport_selection_class(
          model,
          target.node_id,
          "viewport-link \{visual.asset_status}",
        ),
        type_="button",
        on_click=dispatch(SelectUrdfEditorNode(target.node_id)),
        [
          span(
            class="viewport-link-name",
            "\{visual.index} / \{visual.link_name}",
          ),
          span(
            class="viewport-link-parent",
            "\{visual.geometry_kind} \{visual.asset_status}",
          ),
          span(
            class="viewport-link-pose",
            if visual.mesh_filename == "" {
              visual_size_text(visual)
            } else {
              visual.mesh_filename
            },
          ),
          span(class="viewport-link-transform", visual.resolved_mesh_path),
        ],
      ),
    )
  }
  rows
}

///|
fn viewport_collision_rows(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  viewport : @cockpit.CockpitModelViewport,
) -> Array[Html] {
  let rows : Array[Html] = []
  for collision in viewport.collisions {
    let target = @urdf_editor.viewport_collision_target(
      collision.link_name,
      collision.index,
      collision.geometry_kind,
      collision.asset_status,
    )
    rows.push(
      button(
        class=viewport_selection_class(
          model,
          target.node_id,
          "viewport-link \{collision.asset_status}",
        ),
        type_="button",
        on_click=dispatch(SelectUrdfEditorNode(target.node_id)),
        [
          span(
            class="viewport-link-name",
            "\{collision.index} / \{collision.link_name}",
          ),
          span(
            class="viewport-link-parent",
            "\{collision.geometry_kind} collision \{collision.asset_status}",
          ),
          span(
            class="viewport-link-pose",
            if collision.mesh_filename == "" {
              collision_size_text(collision)
            } else {
              collision.mesh_filename
            },
          ),
          span(class="viewport-link-transform", collision.resolved_mesh_path),
        ],
      ),
    )
  }
  rows
}

///|
fn viewport_inertial_rows(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  viewport : @cockpit.CockpitModelViewport,
) -> Array[Html] {
  let rows : Array[Html] = []
  for inertial in viewport.inertials {
    let node_id = @urdf_editor.urdf_inertial_node_id(inertial.link_name)
    rows.push(
      button(
        class=viewport_selection_class(model, node_id, "viewport-link inertial"),
        type_="button",
        on_click=dispatch(SelectUrdfEditorNode(node_id)),
        [
          span(
            class="viewport-link-name",
            "\{inertial.index} / \{inertial.link_name}",
          ),
          span(class="viewport-link-parent", "inertial"),
          span(
            class="viewport-link-pose",
            match inertial.mass {
              Some(mass) => "mass \{mass}"
              None => "mass missing"
            },
          ),
          span(class="viewport-link-transform", "origin \{inertial.origin.xyz}"),
        ],
      ),
    )
  }
  rows
}

///|
fn viewport_visual_instance_rows(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  viewport : @cockpit.CockpitModelViewport,
) -> Array[Html] {
  let rows : Array[Html] = []
  for item in viewport.visual_instances {
    let target = @urdf_editor.viewport_visual_target(
      item.link_name,
      item.index,
      item.geometry_kind,
      item.link_status,
    )
    rows.push(
      button(
        class=viewport_selection_class(
          model,
          target.node_id,
          "viewport-link \{item.link_status}",
        ),
        type_="button",
        on_click=dispatch(SelectUrdfEditorNode(target.node_id)),
        [
          span(class="viewport-link-name", "\{item.index} / \{item.link_name}"),
          span(
            class="viewport-link-parent",
            "\{item.geometry_kind} \{item.link_status}",
          ),
          span(
            class="viewport-link-pose",
            "x \{item.x} y \{item.y} z \{item.z}",
          ),
          span(class="viewport-link-transform", "world visual instance"),
        ],
      ),
    )
  }
  rows
}

///|
fn render_viewport_body(viewport : @cockpit.CockpitModelViewport) -> Html {
  div(class="robot-viewport", [
    div(class="moonrobo-mesh-viewer", [
      div(class="mesh-viewer-status", "Loading mech"),
    ]),
    disclosure("Model details", [
      key_value("Source", viewport.source_path),
      key_value("Renderer", viewport.renderer),
      key_value("Root Link", viewport.root_link),
      div(class="metric-grid viewport-metrics", [
        metric(
          "Mapped",
          "\{viewport.mapped_joints}/\{viewport.declared_joints}",
        ),
        metric("URDF", "\{viewport.model_joints}/\{viewport.model_links}"),
        metric("Links", "\{viewport.simulated_links}/\{viewport.model_links}"),
        metric("Visuals", "\{viewport.visual_geometries}"),
        metric(
          "Meshes",
          "\{viewport.resolved_meshes}/\{viewport.mesh_geometries}",
        ),
        metric(
          "Model Map",
          "\{viewport.model_mapped_joints}/\{viewport.declared_joints}",
        ),
        metric("Telemetry", "\{viewport.telemetry_joints}"),
        metric("Issues", "\{viewport.issue_count}"),
      ]),
      div(class="viewport-issues", viewport_issue_rows(viewport)),
    ]),
  ])
}

///|
fn render_robot(snapshot : @cockpit.CockpitSnapshot) -> Html {
  let robot = snapshot.robot
  panel(
    "robot-panel",
    "RoboBook",
    robot.label,
    badge(ready_label(robot.ready), status_tone(ready_label(robot.ready))),
    [
      key_value("Robot ID", robot.robot_id),
      key_value("Platform", robot.platform),
      key_value("Model", robot.model_primary),
      key_value("Root", robot.root),
      div(class="metric-grid", [
        metric("Joints", "\{robot.joints}"),
        metric("Sensors", "\{robot.sensors}"),
        metric("Caps", "\{robot.capabilities}"),
      ]),
    ],
  )
}

///|
fn capability_rows(snapshot : @cockpit.CockpitSnapshot) -> Array[Html] {
  let rows : Array[Html] = []
  for item in snapshot.product_status.capabilities {
    rows.push(
      key_value(
        item.label,
        if item.ready {
          "ready"
        } else {
          "next: \{compact_route(item.next_route)}"
        },
      ),
    )
  }
  rows
}

///|
fn render_product_status(snapshot : @cockpit.CockpitSnapshot) -> Html {
  let status = snapshot.product_status
  panel(
    "product-status-panel",
    "MoonRobo Loop",
    "Physical Agent Progress",
    badge(status.status, if status.ready { "success" } else { "accent" }),
    [
      div(class="metric-grid", [
        metric("Complete", "\{status.completed_count}/\{status.total_count}"),
        metric("Progress", "\{status.percent}%"),
      ]),
      disclosure("Capability details", [
        key_value("Next", compact_route(status.next_route)),
        key_value("Message", status.message),
      ]),
      div(class="capability-list", capability_rows(snapshot)),
    ],
  )
}

///|
fn urdf_import_button_label(model : AppModel) -> String {
  if model.importing_urdf_model {
    "Importing..."
  } else {
    "Import URDF"
  }
}

///|
fn render_urdf_import(dispatch : @rabbita.Emit[Msg], model : AppModel) -> Html {
  let latest_rows = match model.latest_urdf_import {
    Some(result) =>
      [
        key_value("Imported Model", result.model_primary),
        key_value("Imported Robot", result.robot_name),
        key_value("Imported Meshes", "\{result.mesh_count}"),
      ]
    None => []
  }
  div(
    class="urdf-import",
    [
      div(class="urdf-import-row", [
        text_field("URDF Source", model.urdf_import_source, value => {
          dispatch(UpdateUrdfImportSource(value))
        }),
        button(
          class="command-button primary",
          type_="button",
          disabled=model.importing_urdf_model || model.loading,
          on_click=dispatch(ImportUrdfModel),
          urdf_import_button_label(model),
        ),
      ]),
      p(class="detail-copy intent-status", model.urdf_import_status),
      ..latest_rows,
    ],
  )
}

///|
fn urdf_editor_refresh_button_label(model : AppModel) -> String {
  if model.loading_urdf_editor_document {
    "Loading..."
  } else {
    "Refresh Document"
  }
}

///|
fn urdf_editor_preview_button_label(model : AppModel) -> String {
  if model.submitting_urdf_editor_edit {
    "Submitting..."
  } else {
    "Preview Edit"
  }
}

///|
fn urdf_editor_save_button_label(model : AppModel) -> String {
  if model.submitting_urdf_editor_edit {
    "Saving..."
  } else {
    "Save Edit"
  }
}

///|
fn urdf_editor_save_session_button_label(model : AppModel) -> String {
  if model.submitting_urdf_editor_edit {
    "Saving..."
  } else if urdf_editor_session_save_blocked(model) {
    "Save Blocked"
  } else {
    "Save Session"
  }
}

///|
fn urdf_editor_revert_button_label(model : AppModel) -> String {
  if model.reverting_urdf_editor_edit {
    "Reverting..."
  } else {
    "Revert Latest"
  }
}

///|
fn urdf_editor_history_button_label(model : AppModel) -> String {
  if model.loading_urdf_editor_history {
    "Loading History..."
  } else {
    "Refresh History"
  }
}

///|
fn issue_severity_text(severity : @urdf_editor.UrdfEditorSeverity) -> String {
  match severity {
    @urdf_editor.Info => "info"
    @urdf_editor.Warning => "warning"
    @urdf_editor.Error => "error"
  }
}

///|
fn urdf_editor_issue_rows(
  issues : Array[@urdf_editor.UrdfEditorIssue],
) -> Array[Html] {
  let rows : Array[Html] = []
  let mut count = 0
  for issue in issues {
    if count < 6 {
      rows.push(
        div(class="urdf-editor-issue \{issue_severity_text(issue.severity)}", [
          span(class="urdf-editor-node-name", issue.code),
          span(class="urdf-editor-node-detail", issue.node_id),
          span(class="urdf-editor-node-detail", issue.message),
        ]),
      )
      count += 1
    }
  }
  rows
}

///|
fn urdf_editor_selected_node_id(model : AppModel) -> String {
  if model.urdf_editor_selected_node_id == "" {
    "robot"
  } else {
    model.urdf_editor_selected_node_id
  }
}

///|
fn urdf_editor_session_can_undo(model : AppModel) -> Bool {
  match model.urdf_editor_session {
    Some(session) => session.can_undo
    None => false
  }
}

///|
fn urdf_editor_session_can_redo(model : AppModel) -> Bool {
  match model.urdf_editor_session {
    Some(session) => session.can_redo
    None => false
  }
}

///|
fn urdf_editor_session_dirty(model : AppModel) -> Bool {
  match model.urdf_editor_session {
    Some(session) => session.dirty
    None => false
  }
}

///|
fn urdf_editor_active_issues(
  model : AppModel,
) -> Array[@urdf_editor.UrdfEditorIssue] {
  match model.urdf_editor_session {
    Some(session) => @urdf_editor.session_document(session).issues
    None =>
      match model.latest_urdf_editor_document {
        Some(result) => result.document.issues
        None => []
      }
  }
}

///|
fn urdf_editor_session_blocking_count(model : AppModel) -> Int32 {
  let mut count = 0
  for issue in urdf_editor_active_issues(model) {
    if issue.severity == @urdf_editor.Error {
      count += 1
    }
  }
  count
}

///|
fn urdf_editor_session_advisory_count(model : AppModel) -> Int32 {
  let mut count = 0
  for issue in urdf_editor_active_issues(model) {
    match issue.severity {
      @urdf_editor.Error => ()
      _ => count += 1
    }
  }
  count
}

///|
fn urdf_editor_session_save_blocked(model : AppModel) -> Bool {
  urdf_editor_session_dirty(model) &&
  urdf_editor_session_blocking_count(model) > 0
}

///|
fn urdf_editor_component_row_class(
  model : AppModel,
  row : @urdf_editor.UrdfEditorComponentRow,
) -> String {
  let selected = if row.node_id == urdf_editor_selected_node_id(model) {
    " selected"
  } else {
    ""
  }
  let issue = if row.issue_count > 0 { " warning" } else { "" }
  "urdf-editor-tree-row \{row.kind}\{selected}\{issue}"
}

///|
fn urdf_editor_component_rows(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  rows : Array[@urdf_editor.UrdfEditorComponentRow],
) -> Array[Html] {
  let items : Array[Html] = []
  for row in rows {
    items.push(
      button(
        class=urdf_editor_component_row_class(model, row),
        type_="button",
        on_click=dispatch(SelectUrdfEditorNode(row.node_id)),
        "\{row.kind}: \{row.label}  \{row.detail}",
      ),
    )
  }
  items
}

///|
fn urdf_editor_command_button_class(
  model : AppModel,
  command : String,
) -> String {
  if model.urdf_editor_command == command {
    "urdf-editor-command-button active"
  } else {
    "urdf-editor-command-button"
  }
}

///|
fn urdf_editor_command_buttons(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  commands : Array[String],
) -> Array[Html] {
  let buttons : Array[Html] = []
  for command in commands {
    buttons.push(
      button(
        class=urdf_editor_command_button_class(model, command),
        type_="button",
        on_click=dispatch(UpdateUrdfEditorCommand(command)),
        command,
      ),
    )
  }
  buttons
}

///|
fn urdf_editor_field_rows(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  fields : Array[@urdf_editor.UrdfEditorField],
) -> Array[Html] {
  let rows : Array[Html] = []
  for item in fields {
    rows.push(
      div(
        class=if item.editable {
          "urdf-editor-field editable"
        } else {
          "urdf-editor-field"
        },
        [
          span(class="key-label", item.name),
          span(class="key-text", compact_route(item.value)),
          if item.command == "" {
            span(class="urdf-editor-command-chip", "")
          } else {
            button(
              class=urdf_editor_command_button_class(model, item.command),
              type_="button",
              on_click=dispatch(UpdateUrdfEditorCommand(item.command)),
              item.command,
            )
          },
        ],
      ),
    )
  }
  rows
}

///|
fn urdf_editor_history_rows(
  history : Array[@urdf_editor.UrdfEditorHistoryEntry],
) -> Array[Html] {
  let rows : Array[Html] = []
  for item in history {
    rows.push(
      div(
        class=if item.current {
          "urdf-editor-history-row current"
        } else {
          "urdf-editor-history-row"
        },
        [
          span(class="urdf-editor-node-name", "\{item.lane} \{item.index}"),
          span(class="urdf-editor-node-detail", item.selected_node_id),
          span(
            class="urdf-editor-node-detail",
            "\{item.byte_count} bytes / \{item.line_count} lines",
          ),
          span(
            class=if item.changed_from_baseline {
              "urdf-editor-change-state dirty"
            } else {
              "urdf-editor-change-state"
            },
            if item.changed_from_baseline {
              "changed"
            } else {
              "baseline"
            },
          ),
          span(class="urdf-editor-node-detail", item.diff_summary),
        ],
      ),
    )
  }
  rows
}

///|
fn urdf_editor_diff_hunk_rows(
  diff : @urdf_editor.UrdfEditorSourceDiff,
) -> Array[Html] {
  let rows : Array[Html] = []
  let mut index = 1
  for hunk in diff.hunks {
    rows.push(
      div(class="urdf-editor-diff-card", [
        div(class="urdf-editor-diff-title", [
          span(class="urdf-editor-node-name", "Hunk \{index}"),
          span(
            class="urdf-editor-node-detail",
            "before line \{hunk.before_start_line} -> after line \{hunk.after_start_line}",
          ),
        ]),
        div(class="urdf-editor-diff-grid", [
          div(class="urdf-editor-diff-block", [
            span(class="key-label", "Before"),
            div(class="urdf-editor-source-snippet", hunk.before_text),
          ]),
          div(class="urdf-editor-diff-block", [
            span(class="key-label", "After"),
            div(class="urdf-editor-source-snippet", hunk.after_text),
          ]),
        ]),
      ]),
    )
    index += 1
  }
  rows
}

///|
fn render_urdf_editor_session(session : @urdf_editor.UrdfEditorSession) -> Html {
  div(
    class="urdf-editor-node-list",
    [
      p(class="detail-copy", "Source Diff"),
      div(class="urdf-editor-review-summary", [
        key_value("Changed", "\{session.diff.changed}"),
        key_value("Hunks", "\{session.diff.hunks.length()}"),
        key_value(
          "Bytes",
          "\{session.diff.before_bytes} -> \{session.diff.after_bytes}",
        ),
        key_value(
          "Lines",
          "\{session.diff.before_lines} -> \{session.diff.after_lines}",
        ),
        key_value("First Line", "\{session.diff.first_changed_line}"),
      ]),
      key_value("Summary", session.diff.summary),
      ..if session.diff.hunks.is_empty() {
        [p(class="detail-copy", "No source changes")]
      } else {
        urdf_editor_diff_hunk_rows(session.diff)
      },
      p(class="detail-copy", "History"),
      ..urdf_editor_history_rows(session.history),
    ],
  )
}

///|
fn urdf_editor_saved_receipt_rows(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  receipts : Array[UrdfEditorEditReceiptResult],
) -> Array[Html] {
  let rows : Array[Html] = []
  for receipt in receipts {
    rows.push(
      div(class="urdf-editor-saved-receipt", [
        div(class="urdf-editor-diff-title", [
          span(
            class="urdf-editor-node-name",
            "\{receipt.command} -> \{receipt.target}",
          ),
          span(
            class=if receipt.status == "ready" {
              "urdf-editor-change-state dirty"
            } else {
              "urdf-editor-change-state"
            },
            receipt.status,
          ),
        ]),
        span(class="urdf-editor-node-detail", receipt.edit_id),
        span(class="urdf-editor-node-detail", receipt.diff_summary),
        div(class="urdf-editor-review-summary", [
          key_value("Changed", "\{receipt.changed}"),
          key_value("Issues", "\{receipt.issue_count}"),
          key_value("Before", compact_route(receipt.before_source_path)),
          key_value("After", compact_route(receipt.after_source_path)),
        ]),
        div(class="urdf-editor-receipt-actions", [
          button(
            class="command-button",
            type_="button",
            disabled=model.loading_urdf_editor_compare || model.loading,
            on_click=dispatch(
              CompareUrdfEditorReceipt(receipt.edit_id, "receipt"),
            ),
            "Review Diff",
          ),
          button(
            class="command-button",
            type_="button",
            disabled=model.loading_urdf_editor_compare || model.loading,
            on_click=dispatch(
              CompareUrdfEditorReceipt(receipt.edit_id, "current-before"),
            ),
            "Current vs Before",
          ),
          button(
            class="command-button",
            type_="button",
            disabled=model.loading_urdf_editor_compare || model.loading,
            on_click=dispatch(
              CompareUrdfEditorReceipt(receipt.edit_id, "current-after"),
            ),
            "Current vs After",
          ),
          button(
            class="command-button",
            type_="button",
            disabled=model.reverting_urdf_editor_edit || model.loading,
            on_click=dispatch(
              RestoreUrdfEditorReceipt(receipt.edit_id, "before"),
            ),
            "Restore Before",
          ),
          button(
            class="command-button",
            type_="button",
            disabled=model.reverting_urdf_editor_edit || model.loading,
            on_click=dispatch(
              RestoreUrdfEditorReceipt(receipt.edit_id, "after"),
            ),
            "Restore After",
          ),
        ]),
      ]),
    )
  }
  rows
}

///|
fn render_urdf_editor_saved_history(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Html {
  match model.latest_urdf_editor_history {
    Some(history) =>
      div(
        class="urdf-editor-node-list",
        [
          p(class="detail-copy", "Saved Edit History"),
          key_value("Active Model", history.model_primary),
          key_value("Saved Receipts", "\{history.receipt_count}"),
          ..if history.receipts.is_empty() {
            [p(class="detail-copy", "No saved URDF edit receipts")]
          } else {
            urdf_editor_saved_receipt_rows(dispatch, model, history.receipts)
          },
        ],
      )
    None =>
      div(class="urdf-editor-node-list", [
        p(class="detail-copy", "Saved Edit History"),
        p(class="detail-copy", "No saved URDF edit history loaded"),
      ])
  }
}

///|
fn render_urdf_editor_compare_sources(detail : UrdfEditorCompareResult) -> Html {
  div(class="urdf-editor-node-list", [
    p(class="detail-copy", "Full Source"),
    div(class="urdf-editor-diff-grid", [
      div(class="urdf-editor-diff-block", [
        span(class="key-label", detail.left_label),
        div(class="urdf-editor-source-snippet", detail.left_source),
      ]),
      div(class="urdf-editor-diff-block", [
        span(class="key-label", detail.right_label),
        div(class="urdf-editor-source-snippet", detail.right_source),
      ]),
    ]),
  ])
}

///|
fn render_urdf_editor_compare_detail(model : AppModel) -> Html {
  match model.latest_urdf_editor_compare {
    Some(detail) =>
      div(
        class="urdf-editor-session-review",
        [
          p(class="detail-copy", "Receipt Diff Detail"),
          div(class="urdf-editor-review-summary", [
            key_value("Edit", detail.receipt.edit_id),
            key_value("Command", detail.receipt.command),
            key_value("Target", detail.receipt.target),
            key_value("Status", detail.receipt.status),
            key_value("Compare Mode", detail.compare_mode),
            key_value(
              detail.left_label,
              "\{detail.before_document.links.length()} links, \{detail.before_document.joints.length()} joints",
            ),
            key_value(
              detail.right_label,
              "\{detail.after_document.links.length()} links, \{detail.after_document.joints.length()} joints",
            ),
            key_value(
              "Bytes",
              "\{detail.diff.before_bytes} -> \{detail.diff.after_bytes}",
            ),
            key_value(
              "Lines",
              "\{detail.diff.before_lines} -> \{detail.diff.after_lines}",
            ),
          ]),
          key_value("Summary", detail.diff.summary),
          ..if detail.diff.hunks.is_empty() {
            [p(class="detail-copy", "No source changes in this receipt")]
          } else {
            urdf_editor_diff_hunk_rows(detail.diff)
          },
          render_urdf_editor_compare_sources(detail),
        ],
      )
    None =>
      div(class="urdf-editor-node-list", [
        p(class="detail-copy", "Receipt Diff Detail"),
        p(
          class="detail-copy",
          if model.loading_urdf_editor_compare {
            "Loading saved URDF receipt diff"
          } else {
            "No saved receipt diff loaded"
          },
        ),
      ])
  }
}

///|
fn render_urdf_editor_inspector(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  document : @urdf_editor.UrdfDocument,
) -> Html {
  match
    @urdf_editor.select_component(document, urdf_editor_selected_node_id(model)) {
    Some(detail) =>
      div(class="urdf-editor-inspector", [
        key_value("Selected", "\{detail.kind}: \{detail.label}"),
        p(class="detail-copy", detail.summary),
        div(
          class="urdf-editor-field-list",
          urdf_editor_field_rows(dispatch, model, detail.fields),
        ),
        div(class="urdf-editor-node-list", [
          p(class="detail-copy", "Supported Commands"),
          if detail.commands.is_empty() {
            p(class="detail-copy", "No source edit command yet")
          } else {
            div(
              class="urdf-editor-command-actions",
              urdf_editor_command_buttons(dispatch, model, detail.commands),
            )
          },
        ]),
        div(
          class="urdf-editor-node-list",
          [
            p(class="detail-copy", "Selection Diagnostics"),
            ..if detail.issues.is_empty() {
              [p(class="detail-copy", "No selection diagnostics")]
            } else {
              urdf_editor_issue_rows(detail.issues)
            },
          ],
        ),
      ])
    None =>
      div(class="urdf-editor-inspector", [
        p(class="detail-copy", "Select a URDF component."),
      ])
  }
}

///|
fn render_urdf_editor_document(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Array[Html] {
  match model.latest_urdf_editor_document {
    Some(result) => {
      let document = result.document
      [
        div(class="metric-grid urdf-editor-metrics", [
          metric("Links", "\{document.links.length()}"),
          metric("Joints", "\{document.joints.length()}"),
          metric("Visuals", "\{document.visuals.length()}"),
          metric("Collisions", "\{document.collisions.length()}"),
          metric("Inertials", "\{document.inertials.length()}"),
          metric("Materials", "\{document.materials.length()}"),
        ]),
        key_value("Active Model", result.model_primary),
        key_value("Robot Name", compact_route(document.robot_name)),
        key_value("Session Selection", result.session.selected_node_id),
        key_value("Session Dirty", "\{result.session.dirty}"),
        key_value(
          "Save Gate",
          if urdf_editor_session_save_blocked(model) {
            "blocked"
          } else {
            "clear"
          },
        ),
        key_value("Blocking", "\{urdf_editor_session_blocking_count(model)}"),
        key_value("Advisory", "\{urdf_editor_session_advisory_count(model)}"),
        key_value(
          "Session History",
          "undo \{result.session.past_count} redo \{result.session.future_count}",
        ),
        div(class="urdf-editor-selection-grid", [
          div(
            class="urdf-editor-tree",
            [
              p(class="detail-copy", "Model Tree"),
              ..urdf_editor_component_rows(dispatch, model, result.components),
            ],
          ),
          render_urdf_editor_inspector(dispatch, model, document),
        ]),
        render_urdf_editor_session(result.session),
        div(
          class="urdf-editor-node-list",
          [
            p(class="detail-copy", "Diagnostics"),
            ..if document.issues.is_empty() {
              [p(class="detail-copy", "No document diagnostics")]
            } else {
              urdf_editor_issue_rows(document.issues)
            },
          ],
        ),
      ]
    }
    None => [p(class="detail-copy", "Load the active RoboBook URDF document.")]
  }
}

///|
fn render_urdf_editor_result(model : AppModel) -> Array[Html] {
  match model.latest_urdf_editor_edit {
    Some(result) => {
      let receipt = match result.receipt {
        Some(value) =>
          [
            key_value("Receipt", value.receipt_path),
            key_value("Before Digest", value.before_digest),
            key_value("After Digest", value.after_digest),
            key_value("Diff", value.diff_summary),
            key_value("Before Source", value.before_source_path),
            key_value("After Source", value.after_source_path),
          ]
        None => []
      }
      let revert = match model.latest_urdf_editor_revert {
        Some(value) =>
          [
            key_value("Latest Revert", value.message),
            key_value("Restored Source", value.source_path),
            key_value("Revert Before", value.before_digest),
            key_value("Revert After", value.after_digest),
          ]
        None => []
      }
      [
        key_value("Latest Edit", result.edit.command),
        key_value("Target", result.edit.target),
        key_value("Changed", "\{result.edit.changed}"),
        key_value("Persisted", "\{result.persisted}"),
        key_value("Session Selection", result.session.selected_node_id),
        key_value(
          "Session Undo/Redo",
          "\{result.session.can_undo} / \{result.session.can_redo}",
        ),
        p(class="detail-copy intent-status", result.edit.message),
        div(
          class="urdf-editor-node-list",
          [
            p(class="detail-copy", "Edit Diagnostics"),
            ..if result.edit.issues.is_empty() {
              [p(class="detail-copy", "No edit diagnostics")]
            } else {
              urdf_editor_issue_rows(result.edit.issues)
            },
          ],
        ),
        ..receipt,
        ..revert,
      ]
    }
    None =>
      match model.latest_urdf_editor_revert {
        Some(value) =>
          [
            key_value("Latest Revert", value.message),
            key_value("Restored Source", value.source_path),
            key_value("Revert Before", value.before_digest),
            key_value("Revert After", value.after_digest),
          ]
        None => []
      }
  }
}

///|
fn render_urdf_editor(dispatch : @rabbita.Emit[Msg], model : AppModel) -> Html {
  div(
    class="urdf-editor-lane",
    [
      div(class="urdf-editor-actions", [
        button(
          class="command-button",
          type_="button",
          disabled=model.loading_urdf_editor_document || model.loading,
          on_click=dispatch(RefreshUrdfEditorDocument),
          urdf_editor_refresh_button_label(model),
        ),
        button(
          class="command-button",
          type_="button",
          disabled=model.submitting_urdf_editor_edit || model.loading,
          on_click=dispatch(PreviewUrdfEditorEdit),
          urdf_editor_preview_button_label(model),
        ),
        button(
          class="command-button primary",
          type_="button",
          disabled=model.submitting_urdf_editor_edit || model.loading,
          on_click=dispatch(SaveUrdfEditorEdit),
          urdf_editor_save_button_label(model),
        ),
        button(
          class="command-button primary",
          type_="button",
          disabled=model.submitting_urdf_editor_edit ||
            model.loading ||
            !urdf_editor_session_dirty(model) ||
            urdf_editor_session_save_blocked(model),
          on_click=dispatch(SaveUrdfEditorSession),
          urdf_editor_save_session_button_label(model),
        ),
        button(
          class="command-button",
          type_="button",
          disabled=model.submitting_urdf_editor_edit ||
            model.loading ||
            !urdf_editor_session_can_undo(model),
          on_click=dispatch(UndoUrdfEditorSession),
          "Undo",
        ),
        button(
          class="command-button",
          type_="button",
          disabled=model.submitting_urdf_editor_edit ||
            model.loading ||
            !urdf_editor_session_can_redo(model),
          on_click=dispatch(RedoUrdfEditorSession),
          "Redo",
        ),
        button(
          class="command-button",
          type_="button",
          disabled=model.reverting_urdf_editor_edit || model.loading,
          on_click=dispatch(RevertUrdfEditorEdit),
          urdf_editor_revert_button_label(model),
        ),
        button(
          class="command-button",
          type_="button",
          disabled=model.loading_urdf_editor_history || model.loading,
          on_click=dispatch(RefreshUrdfEditorHistory),
          urdf_editor_history_button_label(model),
        ),
      ]),
      p(class="detail-copy intent-status", model.urdf_editor_status),
      disclosure("Command parameters", [
        div(class="urdf-editor-form", [
          text_field("Command", model.urdf_editor_command, value => {
            dispatch(UpdateUrdfEditorCommand(value))
          }),
          text_field("Joint", model.urdf_editor_joint_name, value => {
            dispatch(UpdateUrdfEditorJointName(value))
          }),
          text_field("Joint Type", model.urdf_editor_joint_type, value => {
            dispatch(UpdateUrdfEditorJointType(value))
          }),
          text_field("Link", model.urdf_editor_link_name, value => {
            dispatch(UpdateUrdfEditorLinkName(value))
          }),
          text_field("Child Link", model.urdf_editor_child_link_name, value => {
            dispatch(UpdateUrdfEditorChildLinkName(value))
          }),
          text_field("New Name", model.urdf_editor_new_name, value => {
            dispatch(UpdateUrdfEditorNewName(value))
          }),
          command_field("Visual Index", model.urdf_editor_visual_index, 1, value => {
            dispatch(UpdateUrdfEditorVisualIndex(value))
          }),
          command_field(
            "Collision Index",
            model.urdf_editor_collision_index,
            1,
            value => dispatch(UpdateUrdfEditorCollisionIndex(value)),
          ),
          text_field("XYZ", model.urdf_editor_xyz, value => {
            dispatch(UpdateUrdfEditorXyz(value))
          }),
          text_field("RPY", model.urdf_editor_rpy, value => {
            dispatch(UpdateUrdfEditorRpy(value))
          }),
          text_field("Axis XYZ", model.urdf_editor_axis_xyz, value => {
            dispatch(UpdateUrdfEditorAxisXyz(value))
          }),
          command_field("Lower", model.urdf_editor_limit_lower, 1, value => {
            dispatch(UpdateUrdfEditorLimitLower(value))
          }),
          command_field("Upper", model.urdf_editor_limit_upper, 1, value => {
            dispatch(UpdateUrdfEditorLimitUpper(value))
          }),
          command_field("Effort", model.urdf_editor_limit_effort, 1, value => {
            dispatch(UpdateUrdfEditorLimitEffort(value))
          }),
          command_field("Velocity", model.urdf_editor_limit_velocity, 1, value => {
            dispatch(UpdateUrdfEditorLimitVelocity(value))
          }),
          command_field("Damping", model.urdf_editor_dynamics_damping, 1, value => {
            dispatch(UpdateUrdfEditorDynamicsDamping(value))
          }),
          command_field("Friction", model.urdf_editor_dynamics_friction, 1, value => {
            dispatch(UpdateUrdfEditorDynamicsFriction(value))
          }),
          text_field("Mimic Joint", model.urdf_editor_mimic_joint, value => {
            dispatch(UpdateUrdfEditorMimicJoint(value))
          }),
          command_field("Mimic Mult", model.urdf_editor_mimic_multiplier, 1, value => {
            dispatch(UpdateUrdfEditorMimicMultiplier(value))
          }),
          command_field("Mimic Offset", model.urdf_editor_mimic_offset, 1, value => {
            dispatch(UpdateUrdfEditorMimicOffset(value))
          }),
          command_field("Cal Rising", model.urdf_editor_calibration_rising, 1, value => {
            dispatch(UpdateUrdfEditorCalibrationRising(value))
          }),
          command_field(
            "Cal Falling",
            model.urdf_editor_calibration_falling,
            1,
            value => dispatch(UpdateUrdfEditorCalibrationFalling(value)),
          ),
          command_field("Soft Lower", model.urdf_editor_safety_soft_lower, 1, value => {
            dispatch(UpdateUrdfEditorSafetySoftLower(value))
          }),
          command_field("Soft Upper", model.urdf_editor_safety_soft_upper, 1, value => {
            dispatch(UpdateUrdfEditorSafetySoftUpper(value))
          }),
          command_field("K Position", model.urdf_editor_safety_k_position, 1, value => {
            dispatch(UpdateUrdfEditorSafetyKPosition(value))
          }),
          command_field("K Velocity", model.urdf_editor_safety_k_velocity, 1, value => {
            dispatch(UpdateUrdfEditorSafetyKVelocity(value))
          }),
          command_field("Mass", model.urdf_editor_inertial_mass, 1, value => {
            dispatch(UpdateUrdfEditorInertialMass(value))
          }),
          command_field("Ixx", model.urdf_editor_inertial_ixx, 1, value => {
            dispatch(UpdateUrdfEditorInertialIxx(value))
          }),
          command_field("Ixy", model.urdf_editor_inertial_ixy, 1, value => {
            dispatch(UpdateUrdfEditorInertialIxy(value))
          }),
          command_field("Ixz", model.urdf_editor_inertial_ixz, 1, value => {
            dispatch(UpdateUrdfEditorInertialIxz(value))
          }),
          command_field("Iyy", model.urdf_editor_inertial_iyy, 1, value => {
            dispatch(UpdateUrdfEditorInertialIyy(value))
          }),
          command_field("Iyz", model.urdf_editor_inertial_iyz, 1, value => {
            dispatch(UpdateUrdfEditorInertialIyz(value))
          }),
          command_field("Izz", model.urdf_editor_inertial_izz, 1, value => {
            dispatch(UpdateUrdfEditorInertialIzz(value))
          }),
          text_field("Material RGBA", model.urdf_editor_material_color_rgba, value => {
            dispatch(UpdateUrdfEditorMaterialColorRgba(value))
          }),
          text_field("Material Texture", model.urdf_editor_material_texture, value => {
            dispatch(UpdateUrdfEditorMaterialTexture(value))
          }),
          text_field("Geometry", model.urdf_editor_geometry_kind, value => {
            dispatch(UpdateUrdfEditorGeometryKind(value))
          }),
          text_field("Mesh", model.urdf_editor_mesh_filename, value => {
            dispatch(UpdateUrdfEditorMeshFilename(value))
          }),
          text_field("Mesh Scale", model.urdf_editor_mesh_scale, value => {
            dispatch(UpdateUrdfEditorMeshScale(value))
          }),
          text_field("Size", model.urdf_editor_geometry_size, value => {
            dispatch(UpdateUrdfEditorGeometrySize(value))
          }),
          command_field("Radius", model.urdf_editor_geometry_radius, 1, value => {
            dispatch(UpdateUrdfEditorGeometryRadius(value))
          }),
          command_field("Length", model.urdf_editor_geometry_length, 1, value => {
            dispatch(UpdateUrdfEditorGeometryLength(value))
          }),
          text_field(
            "Extension Source",
            model.urdf_editor_extension_raw_source,
            value => dispatch(UpdateUrdfEditorExtensionRawSource(value)),
          ),
          text_field("Extension Attr", model.urdf_editor_extension_attr_name, value => {
            dispatch(UpdateUrdfEditorExtensionAttrName(value))
          }),
          text_field("Attr Value", model.urdf_editor_extension_attr_value, value => {
            dispatch(UpdateUrdfEditorExtensionAttrValue(value))
          }),
          text_field("Transmission Type", model.urdf_editor_transmission_type, value => {
            dispatch(UpdateUrdfEditorTransmissionType(value))
          }),
          text_field(
            "Transmission Joint",
            model.urdf_editor_transmission_joint,
            value => dispatch(UpdateUrdfEditorTransmissionJoint(value)),
          ),
          text_field(
            "Transmission Actuator",
            model.urdf_editor_transmission_actuator,
            value => dispatch(UpdateUrdfEditorTransmissionActuator(value)),
          ),
          command_field(
            "Mechanical Reduction",
            model.urdf_editor_transmission_mechanical_reduction,
            1,
            value => {
              dispatch(UpdateUrdfEditorTransmissionMechanicalReduction(value))
            },
          ),
          text_field("Plugin Name", model.urdf_editor_plugin_name, value => {
            dispatch(UpdateUrdfEditorPluginName(value))
          }),
          text_field("Plugin Filename", model.urdf_editor_plugin_filename, value => {
            dispatch(UpdateUrdfEditorPluginFilename(value))
          }),
          render_urdf_editor_plugin_parameters(dispatch, model),
        ]),
      ]),
      ..render_urdf_editor_document(dispatch, model),
      render_urdf_editor_saved_history(dispatch, model),
      render_urdf_editor_compare_detail(model),
      ..render_urdf_editor_result(model),
    ],
  )
}

///|
fn render_twin(model : AppModel) -> Html {
  let snapshot = model.snapshot
  let viewport = snapshot.model_viewport
  panel(
    "twin-panel",
    "URDF Viewport",
    "Robot preview",
    if model.last_source == "sample fallback" || sample_frame(snapshot) {
      badge("Preview", "neutral")
    } else {
      badge(viewport.status, status_tone(viewport.status))
    },
    [render_viewport_body(viewport)],
  )
}

///|
fn render_model_workspace(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Html {
  let viewport = model.snapshot.model_viewport
  panel(
    "model-workspace-panel",
    "Robot Model",
    "URDF Workspace",
    badge(viewport.status, status_tone(viewport.status)),
    [
      disclosure("Import model", [render_urdf_import(dispatch, model)]),
      render_urdf_editor(dispatch, model),
      disclosure("Geometry details", [
        div(class="model-inspector-grid", [
          div(class="model-inspector-group", [
            span(class="model-inspector-title", "Joints"),
            div(
              class="joint-strip viewport-joints",
              viewport_joint_rows(dispatch, model, viewport),
            ),
          ]),
          div(class="model-inspector-group", [
            span(class="model-inspector-title", "Links"),
            div(
              class="viewport-links",
              viewport_link_rows(dispatch, model, viewport),
            ),
          ]),
          div(class="model-inspector-group", [
            span(class="model-inspector-title", "Visual Geometry"),
            div(
              class="viewport-links",
              viewport_visual_rows(dispatch, model, viewport),
            ),
          ]),
          div(class="model-inspector-group", [
            span(class="model-inspector-title", "Collision Geometry"),
            div(
              class="viewport-links",
              viewport_collision_rows(dispatch, model, viewport),
            ),
          ]),
          div(class="model-inspector-group", [
            span(class="model-inspector-title", "Inertials"),
            div(
              class="viewport-links",
              viewport_inertial_rows(dispatch, model, viewport),
            ),
          ]),
          div(class="model-inspector-group", [
            span(class="model-inspector-title", "World Instances"),
            div(
              class="viewport-links",
              viewport_visual_instance_rows(dispatch, model, viewport),
            ),
          ]),
        ]),
      ]),
    ],
  )
}

///|
fn runtime_launch_button_label(model : AppModel) -> String {
  if model.preparing_runtime_launch {
    "Preparing..."
  } else {
    "Prepare Launch"
  }
}

///|
fn runtime_start_button_label(model : AppModel) -> String {
  if model.starting_runtime {
    "Starting..."
  } else {
    "Start Runtime"
  }
}

///|
fn runtime_stop_button_label(model : AppModel) -> String {
  if model.stopping_runtime {
    "Stopping..."
  } else {
    "Stop Runtime"
  }
}

///|
fn runtime_emergency_stop_button_label(model : AppModel) -> String {
  if model.stopping_emergency {
    "Stopping Now..."
  } else {
    "Emergency Stop"
  }
}

///|
fn platform_bootstrap_button_label(model : AppModel) -> String {
  if model.bootstrapping_platform {
    "Bootstrapping..."
  } else {
    "Bootstrap Platform"
  }
}

///|
fn platform_runtime_proof_button_label(model : AppModel) -> String {
  if model.proving_runtime {
    "Proving..."
  } else {
    "Prove Runtime"
  }
}

///|
fn platform_loop_proof_button_label(model : AppModel) -> String {
  if model.proving_loop {
    "Proving Loop..."
  } else {
    "Prove Loop"
  }
}

///|
fn platform_proof_session_button_label(model : AppModel) -> String {
  if model.running_proof_session {
    "Running Session..."
  } else {
    "Proof Session"
  }
}

///|
fn render_runtime_log(model : AppModel) -> Html {
  match model.latest_runtime_log {
    Some(log) =>
      div(class="runtime-log", [
        key_value(
          "Log Path",
          if log.log_path == "" {
            "-"
          } else {
            log.log_path
          },
        ),
        key_value("Log Active", log.active),
        key_value("Log Running", log.running),
        key_value("Log Lines", "\{log.line_count} / \{log.max_lines}"),
        key_value("Log Truncated", log.truncated),
        div(
          class="runtime-log-tail",
          if log.tail == "" {
            model.runtime_log_status
          } else {
            log.tail
          },
        ),
      ])
    None =>
      div(class="runtime-log", [
        key_value("Log Path", "-"),
        div(class="runtime-log-tail", model.runtime_log_status),
      ])
  }
}

///|
fn render_bridge(dispatch : @rabbita.Emit[Msg], model : AppModel) -> Html {
  let snapshot = model.snapshot
  let bridge = snapshot.bridge
  let sidecar = snapshot.sidecar
  let runtime = model.runtime_supervisor_status
  let telemetry_available = runtime.ready &&
    model.error is None &&
    model.last_source != "sample fallback" &&
    snapshot.telemetry_source is Some(Live) &&
    snapshot.telemetry.captured_at_ms > 0L
  let health_rows = match model.latest_runtime_health {
    Some(health) =>
      [
        key_value("Health Path", health.latest_runtime_health_path),
        key_value("Health Record", health.runtime_health_path),
        key_value("Telemetry", health.telemetry_status),
        key_value("Telemetry OK", health.telemetry_ok),
        key_value("Frame", health.telemetry_frame_id),
        key_value("Message", health.telemetry_message),
        key_value("Persisted", health.persisted),
      ]
    None => [key_value("Health Path", "-")]
  }
  let validation_rows = match model.latest_runtime_validation {
    Some(validation) =>
      [
        key_value("Validation", model.runtime_validation_status),
        key_value("Live SDK Ready", validation.ready_for_live_sdk),
        key_value("Validation Report", validation.latest_report_path),
        key_value("Validation Record", validation.report_path),
        key_value("Calibration Plan", validation.latest_calibration_path),
        key_value("Calibration Record", validation.calibration_path),
        key_value(
          "Validation Checks",
          "\{validation.pass_count} pass / \{validation.fail_count} fail / \{validation.check_count} total",
        ),
        key_value("Validation Persisted", validation.persisted),
      ]
    None => [key_value("Validation", model.runtime_validation_status)]
  }
  let validation_session_rows = match model.latest_runtime_validation_session {
    Some(session) =>
      [
        key_value("Validation Session", model.runtime_validation_session_status),
        key_value("Session Status", session.status),
        key_value("Session Ready", session.ready_for_live_sdk),
        key_value("Session Persisted", session.persisted),
        key_value(
          "Session Samples",
          "\{session.ready_sample_count} ready / \{session.blocked_sample_count} blocked / \{session.sample_count} total",
        ),
        key_value("Mapping Proof", session.mapping_status),
        key_value("Mapping Stable", session.mapping_stable),
        key_value(
          "Mapping Samples",
          "\{session.mapping_matching_sample_count} matched / \{session.mapping_mismatch_sample_count} mismatch",
        ),
        key_value("Mapping Message", session.mapping_message),
        key_value("Required Samples", session.required_sample_count),
        key_value("First Blocker", session.first_blocker_code),
        key_value("Session Path", session.latest_session_path),
        key_value("Session Record", session.session_path),
        key_value("Calibration", session.calibration_status),
        key_value(
          "Calibration Actions",
          "\{session.calibration_blocking_action_count} blocking / \{session.calibration_action_count} total",
        ),
        key_value("Calibration Path", session.latest_calibration_path),
        key_value("Calibration Record", session.calibration_path),
      ]
    None =>
      [key_value("Validation Session", model.runtime_validation_session_status)]
  }
  panel(
    "bridge-panel",
    "Bridge",
    "Runtime Link",
    badge(runtime.status, status_tone(runtime.status)),
    [
      disclosure(
        "Connection details",
        [
          key_value("Bridge ID", bridge.bridge_id),
          key_value("Mode", bridge.mode),
          key_value("Sidecar", sidecar.sidecar_id),
          key_value("Command", sidecar.command_path),
          key_value("Bridge URL", runtime.bridge_base_url),
          key_value("Processes", "\{runtime.processes.length()}"),
          key_value("Issues", "\{runtime.issues.length()}"),
          key_value("Health", model.runtime_health_status),
          key_value(
            "Telemetry Age",
            if telemetry_available {
              "\{optional_int_label(bridge.telemetry_age_ms)} ms"
            } else {
              "—"
            },
          ),
          ..health_rows,
        ],
      ),
      disclosure(
        "Validation details",
        [..validation_rows, ..validation_session_rows],
      ),
      div(
        class="freshness \{if !telemetry_available { "neutral" } else { status_tone(if bridge.telemetry_stale { "stale" } else { "fresh" }) }}",
        if telemetry_available {
          freshness_label(bridge.telemetry_stale)
        } else {
          "Telemetry unavailable"
        },
      ),
      div(class="freshness \{status_tone(sidecar.state)}", sidecar.detail),
      p(class="detail-copy intent-status", model.runtime_launch_status),
      disclosure("Runtime log", [render_runtime_log(model)]),
      div(class="command-actions", [
        button(
          class="command-button",
          type_="button",
          disabled=model.preparing_runtime_launch || model.loading,
          on_click=dispatch(PrepareRuntimeLaunch),
          runtime_launch_button_label(model),
        ),
        button(
          class="command-button primary",
          type_="button",
          disabled=model.starting_runtime || model.loading,
          on_click=dispatch(StartRuntime),
          runtime_start_button_label(model),
        ),
        button(
          class="command-button danger",
          type_="button",
          disabled=model.stopping_runtime || model.loading,
          on_click=dispatch(StopRuntime),
          runtime_stop_button_label(model),
        ),
        button(
          class="command-button danger",
          type_="button",
          disabled=model.stopping_emergency,
          on_click=dispatch(EmergencyStopRuntime),
          runtime_emergency_stop_button_label(model),
        ),
        button(
          class="command-button secondary",
          type_="button",
          disabled=model.validating_runtime_session || model.loading,
          on_click=dispatch(ValidateRuntimeSession),
          if model.validating_runtime_session {
            "Validating..."
          } else {
            "Validate Session"
          },
        ),
      ]),
    ],
  )
}

///|
fn render_safety(dispatch : @rabbita.Emit[Msg], model : AppModel) -> Html {
  let snapshot = model.snapshot
  let safety = snapshot.safety
  panel(
    "safety-panel",
    "Safety Gate",
    "Motion command",
    badge(
      if operator_flow_blocked(model) {
        "Control unavailable"
      } else if safety.decision == "dry-run-required" {
        "Dry run needed"
      } else {
        safety.decision
      },
      status_tone(safety.decision),
    ),
    [
      div(class="command-editor", [
        command_field("X", model.walk_x, 1, value => {
          dispatch(UpdateWalkX(value))
        }),
        command_field("Yaw", model.walk_yaw, 1, value => {
          dispatch(UpdateWalkYaw(value))
        }),
        command_field("Duration ms", model.walk_duration_ms, 100, value => {
          dispatch(UpdateWalkDuration(value))
        }),
      ]),
      p(
        class="detail-copy",
        if operator_flow_blocked(model) {
          "You can inspect parameters and preview the command."
        } else if safety.reason == "dry-run-missing" {
          "Run a preview before approving this motion."
        } else {
          safety.detail
        },
      ),
      disclosure("Command details", [
        key_value("Reason", safety.reason),
        p(class="detail-copy", safety.detail),
        key_value("Capability", safety.capability),
        key_value("Next action", safety.next_action),
        p(class="detail-copy intent-status", model.intent_status),
        key_value(
          "Dry Run",
          if model.dry_run_receipt_id == "" {
            "-"
          } else {
            model.dry_run_receipt_id
          },
        ),
        key_value(
          "Approval",
          if model.approval_id == "" {
            "-"
          } else {
            model.approval_id
          },
        ),
      ]),
      disclosure("All command actions", [
        div(class="command-actions", [
          button(
            class="command-button primary",
            type_="button",
            disabled=model.evaluating || model.loading,
            on_click=dispatch(EvaluateWalk),
            evaluate_button_label(model),
          ),
          button(
            class="command-button",
            type_="button",
            disabled=model.collecting_dry_run ||
              model.approving ||
              model.executing ||
              model.evaluating ||
              model.active_reviewed_intent is Some(_) ||
              model.loading,
            on_click=dispatch(CollectDryRun),
            dry_run_button_label(model),
          ),
          button(
            class="command-button",
            type_="button",
            disabled=model.approving ||
              model.active_reviewed_intent is Some(_) ||
              model.executing ||
              model.collecting_dry_run ||
              model.loading ||
              model.dry_run_receipt_id == "",
            on_click=dispatch(ApproveWalk),
            approval_button_label(model),
          ),
          button(
            class="command-button danger",
            type_="button",
            disabled=operator_flow_stage(model) != 5 ||
              model.active_reviewed_intent is Some(_) ||
              model.evaluating ||
              model.collecting_dry_run ||
              model.approving ||
              model.executing ||
              model.walk_executed ||
              model.dry_run_receipt_id == "" ||
              model.approval_id == "",
            on_click=dispatch(ExecuteWalk),
            execute_button_label(model),
          ),
        ]),
      ]),
    ],
  )
}

///|
fn render_observation_result(result : ObservationRunResult?) -> Array[Html] {
  match result {
    Some(value) =>
      [
        div(class="evidence-strip observation-result", [
          key_value("Session", value.session_id),
          key_value("Frames", value.frame_count),
          key_value("Status", value.status),
          key_value("Latest Frame", value.latest_frame_id),
        ]),
        key_value("Resident", value.resident_availability),
      ]
    None =>
      [
        div(class="evidence-strip observation-result", [
          key_value("Session", "-"),
          key_value("Frames", "-"),
          key_value("Status", "-"),
          key_value("Latest Frame", "-"),
        ]),
      ]
  }
}

///|
fn task_message_reply(model : AppModel) -> String {
  match model.latest_task_message_status {
    Some(status) => status.message
    None =>
      match model.latest_task_message {
        Some(result) => result.message
        None => model.task_message_status
      }
  }
}

///|
fn render_task_conversation_turn(turn : TaskConversationTurn) -> Array[Html] {
  [
    div(class="task-turn user", [
      span(class="task-turn-label", "You"),
      p(
        class="task-turn-copy",
        attrs=@html.Attrs::build().data_set("i18n-scope", "content"),
        turn.user_text,
      ),
    ]),
    div(class="task-turn robo", [
      span(class="task-turn-label", "Robo"),
      div(class="saved-assessment", [
        span("Saved reply"),
        span(turn.stage),
        span(recorded_time(turn.created_at_ms)),
      ]),
      p(class="task-turn-copy", turn.robo_text),
      disclosure("Turn details", [
        key_value("Turn", turn.turn_id),
        key_value("Task", turn.task_id),
        key_value("Created", turn.created_at_ms),
        key_value("Class", turn.classification),
        key_value("Stage", turn.stage),
        key_value("Next", compact_route(turn.next_route)),
        key_value("Review", turn.requires_review),
        key_value("Physical", turn.physical_execution_allowed),
      ]),
    ]),
  ]
}

///|
fn render_persisted_task_conversation(
  conversation : TaskConversationResult,
) -> Array[Html] {
  let rows : Array[Html] = []
  for turn in conversation.turns {
    for item in render_task_conversation_turn(turn) {
      rows.push(item)
    }
  }
  [
    div(class="task-conversation", rows),
    disclosure("Conversation details", [
      p(class="detail-copy", conversation.message),
      key_value("Turns", conversation.turn_count),
      key_value("Latest", conversation.latest_task_id),
    ]),
  ]
}

///|
fn render_current_task_message_turn(model : AppModel) -> Array[Html] {
  let user_text = if model.task_message.trim().to_owned() == "" {
    "No message drafted"
  } else {
    model.task_message
  }
  let task_id = match model.latest_task_message {
    Some(result) => result.task_id
    None =>
      if model.focused_task_message_task_id == "" {
        "-"
      } else {
        model.focused_task_message_task_id
      }
  }
  let next_route = match model.latest_task_message_status {
    Some(status) => compact_route(status.next_route)
    None =>
      match model.latest_task_message {
        Some(result) => compact_route(result.next_route)
        None => "-"
      }
  }
  [
    div(class="task-conversation", [
      div(class="task-turn user", [
        span(class="task-turn-label", "You"),
        p(
          class="task-turn-copy",
          attrs=@html.Attrs::build().data_set("i18n-scope", "content"),
          user_text,
        ),
      ]),
      div(class="task-turn robo", [
        span(class="task-turn-label", "Robo"),
        p(class="task-turn-copy", task_message_reply(model)),
        disclosure("Turn details", [
          key_value("Task", task_id),
          key_value("Next", next_route),
        ]),
      ]),
    ]),
  ]
}

///|
fn render_task_message_conversation(model : AppModel) -> Array[Html] {
  match model.latest_task_conversation {
    Some(conversation) if !conversation.turns.is_empty() =>
      render_persisted_task_conversation(conversation)
    _ if model.task_message_status == "No task message submitted" =>
      [
        div(class="conversation-empty", [
          robo_glyph("chat"),
          h2("What shall we work on?"),
          p("Ask Robo to inspect the robot or plan your next task."),
        ]),
      ]
    _ =>
      [
        disclosure("Conversation details", [
          p(class="detail-copy intent-status", model.task_conversation_status),
        ]),
        ..render_current_task_message_turn(model),
      ]
  }
}

///|
fn render_task_message_result(result : TaskMessageResult?) -> Array[Html] {
  match result {
    Some(value) => {
      let handoff_rows = match value.inline_handoff {
        Some(handoff) =>
          [
            div(class="evidence-strip work-metrics", [
              key_value("Handoff", handoff.status),
              key_value("Owner", handoff.next_owner),
              key_value("Kind", handoff.next_kind),
              key_value(
                "Loop",
                "\{handoff.loop_status} \{handoff.loop_percent}%",
              ),
            ]),
            key_value("Handoff Route", compact_route(handoff.next_route)),
          ]
        None => []
      }
      let proof_rows = match value.inline_loop_proof {
        Some(proof) =>
          [
            div(class="evidence-strip work-metrics", [
              key_value("Loop Proof", proof.status),
              key_value(
                "Checks",
                "\{proof.completed_count}/\{proof.total_count}",
              ),
              key_value("Progress", "\{proof.percent}%"),
              key_value("Proof Next", compact_route(proof.next_route)),
            ]),
          ]
        None => []
      }
      let live_rows = match value.inline_live_readiness {
        Some(live) =>
          [
            div(class="evidence-strip work-metrics", [
              key_value("Live", live.status),
              key_value("Routine", live.can_submit_gateway_command),
              key_value("Proof Session", live.can_run_proof_session),
              key_value("Feedback Closed", live.proof_session_feedback_closed),
            ]),
          ]
        None => []
      }
      [
        div(class="evidence-strip observation-result", [
          key_value("Task", value.task_id),
          key_value("Class", value.classification),
          key_value("Session", value.session_id),
          key_value("Next", value.next_route),
          key_value("Review", value.requires_review),
          key_value("Cards", value.card_count),
          key_value("Resident", value.resident_availability),
        ]),
        key_value("Memory", value.memory_path),
        ..handoff_rows,
        ..proof_rows,
        ..live_rows,
      ]
    }
    None =>
      [
        div(class="evidence-strip observation-result", [
          key_value("Task", "-"),
          key_value("Class", "-"),
          key_value("Session", "-"),
          key_value("Next", "-"),
          key_value("Review", "-"),
          key_value("Cards", "-"),
          key_value("Resident", "-"),
        ]),
      ]
  }
}

///|
fn render_robo_session(model : AppModel) -> Array[Html] {
  match model.latest_robo_session {
    Some(value) =>
      [
        div(class="robo-result robo-session-result", [
          div(class="task-message-row-heading", [
            span(class="task-message-id", value.session.session_id),
            span(class="badge \{status_tone(value.status)}", value.status),
          ]),
          p(class="detail-copy intent-status", value.message),
          div(class="evidence-strip work-metrics", [
            key_value("Stage", value.session.stage),
            key_value(
              "Task",
              if value.session.task_id == "" {
                "-"
              } else {
                value.session.task_id
              },
            ),
            key_value("Loops", value.loop_count),
            key_value("Turns", value.turn_count),
          ]),
          div(class="evidence-strip work-metrics", [
            key_value("Has Task", value.has_task_message),
            key_value("Accepts Tasks", value.handoff.accepts_task_messages),
            key_value("Owner", value.handoff.next_owner),
            key_value("Handoff", value.handoff.status),
          ]),
          div(class="evidence-strip work-metrics", [
            key_value("Robot", value.mapping.robot_id),
            key_value("Bridge", value.mapping.bridge_id),
            key_value("Runtime", value.mapping.runtime_status),
            key_value("Mapped", value.mapping.mapped),
          ]),
          div(class="evidence-strip work-metrics", [
            key_value("Reachable", value.mapping.reachable),
            key_value("Availability", value.mapping.availability),
            key_value("Execution", value.mapping.latest_execution_status),
            key_value(
              "Verified",
              "\{value.execution_proof.verified_count} / \{value.execution_proof.execution_count}",
            ),
          ]),
          div(class="evidence-strip work-metrics", [
            key_value("Can Act", value.handoff.can_act),
            key_value("Queue", value.handoff.queue_count),
            key_value("Kind", value.handoff.next_kind),
            key_value("Next", compact_route(value.handoff.next_route)),
            key_value("Target", compact_route(value.handoff.target_route)),
          ]),
          div(class="evidence-strip work-metrics", [
            key_value("Method", value.handoff.next_method),
            key_value("Needs Operator", value.handoff.needs_operator),
            key_value("Needs MoonClaw", value.handoff.needs_moonclaw),
            key_value("Physical", value.handoff.physical_execution_allowed),
          ]),
          div(class="evidence-strip work-metrics", [
            key_value("Readiness", value.handoff.readiness_status),
            key_value("Loop", value.handoff.loop_status),
            key_value("Loop %", value.handoff.loop_percent),
            key_value("Title", value.handoff.next_title),
          ]),
          p(
            class="detail-copy review-summary",
            attrs=@html.Attrs::build().data_set("i18n-scope", "content"),
            value.session.latest_user_text,
          ),
          p(class="detail-copy review-summary", value.session.latest_robo_text),
        ]),
      ]
    None => [p(class="detail-copy intent-status", model.robo_session_status)]
  }
}

///|
fn render_robo_turn(model : AppModel) -> Array[Html] {
  match model.latest_robo_turn {
    Some(value) =>
      [
        div(class="robo-result robo-turn-result", [
          div(class="task-message-row-heading", [
            span(class="task-message-id", value.turn_id),
            span(class="badge \{status_tone(value.status)}", value.status),
          ]),
          p(class="detail-copy intent-status", value.message),
          div(class="evidence-strip work-metrics", [
            key_value("Task", value.task_id),
            key_value("Accepted", value.accepted),
            key_value("MoonClaw", value.moonclaw_handoff),
            key_value("Can Act", value.can_act),
          ]),
          div(class="evidence-strip work-metrics", [
            key_value("Next Owner", value.next_owner),
            key_value("Next Kind", value.next_kind),
            key_value("Needs MoonClaw", value.needs_moonclaw),
            key_value("Next Route", compact_route(value.next_route)),
          ]),
          key_value("Turn Path", value.turn_path),
        ]),
      ]
    None => []
  }
}

///|
fn render_robo_loop(model : AppModel) -> Array[Html] {
  match model.latest_robo_loop {
    Some(value) =>
      [
        div(class="robo-result robo-loop-result", [
          div(class="task-message-row-heading", [
            span(class="task-message-id", value.loop_id),
            span(class="badge \{status_tone(value.status)}", value.status),
          ]),
          p(class="detail-copy intent-status", value.message),
          div(class="evidence-strip work-metrics", [
            key_value("Accepted", value.accepted),
            key_value("Next Owner", value.final_owner),
            key_value("Next Kind", value.final_kind),
            key_value("Next Route", compact_route(value.final_route)),
          ]),
          key_value("Loop Path", value.loop_path),
        ]),
      ]
    None => []
  }
}

///|
fn render_robo_loop_history_row(loop_run : RoboLoopResult) -> Html {
  div(class="task-message-row robo-loop-row", [
    div(class="task-message-row-heading", [
      span(class="task-message-id", loop_run.loop_id),
      span(class="badge \{status_tone(loop_run.status)}", loop_run.status),
    ]),
    div(class="task-message-meta", [
      key_value("Accepted", loop_run.accepted),
      key_value("Owner", loop_run.final_owner),
      key_value("Kind", loop_run.final_kind),
      key_value("Next", compact_route(loop_run.final_route)),
    ]),
    key_value("Artifact", loop_run.loop_path),
  ])
}

///|
fn render_robo_loop_history(model : AppModel) -> Array[Html] {
  match model.latest_robo_loop_history {
    Some(history) => {
      let rows : Array[Html] = []
      for loop_run in history.loops {
        rows.push(render_robo_loop_history_row(loop_run))
      }
      [
        div(class="task-message-ledger-header", [
          key_value("Robo Loops", history.loop_count),
          p(class="detail-copy intent-status", model.robo_loop_history_status),
        ]),
        div(
          class="task-message-ledger robo-loop-history",
          if rows.is_empty() {
            [p(class="detail-copy empty-ledger", "No persisted Robo loops")]
          } else {
            rows
          },
        ),
      ]
    }
    None =>
      [
        div(class="task-message-ledger-header", [
          key_value("Robo Loops", "-"),
          p(class="detail-copy intent-status", model.robo_loop_history_status),
        ]),
      ]
  }
}

///|
fn render_robo_turn_history_row(turn : RoboTurnResult) -> Html {
  div(class="task-message-row robo-turn-row", [
    div(class="task-message-row-heading", [
      span(class="task-message-id", turn.turn_id),
      span(class="badge \{status_tone(turn.status)}", turn.status),
    ]),
    div(class="task-message-meta", [
      key_value("Task", turn.task_id),
      key_value("Owner", turn.next_owner),
      key_value("Kind", turn.next_kind),
      key_value("MoonClaw", turn.moonclaw_handoff),
    ]),
    div(class="task-message-meta", [
      key_value("Can Act", turn.can_act),
      key_value("Needs MoonClaw", turn.needs_moonclaw),
      key_value("Next", compact_route(turn.next_route)),
    ]),
    key_value("Artifact", turn.turn_path),
  ])
}

///|
fn render_robo_turn_history(model : AppModel) -> Array[Html] {
  match model.latest_robo_turn_history {
    Some(history) => {
      let rows : Array[Html] = []
      for turn in history.turns {
        rows.push(render_robo_turn_history_row(turn))
      }
      [
        div(class="task-message-ledger-header", [
          key_value("Robo Turns", history.turn_count),
          p(class="detail-copy intent-status", model.robo_turn_history_status),
        ]),
        div(
          class="task-message-ledger robo-turn-history",
          if rows.is_empty() {
            [p(class="detail-copy empty-ledger", "No persisted Robo turns")]
          } else {
            rows
          },
        ),
      ]
    }
    None =>
      [
        div(class="task-message-ledger-header", [
          key_value("Robo Turns", "-"),
          p(class="detail-copy intent-status", model.robo_turn_history_status),
        ]),
      ]
  }
}

///|
fn render_task_message_ledger_rows(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  result : TaskMessageLedgerResult?,
) -> Array[Html] {
  match result {
    Some(value) =>
      if value.messages.is_empty() {
        [p(class="detail-copy empty-ledger", "No persisted task messages")]
      } else {
        let rows : Array[Html] = []
        for item in value.messages {
          let row_class = if item.task_id == model.focused_task_message_task_id {
            "task-message-row focused"
          } else {
            "task-message-row"
          }
          rows.push(
            div(class=row_class, [
              div(class="task-message-row-heading", [
                span(class="task-message-id", item.task_id),
                span(class="badge \{status_tone(item.stage)}", item.stage),
              ]),
              p(
                class="task-message-goal",
                attrs=@html.Attrs::build().data_set("i18n-scope", "content"),
                item.goal,
              ),
              div(class="task-message-meta", [
                key_value("Class", item.classification),
                key_value("Current", item.route),
                key_value("Next", item.next_route),
              ]),
              div(class="task-message-flags", [
                key_value("Eval", item.evaluated),
                key_value("Dry", item.dry_run_collected),
                key_value("Approval", item.approved),
                key_value("Executed", item.executed),
              ]),
              div(class="task-message-meta", [
                key_value("Review", item.requires_review),
                key_value("Physical", item.physical_execution_allowed),
              ]),
              key_value("Path", item.message_path),
              div(class="task-message-row-actions", [
                button(
                  class="command-button primary",
                  type_="button",
                  disabled=model.loading_task_message_review ||
                    !task_message_stage_is_continuable(item.stage) ||
                    (
                      item.stage == "ready-to-dispatch" &&
                      operator_flow_blocked(model)
                    ),
                  on_click=dispatch(
                    ContinueTaskMessage(item.task_id, item.stage),
                  ),
                  task_message_continue_button_label(
                    model,
                    item.task_id,
                    item.stage,
                  ),
                ),
                button(
                  class="command-button secondary",
                  type_="button",
                  disabled=model.loading_task_message_review,
                  on_click=dispatch(
                    OpenTaskMessageReviewRoute(
                      task_message_detail_route(item.task_id),
                    ),
                  ),
                  if model.loading_task_message_review {
                    "Opening..."
                  } else {
                    "Open Message"
                  },
                ),
              ]),
            ]),
          )
        }
        rows
      }
    None =>
      [p(class="detail-copy empty-ledger", "No task-message ledger loaded")]
  }
}

///|
fn render_task_message_ledger(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Array[Html] {
  let ledger_label = match model.latest_task_message_ledger {
    Some(value) => "\{value.message_count} message(s)"
    None => "-"
  }
  [
    div(class="task-message-ledger-header", [
      key_value("Ledger", ledger_label),
      p(class="detail-copy intent-status", model.task_message_ledger_status),
    ]),
    div(
      class="task-message-ledger",
      render_task_message_ledger_rows(
        dispatch,
        model,
        model.latest_task_message_ledger,
      ),
    ),
  ]
}

///|
fn render_task_message(dispatch : @rabbita.Emit[Msg], model : AppModel) -> Html {
  panel(
    "message-panel",
    "MoonRobo",
    "Ask Robo",
    badge(
      if model.submitting_task_message {
        "running"
      } else {
        "Ready"
      },
      "accent",
    ),
    [
      div(class="command-editor message-editor", [
        text_field("Message", model.task_message, value => {
          dispatch(UpdateTaskMessage(value))
        }),
      ]),
      if model.task_message_status.has_prefix("Task message rejected:") ||
        model.task_message_status.has_prefix("Robo loop rejected:") {
        p(
          class="task-feedback-error",
          attrs=@html.Attrs::build().role("alert"),
          "Request could not be completed. Check the task details or try: inspect robot status.",
        )
      } else {
        span("")
      },
      current_restriction(model),
      ..render_task_message_conversation(model),
      if model.latest_task_message_review is Some(_) ||
        model.latest_task_message_status is Some(_) {
        button(
          class="command-button",
          type_="button",
          on_click=dispatch(SelectCockpitSection("review")),
          [robo_glyph("shield"), span("Review task")],
        )
      } else {
        span("")
      },
      div(class="command-actions observation-actions", [
        button(
          class="command-button secondary",
          type_="button",
          disabled=model.loading_task_messages ||
            model.loading_task_conversation,
          on_click=dispatch(RefreshTaskMessages),
          if model.loading_task_messages || model.loading_task_conversation {
            "Refreshing..."
          } else {
            "Refresh"
          },
        ),
        button(
          class="command-button primary",
          type_="button",
          disabled=model.submitting_task_message ||
            model.running_moonclaw_routine ||
            model.loading ||
            model.task_message.trim().to_owned() == "",
          on_click=dispatch(SubmitTaskMessage),
          if model.submitting_task_message || model.running_moonclaw_routine {
            "Asking..."
          } else {
            "Ask Robo"
          },
        ),
        button(
          class="command-button secondary",
          type_="button",
          disabled=model.submitting_task_message ||
            model.running_moonclaw_routine ||
            model.loading ||
            model.task_message.trim().to_owned() == "",
          on_click=dispatch(RunTaskLoop),
          if model.submitting_task_message || model.running_moonclaw_routine {
            "Looping..."
          } else {
            "Continue task"
          },
        ),
      ]),
      disclosure(
        "Task details",
        [
          p(class="detail-copy intent-status", model.task_message_status),
          ..render_robo_loop(model),
          ..render_robo_turn(model),
          ..render_robo_session(model),
          ..render_task_message_result(model.latest_task_message),
        ],
      ),
    ],
  )
}

///|
fn render_observation(dispatch : @rabbita.Emit[Msg], model : AppModel) -> Html {
  panel(
    "run-panel",
    "MoonTown",
    "Observation Run",
    badge(
      if model.running_observation {
        "running"
      } else {
        "bounded"
      },
      "accent",
    ),
    [
      div(class="command-editor observation-editor", [
        text_field("Task ID", model.observation_task_id, value => {
          dispatch(UpdateObservationTaskId(value))
        }),
        command_field("Frames", model.observation_frame_count, 1, value => {
          dispatch(UpdateObservationFrameCount(value))
        }),
      ]),
      p(class="detail-copy intent-status", model.observation_status),
      ..render_observation_result(model.latest_observation_run),
      div(class="command-actions observation-actions", [
        button(
          class="command-button primary",
          type_="button",
          disabled=model.running_observation || model.loading,
          on_click=dispatch(RunObservation),
          observation_button_label(model),
        ),
      ]),
    ],
  )
}

///|
fn render_moonclaw_context_result(
  result : MoonClawContextResult?,
) -> Array[Html] {
  match result {
    Some(value) =>
      [
        div(class="evidence-strip process-metrics", [
          key_value("Surface", value.surface),
          key_value("Reviews", value.review_count),
          key_value("Human Review", value.needs_human_count),
          key_value("Next", value.next_label),
        ]),
        key_value("Latest Review", value.latest_review_id),
        key_value("Next Route", value.next_route),
        p(class="detail-copy review-summary", value.latest_review_summary),
      ]
    None =>
      [
        div(class="evidence-strip process-metrics", [
          key_value("Surface", "-"),
          key_value("Reviews", "-"),
          key_value("Human Review", "-"),
          key_value("Next", "-"),
        ]),
        key_value("Latest Review", "-"),
        key_value("Next Route", "-"),
      ]
  }
}

///|
fn render_moonclaw_routine_result(
  result : MoonClawRoutineRunResult?,
) -> Array[Html] {
  match result {
    Some(value) =>
      [
        div(class="evidence-strip process-metrics", [
          key_value("Run", value.status),
          key_value("Invoked", value.invoked),
          key_value("Plan", value.plan_status),
          key_value("Steps", value.step_count),
        ]),
        key_value("Run ID", value.run_id),
        key_value("Record", value.record_path),
        key_value("Next Kind", value.next_kind),
        key_value("Next Route", value.next_route),
        if value.error_code == "" {
          p(class="detail-copy review-summary", value.message)
        } else {
          p(
            class="detail-copy review-summary",
            "\{value.error_code}: \{value.error_message}",
          )
        },
      ]
    None =>
      [
        div(class="evidence-strip process-metrics", [
          key_value("Run", "-"),
          key_value("Invoked", "-"),
          key_value("Plan", "-"),
          key_value("Steps", "-"),
        ]),
      ]
  }
}

///|
fn render_moonclaw_context(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Html {
  let action = match model.latest_moonclaw_context {
    Some(value) => value.surface
    None => "pending"
  }
  panel(
    "process-panel",
    "MoonClaw",
    "Context",
    badge(action, status_tone(action)),
    [
      p(class="detail-copy intent-status", model.moonclaw_context_status),
      ..render_moonclaw_context_result(model.latest_moonclaw_context),
      p(class="detail-copy intent-status", model.moonclaw_routine_status),
      ..render_moonclaw_routine_result(model.latest_moonclaw_routine_run),
      div(class="command-actions process-actions", [
        button(
          class="command-button primary",
          type_="button",
          disabled=model.refreshing_moonclaw_context || model.loading,
          on_click=dispatch(RefreshMoonClawContext),
          moonclaw_context_button_label(model),
        ),
        button(
          class="command-button",
          type_="button",
          disabled=model.resolving_review ||
            model.loading ||
            !can_accept_latest_review(model),
          on_click=dispatch(AcceptLatestReview),
          accept_review_button_label(model),
        ),
      ]),
    ],
  )
}

///|
fn next_work_kind(queue : @platform_queue.RobotPlatformQueue) -> String {
  if queue.items.is_empty() {
    "clear"
  } else {
    queue.items[0].kind
  }
}

///|
fn render_next_work(queue : @platform_queue.RobotPlatformQueue) -> Array[Html] {
  if queue.items.is_empty() {
    [p(class="detail-copy review-summary", "No pending work")]
  } else {
    let item = queue.items[0]
    [
      h2(item.title),
      p(class="detail-copy review-summary", item.summary),
      disclosure("Work details", [
        key_value("Priority", "\{item.priority}"),
        key_value("Kind", item.kind),
        key_value("Target", item.target_id),
        key_value("Route", item.target_path),
      ]),
      disclosure("Why this step", [p(class="detail-copy", item.reason)]),
    ]
  }
}

///|
fn render_runtime_calibration_action(
  action : RuntimeCalibrationActionResult,
) -> Html {
  div(class="readiness-check", [
    div(class="task-message-row-heading", [
      span(class="task-message-id", action.blocker_code),
      span(class="badge \{status_tone(action.severity)}", action.severity),
    ]),
    div(class="evidence-strip work-metrics", [
      key_value("Action", action.action_id),
      key_value("Owner", action.owner),
      key_value("Evidence", action.evidence_path),
    ]),
    p(class="detail-copy review-summary", action.summary),
    p(class="detail-copy review-summary", action.next_step),
  ])
}

///|
fn render_runtime_calibration(
  result : RuntimeCalibrationResult?,
  status : String,
) -> Array[Html] {
  match result {
    Some(value) => {
      let rows : Array[Html] = []
      for action in value.actions {
        rows.push(render_runtime_calibration_action(action))
      }
      [
        p(class="detail-copy intent-status", status),
        div(class="evidence-strip work-metrics", [
          key_value("Plan", value.plan_id),
          key_value("Status", value.status),
          key_value(
            "Blocking",
            "\{value.blocking_action_count} / \{value.action_count}",
          ),
          key_value("Runtime", value.runtime_id),
        ]),
        div(class="evidence-strip work-metrics", [
          key_value("Robot", value.robot_id),
          key_value("Bridge", value.bridge_id),
        ]),
        div(class="readiness-checks", rows),
      ]
    }
    None =>
      if status == "Runtime calibration not loaded" {
        []
      } else {
        [p(class="detail-copy intent-status", status)]
      }
  }
}

///|
fn render_runtime_calibration_resolution(
  result : RuntimeCalibrationResolutionResult?,
) -> Array[Html] {
  match result {
    Some(value) =>
      [
        div(class="readiness-check", [
          div(class="task-message-row-heading", [
            span(class="task-message-id", value.blocker_code),
            span(class="badge \{status_tone(value.status)}", value.status),
          ]),
          div(class="evidence-strip work-metrics", [
            key_value("Action", value.action_id),
            key_value("Resolution", value.resolution_path),
            key_value("Latest", value.latest_resolution_path),
          ]),
          key_value("Next validation", value.next_validation_route),
        ]),
      ]
    None => []
  }
}

///|
fn render_task_message_review_result(
  result : TaskMessageReviewResult?,
) -> Array[Html] {
  match result {
    Some(value) =>
      [
        div(class="evidence-strip work-metrics", [
          key_value("Task", value.task_id),
          key_value("Class", value.classification),
          key_value("Route", value.route),
          key_value("Capability", value.suggested_capability),
        ]),
        div(class="evidence-strip work-metrics", [
          key_value("Physical", value.physical_execution_allowed),
          key_value("Review", value.requires_review),
          key_value("Goal", value.goal),
          key_value("Reason", value.reason),
        ]),
        ..render_reviewed_intent_draft(value.intent_draft),
      ]
    None => []
  }
}

///|
fn render_task_message_status_result(
  result : TaskMessageStatusResult?,
) -> Array[Html] {
  match result {
    Some(value) =>
      [
        div(class="evidence-strip work-metrics", [
          key_value("Stage", value.stage),
          key_value("Runtime", value.runtime_status),
          key_value("Receipt", value.receipt_status),
          key_value("Bridge", value.bridge_status),
        ]),
        div(class="evidence-strip work-metrics", [
          key_value("Evaluated", value.evaluated),
          key_value("Dry Run", value.dry_run_collected),
          key_value("Approved", value.approved),
          key_value("Executed", value.executed),
        ]),
        div(class="evidence-strip work-metrics", [
          key_value(
            "Next",
            if value.next_route == "" {
              "-"
            } else {
              value.next_route
            },
          ),
          key_value("Runtime Required", value.runtime_required),
          key_value("Task", value.task_id),
          key_value("Summary", value.summary),
        ]),
      ]
    None => []
  }
}

///|
fn render_reviewed_intent_draft(draft : ReviewedIntentDraft?) -> Array[Html] {
  match draft {
    Some(value) =>
      [
        div(class="evidence-strip work-metrics", [
          key_value("Intent", value.intent_id),
          key_value("Capability", value.capability),
          key_value("Receipt", value.receipt_id),
          key_value("Parameters", value.parameters.stringify()),
        ]),
      ]
    None => []
  }
}

///|
fn can_resolve_runtime_calibration(model : AppModel) -> Bool {
  match model.latest_runtime_calibration {
    Some(plan) => !plan.actions.is_empty()
    None => false
  }
}

///|
fn runtime_calibration_resolution_label(model : AppModel) -> String {
  if model.resolving_runtime_calibration {
    "Resolving..."
  } else {
    "Resolve Calibration"
  }
}

///|
fn render_platform_queue(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Html {
  let queue = model.platform_queue
  panel(
    "platform-queue-panel",
    "Platform Queue",
    "Next Work",
    badge(next_work_kind(queue), status_tone(next_work_kind(queue))),
    [
      div(class="metric-grid work-summary", [
        metric("Items", "\{queue.item_count}"),
        metric("High", "\{queue.high_priority_count}"),
      ]),
      ..render_next_work(queue),
      ..render_runtime_calibration(
        model.latest_runtime_calibration,
        model.runtime_calibration_status,
      ),
      ..render_runtime_calibration_resolution(
        model.latest_runtime_calibration_resolution,
      ),
      p(class="detail-copy intent-status", model.task_message_review_status),
      ..render_task_message_review_result(model.latest_task_message_review),
      ..render_task_message_status_result(model.latest_task_message_status),
      disclosure("Queue details", [
        p(class="detail-copy", model.platform_queue_status),
        key_value("Generated", "\{queue.generated_at_ms}"),
      ]),
      div(class="command-actions", [
        button(
          class="command-button secondary",
          type_="button",
          disabled=model.resolving_runtime_calibration ||
            !can_resolve_runtime_calibration(model),
          on_click=dispatch(ResolveRuntimeCalibration),
          runtime_calibration_resolution_label(model),
        ),
        button(
          class="command-button secondary",
          type_="button",
          disabled=model.loading_task_message_review ||
            !can_open_task_message_review(model),
          on_click=dispatch(OpenTaskMessageReview),
          task_message_review_button_label(model),
        ),
        button(
          class="command-button secondary",
          type_="button",
          disabled=model.evaluating || !can_evaluate_reviewed_intent(model),
          on_click=dispatch(EvaluateReviewedIntent),
          evaluate_reviewed_intent_button_label(model),
        ),
      ]),
    ],
  )
}

///|
fn render_readiness_checks(
  report : @readiness.PlatformReadinessReport,
) -> Array[Html] {
  let rows : Array[Html] = []
  for check in report.checks {
    if check.status != "pass" {
      rows.push(
        div(class="readiness-check", [
          div(class="task-message-row-heading", [
            span(class="task-message-id", check.code),
            span(class="badge \{status_tone(check.status)}", check.status),
          ]),
          key_value("Path", check.path),
          p(class="detail-copy review-summary", check.message),
        ]),
      )
    }
  }
  if rows.is_empty() {
    [p(class="detail-copy review-summary", "All first-milestone checks pass")]
  } else {
    rows
  }
}

///|
fn render_readiness_plan(
  plan : @readiness.PlatformReadinessPlan?,
) -> Array[Html] {
  match plan {
    None =>
      [p(class="detail-copy review-summary", "No readiness action plan loaded")]
    Some(value) =>
      if value.actions.is_empty() {
        [p(class="detail-copy review-summary", "No readiness actions remain")]
      } else {
        let rows : Array[Html] = []
        match value.next_action {
          Some(action) =>
            rows.push(
              div(class="readiness-check", [
                div(class="task-message-row-heading", [
                  span(class="task-message-id", "Next: \{action.title}"),
                  span(class="badge accent", action.execution_mode),
                ]),
                key_value("Route", "\{action.http_method} \{action.route}"),
                key_value("Physical", "\{action.physical_execution_allowed}"),
                p(class="detail-copy review-summary", action.summary),
              ]),
            )
          None => ()
        }
        for action in value.actions {
          if (match value.next_action {
              Some(next) => next.action_id != action.action_id
              None => true
            }) {
            rows.push(
              div(class="readiness-check", [
                div(class="task-message-row-heading", [
                  span(class="task-message-id", action.title),
                  span(class="badge neutral", action.check_code),
                ]),
                key_value("Route", "\{action.http_method} \{action.route}"),
                p(class="detail-copy review-summary", action.safety_note),
              ]),
            )
          }
        }
        rows
      }
  }
}

///|
fn render_loop_proof_checks(proof : PlatformLoopProofResult) -> Array[Html] {
  let rows : Array[Html] = []
  for check in proof.checks {
    rows.push(
      div(class="readiness-check", [
        div(class="task-message-row-heading", [
          span(class="task-message-id", check.label),
          span(
            class="badge \{if check.ready == "true" { "ok" } else { "warning" }}",
            if check.ready == "true" {
              "ready"
            } else {
              "gap"
            },
          ),
        ]),
        key_value("Code", check.code),
        key_value("Route", check.evidence_route),
        key_value(
          "Evidence",
          if check.evidence_path == "" {
            "-"
          } else {
            check.evidence_path
          },
        ),
        p(class="detail-copy review-summary", check.message),
      ]),
    )
  }
  rows
}

///|
fn render_loop_proof_feedback(proof : PlatformLoopProofResult) -> Array[Html] {
  if proof.auto_feedback_attempted == "" {
    []
  } else {
    [
      div(class="evidence-strip work-metrics", [
        key_value("Auto Feedback", proof.auto_feedback_attempted),
        key_value("Feedback Status", proof.auto_feedback_status),
        key_value("Feedback Message", proof.auto_feedback_message),
      ]),
    ]
  }
}

///|
fn render_loop_proof(model : AppModel) -> Html {
  match model.latest_platform_loop_proof {
    Some(proof) =>
      div(
        class="loop-proof",
        [
          div(class="task-message-row-heading", [
            span(class="task-message-id", "Closed Loop Proof"),
            badge(proof.status, status_tone(proof.status)),
          ]),
          p(class="detail-copy intent-status", model.platform_loop_proof_status),
          p(class="detail-copy review-summary", proof.message),
          div(class="metric-grid readiness-summary", [
            metric(
              "Complete",
              "\{proof.completed_count} / \{proof.total_count}",
            ),
            metric("Percent", "\{proof.percent}%"),
            metric("Ready", proof.ready),
            metric("Readiness", proof.readiness_status),
          ]),
          div(class="evidence-strip work-metrics", [
            key_value("Robot", proof.robot_id),
            key_value("Next", compact_route(proof.next_route)),
            key_value(
              "Readiness",
              "\{proof.readiness_pass_count} pass / \{proof.readiness_fail_count} fail",
            ),
          ]),
          div(class="evidence-strip work-metrics", [
            key_value(
              "Routine",
              if proof.latest_gateway_command_path == "" {
                "-"
              } else {
                proof.latest_gateway_command_path
              },
            ),
            key_value(
              "Robo Loop",
              if proof.latest_robo_loop_path == "" {
                "-"
              } else {
                proof.latest_robo_loop_path
              },
            ),
            key_value(
              "Execution",
              if proof.latest_task_execution_path == "" {
                "-"
              } else {
                proof.latest_task_execution_path
              },
            ),
          ]),
          ..render_loop_proof_feedback(proof),
          div(class="readiness-checks", render_loop_proof_checks(proof)),
        ],
      )
    None =>
      div(class="loop-proof", [
        div(class="task-message-row-heading", [
          span(class="task-message-id", "Closed Loop Proof"),
          badge("pending", "neutral"),
        ]),
        p(class="detail-copy intent-status", model.platform_loop_proof_status),
      ])
  }
}

///|
fn render_live_readiness(model : AppModel) -> Html {
  match model.latest_moonrobo_live_readiness {
    Some(readiness) =>
      div(class="loop-proof", [
        div(class="task-message-row-heading", [
          span(class="task-message-id", "Live Readiness"),
          badge(readiness.status, status_tone(readiness.status)),
        ]),
        p(
          class="detail-copy intent-status",
          model.moonrobo_live_readiness_status,
        ),
        p(class="detail-copy review-summary", readiness.message),
        div(class="metric-grid readiness-summary", [
          metric("SDK", readiness.ready_for_live_sdk),
          metric("Proof session", readiness.can_run_proof_session),
          metric("Gateway command", readiness.can_submit_gateway_command),
          metric("Physical", readiness.physical_execution_allowed),
          metric("Proof Feedback", readiness.proof_session_feedback_closed),
        ]),
        div(class="evidence-strip work-metrics", [
          key_value("Robot", readiness.robot_id),
          key_value("Bridge", readiness.bridge_id),
          key_value("Runtime", readiness.runtime_status),
          key_value("Calibration", readiness.calibration_status),
        ]),
        div(class="evidence-strip work-metrics", [
          key_value(
            "Bridge URL",
            if readiness.runtime_bridge_base_url == "" {
              "-"
            } else {
              readiness.runtime_bridge_base_url
            },
          ),
          key_value("Health", compact_route(readiness.runtime_health_path)),
          key_value(
            "Validation",
            compact_route(readiness.runtime_validation_session_path),
          ),
          key_value("Revalidate", readiness.calibration_pending_revalidation),
        ]),
        div(class="evidence-strip work-metrics", [
          key_value(
            "Next",
            "\{readiness.next_method} \{compact_route(readiness.next_route)}",
          ),
          key_value("Next Title", readiness.next_title),
          key_value("Proof Sessions", readiness.proof_session_count),
          key_value(
            "Feedback Binding",
            "\{readiness.proof_session_feedback_binding_success_count} / \{readiness.proof_session_feedback_binding_required_count}",
          ),
          key_value(
            "Feedback Status",
            readiness.proof_session_latest_feedback_status,
          ),
          key_value(
            "Latest Session",
            if readiness.latest_proof_session_path == "" {
              "-"
            } else {
              readiness.latest_proof_session_path
            },
          ),
        ]),
        div(class="evidence-strip work-metrics", [
          key_value(
            "Calibration Path",
            compact_route(readiness.calibration_path),
          ),
          key_value(
            "Feedback Message",
            if readiness.proof_session_latest_feedback_message == "" {
              "-"
            } else {
              readiness.proof_session_latest_feedback_message
            },
          ),
        ]),
      ])
    None =>
      div(class="loop-proof", [
        div(class="task-message-row-heading", [
          span(class="task-message-id", "Live Readiness"),
          badge("pending", "neutral"),
        ]),
        p(
          class="detail-copy intent-status",
          model.moonrobo_live_readiness_status,
        ),
      ])
  }
}

///|
fn render_proof_session(model : AppModel) -> Html {
  match model.latest_platform_proof_session {
    Some(session) =>
      div(class="loop-proof", [
        div(class="task-message-row-heading", [
          span(class="task-message-id", "Proof Session"),
          badge(session.status, status_tone(session.status)),
        ]),
        p(
          class="detail-copy intent-status",
          model.platform_proof_session_status,
        ),
        p(class="detail-copy review-summary", session.message),
        div(class="metric-grid readiness-summary", [
          metric("Ready", session.ready),
          metric(
            "Attempts",
            "\{session.attempted_count} / \{session.requested_iterations}",
          ),
          metric("Persisted", session.persisted),
          metric("Stop", session.stop_reason),
          metric(
            "Auto Feedback",
            "\{session.auto_feedback_success_count} / \{session.auto_feedback_attempted_count}",
          ),
          metric("Feedback Status", session.latest_auto_feedback_status),
        ]),
        div(class="evidence-strip work-metrics", [
          key_value("Session", session.session_id),
          key_value("Next", compact_route(session.next_route)),
          key_value("Record", compact_route(session.session_path)),
          key_value(
            "Latest Proof",
            if session.latest_proof_path == "" {
              "-"
            } else {
              compact_route(session.latest_proof_path)
            },
          ),
          key_value(
            "Feedback Message",
            if session.latest_auto_feedback_message == "" {
              "-"
            } else {
              session.latest_auto_feedback_message
            },
          ),
        ]),
      ])
    None =>
      div(class="loop-proof", [
        div(class="task-message-row-heading", [
          span(class="task-message-id", "Proof Session"),
          badge("pending", "neutral"),
        ]),
        p(
          class="detail-copy intent-status",
          model.platform_proof_session_status,
        ),
      ])
  }
}

///|
fn render_live_exercise(model : AppModel) -> Html {
  let closure = render_live_closure(model)
  let history = render_live_exercise_history(model)
  match model.latest_live_exercise {
    Some(exercise) =>
      div(
        class="loop-proof",
        [
          div(class="task-message-row-heading", [
            span(class="task-message-id", "Live Exercise"),
            badge(exercise.status, status_tone(exercise.status)),
          ]),
          p(class="detail-copy intent-status", model.live_exercise_status),
          p(class="detail-copy review-summary", exercise.message),
          div(class="metric-grid readiness-summary", [
            metric("Routine", exercise.command_status),
            metric("Proof", exercise.proof_status),
            metric("Readiness", exercise.readiness_status),
            metric("Persisted", exercise.persisted),
          ]),
          div(class="evidence-strip work-metrics", [
            key_value("Exercise", exercise.exercise_id),
            key_value("Proof Session", exercise.proof_session_id),
            key_value("Next", compact_route(exercise.next_route)),
            key_value("Record", compact_route(exercise.exercise_path)),
            key_value("Memory", compact_route(exercise.memory_path)),
          ]),
          ..closure,
          ..history,
        ],
      )
    None =>
      div(
        class="loop-proof",
        [
          div(class="task-message-row-heading", [
            span(class="task-message-id", "Live Exercise"),
            badge("pending", "neutral"),
          ]),
          p(class="detail-copy intent-status", model.live_exercise_status),
          ..closure,
          ..history,
        ],
      )
  }
}

///|
fn render_live_closure_missing(closure : MoonroboLiveClosureResult) -> String {
  if closure.missing.is_empty() {
    "-"
  } else {
    closure.missing.join(", ")
  }
}

///|
fn render_live_closure(model : AppModel) -> Array[Html] {
  match model.latest_live_closure {
    Some(closure) =>
      [
        div(class="readiness-check", [
          div(class="task-message-row-heading", [
            span(class="task-message-id", "Live Closure"),
            badge(closure.status, status_tone(closure.status)),
          ]),
          p(class="detail-copy intent-status", model.live_closure_status),
          p(class="detail-copy review-summary", closure.message),
          div(class="metric-grid readiness-summary", [
            metric("Closed", closure.closed),
            metric("Missing", closure.missing_count),
            metric("Has Run", closure.has_exercise),
            metric("Runs", closure.exercise_count),
          ]),
          key_value("Exercise", compact_route(closure.exercise_id)),
          key_value("Missing Gates", render_live_closure_missing(closure)),
          key_value("Next", compact_route(closure.next_route)),
          key_value("Record", compact_route(closure.exercise_path)),
        ]),
      ]
    None =>
      [
        div(class="readiness-check", [
          div(class="task-message-row-heading", [
            span(class="task-message-id", "Live Closure"),
            badge("pending", "neutral"),
          ]),
          p(class="detail-copy intent-status", model.live_closure_status),
        ]),
      ]
  }
}

///|
fn render_live_exercise_history_row(
  exercise : MoonroboLiveExerciseResult,
) -> Html {
  div(class="readiness-check", [
    div(class="task-message-row-heading", [
      span(class="task-message-id", exercise.exercise_id),
      badge(exercise.status, status_tone(exercise.status)),
    ]),
    div(class="metric-grid readiness-summary", [
      metric("Routine", exercise.command_status),
      metric("Proof", exercise.proof_status),
      metric("Readiness", exercise.readiness_status),
      metric("Persisted", exercise.persisted),
    ]),
    key_value("Next", compact_route(exercise.next_route)),
    key_value("Record", compact_route(exercise.exercise_path)),
  ])
}

///|
fn render_live_exercise_history(model : AppModel) -> Array[Html] {
  match model.latest_live_exercise_history {
    Some(history) =>
      [
        div(
          class="readiness-checks",
          [
            div(class="task-message-row-heading", [
              span(class="task-message-id", "Live History"),
              badge("\{history.exercise_count} runs", "neutral"),
            ]),
            p(
              class="detail-copy intent-status",
              model.live_exercise_history_status,
            ),
            ..history.exercises.map(render_live_exercise_history_row),
          ],
        ),
      ]
    None =>
      [p(class="detail-copy intent-status", model.live_exercise_history_status)]
  }
}

///|
fn render_proof_session_history(model : AppModel) -> Html {
  match model.latest_platform_proof_sessions {
    Some(history) =>
      div(class="loop-proof", [
        div(class="task-message-row-heading", [
          span(class="task-message-id", "Proof History"),
          badge("\{history.session_count} sessions", "neutral"),
        ]),
        p(
          class="detail-copy intent-status",
          model.platform_proof_sessions_status,
        ),
        div(
          class="readiness-checks",
          history.sessions.map(fn(session) {
            div(class="readiness-check", [
              div(class="task-message-row-heading", [
                span(class="task-message-id", session.session_id),
                badge(session.status, status_tone(session.status)),
              ]),
              key_value(
                "Attempts",
                "\{session.attempted_count} / \{session.requested_iterations}",
              ),
              key_value("Ready", session.ready),
              key_value("Stop", session.stop_reason),
              key_value(
                "Auto Feedback",
                "\{session.auto_feedback_success_count} / \{session.auto_feedback_attempted_count}",
              ),
              key_value("Feedback Status", session.latest_auto_feedback_status),
              key_value("Next", compact_route(session.next_route)),
              key_value("Record", compact_route(session.session_path)),
            ])
          }),
        ),
      ])
    None =>
      div(class="loop-proof", [
        div(class="task-message-row-heading", [
          span(class="task-message-id", "Proof History"),
          badge("pending", "neutral"),
        ]),
        p(
          class="detail-copy intent-status",
          model.platform_proof_sessions_status,
        ),
      ])
  }
}

///|
fn render_platform_readiness(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Html {
  let execution_rows = match model.latest_task_execution_proof {
    Some(proof) =>
      [
        key_value("Execution Proof", proof.latest_status),
        key_value("Proof Message", proof.message),
        key_value("Latest Task", proof.latest_task_id),
        key_value(
          "Latest Snapshot",
          if proof.latest_snapshot_id == "" {
            "-"
          } else {
            proof.latest_snapshot_id
          },
        ),
        key_value(
          "Verified",
          "\{proof.verified_count} / \{proof.execution_count}",
        ),
        key_value("Bridge", proof.latest_bridge_status),
        key_value(
          "Runtime",
          "\{proof.latest_runtime_status} / persisted \{proof.latest_runtime_health_persisted}",
        ),
      ]
    None => [key_value("Execution Proof", "not loaded")]
  }
  match model.latest_platform_readiness {
    Some(report) =>
      panel(
        "readiness-panel",
        "MoonRobo",
        "Platform Readiness",
        badge(report.status, status_tone(report.status)),
        [
          current_restriction(model),
          p(class="detail-copy intent-status", model.platform_readiness_status),
          div(class="metric-grid readiness-summary", [
            metric("Pass", "\{report.pass_count}"),
            metric("Fail", "\{report.fail_count}"),
            metric("Turns", "\{report.conversation_turn_count}"),
            metric("Memory", "\{report.memory_card_count}"),
            metric("Tools", "\{report.registered_capability_count}"),
            metric("Exec", "\{report.task_execution_count}"),
          ]),
          div(class="evidence-strip work-metrics", [
            key_value("Robot", report.robot_id),
            key_value("Runtime", report.latest_runtime_status),
            key_value("Root", report.root),
            key_value("Report", report.report_id),
          ]),
          render_live_readiness(model),
          render_live_exercise(model),
          render_loop_proof(model),
          render_proof_session(model),
          render_proof_session_history(model),
          div(class="evidence-strip work-metrics", execution_rows),
          div(class="command-actions", [
            button(
              class="command-button",
              type_="button",
              disabled=model.bootstrapping_platform || model.loading,
              on_click=dispatch(BootstrapPlatform),
              platform_bootstrap_button_label(model),
            ),
            button(
              class="command-button",
              type_="button",
              disabled=model.proving_runtime || model.loading,
              on_click=dispatch(ProveRuntime),
              platform_runtime_proof_button_label(model),
            ),
            button(
              class="command-button",
              type_="button",
              disabled=model.proving_loop || model.loading,
              on_click=dispatch(ProveLoop),
              platform_loop_proof_button_label(model),
            ),
            button(
              class="command-button",
              type_="button",
              disabled=model.running_proof_session ||
                model.loading ||
                model.task_message.trim().to_owned() == "",
              on_click=dispatch(RunProofSession),
              platform_proof_session_button_label(model),
            ),
          ]),
          div(
            class="readiness-checks",
            render_readiness_plan(model.latest_platform_readiness_plan),
          ),
          div(class="readiness-checks", render_readiness_checks(report)),
        ],
      )
    None =>
      panel(
        "readiness-panel",
        "MoonRobo",
        "Platform Readiness",
        badge("pending", "neutral"),
        [
          current_restriction(model),
          p(class="detail-copy intent-status", model.platform_readiness_status),
          div(class="metric-grid readiness-summary", [
            metric("Pass", "-"),
            metric("Fail", "-"),
            metric("Turns", "-"),
            metric("Memory", "-"),
            metric("Tools", "-"),
            metric("Exec", "-"),
          ]),
          render_live_readiness(model),
          render_live_exercise(model),
          render_loop_proof(model),
          render_proof_session(model),
          render_proof_session_history(model),
          div(class="command-actions", [
            button(
              class="command-button",
              type_="button",
              disabled=model.bootstrapping_platform || model.loading,
              on_click=dispatch(BootstrapPlatform),
              platform_bootstrap_button_label(model),
            ),
            button(
              class="command-button",
              type_="button",
              disabled=model.proving_runtime || model.loading,
              on_click=dispatch(ProveRuntime),
              platform_runtime_proof_button_label(model),
            ),
            button(
              class="command-button",
              type_="button",
              disabled=model.proving_loop || model.loading,
              on_click=dispatch(ProveLoop),
              platform_loop_proof_button_label(model),
            ),
            button(
              class="command-button",
              type_="button",
              disabled=model.running_proof_session ||
                model.loading ||
                model.task_message.trim().to_owned() == "",
              on_click=dispatch(RunProofSession),
              platform_proof_session_button_label(model),
            ),
          ]),
        ],
      )
  }
}

///|
fn render_telemetry(snapshot : @cockpit.CockpitSnapshot) -> Html {
  let telemetry = snapshot.telemetry
  panel(
    "telemetry-panel",
    "Telemetry",
    match snapshot.telemetry_source {
      Some(Sample) => "Sample telemetry"
      Some(Recorded) => "Recorded telemetry"
      Some(Live) => "Latest Frame"
      None => "Unknown telemetry source"
    },
    if !(snapshot.telemetry_source is Some(Live)) {
      badge("Offline", "neutral")
    } else {
      badge(
        telemetry.mode,
        status_tone(if telemetry.errors > 0 { "error" } else { "ok" }),
      )
    },
    [
      div(class="metric-grid wide", [
        metric("Frame", telemetry.frame_id),
        metric("Captured", recorded_time("\{telemetry.captured_at_ms}")),
        metric("Errors", "\{telemetry.errors}"),
        metric("IMU", if telemetry.imu_available { "yes" } else { "no" }),
        metric("Operator", "\{telemetry.operator_input_fields}"),
        metric("Joints", "\{telemetry.joints}"),
      ]),
    ],
  )
}

///|
fn render_receipt(snapshot : @cockpit.CockpitSnapshot) -> Html {
  let receipt = snapshot.latest_receipt
  panel(
    "receipt-panel",
    "Evidence",
    "Latest Receipt",
    badge("\{snapshot.receipt_count} receipts", "neutral"),
    [
      key_value("Receipt ID", receipt_id_label(receipt)),
      key_value("Status", receipt_status_label(receipt)),
      key_value("Capability", receipt_capability_label(receipt)),
      key_value("Started", receipt_started_label(receipt)),
      key_value("Bridge Error", receipt_bridge_error_label(receipt)),
    ],
  )
}

///|
fn render_status(model : AppModel) -> Html {
  let status = model.moongate_status
  panel(
    "status-panel",
    "MoonGate",
    "Suite Status",
    badge(status.status, status_tone(status.status)),
    [
      div(class="metric-grid wide", [
        metric("Receipts", "\{status.receipt_count}"),
        metric("Observations", "\{status.observation_count}"),
        metric("Reviews", "\{status.process_review_count}"),
      ]),
      key_value("Availability", status.availability),
      key_value("Bridge", status.bridge_state),
      key_value("Replay", status.latest_replay_path),
    ],
  )
}

///|
fn render_source_status(model : AppModel) -> Html {
  let error = match model.error {
    Some(message) => [span(class="source-error", message)]
    None => []
  }
  div(
    class="source-status",
    [
      span(class="source-label", "Source: \{model.last_source}"),
      span(class="source-label", loading_label(model)),
      ..error,
    ],
  )
}

///|
fn render_app(dispatch : @rabbita.Emit[Msg], model : AppModel) -> Html {
  render_cockpit_shell(dispatch, model)
}
