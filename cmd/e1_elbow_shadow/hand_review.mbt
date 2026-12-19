///|
#derive(FromJson)
priv struct PairedPose {
  names : Array[String]
  q : Array[Double]
  ori : Array[Double]
  source_ns : String
}

///|
/// Build the simulator row in camera order from the exact SDK sample.
/// Slot 23 has no joint in the camera model.
fn PairedPose::measured_row(
  self : PairedPose,
  sample : @ankle.Packet,
  slots : Map[String, Int32],
) -> Array[Double] raise {
  guard self.names.length() == 23 &&
    self.q.length() == 23 &&
    self.ori.length() == 4 &&
    self.source_ns == sample.source_ns.to_string() else {
    fail("expected the paired E1 pose at this source timestamp")
  }
  let row = [0.0, 0.0, 0.85, ..self.ori]
  let seen = Array::make(23, false)
  for j, name in self.names {
    guard slots.get(name) is Some(i) &&
      seen.get(i) == Some(false) &&
      sample.q[i] == self.q[j] else {
      fail("D455 pose and SDK sample disagree at \{name}")
    }
    seen[i] = true
    row.push(sample.q[i])
  }
  row
}

///|
/// One recorded hold followed by a hypothetical lift. Never use later
/// passive images as evidence that the simulated hand appeared on camera.
async fn review_look_at_hand(
  settings : @elbow.SupportedElbowSettings,
  packets : Array[@ankle.Packet],
  frame : Json,
) -> Json {
  guard frame is { "pose": Object(_) as pose, .. } else {
    fail("D455 frame has no paired pose")
  }
  let paired : PairedPose = @json.from_json(pose)
  let source = @string.parse_int64(paired.source_ns)
  guard packets.search_by(p => p.source_ns == source) is Some(i) else {
    fail("no SDK feedback for the selected D455 frame")
  }
  let slots : Map[String, Int32] = @json.from_json(
    @fs.read_file("deploy/e1/e1-joints.json").json(),
  )
  let row = paired.measured_row(packets[i], slots)
  let hold = review_takeover(settings, packets[i:], None)
  let xml = @fs.read_file("ui/rabbita-cockpit/public/e1/assets/scene.xml").text()
  guard @hand.load_rig(xml, paired.names) is Some(rig) &&
    rig.look_at_hand(row, true, slow=true) is Some(path) &&
    path.camera.hand(path.end) is Some((u, v)) else {
    fail("no left hand projection for this pose")
  }
  let mut first_seen = None
  let mut previous = row
  let mut step = 0.0
  let moved = Array::make(23, false)
  for tick in 0..<=path.last() {
    guard path.pose(rig, tick) is Some(sample) else {
      fail("missing simulated pose at tick \{tick}")
    }
    if first_seen is None &&
      path.camera.hand(sample) is Some((x, y)) &&
      x >= 0 &&
      x < 640 &&
      y >= 0 &&
      y < 480 {
      first_seen = Some(tick * @elbow.DT_MS)
    }
    for j, name in paired.names {
      let col = 7 + j
      if sample.row[col] != row[col] {
        moved[slots[name]] = true
      }
      step = step.max((sample.row[col] - previous[col]).abs())
    }
    previous = sample.row
  }
  let moving = Array::makei(23, i => i).filter(i => moved[i])
  {
    "format": "moonrobo.e1-look-at-hand-replay.v1",
    "published": false,
    "physical_lift_verified": false,
    "pose_source_ns": Json(paired.source_ns),
    "hold": hold,
    "simulation": {
      "camera": "estimated D455 mount",
      "moving_slots": Json(moving),
      "held_joints": Json(23 - moving.length()),
      "both_rolls_fixed": Json(!moved[1] && !moved[12]),
      "rise_ms": Json(path.rise_ticks * @elbow.DT_MS),
      "lift_and_return_ms": Json(path.last() * @elbow.DT_MS),
      "first_hand_center_in_frame_ms_from_lift": match first_seen {
        None => Json::null()
        Some(ms) => Json(ms)
      },
      "hand_center_px": Json([u, v]),
      "peak_step_deg": step / @ankle.RAD,
      "restored_initial_pose": Json(previous == row),
    },
  }
}
