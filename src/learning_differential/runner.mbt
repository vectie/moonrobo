///|
#derive(ToJson, FromJson, Debug)
pub(all) struct CandidateManifest {
  format : String
  fixture_sha256 : String
  input_sha256 : String
  candidate_sources : Map[String, FileIdentity]
  output : FileIdentity
  implementation_backend : String
}

///|
pub fn contract_inventory() -> Json {
  Json(
    contracts().map(item => {
      (
        {
          "case_id": item.id,
          "original_method": item.original_method,
          "required_outputs": item.required,
          "native_fixed_runner": false,
          "execution_status": "not-run",
          "upstream_fixture_status": "not-generated",
        } : Json)
    }),
  )
}

///|
pub async fn verify_capture(
  folder : String,
  source_root : String,
  fixture_sha256 : String,
  capture_folder : String,
  output_path : String,
) -> Verification {
  let fixture = load_fixture(folder, source_root, fixture_sha256)
  let capture : CandidateManifest = @json.from_json(
    @artifacts.load_json(capture_folder + "/capture.json"),
  )
  guard capture.format == "moonrobo.smc-differential.candidate.v1" &&
    capture.fixture_sha256 == fixture_sha256 &&
    capture.input_sha256 == fixture.manifest.input.sha256 &&
    Json(capture.candidate_sources) == Json(fixture.manifest.candidate_sources) else {
    fail("candidate is not bound to the complete fixture/source/input identity")
  }
  guard [
    "moonbit-float64", "cpu-batch-adapter-contract-fixture", "actual-isaaclab3-newton",
  ].contains(capture.implementation_backend) else {
    fail("candidate backend must be explicit and recognized")
  }
  if !fixture.manifest.case_id.has_prefix("isaac.") {
    guard capture.implementation_backend == "moonbit-float64" else {
      fail(
        "non-Isaac contract cannot be satisfied by simulator/protocol capture",
      )
    }
  }
  for _, identity in capture.candidate_sources {
    ignore(verify_file(source_root, identity))
  }
  let actual = @artifacts.decode_npz(
    verify_file(capture_folder, capture.output),
  )
  let result = compare_fixture(fixture, actual, capture.output.sha256)
  ignore(@artifacts.save_json(output_path, Json(result)))
  result
}
