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
fn sdk_pose_file(
  command : String,
  root : String,
  reading_path : String,
  limits_path : String?,
) -> Unit {
  let returning = command == "sdk-shoulder-return"
  guard reading_path != "" && (!returning || limits_path is None) else {
    let options = if returning { "" } else { " [limits-json]" }
    println("usage: \{command} <robobook-root> <reading-json>\{options}")
    @env.exit(2)
  }
  guard load_or_print(root) is Some(book) else { @env.exit(2) }
  try {
    let frame = read_pose_json(reading_path)
    if returning {
      println(
        @sdk_e1.shoulder_return_trajectory(book.profile, frame).stringify(),
      )
      return
    }
    let limits = match limits_path {
      Some(path) => Some(read_pose_json(path))
      None => None
    }
    let report = @sdk_e1.boundary_pose_report(book.profile, frame, limits?)
    println(report.stringify(indent=2))
  } catch {
    error => {
      println("MoonRobo \{command} failed: \{error}")
      @env.exit(2)
    }
  }
}
