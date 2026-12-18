///|
// The viewer uses JSON numbers for epoch milliseconds. Leave full precision
// source timestamps in the original observation payload.
#derive(FromJson)
priv struct RecordedTiming {
  received_ms : Double
  camera_ms : Double
  skew_ms : Json
  gap : Bool
}

///|
// Nearest rank. No matches means no skew measurement.
fn timing_percentiles(samples : Array[Double]) -> Json {
  let n = samples.length()
  if n == 0 {
    return Json::null()
  }
  samples.sort()
  {
    "p50": Json(samples[(n - 1) / 2]),
    "p95": Json(samples[(95 * n - 1) / 100]),
  }
}

///|
async fn finish_recording(
  directory : String,
  count : Int32,
  start_ms : Int64,
) -> Unit {
  let session = "e1-d455-\{start_ms}"
  let frames = []
  let ages = []
  let skews = []
  let mut gaps = 0
  let mut stop_ms = start_ms
  for index in 1..<=count {
    let base = "media/imports/\{index}"
    let metadata = @fs.read_file("\{directory}/\{base}.json")
    let timing : RecordedTiming = @json.from_json(@json.parse(metadata.text()))
    stop_ms = timing.received_ms.to_int64()
    ages.push(timing.received_ms - timing.camera_ms)
    if timing.skew_ms is Number(skew, ..) {
      skews.push(skew)
    }
    if timing.gap {
      gaps += 1
    }
    // A MoonData frame has one payload. Keep each observation and its JPEG
    // adjacent at the same camera time without copying either into a blob.
    let jpeg = @fs.read_file("\{directory}/\{base}.jpg").binary()
    for
      (ext, kind, mime, data) in [
        ("json", "telemetry-frame", "application/json", metadata.binary()),
        ("jpg", "camera-frame", "image/jpeg", jpeg),
      ] {
      frames.push(
        @moondata_ingest.frame_input(
          "\{session}-\{index}-\{ext}",
          timing.camera_ms.to_int64(),
          @moondata_core.moondata_uri("\{base}.\{ext}"),
          payload_kind=kind,
          content_type=mime,
          byte_count=data.length().to_int64(),
          checksum=@moondata_core.bytes_checksum(data),
        ),
      )
    }
  }
  let registration : @moondata_ingest.CaptureRegistrationRequest = {
    source_id: "src-\{session}",
    capture_id: "cap-\{session}",
    dataset_id: "ds-\{session}",
    episode_id: "ep-\{session}",
    robot_id: "noetix-e1-lab-01",
    bridge_id: "sdk-e1",
    session_id: session,
    source_kind: "sidecar-observation",
    dataset_kind: "canonical",
    source_label: "Noetix E1 D455 and joint telemetry",
    origin_uri: "sidecar://noetix-e1-lab-01/\{session}",
    status: "stopped",
    started_at_ms: start_ms,
    stopped_at_ms: Some(stop_ms),
    receipt_ids: [],
    frames,
  }
  let request = @moondata_capture.stored_capture_registration_request(
    directory,
    registration,
    generated_at_ms=now(),
  )
  let stored = match @moondata_capture.register_stored_capture(request) {
    Ok(result) => result
    Err(error) => fail("\{error.path}: \{error.message}")
  }
  let summary : Json = {
    "capture_id": Json(stored.capture_id),
    "dataset_id": Json(stored.dataset_id),
    "payload_count": Json(stored.frame_count),
    "frame_count": Json(count),
    "paired": Json(skews.length()),
    "unpaired": Json(count - skews.length()),
    "gaps": Json(gaps),
    "camera_age_ms": timing_percentiles(ages),
    "skew_ms": timing_percentiles(skews),
    "abs_skew_ms": timing_percentiles(skews.map(skew => skew.abs())),
  }
  @fs.write_file("\{directory}/summary.json", summary.stringify(indent=2))
}
