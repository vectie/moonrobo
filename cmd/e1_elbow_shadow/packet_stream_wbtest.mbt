///|
test "packet stream requires complete ordered SDK motor IDs" {
  let ids = Array::makei(24, i => i)
  let q = Array::make(24, 0.0)
  let packet : Json = {
    "seq": 1,
    "source_ns": "1000",
    "arrival_ns": "2000",
    "q": Json(q),
    "qd": Json(q),
    "error": Json(Array::make(24, 0)),
  }
  let line = (ids : Array[Int32]) => {
    let value : Json = { "packet": packet, "motor_ids": Json(ids) }
    value.stringify()
  }
  assert_eq(parse_status_line(line(ids)).seq, 1)
  ids[23] = 22
  let rejected = try {
    ignore(parse_status_line(line(ids)))
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}

///|
async test "slow fold tracks all 9001 frames and a late stop remains visible" {
  let clip = read_reference("--slow-fold-return")
  clip.validate()
  assert_eq(duration_ms(clip), 180000)
  assert_eq(peak_deg(clip), -90.0)
  assert_eq(duration_ms(@elbow.Clip::gentle()), 15000)
  assert_eq(peak_deg(@elbow.Clip::gentle()), -5.0)
  let q = Array::make(24, 0.0)
  q[3] = -0.00019073486328125
  q[19] = 0.18215465545654297
  let initial : @ankle.Packet = {
    seq: 0,
    source_ns: 1000000000L,
    arrival_ns: 1000000000L,
    q,
    qd: Array::make(24, 0.0),
    error: Array::make(24, 0),
  }
  let hold = shadow_hold(clip, status_sample(initial))
  assert_eq(hold[19].position, q[19])
  assert_eq(hold[23].kp, 0.0)
  let path = Branch::new(clip, hold, simulate_elbow=true)
  let stalled = Branch::new(clip, hold, simulate_elbow=false)
  let interrupted = Branch::new(clip, hold, simulate_elbow=true)
  for i in 0..<9001 {
    let time = initial.source_ns + i.to_int64() * 20000000L
    let p = { ..initial, seq: i, source_ns: time, arrival_ns: time, }
    path.record(p, time / 1000000L, clip, hold)
    stalled.record(p, time / 1000000L, clip, hold)
    let input = if i == 4500 {
      let error = p.error.copy()
      error[3] = 1
      { ..p, error, }
    } else {
      p
    }
    interrupted.record(input, time / 1000000L, clip, hold)
  }
  assert_eq(path.frames, 9001)
  assert_true(path.stop is None)
  assert_eq(path.last_offset_deg, 0.0)
  assert_true((path.peak_offset_deg + 90.0).abs() < 1.0e-9)
  assert_eq(interrupted.frames, 4500)
  assert_eq(interrupted.stop_seq, Some(4500))
  assert_true(
    interrupted.stop is Some(reason) && reason.contains("invalid at slot 3"),
  )
  assert_true(stalled.frames > 1 && stalled.frames < 4500)
  assert_true(clip.offset_degrees[stalled.frames - 2] >= -5.0)
  assert_true(clip.offset_degrees[stalled.frames - 1] < -5.0)
  assert_true(
    stalled.stop is Some(reason) && reason.contains("elbow following error"),
  )
  assert_eq(stalled.stop_seq, Some(stalled.frames))
  assert_eq(q[3], -0.00019073486328125)
}
