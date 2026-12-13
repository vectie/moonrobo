///|
#cfg(target="js")
fn initial_robot_context() -> String {
  let preference = @host.global_value("__MOONROBO_ROBOT_CONTEXT")
  if @host.truthy(preference) {
    @host.string(preference)
  } else {
    "workspace"
  }
}

///|
#cfg(not(target="js"))
fn initial_robot_context() -> String {
  "workspace"
}

///|
#cfg(target="js")
fn persist_robot_context(value : String) -> Unit {
  ignore(
    @host.optional_invoke(@host.global_value("__moonroboRememberRobot"), [
      @host.v(value),
    ]),
  )
}

///|
#cfg(not(target="js"))
fn persist_robot_context(_value : String) -> Unit {
  ()
}

///|
fn remember_robot_context(value : String) -> @rabbita.Cmd {
  @cmd.custom_cmd(_ => persist_robot_context(value), kind=@cmd.after_render)
}

///|
fn render_robot_selector(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Html {
  let workspace = if model.last_source == "sample fallback" {
    "Workspace robot"
  } else {
    model.snapshot.robot.label
  }
  let name = if model.robot_context == "g1-simulation" {
    "Unitree G1"
  } else {
    workspace
  }
  @html.label(class="robot-picker", [
    @html.span(
      class="robot-name",
      attrs=@html.Attrs::build()
        .aria_hidden("true")
        .data_set(
          "i18n-scope",
          if model.last_source == "sample fallback" {
            "system"
          } else {
            "content"
          },
        ),
      name,
    ),
    @html.select(
      id="workspace-robot",
      class="robot-switch",
      title="Robot",
      attrs=@html.Attrs::build().aria_label("Robot"),
      on_change=value => dispatch(SelectRobotContext(value)),
      [
        @html.option(
          value="g1-simulation",
          selected=model.robot_context == "g1-simulation",
          "Unitree G1",
        ),
        @html.option(
          value="workspace",
          attrs=@html.Attrs::build().data_set(
            "i18n-scope",
            if model.last_source == "sample fallback" {
              "system"
            } else {
              "content"
            },
          ),
          selected=model.robot_context == "workspace",
          workspace,
        ),
      ],
    ),
  ])
}

///|
fn render_robot_empty(
  dispatch : @rabbita.Emit[Msg],
  recorded~ : Bool,
  title~ : String = "No connected controls",
) -> Html {
  div(class="robot-context-empty", [
    robo_glyph(if recorded { "connection" } else { "history" }),
    h2(if recorded { title } else { "No experiments for this robot" }),
    p(
      if recorded {
        "Unitree G1 · recorded simulation"
      } else {
        "Recordings are available for Unitree G1."
      },
    ),
    button(
      class="lw-primary",
      type_="button",
      on_click=dispatch(
        SelectRobotContext(if recorded { "workspace" } else { "g1-simulation" }),
      ),
      if recorded {
        "Switch to workspace robot"
      } else {
        "View Unitree G1"
      },
    ),
  ])
}

///|
fn render_recorded_robot(dispatch : @rabbita.Emit[Msg]) -> Html {
  div(class="recorded-robot-panel", [
    div(class="recorded-robot-toolbar", [
      button(
        class="lw-primary",
        type_="button",
        on_click=dispatch(OpenRobotReplay),
        [robo_glyph("history"), span("Open replay")],
      ),
    ]),
    div(id="recorded-robot-slot", ([] : Array[Html])),
  ])
}
