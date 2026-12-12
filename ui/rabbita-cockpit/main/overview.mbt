///|
// The overview links to inspections. Even with current live evidence, only
// the command editor may offer an approval or execution step.
fn overview_title(model : AppModel, reason : OperatorBlock?) -> Html {
  let title = match reason {
    Some(LoadingEvidence) => "Checking workspace evidence…"
    Some(HostUnavailable) => "Workspace unavailable"
    Some(HistoryUnavailable) => "Execution history unavailable"
    Some(OutcomeUnknown) =>
      if review_count(model) == 1 {
        "One attempt needs review"
      } else {
        "Attempts need review"
      }
    Some(StaleFrame) => "No fresh telemetry"
    Some(RecordedOnly) => "Recorded telemetry"
    Some(SampleOnly | MissingBridge) => "Work offline"
    Some(ReadOnly | Unverified) => "Check readiness"
    None =>
      if model.walk_executed {
        "Command recorded"
      } else {
        "Prepare a command"
      }
  }
  h2(class="work-title", title)
}

///|
fn saved_work_slot() -> Html {
  @html.aside(id="saved-work", ([] : Array[Html]))
}

///|
fn overview_link(
  dispatch : @rabbita.Emit[Msg],
  glyph : String,
  label : String,
  action : Msg,
  value~ : String = "",
) -> Html {
  button(
    class="work-link",
    type_="button",
    attrs=@html.Attrs::build().data_set("work-link", glyph),
    on_click=dispatch(action),
    [robo_glyph(glyph), span(label), span(class="work-value", value)],
  )
}

///|
fn render_operator_overview(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Html {
  let reason = if model.latest_task_execution_proof is None &&
    model.last_source != "sample fallback" &&
    model.error is None {
    Some(LoadingEvidence)
  } else {
    operator_block(model)
  }
  let offline = reason is Some(SampleOnly | MissingBridge | RecordedOnly)
  let urgent = reason
    is Some(
      OutcomeUnknown
      | HistoryUnavailable
      | HostUnavailable
      | StaleFrame
      | LoadingEvidence,
    )
  let message = match reason {
    Some(LoadingEvidence) => ""
    Some(HostUnavailable) => "Refresh to check the connection."
    Some(StaleFrame) => "Refresh before continuing."
    Some(MissingBridge) if sample_frame(model.snapshot) =>
      "This sample has no live connection. Try the simulator without moving a robot."
    Some(block) => block.guidance()
    None =>
      if model.walk_executed {
        "Inspect the receipt before starting another command."
      } else {
        "Review the motion and its limits before requesting approval."
      }
  }
  let lead = [
    div(class="work-brief", [
      overview_title(model, reason),
      p(class="work-reason", attrs=@html.Attrs::build().role("status"), message),
    ]),
  ]
  if !(reason is Some(LoadingEvidence)) {
    lead.push(
      div(class="work-actions", [
        if reason is None && model.walk_executed {
          button(
            class="operator-next-action",
            type_="button",
            on_click=dispatch(OpenInspection("history")),
            "View all attempts",
          )
        } else {
          operator_flow_action(dispatch, model, 0)
        },
        if offline {
          button(
            class="work-secondary",
            type_="button",
            on_click=dispatch(OpenInspection("connection")),
            "Check connection",
          )
        } else {
          span("")
        },
      ]),
    )
  }
  let parts : Array[Html] = []
  if !urgent {
    parts.push(saved_work_slot())
  }
  parts.push(
    section(
      class=if reason is Some(OutcomeUnknown) {
        "work-lead needs-review"
      } else {
        "work-lead"
      },
      lead,
    ),
  )
  parts.push(render_attempt_overview(dispatch, model))
  if urgent {
    parts.push(saved_work_slot())
  }
  if !urgent {
    let links = []
    if model.latest_task_execution_proof is Some({ execution_count: 0, .. }) {
      links.push(
        overview_link(
          dispatch,
          "history",
          "View history",
          OpenInspection("history"),
          value="No executions recorded.",
        ),
      )
    }
    if model.latest_task_message_ledger is Some(ledger) &&
      !ledger.messages.is_empty() {
      links.push(
        overview_link(
          dispatch,
          "chat",
          "Saved messages",
          OpenInspection("chat"),
          value=ledger.message_count,
        ),
      )
    }
    links.push(
      overview_link(dispatch, "robot", "Robot preview", OpenInspection("model")),
    )
    parts.push(section(class="work-links", links))
  }
  div(class=if urgent { "overview urgent" } else { "overview" }, parts)
}

///|
fn recorded_overview(dispatch : @rabbita.Emit[Msg]) -> Html {
  div(class="overview", [
    saved_work_slot(),
    section(class="work-lead", [
      div(class="work-brief", [
        h2(class="work-title", "Recorded experiments"),
        p(
          class="work-reason",
          "Review Unitree G1 trials and inspect the first failure.",
        ),
      ]),
      button(
        class="operator-next-action",
        type_="button",
        on_click=dispatch(SelectCockpitView("data")),
        "View experiments",
      ),
    ]),
    section(class="work-links", [
      overview_link(dispatch, "robot", "Robot preview", OpenInspection("model")),
      overview_link(dispatch, "history", "Open replay", OpenRobotReplay),
    ]),
  ])
}
