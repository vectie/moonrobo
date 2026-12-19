///|
test "January SDK travel covers the physical joints and keeps the leg predicate leg-only" {
  let rad = 0.017453292519943295
  for i in 0..<23 {
    guard @e1_elbow_control.sdk_travel_deg(i) is Some((lo, hi)) else {
      fail("missing SDK joint")
    }
    assert_true(lo < hi)
    let leg = @e1_elbow_control.leg_slot(i)
    assert_eq(@e1_elbow_control.leg_position_in_range(i, lo * rad), leg)
    assert_eq(@e1_elbow_control.leg_position_in_range(i, hi * rad), leg)
    assert_false(@e1_elbow_control.leg_position_in_range(i, (lo - 0.01) * rad))
    assert_false(@e1_elbow_control.leg_position_in_range(i, (hi + 0.01) * rad))
  }
  assert_true(@e1_elbow_control.sdk_travel_deg(-1) is None)
  assert_true(@e1_elbow_control.sdk_travel_deg(23) is None)
  assert_eq(@e1_elbow_control.sdk_travel_deg(1), Some((0.0, 135.0)))
  assert_eq(@e1_elbow_control.sdk_travel_deg(12), Some((-135.0, 0.0)))
  assert_eq(@e1_elbow_control.sdk_travel_deg(3), Some((-130.0, 10.0)))
  assert_eq(@e1_elbow_control.sdk_travel_deg(19), Some((0.0, 135.0)))
}
