///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct SdkE1HighControlCommand {
  intent_id : String
  capability : String
  action : String
  action_code : Int32
  vertical : Double
  horizontal : Double
  duration_ms : Int32
  data : Int32
}

///|
fn parse_double_parameter(
  parameters : Map[String, String],
  key : String,
  fallback : String,
) -> Result[Double, SdkE1AdapterIssue] {
  let text = parameters.get(key).unwrap_or(fallback)
  let value = @string.parse_double(text) catch {
    _ =>
      return Err(
        issue(
          "invalid-high-control-parameter",
          "SDK E1 high-control parameter `\{key}` must be a number",
        ),
      )
  }
  Ok(value)
}

///|
fn parse_int_parameter(
  parameters : Map[String, String],
  key : String,
  fallback : String,
) -> Result[Int32, SdkE1AdapterIssue] {
  let text = parameters.get(key).unwrap_or(fallback)
  let value = @string.parse_int(text) catch {
    _ =>
      return Err(
        issue(
          "invalid-high-control-parameter",
          "SDK E1 high-control parameter `\{key}` must be an integer",
        ),
      )
  }
  Ok(value)
}

///|
fn command(
  intent : @core.CommandIntent,
  action : String,
  action_code : Int32,
  vertical : Double,
  horizontal : Double,
  duration_ms : Int32,
  data~ : Int32 = 0,
) -> SdkE1HighControlCommand {
  {
    intent_id: intent.intent_id,
    capability: intent.capability,
    action,
    action_code,
    vertical,
    horizontal,
    duration_ms,
    data,
  }
}

///|
pub fn high_control_command(
  intent : @core.CommandIntent,
) -> Result[SdkE1HighControlCommand, SdkE1AdapterIssue] {
  match intent.capability {
    "control.high.walk" => {
      let vertical = match
        parse_double_parameter(intent.parameters, "x", "0.0") {
        Ok(value) => value
        Err(issue) => return Err(issue)
      }
      let horizontal = match
        parse_double_parameter(intent.parameters, "yaw", "0.0") {
        Ok(value) => value
        Err(issue) => return Err(issue)
      }
      let duration_ms = match
        parse_int_parameter(intent.parameters, "duration_ms", "1000") {
        Ok(value) => value
        Err(issue) => return Err(issue)
      }
      Ok(command(intent, "WALK", 0, vertical, horizontal, duration_ms))
    }
    "control.high.run" => {
      let vertical = match
        parse_double_parameter(intent.parameters, "x", "0.0") {
        Ok(value) => value
        Err(issue) => return Err(issue)
      }
      let horizontal = match
        parse_double_parameter(intent.parameters, "yaw", "0.0") {
        Ok(value) => value
        Err(issue) => return Err(issue)
      }
      let duration_ms = match
        parse_int_parameter(intent.parameters, "duration_ms", "800") {
        Ok(value) => value
        Err(issue) => return Err(issue)
      }
      Ok(command(intent, "RUN", 4, vertical, horizontal, duration_ms))
    }
    _ =>
      Err(
        issue(
          "unsupported-high-control", "SDK E1 high-control bridge only supports allowlisted walk/run intents",
        ),
      )
  }
}

///|
pub fn emergency_stop_command(request_id : String) -> SdkE1HighControlCommand {
  {
    intent_id: "intent-\{request_id}-emergency-stop",
    capability: "control.emergency.stop",
    action: "DEFAULT",
    action_code: 12,
    vertical: 0.0,
    horizontal: 0.0,
    duration_ms: 0,
    data: 0,
  }
}

///|
pub fn high_control_command_summary(
  command : SdkE1HighControlCommand,
) -> String {
  "sdk-e1 high-control \{command.action} vertical=\{command.vertical} horizontal=\{command.horizontal} duration_ms=\{command.duration_ms}"
}

///|
pub fn high_control_command_artifact(
  command : SdkE1HighControlCommand,
) -> String {
  "sdk-e1://high-control/\{command.action}?vertical=\{command.vertical}&horizontal=\{command.horizontal}&duration_ms=\{command.duration_ms}&data=\{command.data}"
}

///|
pub fn high_control_command_json(
  command : SdkE1HighControlCommand,
  indent~ : Int32 = 2,
) -> String {
  Json(command).stringify(indent~)
}

///|
fn echo_parameter(
  operator_input : Map[String, String],
  intent : @core.CommandIntent,
  parameter_key : String,
  input_key : String,
) -> Unit {
  match intent.parameters.get(parameter_key) {
    Some(value) => operator_input[input_key] = value
    None => ()
  }
}

///|
pub fn command_feedback_frame(
  profile : @core.RobotProfile,
  snapshot : SdkE1Snapshot,
  intent : @core.CommandIntent,
  frame_id~ : String = "",
  bridge_request_id~ : String = "",
  receipt_id~ : String = "",
) -> Result[@core.TelemetryFrame, SdkE1AdapterIssue] {
  let frame = match telemetry_frame(profile, snapshot) {
    Ok(frame) => frame
    Err(issue) => return Err(issue)
  }
  let operator_input : Map[String, String] = Map([])
  for key, value in frame.operator_input {
    operator_input[key] = value
  }
  operator_input["command_capability"] = intent.capability
  operator_input["command_intent_id"] = intent.intent_id
  if bridge_request_id != "" {
    operator_input["command_bridge_request_id"] = bridge_request_id
  }
  if receipt_id != "" {
    operator_input["command_receipt_id"] = receipt_id
  }
  echo_parameter(operator_input, intent, "x", "command_x")
  echo_parameter(operator_input, intent, "yaw", "command_yaw")
  echo_parameter(operator_input, intent, "duration_ms", "command_duration_ms")
  Ok({
    ..frame,
    frame_id: if frame_id == "" {
      frame.frame_id
    } else {
      frame_id
    },
    operator_input,
  })
}
