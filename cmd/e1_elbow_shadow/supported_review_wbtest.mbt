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
      "stance": { "within_sdk_ranges": True, "outside_sdk_ranges": [], .. },
      "baseline_sequence": Number(200, ..),
      "cleared_ankle_samples_during_trial": Number(1, ..),
      "reference_peak_offset_deg": Number(peak, ..),
      "reference_final_offset_deg": Number(0, ..),
      "max_observed_elbow_drift_deg": Number(0, ..),
      ..
    } &&
    (peak + 5.0).abs() < 1.0e-9,
  )
  // A stationary shoulder can be outside the SDK table even with zero
  // tracking error. The replay must keep the signed measurements intact.
  for packet in packets {
    packet.q[1] = -0.07991886138916016
    packet.q[12] = 0.02574920654296875
    packet.q[23] = 12.5
  }
  let observed = packets[200].q.copy()
  guard review_supported(settings, packets)
    is {
      "stance": {
        "within_sdk_ranges": False,
        "baseline_rad_sdk_order": raw,
        "outside_sdk_ranges": [
          { "slot": Number(1, ..), .. },
          { "slot": Number(12, ..), .. },
        ],
        ..
      },
      "power_qualified": False,
      ..
    } else {
    fail("expected both shoulder offsets and no reserved joint")
  }
  let saved_baseline : Array[Double] = @json.from_json(raw)
  assert_eq(saved_baseline, observed[:23].to_owned())
  assert_eq(packets[200].q, observed)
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

///|
test "full-range assessment checks both feedback and the planned fold" {
  let q = Array::make(24, 0.0)
  q[3] = -128.0 * @ankle.RAD
  let packet : @ankle.Packet = {
    seq: 1,
    source_ns: 1L,
    arrival_ns: 2L,
    q,
    qd: Array::make(24, 0.0),
    error: Array::make(24, 0),
  }
  let low = q.copy()
  low[1] = -0.01
  assert_true(
    sdk_stance_review(packet, low, q, -5.0 * @ankle.RAD)
    is {
      "within_sdk_ranges": False,
      "outside_sdk_ranges": [
        { "slot": Number(1, ..), .. },
        { "slot": Number(3, ..), .. },
      ],
      ..
    },
  )
}
