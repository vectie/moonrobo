///|
// A presentation decision only. The native gateway authorizes each request.
enum OperatorBlock {
  LoadingEvidence
  HostUnavailable
  OutcomeUnknown
  HistoryUnavailable
  MissingBridge
  SampleOnly
  RecordedOnly
  StaleFrame
  ReadOnly
  Unverified
}

///|
fn sample_frame(snapshot : @cockpit.CockpitSnapshot) -> Bool {
  snapshot.telemetry_source is Some(Sample)
}

///|
fn operator_block(model : AppModel) -> OperatorBlock? {
  let s = model.snapshot
  if model.error is Some(_) {
    return Some(HostUnavailable)
  }
  if model.loading {
    return Some(LoadingEvidence)
  }
  if model.last_source == "sample fallback" {
    return Some(HostUnavailable)
  }
  if model.latest_task_execution_proof is Some(proof) {
    if proof.error is Some(_) {
      return Some(HistoryUnavailable)
    }
    // A legacy report can identify a pending attempt even when it
    // cannot establish the full history. It can never authorize work.
    if proof.needs_review(s.robot.robot_id) {
      return Some(OutcomeUnknown)
    }
    if !proof.complete {
      return Some(HistoryUnavailable)
    }
  }
  if !s.sidecar.command_available {
    return Some(MissingBridge)
  }
  match s.telemetry_source {
    Some(Sample) => return Some(SampleOnly)
    Some(Recorded) => return Some(RecordedOnly)
    None => return Some(Unverified)
    Some(Live) => ()
  }
  if s.bridge.telemetry_stale ||
    s.bridge.telemetry_age_ms is None ||
    s.telemetry.captured_at_ms <= 0L ||
    s.telemetry.errors > 0 {
    return Some(StaleFrame)
  }
  if s.read_only {
    return Some(ReadOnly)
  }
  guard model.pending_reports == 0 &&
    model.latest_moonrobo_live_readiness is Some(live) &&
    live.robot_id == s.robot.robot_id &&
    live.bridge_id == s.bridge.bridge_id &&
    live.runtime_bridge_base_url != "" &&
    live.runtime_bridge_base_url ==
    model.runtime_supervisor_status.bridge_base_url &&
    live.physical_execution_allowed == "true" &&
    live.can_submit_gateway_command == "true" &&
    live.ready_for_live_sdk == "true" &&
    s.sidecar.ready_for_execution &&
    model.runtime_supervisor_status.ready &&
    s.bridge.status == "ok" &&
    live.status == "verified" &&
    live.calibration_pending_revalidation == "false" &&
    model.latest_task_execution_proof is Some(proof) &&
    proof.complete &&
    proof.error is None &&
    model.latest_platform_readiness is Some(report) &&
    report.ready &&
    report.task_execution_count == proof.execution_count &&
    report.root == s.robot.root &&
    report.robot_id == s.robot.robot_id else {
    return Some(Unverified)
  }
  None
}

///|
fn OperatorBlock::guidance(self : OperatorBlock) -> String {
  match self {
    LoadingEvidence => "Checking workspace evidence…"
    HostUnavailable => "Workspace unavailable. Refresh to check the connection."
    OutcomeUnknown =>
      "Execution outcome unknown. Reconcile the existing attempt before retrying."
    HistoryUnavailable => "Check the execution history before continuing."
    MissingBridge =>
      "Robot bridge unavailable. Check the installation or use the offline simulator."
    SampleOnly => "Sample data only. No live robot telemetry."
    RecordedOnly =>
      "Recorded telemetry. Connect to a live source to check readiness."
    StaleFrame => "No fresh telemetry. Refresh before continuing."
    ReadOnly =>
      "Read-only workspace. Inspect readiness before requesting control."
    Unverified =>
      "Live readiness is unverified. Check this robot’s runtime and calibration."
  }
}

///|
fn current_restriction(model : AppModel) -> Html {
  match operator_block(model) {
    None => @html.span("")
    Some(reason) =>
      @html.p(
        class="detail-copy current-restriction",
        attrs=@html.Attrs::build().role("status"),
        reason.guidance(),
      )
  }
}

///|
fn open_inspection(model : AppModel, section : String) -> AppModel {
  match section {
    "chat" | "review" =>
      { ..model, active_view: "tasks", tasks_section: section, }
    "simulator" | "model" =>
      { ..model, active_view: "robot", robot_section: section, }
    "history" =>
      {
        ..model,
        active_view: "tasks",
        tasks_section: section,
        history_filter: empty_history_filter(),
      }
    "connection" | "readiness" =>
      { ..model, active_view: "diagnostics", diagnostics_section: section, }
    _ => model
  }
}

///|
fn recorded_time(ms : String) -> String {
  let time = @host.number(@host.v(ms))
  if time > 0 && time < 8640000000000000.0 {
    @host.string(
      @host.call(@host.create("Date", [@host.v(time)]), "toLocaleString", []),
    )
  } else {
    "Unavailable"
  }
}
