///|
fn log_fixture(q : Array[Double]) -> Json {
  let rows : Array[Json] = [{ "motor_id": 23, "pos": 12.5 }]
  for id, value in q {
    rows.push({ "motor_id": Json(id), "pos": Json(value) })
  }
  { "source_ns": "1798122522348534636", "last_motors": Json(rows) }
}

///|
test "log preserves sample identity and reports all 23 SDK slots including a positive elbow" {
  let q = Array::make(23, 0.0)
  q[1] = -0.09403419494628906
  q[3] = 0.00019073486328125
  q[12] = 0.02574920654296875
  let receipt = log_fixture(q)
  let saved = receipt.stringify()
  let log = joint_log(receipt)
  assert_eq(receipt.stringify(), saved)
  assert_true(log.contains("1798122522348534636"))
  for i, joint in @body.e1().joints {
    assert_true(log.contains("| \{i} | `\{joint.name}` |"))
  }
  assert_false(log.contains("| 23 |"))
  assert_true(
    log.contains("left_shoulder_roll` | -5.388 | 0 | 135 | 低于下限"),
  )
  assert_true(
    log.contains("right_shoulder_roll` | 1.475 | -135 | 0 | 高于上限"),
  )
  assert_true(log.contains("left_elbow_pitch` | 0.011 | -130 | 10 | 范围内"))
  assert_true(log.contains("范围内 21 个，范围外 2 个"))
}

///|
test "logging outside, inside or invalid snapshots never changes the next reference" {
  let a = ArmReturn::new()
  let b = ArmReturn::new()
  let q = opening_arm()
  for ms in [0L, 500L, 5500L, 10500L] {
    let packet = arm_packet(ms, q)
    let result = a.advance(packet, ms)
    ignore(joint_log(log_fixture(q)))
    ignore(joint_log(log_fixture(Array::make(23, 0.0))))
    assert_true((Some(joint_log({})) catch { _ => None }) is None)
    assert_eq(result, b.advance(packet, ms))
  }
  assert_eq(
    a.advance({ "kind": "stop" }, 10600L),
    b.advance({ "kind": "stop" }, 10600L),
  )
}
