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
  complete : Bool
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
  let open_attempts = rows.filter(row => {
    row.unresolved.unwrap_or(
      row.status != "failed" &&
      !(row.status == "verified" && row.verified == Some(true)),
    )
  })
  Ok({
    error: None,
    execution_count: report.execution_count,
    verified_count: report.verified_count,
    latest_snapshot_id: report.latest_snapshot_id,
    latest: report.latest,
    open_attempts,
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
fn render_attempt(attempt : ExecutionAttempt) -> Html {
  let s = attempt.snapshot
  div(class="execution-attempt", [
    div(class="evidence-strip", [
      attempt_reference("Task ID", Some(s.task_id)),
      key_value("Execution Proof", attempt.status),
      attempt_reference("Snapshot", s.snapshot_id),
      key_value("Captured", recorded_time(s.captured_at_ms.unwrap_or(""))),
      attempt_reference("Robot", attempt.robot_id),
      attempt_reference("Bridge", attempt.bridge_id),
    ]),
    if attempt.message is Some(message) {
      p(class="detail-copy", message)
    } else {
      span("")
    },
    disclosure("Evidence references", [
      attempt_reference("Receipt", s.receipt_id),
      attempt_reference("Bridge request", s.bridge_request_id),
      attempt_reference("Snapshot file", attempt.snapshot_path),
      attempt_reference("Receipt file", s.receipt_path),
      attempt_reference("Dispatch file", s.dispatch_path),
      attempt_reference("Physical feedback", s.physical_feedback_path),
    ]),
  ])
}

///|
fn render_execution_history(model : AppModel, summary~ : Bool = false) -> Html {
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
  }
  if !proof.open_attempts.is_empty() {
    rows.push(h2("Unresolved attempts"))
    rows.push(
      p(
        class="detail-copy",
        "Operator review required. Match the receipt to physical feedback before any retry.",
      ),
    )
    for attempt in proof.open_attempts {
      rows.push(render_attempt(attempt))
    }
  }
  if proof.latest is Some(latest) &&
    !proof.open_attempts.any(a => {
      a.snapshot.snapshot_id == Some(proof.latest_snapshot_id)
    }) {
    rows.push(disclosure("Latest execution", [render_attempt(latest)]))
  }
  div(class="execution-history", rows)
}
