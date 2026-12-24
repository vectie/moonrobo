///|
using @bridge {
  type V,
  txt,
  int,
  real,
  attr,
  get,
  fields,
  sequence,
  dependency,
  invoke,
  built,
  call,
  iterator,
  step,
  truth,
  op,
  ensure,
}

///|
// This process renders transport packets in memory. Its inputs do not
// specify a motor controller, gains, mode or publication timestamps.
fn encode_references() -> V raise {
  ignore(@wire.verify_codec())
  let input = iterator(attr(dependency("sys"), "stdin"))
  let mut frames = 0
  let mut opening = @bridge.obj_none()
  let mut last_ms = @bridge.obj_none()
  let mut frame_size = @bridge.obj_none()
  while step(input) is Some(line) {
    let row = call(dependency("json"), "loads", [line])
    let q = get(row, txt("positions_rad_sdk_order"))
    ensure(
      truth(op("eq", [get(row, txt("kind")), txt("look-left-reference")])) &&
      truth(op("eq", [invoke(built("len"), [q]), int(23L)])),
      "expected a 23-position E1 LookAtHand reference",
    )
    if frames == 0 {
      opening = get(row, txt("opening_source_ns"))
    }
    let motors = sequence([])
    for slot in 0..<24 {
      let id = int(slot.to_int64())
      let motor = fields([
        ("motor_id", id),
        ("pos", if slot < 23 { get(q, id) } else { real(0.0) }),
        ("vel", real(0.0)),
        ("tau", real(0.0)),
        ("kp", real(0.0)),
        ("kd", real(0.0)),
      ])
      ignore(call(motors, "append", [motor]))
    }
    let payload = call(@wire.motor_frame(motors), "serialize", [])
    frame_size = invoke(built("len"), [payload])
    last_ms = get(row, txt("elapsed_ms"))
    frames += 1
  }
  ensure(frames > 0, "no E1 references received")
  let report = fields([
    ("kind", txt("look-left-encoding")),
    ("opening_source_ns", opening),
    ("encoded_frames", int(frames.to_int64())),
    ("last_reference_ms", last_ms),
    ("last_frame_bytes", frame_size),
    ("motor_samples_sent", int(0L)),
    ("mode_requests_sent", int(0L)),
  ])
  ignore(invoke(built("print"), [call(dependency("json"), "dumps", [report])]))
  @bridge.obj_none()
}

///|
fn main {
  @telemetry.launch(args => {
    guard args.length() == 2 && args[1] == "encode" else {
      fail("usage: motor_codec encode < references.ndjson")
    }
    encode_references()
  })
}
