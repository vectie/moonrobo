///|
test "fixed hold copies all SDK positions without correcting signed offsets" {
  let q = Array::makei(23, i => i.to_double() / 90)
  q[1] = -0.09289
  q[3] = 0.00019073486328125
  let response = hold_reference({
    "kind": "hold-opening",
    "source_ns": "1798117968786901821",
    "measured_rad_sdk_order": Json(q),
  })
  assert_eq(response, {
    "kind": "hold-reference",
    "source_ns": "1798117968786901821",
    "positions_rad_sdk_order": Json(q),
  })
}

///|
test "a missing joint or reserved motor cannot become a body hold" {
  for count in [22, 24] {
    try
      hold_reference({
        "kind": "hold-opening",
        "source_ns": "1798117968786901821",
        "measured_rad_sdk_order": Json(Array::make(count, 0.0)),
      })
    catch {
      _ => ()
    } noraise {
      _ => fail("expected exactly 23 joints")
    }
  }
}
