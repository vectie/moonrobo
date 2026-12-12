///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct TaskExecutionProofRecord {
  snapshot_path : String
  snapshot : @core.TaskExecutionSnapshot
  status : String
  verified : Bool
  message : String
  command_outcome_status : String
  command_outcome_verified : Bool
  command_outcome_message : String
  // Old Robo loop recordings embed this record without the following fields.
  robot_id : @core.RobotId?
  bridge_id : @core.BridgeId?
  unresolved : Bool?
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct TaskExecutionProofReport {
  execution_count : Int32
  verified_count : Int32
  unresolved_count : Int32
  latest_snapshot_id : String
  latest : TaskExecutionProofRecord?
  executions : Array[TaskExecutionProofRecord]
}

///|
pub fn task_executions_path() -> String {
  "/api/moonrobo/executions"
}

///|
fn task_execution_proof_record(
  root : String,
  profile : @core.RobotProfile?,
  snapshot_path : String,
  snapshot : @core.TaskExecutionSnapshot,
) -> TaskExecutionProofRecord {
  let proof = @core.task_execution_proof(snapshot)
  let receipt = @runtime.read_run_receipt_file(snapshot.receipt_path).to_option()
  let dispatch = @runtime.read_bridge_dispatch_evidence(
    root,
    dispatch_id_for_snapshot(snapshot),
  ).to_option()
  let (robot_id, bridge_id) = match (receipt, dispatch) {
    (Some(r), _) if r.receipt_id == snapshot.receipt_id =>
      (r.robot_id, r.bridge_id)
    (_, Some(d)) if d.request_id == snapshot.bridge_request_id =>
      (d.robot_id, d.bridge_id)
    _ => ("", "")
  }
  let outcome = checked_execution_outcome(snapshot, receipt, dispatch, profile)
  let verified = proof.verified && outcome.verified
  let status = if proof.verified && !verified {
    "outcome-unconfirmed"
  } else {
    proof.status
  }
  {
    snapshot_path,
    snapshot,
    robot_id: Some(robot_id),
    bridge_id: Some(bridge_id),
    status,
    verified,
    unresolved: Some(!verified && status != "failed"),
    message: if !outcome.verified &&
      (proof.verified || proof.status == "runtime-healthy") {
      outcome.message
    } else {
      proof.message
    },
    command_outcome_status: outcome.status,
    command_outcome_verified: outcome.verified,
    command_outcome_message: outcome.message,
  }
}

///|
fn resident_execution(
  record : TaskExecutionProofRecord,
) -> @resident.ResidentExecutionSummary {
  let summary = @resident.execution_summary(record.snapshot)
  {
    ..summary,
    status: record.status,
    verified: record.verified,
    message: record.message,
    physical_feedback_status: if record.status == "outcome-unconfirmed" {
      "unconfirmed"
    } else {
      summary.physical_feedback_status
    },
    physical_feedback_verified: record.verified &&
    summary.physical_feedback_verified,
    command_outcome_status: record.command_outcome_status,
    command_outcome_verified: record.command_outcome_verified,
  }
}

///|
/// Reopen each attempt in this book without updating any artifact.
/// Times at or below zero are unknown. Keep these attempts visible but
/// exclude them from the latest selection.
pub fn task_execution_proof_report(
  root : String,
) -> Result[TaskExecutionProofReport, HostApiResponse] {
  let paths = match @runtime.list_task_execution_snapshot_paths(root) {
    Ok(paths) => paths
    Err(issue) =>
      return Err(error_response(500, issue.code, issue.path, issue.message))
  }
  let executions : Array[TaskExecutionProofRecord] = []
  let profile = @runtime.load_robot_profile(root).to_option()
  for path in paths {
    let snapshot = match @runtime.read_task_execution_snapshot_file(path) {
      Ok(snapshot) => snapshot
      Err(issue) =>
        return Err(error_response(500, issue.code, issue.path, issue.message))
    }
    executions.push(task_execution_proof_record(root, profile, path, snapshot))
  }
  executions.sort_by((a, b) => {
    let time = a.snapshot.captured_at_ms.compare(b.snapshot.captured_at_ms)
    if time != 0 {
      time
    } else {
      a.snapshot.snapshot_id.compare(b.snapshot.snapshot_id)
    }
  })
  let latest = match executions.last() {
    Some(record) if record.snapshot.captured_at_ms > 0L => Some(record)
    _ => None
  }
  Ok({
    execution_count: executions.length(),
    verified_count: executions.count_if(r => r.verified),
    unresolved_count: executions.count_if(r => r.unresolved == Some(true)),
    latest_snapshot_id: match latest {
      Some(record) => record.snapshot.snapshot_id
      None => ""
    },
    latest,
    executions,
  })
}

///|
pub fn task_executions_response(root : String) -> HostApiResponse {
  match task_execution_proof_report(root) {
    Ok(report) => json_response(200, Json(report))
    Err(response) => response
  }
}
