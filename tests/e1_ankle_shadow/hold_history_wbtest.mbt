///|
/// Place the measured three-packet right roll event inside an otherwise
/// quiet recording. The first and last readings remain unmodified.
fn recovery_trace(
  before : (Double, Double),
  spike : (Double, Double),
  after : (Double, Double),
  elapsed : Int64,
) -> Array[Packet] {
  Array::makei(1055, i => {
    let p = sample(i)
    let (q, v) = if i < 2 { before } else if i == 2 { spike } else { after }
    p.q[21] = q
    if i >= 1 && i <= 3 {
      p.qd[21] = v
    }
    let shift = if i >= 3 { elapsed - 5700000L } else { 0L }
    { ..p, source_ns: p.source_ns + shift, }
  })
}

///|
async test "recorded recovery explains the November ankle offsets without changing the live verdict" {
  let settings : @elbow.SupportedElbowSettings = @json.from_json(
    @fs.read_file("deploy/e1/supported-elbow-5deg.json").json(),
  )
  for
    packets in [
      recovery_trace(
        (-0.01400990117749018, 0.3082531164702957),
        (-0.17872142791748047, 0.2681312561035156),
        (-0.012208042333581304, 0.26505256112501835),
        5735071L,
      ),
      recovery_trace(
        (-0.03538209782766377, 0.3645947871131212),
        (-0.20199108123779297, 0.14505577087402344),
        (-0.032502495119092145, 0.48880841189461977),
        5732446L,
      ),
    ] {
    let live = Detector::new(packets[0], confirm_isolated=true)
    assert_true(live.observe(packets[0]) is Use)
    let live = live.begin_hold(leg_tolerance_rad=5 * @ankle.RAD)
    assert_true(live.observe(packets[1]) is Use)
    assert_true(live.observe(packets[2]) is Wait)
    assert_true(
      live.observe(packets[3])
      is Stop("ankle did not return to previous pose", 21),
    )
    let history = @ankle.review_hold_history(settings, packets[:])
    assert_eq(history.cleared, 1)
    assert_eq(history.samples[2].seq, packets[3].seq)
    assert_eq(history.samples[2].q[21], packets[3].q[21])
    guard history.settling
      is [
        {
          "slot": Number(21, ..),
          "observed_deg": Number(change, ..),
          "expected_deg": Number(expected, ..),
          "residual_deg": Number(residual, ..),
          ..
        },
      ] else {
      fail("missing recovery evidence")
    }
    assert_true(change > 0.1 && residual.abs() < 0.025)
    assert_true((change - expected - residual).abs() < 1.0e-12)
  }
}

///|
async test "unexplained movement and sustained leg drift still stop recorded hold review" {
  let settings : @elbow.SupportedElbowSettings = @json.from_json(
    @fs.read_file("deploy/e1/supported-elbow-5deg.json").json(),
  )
  for fault in ["opposite", "stationary", "residual", "drift"] {
    let packets = recovery_trace((0, 0.35), (-0.15, 0), (0.002, 0.35), 5700000L)
    match fault {
      "opposite" => packets[3].qd[21] = -0.35
      "stationary" => packets[1].qd[21] = 0.0
      "residual" => packets[3].q[21] = 0.005
      _ =>
        for i in 4..<16 {
          packets[i].q[9] = -0.5 * (i - 3).to_double() * @ankle.RAD
        }
    }
    try @ankle.review_hold_history(settings, packets[:]) catch {
      err => {
        let message = err.to_string()
        if fault == "drift" {
          assert_true(message.contains("slot 9, gradual ankle drift"))
          assert_true(message.contains("Previous recorded recovery"))
          assert_true(message.contains("\"slot\":21"))
        } else {
          assert_true(message.contains("ankle did not return"))
          assert_false(message.contains("Previous recorded recovery"))
        }
      }
    } noraise {
      _ => fail("accepted \{fault}")
    }
  }
}
