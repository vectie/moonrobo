///|
const ReferenceBlockSamples : Int32 = 256

///|
#derive(Debug, ToJson, FromJson)
pub(all) struct BatchLimits {
  max_reference_frames : Int32
  max_tensor_values : Int64
}

///|
pub fn BatchLimits::default() -> BatchLimits {
  { max_reference_frames: 131072, max_tensor_values: 16777216L, }
}

///|
fn check_limits(
  limits : BatchLimits,
  frames : Int64,
  values : Int64,
) -> Unit raise {
  guard limits.max_reference_frames > 0 &&
    limits.max_tensor_values > 0L &&
    frames >= 0L &&
    frames <= limits.max_reference_frames.to_int64() &&
    values > 0L &&
    values <= limits.max_tensor_values &&
    values < 2147483648L else {
    fail("GPU batch exceeds declared reference/staging limits")
  }
}

///|
fn bounded_product(factors : Array[Int64], limit : Int64) -> Int64 raise {
  guard limit > 0L else { fail("positive batch bound required") }
  let mut result = 1L
  for factor in factors {
    guard factor > 0L && result <= limit / factor else {
      fail("GPU batch dimensions exceed declared memory bounds")
    }
    result *= factor
  }
  result
}
