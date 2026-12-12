///|
fn journey_step(model : AppModel, msg : Msg) -> AppModel {
  update(_ => @rabbita.none, msg, model).1
}

///|
test "Back retraces a receipt, a paged search and Readiness without replaying search edits" {
  let rows = Array::makei(HISTORY_PAGE_SIZE + 6, i => {
    history_test_row(i, "failed")
  })
  let start = { ..review_test_model(rows), active_view: "operate", }
  let checks = journey_step(start, OpenInspection("readiness"))
  let list = journey_step(checks, OpenInspection("history"))
  let query = { ..empty_history_filter(), query: "job-B", }
  let first = journey_step(list, FilterHistory(query))
  assert_false(history_test_html(first).contains(">receipt-4<"))
  let more = { ..query, limit: 2 * HISTORY_PAGE_SIZE, }
  let expanded = journey_step(first, FilterHistory(more))
  assert_true(history_test_html(expanded).contains(">receipt-4<"))
  let closed = expanded.latest_task_execution_proof.unwrap().closed_attempts
  let row = closed
    .iter()
    .find_first(row => row.snapshot.receipt_id == Some("receipt-4"))
    .unwrap()
  let detail = journey_step(expanded, FilterHistory(row.selection()))
  assert_true(history_test_html(detail).contains("attempt-detail"))
  let restored = journey_step(detail, ReturnFromInspection)
  assert_eq(cockpit_section(restored), "history")
  assert_eq(restored.history_filter.query, query.query)
  assert_eq(restored.history_filter.limit, more.limit)
  let page = history_test_html(restored)
  assert_true(page.contains(">receipt-4<"))
  assert_false(page.contains(">receipt-1<"))
  let back = journey_step(restored, ReturnFromInspection)
  assert_eq(back.active_view, "diagnostics")
  assert_eq(back.diagnostics_section, "readiness")
  let home = journey_step(back, ReturnFromInspection)
  assert_eq(home.active_view, "operate")
  assert_true(home.inspection_path.is_empty())
}

///|
test "a selected attempt can close while open and Back shows only the remaining work" {
  let other = history_test_row(2, "incomplete", time="2000")
  let start = review_test_model([history_test_row(1, "incomplete"), other])
  let list = journey_step(start, FilterHistory(review_filter(start)))
  let selected = list.latest_task_execution_proof.unwrap().open_attempts[1]
  let detail = journey_step(list, FilterHistory(selected.selection()))
  assert_true(history_test_html(detail).contains(">Needs review<"))
  let verified : Json = {
    "snapshot": {
      "task_id": "job-A",
      "snapshot_id": "try-1",
      "receipt_id": "receipt-1",
      "captured_at_ms": "1000",
    },
    "status": "verified",
    "verified": true,
    "command_outcome_verified": true,
  }
  let report = parse_task_execution_proof_payload({
    "execution_count": 2,
    "verified_count": 1,
    "latest_snapshot_id": "try-2",
    "latest": other,
    "executions": [verified, other],
  })
  let updated = journey_step(detail, TaskExecutionProofLoaded(report))
  let receipt = history_test_html(updated)
  assert_true(receipt.contains(">receipt-1<"))
  assert_true(receipt.contains(">Verified<"))
  assert_false(receipt.contains(">receipt-2<"))
  let back = journey_step(updated, ReturnFromInspection)
  assert_true(back.history_filter.unresolved_only)
  let remaining = history_test_html(back)
  assert_true(remaining.contains("Select an attempt"))
  assert_true(remaining.contains(">receipt-2<"))
  assert_false(remaining.contains(">receipt-1<"))
  let home = journey_step(back, ReturnFromInspection)
  assert_eq(review_count(home), 1)
  assert_eq(review_filter(home).query, "try-2")
}

///|
test "reordered duplicate receipts stay bound to the selected bridge request until it disappears" {
  fn attempt(request : String) -> Json {
    {
      "snapshot": {
        "task_id": "job",
        "snapshot_id": "shared",
        "receipt_id": "same-receipt",
        "bridge_request_id": request,
      },
      "status": "incomplete",
    }
  }
  let a = attempt("dispatch-a")
  let b = attempt("dispatch-b")
  let start = review_test_model([a, b])
  let list = journey_step(start, FilterHistory(review_filter(start)))
  let selected = list.latest_task_execution_proof.unwrap().open_attempts[0]
  let detail = journey_step(list, FilterHistory(selected.selection()))
  assert_true(history_test_html(detail).contains(">dispatch-b<"))
  let switched = review_test_model([b, a]).latest_task_execution_proof.unwrap()
  let reordered = journey_step(detail, TaskExecutionProofLoaded(Ok(switched)))
  let pinned = history_test_html(reordered)
  assert_true(pinned.contains(">dispatch-b<"))
  assert_false(pinned.contains(">dispatch-a<"))
  let survivor = review_test_model([a]).latest_task_execution_proof.unwrap()
  let removed = journey_step(reordered, TaskExecutionProofLoaded(Ok(survivor)))
  let missing = history_test_html(removed)
  assert_true(missing.contains("no longer available"))
  assert_false(missing.contains("attempt-detail"))
  assert_false(missing.contains(">dispatch-a<"))
  let back = journey_step(removed, ReturnFromInspection)
  assert_true(history_test_html(back).contains(">same-receipt<"))
  let reopened = journey_step(
    back,
    FilterHistory(survivor.open_attempts[0].selection()),
  )
  assert_true(history_test_html(reopened).contains(">dispatch-a<"))
}

///|
test "a late reply cannot replace an interrupted receipt inspection or clear its warning" {
  let start = {
    ..review_test_model([history_test_row(1, "incomplete")]),
    loading: false,
    error: None,
    robot_context: "workspace",
    last_source: "local host",
  }
  let detail = journey_step(start, FilterHistory(review_filter(start)))
  let first = journey_step(detail, RefreshReports)
  let current = journey_step(first, RefreshReports)
  let failed = journey_step(
    current,
    EvidenceReply(
      current.evidence_revision,
      TaskExecutionProofLoaded(Err("offline")),
    ),
  )
  let report = review_test_model([history_test_row(1, "failed")]).latest_task_execution_proof.unwrap()
  let late = journey_step(
    failed,
    EvidenceReply(first.evidence_revision, TaskExecutionProofLoaded(Ok(report))),
  )
  assert_eq(late.pending_reports, failed.pending_reports)
  assert_true(operator_block(late) is Some(HistoryUnavailable))
  let warning = history_test_html(late)
  assert_true(warning.contains("Execution history unavailable"))
  assert_true(warning.contains(">receipt-1<"))
  assert_true(warning.contains(">Needs review<"))
  let retry = journey_step(late, RefreshReports)
  let recovered = journey_step(
    retry,
    EvidenceReply(retry.evidence_revision, TaskExecutionProofLoaded(Ok(report))),
  )
  let result = history_test_html(recovered)
  assert_false(result.contains("Execution history unavailable"))
  assert_true(result.contains("attempt-detail"))
  assert_true(result.contains(">Execution failed<"))
  assert_eq(review_count(recovered), 0)
}
