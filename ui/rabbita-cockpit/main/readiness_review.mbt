///|
fn check_label(code : String) -> String {
  match code {
    "robobook-ready" => "RoboBook files"
    "task-message-present" => "Saved tasks"
    "moonbook-memory-ready" => "Robot memory"
    "tool-registry-ready" => "Tool registry"
    "bridge-contract-ready" => "Bridge permissions"
    "runtime-health-ready" => "Runtime health"
    "runtime-calibration-clear" => "Runtime calibration"
    "runtime-validation-current" => "Runtime validation"
    "task-execution-ready" => "Execution records"
    _ => code
  }
}

///|
// The plan ranks failures. Its routes include writes, so the only actions
// offered beside a check are navigation or an explicit read.
fn check_inspection(code : String) -> (String, String, Msg) {
  match code {
    "task-message-present" => ("Open chat", "chat", OpenInspection("chat"))
    "task-execution-ready" =>
      ("View history", "history", OpenInspection("history"))
    "bridge-contract-ready"
    | "runtime-health-ready"
    | "runtime-calibration-clear"
    | "runtime-validation-current" =>
      ("Inspect connection", "connection", OpenInspection("connection"))
    _ => ("Refresh evidence", "refresh", RefreshSnapshot)
  }
}

///|
fn check_link(dispatch : @rabbita.Emit[Msg], code : String) -> Html {
  let (label, glyph, action) = check_inspection(code)
  button(
    class="command-button diagnostic-inspect",
    type_="button",
    on_click=dispatch(action),
    [robo_glyph(glyph), span(label)],
  )
}

///|
fn check_row(check : @readiness.ReadinessCheck) -> Html {
  div(class="diagnostic-row", [
    @html.h3(check_label(check.code)),
    p(class="detail-copy", check.message),
    if check.path != "" {
      @html.code(class="diagnostic-path", check.path)
    } else {
      span("")
    },
  ])
}

///|
fn render_check_review(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  report : @readiness.PlatformReadinessReport,
  rows : Array[Html],
) -> Html {
  let mut first = ""
  if model.latest_platform_readiness_plan is Some(plan) &&
    plan.report_id == report.report_id &&
    plan.next_action is Some(action) {
    first = action.check_code
  }
  if !model.snapshot.sidecar.command_available &&
    report.checks.any(c => {
      c.status == "fail" && c.code == "bridge-contract-ready"
    }) &&
    first != "robobook-ready" {
    first = "bridge-contract-ready"
  }
  let failures = report.checks.filter(c => c.status != "pass")
  let passed = report.checks.filter(c => c.status == "pass")
  let complete = report.ready &&
    report.status == "ready" &&
    report.fail_count == 0 &&
    report.pass_count == report.check_count &&
    report.check_count == passed.length() &&
    !passed.is_empty() &&
    failures.is_empty()
  if failures.get(0) is Some(default_check) {
    let lead = failures
      .iter()
      .find_first(c => c.code == first)
      .unwrap_or(default_check)
    rows.push(
      div(class="diagnostic-lead", [
        check_row(lead),
        check_link(dispatch, lead.code),
      ]),
    )
    let others = failures.filter(c => c != lead)
    if !others.is_empty() {
      rows.push(
        disclosure("Other checks needing attention", others.map(check_row)),
      )
    }
  } else if complete {
    rows.push(p(class="detail-copy", "All reported platform checks passed."))
  } else {
    rows.push(
      div(class="diagnostic-lead", [
        p(class="detail-copy", "The readiness report is incomplete."),
        check_link(dispatch, ""),
      ]),
    )
  }
  if !passed.is_empty() {
    rows.push(disclosure("Passed checks", passed.map(check_row)))
  }
  if complete || (!failures.is_empty() && report.status == "blocked") {
    badge(report.status, status_tone(report.status))
  } else {
    badge("Incomplete", "warning")
  }
}

///|
fn readiness_controls(dispatch : @rabbita.Emit[Msg], model : AppModel) -> Html {
  div(class="command-actions diagnostic-controls", [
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
  ])
}

///|
fn readiness_report_details(
  model : AppModel,
  report : @readiness.PlatformReadinessReport,
) -> Html {
  disclosure("Readiness report", [
    p(class="detail-copy", model.platform_readiness_status),
    div(class="metric-grid readiness-summary", [
      metric("Pass", "\{report.pass_count}"),
      metric("Fail", "\{report.fail_count}"),
      metric("Turns", "\{report.conversation_turn_count}"),
      metric("Memory", "\{report.memory_card_count}"),
      metric("Tools", "\{report.registered_capability_count}"),
      metric("Exec", "\{report.task_execution_count}"),
    ]),
    div(class="evidence-strip work-metrics", [
      key_value("Robot", report.robot_id, technical=true),
      key_value("Runtime", report.latest_runtime_status),
      key_value("Root", report.root, technical=true),
      key_value("Report", report.report_id, technical=true),
    ]),
    div(
      class="readiness-checks",
      report.checks.map(check => key_value(check.code, check.status)),
    ),
    if model.latest_platform_readiness_plan is Some(plan) &&
      plan.report_id == report.report_id {
      div(class="readiness-checks", render_readiness_plan(Some(plan)))
    } else {
      span("")
    },
  ])
}

///|
fn render_platform_readiness(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Html {
  let rows = [current_restriction(model)]
  let history = render_execution_history(dispatch, model, summary=true)
  let review_first = operator_block(model) is Some(OutcomeUnknown)
  if review_first {
    rows.push(history)
  }
  let unavailable = model.error is Some(_) ||
    model.last_source == "sample fallback"
  let report = match model.latest_platform_readiness {
    Some(value) if !unavailable &&
      !model.loading &&
      value.root == model.snapshot.robot.root &&
      value.robot_id == model.snapshot.robot.robot_id => Some(value)
    _ => None
  }
  let chip = match report {
    Some(value) => render_check_review(dispatch, model, value, rows)
    None if model.loading ||
      (
        !unavailable &&
        model.latest_platform_readiness is None &&
        model.pending_reports > 0 &&
        !model.platform_readiness_status.has_prefix(
          "Platform readiness rejected",
        )
      ) => badge("Loading", "neutral")
    _ => {
      rows.push(
        div(class="diagnostic-lead", [
          p(
            class="detail-copy",
            if !unavailable && model.latest_platform_readiness is Some(_) {
              "The report belongs to a different robot or RoboBook."
            } else {
              "The readiness report is unavailable."
            },
          ),
          check_link(dispatch, ""),
        ]),
      )
      badge("Unavailable", "warning")
    }
  }
  if !review_first {
    rows.push(history)
  }
  if report is Some(value) {
    rows.push(readiness_report_details(model, value))
  }
  rows.push(
    disclosure("Live checks and exercise history", [
      render_live_readiness(model),
      render_live_exercise(model),
    ]),
  )
  rows.push(
    disclosure("Loop and session reports", [
      render_loop_proof(model),
      render_proof_session(model),
      render_proof_session_history(model),
    ]),
  )
  for
    status in [
      model.platform_readiness_status,
      model.platform_loop_proof_status,
      model.platform_proof_session_status,
    ] {
    if status.contains(" rejected: ") {
      rows.push(
        p(class="detail-copy", attrs=@html.Attrs::build().role("alert"), status),
      )
    }
  }
  rows.push(readiness_controls(dispatch, model))
  panel("readiness-panel", "MoonRobo", "Platform Readiness", chip, rows)
}
