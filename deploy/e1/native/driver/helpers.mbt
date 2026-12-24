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
using @telemetry {unpack, protect}

///|
using @wire {idl_motor_cmd_array, idl_set_mode, verify_codec}

///|
fn bind_method(receiver : V, name : String, handler : V) -> Unit raise {
  assign(
    receiver,
    name,
    call(dependency("types"), "MethodType", [handler, receiver]),
  )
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
