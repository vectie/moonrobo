///|
// Snapshot IDs are useful for discovery. Keep the selected receipt and
// dispatch bound to the same row if the current report changes on refresh.
fn ExecutionAttempt::record_key(self : ExecutionAttempt) -> String {
  let s = self.snapshot
  ToJson::to_json([
    s.task_id,
    s.snapshot_id.unwrap_or(""),
    s.receipt_id.unwrap_or(""),
    s.bridge_request_id.unwrap_or(""),
    s.captured_at_ms.unwrap_or(""),
    self.snapshot_path.unwrap_or(""),
    self.robot_id.unwrap_or(""),
    self.bridge_id.unwrap_or(""),
  ]).stringify()
}

///|
fn ExecutionAttempt::selection(self : ExecutionAttempt) -> HistoryFilter {
  {
    ..empty_history_filter(),
    query: self.snapshot.snapshot_id.unwrap_or(""),
    exact_snapshot: true,
    selected_key: Some(self.record_key()),
  }
}

///|
fn review_count(model : AppModel) -> Int32 {
  match model.latest_task_execution_proof {
    None => 0
    Some(proof) =>
      proof.open_attempts.count_if(row => {
        row.relevant(model.snapshot.robot.robot_id)
      })
  }
}

///|
fn review_filter(model : AppModel) -> HistoryFilter {
  let choose = { ..empty_history_filter(), unresolved_only: true, }
  guard model.latest_task_execution_proof is Some(proof) &&
    proof.error is None &&
    proof.complete else {
    return choose
  }
  guard proof.open_attempts.filter(row => {
      row.relevant(model.snapshot.robot.robot_id)
    })
    is [only] else {
    return choose
  }
  let filter = attempt_filter(only.snapshot)
  guard filter.exact_snapshot &&
    filter.matches(proof.open_attempts).length() == 1 &&
    filter.matches(proof.closed_attempts).is_empty() else {
    return choose
  }
  only.selection()
}

///|
fn ExecutionAttempt::assessment(self : ExecutionAttempt) -> String {
  if self.status == "failed" {
    "Execution failed"
  } else if self.status == "verified" &&
    self.verified == Some(true) &&
    !self.needs_review() {
    "Verified"
  } else {
    "Needs review"
  }
}

///|
fn ExecutionAttempt::feedback(self : ExecutionAttempt) -> String {
  match self.command_outcome_status {
    Some("feedback-missing") => "Missing"
    Some("feedback-stale") => "Stale"
    Some("feedback-invalid" | "feedback-error") => "Invalid feedback"
    Some("feedback-mismatch" | "receipt-mismatch" | "dispatch-mismatch") =>
      "Conflicting evidence"
    _ if self.command_outcome_verified == Some(true) => "Verified"
    _ => "Unconfirmed"
  }
}

///|
fn ExecutionAttempt::reason(self : ExecutionAttempt) -> String? {
  let message = if self.needs_review() &&
    self.command_outcome_verified != Some(true) {
    self.command_outcome_message.unwrap_or(self.message.unwrap_or(""))
  } else {
    self.message.unwrap_or("")
  }
  if message != "" {
    Some(message)
  } else if self.needs_review() {
    Some("The saved evidence does not confirm the outcome.")
  } else {
    None
  }
}

///|
fn attempt_value(value : String?, class~ : String = "") -> Html {
  match value {
    None | Some("") => span(class~, "Unknown")
    Some(text) =>
      span(
        class="attempt-id \{class}",
        attrs=@html.Attrs::build().data_set("i18n-scope", "technical"),
        text,
      )
  }
}

///|
fn attempt_field(name : String, content : Html) -> Html {
  div(class="attempt-field", [span(class="attempt-label", name), content])
}

///|
fn attempt_facts(row : ExecutionAttempt, full~ : Bool = false) -> Html {
  let s = row.snapshot
  let facts = [
    attempt_field(
      "Receipt",
      attempt_value(s.receipt_id, class="attempt-receipt"),
    ),
    attempt_field("Feedback", span(class="attempt-feedback", row.feedback())),
  ]
  if full {
    facts.push(
      attempt_field("Bridge request", attempt_value(s.bridge_request_id)),
    )
  }
  facts.push(attempt_field("Robot on record", attempt_value(row.robot_id)))
  facts.push(attempt_field("Snapshot", attempt_value(s.snapshot_id)))
  if full {
    facts.push(
      attempt_field(
        "Captured",
        span(recorded_time(s.captured_at_ms.unwrap_or(""))),
      ),
    )
    facts.push(attempt_field("Bridge", attempt_value(row.bridge_id)))
  }
  div(class="attempt-facts", facts)
}

///|
fn attempt_detail(row : ExecutionAttempt) -> Html {
  let s = row.snapshot
  let parts = [
    div(class="attempt-title", [
      h2([attempt_value(Some(s.task_id))]),
      attempt_outcome(row),
    ]),
    attempt_facts(row, full=true),
  ]
  if row.reason() is Some(reason) {
    parts.push(p(class="attempt-reason", reason))
  }
  parts.push(
    @html.details(class="workspace-details attempt-files", [
      @html.summary([robo_glyph("details"), span("Source files")]),
      div(class="workspace-details-body", [
        attempt_reference("Snapshot file", row.snapshot_path),
        attempt_reference("Receipt file", s.receipt_path),
        attempt_reference("Dispatch file", s.dispatch_path),
        attempt_reference("Physical feedback", s.physical_feedback_path),
      ]),
    ]),
  )
  div(
    class="execution-attempt attempt-detail",
    attrs=@html.Attrs::build().tabindex(-1),
    parts,
  )
}

///|
fn attempt_outcome(row : ExecutionAttempt) -> Html {
  span(
    class=if row.needs_review() {
      "attempt-status needs-review"
    } else {
      "attempt-status"
    },
    row.assessment(),
  )
}

///|
fn attempt_line(row : ExecutionAttempt, task~ : Bool) -> Html {
  let s = row.snapshot
  span(class="attempt-line", [
    if task {
      attempt_value(Some(s.task_id))
    } else {
      attempt_value(s.snapshot_id)
    },
    attempt_outcome(row),
    attempt_value(s.receipt_id),
    span(class="attempt-time", recorded_time(s.captured_at_ms.unwrap_or(""))),
  ])
}

///|
fn attempt_link(dispatch : @rabbita.Emit[Msg], row : ExecutionAttempt) -> Html {
  button(
    class="attempt-link",
    type_="button",
    attrs=@html.Attrs::build().data_set("attempt-key", row.record_key()),
    on_click=dispatch(FilterHistory(row.selection())),
    [attempt_line(row, task=true)],
  )
}

///|
fn render_attempt_overview(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Html {
  guard model.latest_task_execution_proof is Some(proof) else {
    return span("")
  }
  let robot = model.snapshot.robot.robot_id
  let pending = proof.open_attempts.filter(row => row.relevant(robot))
  let overview : Array[Html] = []
  if !proof.complete && !pending.is_empty() {
    overview.push(
      p(
        class="attempt-reason",
        "Last known unresolved attempts. Current status is unconfirmed.",
      ),
    )
  }
  if pending is [only] {
    overview.push(h2([attempt_value(Some(only.snapshot.task_id))]))
    overview.push(attempt_facts(only))
  } else if !pending.is_empty() {
    overview.push(
      h2([span("Unresolved attempts"), span(" (\{pending.length()})")]),
    )
    for row in pending.iter().take(4) {
      overview.push(attempt_link(dispatch, row))
    }
  }
  let recent = proof.closed_attempts
    .iter()
    .filter(row => {
      row.relevant(robot) &&
      recorded_time(row.snapshot.captured_at_ms.unwrap_or("")) != "Unavailable"
    })
    .take(3)
    .collect()
  if !recent.is_empty() || proof.execution_count > 0 {
    overview.push(
      div(class="attempt-title recent-heading", [
        if recent.is_empty() {
          span("")
        } else {
          h2("Recent work")
        },
        button(
          class="attempt-all",
          type_="button",
          on_click=dispatch(OpenInspection("history")),
          if proof.complete {
            [span("View all attempts"), span(" (\{proof.execution_count})")]
          } else {
            [span("View history")]
          },
        ),
      ]),
    )
    for row in recent {
      overview.push(attempt_link(dispatch, row))
    }
  }
  div(class="attempt-overview", overview)
}
