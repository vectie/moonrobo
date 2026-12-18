///|
async test "MoonData pairs JPEG and observation at camera time, including gaps" {
  let root = @fs.tmpdir(prefix="moonrobo-d455-")
  defer @fs.rmdir(root, recursive=true)
  let media = "\{root}/media/imports"
  @fs.mkdir(media, recursive=true)
  let jpeg = b"\xff\xd8\x03\xff\xd9"
  let observations =
    #|{"sequence":1,"received_ms":1797585871030,"camera_ms":1797585871000,"gap":false,"pose":{"time_ms":1797585870992},"skew_ms":-8}
    #|{"sequence":2,"received_ms":1797585871109,"camera_ms":1797585871067,"gap":false,"pose":{"time_ms":1797585871070},"skew_ms":3}
    #|{"sequence":3,"received_ms":1797585871210,"camera_ms":1797585871200,"gap":true,"pose":null,"skew_ms":null}
  let rows = observations.split("\n").collect()
  for i, row in rows {
    @fs.write_file("\{media}/\{i + 1}.json", row)
    @fs.write_file("\{media}/\{i + 1}.jpg", jpeg)
  }
  finish_recording(root, rows.length(), 1797585870900L)
  let summary = @json.parse(@fs.read_file("\{root}/summary.json").text())
  assert_true(
    summary
    is {
      "frame_count": 3,
      "paired": 2,
      "unpaired": 1,
      "gaps": 1,
      "payload_count": 6,
      "camera_age_ms": { "p50": 30, "p95": 42, .. },
      "skew_ms": { "p50": -8, "p95": 3, .. },
      "abs_skew_ms": { "p50": 3, "p95": 8, .. },
      ..
    },
  )
  let catalog = @json.parse(
    @fs.read_file("\{root}/indexes/catalog.json").text(),
  )
  assert_true(catalog is { "entry_count": 10, .. })
  for ext in ["json", "jpg"] {
    let file = "\{root}/frames/e1-d455-1797585870900-3-\{ext}.json"
    let frame : @moondata_core.FrameRef = @json.from_json(
      @json.parse(@fs.read_file(file).text()),
    )
    assert_eq(frame.captured_at_ms, 1797585871200L)
    let payload = frame.payload_ref.unwrap()
    assert_eq(payload.uri, "moondata://media/imports/3.\{ext}")
    assert_eq(
      payload.checksum,
      @moondata_core.bytes_checksum(@fs.read_file("\{media}/3.\{ext}").binary()),
    )
  }
}

///|
test "nearest rank timing percentiles distinguish missing and zero skew" {
  assert_eq(timing_percentiles([]), Json::null())
  assert_true(timing_percentiles([0.0]) is { "p50": 0, "p95": 0, .. })
  assert_true(
    timing_percentiles(Array::makei(20, i => (20 - i).to_double()))
    is { "p50": 10, "p95": 19, .. },
  )
}
