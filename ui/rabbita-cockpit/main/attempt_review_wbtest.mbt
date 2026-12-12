///|
fn review_test_model(rows : Array[Json]) -> AppModel {
  let proof = parse_task_execution_proof_payload({
    "latest_snapshot_id": "",
    "execution_count": rows.length(),
    "verified_count": 0,
    "executions": rows,
  }).unwrap()
  { ..init_model(), latest_task_execution_proof: Some(proof), }
}

///|
fn review_test_overview(model : AppModel) -> String {
  let page = test_pure_component(model~, update=(_ : Msg, model) => model, view=(
    emit,
    model,
  ) => render_attempt_overview(emit, model))
  render_test_dom(page)
}

///|
test "review a single unconfirmed outcome alongside a later independent success" {
  let model = review_test_model([
    history_test_row(1, "verified"),
    history_test_row(2, "failed", time="2000"),
    {
      "status": "outcome-unconfirmed",
      "snapshot": {
        "task_id": "job-A",
        "snapshot_id": "open-1",
        "receipt_id": "receipt-3",
        "bridge_request_id": "bridge-3",
        "physical_feedback_path": "record/a.frame",
        "captured_at_ms": "3000",
      },
    },
    history_test_row(4, "verified", time="4000"),
  ])
  assert_eq(review_count(model), 1)
  let overview = review_test_overview(model)
  assert_true(overview.contains("receipt-3"))
  assert_true(overview.contains("receipt-4"))
  assert_true(overview.contains("Recent work"))
  assert_true(overview.contains("Robot on record"))
  assert_true(overview.contains(">Unknown<"))
  assert_false(overview.contains("record/a.frame"))
  let filter = review_filter(model)
  assert_true(filter.exact_snapshot)
  assert_eq(filter.query, "open-1")
  let detail = history_test_html({ ..model, history_filter: filter, })
  let (visible, files) = detail.split_once("Source files").unwrap()
  assert_true(visible.contains("attempt-detail"))
  assert_true(visible.contains("receipt-3"))
  assert_true(visible.contains("bridge-3"))
  assert_true(visible.contains("Unconfirmed"))
  assert_true(visible.contains("does not confirm the outcome."))
  assert_false(visible.contains("record/a.frame"))
  assert_true(files.contains("record/a.frame"))
  assert_false(detail.contains("receipt-4"))
  assert_false(detail.contains("receipt-1"))
}

///|
test "review filters unrelated robots without hiding unmatched identities" {
  let model = review_test_model([
    {
      "status": "runtime-healthy",
      "robot_id": "another",
      "snapshot": { "task_id": "not-here", "snapshot_id": "taken" },
    },
    {
      "status": "outcome-unconfirmed",
      "robot_id": "conflicted",
      "command_outcome_status": "receipt-mismatch",
      "command_outcome_message": "The receipt does not match this execution.",
      "snapshot": {
        "task_id": "inspect",
        "snapshot_id": "ours",
        "receipt_id": "R",
      },
    },
    history_test_row(3, "incomplete"),
    history_test_row(4, "failed"),
  ])
  assert_eq(review_count(model), 2)
  let filter = review_filter(model)
  assert_true(filter.unresolved_only)
  assert_false(filter.exact_snapshot)
  let list = history_test_html({ ..model, history_filter: filter, })
  assert_true(list.contains("Select an attempt"))
  assert_false(list.contains("not-here"))
  assert_false(list.contains("receipt-4"))
  assert_true(list.contains("receipt-3"))
  let conflict = model.latest_task_execution_proof.unwrap().open_attempts[1]
  let selected = history_test_html({
    ..model,
    history_filter: conflict.selection(),
  })
  assert_true(selected.contains("Conflicting evidence"))
  assert_true(selected.contains("The receipt does not match this execution."))
}

///|
test "an ambiguous or missing identifier never auto-opens a different receipt" {
  let original = history_test_row(1, "incomplete")
  let replacement : Json = {
    "status": "failed",
    "snapshot": {
      "task_id": "other",
      "snapshot_id": "try-1",
      "receipt_id": "replacement",
    },
  }
  let model = review_test_model([original, replacement])
  assert_true(review_filter(model).unresolved_only)
  let first = model.latest_task_execution_proof.unwrap().open_attempts[0]
  let selected = first.selection()
  let detail = history_test_html({ ..model, history_filter: selected, })
  assert_true(detail.contains("receipt-1"))
  assert_false(detail.contains("replacement"))
  let after_refresh = history_test_html({
    ..review_test_model([replacement]),
    history_filter: selected,
  })
  assert_true(after_refresh.contains("no longer available"))
  assert_false(after_refresh.contains("replacement"))
  let identical = review_test_model([original, original])
  let both = history_test_html({ ..identical, history_filter: selected, })
  assert_true(both.contains("share an identifier"))
  assert_false(both.contains("attempt-detail"))
  assert_eq(both.split(">receipt-1<").count(), 3)
  let legacy = review_test_model([
    {
      "status": "incomplete",
      "snapshot": { "task_id": "task", "receipt_id": "R" },
    },
  ])
  assert_true(review_filter(legacy).unresolved_only)
}
