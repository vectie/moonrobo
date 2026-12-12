///|
/// This command is intentionally never invoked by static migration checks.
async fn main {
  let args = @env.args()
  match args {
    [_, "list"] =>
      println(@differential.contract_inventory().stringify(indent=2))
    [_, "verify-capture", folder, source_root, sha, capture, output] =>
      println(
        Json(
          @differential.verify_capture(
            folder, source_root, sha, capture, output,
          ),
        ).stringify(indent=2),
      )
    _ =>
      fail(
        "usage: reference_differential list | verify-capture FIXTURE SOURCE_ROOT MANIFEST_SHA CAPTURE OUTPUT_JSON",
      )
  }
}
