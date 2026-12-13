///|
/// Milliseconds cross the JS boundary as BigInt. Never coerce timestamps to
/// Double before subtracting them or comparing neighboring samples.
fn exact_integer(value : V) -> Bool {
  !value.is_number() &&
  exists(value) &&
  same(prop(value, "constructor"), global_value("BigInt"))
}

///|
fn exact(value : V) -> Int64 {
  value.cast()
}

///|
/// The compiler stores signed Int64 values as a 64-bit pattern. Restore
/// the signed host representation when passing a difference back to JS.
fn signed(value : Int64) -> V {
  call(global_value("BigInt"), "asIntN", [v(64), v(value)])
}

///|
/// Reject arbitrarily long decimal inputs before truncation to 64 bits.
pub fn exceeds(bound : V, input : V) -> Bool {
  !same(input, signed(exact(input))) || exact(bound) < exact(input)
}

///|
pub fn add_sample(a : V, b : V) -> V {
  if a.is_string() || b.is_string() {
    return v(string(a) + string(b))
  }
  if exact_integer(a) {
    return signed(exact(a) + exact(b))
  }
  v(number(a) + number(b))
}

///|
pub fn subtract_sample(a : V, b : V) -> V {
  if exact_integer(a) {
    return signed(exact(a) - exact(b))
  }
  v(number(a) - number(b))
}

///|
pub fn multiply_sample(a : V, b : V) -> V {
  if exact_integer(a) {
    return signed(exact(a) * exact(b))
  }
  v(number(a) * number(b))
}

///|
pub fn before(a : V, b : V) -> Bool {
  if exact_integer(a) {
    return exact(a) < exact(b)
  }
  if a.is_string() && b.is_string() {
    return string(a) < string(b)
  }
  number(a) < number(b)
}

///|
pub fn through(a : V, b : V) -> Bool {
  if exact_integer(a) {
    return exact(a) <= exact(b)
  }
  if a.is_string() && b.is_string() {
    return string(a) <= string(b)
  }
  number(a) <= number(b)
}
