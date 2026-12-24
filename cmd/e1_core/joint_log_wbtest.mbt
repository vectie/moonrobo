///|
test "motor log needs no angles and distinguishes missing feedback from an error code" {
  let log = joint_log({
    "source_ns": "1798122522348534636",
    "last_motors": [
      { "motor_id": 12, "error": 7 },
      { "motor_id": 1, "error": 0 },
      { "motor_id": 23, "error": 0 },
    ],
  })
  assert_true(log.contains("left_shoulder_roll` | 是 | 0 |"))
  assert_true(log.contains("right_shoulder_roll` | 是 | 7 |"))
  assert_true(log.contains("left_elbow_pitch` | 否 | — |"))
  assert_true(log.contains("2/23"))
  assert_false(log.contains("°"))
}
