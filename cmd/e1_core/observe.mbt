///|
#borrow(buffer)
extern "c" fn read_line(buffer : FixedArray[Byte]) -> Int32 = "moonrobo_e1_read_line"

///|
priv struct Observer {
  rig : @hand.Rig?
  mut ids : Map[String, Int32]?
  mut last : Json
  mut samples : Int32
}

///|
fn Observer::new(rig? : @hand.Rig) -> Observer {
  { rig, ids: None, last: Json::null(), samples: 0, }
}

///|
fn pixel_json(pixel : (Double, Double)?) -> Json {
  match pixel {
    None => Json::null()
    Some(point) => Json(point)
  }
}

///|
// Both the D455 mount and the hand share the same floating root. A common
// rigid base transform cancels in camera space. Keep the measured waist.
fn measured_left_hand(rig : @hand.Rig, q : Array[Double]) -> Json raise {
  let row = [0.0, 0, 0, 0, 0, 0, 1, ..q]
  guard rig.hand_camera(row) is Some(camera) &&
    rig.preview(row, {}, true) is Some(pose) else {
    fail("cannot project the measured E1 row")
  }
  {
    "camera": Json(@body.e1_front().name),
    "estimated_mount": true,
    "wrist_px": pixel_json(camera.pixel(pose.wrist)),
    "tip_px": pixel_json(camera.pixel(pose.point)),
    "in_frame": Json(camera.in_frame(pose.wrist) && camera.in_frame(pose.point)),
  }
}

///|
fn Observer::end_stream(self : Observer, reason : String) -> Json {
  {
    "interface": "eno1",
    "kind": "disconnected",
    "reason": Json(reason),
    "samples": Json(self.samples),
    "last_good": self.last,
    "physical_output": false,
  }
}

///|
// The mirror's order is the model order. Resolve names on every sample so
// even a reordered input still has the same meaning to the core.
fn Observer::receive(self : Observer, event : Json) -> Json? raise {
  match event {
    {
      "interface": "eno1",
      "kind": "disconnected",
      "reason": String(reason),
      ..
    } => Some(self.end_stream(reason))
    { "interface": "eno1", "kind": "joint-map", "ids": ids, .. } => {
      self.ids = Some(@json.from_json(ids))
      None
    }
    {
      "mirror_ms": time,
      "status": {
        "source_ns": String(stamp),
        "names": Array(names),
        "q": Array(positions),
        ..
      },
      ..
    } => {
      guard self.ids is Some(ids) else { fail("missing E1 joint map") }
      guard names.length() == @pose.JOINT_COUNT &&
        names.length() == positions.length() else {
        fail("expected 23 named E1 positions")
      }
      let rows : Array[Json] = []
      for i, name in names {
        guard name is String(key) && ids.get(key) is Some(id) else {
          fail("unknown E1 mirror joint at index \{i}")
        }
        rows.push({ "motor_id": Json(id), "position": positions[i] })
      }
      let q = @sdk_e1.measured_pose_rad({ "joints": Json(rows) })
      let sample : Map[String, Json] = {
        "source_ns": Json(stamp),
        "mirror_ms": time,
        "measured_rad_sdk_order": Json(q),
        "roll_deg": roll_deg(q),
      }
      if self.rig is Some(rig) {
        sample["left_hand_projection"] = measured_left_hand(rig, q)
      }
      self.last = Json(sample)
      self.samples += 1
      Some({
        "interface": "eno1",
        "kind": "feedback",
        "sample": self.last,
        "physical_output": false,
      })
    }
    _ => fail("expected an E1 feedback event")
  }
}

///|
// No control session is created by reading a measurement or losing a link.
fn observe(xml : String?) -> Unit raise {
  let state = match xml {
    None => Observer::new()
    Some(model) => {
      let names = @body.e1().joints.map(j => j.model_name)
      guard @hand.load_rig(model, names) is Some(rig) else {
        fail("expected the E1 MJCF and its 23 named axes")
      }
      Observer::new(rig~)
    }
  }
  let buffer = FixedArray::make(16384, b'\x00')
  for ;; {
    let len = read_line(buffer)
    if len == 0 {
      log_event(state.end_stream("end-of-stream"))
      return
    }
    guard len > 0 else { fail("incomplete E1 feedback line") }
    let line = @utf8.decode(Bytes::from_array(buffer[:len]))
    if state.receive(@json.parse(line)) is Some(event) {
      log_event(event)
      if event is { "kind": "disconnected", .. } {
        return
      }
    }
  }
}
