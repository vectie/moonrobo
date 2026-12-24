///|
// A receipt is immutable by the time this separate command reads it.
// Compare radians before rounding the angles for display.
fn joint_log(receipt : Json) -> String raise {
  guard receipt is { "source_ns": String(stamp), .. } else {
    fail("missing E1 source timestamp")
  }
  let q = @sdk_e1.measured_pose_rad(receipt)
  let nearest = @pose.nearest_pose_rad(q)
  let lines = [
    "# E1 关节读数日志",
    "",
    "采样时间戳 `\{stamp}` ns。共 \{q.length()} 个关节，保留位 23 未计入。",
    "",
    "按 E1 SDK 的角度表记录。比较使用原始弧度，显示值四舍五入到 0.001°。",
    "",
    "| ID | 关节 | 读数 (°) | 下限 (°) | 上限 (°) | 记录 |",
    "| ---: | --- | ---: | ---: | ---: | --- |",
  ]
  let mut outside = 0
  for id, joint in @body.e1().joints {
    let (lo, hi) = @pose.sdk_travel_deg(id).unwrap()
    let value = (q[id] / @pose.RAD_PER_DEG * 1000).round() / 1000
    let note = if q[id] == nearest[id] {
      "范围内"
    } else {
      outside += 1
      if q[id] < nearest[id] {
        "低于下限"
      } else {
        "高于上限"
      }
    }
    lines.push(
      "| \{id} | `\{joint.name}` | \{value} | \{lo} | \{hi} | \{note} |",
    )
  }
  lines.push("")
  lines.push(
    "范围内 \{q.length() - outside} 个，范围外 \{outside} 个。此日志不参与控制决策。",
  )
  lines.join("\n")
}
