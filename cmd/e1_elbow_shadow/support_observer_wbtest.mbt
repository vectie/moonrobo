///|
fn support_sample(ms : Int32, pitch : Double) -> @ankle.Packet {
  let q = Array::make(24, 0.0)
  q[1] = -0.08182621002197266
  q[9] = pitch * @ankle.RAD
  q[12] = 0.058556556701660156
  q[23] = 90.0
  {
    seq: 100 + ms,
    source_ns: 3000000000L + ms.to_int64() * 1000000L,
    arrival_ns: 9000000000L + ms.to_int64() * 2000000L,
    q,
    qd: Array::make(24, 0.0),
    error: Array::make(24, 0),
  }
}

///|
test "live windows distinguish a settled five-degree displacement from continuing motion" {
  let observer = SupportObserver::new(support_sample(0, -8.486))
  assert_true(observer.observe(support_sample(99, -8.486)) is None)
  guard observer.observe(support_sample(100, -13.842))
    is Some(
      {
        "kind": String("support-observation"),
        "published": False,
        "elapsed_ms": Number(100, ..),
        "samples": Number(2, ..),
        "joints": Array(start),
        ..
      },
    ) else {
    fail("missing initial window")
  }
  assert_eq(start.length(), 23)
  assert_true(start[9] is { "change_deg": Null, .. })
  let outlier = support_sample(145, -24.0)
  outlier.error[9] = 1
  ignore(observer.observe(outlier))
  ignore(observer.observe(support_sample(199, -13.842)))
  guard observer.observe(support_sample(200, -13.842))
    is Some({ "joints": Array(displaced), .. }) else {
    fail("missing displacement")
  }
  assert_true(
    displaced[9]
    is {
      "change_deg": Number(step, ..),
      "raw_span_deg": Number(span, ..),
      "motor_error_samples": Number(1, ..),
      ..
    } &&
    step < -5 &&
    span > 10,
  )
  guard observer.observe(support_sample(300, -13.842))
    is Some({ "joints": Array(settled), .. }) else {
    fail("missing settled window")
  }
  assert_true(
    settled[9]
    is { "change_deg": Number(0, ..), "offset_deg": Number(offset, ..), .. } &&
    (offset + 5.356).abs() < 1.0e-9,
  )
  for slot in [1, 12] {
    assert_true(settled[slot] is { "offset_deg": Number(0, ..), .. })
  }
}

///|
test "an empty source interval has no consecutive change measurement" {
  let observer = SupportObserver::new(support_sample(0, 0))
  ignore(observer.observe(support_sample(200, -4)))
  guard observer.observe(support_sample(300, -5))
    is Some({ "joints": Array(rows), .. }) else {
    fail("missing new window")
  }
  assert_true(
    rows[9] is { "change_deg": Null, "offset_deg": Number(-4, ..), .. },
  )
}
