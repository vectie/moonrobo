///|
fn read_pose_json(path : String) -> Json raise {
  let text = @fsx.read_file_to_string(path) catch {
    _ => fail("cannot read \{path}")
  }
  @json.parse(text) catch {
    _ => fail("invalid JSON in \{path}")
  }
}

///|
fn sdk_boundary_pose(
  root : String,
  reading_path : String,
  limits_path : String?,
) -> Unit {
  guard reading_path != "" else {
    println(
      "usage: sdk-boundary-pose <robobook-root> <reading-json> [limits-json]",
    )
    @env.exit(2)
  }
  guard load_or_print(root) is Some(book) else { @env.exit(2) }
  try {
    let frame = read_pose_json(reading_path)
    let limits = match limits_path {
      Some(path) => Some(read_pose_json(path))
      None => None
    }
    let report = @sdk_e1.boundary_pose_report(book.profile, frame, limits?)
    println(report.stringify(indent=2))
  } catch {
    error => {
      println("MoonRobo E1 boundary pose failed: \{error}")
      @env.exit(2)
    }
  }
}
