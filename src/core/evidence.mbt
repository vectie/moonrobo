///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct DryRunEvidence {
  dry_run_receipt_id : ReceiptId
  source_receipt_id : ReceiptId
  bridge_id : BridgeId
  intent : CommandIntent
  verdict : SafetyVerdict
  summary : String
  created_at_ms : Int64
  artifact_paths : Array[String]
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct ApprovalRecord {
  approval_id : String
  dry_run_receipt_id : ReceiptId
  intent : CommandIntent
  approved_by : Requester
  note : String
  created_at_ms : Int64
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct BridgeDispatchEvidence {
  dispatch_id : String
  request_id : String
  bridge_id : BridgeId
  robot_id : RobotId
  operation : String
  http_method : String
  path : String
  intent_id : IntentId
  receipt_id : ReceiptId
  status : String
  message : String
  created_at_ms : Int64
  runtime_log_path : String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct TaskExecutionSnapshot {
  snapshot_id : String
  task_id : String
  message_path : String
  receipt_path : String
  dispatch_path : String
  memory_path : String
  runtime_health_path : String
  runtime_health_persisted : Bool
  receipt_id : ReceiptId
  receipt_status : RunStatus
  command_capability : CapabilityId
  bridge_request_id : String
  bridge_status : String
  runtime_status : String
  runtime_log_path : String
  telemetry_frame_id : String
  telemetry_captured_at_ms : Int64
  physical_feedback_path : String
  physical_feedback_status : String
  physical_feedback_verified : Bool
  command_outcome_status : String
  command_outcome_verified : Bool
  captured_at_ms : Int64
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct TaskExecutionProof {
  status : String
  verified : Bool
  message : String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct CommandOutcomeEvidence {
  status : String
  verified : Bool
  message : String
}

///|
pub fn dry_run_evidence(
  dry_run_receipt_id : ReceiptId,
  source_receipt : RunReceipt,
  summary : String,
  created_at_ms : Int64,
  artifact_paths~ : Array[String] = [],
) -> DryRunEvidence {
  {
    dry_run_receipt_id,
    source_receipt_id: source_receipt.receipt_id,
    bridge_id: source_receipt.bridge_id,
    intent: source_receipt.intent,
    verdict: source_receipt.verdict,
    summary,
    created_at_ms,
    artifact_paths,
  }
}

///|
fn telemetry_has_body_state(frame : TelemetryFrame) -> Bool {
  !frame.joints.is_empty() || frame.imu is Some(_)
}

///|
fn input_matches(
  input : Map[String, String],
  key : String,
  expected : String,
) -> Bool {
  input.get(key) == Some(expected)
}

///|
fn optional_parameter_matches(
  intent : CommandIntent,
  frame : TelemetryFrame,
  parameter_key : String,
  input_key : String,
) -> Bool {
  match intent.parameters.get(parameter_key) {
    Some(expected) => input_matches(frame.operator_input, input_key, expected)
    None => true
  }
}

///|
fn command_echo_matches(
  snapshot : TaskExecutionSnapshot,
  frame : TelemetryFrame,
  intent : CommandIntent?,
) -> Bool {
  if !input_matches(
      frame.operator_input,
      "command_capability",
      snapshot.command_capability,
    ) {
    false
  } else {
    match intent {
      None => false
      Some(intent) =>
        input_matches(
          frame.operator_input,
          "command_intent_id",
          intent.intent_id,
        ) &&
        input_matches(
          frame.operator_input,
          "command_bridge_request_id",
          snapshot.bridge_request_id,
        ) &&
        input_matches(
          frame.operator_input,
          "command_receipt_id",
          snapshot.receipt_id,
        ) &&
        optional_parameter_matches(intent, frame, "x", "command_x") &&
        optional_parameter_matches(intent, frame, "yaw", "command_yaw") &&
        optional_parameter_matches(
          intent, frame, "duration_ms", "command_duration_ms",
        )
    }
  }
}

///|
pub fn command_outcome_evidence(
  snapshot : TaskExecutionSnapshot,
  frame : TelemetryFrame?,
  intent~ : CommandIntent? = None,
) -> CommandOutcomeEvidence {
  match frame {
    None =>
      {
        status: snapshot.command_outcome_status,
        verified: false,
        message: "command outcome has no readable physical feedback artifact",
      }
    Some(frame) =>
      if frame.robot_id == "" || frame.bridge_id == "" {
        {
          status: "feedback-invalid",
          verified: false,
          message: "physical feedback frame has no robot or bridge identity",
        }
      } else if frame.errors.length() > 0 {
        {
          status: "feedback-error",
          verified: false,
          message: "physical feedback frame contains runtime errors",
        }
      } else if frame.captured_at_ms < snapshot.captured_at_ms {
        {
          status: "feedback-stale",
          verified: false,
          message: "physical feedback frame was captured before dispatch completion",
        }
      } else if !telemetry_has_body_state(frame) {
        {
          status: "feedback-observed",
          verified: false,
          message: "physical feedback frame is fresh but has no joint or IMU state",
        }
      } else {
        match snapshot.command_capability {
          "control.high.walk" | "control.high.run" =>
            if command_echo_matches(snapshot, frame, intent) {
              {
                status: "motion-feedback-checked",
                verified: true,
                message: "motion command has fresh body telemetry and matching command echo",
              }
            } else {
              {
                status: "motion-feedback-observed",
                verified: false,
                message: "motion command has fresh body telemetry but no matching command echo",
              }
            }
          "control.emergency.stop" =>
            if command_echo_matches(snapshot, frame, intent) {
              {
                status: "stop-feedback-checked",
                verified: true,
                message: "stop command has fresh body telemetry and matching command echo",
              }
            } else {
              {
                status: "stop-feedback-observed",
                verified: false,
                message: "stop command has fresh body telemetry but no matching command echo",
              }
            }
          _ =>
            {
              status: snapshot.command_outcome_status,
              verified: snapshot.command_outcome_verified,
              message: "command outcome uses snapshot-level feedback classification",
            }
        }
      }
  }
}

///|
fn command_outcome_status(
  receipt : RunReceipt,
  dispatch : BridgeDispatchEvidence,
  physical_feedback_verified : Bool,
) -> String {
  if receipt.status == Failed ||
    dispatch.status == "Rejected" ||
    dispatch.status == "Error" {
    "failed"
  } else if receipt.status != Executed || dispatch.status != "Accepted" {
    "incomplete"
  } else if !physical_feedback_verified {
    "unconfirmed"
  } else {
    match receipt.intent.capability {
      "control.high.walk" | "control.high.run" => "motion-feedback-observed"
      "control.emergency.stop" => "stop-feedback-observed"
      "observe.telemetry" | "observe.joints" | "observe.imu" =>
        "observation-feedback-observed"
      _ => "feedback-observed"
    }
  }
}

///|
pub fn task_execution_snapshot(
  snapshot_id : String,
  task_id : String,
  message_path : String,
  receipt_path : String,
  dispatch_path : String,
  memory_path : String,
  receipt : RunReceipt,
  dispatch : BridgeDispatchEvidence,
  captured_at_ms : Int64,
  runtime_health_path~ : String = "",
  runtime_status~ : String = "",
  runtime_health_persisted~ : Bool = false,
  runtime_log_path~ : String = "",
  telemetry_frame_id~ : String = "",
  telemetry_captured_at_ms~ : Int64 = 0L,
  physical_feedback_path~ : String = "",
  checked_command_outcome_status~ : String = "",
  checked_command_outcome_verified~ : Bool = false,
) -> TaskExecutionSnapshot {
  let physical_feedback_status = if telemetry_frame_id == "" {
    "missing"
  } else if telemetry_captured_at_ms < captured_at_ms {
    "stale"
  } else {
    "matched"
  }
  let physical_feedback_verified = physical_feedback_status == "matched"
  let base_command_outcome_status = command_outcome_status(
    receipt, dispatch, physical_feedback_verified,
  )
  let command_outcome_status = if checked_command_outcome_status == "" {
    base_command_outcome_status
  } else {
    checked_command_outcome_status
  }
  let command_outcome_verified = if checked_command_outcome_status == "" {
    command_outcome_status != "failed" &&
    command_outcome_status != "incomplete" &&
    command_outcome_status != "unconfirmed" &&
    !command_outcome_status.has_suffix("-observed")
  } else {
    checked_command_outcome_verified
  }
  {
    snapshot_id,
    task_id,
    message_path,
    receipt_path,
    dispatch_path,
    memory_path,
    runtime_health_path,
    runtime_health_persisted,
    receipt_id: receipt.receipt_id,
    receipt_status: receipt.status,
    command_capability: receipt.intent.capability,
    bridge_request_id: dispatch.request_id,
    bridge_status: dispatch.status,
    runtime_status,
    runtime_log_path,
    telemetry_frame_id,
    telemetry_captured_at_ms,
    physical_feedback_path,
    physical_feedback_status,
    physical_feedback_verified,
    command_outcome_status,
    command_outcome_verified,
    captured_at_ms,
  }
}

///|
pub fn task_execution_proof(
  snapshot : TaskExecutionSnapshot,
) -> TaskExecutionProof {
  if snapshot.receipt_status == Executed &&
    snapshot.bridge_status == "Accepted" &&
    snapshot.runtime_health_persisted &&
    snapshot.runtime_status == "healthy" &&
    snapshot.physical_feedback_verified &&
    snapshot.command_outcome_verified {
    {
      status: "verified",
      verified: true,
      message: "execution has receipt, bridge dispatch, healthy runtime, matching physical telemetry feedback, and command outcome evidence",
    }
  } else if snapshot.receipt_status == Executed &&
    snapshot.bridge_status == "Accepted" &&
    snapshot.runtime_health_persisted &&
    snapshot.runtime_status == "healthy" {
    {
      status: "runtime-healthy",
      verified: false,
      message: "execution has receipt, bridge dispatch, and healthy runtime, but physical feedback or command outcome evidence is missing",
    }
  } else if snapshot.receipt_status == Executed &&
    snapshot.bridge_status == "Accepted" {
    {
      status: "bridge-accepted",
      verified: false,
      message: "execution has receipt and bridge dispatch, but post-dispatch runtime health is not proven healthy",
    }
  } else if snapshot.receipt_status == Failed ||
    snapshot.bridge_status == "Rejected" ||
    snapshot.bridge_status == "Error" {
    {
      status: "failed",
      verified: false,
      message: "execution evidence records a failed receipt or rejected bridge dispatch",
    }
  } else {
    {
      status: "incomplete",
      verified: false,
      message: "execution evidence is missing a completed receipt or accepted bridge dispatch",
    }
  }
}

///|
pub fn approval_record(
  approval_id : String,
  dry_run_receipt_id : ReceiptId,
  intent : CommandIntent,
  approved_by : Requester,
  note : String,
  created_at_ms : Int64,
) -> ApprovalRecord {
  { approval_id, dry_run_receipt_id, intent, approved_by, note, created_at_ms, }
}

///|
pub fn bridge_dispatch_evidence(
  dispatch_id : String,
  request_id : String,
  bridge_id : BridgeId,
  robot_id : RobotId,
  operation : String,
  http_method : String,
  path : String,
  intent_id : IntentId,
  receipt_id : ReceiptId,
  status : String,
  message : String,
  created_at_ms : Int64,
  runtime_log_path~ : String = "",
) -> BridgeDispatchEvidence {
  {
    dispatch_id,
    request_id,
    bridge_id,
    robot_id,
    operation,
    http_method,
    path,
    intent_id,
    receipt_id,
    status,
    message,
    created_at_ms,
    runtime_log_path,
  }
}
