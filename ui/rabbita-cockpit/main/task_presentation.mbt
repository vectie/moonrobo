///|
// Keep native details attached to the source record when tasks are reordered.
// Unknown task IDs and duplicate keys must not hide unrelated records.
fn[T] task_message_groups(
  class_ : String,
  items : Array[T],
  task_of : (T) -> String,
  key_of : (T) -> String,
  render : (T) -> Html,
  latest_task~ : String = "",
) -> Html {
  let by_task : Map[String, Array[T]] = Map([])
  // A book can be in filename order. Show the most recent response in
  // the first viewport using the task identified by the conversation.
  if latest_task != "" {
    by_task["task-\{latest_task}"] = []
  }
  for i, item in items {
    let task = task_of(item)
    let key = if task == "" { "unknown-\{i}" } else { "task-\{task}" }
    if by_task.get(key) is Some(records) {
      records.push(item)
    } else {
      by_task[key] = [item]
    }
  }
  let groups : Map[String, Html] = Map([])
  for key, records in by_task {
    if records.is_empty() {
      continue
    }
    let task = task_of(records[0])
    let rows : Map[String, Html] = Map([])
    for i, record in records {
      let mut id = key_of(record)
      while rows.contains(id) {
        id = "\{id}-\{i}"
      }
      rows[id] = render(record)
    }
    groups[key] = section(class="task-message-group", [
      h2(
        class="task-message-heading",
        if task == "" {
          [span("Unknown task")]
        } else {
          [
            span("Task"),
            span(
              class="task-message-id",
              attrs=@html.Attrs::build().data_set("i18n-scope", "technical"),
              task,
            ),
          ]
        },
      ),
      div(rows),
    ])
  }
  div(class=class_, groups)
}

///|
fn saved_message_stage(stage : String) -> String {
  match stage {
    "accepted" => "Accepted"
    "needs-review" => "Review required"
    "needs-evaluation" => "Evaluation required"
    "needs-dry-run" => "Dry run needed"
    "needs-approval" => "Approval required"
    "runtime-unhealthy" => "Telemetry unavailable"
    "runtime-required" => "Connection required"
    "ready-to-dispatch" => "Ready for dispatch"
    "dispatched" => "Dispatch recorded"
    "completed" => "Execution recorded"
    "failed" => "Execution failed"
    "" => "Unknown stage"
    _ => stage
  }
}

///|
fn plan_permission(allowed : String) -> String {
  match allowed {
    "true" => "Plan allowed physical execution"
    "false" => "Plan blocked physical execution"
    _ => "Physical permission unknown"
  }
}

///|
fn render_task_conversation_turn(turn : TaskConversationTurn) -> Html {
  let time = recorded_time(turn.created_at_ms)
  div(class="task-exchange", [
    div(class="task-turn user", [
      span(class="task-turn-label", "You"),
      p(
        class="task-turn-copy",
        attrs=@html.Attrs::build().data_set("i18n-scope", "content"),
        turn.user_text,
      ),
    ]),
    div(class="task-turn robo", [
      span(class="task-turn-label", "Robo"),
      div(class="saved-assessment", [
        span("Saved reply"),
        span(if time == "Unavailable" { "Time unknown" } else { time }),
        span(plan_permission(turn.physical_execution_allowed)),
      ]),
      p(class="task-turn-copy", turn.robo_text),
      disclosure("Turn details", [
        div(class="task-record-fields", [
          key_value("Turn", turn.turn_id, technical=true),
          key_value("Created", turn.created_at_ms, technical=true),
          key_value("Class", turn.classification),
          key_value("Stage", turn.stage, technical=true),
          key_value("Saved review requirement", turn.requires_review),
          key_value("Saved next route", turn.next_route, technical=true),
        ]),
      ]),
    ]),
  ])
}

///|
fn task_read_status(text : String, failed~ : Bool = false) -> Html {
  p(
    class=if failed { "task-read-status error" } else { "task-read-status" },
    attrs=@html.Attrs::build().role(if failed { "alert" } else { "status" }),
    text,
  )
}

///|
fn task_request_failed(model : AppModel) -> Bool {
  model.task_message_status.has_prefix("Task message rejected:") ||
  model.task_message_status.has_prefix("Robo loop rejected:")
}

///|
fn render_task_message_conversation(model : AppModel) -> Array[Html] {
  let rows : Array[Html] = []
  if model.loading_task_conversation {
    rows.push(task_read_status("Loading saved replies…"))
  } else if model.task_conversation_status.has_prefix(
      "Robo conversation rejected:",
    ) {
    rows.push(
      task_read_status(
        "Could not load saved replies. Refresh to retry.",
        failed=true,
      ),
    )
  }
  let has_notice = !rows.is_empty()
  if model.latest_task_conversation is Some(conversation) &&
    !conversation.turns.is_empty() {
    // Keep the keyed list in place across refreshes, including failures.
    if !has_notice {
      rows.push(span(""))
    }
    rows.push(
      task_message_groups(
        "task-conversation",
        conversation.turns,
        turn => turn.task_id,
        turn => turn.turn_id,
        render_task_conversation_turn,
        latest_task=conversation.latest_task_id,
      ),
    )
    return rows
  }
  // The editable draft may already belong to another request. Never show it
  // as the prompt that produced the last recorded response.
  let previous = match
    (model.latest_task_message_status, model.latest_task_message) {
    (Some(status), _) =>
      Some((status.task_id, status.message, status.next_route))
    (None, Some(result)) =>
      Some((result.task_id, result.message, result.next_route))
    _ => None
  }
  if previous is Some((task, message, next)) {
    rows.push(
      div(class="task-last-response", [
        span("Last task status"),
        p(class="task-turn-copy", message),
        disclosure("Turn details", [
          key_value("Task", task, technical=true),
          key_value("Saved next route", next, technical=true),
        ]),
      ]),
    )
  } else if model.task_message_status != "No task message submitted" {
    if !task_request_failed(model) {
      rows.push(task_read_status(model.task_message_status))
    }
  } else if !has_notice {
    rows.push(
      div(class="conversation-empty", [
        robo_glyph("chat"),
        h2("What shall we work on?"),
        p("Ask Robo to inspect the robot or plan your next task."),
      ]),
    )
    if model.latest_task_conversation is None {
      rows.push(task_read_status("Refresh to load saved replies."))
    }
  }
  rows
}

///|
fn render_task_message_result(result : TaskMessageResult?) -> Array[Html] {
  match result {
    Some(value) => {
      let handoff_rows = match value.inline_handoff {
        Some(handoff) =>
          [
            div(class="evidence-strip work-metrics", [
              key_value("Handoff", handoff.status),
              key_value("Owner", handoff.next_owner),
              key_value("Kind", handoff.next_kind),
              key_value(
                "Loop",
                "\{handoff.loop_status} \{handoff.loop_percent}%",
              ),
            ]),
            key_value("Handoff Route", compact_route(handoff.next_route)),
          ]
        None => []
      }
      let proof_rows = match value.inline_loop_proof {
        Some(proof) =>
          [
            div(class="evidence-strip work-metrics", [
              key_value("Loop Proof", proof.status),
              key_value(
                "Checks",
                "\{proof.completed_count}/\{proof.total_count}",
              ),
              key_value("Progress", "\{proof.percent}%"),
              key_value("Proof Next", compact_route(proof.next_route)),
            ]),
          ]
        None => []
      }
      let live_rows = match value.inline_live_readiness {
        Some(live) =>
          [
            div(class="evidence-strip work-metrics", [
              key_value("Live", live.status),
              key_value("Routine", live.can_submit_gateway_command),
              key_value("Proof Session", live.can_run_proof_session),
              key_value("Feedback Closed", live.proof_session_feedback_closed),
            ]),
          ]
        None => []
      }
      [
        div(class="evidence-strip observation-result", [
          key_value("Task", value.task_id, technical=true),
          key_value("Class", value.classification),
          key_value("Session", value.session_id, technical=true),
          key_value("Next", value.next_route, technical=true),
          key_value("Review", value.requires_review),
          key_value("Cards", value.card_count),
          key_value("Resident", value.resident_availability),
        ]),
        key_value("Memory", value.memory_path, technical=true),
        ..handoff_rows,
        ..proof_rows,
        ..live_rows,
      ]
    }
    None => []
  }
}

///|
fn render_task_message_row(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
  item : TaskMessageLedgerItem,
) -> Html {
  let row_class = if item.task_id != "" &&
    item.task_id == model.focused_task_message_task_id {
    "task-message-row focused"
  } else {
    "task-message-row"
  }
  div(class=row_class, [
    div(class="task-message-summary", [
      p(
        class="task-message-goal",
        attrs=@html.Attrs::build().data_set("i18n-scope", "content"),
        item.goal,
      ),
      div(
        class="saved-assessment",
        [
          span("Saved stage"),
          span(saved_message_stage(item.stage)),
          ..if item.approved == "true" {
            [span("Approval recorded")]
          } else {
            []
          },
          span(plan_permission(item.physical_execution_allowed)),
        ],
      ),
    ]),
    div(class="task-message-row-actions", [
      button(
        class="command-button secondary",
        type_="button",
        disabled=model.loading_task_message_review,
        attrs=@html.Attrs::build().data_set(
          "work-link",
          "message-\{item.message_path}",
        ),
        on_click=dispatch(
          OpenTaskMessageReviewRoute(task_message_detail_route(item.task_id)),
        ),
        if model.loading_task_message_review {
          "Opening..."
        } else {
          "Open Message"
        },
      ),
      button(
        class="command-button secondary",
        type_="button",
        disabled=model.loading_task_message_review ||
          !task_message_stage_is_continuable(item.stage) ||
          (item.stage == "ready-to-dispatch" && operator_flow_blocked(model)),
        on_click=dispatch(ContinueTaskMessage(item.task_id, item.stage)),
        task_message_continue_button_label(model, item.task_id, item.stage),
      ),
    ]),
    disclosure("Message details", [
      div(class="task-record-fields", [
        key_value("Stage", item.stage, technical=true),
        key_value("Class", item.classification),
        key_value("Eval", item.evaluated),
        key_value("Dry", item.dry_run_collected),
        key_value("Approval", item.approved),
        key_value("Executed", item.executed),
        key_value("Saved review requirement", item.requires_review),
        key_value("Saved route", item.route, technical=true),
        key_value("Saved next route", item.next_route, technical=true),
        key_value("Path", item.message_path, technical=true),
      ]),
    ]),
  ])
}

///|
fn render_task_message_ledger(
  dispatch : @rabbita.Emit[Msg],
  model : AppModel,
) -> Array[Html] {
  let notices : Array[Html] = [
    div(class="task-message-ledger-header", [
      h2([
        span("Saved messages"),
        match model.latest_task_message_ledger {
          Some(value) => span(class="task-message-count", value.message_count)
          None => span("")
        },
      ]),
      button(
        class="command-button secondary",
        type_="button",
        disabled=model.loading_task_messages || model.loading_task_conversation,
        on_click=dispatch(RefreshTaskMessages),
        if model.loading_task_messages {
          "Refreshing..."
        } else {
          "Refresh messages"
        },
      ),
    ]),
  ]
  let failed = model.task_message_ledger_status.has_prefix(
    "Task-message ledger rejected:",
  )
  if model.loading_task_messages {
    notices.push(task_read_status("Loading saved messages…"))
  } else if failed {
    notices.push(
      task_read_status(
        "Could not load saved messages. Refresh to retry.",
        failed=true,
      ),
    )
    notices.push(
      disclosure("Error details", [
        p(class="detail-copy", model.task_message_ledger_status),
      ]),
    )
  }
  let rows = [div(class="task-message-notices", notices)]
  match model.latest_task_message_ledger {
    Some(value) if !value.messages.is_empty() => {
      rows.push(
        p(
          class="task-read-status",
          "Saved approvals do not authorize a new command.",
        ),
      )
      rows.push(
        task_message_groups(
          "task-message-ledger",
          value.messages,
          item => item.task_id,
          item => item.message_path,
          item => render_task_message_row(dispatch, model, item),
        ),
      )
    }
    _ if failed || model.loading_task_messages => ()
    Some(_) => rows.push(task_read_status("No saved messages."))
    None => rows.push(task_read_status("Refresh to load saved messages."))
  }
  [div(class="task-message-history", rows)]
}

///|
fn render_task_message(dispatch : @rabbita.Emit[Msg], model : AppModel) -> Html {
  panel(
    "message-panel",
    "MoonRobo",
    "Ask Robo",
    badge(
      if model.submitting_task_message {
        "running"
      } else {
        "Chat"
      },
      "neutral",
    ),
    [
      div(class="task-transcript", render_task_message_conversation(model)),
      if task_request_failed(model) {
        p(
          class="task-feedback-error",
          attrs=@html.Attrs::build().role("alert"),
          "Request could not be completed. Check the task details or try: inspect robot status.",
        )
      } else {
        span("")
      },
      if model.latest_task_message_review is Some(_) ||
        model.latest_task_message_status is Some(_) {
        button(
          class="command-button",
          type_="button",
          attrs=@html.Attrs::build().data_set("work-link", "review-task"),
          on_click=dispatch(OpenInspection("review")),
          [robo_glyph("shield"), span("Review task")],
        )
      } else {
        span("")
      },
      current_restriction(model),
      div(class="command-editor message-editor", [
        text_field("Message", model.task_message, value => {
          dispatch(UpdateTaskMessage(value))
        }),
      ]),
      div(class="command-actions observation-actions", [
        button(
          class="command-button secondary",
          type_="button",
          disabled=model.loading_task_messages ||
            model.loading_task_conversation,
          on_click=dispatch(RefreshTaskMessages),
          if model.loading_task_messages || model.loading_task_conversation {
            "Refreshing..."
          } else {
            "Refresh"
          },
        ),
        button(
          class="command-button primary",
          type_="button",
          disabled=model.submitting_task_message ||
            model.running_moonclaw_routine ||
            model.loading ||
            model.task_message.trim().to_owned() == "",
          on_click=dispatch(SubmitTaskMessage),
          if model.submitting_task_message || model.running_moonclaw_routine {
            "Asking..."
          } else {
            "Ask Robo"
          },
        ),
        button(
          class="command-button secondary",
          type_="button",
          disabled=model.submitting_task_message ||
            model.running_moonclaw_routine ||
            model.loading ||
            model.task_message.trim().to_owned() == "",
          on_click=dispatch(RunTaskLoop),
          if model.submitting_task_message || model.running_moonclaw_routine {
            "Looping..."
          } else {
            "Continue task"
          },
        ),
      ]),
      disclosure(
        "Task details",
        [
          p(class="detail-copy intent-status", model.task_message_status),
          p(class="detail-copy", model.task_conversation_status),
          ..match model.latest_task_conversation {
            Some(conversation) =>
              [
                key_value("Turns", conversation.turn_count),
                key_value("Latest", conversation.latest_task_id, technical=true),
              ]
            None => []
          },
          ..render_robo_loop(model),
          ..render_robo_turn(model),
          ..render_robo_session(model),
          ..render_task_message_result(model.latest_task_message),
        ],
      ),
    ],
  )
}
