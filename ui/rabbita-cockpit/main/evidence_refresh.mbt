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
      pending_reports: 0,
      loading: true,
      error: None,
      latest_moonrobo_live_readiness: None,
      latest_platform_readiness: None,
      latest_platform_readiness_plan: None,
      latest_task_execution_proof: None,
    },
  )
}

///|
fn refresh_operator_reports(
  dispatch : (Msg) -> @rabbita.Cmd,
  model : AppModel,
) -> (@rabbita.Cmd, AppModel) {
  guard !model.loading && model.error is None else {
    return (@rabbita.none, model)
  }
  let revision = model.evidence_revision + 1
  let receive = reply => dispatch(EvidenceReply(revision, reply))
  let reports = [
    fetch_runtime_supervisor_status(receive, model.runtime_supervisor_url),
    fetch_platform_readiness(receive, model.platform_readiness_url),
    fetch_moonrobo_live_readiness(receive, model.moonrobo_live_readiness_url),
    fetch_task_execution_proof(receive, model.task_executions_url),
  ]
  (
    @rabbita.batch(
      [
        ..reports,
        fetch_platform_loop_proof(receive, model.platform_loop_proof_url),
        fetch_platform_proof_sessions(
          receive,
          model.platform_proof_sessions_url,
        ),
        fetch_live_closure(receive, model.live_closure_url),
        fetch_live_exercises(receive, model.live_exercises_url),
      ],
    ),
    { ..model, evidence_revision: revision, pending_reports: reports.length(), },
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
