///|
using @bridge {
  type V,
  txt,
  int,
  real,
  obj_none,
  raw,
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
fn boot() -> Unit raise {
  @bridge.boot(
    @env.get_env_var("MOONROBO_E1_LIBPYTHON").unwrap_or("libpython3.10.so.1.0"),
    @env.get_env_var("MOONROBO_E1_PYTHON").unwrap_or(""),
  )
}

///|
fn deployment_file() -> V {
  txt(@env.get_env_var("MOONROBO_E1_DIR").unwrap_or(".") + "/entry")
}

///|
fn bind_method(receiver : V, name : String, handler : V) -> Unit raise {
  assign(
    receiver,
    name,
    call(dependency("types"), "MethodType", [handler, receiver]),
  )
}

///|
fn unpack(items : V, count : Int32) -> V raise {
  let values = invoke(built("tuple"), [items])
  ensure(
    truth(op("eq", [invoke(built("len"), [values]), int(count.to_int64())])),
    "unexpected field count",
  )
  values
}

///|
fn protect(body : () -> Unit raise, cleanup : () -> Unit raise) -> Unit raise {
  {
    errdefer cleanup()
    body()
  }
  cleanup()
}

///|
fn under(manager : V, body : (V) -> Unit raise) -> Unit raise {
  let item = call(manager, "__enter__", [])
  body(item) catch {
    @bridge.Dependency(err) as cause => {
      if truth(
          call(manager, "__exit__", [
            invoke(built("type"), [err]),
            err,
            obj_none(),
          ]),
        ) {
        return
      }
      raise cause
    }
    other => raise other
  }
  ignore(call(manager, "__exit__", [obj_none(), obj_none(), obj_none()]))
}
