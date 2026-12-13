///|
/// When a host API supplies the receiver or a variable number of arguments,
/// preserve both without relying on the compiler's internal function shape.
fn callback(f : V, arguments : (V, V) -> FixedArray[V]) -> V {
  let handler = (_ : V, receiver : V, args : V) => {
    invoke(f, arguments(receiver, args))
  }
  make(global_value("Proxy"), [f, obj([("apply", v(handler))])])
}

///|
pub fn bound_method(f : V) -> V {
  callback(f, (receiver, args) => {
    call(sequence([receiver]), "concat", [args]).cast()
  })
}

///|
pub fn collect_args(f : V) -> V {
  callback(f, (_, args) => [args])
}

///|
pub fn method_args(f : V) -> V {
  callback(f, (receiver, args) => [receiver, args])
}

///|
pub fn method_tail(f : V) -> V {
  callback(f, (receiver, args) => {
    [receiver, prop(args, "0"), call(args, "slice", [v(1)])]
  })
}
