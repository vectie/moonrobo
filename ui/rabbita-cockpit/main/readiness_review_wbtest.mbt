///|
fn readiness_test_html(model : AppModel) -> String {
  let page = test_pure_component(
    model~,
    update=(_ : Msg, model) => model,
    view=render_platform_readiness,
  )
  render_test_dom(page)
}

///|
fn blocked_readiness_fixture() -> AppModel {
  let model = verified_operator(init_model())
  let report = {
    ..model.latest_platform_readiness.unwrap(),
    root: model.snapshot.robot.root,
    ready: false,
    status: "blocked",
    check_count: 3,
    pass_count: 1,
    fail_count: 2,
    checks: [
      {
        code: "robobook-ready",
        status: "pass",
        message: "book exists",
        path: "book/profile.json",
      },
      {
        code: "bridge-contract-ready",
        status: "fail",
        message: "bridge not recorded",
        path: "bridge/contract.json",
      },
      {
        code: "runtime-health-ready",
        status: "fail",
        message: "health missing",
        path: "runtime/health.json",
      },
    ],
  }
  {
    ..model,
    latest_platform_readiness: Some(report),
    latest_platform_readiness_plan: Some(@readiness.plan(report)),
  }
}

///|
test "readiness leads with the prioritized observation and a read-only inspection" {
  let model = blocked_readiness_fixture()
  let html = readiness_test_html(model)
  let lead = html.split("<details").collect()[0]
  for
    text in [
      "Runtime health", "health missing", "runtime/health.json", "Inspect connection",
    ] {
    assert_true(lead.contains(text))
  }
  for
    text in [
      "bridge not recorded", "book exists", "Passed checks", "Readiness report",
      "/api/runtime/supervisor/start", "metric-grid",
    ] {
    assert_false(lead.contains(text))
    assert_true(html.contains(text))
  }
  for
    label in [
      "Bootstrap Platform", "Prove Runtime", "Prove Loop", "Proof Session",
    ] {
    assert_true(html.contains(label))
  }
  assert_true(
    check_inspection("runtime-health-ready")
    is (_, _, OpenInspection("connection")),
  )
  assert_true(
    check_inspection("task-execution-ready")
    is (_, _, OpenInspection("history")),
  )
  assert_true(
    check_inspection("task-message-present") is (_, _, OpenInspection("chat")),
  )
  assert_true(check_inspection("new-check") is (_, _, RefreshSnapshot))
  let missing = readiness_test_html({
    ..model,
    snapshot: {
      ..model.snapshot,
      sidecar: { ..model.snapshot.sidecar, command_available: false, },
    },
  })
  assert_true(
    missing.split("<details").collect()[0].contains("bridge/contract.json"),
  )
}

///|
test "readiness keeps an unresolved receipt one click away before passing or failed checks" {
  let model = blocked_readiness_fixture()
  let proof = parse_task_execution_proof_payload({
    "execution_count": 1,
    "verified_count": 0,
    "latest_snapshot_id": "try-3",
    "executions": [history_test_row(3, "outcome-unconfirmed")],
  }).unwrap()
  let html = readiness_test_html({
    ..model,
    latest_task_execution_proof: Some(proof),
  })
  let first = html.split("diagnostic-lead").collect()[0]
  for
    text in [
      "receipt-3", "history-jump", "Find in History", "View all attempts",
    ] {
    assert_true(first.contains(text))
  }
  assert_false(first.contains("<details"))
}

///|
test "readiness distinguishes a missing, loading, mismatched and incomplete report from a pass" {
  let model = blocked_readiness_fixture()
  let loading = readiness_test_html({
    ..model,
    latest_platform_readiness: None,
    loading: true,
  })
  assert_true(loading.contains(">Loading<"))
  assert_false(loading.contains("The readiness report is unavailable."))
  let missing = readiness_test_html({
    ..model,
    latest_platform_readiness: None,
    pending_reports: 0,
  })
  assert_true(missing.contains("The readiness report is unavailable."))
  assert_true(missing.contains("Refresh evidence"))
  let report = model.latest_platform_readiness.unwrap()
  let mismatch = readiness_test_html({
    ..model,
    latest_platform_readiness: Some({ ..report, root: "another/book", }),
  })
  assert_true(mismatch.contains("different robot or RoboBook"))
  assert_false(mismatch.contains("health missing"))
  let ready = {
    ..report,
    ready: true,
    status: "ready",
    check_count: 1,
    pass_count: 1,
    fail_count: 0,
    checks: [report.checks[0]],
  }
  let complete = readiness_test_html({
    ..model,
    latest_platform_readiness: Some(ready),
    latest_platform_readiness_plan: None,
  })
  assert_true(complete.contains("All reported platform checks passed."))
  let incomplete = readiness_test_html({
    ..model,
    latest_platform_readiness: Some({ ..ready, checks: [], }),
  })
  assert_true(incomplete.contains("The readiness report is incomplete."))
  assert_true(incomplete.contains(">Incomplete<"))
  assert_false(incomplete.contains("All reported platform checks passed."))
}

///|
test "connection only labels observed live telemetry fresh and keeps runtime controls explicit" {
  let model = verified_operator(init_model())
  let live = emergency_test_html(model, bridge=true)
  let lead = live.split("<details").collect()[0]
  assert_true(lead.contains("Telemetry fresh"))
  assert_true(lead.contains("1 ms"))
  for
    label in [
      "Prepare Launch", "Start Runtime", "Stop Runtime", "Emergency Stop", "Validate Session",
    ] {
    assert_true(live.contains(label))
    assert_false(lead.contains(label))
  }
  let snapshot = model.snapshot
  for
    sample in [
      { ..snapshot, telemetry_source: Some(Recorded), },
      { ..snapshot, telemetry: { ..snapshot.telemetry, errors: 1, }, },
      { ..snapshot, bridge: { ..snapshot.bridge, telemetry_age_ms: None, }, },
    ] {
    let html = emergency_test_html({ ..model, snapshot: sample, }, bridge=true)
    assert_false(html.contains("Telemetry fresh"))
    assert_true(html.contains("Telemetry unavailable"))
  }
}
