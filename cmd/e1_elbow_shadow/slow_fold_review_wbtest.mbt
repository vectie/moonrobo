///|
async test "supported hold precedes slow fold and both preserve the natural stance" {
  let settings : @elbow.SupportedElbowSettings = @json.from_json(
    @fs.read_file("deploy/e1/supported-elbow-5deg.json").json(),
  )
  let q = Array::make(24, 0.0)
  q[1] = -0.08068180084228516
  q[3] = -0.00019073486328125
  q[12] = 0.02574920654296875
  q[19] = 0.18215465545654297
  let zero = Array::make(24, 0.0)
  let ok = Array::make(24, 0)
  let packets : Array[@ankle.Packet] = Array::makei(36801, i => {
    seq: i,
    source_ns: 1000000000L + i.to_int64() * 5000000L,
    arrival_ns: 2000000000L + i.to_int64() * 5000000L,
    q,
    qd: zero,
    error: ok,
  })
  let original = q.copy()
  guard review_supported(settings, packets, hold90=true)
    is {
      "published": False,
      "physical_hold_verified": False,
      "physical_stop_verified": False,
      "physical_handback_verified": False,
      "supported_hold": {
        "baseline_sequence": Number(200, ..),
        "end_sequence": Number(800, ..),
        "elapsed_ms": Number(3000, ..),
        "stance": {
          "within_sdk_ranges": False,
          "baseline_rad_sdk_order": start,
          ..
        },
        "reference_peak_offset_deg": Number(0, ..),
        ..
      },
      "slow_fold": {
        "first_sequence": Number(800, ..),
        "last_sequence": Number(36800, ..),
        "stance": { "baseline_rad_sdk_order": current, .. },
        "recorded_feedback": { "candidate_frames": Number(683, ..), .. },
        "simulated_elbow_feedback": {
          "candidate_frames": Number(9001, ..),
          "elbow_peak_offset_deg": Number(-90, ..),
          "elbow_last_offset_deg": Number(0, ..),
          "max_leg_target_change_rad": Number(0, ..),
          "stop": Null,
          ..
        },
        ..
      },
      ..
    } else {
    fail("hold and replay must distinguish measured and simulated feedback")
  }
  assert_eq(start, current)
  assert_eq(q, original)
  let partial = review_supported(
    settings,
    packets[:4001].to_owned(),
    hold90=true,
  )
  assert_true(
    partial
    is {
      "slow_fold": {
        "simulated_elbow_feedback": {
          "candidate_frames": Number(801, ..),
          "stop": ["recording ended during slow fold"],
          ..
        },
        ..
      },
      ..
    },
  )
  let drift = q.copy()
  drift[3] -= 6.0 * @ankle.RAD
  packets[400] = { ..packets[400], q: drift, }
  try review_supported(settings, packets, hold90=true) catch {
    err => assert_true(err.to_string().contains("elbow following error"))
  } noraise {
    _ => fail("failed hold entered the fold")
  }
}
