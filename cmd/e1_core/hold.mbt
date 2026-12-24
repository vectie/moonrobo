///|
// The board receives one selected measurement, never a motor command.
// It owns only the fixed joint vector. Atlas owns the publication clock.
fn measurement(event : Json, kind : String) -> (String, Array[Double]) raise {
  guard event
    is {
      "kind": String(actual),
      "source_ns": String(stamp),
      "measured_rad_sdk_order": angles,
      ..
    } &&
    actual == kind &&
    @string.parse_int64(stamp) > 0L else {
    fail("expected stamped E1 measurement")
  }
  let q : Array[Double] = @json.from_json(angles)
  guard q.length() == @pose.JOINT_COUNT else {
    fail("expected 23 measured E1 positions")
  }
  (stamp, q)
}

///|
fn hold_reference(event : Json) -> Json raise {
  let (stamp, q) = measurement(event, "hold-opening")
  let hold = @body.Hold::capture(q)
  {
    "kind": "hold-reference",
    "source_ns": Json(stamp),
    "positions_rad_sdk_order": Json(hold.reference()),
  }
}

///|
fn read_hold_opening() -> Unit raise {
  let buffer = FixedArray::make(16384, b'\x00')
  log_event({ "kind": "hold-ready" })
  let len = read_line(buffer)
  guard len > 0 else { fail("missing E1 hold opening") }
  let line = @utf8.decode(Bytes::from_array(buffer[:len]))
  log_event(hold_reference(@json.parse(line)))
}
