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
  limit : Int32
}

///|
const HISTORY_PAGE_SIZE : Int32 = 10

///|
fn empty_history_filter() -> HistoryFilter {
  { query: "", exact_snapshot: false, limit: HISTORY_PAGE_SIZE, }
}

///|
fn ExecutionAttempt::needs_review(self : ExecutionAttempt) -> Bool {
  self.unresolved.unwrap_or(
    self.status != "failed" &&
    !(self.status == "verified" && self.verified == Some(true)),
  )
}

///|
fn TaskExecutionProofResult::needs_review(
  self : TaskExecutionProofResult,
  robot : String,
) -> Bool {
  self.open_attempts.any(attempt => {
    match (attempt.command_outcome_status, attempt.robot_id) {
      (
        Some("identity-unconfirmed" | "receipt-mismatch" | "dispatch-mismatch"),
        _,
      ) => true
      (_, None | Some("")) => true
      (_, Some(id)) => id == robot
    }
  })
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
fn render_attempt(
  dispatch : @rabbita.Emit[Msg],
  attempt : ExecutionAttempt,
  summary~ : Bool,
) -> Html {
  let s = attempt.snapshot
  let fields = [
    attempt_reference("Task ID", Some(s.task_id)),
    key_value("Execution Proof", attempt.status),
    key_value("Captured", recorded_time(s.captured_at_ms.unwrap_or(""))),
    attempt_reference("Snapshot", s.snapshot_id),
  ]
  let references = [
    attempt_reference("Receipt", s.receipt_id),
    attempt_reference("Bridge request", s.bridge_request_id),
    attempt_reference("Robot", attempt.robot_id),
    attempt_reference("Bridge", attempt.bridge_id),
    attempt_reference("Snapshot file", attempt.snapshot_path),
    attempt_reference("Receipt file", s.receipt_path),
    attempt_reference("Dispatch file", s.dispatch_path),
    attempt_reference("Physical feedback", s.physical_feedback_path),
  ]
  if attempt.message is Some(message) {
    references.push(p(class="detail-copy", message))
  }
  if summary {
    references.push(
      button(
        class="command-button history-jump",
        type_="button",
        on_click=dispatch(FilterHistory(attempt_filter(s))),
        "Find in History",
      ),
    )
  }
  if !attempt.needs_review() && !summary {
    return @html.details(class="workspace-details execution-attempt", [
      @html.summary([div(class="evidence-strip", fields)]),
      div(class="workspace-details-body", references),
    ])
  }
  div(class="execution-attempt", [
    div(class="evidence-strip", fields),
    disclosure("Evidence references", references),
  ])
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
      disabled=filter.query == "",
      on_click=dispatch(FilterHistory(empty_history_filter())),
      "Clear filter",
    ),
    div(attrs=@html.Attrs::build().role("status"), [
      key_value("Matching attempts", "\{count} / \{total}"),
    ]),
  ])
}

///|
// A native <details> keeps its open flag when reused. Key by the actual
// record so filtering or reordering cannot open an unrelated receipt.
fn attempt_cards(
  dispatch : @rabbita.Emit[Msg],
  attempts : Array[ExecutionAttempt],
  summary~ : Bool,
) -> Html {
  let cards : Map[String, Html] = Map([])
  for i, attempt in attempts {
    let s = attempt.snapshot
    let key = attempt.snapshot_path.unwrap_or(
      s.snapshot_id.unwrap_or(s.receipt_id.unwrap_or(s.task_id)),
    )
    // Keep every legacy row, including rows with no unique snapshot ID.
    let mut id = key
    while cards.contains(id) {
      id = "\{id}-\{i}"
    }
    cards[id] = render_attempt(dispatch, attempt, summary~)
  }
  div(cards)
}

///|
fn render_closed_attempts(
  dispatch : @rabbita.Emit[Msg],
  filter : HistoryFilter,
  attempts : Array[ExecutionAttempt],
) -> Html {
  let known = []
  let undated = []
  for attempt in attempts.iter().take(filter.limit) {
    let time = attempt.snapshot.captured_at_ms.unwrap_or("")
    if recorded_time(time) == "Unavailable" {
      undated.push(attempt)
    } else {
      known.push(attempt)
    }
  }
  let rows = [h2("Closed attempts")]
  if !known.is_empty() {
    rows.push(attempt_cards(dispatch, known, summary=false))
  }
  if !undated.is_empty() {
    rows.push(
      div(class="history-undated", [
        p(class="detail-copy", "Unknown capture time"),
        attempt_cards(dispatch, undated, summary=false),
      ]),
    )
  }
  if attempts.length() > filter.limit {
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
  div(class="history-closed", rows)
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
  if proof.error is Some(_) {
    return p(
      class="detail-copy",
      "Execution history unavailable. Refresh to check again.",
    )
  }
  let rows : Array[Html] = []
  if summary {
    rows.push(
      div(class="evidence-strip work-metrics", [
        key_value(
          "Verified",
          "\{proof.verified_count} / \{proof.execution_count}",
        ),
        attempt_reference("Latest Snapshot", Some(proof.latest_snapshot_id)),
        key_value(
          "Execution Proof",
          match proof.latest {
            Some(latest) => latest.status
            None => "Unavailable"
          },
        ),
      ]),
    )
  }
  if !proof.complete {
    rows.push(
      p(
        class="detail-copy",
        "Execution history is incomplete. Refresh before continuing.",
      ),
    )
  } else if proof.execution_count == 0 {
    rows.push(p(class="detail-copy", "No executions recorded."))
    return div(class="execution-history", rows)
  }
  let filter = if summary {
    empty_history_filter()
  } else {
    model.history_filter
  }
  let pending = filter.matches(proof.open_attempts)
  let closed = filter.matches(proof.closed_attempts)
  if !summary {
    rows.push(
      history_search(
        dispatch,
        filter,
        pending.length() + closed.length(),
        proof.execution_count,
      ),
    )
  }
  if !proof.open_attempts.is_empty() {
    rows.push(
      h2([
        span("Unresolved attempts"),
        span(" (\{proof.open_attempts.length()})"),
      ]),
    )
    rows.push(
      p(
        class="detail-copy",
        "Operator review required. Match the receipt to physical feedback before any retry.",
      ),
    )
    rows.push(attempt_cards(dispatch, pending, summary~))
  }
  if summary {
    if proof.latest is Some(latest) && !latest.needs_review() {
      rows.push(
        disclosure("Latest execution", [
          render_attempt(dispatch, latest, summary~),
        ]),
      )
    }
    rows.push(
      button(
        class="command-button history-all",
        type_="button",
        on_click=dispatch(OpenInspection("history")),
        "View all attempts",
      ),
    )
  } else if !closed.is_empty() {
    rows.push(render_closed_attempts(dispatch, filter, closed))
  } else if pending.is_empty() && filter.query != "" {
    rows.push(p(class="detail-copy", "No matching attempts."))
  }
  div(class="execution-history", rows)
}
