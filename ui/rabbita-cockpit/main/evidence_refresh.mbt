///|
// A new snapshot invalidates every outstanding report. A poll never
// supersedes a pending snapshot or restores authority after a failed read.
fn load_operator_snapshot(
  dispatch : (Msg) -> @rabbita.Cmd,
  model : AppModel,
) -> (@rabbita.Cmd, AppModel) {
  let revision = model.evidence_revision + 1
  (
    fetch_snapshot(
      reply => dispatch(EvidenceReply(revision, reply)),
      model.source_url,
    ),
    {
      ..model,
      evidence_revision: revision,
      polling_health: false,
      pending_reports: 0,
      loading: true,
      error: None,
      latest_moonrobo_live_readiness: None,
      latest_platform_readiness: None,
      latest_platform_readiness_plan: None,
      latest_task_execution_proof: if review_count(model) > 0 {
        Some(interrupted_history(model, None))
      } else {
        None
      },
    },
  )
}

///|
fn refresh_operator_reports(
  dispatch : (Msg) -> @rabbita.Cmd,
  model : AppModel,
  periodic~ : Bool = false,
) -> (@rabbita.Cmd, AppModel) {
  guard !model.loading &&
    model.error is None &&
    model.robot_context == "workspace" else {
    return (@rabbita.none, model)
  }
  // Only a deliberate refresh can supersede a pending read. A tick in
  // the same book must let the previous group settle, even on a slow host.
  let revision = if periodic {
    model.evidence_revision
  } else {
    model.evidence_revision + 1
  }
  let receive = reply => dispatch(EvidenceReply(revision, reply))
  let requests = []
  let mut pending = model.pending_reports
  if !periodic || !model.polling_health {
    requests.push(fetch_runtime_health(receive, model.runtime_health_url))
  }
  // Sample and recorded workspaces have no live authority. Load history
  // on open, Refresh and the actions that produce evidence. A live source
  // must recheck all four prerequisites together on each available tick.
  if !periodic ||
    (pending == 0 && model.snapshot.telemetry_source is Some(Live)) {
    let reports = [
      fetch_runtime_supervisor_status(receive, model.runtime_supervisor_url),
      fetch_platform_readiness(receive, model.platform_readiness_url),
      fetch_moonrobo_live_readiness(receive, model.moonrobo_live_readiness_url),
      fetch_task_execution_proof(receive, model.task_executions_url),
    ]
    pending = reports.length()
    requests.append(reports)
  }
  if !periodic {
    requests.append([
      fetch_runtime_log(receive, model.runtime_log_url),
      fetch_runtime_validation(receive, model.runtime_validation_url),
      fetch_platform_loop_proof(receive, model.platform_loop_proof_url),
      fetch_platform_proof_sessions(receive, model.platform_proof_sessions_url),
      fetch_live_closure(receive, model.live_closure_url),
      fetch_live_exercises(receive, model.live_exercises_url),
    ])
  }
  if requests.is_empty() {
    return (@rabbita.none, model)
  }
  (
    @rabbita.batch(requests),
    {
      ..model,
      evidence_revision: revision,
      pending_reports: pending,
      polling_health: true,
      runtime_health_status: if model.latest_runtime_health is None {
        "Polling runtime health"
      } else {
        model.runtime_health_status
      },
    },
  )
}

///|
fn read_workspace_evidence(
  dispatch : (Msg) -> @rabbita.Cmd,
  model : AppModel,
) -> @rabbita.Cmd {
  @rabbita.batch([
    dispatch(RefreshReports),
    fetch_moongate_status(dispatch, model.moongate_url),
    fetch_urdf_editor_document(dispatch, model.urdf_editor_document_url),
    fetch_urdf_editor_history(dispatch, model.urdf_editor_history_url),
  ])
}
