///|
pub(all) suberror Dependency {
  Dependency(V)
}

///|
pub fn boot(path : String, program : String) -> Unit raise {
  guard ffi_init(@utf8.encode(path), @utf8.encode(program)) else {
    fail("Install the CPython shared runtime matching the deployment bindings.")
  }
}

///|
fn checked(x : V) -> V raise Dependency {
  guard ffi_valid(x) else { raise Dependency(ffi_exception()) }
  x
}

///|
fn checked_rc(code : Int32) -> Unit raise Dependency {
  if code < 0 {
    raise Dependency(ffi_exception())
  }
}

///|
pub fn obj_none() -> V {
  ffi_none()
}

///|
pub fn txt(s : String) -> V {
  ffi_text(@utf8.encode(s))
}

///|
pub fn raw(s : Bytes) -> V {
  ffi_bytes(s)
}

///|
pub fn int(n : Int64) -> V {
  ffi_i64(n)
}

///|
pub fn real(n : Double) -> V {
  ffi_f64(n)
}

///|
pub fn flag(b : Bool) -> V {
  ffi_bool(b)
}

///|
pub fn repr_value(x : V) -> String {
  @utf8.decode_lossy(ffi_str(x))
}

///|
pub fn same(x : V, y : V) -> Bool {
  ffi_same(x, y)
}

///|
pub fn truth(x : V) -> Bool raise Dependency {
  let rc = ffi_truth(x)
  checked_rc(rc)
  rc != 0
}

///|
pub fn attr(item : V, key : String) -> V raise Dependency {
  checked(ffi_attr(item, @utf8.encode(key)))
}

///|
pub fn assign(item : V, key : String, val : V) -> Unit raise Dependency {
  checked_rc(ffi_set_attr(item, @utf8.encode(key), val))
}

///|
pub fn get(item : V, key : V) -> V raise Dependency {
  checked(ffi_get(item, key))
}

///|
pub fn set(item : V, key : V, val : V) -> Unit raise Dependency {
  checked_rc(ffi_put(item, key, val))
}

///|
pub fn slice(start : V, stop : V, step : V) -> V raise Dependency {
  checked(ffi_slice(start, stop, step))
}

///|
pub fn sequence(items : FixedArray[V]) -> V raise Dependency {
  checked(ffi_seq(items, false))
}

///|
pub fn tuple(items : FixedArray[V]) -> V raise Dependency {
  checked(ffi_seq(items, true))
}

///|
pub fn dict(pairs : Array[(V, V)]) -> V raise Dependency {
  let output = checked(ffi_dict())
  for pair in pairs {
    set(output, pair.0, pair.1)
  }
  output
}

///|
pub fn fields(pairs : Array[(String, V)]) -> V raise Dependency {
  let output = checked(ffi_dict())
  for pair in pairs {
    set(output, txt(pair.0), pair.1)
  }
  output
}

///|
pub fn invoke(f : V, args : FixedArray[V], kw? : V) -> V raise Dependency {
  checked(ffi_call(f, tuple(args), kw.unwrap_or(obj_none())))
}

///|
pub fn call(
  x : V,
  key : String,
  args : FixedArray[V],
  kw? : V,
) -> V raise Dependency {
  invoke(attr(x, key), args, kw?)
}

///|
let imports : Map[String, V] = Map([])

///|
pub fn dependency(name : String) -> V raise Dependency {
  if imports.get(name) is Some(found) {
    return found
  }
  let item = checked(ffi_import(@utf8.encode(name)))
  imports[name] = item
  item
}

///|
pub fn built(name : String) -> V raise Dependency {
  attr(dependency("builtins"), name)
}

///|
pub fn op(name : String, args : FixedArray[V]) -> V raise Dependency {
  call(dependency("operator"), name, args)
}

///|
pub fn iterator(items : V) -> V raise Dependency {
  checked(ffi_iter(items))
}

///|
pub fn step(iterator : V) -> V? raise Dependency {
  let item = ffi_next(iterator)
  if ffi_valid(item) {
    return Some(item)
  }
  if ffi_error_pending() {
    raise Dependency(ffi_exception())
  }
  None
}

///|
pub fn callback(f : (V, V) -> V raise) -> V raise Dependency {
  let handler = (args, kw) => {
    f(args, kw) catch {
      Dependency(cause) => ffi_propagate(cause)
      _ => ffi_propagate(obj_none())
    }
  }
  checked(ffi_callback(fn(cb, args, kw) { cb(args, kw) }, handler))
}

///|
pub fn report(exc : V) -> Unit {
  ffi_print_exception(exc)
}

///|
pub fn ensure(ok : Bool, message : String) -> Unit raise Dependency {
  if !ok {
    raise Dependency(invoke(built("AssertionError"), [txt(message)]))
  }
}

///|
pub fn verify(value : V, message : String) -> Unit raise Dependency {
  ensure(truth(value), message)
}

///|
pub fn decode(err : Error) -> V raise {
  match err {
    Dependency(e) => e
    _ => raise err
  }
}
