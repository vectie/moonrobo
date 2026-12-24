///|
// The raw receipt keeps the reserved record. The task sees the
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
// Launch a sibling on ELF. The two processes exchange NDJSON over local
// pipes. Closing stdin also ends the task if discovery fails.
fn read_local_opening(output : String) -> V raise {
  let process = dependency("subprocess")
  let pipe = attr(process, "PIPE")
  let program = @env.get_env_var("MOONROBO_E1_DIR").unwrap_or(".") +
    "/bin/e1_core"
  let core = invoke(
    attr(process, "Popen"),
    [sequence([txt(program), txt("arm-return")])],
    kw=fields([("stdin", pipe), ("stdout", pipe), ("text", flag(true))]),
  )
  protect(() => ignore(read_live_status(output, core~)), () => {
    ignore(call(attr(core, "stdin"), "close", []))
    ignore(call(core, "wait", []))
    ignore(call(attr(core, "stdout"), "close", []))
  })
  // Only a completed receipt reaches the logger. Its result is never
  // fed back to the session, including when the log cannot be written.
  write_joint_log(program, output) catch {
    _ => eprintln("E1 joint log unavailable for \{output}")
  }
  obj_none()
}

///|
fn write_joint_log(program : String, output : String) -> Unit raise {
  let path = dependency("pathlib")
  let receipt = call(path, "Path", [txt(output)])
  let markdown = call(dependency("subprocess"), "check_output", [
    sequence([txt(program), txt("joint-log"), call(receipt, "read_text", [])]),
  ])
  let log = call(path, "Path", [txt(output + ".joints.md")])
  ignore(call(log, "write_bytes", [markdown]))
}

///|
fn arm_read(core : V) -> V raise {
  let line = call(attr(core, "stdout"), "readline", [])
  ensure(truth(line), "ELF ended the opening exchange")
  call(dependency("json"), "loads", [line])
}

///|
fn arm_write(core : V, event : V) -> Unit raise {
  ignore(
    invoke(
      built("print"),
      [call(dependency("json"), "dumps", [event])],
      kw=fields([("file", attr(core, "stdin")), ("flush", flag(true))]),
    ),
  )
}

///|
// Receipt and reference are timed on the same monotonic clock on ELF.
fn exchange_arm_opening(
  core : V,
  stamp : V,
  received : V,
  motors : V,
) -> V raise {
  let input = arm_feedback(stamp, motors)
  arm_write(core, input)
  let reference = arm_read(core)
  let elapsed = op("sub", [
    call(dependency("time"), "monotonic_ns", []),
    received,
  ])
  arm_write(core, fields([("kind", txt("stop"))]))
  let end = arm_read(core)
  ensure(
    truth(op("eq", [get(end, txt("kind")), txt("release")])) &&
    truth(op("eq", [get(end, txt("reason")), txt("stopped")])),
    "ELF did not close its opening task",
  )
  arm_opening_result(input, reference, elapsed)
}

///|
fn prepare_arm_link(core : V) -> V raise {
  let start = call(dependency("time"), "monotonic_ns", [])
  arm_write(core, fields([("kind", txt("prepare"))]))
  ensure(
    truth(op("eq", [get(arm_read(core), txt("kind")), txt("prepared")])),
    "ELF not prepared to receive opening measurement",
  )
  op("sub", [call(dependency("time"), "monotonic_ns", []), start])
}

///|
fn await_arm_ready(core : V) -> Unit raise {
  let ready = arm_read(core)
  ensure(
    truth(op("eq", [get(ready, txt("kind")), txt("arm-ready")])),
    "expected ELF arm-return ready",
  )
}

///|
// This is a measurement receipt, never admission to a powered stage.
fn arm_opening_receipt(
  core : V,
  stamp : V,
  received : V,
  motors : V,
  prepare_ns : V,
  samples : V,
) -> V raise {
  let result = exchange_arm_opening(core, stamp, received, motors)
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
