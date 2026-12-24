///|
// This process only reads the completed receipt. The status topic reports
// motor records and error codes, but has no drive-enable acknowledgement.
fn joint_log(receipt : Json) -> String raise {
  guard receipt
    is { "source_ns": String(stamp), "last_motors": Array(motors), .. } else {
    fail("missing E1 motor feedback")
  }
  let errors : Map[Int32, Int32] = Map([])
  for motor in motors {
    if motor is { "motor_id": id, "error": code, .. } {
      errors[@json.from_json(id)] = @json.from_json(code)
    }
  }
  let joints = @body.e1().joints
  let lines = [
    "# E1 电机反馈日志",
    "",
    "采样时间戳 `\{stamp}` ns。仅记录反馈和原始错误码，驱动使能状态未知。",
    "",
    "| ID | 关节 | 收到反馈 | 错误码 |",
    "| ---: | --- | --- | ---: |",
  ]
  let mut count = 0
  for id, joint in joints {
    let status = match errors.get(id) {
      Some(code) => {
        count += 1
        "是 | \{code}"
      }
      None => "否 | —"
    }
    lines.push("| \{id} | `\{joint.name}` | \{status} |")
  }
  lines.push("")
  lines.push("收到 \{count}/\{joints.length()} 个电机的反馈。")
  lines.join("\n")
}
