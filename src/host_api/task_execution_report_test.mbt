///|
fn execution_test_book(name : String) -> String raise {
  let root = "/tmp/moonrobo-proof-\{name}"
  prepare_submission_root(root)
  complete_required_paths(root)
  let sessions = @runtime.moonrobo_proof_sessions_dir(root)
  ensure_dir(sessions)
  clear_json_files(sessions)
  root
}

///|
fn loop_feedback(root : String) -> @host_api.PlatformLoopProofCheck {
  @host_api.platform_loop_proof(root).unwrap().checks
  .iter()
  .find_first(check => check.code == "physical-feedback-verified")
  .unwrap()
}

///|
test "unknown times are never latest and known times sort numerically before comparing IDs" {
  let root = execution_test_book("chronology")
  write_verified_execution_snapshot(root, "zzz", -1L)
  let unknown = @host_api.task_execution_proof_report(root).unwrap()
  assert_true(unknown.latest is None)
  assert_eq(unknown.latest_snapshot_id, "")
  assert_eq(unknown.unresolved_count, 1)
  assert_eq(unknown.executions[0].command_outcome_status, "time-unknown")
  assert_eq(
    @host_api.platform_loop_proof(root).unwrap().latest_task_execution_path,
    "",
  )
  write_verified_execution_snapshot(root, "z", 9998L)
  write_verified_execution_snapshot(root, "a", 9999L)
  let report = @host_api.task_execution_proof_report(root).unwrap()
  assert_eq(report.latest_snapshot_id, "task-execution-a")
  assert_eq(report.verified_count, 2)
  assert_eq(report.unresolved_count, 1)
  assert_eq(report.executions[0].snapshot.snapshot_id, "task-execution-zzz")
  write_verified_execution_snapshot(root, "b", 9999L)
  let tied = @host_api.task_execution_proof_report(root).unwrap()
  assert_eq(tied.latest_snapshot_id, "task-execution-b")
  let proof = @host_api.platform_loop_proof(root).unwrap()
  assert_eq(
    proof.latest_task_execution_path,
    tied.latest.unwrap().snapshot_path,
  )
  assert_false(loop_feedback(root).ready)
}

///|
test "missing evidence stays open across newer successes, session history and reload" {
  let root = execution_test_book("reopen")
  write_verified_execution_snapshot(root, "z", 1000L)
  let original = @host_api.task_execution_proof_report(root).unwrap().latest.unwrap()
  assert_true(original.verified)
  assert_true(loop_feedback(root).ready)
  assert_eq(loop_feedback(root).evidence_path, original.snapshot_path)
  @fsx.remove_file(original.snapshot.physical_feedback_path)
  let session_path = @runtime.moonrobo_proof_sessions_dir(root) +
    "/historical.json"
  @fsx.write_string_to_file(
    session_path,
    Json(@host_api.PlatformProofSessionResponse::{
      session_id: "historical",
      session_path,
      persisted: true,
      status: "complete",
      ready: true,
      attempted_count: 1,
      requested_iterations: 1,
      stop_reason: "ready",
      latest_proof_path: "",
      next_route: "",
      feedback_binding_required_count: 1,
      feedback_binding_success_count: 1,
      latest_feedback_binding_status: 200,
      latest_feedback_binding_message: "recorded",
      attempts: [],
      message: "recorded",
    }).stringify(),
  )
  let lost = @host_api.task_execution_proof_report(root).unwrap()
  assert_eq(lost.verified_count, 0)
  assert_false(loop_feedback(root).ready)
  let resident : @resident.ResidentRobotAgent = @json.from_json(
    @json.parse(@host_api.resident_response(root).body),
  )
  assert_eq(resident.verified_execution_count, 0)
  assert_eq(resident.latest_execution.unwrap().status, "outcome-unconfirmed")
  assert_false(resident.latest_execution.unwrap().physical_feedback_verified)
  assert_eq(resident.latest_proof_session.unwrap().session_id, "historical")
  write_verified_execution_snapshot(root, "a", 2000L)
  for _ in 0..<2 {
    let response = @host_api.route(
      root,
      "GET",
      @host_api.task_executions_path(),
    )
    assert_eq(response.status, 200)
    let report : @host_api.TaskExecutionProofReport = @json.from_json(
      @json.parse(response.body),
    )
    assert_eq(report.execution_count, 2)
    assert_eq(report.verified_count, 1)
    assert_eq(report.unresolved_count, 1)
    assert_eq(report.latest_snapshot_id, "task-execution-a")
    let pending = report.executions[0]
    assert_eq(pending.status, "outcome-unconfirmed")
    assert_eq(pending.command_outcome_status, "feedback-missing")
    assert_eq(pending.message, pending.command_outcome_message)
    assert_eq(pending.robot_id, Some("noetix-e1-lab-01"))
    assert_eq(pending.bridge_id, Some("sdk-e1"))
    assert_eq(pending.unresolved, Some(true))
    assert_true(pending.snapshot == original.snapshot)
    assert_eq(report.latest.unwrap().unresolved, Some(false))
    let feedback = loop_feedback(root)
    assert_false(feedback.ready)
    assert_eq(feedback.evidence_route, @host_api.task_executions_path())
    assert_eq(feedback.evidence_path, pending.snapshot_path)
  }
  submit_command_message(root, "unrelated-job")
  let session : @host_api.RoboSessionResponse = @json.from_json(
    @json.parse(@host_api.robo_session_response(root).body),
  )
  assert_false(session.session.execution_verified)
  assert_true(session.status != "verified")
}

///|
test "a matching echo cannot verify a different frame, request, receipt or robot" {
  let root = execution_test_book("identity")
  write_verified_execution_snapshot(root, "first", 1000L)
  let record = @host_api.task_execution_proof_report(root).unwrap().latest.unwrap()
  let snapshot = record.snapshot
  let frame = @runtime.read_telemetry_frame_file(
    snapshot.physical_feedback_path,
  ).unwrap()
  let outcome = fn() {
    @host_api.task_execution_proof_report(root).unwrap().latest.unwrap().command_outcome_status
  }
  for
    swapped in [
      { ..frame, robot_id: "other", },
      { ..frame, bridge_id: "other", },
      { ..frame, frame_id: "other", },
      { ..frame, captured_at_ms: frame.captured_at_ms + 1L, },
    ] {
    @fsx.write_string_to_file(
      snapshot.physical_feedback_path,
      Json(swapped).stringify(),
    )
    assert_eq(outcome(), "feedback-mismatch")
    assert_false(loop_feedback(root).ready)
  }
  @fsx.write_string_to_file(
    snapshot.physical_feedback_path,
    Json(frame).stringify(),
  )
  let dispatch = @runtime.read_bridge_dispatch_evidence(root, "dispatch-first").unwrap()
  ignore(
    @runtime.write_bridge_dispatch_evidence(root, {
      ..dispatch,
      request_id: "unrelated",
    }).unwrap(),
  )
  assert_eq(outcome(), "dispatch-mismatch")
  let binding = @host_api.task_execution_feedback_response(
    root,
    Json(@host_api.TaskExecutionFeedbackRequest::{
      snapshot_id: snapshot.snapshot_id,
      session_id: "feedback",
      telemetry: frame,
    }).stringify(),
  )
  assert_eq(binding.status, 409)
  assert_true(
    @runtime.read_task_execution_snapshot_file(record.snapshot_path).unwrap() ==
    snapshot,
  )
  @fsx.remove_file(snapshot.dispatch_path)
  assert_eq(outcome(), "dispatch-missing")
  ignore(@runtime.write_bridge_dispatch_evidence(root, dispatch).unwrap())
  assert_true(loop_feedback(root).ready)
  let profile = @runtime.load_robot_profile(root).unwrap()
  @fsx.write_string_to_file(
    root + "/robot.json",
    Json({ ..profile, id: "other", }).stringify(),
  )
  assert_eq(outcome(), "identity-unconfirmed")
  assert_false(loop_feedback(root).ready)
  @fsx.write_string_to_file(root + "/robot.json", Json(profile).stringify())
  let receipt = @runtime.read_run_receipt_file(snapshot.receipt_path).unwrap()
  @fsx.write_string_to_file(
    snapshot.receipt_path,
    Json({ ..receipt, receipt_id: "unrelated", }).stringify(),
  )
  assert_eq(outcome(), "receipt-mismatch")
  @fsx.remove_file(snapshot.receipt_path)
  assert_eq(outcome(), "receipt-missing")
  assert_false(loop_feedback(root).ready)
}

///|
test "a fresh session reopens linked evidence after each read even if the attempt count never changes" {
  let root = execution_test_book("projection-freshness")
  write_verified_execution_snapshot(root, "first", 1000L)
  let get = fn(path) { @host_api.route(root, "GET", path) }
  let read_session = fn() -> @host_api.RoboSessionResponse raise {
    let response = get(@host_api.robo_session_path())
    assert_eq(response.status, 200)
    @json.from_json(@json.parse(response.body))
  }
  let original = read_session()
  let first = original.execution_proof.latest.unwrap()
  let feedback_path = first.snapshot.physical_feedback_path
  let feedback = @fsx.read_file_to_string(feedback_path)
  assert_true(first.verified)
  assert_eq(original.resident.verified_execution_count, 1)
  assert_eq(get(@host_api.snapshot_path()).status, 200)
  @fsx.remove_file(feedback_path)
  let missing = read_session()
  assert_eq(missing.execution_proof.execution_count, 1)
  assert_eq(missing.execution_proof.verified_count, 0)
  assert_eq(missing.resident.verified_execution_count, 0)
  assert_eq(
    missing.resident.latest_execution.unwrap().status,
    "outcome-unconfirmed",
  )
  assert_eq(
    missing.execution_proof.latest.unwrap().command_outcome_status,
    "feedback-missing",
  )
  assert_false(missing.handoff.loop_ready)
  assert_false(loop_feedback(root).ready)
  @fsx.write_string_to_file(feedback_path, feedback)
  let restored = read_session()
  assert_true(restored.execution_proof == original.execution_proof)
  assert_eq(restored.resident.verified_execution_count, 1)
  assert_true(loop_feedback(root).ready)
  @fsx.write_string_to_file(first.snapshot_path, "{")
  for
    path in [
      @host_api.robo_session_path(),
      @host_api.moonrobo_gateway_status_path(),
      @host_api.platform_loop_proof_path(),
    ] {
    let response = get(path)
    assert_eq(response.status, 500)
    assert_true(response.body.contains("parse-task-execution"))
  }
}
