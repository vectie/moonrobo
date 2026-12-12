///|
/// Read a unique value option, rejecting missing and ambiguous values.
pub fn option(arguments : Array[String], name : String) -> String? raise {
  let mut result = None
  for i, value in arguments {
    if value != name {
      continue
    }
    guard result is None &&
      i + 1 < arguments.length() &&
      !arguments[i + 1].has_prefix("--") else {
      fail("missing or repeated native option: " + name)
    }
    result = Some(arguments[i + 1])
  }
  result
}

///|
pub fn required(arguments : Array[String], name : String) -> String raise {
  guard option(arguments, name) is Some(value) else {
    fail("required native option: " + name)
  }
  value
}

///|
/// Engine selection is explicit and cannot resolve a shared library.
pub fn physics_engine(arguments : Array[String]) -> String raise {
  guard option(arguments, "--library").unwrap_or("moonphys") == "moonphys" else {
    fail("Only MoonPhys is supported")
  }
  "moonphys"
}

///|
/// Resolve a path as data, preserving explicit absolute paths.
pub fn repository_path(root : String, path : String) -> String {
  if path.has_prefix("/") {
    path
  } else {
    root + "/" + path
  }
}
