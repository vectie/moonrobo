///|
using @bridge {
  type V,
  txt,
  int,
  real,
  attr,
  get,
  fields,
  tuple,
  sequence,
  dependency,
  invoke,
  call,
  iterator,
  step,
  ensure,
}

///|
/// Reuse the pinned binding's own struct factory. Field order, type names
/// and sequence bounds contribute to the wire IDs checked before transport.
let schemas : Map[String, V] = Map([])

///|
fn schema(
  name : String,
  scope : String,
  attributes : Array[(String, V)],
) -> V raise {
  if schemas.get(name) is Some(cached) {
    return cached
  }
  let cls = call(dependency("cyclonedds.idl"), "make_idl_struct", [
    txt(name),
    txt(scope + "::" + name),
    fields(attributes),
  ])
  let finalized = call(dependency("cyclonedds.idl.annotations"), "final", [cls])
  schemas[name] = finalized
  finalized
}

///|
fn idl_motor_cmd() -> V raise {
  let t = dependency("cyclonedds.idl.types")
  let number = attr(t, "float64")
  schema("MotorCmd", "RobotMotorCmd", [
    ("pos", number),
    ("vel", number),
    ("tau", number),
    ("kp", number),
    ("kd", number),
    ("motor_id", attr(t, "uint16")),
  ])
}

///|
fn idl_control_cmd() -> V raise {
  let t = dependency("cyclonedds.idl.types")
  schema("ControlCmd", "RobotMotorCmd", [
    ("axes", get(attr(t, "array"), tuple([attr(t, "float64"), int(2L)]))),
    ("action", attr(t, "int32")),
  ])
}

///|
pub fn idl_motor_cmd_array() -> V raise {
  let t = dependency("cyclonedds.idl.types")
  schema("MotorCmdArray", "RobotMotorCmd", [
    ("motorcmds", get(attr(t, "sequence"), tuple([idl_motor_cmd(), int(24L)]))),
    ("controlcmd", idl_control_cmd()),
    ("timestamp", attr(t, "int64")),
  ])
}

///|
pub fn idl_set_mode() -> V raise {
  schema("SetMode", "RobotSetMode", [
    ("mode", attr(dependency("cyclonedds.idl.types"), "uint16")),
  ])
}

///|
pub fn verify_codec() -> V raise {
  for
    entry in [
      (idl_motor_cmd_array(), "00070000f2f315417f2fd893ffc1e75f2c4f08"),
      (idl_set_mode(), "00070000f2cc773776cccd5cf6f3ba76cf79c6"),
    ] {
    let id = call(attr(entry.0, "__idl__"), "get_type_id", [])
    let serialized = call(call(id, "serialize", []), "hex", [])
    ensure(
      @bridge.repr_value(serialized) == entry.1,
      "January wire type identifier changed",
    )
  }
  @bridge.obj_none()
}

///|
/// Construct the January motor packet used by the running sender and by
/// an offline encoder. The caller supplies all 24 ordered motor rows.
pub fn motor_frame(motors : V) -> V raise {
  let encoded = sequence([])
  let rows = iterator(motors)
  while step(rows) is Some(row) {
    ignore(call(encoded, "append", [invoke(idl_motor_cmd(), [], kw=row)]))
  }
  invoke(idl_motor_cmd_array(), [
    encoded,
    invoke(idl_control_cmd(), [sequence([real(0.0), real(0.0)]), int(11L)]),
    int(0L),
  ])
}
