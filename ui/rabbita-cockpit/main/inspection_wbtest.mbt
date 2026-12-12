///|
test "return to the filtered list without restoring superseded command state" {
  let origin = {
    ..init_model(),
    active_view: "tasks",
    tasks_section: "history",
    approval_id: "old",
    history_filter: { ..empty_history_filter(), query: "job", limit: 20, },
  }
  let send = (_ : Msg) => @rabbita.none
  let (_, detail) = update(
    send,
    FilterHistory({
      ..empty_history_filter(),
      query: "open-1",
      exact_snapshot: true,
    }),
    origin,
  )
  assert_eq(detail.inspection_path.length(), 1)
  let (_, restored) = update(send, ReturnFromInspection, reset_command(detail))
  assert_eq(restored.history_filter.query, "job")
  assert_eq(restored.history_filter.limit, 20)
  assert_eq(restored.approval_id, "")
  assert_true(restored.inspection_path.is_empty())
}

///|
test "inspect a restriction and a receipt without crossing books on return" {
  let send = (_ : Msg) => @rabbita.none
  let start = { ..init_model(), approval_id: "old", }
  let (_, checks) = update(send, OpenInspection("readiness"), start)
  let (_, list) = update(send, OpenInspection("history"), checks)
  let (_, back) = update(send, ReturnFromInspection, list)
  assert_eq(back.active_view, "diagnostics")
  assert_eq(back.diagnostics_section, "readiness")
  let other = { ..start.snapshot.robot, root: "/new-book", }
  let (_, switched) = update(
    send,
    SnapshotLoaded(Ok({ ..start.snapshot, robot: other, })),
    list,
  )
  assert_true(switched.inspection_path.is_empty())
  assert_eq(switched.approval_id, "")
  let (_, stay) = update(send, ReturnFromInspection, switched)
  assert_eq(stay.snapshot.robot.root, "/new-book")
  assert_eq(stay.active_view, switched.active_view)
}
