///|
// The raw driver keeps the reserved record on Atlas. The task sees the
// 23 physical angles in SDK order, without a mirror or model reordering.
fn arm_feedback(stamp : V, motors : V) -> V raise {
  let q = sequence([])
  for i in 0..<23 {
    let id = int(i.to_int64())
    let m = get(motors, id)
    ensure(
      truth(op("eq", [get(m, txt("motor_id")), id])) &&
      truth(op("eq", [get(m, txt("error")), int(0L)])),
      "expected healthy, ordered E1 feedback",
    )
    ignore(call(q, "append", [get(m, txt("pos"))]))
  }
  fields([
    ("kind", txt("arm-feedback")),
    ("source_ns", stamp),
    ("measured_rad_sdk_order", q),
  ])
}

///|
fn arm_opening_result(input : V, reference : V, age_ns : V) -> V raise {
  let stamp = get(input, txt("source_ns"))
  let positions = get(reference, txt("positions_rad_sdk_order"))
  ensure(
    truth(op("eq", [get(reference, txt("kind")), txt("arm-reference")])) &&
    truth(op("eq", [get(reference, txt("phase")), txt("hold")])) &&
    truth(op("eq", [get(reference, txt("source_ns")), stamp])) &&
    truth(op("eq", [positions, get(input, txt("measured_rad_sdk_order"))])),
    "ELF opening must match the selected E1 status exactly",
  )
  let fresh = truth(op("le", [int(0L), age_ns])) &&
    truth(op("le", [age_ns, int(40000000L)]))
  fields([
    ("source_ns", stamp),
    ("reference", reference),
    ("matched", flag(true)),
    ("receiver_to_reference_ns", age_ns),
    ("fresh", flag(fresh)),
    ("motor_samples_sent", int(0L)),
    ("mode_requests_sent", int(0L)),
  ])
}

///|
fn arm_read() -> V raise {
  let line = call(attr(dependency("sys"), "stdin"), "readline", [])
  ensure(truth(line), "ELF ended the opening exchange")
  call(dependency("json"), "loads", [line])
}

///|
fn arm_write(event : V) -> Unit raise {
  ignore(
    invoke(
      built("print"),
      [call(dependency("json"), "dumps", [event])],
      kw=fields([("flush", flag(true))]),
    ),
  )
}

///|
// The SSH connection and ELF process must already be warm. The entire
// exchange is measured on Atlas, never by subtracting remote wall clocks.
fn exchange_arm_opening(stamp : V, received : V, motors : V) -> V raise {
  let input = arm_feedback(stamp, motors)
  arm_write(input)
  let reference = arm_read()
  let elapsed = op("sub", [
    call(dependency("time"), "monotonic_ns", []),
    received,
  ])
  arm_write(fields([("kind", txt("stop"))]))
  let end = arm_read()
  ensure(
    truth(op("eq", [get(end, txt("kind")), txt("release")])) &&
    truth(op("eq", [get(end, txt("reason")), txt("stopped")])),
    "ELF did not close its opening task",
  )
  arm_opening_result(input, reference, elapsed)
}

///|
fn prepare_arm_link() -> V raise {
  let start = call(dependency("time"), "monotonic_ns", [])
  arm_write(fields([("kind", txt("prepare"))]))
  ensure(
    truth(op("eq", [get(arm_read(), txt("kind")), txt("prepared")])),
    "ELF not prepared to receive opening measurement",
  )
  op("sub", [call(dependency("time"), "monotonic_ns", []), start])
}

///|
fn await_arm_ready() -> Unit raise {
  let ready = arm_read()
  ensure(
    truth(op("eq", [get(ready, txt("kind")), txt("arm-ready")])),
    "expected ELF arm-return ready",
  )
}

///|
// This is a measurement receipt, never admission to a powered stage.
fn arm_opening_receipt(
  stamp : V,
  received : V,
  motors : V,
  prepare_ns : V,
  samples : V,
) -> V raise {
  let result = exchange_arm_opening(stamp, received, motors)
  set(result, txt("prepare_ns"), prepare_ns)
  fields([
    ("kind", txt("arm-opening")),
    ("source_ns", stamp),
    ("received_samples", samples),
    ("last_motors", motors),
    ("arm_return", result),
    ("command_writers_created", flag(false)),
  ])
}
