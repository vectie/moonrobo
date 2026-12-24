///|
// Read measured angles from the ELF observer. Run the same interval
// comparisons as the sender without constructing a frame or DDS writer.
fn opening_report(event : V) -> V raise {
  ensure(
    truth(op("eq", [get(event, txt("kind")), txt("feedback")])) &&
    truth(op("eq", [get(event, txt("interface")), txt("eno1")])),
    "expected E1 feedback from ELF",
  )
  let sample = get(event, txt("sample"))
  let q = get(sample, txt("measured_rad_sdk_order"))
  fields([
    ("kind", txt("opening-intervals")),
    ("source_ns", get(sample, txt("source_ns"))),
    ("outside_slots", sender_outside_slots(q)),
    ("physical_output", flag(false)),
  ])
}

///|
fn sender_outside_slots(q : V) -> V raise {
  let travel = supported_sdk_travel()
  ensure(
    truth(
      op("eq", [invoke(built("len"), [q]), int(travel.length().to_int64())]),
    ),
    "expected all 23 E1 positions",
  )
  let outside = sequence([])
  let rad = 0.017453292519943295
  for slot, bounds in travel {
    let id = int(slot.to_int64())
    let angle = get(q, id)
    if !inside_sdk_interval(angle, real(bounds.0 * rad), real(bounds.1 * rad)) ||
      (slot == 3 && !sender_elbow_in_range(angle)) {
      ignore(call(outside, "append", [id]))
    }
  }
  outside
}

///|
fn inspect_opening() -> V raise {
  let input = attr(dependency("sys"), "stdin")
  let json = dependency("json")
  let line = call(input, "readline", [])
  let report = opening_report(call(json, "loads", [line]))
  invoke(built("print"), [call(json, "dumps", [report])])
}
