///|
fn run() -> Unit raise {
  let (model_path, request_path, study_path) = match @env.args()[1:] {
    [model, request] => (model, request, None)
    [model, request, study] => (model, request, Some(study))
    _ =>
      fail(
        "Usage: moon run --target native cmd/urdf_clearance -- <robot.urdf> <clearance.json> [<wrist-study.json>]",
      )
  }
  let model = @urdf.parse(@fs.read_file_to_string(model_path))
  let request : @urdf_viewport.ClearanceRequest = @json.from_json(
    @json.parse(@fs.read_file_to_string(request_path)),
  )
  let result = match study_path {
    None => ToJson::to_json(@urdf_viewport.inspect_clearance(model, request))
    Some(path) => {
      let study : @urdf_viewport.WristStudyInput = @json.from_json(
        @json.parse(@fs.read_file_to_string(path)),
      )
      ToJson::to_json(@urdf_viewport.inspect_wrist_study(model, request, study))
    }
  }
  println(result.stringify())
}

///|
fn main {
  run() catch {
    error => {
      let failure : Json = { "error": error.to_string() }
      println(failure.stringify())
      @env.exit(1)
    }
  }
}
