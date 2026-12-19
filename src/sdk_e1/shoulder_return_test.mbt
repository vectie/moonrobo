///|
test "return starts with unclipped sensor angles and ends without a follow-on action" {
  let rows : Array[Json] = Array::makei(24, i => {
    let id = 23 - i
    let angle = match id {
      1 => -0.1
      12 => 0.05
      3 => 0.00019073123
      23 => 12.5
      _ => 0.0
    }
    { "motor_id": Json(id), "pos": Json(angle) }
  })
  let output = @sdk_e1.shoulder_return_trajectory(profile(), {
    "last_motors": Json(rows),
  })
  guard output is { "published": False, "frames": Array(frames), .. } else {
    fail("expected an unpublished timeline")
  }
  assert_eq(frames.length(), 501)
  for
    (idx, left, right) in [
      (0, -0.1, 0.05),
      (250, -0.05, 0.025),
      (500, 0.0, 0.0),
    ] {
    guard frames[idx]
      is { "elapsed_ms": ms, "position_rad_sdk_order": values, .. } else {
      fail("missing pose")
    }
    assert_eq(ms, Json(idx * 20))
    let q : Array[Double] = @json.from_json(values)
    assert_eq(q.length(), 23)
    assert_eq(q[1], left)
    assert_eq(q[12], right)
    assert_eq(q[3], 0.00019073123)
  }
}
