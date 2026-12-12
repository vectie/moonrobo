///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct PlatformLoopProofCheck {
  code : String
  label : String
  ready : Bool
  evidence_route : String
  evidence_path : String
  message : String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct PlatformLoopProofResponse {
  status : String
  ready : Bool
  completed_count : Int32
  total_count : Int32
  percent : Int32
  robot_id : @core.RobotId
  root : String
  readiness_status : String
  readiness_pass_count : Int32
  readiness_fail_count : Int32
  latest_task_execution_path : String
  latest_gateway_command_path : String
  latest_robo_loop_path : String
  next_route : String
  checks : Array[PlatformLoopProofCheck]
  message : String
}

///|
pub fn platform_loop_proof_path() -> String {
  "/api/moonrobo/loop-proof"
}

///|
pub fn platform_prove_loop_path() -> String {
  "/api/moonrobo/prove-loop"
}

///|
fn latest_path(paths : Array[String]) -> String {
  if paths.is_empty() {
    ""
  } else {
    paths[paths.length() - 1]
  }
}

///|
/// A proof session records its own history. A successful binding request
/// does not establish that its evidence can still be verified.
fn execution_feedback_check(
  report : TaskExecutionProofReport,
) -> PlatformLoopProofCheck {
  let pending = report.executions
    .rev_iter()
    .find_first(r => r.unresolved == Some(true))
  let (ready, path, message) = match (pending, report.latest) {
    (Some(record), _) =>
      (
        false,
        record.snapshot_path,
        "Review unresolved attempts (\{report.unresolved_count}). \{record.message}",
      )
    (None, Some(record)) =>
      (record.verified, record.snapshot_path, record.message)
    (None, None) =>
      (false, "", "No execution with a known capture time is available.")
  }
  {
    code: "physical-feedback-verified",
    label: "Physical execution feedback is verified",
    ready,
    evidence_route: task_executions_path(),
    evidence_path: path,
    message,
  }
}

///|
fn proof_check(
  code : String,
  label : String,
  ready : Bool,
  evidence_route : String,
  evidence_path : String,
  pass_message : String,
  fail_message : String,
) -> PlatformLoopProofCheck {
  {
    code,
    label,
    ready,
    evidence_route,
    evidence_path,
    message: if ready {
      pass_message
    } else {
      fail_message
    },
  }
}

///|
fn completed_count(checks : Array[PlatformLoopProofCheck]) -> Int32 {
  let mut count = 0
  for check in checks {
    if check.ready {
      count += 1
    }
  }
  count
}

///|
fn first_blocked_route(
  checks : Array[PlatformLoopProofCheck],
  fallback : String,
) -> String {
  for check in checks {
    if !check.ready && check.evidence_route != "" {
      return check.evidence_route
    }
  }
  fallback
}

///|
pub fn platform_loop_proof(
  root : String,
) -> Result[PlatformLoopProofResponse, HostApiResponse] {
  read_platform_evidence(root).map(evidence => evidence.loop_proof)
}

///|
// One read of the book and its linked execution records per projection.
// Nothing survives the request. A write or a new read must reopen the
// receipts, dispatch records and feedback even if the filenames did not change.
priv struct PlatformEvidence {
  book : @runtime.LoadedRoboBook
  readiness : @readiness.PlatformReadinessReport
  executions : TaskExecutionProofReport
  loop_proof : PlatformLoopProofResponse
}

///|
fn read_platform_evidence(
  root : String,
) -> Result[PlatformEvidence, HostApiResponse] {
  let book = match @runtime.load_robobook(root) {
    Ok(book) => book
    Err(issue) =>
      return Err(error_response(500, issue.code, issue.path, issue.message))
  }
  let readiness = @readiness.report(root, book)
  let memory_paths = match @runtime.list_moonbook_memory_paths(root) {
    Ok(paths) => paths
    Err(_) => []
  }
  let task_message_paths = match
    @runtime.list_moonbook_task_message_paths(root) {
    Ok(paths) => paths
    Err(_) => []
  }
  let executions = match task_execution_proof_report(root) {
    Ok(report) => report
    Err(response) => return Err(response)
  }
  let gateway_command_paths = match
    @runtime.list_moonrobo_gateway_command_paths(root) {
    Ok(paths) => paths
    Err(_) => []
  }
  let robo_loop_paths = match @runtime.list_robo_loop_paths(root) {
    Ok(paths) => paths
    Err(_) => []
  }
  let latest_execution_path = executions.latest
    .map(record => record.snapshot_path)
    .unwrap_or("")
  let latest_gateway_command_path = latest_path(gateway_command_paths)
  let latest_robo_loop_path = latest_path(robo_loop_paths)
  let checks = [
    proof_check(
      "digital-physical-map",
      "One robot profile is mapped into MoonTown",
      book.status.ready && book.profile.id != "" && book.profile.bridge.id != "",
      resident_path(),
      @runtime.robobook_path(root, "robot.json"),
      "RoboBook identity, required paths, and bridge id are present.",
      "Complete RoboBook identity and required safety/bridge files first.",
    ),
    proof_check(
      "robobook-memory",
      "Robobook decorates MoonBook durable memory",
      !memory_paths.is_empty(),
      moonbook_memory_path(),
      latest_path(memory_paths),
      "MoonBook has durable robot memory cards for the Robo resident.",
      "Persist MoonBook robot memory so MoonClaw has recall before acting.",
    ),
    proof_check(
      "user-message-ledger",
      "User task messages persist through MoonBook",
      !task_message_paths.is_empty(),
      moonbook_task_messages_path(),
      latest_path(task_message_paths),
      "At least one user task message is durably recorded.",
      "Submit a task message so the user/Robo chat becomes actionable memory.",
    ),
    proof_check(
      "moonclaw-gateway-command",
      "MoonClaw can use MoonRobo as the robot gateway",
      !gateway_command_paths.is_empty(),
      moonrobo_gateway_command_path(),
      latest_gateway_command_path,
      "MoonClaw routine can submit robot commands through the MoonRobo gateway.",
      "Submit the next MoonClaw-authored robot command through MoonRobo.",
    ),
    proof_check(
      "robo-loop",
      "MoonRobo produces a canonical loop for the routine",
      latest_robo_loop_path != "",
      robo_loop_path(),
      latest_robo_loop_path,
      "A Robo loop artifact records task ingress, MoonClaw work, session state, and decision evidence.",
      "Run the canonical Robo loop after MoonClaw submits a gateway command.",
    ),
    execution_feedback_check(executions),
  ]
  let completed = completed_count(checks)
  let total = checks.length()
  let ready = completed == total
  let percent = if total == 0 { 0 } else { completed * 100 / total }
  let status = if ready {
    "complete"
  } else if completed >= 3 {
    "operational-unproven"
  } else {
    "incomplete"
  }
  let next_route = first_blocked_route(checks, platform_readiness_path())
  let message = if ready {
    "MoonRobo closed-loop goal is proven for this RoboBook root."
  } else {
    "MoonRobo loop is \{completed}/\{total} proven; continue with \{next_route}."
  }
  let loop_proof : PlatformLoopProofResponse = {
    status,
    ready,
    completed_count: completed,
    total_count: total,
    percent,
    robot_id: book.profile.id,
    root,
    readiness_status: readiness.status,
    readiness_pass_count: readiness.pass_count,
    readiness_fail_count: readiness.fail_count,
    latest_task_execution_path: latest_execution_path,
    latest_gateway_command_path,
    latest_robo_loop_path,
    next_route,
    checks,
    message,
  }
  Ok({ book, readiness, executions, loop_proof, })
}

///|
pub fn platform_loop_proof_response(root : String) -> HostApiResponse {
  match platform_loop_proof(root) {
    Ok(response) => json_response(200, Json(response))
    Err(response) => response
  }
}
