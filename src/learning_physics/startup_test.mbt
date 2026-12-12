///|
test "external library selection is rejected before opening the scene" {
  try
    @learning_physics.Runtime::open("/nonexistent/library", "test.xml")
  catch {
    Invalid(message) => assert_true(message.contains("MoonPhys only"))
  } noraise {
    _ => fail("external simulator accepted")
  }
}
