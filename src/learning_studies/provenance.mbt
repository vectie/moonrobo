///|
/// A teacher must identify its actual native implementation.
fn teacher_provider_source(teacher : Json) -> String raise {
  guard teacher is Object(fields) else { fail("teacher must be an object") }
  match fields.get("source_language") {
    Some(String("moonbit")) =>
      match fields.get("provider_source") {
        Some(String(source)) if source.has_suffix(".mbt") => source
        _ => fail("native teacher requires its actual .mbt provider_source")
      }
    _ => fail("unsupported teacher source language")
  }
}
