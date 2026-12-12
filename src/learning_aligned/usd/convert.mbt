///|
pub async fn convert_usd(
  converter_library : String,
  source : String,
  output : String,
  self_collisions~ : Bool = true,
) -> Json {
  guard output.has_suffix(".usda") && !@fs.exists(output) else {
    fail("USD conversion needs a new explicit .usda destination")
  }
  let source_digest = @artifacts.sha256(@fs.read_file(source).binary())
  guard converter_library == "moonphys" else {
    fail("USD conversion requires a MoonPhys scene")
  }
  write_moonphys(source, source_digest, output, self_collisions)
}
