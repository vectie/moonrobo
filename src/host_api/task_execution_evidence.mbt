///|
/// A dispatch ID is recorded in the artifact name. Older records did not
/// necessarily use the current dispatch-<request> naming convention.
fn dispatch_id_for_snapshot(snapshot : @core.TaskExecutionSnapshot) -> String {
  @pathx.stem(snapshot.dispatch_path[:]).to_owned()
}

///|
fn unconfirmed(
  status : String,
  message : String,
) -> @core.CommandOutcomeEvidence {
  { status, verified: false, message, }
}

///|
/// Reuse the same identity checks when binding feedback and when reopening it.
fn execution_binding_issue(
  snapshot : @core.TaskExecutionSnapshot,
  receipt : @core.RunReceipt,
  dispatch : @core.BridgeDispatchEvidence,
  profile : @core.RobotProfile?,
) -> @core.CommandOutcomeEvidence? {
  if snapshot.captured_at_ms <= 0L {
    Some(unconfirmed("time-unknown", "The execution time is unknown."))
  } else if snapshot.receipt_id == "" ||
    receipt.receipt_id != snapshot.receipt_id ||
    receipt.status != snapshot.receipt_status ||
    receipt.intent.capability != snapshot.command_capability ||
    receipt.intent.robot_id != receipt.robot_id {
    Some(
      unconfirmed(
        "receipt-mismatch", "The receipt does not match this execution.",
      ),
    )
  } else if snapshot.bridge_request_id == "" ||
    dispatch.dispatch_id != dispatch_id_for_snapshot(snapshot) ||
    dispatch.request_id != snapshot.bridge_request_id ||
    dispatch.status != snapshot.bridge_status ||
    dispatch.receipt_id != receipt.receipt_id ||
    dispatch.intent_id != receipt.intent.intent_id ||
    dispatch.robot_id != receipt.robot_id ||
    dispatch.bridge_id != receipt.bridge_id {
    Some(
      unconfirmed(
        "dispatch-mismatch", "The bridge request does not match this execution and receipt.",
      ),
    )
  } else if profile is Some(book) &&
    book.id == receipt.robot_id &&
    book.bridge.id == receipt.bridge_id {
    None
  } else {
    Some(
      unconfirmed(
        "identity-unconfirmed", "The robot and bridge could not be matched to this RoboBook.",
      ),
    )
  }
}

///|
fn checked_execution_outcome(
  snapshot : @core.TaskExecutionSnapshot,
  receipt : @core.RunReceipt?,
  dispatch : @core.BridgeDispatchEvidence?,
  profile : @core.RobotProfile?,
) -> @core.CommandOutcomeEvidence {
  guard receipt is Some(receipt) else {
    return unconfirmed(
      "receipt-missing", "The execution receipt is missing or unreadable.",
    )
  }
  guard dispatch is Some(dispatch) else {
    return unconfirmed(
      "dispatch-missing", "The bridge dispatch record is missing or unreadable.",
    )
  }
  if execution_binding_issue(snapshot, receipt, dispatch, profile)
    is Some(issue) {
    return issue
  }
  guard snapshot.physical_feedback_path != "" &&
    @runtime.read_telemetry_frame_file(snapshot.physical_feedback_path)
    is Ok(frame) else {
    return unconfirmed(
      "feedback-missing", "The physical feedback frame is missing or unreadable.",
    )
  }
  guard frame.robot_id == receipt.robot_id &&
    frame.bridge_id == receipt.bridge_id &&
    frame.frame_id != "" &&
    frame.frame_id == snapshot.telemetry_frame_id &&
    frame.captured_at_ms == snapshot.telemetry_captured_at_ms else {
    return unconfirmed(
      "feedback-mismatch", "The feedback identity or capture time does not match this attempt.",
    )
  }
  @core.command_outcome_evidence(
    snapshot,
    Some(frame),
    intent=Some(receipt.intent),
  )
}
