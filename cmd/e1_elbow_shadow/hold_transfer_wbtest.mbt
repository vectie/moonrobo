///|
fn transfer_seed() -> @elbow.Sample {
  {
    source_ns: 1000000000L,
    receipt_ms: 1000L,
    motors: Array::makei(24, i => {
      id: i,
      position: match i {
        1 => -0.08182621002197266
        12 => 0.058556556701660156
        23 => 12.5
        _ => 0.001 * i.to_double()
      },
      velocity: 0.01 * (i - 10).to_double(),
      error: 0,
    }),
  }
}

///|
test "transfer preserves the outgoing law then changes gains without dropping the preload" {
  let seed = transfer_seed()
  let active = seed.stand_candidate()
  for i in 0..<23 {
    active[i] = {
      position: seed.motors[i].position + 0.023,
      velocity: 0.031,
      kp: 39.0 + i.to_double(),
      kd: 3.0,
      torque: -0.25,
    }
  }
  let path = HoldTransfer::new(seed, active[:], 3000)
  let end = seed.effort_matched_candidate(active[:])
  for tick in 0..<=150 {
    let frame = path.at(tick.to_int64() * 20000000L)
    for i in 0..<23 {
      let q = seed.motors[i].position
      let v = seed.motors[i].velocity
      assert_eq(frame[i].position, q)
      assert_eq(frame[i].velocity, 0.0)
      let old = modeled_effort(active[i], q, v)
      let now = modeled_effort(frame[i], q, v)
      assert_true((now - old).abs() < 1.0e-12)
      if tick == 0 {
        let before = modeled_effort(active[i], q + 0.003, v - 0.01)
        let after = modeled_effort(frame[i], q + 0.003, v - 0.01)
        assert_true((before - after).abs() < 1.0e-12)
      }
      if tick == 75 {
        assert_eq(frame[i].kp, (active[i].kp + end[i].kp) / 2)
        assert_eq(frame[i].kd, (active[i].kd + end[i].kd) / 2)
      }
      if tick == 150 {
        assert_eq(frame[i].torque, end[i].torque)
        assert_eq(frame[i].kp, end[i].kp)
        assert_eq(frame[i].kd, end[i].kd)
      }
    }
    assert_eq(frame[23].position, 0.0)
    assert_eq(frame[23].kp, 0.0)
    assert_eq(frame[23].torque, 0.0)
  }
  assert_eq(path.at(4000000000L)[1].torque, end[1].torque)
  // No later observation or change to an upstream buffer can rebase the path.
  active[1] = active[3]
  seed.motors[1] = seed.motors[4]
  assert_eq(path.at(10000000L)[1].position, -0.08182621002197266)
}

///|
test "left roll in the two November holds keeps its modeled load across a second transfer" {
  // Proposal 20 from each supported 5-degree run. These are MoonRobo
  // commands after the initial change of owner, never factory setpoints.
  for
    (q, v, target) in [
      (-0.07419681549072266, -0.024419784545898438, -0.044823646545410156),
      (-0.07534122467041016, -0.0048847198486328125, -0.045586585998535156),
    ] {
    let seed = transfer_seed()
    seed.motors[1] = { ..seed.motors[1], position: q, velocity: v, }
    let active = seed.stand_candidate()
    active[1] = { ..active[1], position: target, }
    let before = modeled_effort(active[1], q, v)
    let reset = seed.stand_candidate()[1]
    assert_true(before - modeled_effort(reset, q, v) > 1.46)
    let path = HoldTransfer::new(seed, active[:], 3000)
    for time in [0L, 10000000L, 1500000000L, 3000000000L] {
      let held = path.at(time)[1]
      assert_eq(held.position, q)
      assert_true((modeled_effort(held, q, v) - before).abs() < 1.0e-12)
    }
  }
}

///|
async test "recorded hold distinguishes unknown effort from a time-matched outgoing law" {
  let settings : @elbow.SupportedElbowSettings = @json.from_json(
    @fs.read_file("deploy/e1/supported-elbow-5deg.json").json(),
  )
  let seed = transfer_seed()
  let q = seed.motors.map(m => m.position)
  let packets : Array[@ankle.Packet] = Array::makei(601, i => {
    seq: 100 + i,
    source_ns: seed.source_ns + i.to_int64() * 5000000L,
    arrival_ns: 2000000000L + i.to_int64() * 5000000L,
    q,
    qd: Array::make(24, 0.0),
    error: Array::make(24, 0),
  })
  assert_true(
    review_takeover(settings, packets[:], None)
    is {
      "published": False,
      "outgoing_command_supplied": False,
      "modeled_transfer": Null,
      "fixed_position_targets": Number(23, ..),
      "hold_samples": Number(151, ..),
      "settling_recoveries": [],
      "stance": {
        "within_sdk_ranges": False,
        "range_check": {
          "owner": "MoonRobo",
          "reference": "Noetix E1 joint table",
          "checks_firmware_acceptance": False,
          ..
        },
        ..
      },
      ..
    },
  )
  // A withheld sample lands exactly on a control tick. Replay should
  // use the following measurement and keep the original position hold.
  let moving = packets.copy()
  for i in 3..<=5 {
    moving[i] = { ..packets[i], q: q.copy(), qd: packets[i].qd.copy(), }
    moving[i].qd[21] = 0.25
  }
  moving[4].q[21] -= 0.14
  moving[5].q[21] += 0.0025
  assert_true(
    review_takeover(settings, moving[:], None)
    is {
      "cleared_ankle_samples": Number(1, ..),
      "settling_recoveries": [
        { "slot": Number(21, ..), "after_seq": Number(105, ..), .. },
      ],
      "hold_samples": Number(151, ..),
      "peak_measured_change_deg": Number(change, ..),
      "physical_hold_verified": False,
      ..
    } &&
    (change - 0.0025 / @ankle.RAD).abs() < 1.0e-10,
  )
  let source : TransferSource = {
    telemetry_source_ns: seed.source_ns.to_string(),
    motors: Array::makei(24, i => {
      motor_id: i,
      pos: q[i],
      vel: 0.0,
      tau: if i == 1 {
        0.8
      } else {
        0.0
      },
      kp: if i == 23 {
        0.0
      } else {
        42.0
      },
      kd: 2.0,
    }),
  }
  assert_true(
    review_takeover(settings, packets[:], Some(source))
    is {
      "power_qualified": False,
      "physical_hold_verified": False,
      "modeled_transfer": {
        "position_only_left_roll_step_nm": Number(reset, ..),
        "transfer_peak_difference_nm": Number(matched, ..),
        ..
      },
      ..
    } &&
    reset == -0.8 &&
    matched < 1.0e-12,
  )
  let other = { ..source, telemetry_source_ns: "1000000001", }
  try transfer_comparison(seed, other, settings.hold_ms) catch {
    _ => ()
  } noraise {
    _ => fail("command from a different sample accepted")
  }
}
