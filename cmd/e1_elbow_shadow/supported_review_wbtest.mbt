///|
async test "supported replay uses the observed stance and separates ankle recovery from drift" {
  let settings : @elbow.SupportedElbowSettings = @json.from_json(
    @fs.read_file("deploy/e1/supported-elbow-5deg.json").json(),
  )
  // 5 ms test clock with the two observed right knee readings. A single
  // left ankle excursion recovers in the following packet.
  let packets : Array[@ankle.Packet] = Array::makei(3901, i => {
    let q = Array::make(24, 0.0)
    q[3] = -0.00019073486328125
    q[8] = 0.16880321502685547
    q[19] = if i % 2 == 0 { 0.18215465545654297 } else { 0.18177318572998047 }
    q[10] = if i == 500 { -0.15583229064941406 } else { 0.03998549324566644 }
    {
      seq: i,
      source_ns: 1000000000L + i.to_int64() * 5000000L,
      arrival_ns: 2000000000L + i.to_int64() * 5000000L,
      q,
      qd: Array::make(24, 0.0),
      error: Array::make(24, 0),
    }
  })
  let result = review_supported(settings, packets)
  assert_true(
    result
    is {
      "published": False,
      "power_qualified": False,
      "physical_handback_verified": False,
      "baseline_sequence": Number(200, ..),
      "cleared_ankle_samples_during_trial": Number(1, ..),
      "reference_peak_offset_deg": Number(peak, ..),
      "reference_final_offset_deg": Number(0, ..),
      "max_observed_elbow_drift_deg": Number(0, ..),
      ..
    } &&
    (peak + 5.0).abs() < 1.0e-9,
  )
  for
    (index, slot, value, reason) in [
      (501, 10, packets[500].q[10], "ankle excursion persisted"),
      (0, 19, -0.00476837158203125, "leg outside SDK range"),
      (200, 3, 0.00019073486328125, "supported elbow path outside limits"),
    ] {
    let saved = packets[index].q[slot]
    packets[index].q[slot] = value
    try review_supported(settings, packets) catch {
      err => assert_true(err.to_string().contains(reason))
    } noraise {
      _ => fail("unexpected completion for \{reason}")
    }
    packets[index].q[slot] = saved
  }
  try review_supported(settings, packets[:3900].to_owned()) catch {
    err => assert_true(err.to_string().contains("recording ended"))
  } noraise {
    _ => fail("truncated hold reported as complete")
  }
}
