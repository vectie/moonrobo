///|
test "the producer declares the telemetry source independently of frame names" {
  let ready = verified_operator(init_model())
  let snapshot = ready.snapshot
  let recorded = { ..snapshot, telemetry_source: Some(Recorded), }
  assert_true(
    operator_block({ ..ready, snapshot: recorded, }) is Some(RecordedOnly),
  )
  let sample = { ..snapshot, telemetry_source: Some(Sample), }
  assert_true(sample_frame(sample))
  assert_true(
    operator_block({ ..ready, snapshot: sample, }) is Some(SampleOnly),
  )
  let legacy = ToJson::to_json(snapshot)
  if legacy is Object(obj) {
    obj.remove("telemetry_source")
  }
  let unknown = parse_snapshot_payload(legacy).unwrap()
  assert_true(unknown.telemetry_source is None)
  assert_true(
    operator_block({ ..ready, snapshot: unknown, }) is Some(Unverified),
  )
}

///|
test "late reports and failed reads cannot restore the previous ready state" {
  let ready = verified_operator(init_model())
  let send = (_ : Msg) => @rabbita.none
  let (_, first) = update(send, RefreshReports, ready)
  let (_, second) = update(send, RefreshReports, first)
  assert_true(operator_block(second) is Some(Unverified))
  let deliver = (msg : Msg, model : AppModel) => {
    update(send, EvidenceReply(second.evidence_revision, msg), model).1
  }
  let supervisor = deliver(
    RuntimeSupervisorLoaded(Ok(ready.runtime_supervisor_status)),
    second,
  )
  let proof = deliver(
    TaskExecutionProofLoaded(Ok(ready.latest_task_execution_proof.unwrap())),
    supervisor,
  )
  let live = deliver(MoonroboLiveReadinessLoaded(Err("unavailable")), proof)
  let last = deliver(PlatformReadinessLoaded(Err("missing")), live)
  assert_eq(last.pending_reports, 0)
  assert_true(last.latest_platform_readiness is None)
  let (_, late) = update(
    send,
    EvidenceReply(
      first.evidence_revision,
      MoonroboLiveReadinessLoaded(
        Ok(ready.latest_moonrobo_live_readiness.unwrap()),
      ),
    ),
    last,
  )
  assert_true(late.latest_moonrobo_live_readiness is None)
  assert_true(operator_block(late) is Some(Unverified))
}

///|
test "active snapshots are scoped to a book and an in-flight refresh survives a poll" {
  let ready = verified_operator(init_model())
  let other = {
    ..ready.latest_platform_readiness.unwrap(),
    root: "other/book",
  }
  assert_true(
    operator_block({ ..ready, latest_platform_readiness: Some(other), })
    is Some(Unverified),
  )
  let send = (_ : Msg) => @rabbita.none
  let (_, first) = update(send, RefreshSnapshot, ready)
  let (_, next) = update(send, RefreshSnapshot, first)
  let (_, poll) = update(send, RefreshReports, next)
  assert_eq(poll.evidence_revision, next.evidence_revision)
  let (_, old) = update(
    send,
    EvidenceReply(first.evidence_revision, SnapshotLoaded(Ok(ready.snapshot))),
    poll,
  )
  assert_true(old.loading)
  assert_true(old.latest_task_execution_proof is None)
  let (_, current) = update(
    send,
    EvidenceReply(next.evidence_revision, SnapshotLoaded(Err("offline"))),
    old,
  )
  assert_true(operator_block(current) is Some(HostUnavailable))
}

///|
test "a later success cannot close a different attempt and missing time is not an empty history" {
  let ready = verified_operator(init_model())
  let verified : Json = {
    "status": "verified",
    "verified": true,
    "snapshot": { "task_id": "later", "snapshot_id": "b" },
  }
  let open : Json = {
    "status": "outcome-unconfirmed",
    "robot_id": "noetix-e1-lab-01",
    "snapshot": {
      "task_id": "earlier",
      "snapshot_id": "a",
      "captured_at_ms": "1000",
    },
  }
  let report = parse_task_execution_proof_payload({
    "latest_snapshot_id": "b",
    "latest": verified,
    "execution_count": 2,
    "verified_count": 1,
    "executions": [open, verified],
  }).unwrap()
  assert_true(report.complete)
  assert_eq(report.open_attempts.length(), 1)
  assert_true(report.needs_review(ready.snapshot.robot.robot_id))
  assert_false(report.needs_review("different"))
  assert_true(
    operator_block({ ..ready, latest_task_execution_proof: Some(report), })
    is Some(OutcomeUnknown),
  )
  let send = (_ : Msg) => @rabbita.none
  let (_, loading) = update(send, RefreshSnapshot, {
    ..ready,
    latest_task_execution_proof: Some(report),
  })
  assert_eq(review_count(loading), 1)
  let (_, offline) = update(send, SnapshotLoaded(Err("offline")), loading)
  assert_true(operator_block(offline) is Some(HostUnavailable))
  assert_true(robot_context_test_html(offline).contains("earlier"))
  let (_, failed) = update(send, TaskExecutionProofLoaded(Err("interrupted")), {
    ..ready,
    latest_task_execution_proof: Some(report),
  })
  let stale = failed.latest_task_execution_proof.unwrap()
  assert_true(operator_block(failed) is Some(HistoryUnavailable))
  assert_false(stale.complete)
  assert_true(stale.latest is None && stale.closed_attempts.is_empty())
  assert_eq(review_count(failed), 1)
  let robot = { ..ready.snapshot.robot, root: "different/book", }
  let (_, switched) = update(
    send,
    SnapshotLoaded(Ok({ ..ready.snapshot, robot, })),
    failed,
  )
  assert_true(switched.latest_task_execution_proof is None)
  let undated = parse_task_execution_proof_payload({
    "latest_snapshot_id": "",
    "execution_count": 1,
    "verified_count": 0,
    "executions": [
      { "status": "incomplete", "snapshot": { "task_id": "unknown" } },
    ],
  }).unwrap()
  assert_true(undated.latest is None)
  assert_true(undated.needs_review("any"))
  assert_eq(undated.open_attempts[0].snapshot.task_id, "unknown")
}

///|
test "the active runtime endpoint and counted attempts must match the current readiness reports" {
  let ready = verified_operator(init_model())
  let changed = {
    ..ready.runtime_supervisor_status,
    bridge_base_url: "http://127.0.0.1:8888",
  }
  assert_true(
    operator_block({ ..ready, runtime_supervisor_status: changed, })
    is Some(Unverified),
  )
  let added = {
    ..ready.latest_platform_readiness.unwrap(),
    task_execution_count: 1,
  }
  assert_true(
    operator_block({ ..ready, latest_platform_readiness: Some(added), })
    is Some(Unverified),
  )
  let foreign = parse_task_execution_proof_payload({
    "latest_snapshot_id": "",
    "execution_count": 1,
    "verified_count": 0,
    "executions": [
      {
        "status": "outcome-unconfirmed",
        "unresolved": true,
        "command_outcome_status": "identity-unconfirmed",
        "robot_id": "another-robot",
        "snapshot": { "task_id": "unbound" },
      },
    ],
  }).unwrap()
  assert_true(
    operator_block({ ..ready, latest_task_execution_proof: Some(foreign), })
    is Some(OutcomeUnknown),
  )
}

///|
test "ticks wait for slow reports and keep health independent from the history read" {
  let ready = verified_operator(init_model())
  let send = (_ : Msg) => @rabbita.none
  let (_, started) = update(send, RefreshReports, ready)
  let revision = started.evidence_revision
  let (_, waiting) = update(send, PollRuntimeHealth, started)
  assert_eq(waiting.pending_reports, 4)
  assert_eq(waiting.evidence_revision, revision)
  assert_true(waiting.polling_health)
  let deliver = (msg : Msg, model : AppModel) => {
    update(send, EvidenceReply(revision, msg), model).1
  }
  let health = deliver(RuntimeHealthLoaded(Err("offline")), waiting)
  assert_false(health.polling_health)
  let supervisor = deliver(
    RuntimeSupervisorLoaded(Ok(ready.runtime_supervisor_status)),
    health,
  )
  let platform = deliver(
    PlatformReadinessLoaded(
      Ok({ report: ready.latest_platform_readiness.unwrap(), plan: None, }),
    ),
    supervisor,
  )
  let live = deliver(
    MoonroboLiveReadinessLoaded(
      Ok(ready.latest_moonrobo_live_readiness.unwrap()),
    ),
    platform,
  )
  let (_, tick) = update(send, PollRuntimeHealth, live)
  assert_eq(tick.pending_reports, 1)
  assert_true(tick.polling_health)
  assert_true(operator_block(tick) is Some(Unverified))
  let last = deliver(TaskExecutionProofLoaded(Err("missing receipt")), tick)
  assert_eq(last.pending_reports, 0)
  assert_true(
    last.latest_task_execution_proof.unwrap().error is Some("missing receipt"),
  )
  let (_, retry) = update(send, PollRuntimeHealth, last)
  assert_eq(retry.pending_reports, 4)
  assert_true(operator_block(retry) is Some(HistoryUnavailable))
  assert_true(operator_flow_blocked(retry))
}

///|
test "only live workspaces poll the full readiness group and stale replies cannot cross robots" {
  let send = (_ : Msg) => @rabbita.none
  let ready = verified_operator(init_model())
  let sample = {
    ..ready,
    snapshot: { ..ready.snapshot, telemetry_source: Some(Sample), },
  }
  let (_, idle) = update(send, PollRuntimeHealth, sample)
  assert_eq(idle.pending_reports, 0)
  assert_true(idle.polling_health)
  let (_, opened) = update(send, RefreshSnapshot, idle)
  let (_, g1) = update(send, SelectRobotContext("g1-simulation"), opened)
  let (_, ignored) = update(
    send,
    LedgerReply(opened.ledger_revision, RoboSessionLoaded(Err("old"))),
    g1,
  )
  assert_eq(ignored.robo_session_status, g1.robo_session_status)
  let (_, back) = update(send, SelectRobotContext("workspace"), ignored)
  let (_, stale) = update(
    send,
    EvidenceReply(opened.evidence_revision, SnapshotLoaded(Ok(ready.snapshot))),
    back,
  )
  assert_true(stale.loading)
  assert_true(stale.latest_task_execution_proof is None)
  let (_, fresh) = update(
    send,
    EvidenceReply(back.evidence_revision, SnapshotLoaded(Ok(sample.snapshot))),
    stale,
  )
  assert_false(fresh.loading)
  assert_true(sample_frame(fresh.snapshot))
}
