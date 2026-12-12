///|
test "the producer declares the telemetry source independently of frame names" {
  let ready = verified_operator(init_model())
  let snapshot = ready.snapshot
  let recorded = { ..snapshot, telemetry_source: Some(Recorded), }
  assert_true(
    operator_block({ ..ready, snapshot: recorded, }) is Some(RecordedOnly),
  )
  let sample = { ..snapshot, telemetry_source: Some(Sample), }
  assert_true(sample_frame(sample))
  assert_true(
    operator_block({ ..ready, snapshot: sample, }) is Some(SampleOnly),
  )
  let legacy = ToJson::to_json(snapshot)
  if legacy is Object(obj) {
    obj.remove("telemetry_source")
  }
  let unknown = parse_snapshot_payload(legacy).unwrap()
  assert_true(unknown.telemetry_source is None)
  assert_true(
    operator_block({ ..ready, snapshot: unknown, }) is Some(Unverified),
  )
}
