///|
fn history_test_html(model : AppModel, summary~ : Bool = false) -> String {
  let page = test_pure_component(model~, update=(_ : Msg, model) => model, view=(
    emit,
    model,
  ) => render_execution_history(emit, model, summary~))
  render_test_dom(page)
}

///|
fn history_test_row(
  id : Int32,
  status : String,
  time~ : String = "1000",
) -> Json {
  {
    "snapshot": {
      "task_id": if id < 4 {
        "job-A"
      } else {
        "job-B"
      },
      "snapshot_id": "try-\{id}",
      "receipt_id": "receipt-\{id}",
      "captured_at_ms": time,
    },
    "status": status,
    "verified": status == "verified",
  }
}

///|
test "History exposes each receipt once and System links back to one snapshot" {
  let latest = history_test_row(4, "verified", time="4000")
  let report = parse_task_execution_proof_payload({
    "latest_snapshot_id": "try-4",
    "latest": latest,
    "execution_count": 4,
    "verified_count": 2,
    "executions": [
      history_test_row(1, "verified"),
      history_test_row(2, "failed", time="2000"),
      history_test_row(3, "outcome-unconfirmed", time="3000"),
      latest,
    ],
  }).unwrap()
  let model = { ..init_model(), latest_task_execution_proof: Some(report), }
  let html = history_test_html(model)
  for id in 1..<=4 {
    // Ignore the stable focus key, which also contains the receipt ID.
    assert_eq(html.split(">receipt-\{id}<").count(), 2)
  }
  assert_true(html.contains("Unresolved attempts"))
  assert_true(html.contains("Closed attempts"))
  assert_eq(html.split("class=\"history-task\"").count(), 3)
  assert_eq(report.closed_attempts[0].snapshot.snapshot_id, Some("try-4"))
  let filter = empty_history_filter()
  let jobs = { ..filter, query: " JOB-A ", }
  assert_eq(jobs.matches(report.closed_attempts).length(), 2)
  assert_eq(jobs.matches(report.open_attempts).length(), 1)
  let receipts = { ..filter, query: "receipt-2", }
  assert_eq(receipts.matches(report.closed_attempts).length(), 1)
  assert_eq(receipts.matches(report.open_attempts).length(), 0)
  let system = history_test_html(model, summary=true)
  assert_true(system.contains("Find in History"))
  assert_true(system.contains("View all attempts"))
  let (_, task) = update(
    _ => @rabbita.none,
    FilterHistory(attempt_filter(report.open_attempts[0].snapshot)),
    { ..model, active_view: "diagnostics", },
  )
  assert_eq(task.active_view, "tasks")
  assert_eq(cockpit_section(task), "history")
  let selected = history_test_html(task)
  assert_true(selected.contains("receipt-3"))
  assert_false(selected.contains("receipt-4"))
  assert_eq(open_inspection(task, "history").history_filter.query, "")
}

///|
test "undated failure differs from an empty book, an incomplete report and an empty search" {
  let report = parse_task_execution_proof_payload({
    "latest_snapshot_id": "",
    "execution_count": 1,
    "verified_count": 0,
    "executions": [history_test_row(2, "failed", time="0")],
  }).unwrap()
  let model = { ..init_model(), latest_task_execution_proof: Some(report), }
  let html = history_test_html(model)
  assert_true(html.contains("Unknown capture time"))
  assert_true(html.contains("receipt-2"))
  assert_false(html.contains("Latest execution"))
  assert_false(report.needs_review("any"))
  let absent = { ..model.history_filter, query: "missing", }
  assert_true(
    history_test_html({ ..model, history_filter: absent, }).contains(
      "No matching attempts.",
    ),
  )
  let empty = { ..report, execution_count: 0, closed_attempts: [], }
  assert_true(
    history_test_html({ ..model, latest_task_execution_proof: Some(empty), }).contains(
      "No executions recorded.",
    ),
  )
  let legacy = parse_task_execution_proof_payload({
    "latest_snapshot_id": "try-9",
    "execution_count": 2,
    "verified_count": 0,
    "latest": history_test_row(9, "failed"),
  }).unwrap()
  let partial = history_test_html({
    ..model,
    latest_task_execution_proof: Some(legacy),
  })
  assert_true(partial.contains("Execution history is incomplete."))
  assert_true(partial.contains("receipt-9"))
}

///|
test "large histories limit initial rendering and search beyond the current page" {
  let rows = Array::makei(1000, i => history_test_row(i, "failed"))
  let report = parse_task_execution_proof_payload({
    "latest_snapshot_id": "try-999",
    "latest": rows[999],
    "execution_count": 1000,
    "verified_count": 0,
    "executions": rows,
  }).unwrap()
  let model = { ..init_model(), latest_task_execution_proof: Some(report), }
  let html = history_test_html(model)
  assert_true(html.contains("Show more attempts"))
  assert_true(html.contains("receipt-999"))
  assert_false(html.contains("receipt-989"))
  let more = { ..model.history_filter, limit: 2 * HISTORY_PAGE_SIZE, }
  assert_true(
    history_test_html({ ..model, history_filter: more, }).contains(
      "receipt-989",
    ),
  )
  let pinned = attempt_filter(report.closed_attempts[998].snapshot)
  let selected = history_test_html({ ..model, history_filter: pinned, })
  assert_true(selected.contains("receipt-1"))
  assert_false(selected.contains("receipt-10"))
  assert_false(selected.contains("Show more attempts"))
}
