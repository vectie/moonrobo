///|
// Keep just the identity and evidence references used by the cockpit.
// Older hosts can supply only a latest record. Its absence proves nothing.
#derive(FromJson)
priv struct AttemptSnapshot {
  task_id : String
  snapshot_id : String?
  receipt_id : String?
  bridge_request_id : String?
  captured_at_ms : String?
  physical_feedback_path : String?
  receipt_path : String?
  dispatch_path : String?
}

///|
#derive(FromJson)
priv struct ExecutionAttempt {
  snapshot : AttemptSnapshot
  status : String
  message : String?
  snapshot_path : String?
  robot_id : String?
  bridge_id : String?
  command_outcome_status : String?
  command_outcome_verified : Bool?
  command_outcome_message : String?
  verified : Bool?
  unresolved : Bool?
}

///|
#derive(FromJson)
priv struct ExecutionReport {
  execution_count : Int32
  verified_count : Int32
  latest_snapshot_id : String
  latest : ExecutionAttempt?
  executions : Array[ExecutionAttempt]?
}

///|
struct TaskExecutionProofResult {
  error : String?
  execution_count : Int32
  verified_count : Int32
  latest_snapshot_id : String
  latest : ExecutionAttempt?
  open_attempts : Array[ExecutionAttempt]
  closed_attempts : Array[ExecutionAttempt]
  complete : Bool
}

///|
priv struct HistoryFilter {
  query : String
  exact_snapshot : Bool
  selected_key : String?
  unresolved_only : Bool
  limit : Int32
}

///|
const HISTORY_PAGE_SIZE : Int32 = 10

///|
fn empty_history_filter() -> HistoryFilter {
  {
    query: "",
    exact_snapshot: false,
    selected_key: None,
    unresolved_only: false,
    limit: HISTORY_PAGE_SIZE,
  }
}

///|
fn ExecutionAttempt::needs_review(self : ExecutionAttempt) -> Bool {
  self.unresolved.unwrap_or(
    self.status != "failed" &&
    !(self.status == "verified" && self.verified == Some(true)),
  )
}

///|
fn ExecutionAttempt::relevant(self : ExecutionAttempt, robot : String) -> Bool {
  match (self.command_outcome_status, self.robot_id) {
    (Some("identity-unconfirmed" | "receipt-mismatch" | "dispatch-mismatch"), _) =>
      true
    (_, None | Some("")) => true
    (_, Some(id)) => id == robot
  }
}

///|
// Keep the last unresolved rows visible through a failed refresh. Never
// carry a prior success, a verified count or permission into the new read.
fn interrupted_history(
  model : AppModel,
  error : String?,
) -> TaskExecutionProofResult {
  let pending = match model.latest_task_execution_proof {
    Some(previous) => previous.open_attempts
    None => []
  }
  {
    error,
    execution_count: pending.length(),
    verified_count: 0,
    latest_snapshot_id: "",
    latest: None,
    open_attempts: pending,
    closed_attempts: [],
    complete: false,
  }
}

///|
fn TaskExecutionProofResult::needs_review(
  self : TaskExecutionProofResult,
  robot : String,
) -> Bool {
  self.open_attempts.any(attempt => attempt.relevant(robot))
}

///|
fn parse_task_execution_proof_payload(
  json : Json,
) -> Result[TaskExecutionProofResult, String] {
  let report : ExecutionReport = @json.from_json(json) catch {
    _ => return Err("Invalid task execution proof response")
  }
  let rows = match report.executions {
    Some(rows) => rows
    None =>
      match report.latest {
        Some(latest) => [latest]
        None => []
      }
  }
  // The host orders by numeric time, with unknown times first. Keep all
  // receipts newest first and never infer a latest record from array position.
  let open_attempts = []
  let closed_attempts = []
  for row in rows.rev_iter() {
    if row.needs_review() {
      open_attempts.push(row)
    } else {
      closed_attempts.push(row)
    }
  }
  Ok({
    error: None,
    execution_count: report.execution_count,
    verified_count: report.verified_count,
    latest_snapshot_id: report.latest_snapshot_id,
    latest: report.latest,
    open_attempts,
    closed_attempts,
    complete: report.execution_count == rows.length() &&
    (report.executions is Some(_) || report.execution_count == 0),
  })
}

///|
fn fetch_task_execution_proof(dispatch : (Msg) -> Cmd, url : String) -> Cmd {
  http_get_json(
    url,
    dispatch,
    result => TaskExecutionProofLoaded(result),
    parse_task_execution_proof_payload,
  )
}

///|
fn attempt_reference(label : String, value : String?) -> Html {
  match value {
    None | Some("") => key_value(label, "Unavailable")
    Some(s) => key_value(label, s, technical=true)
  }
}

///|
fn HistoryFilter::matches(
  self : HistoryFilter,
  rows : Array[ExecutionAttempt],
) -> Array[ExecutionAttempt] {
  if self.selected_key is Some(key) {
    return rows.filter(row => {
      row.snapshot.snapshot_id.unwrap_or("") == self.query &&
      row.record_key() == key
    })
  }
  if self.exact_snapshot {
    return rows.filter(row => row.snapshot.snapshot_id == Some(self.query))
  }
  let query = self.query.trim().to_lower().to_owned()
  if query == "" {
    return rows
  }
  rows.filter(row => {
    let s = row.snapshot
    s.task_id.to_lower().contains(query) ||
    s.receipt_id.unwrap_or("").to_lower().contains(query) ||
    s.snapshot_id.unwrap_or("").to_lower().contains(query)
  })
}

///|
fn attempt_filter(s : AttemptSnapshot) -> HistoryFilter {
  match s.snapshot_id {
    Some(id) if id != "" =>
      { ..empty_history_filter(), query: id, exact_snapshot: true, }
    _ => { ..empty_history_filter(), query: s.task_id, }
  }
}

///|
fn history_search(
  dispatch : @rabbita.Emit[Msg],
  filter : HistoryFilter,
  count : Int32,
  total : Int32,
) -> Html {
  div(class="history-filter", [
    text_field("Task, receipt or snapshot ID", filter.query, query => {
      dispatch(FilterHistory({ ..empty_history_filter(), query, }))
    }),
    button(
      class="command-button history-clear",
      type_="button",
      disabled=filter.query == "" &&
        !filter.unresolved_only &&
        !filter.exact_snapshot,
      on_click=dispatch(FilterHistory(empty_history_filter())),
      "Clear filter",
    ),
    div(attrs=@html.Attrs::build().role("status"), [
      key_value("Matching attempts", "\{count} / \{total}"),
    ]),
  ])
}

///|
fn history_row(
  dispatch : @rabbita.Emit[Msg],
  row : ExecutionAttempt,
  ambiguous~ : Bool,
) -> Html {
  let s = row.snapshot
  let key = row.record_key()
  let attrs = @html.Attrs::build().data_set("attempt-key", key)
  if !ambiguous && row.needs_review() {
    return div(class="execution-attempt", [
      button(
        class="attempt-link",
        type_="button",
        attrs~,
        on_click=dispatch(FilterHistory(row.selection())),
        [attempt_line(row, task=false)],
      ),
    ])
  }
  let fields = [
    attempt_field("Feedback", span(class="attempt-feedback", row.feedback())),
    attempt_field("Bridge request", attempt_value(s.bridge_request_id)),
    attempt_field("Robot on record", attempt_value(row.robot_id)),
  ]
  if row.reason() is Some(reason) {
    fields.push(p(class="attempt-reason", reason))
  }
  if ambiguous {
    fields.push(attempt_reference("Snapshot file", row.snapshot_path))
    fields.push(attempt_reference("Receipt file", s.receipt_path))
  } else {
    fields.push(
      button(
        class="command-button history-jump",
        type_="button",
        attrs~,
        on_click=dispatch(FilterHistory(row.selection())),
        "Open attempt",
      ),
    )
  }
  @html.details(class="workspace-details execution-attempt", [
    @html.summary([attempt_line(row, task=false)]),
    div(class="workspace-details-body", fields),
  ])
}

///|
// Preserve native expansion by identity when the list changes. Legacy
// duplicates remain separate and can be inspected without choosing for the user.
fn history_rows(
  dispatch : @rabbita.Emit[Msg],
  attempts : Array[ExecutionAttempt],
  ambiguous~ : Bool,
) -> Html {
  let cards : Map[String, Html] = Map([])
  for i, row in attempts {
    let mut key = row.record_key()
    while cards.contains(key) {
      key = "\{key}-\{i}"
    }
    let item = history_row(dispatch, row, ambiguous~)
    let entry = if recorded_time(row.snapshot.captured_at_ms.unwrap_or("")) ==
      "Unavailable" {
      div(class="history-undated", [
        p(class="attempt-label", "Unknown capture time"),
        item,
      ])
    } else {
      item
    }
    cards[key] = if !row.needs_review() {
      div(class="history-closed", [entry])
    } else {
      entry
    }
  }
  div(cards)
}

///|
fn history_groups(
  dispatch : @rabbita.Emit[Msg],
  pending : Array[ExecutionAttempt],
  closed : Array[ExecutionAttempt],
  filter : HistoryFilter,
) -> Html {
  let by_task : Map[String, Array[ExecutionAttempt]] = Map([])
  for row in [..pending, ..closed.iter().take(filter.limit)] {
    let id = row.snapshot.task_id
    if by_task.get(id) is Some(records) {
      records.push(row)
    } else {
      by_task[id] = [row]
    }
  }
  let groups : Map[String, Html] = Map([])
  for id, records in by_task {
    groups[id] = div(class="history-task", [
      h2(class="attempt-title", [attempt_value(Some(id))]),
      history_rows(dispatch, records, ambiguous=filter.exact_snapshot),
    ])
  }
  div(class="history-groups", groups)
}

///|
fn render_execution_history(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  summary~ : Bool = false,
) -> Html {
  guard model.latest_task_execution_proof is Some(proof) else {
    return p(
      class="detail-copy",
      if model.error is Some(_) {
        "Execution history unavailable. Refresh to check again."
      } else {
        "Checking workspace evidence…"
      },
    )
  }
  let rows : Array[Html] = []
  if proof.error is Some(_) {
    rows.push(
      p(
        class="detail-copy",
        "Execution history unavailable. Refresh to check again.",
      ),
    )
    if proof.open_attempts.is_empty() {
      return div(class="execution-history", rows)
    }
  } else if !proof.complete {
    rows.push(
      p(
        class="detail-copy",
        "Execution history is incomplete. Refresh before continuing.",
      ),
    )
  } else if proof.execution_count == 0 &&
    (summary || !model.history_filter.exact_snapshot) {
    return div(class="execution-history", [
      p(class="detail-copy", "No executions recorded."),
    ])
  }
  if summary {
    let relevant = proof.open_attempts.filter(row => {
      row.relevant(model.snapshot.robot.robot_id)
    })
    if !relevant.is_empty() {
      rows.push(
        h2([span("Unresolved attempts"), span(" (\{relevant.length()})")]),
      )
      for row in relevant.iter().take(3) {
        rows.push(
          button(
            class="history-jump attempt-link",
            type_="button",
            attrs=@html.Attrs::build().data_set("attempt-key", row.record_key()),
            on_click=dispatch(FilterHistory(row.selection())),
            [
              attempt_value(Some(row.snapshot.task_id)),
              attempt_value(row.snapshot.receipt_id),
              span(class="needs-review", row.feedback()),
              span(class="jump-label", "Find in History"),
            ],
          ),
        )
      }
    } else if proof.latest is Some(latest) &&
      latest.relevant(model.snapshot.robot.robot_id) &&
      proof.latest_snapshot_id != "" &&
      latest.snapshot.snapshot_id == Some(proof.latest_snapshot_id) &&
      recorded_time(latest.snapshot.captured_at_ms.unwrap_or("")) !=
      "Unavailable" {
      rows.push(
        disclosure("Latest execution", [attempt_link(dispatch, latest)]),
      )
    }
    rows.push(
      div(class="attempt-title", [
        span(class="attempt-label", [
          span("Verified"),
          span(" \{proof.verified_count} / \{proof.execution_count}"),
        ]),
        button(
          class="attempt-all history-all",
          type_="button",
          on_click=dispatch(OpenInspection("history")),
          "View all attempts",
        ),
      ]),
    )
    return div(class="execution-history", rows)
  }
  let filter = model.history_filter
  let pending = if filter.unresolved_only {
    proof.open_attempts.filter(row => {
      row.relevant(model.snapshot.robot.robot_id)
    })
  } else {
    filter.matches(proof.open_attempts)
  }
  let closed = if filter.unresolved_only {
    []
  } else {
    filter.matches(proof.closed_attempts)
  }
  let count = pending.length() + closed.length()
  let search = history_search(dispatch, filter, count, proof.execution_count)
  if filter.exact_snapshot && count == 1 {
    let selected = if pending.is_empty() { closed[0] } else { pending[0] }
    rows.push(attempt_detail(selected))
    rows.push(search)
    return div(class="execution-history", rows)
  }
  if filter.exact_snapshot || filter.unresolved_only {
    rows.push(
      p(
        class="attempt-reason",
        if count == 0 {
          "This selection is no longer available. Clear the filter to review the current records."
        } else if filter.exact_snapshot {
          "These records share an identifier. Check each receipt before proceeding."
        } else {
          "Select an attempt to inspect its feedback."
        },
      ),
    )
  }
  rows.push(search)
  if count == 0 {
    if !filter.exact_snapshot && !filter.unresolved_only && filter.query != "" {
      rows.push(p(class="detail-copy", "No matching attempts."))
    }
    return div(class="execution-history", rows)
  }
  let counts = []
  if !pending.is_empty() {
    counts.push(
      span(class="needs-review", [
        span("Unresolved attempts"),
        span(" (\{pending.length()})"),
      ]),
    )
  }
  if !closed.is_empty() {
    counts.push(span([span("Closed attempts"), span(" (\{closed.length()})")]))
  }
  rows.push(div(class="history-counts", counts))
  rows.push(history_groups(dispatch, pending, closed, filter))
  if closed.length() > filter.limit {
    rows.push(
      button(
        class="command-button history-more",
        type_="button",
        on_click=dispatch(
          FilterHistory({ ..filter, limit: filter.limit + HISTORY_PAGE_SIZE, }),
        ),
        "Show more attempts",
      ),
    )
  }
  div(class="execution-history", rows)
}
