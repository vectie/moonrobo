///|
/// Match a private D455 pose to its full-rate status packet, then replay
/// recorded feedback through the numeric hold only. No sender is involved.
async test "the camera pose and whole-body hold share one measured reference" {
  guard @env.get_env_var("MOONROBO_LOOK_FEEDBACK") is Some(recording) else {
    return
  }
  guard @env.get_env_var("MOONROBO_LOOK_FRAME") is Some(path) &&
    @fs.read_file(path).json()
    is {
      "pose": { "source_ns": String(stamp), "names": raw_names, "q": raw_q, .. },
      ..
    } else {
    fail("expected a paired MOONROBO_LOOK_FRAME")
  }
  let slots : Map[String, Int32] = @json.from_json(
    @fs.read_file("deploy/e1/e1-joints.json").json(),
  )
  let names : Array[String] = @json.from_json(raw_names)
  let q : Array[Double] = @json.from_json(raw_q)
  assert_eq(names.length(), 23)
  assert_eq(q.length(), 23)
  let packets = recorded_packets(recording)
  guard packets.search_by(p => p.source_ns.to_string() == stamp) is Some(i) else {
    fail("no matching SDK packet for D455 pose")
  }
  let initial = packets[i]
  let seen = Array::make(23, false)
  for j, name in names {
    let slot = slots[name]
    assert_false(seen[slot])
    seen[slot] = true
    assert_eq(initial.q[slot], q[j])
  }
  let settings : @elbow.SupportedElbowSettings = @json.from_json(
    @fs.read_file("deploy/e1/supported-elbow-5deg.json").json(),
  )
  let report = review_takeover(settings, packets[i:], None)
  assert_true(
    report
    is {
      "baseline_sequence": Number(seq, ..),
      "fixed_position_targets": Number(23, ..),
      "modeled_transfer": Null,
      "physical_hold_verified": False,
      ..
    } &&
    seq == initial.seq.to_double(),
  )
}
