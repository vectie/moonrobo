///|
/// Only the standalone command initializes CPython. A failed external
/// operation is terminal and retains the original exception on stderr.
fn check(ok : Bool, reason : String) -> Unit {
  if !ok {
    if reason != "" {
      println(reason)
    }
    ffi_fail()
  }
}

///|
fn V::valid(self : V) -> V {
  check(ffi_valid(self), "")
  self
}

///|
fn library(name : String) -> V {
  ffi_import(@utf8.encode(name + "\u0000")).valid()
}

///|
fn nil() -> V {
  ffi_none()
}

///|
fn n(value : Int32) -> V {
  ffi_i64(value.to_int64())
}

///|
fn dbl(value : Double) -> V {
  ffi_f64(value)
}

///|
fn bit(value : Bool) -> V {
  ffi_bool(value)
}

///|
fn str(value : String) -> V {
  ffi_text(@utf8.encode(value))
}

///|
fn tuple(rows : Array[V]) -> V {
  ffi_seq(FixedArray::makei(rows.length(), i => rows[i]), true).valid()
}

///|
fn ls(rows : Array[V]) -> V {
  ffi_seq(FixedArray::makei(rows.length(), i => rows[i]), false).valid()
}

///|
fn slice(start : Int32?, stop : Int32?) -> V {
  ffi_slice(start.map(n).unwrap_or(nil()), stop.map(n).unwrap_or(nil()), nil()).valid()
}

///|
fn dict(items : Map[String, V]) -> V {
  let out = ffi_dict().valid()
  for key, value in items {
    out.put(str(key), value)
  }
  out
}

///|
fn V::a(self : V, name : String) -> V {
  ffi_attr(self, @utf8.encode(name + "\u0000")).valid()
}

///|
fn V::set(self : V, name : String, value : V) -> Unit {
  check(ffi_set_attr(self, @utf8.encode(name + "\u0000"), value) == 0, "")
}

///|
fn V::get(self : V, key : V) -> V {
  ffi_get(self, key).valid()
}

///|
fn V::k(self : V, key : String) -> V {
  self.get(str(key))
}

///|
fn V::at(self : V, index : Int32) -> V {
  self.get(n(index))
}

///|
fn V::put(self : V, key : V, value : V) -> Unit {
  check(ffi_put(self, key, value) == 0, "")
}

///|
fn V::text(self : V) -> String {
  @utf8.decode_lossy(ffi_str(self))
}

///|
fn V::int(self : V) -> Int32 {
  let wide = ffi_long(self)
  let x = wide.to_int()
  check(x.to_int64() == wide, "index out of range")
  x
}

///|
fn V::yes(self : V) -> Bool {
  let flag = ffi_truth(self)
  check(flag >= 0, "")
  flag != 0
}

///|
fn V::call(self : V, args : Array[V], kw~ : Map[String, V] = {}) -> V {
  ffi_call(self, tuple(args), if kw.is_empty() { nil() } else { dict(kw) }).valid()
}

///|
fn V::m(
  self : V,
  name : String,
  args : Array[V],
  kw~ : Map[String, V] = {},
) -> V {
  self.a(name).call(args, kw~)
}

///|
fn V::z(self : V, name : String) -> V {
  self.m(name, [])
}

///|
fn V::run(
  self : V,
  name : String,
  args : Array[V],
  kw~ : Map[String, V] = {},
) -> Unit {
  ignore(self.m(name, args, kw~))
}

///|
fn V::len(self : V) -> Int32 {
  self.z("__len__").int()
}

///|
fn V::array(self : V) -> Array[V] {
  let values = lib("builtins", "list").call([self])
  Array::makei(values.len(), i => values.at(i))
}

///|
impl Div for V with fn div(left, right) {
  lib("operator", "truediv").call([left, right])
}

///|
fn lib(name : String, item : String) -> V {
  library(name).a(item)
}

///|
fn torch(item : String) -> V {
  lib("torch", item)
}

///|
fn callback(f : (V) -> V) -> V {
  ffi_callback(fn(cb, args, kwargs) { cb(args, kwargs) }, fn(args, _) {
    f(args)
  }).valid()
}

///|
fn enter(context : V) -> V {
  context.z("__enter__")
}

///|
fn leave(context : V) -> Unit {
  context.run("__exit__", [nil(), nil(), nil()])
}

///|
fn path_of(value : String) -> V {
  lib("pathlib", "Path").call([str(value)])
}

///|
fn V::file(self : V, name : String) -> V {
  self / str(name)
}

///|
fn V::json(self : V) -> V {
  lib("json", "loads").call([self.z("read_text")])
}

///|
fn full(v : V) -> V {
  lib("builtins", "list").call([v])
}
