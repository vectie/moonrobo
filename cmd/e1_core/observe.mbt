///|
#borrow(buffer)
extern "c" fn read_line(buffer : FixedArray[Byte]) -> Int32 = "moonrobo_e1_read_line"

///|
priv struct Observer {
  mut ids : Map[String, Int32]?
  mut last : Json
  mut samples : Int32
}

///|
fn Observer::new() -> Observer {
  { ids: None, last: Json::null(), samples: 0, }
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
      self.last = {
        "source_ns": Json(stamp),
        "mirror_ms": time,
        "measured_rad_sdk_order": Json(q),
        "roll_deg": roll_deg(q),
      }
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
fn observe() -> Unit raise {
  let state = Observer::new()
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
