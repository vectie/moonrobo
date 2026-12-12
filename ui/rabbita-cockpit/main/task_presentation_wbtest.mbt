///|
fn message_test_html(model : AppModel) -> String {
  let page = test_pure_component(model~, update=(_ : Msg, model) => model, view=(
    emit,
    model,
  ) => {
    div(
      [
        render_task_message(emit, model),
        ..render_task_message_ledger(emit, model),
      ],
    )
  })
  render_test_dom(page)
}

///|
fn message_has_scope(html : String, text : String, scope : String) -> Bool {
  for part in html.split("<") {
    if part.has_suffix(">\{text}") &&
      part.contains("data-i18n-scope=\"\{scope}\"") {
      return true
    }
  }
  false
}

///|
test "chat groups saved turns without losing duplicates or guessing a time" {
  let first = task_conversation_turn(
    "same-id", "Task ID", "0", "Review", "needs-evaluation: Evaluate the message-derived intent through the safety pipeline.",
    "command-intent-review", "needs-evaluation", "/saved/evaluate", "true", "false",
  )
  let html = message_test_html({
    ..init_model(),
    task_message: "new operator draft",
    latest_task_conversation: Some({
      message: "Loaded 3 Robo conversation turn(s)",
      turn_count: "3",
      latest_task_id: "Task ID",
      turns: [
        first,
        { ..first, task_id: "other", user_text: "inspect current telemetry", },
        {
          ..first,
          created_at_ms: "1700000000000",
          user_text: "inspect again",
          physical_execution_allowed: "true",
        },
      ],
    }),
  })
  assert_eq(html.split("class=\"task-message-group\"").count(), 3)
  assert_eq(html.split("class=\"task-exchange\"").count(), 4)
  assert_eq(html.split("Time unknown").count(), 3)
  assert_true(html.contains(recorded_time("1700000000000")))
  assert_true(message_has_scope(html, "Review", "content"))
  assert_true(message_has_scope(html, "Task ID", "technical"))
  assert_true(html.contains("Plan allowed physical execution"))
  assert_true(html.contains("Plan blocked physical execution"))
  assert_true(html.contains("current-restriction"))
  assert_false(html.contains(">new operator draft<"))
  assert_true(html.contains("Turn details"))
  assert_true(message_has_scope(html, "/saved/evaluate", "technical"))
}

///|
test "saved approval leaves gated execution disabled and the source available" {
  let item = task_message_ledger_item(
    "task-A", "inspect current telemetry", "command-intent-review", "ready-to-dispatch",
    "/saved/route", "/saved/dispatch", "true", "true", "true", "false", "true", "true",
    "/saved/task-message.json",
  )
  let html = message_test_html({
    ..init_model(),
    focused_task_message_task_id: "task-A",
    latest_task_message_ledger: Some({
      message: "Loaded 2 task message(s)",
      message_count: "2",
      messages: [item, { ..item, goal: "inspect again", }],
    }),
  })
  assert_eq(html.split("class=\"task-message-group\"").count(), 2)
  assert_eq(html.split("task-message-row focused").count(), 3)
  assert_true(html.contains("Approval recorded"))
  assert_true(html.contains("Ready for dispatch"))
  assert_true(html.contains("ready-to-dispatch"))
  assert_true(html.contains("Saved approvals do not authorize a new command."))
  assert_true(html.contains("Message details"))
  assert_true(message_has_scope(html, "/saved/task-message.json", "technical"))
  assert_true(html.contains("Open Message"))
  assert_eq(html.split(">Execute<").count(), 3)
  for part in html.split("<button") {
    let button = part.split("</button>").collect()[0]
    if button.contains(">Execute") {
      assert_true(button.contains("disabled"))
    }
  }
}

///|
test "a rejected refresh keeps saved messages and replies distinct from an empty ledger" {
  let loading = message_test_html({
    ..init_model(),
    loading_task_messages: true,
    loading_task_conversation: true,
  })
  assert_true(loading.contains("Loading saved replies…"))
  assert_true(loading.contains("Loading saved messages…"))
  assert_false(loading.contains("No saved messages."))
  let empty = message_test_html({
    ..init_model(),
    latest_task_message_ledger: Some({
      message: "Loaded 0 task message(s)",
      message_count: "0",
      messages: [],
    }),
  })
  assert_true(empty.contains("No saved messages."))
  let failed = message_test_html({
    ..init_model(),
    task_conversation_status: "Robo conversation rejected: unavailable",
    task_message_ledger_status: "Task-message ledger rejected: unavailable",
    latest_task_conversation: Some({
      message: "Loaded 1 Robo conversation turn(s)",
      turn_count: "1",
      latest_task_id: "job",
      turns: [
        task_conversation_turn(
          "turn", "job", "0", "saved request", "saved response", "review", "needs-approval",
          "", "true", "false",
        ),
      ],
    }),
    latest_task_message_ledger: Some({
      message: "Loaded 1 task message(s)",
      message_count: "1",
      messages: [
        task_message_ledger_item(
          "job", "saved goal", "review", "needs-approval", "", "", "true", "true",
          "false", "false", "true", "false", "/saved/job.json",
        ),
      ],
    }),
  })
  assert_true(
    failed.contains("Could not load saved replies. Refresh to retry."),
  )
  assert_true(
    failed.contains("Could not load saved messages. Refresh to retry."),
  )
  assert_true(failed.contains("Refresh messages"))
  assert_true(failed.contains("saved response"))
  assert_true(failed.contains("saved goal"))
  assert_false(failed.contains("No saved messages."))
}

///|
test "a changed draft is never shown as the prompt of an earlier task" {
  let html = message_test_html({
    ..init_model(),
    task_message: "new request",
    task_message_status: "previous result",
    latest_task_message: Some({
      message: "previous result",
      task_id: "prior-task",
      session_id: "prior-session",
      classification: "observation",
      next_route: "/prior-route",
      requires_review: "false",
      memory_path: "/prior-memory",
      card_count: "1",
      resident_availability: "ready",
      inline_conversation: None,
      inline_loop_proof: None,
      inline_live_readiness: None,
      inline_handoff: None,
    }),
  })
  assert_true(html.contains("Last task status"))
  assert_true(html.contains("previous result"))
  assert_true(html.contains("value=\"new request\""))
  assert_false(html.contains(">new request<"))
  assert_false(html.contains("No message drafted"))
}

///|
test "independent chat submissions on one telemetry frame keep both storage keys" {
  let model = init_model()
  let first = task_message_body(model, submitted_at="1700000000000")
  let second = task_message_body(model, submitted_at="1700000000000")
  guard first is { "message_id": String(a), "now_ms": "1700000000000", .. } else {
    abort("missing submission time")
  }
  guard second is { "message_id": String(b), .. } else {
    abort("missing message ID")
  }
  assert_true(a != b)
  guard robo_loop_body(model)
    is {
      "loop_id": String(loop_id),
      "now_ms": String(created),
      "turn": {
        "now_ms": String(turn_time),
        "task_message": {
          "now_ms": String(message_time),
          "message_id": String(id),
          ..
        },
        ..
      },
      ..
    } else {
    abort("missing task loop")
  }
  assert_true(created != "0")
  assert_eq(created, turn_time)
  assert_eq(created, message_time)
  assert_true(id.has_prefix("cockpit-\{created}-"))
  assert_true(loop_id.has_prefix("rabbita-robo-loop-\{created}-"))
}

///|
test "an inline review refreshes the ledger and surfaces the latest task first" {
  let first = task_conversation_turn(
    "turn1", "old", "100", "inspect status", "accepted", "observation", "accepted",
    "", "false", "false",
  )
  let next = {
    ..first,
    turn_id: "turn2",
    task_id: "new",
    created_at_ms: "200",
    user_text: "check battery status",
    requires_review: "true",
  }
  let submitted = task_message_result(
    "new",
    "-",
    "maintenance-review",
    "/review",
    "true",
    "/memory",
    "1",
    "observing",
    inline_conversation=Some({
      turn_count: "2",
      message: "Loaded 2 Robo conversation turn(s)",
      latest_task_id: "new",
      turns: [first, next],
    }),
  )
  let (_, saved) = update(
    _ => @rabbita.none,
    TaskMessageSubmitted(Ok(submitted)),
    init_model(),
  )
  assert_true(saved.loading_task_messages)
  assert_true(saved.loading_task_message_review)
  assert_false(saved.loading_task_conversation)
  let html = message_test_html(saved)
  assert_true(
    html.split("inspect status").collect()[0].contains("check battery status"),
  )
}

///|
test "open a saved message in Review and return to the same history with the draft intact" {
  let send = (_ : Msg) => @rabbita.none
  let model = {
    ..init_model(),
    active_view: "tasks",
    tasks_section: "history",
    task_message: "unsent draft",
    history_filter: { ..empty_history_filter(), query: "term", },
  }
  let (_, opened) = update(
    send,
    OpenTaskMessageReviewRoute(task_message_detail_route("message-1")),
    model,
  )
  assert_eq(opened.tasks_section, "review")
  assert_eq(opened.inspection_path.length(), 1)
  let result = task_message_review_result(
    "message-1",
    "observation",
    "/observe",
    "observation",
    "false",
    "false",
    "",
    "Review",
    None,
  )
  let (_, selected) = update(send, TaskMessageReviewLoaded(Ok(result)), opened)
  assert_eq(selected.focused_task_message_task_id, "message-1")
  let page = test_pure_component(
    model=selected,
    update=(_ : Msg, model) => model,
    view=(emit, model) => render_platform_queue(emit, model),
  )
  let html = render_test_dom(page)
  assert_true(message_has_scope(html, "Review", "content"))
  assert_true(message_has_scope(html, "message-1", "technical"))
  assert_true(html.split("Queue details").collect()[0].contains(">Review<"))
  let (_, back) = update(send, ReturnFromInspection, selected)
  assert_eq(back.tasks_section, "history")
  assert_eq(back.history_filter.query, "term")
  assert_eq(back.task_message, "unsent draft")
  let submitted = task_message_result(
    "new", "-", "observation", "/observe", "false", "/memory", "1", "observing",
  )
  let (_, fresh) = update(send, TaskMessageSubmitted(Ok(submitted)), back)
  assert_true(fresh.latest_task_message_review is None)
  assert_false(message_test_html(fresh).contains("Review task"))
}
