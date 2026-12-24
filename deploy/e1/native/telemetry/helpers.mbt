///|
using @bridge {
  type V,
  txt,
  int,
  real,
  obj_none,
  flag,
  truth,
  same,
  attr,
  assign,
  get,
  set,
  slice,
  sequence,
  tuple,
  dict,
  fields,
  invoke,
  call,
  dependency,
  built,
  op,
  iterator,
  step,
  callback,
  ensure,
}

///|
pub fn boot() -> Unit raise {
  @bridge.boot(
    @env.get_env_var("MOONROBO_E1_LIBPYTHON").unwrap_or("libpython3.10.so.1.0"),
    @env.get_env_var("MOONROBO_E1_PYTHON").unwrap_or(""),
  )
}

///|
pub fn deployment_file() -> V {
  txt(@env.get_env_var("MOONROBO_E1_DIR").unwrap_or(".") + "/entry")
}

///|
pub fn unpack(items : V, count : Int32) -> V raise {
  let values = invoke(built("tuple"), [items])
  ensure(
    truth(op("eq", [invoke(built("len"), [values]), int(count.to_int64())])),
    "unexpected field count",
  )
  values
}

///|
pub fn protect(
  body : () -> Unit raise,
  cleanup : () -> Unit raise,
) -> Unit raise {
  {
    errdefer cleanup()
    body()
  }
  cleanup()
}
