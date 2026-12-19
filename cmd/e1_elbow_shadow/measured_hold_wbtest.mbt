///|
fn check_left_hand(report : Json) -> Unit raise {
  guard report
    is {
      "published": False,
      "physical_lift_verified": False,
      "hold": {
        "fixed_position_targets": Number(23, ..),
        "hold_samples": Number(151, ..),
        "modeled_transfer": Null,
        "physical_hold_verified": False,
        ..
      },
      "simulation": {
        "moving_slots": [
          Number(0, ..),
          Number(2, ..),
          Number(3, ..),
          Number(4, ..),
        ],
        "held_joints": Number(19, ..),
        "both_rolls_fixed": True,
        "rise_ms": Number(15000, ..),
        "first_hand_center_in_frame_ms_from_lift": Number(t, ..),
        "hand_center_px": [Number(x, ..), Number(y, ..)],
        "restored_initial_pose": True,
        ..
      },
      ..
    } else {
    fail("expected a complete left-hand simulation after the measured hold")
  }
  assert_true(t > 0 && t < 15000)
  assert_true((x - 318).abs() < 3 && (y - 247).abs() < 3)
}

///|
async test "paired D455 frame and full-rate hold seed the same four-axis lift" {
  guard @env.get_env_var("MOONROBO_LOOK_FEEDBACK") is Some(recording) else {
    return
  }
  guard @env.get_env_var("MOONROBO_LOOK_FRAME") is Some(path) else {
    fail("expected a paired MOONROBO_LOOK_FRAME")
  }
  let settings : @elbow.SupportedElbowSettings = @json.from_json(
    @fs.read_file("deploy/e1/supported-elbow-5deg.json").json(),
  )
  check_left_hand(
    review_look_at_hand(
      settings,
      recorded_packets(recording),
      @fs.read_file(path).json(),
    ),
  )
}

///|
async test "signed November starts survive the full hold, lift and return with reordered joints" {
  let settings : @elbow.SupportedElbowSettings = @json.from_json(
    @fs.read_file("deploy/e1/supported-elbow-5deg.json").json(),
  )
  let slots : Map[String, Int32] = @json.from_json(
    @fs.read_file("deploy/e1/e1-joints.json").json(),
  )
  let names = slots.keys().collect().rev()
  for
    (l, r) in [
      (-0.07877445220947266, 0.10242652893066406),
      (-0.10242652893066406, 0.12340736389160156),
    ] {
    let q = Array::make(24, 0.0)
    q[1] = l
    q[12] = r
    let packets : Array[@ankle.Packet] = Array::makei(602, i => {
      seq: i,
      source_ns: 1000000000L + i.to_int64() * 5000000L,
      arrival_ns: 2000000000L + i.to_int64() * 5000000L,
      q,
      qd: Array::make(24, 0.0),
      error: Array::make(24, 0),
    })
    let pose : PairedPose = {
      names,
      q: names.map(name => q[slots[name]]),
      ori: [0, 0, 0, 1],
      source_ns: packets[1].source_ns.to_string(),
    }
    let frame : Json = {
      "pose": {
        "q": Json(pose.q),
        "names": Json(names),
        "ori": Json(pose.ori),
        "source_ns": Json(pose.source_ns),
      },
    }
    let report = review_look_at_hand(settings, packets, frame)
    check_left_hand(report)
    assert_true(
      report
      is {
        "hold": {
          "baseline_sequence": Number(1, ..),
          "stance": { "within_sdk_ranges": False, .. },
          ..
        },
        ..
      },
    )
    pose.q[names.search("l_arm_shoulder_roll_joint").unwrap()] = 0
    try pose.measured_row(packets[1], slots) catch {
      e => assert_true(e.to_string().contains("shoulder_roll"))
    } noraise {
      _ => fail("accepted a clamped baseline")
    }
    packets.pop() |> ignore
    try review_look_at_hand(settings, packets, frame) catch {
      e => assert_true(e.to_string().contains("during the hold"))
    } noraise {
      _ => fail("started a lift after a truncated hold")
    }
  }
}
