///|
/// Compare a repeated hold with one archived run. Retain the observed
/// shift separately from the static estimate so a repeat can score both.
priv struct HoldHistory {
  sequence : Int32
  before : Array[Json]
  offset_deg : Array[Double]
}

///|
async fn read_hold_history(path : String, seq : Int32) -> HoldHistory {
  let file = @fs.open(path, mode=ReadOnly)
  defer file.close()
  let reader : &@io.Reader = file
  let (load, seed) = read_load_until(reader, seq)
  guard load is { "joints": Array(before), .. } else { fail("missing loads") }
  let observer = SupportObserver::new(seed)
  while reader.read_until("\n") is Some(line) {
    let packet = parse_status_line(line)
    if observer.observe(packet)
      is Some({ "elapsed_ms": Number(1000, ..), "joints": Array(joints), .. }) {
      let offset_deg = joints.map(joint => {
        guard joint is { "offset_deg": Number(angle, ..), .. } else {
          fail("missing measured offset")
        }
        angle
      })
      return { sequence: seq, before, offset_deg, }
    }
    if packet.source_ns - seed.source_ns >= 1000000000L {
      break
    }
  }
  fail("missing 900–1000 ms hold observation")
}

///|
fn HoldHistory::compare(self : HoldHistory, current : Json) -> Json raise {
  guard current is Object(report) && current is { "joints": Array(joints), .. } else {
    fail("missing estimate")
  }
  let rows = joints.mapi((slot, joint) => {
    let old = self.before[slot]
    let measured = self.offset_deg[slot]
    // Test whether the historical error in the static model repeats.
    // Never replace missing torque with zero or emit a position target.
    let estimate : Json = match (old, joint) {
      (
        { "nonzero_only": { "static_shift_deg": Number(a, ..), .. }, .. },
        { "nonzero_only": { "static_shift_deg": Number(b, ..), .. }, .. },
      ) => Json(measured + (b - a))
      _ => Json::null()
    }
    {
      "slot": Json(slot),
      "prior": old,
      "current": joint,
      "prior_offset_deg": Json(measured),
      "load_adjusted_prediction_deg": estimate,
    }
  })
  let result = report.copy()
  result["format"] = "moonrobo.e1-load-comparison.v1"
  result["prior_sequence"] = Json(self.sequence)
  result["prior_window_ms"] = [900, 1000]
  result["joints"] = Json(rows)
  Json::object(result)
}

///|
/// Each report uses only packets from the preceding robot-clock second.
/// The packet closing the window belongs to the next observation.
async fn compare_load_stream(
  path : String,
  seq : Int32,
  selected : Int32?,
) -> Unit {
  let baseline = read_hold_history(path, seq)
  let reader : &@io.Reader = @stdio.stdin
  let writer : &@io.Writer = @stdio.stdout
  // For a recorded trial stop exactly at the second planner's seed.
  // Live window boundaries need not line up with the first command.
  if selected is Some(stop) {
    let (load, _) = read_load_until(reader, stop)
    writer.write(baseline.compare(load).stringify() + "\n")
    return
  }
  let window : Array[LoadReading] = []
  while reader.read_until("\n") is Some(line) {
    let sample = load_reading(line)
    if !window.is_empty() &&
      sample.status.source_ns - window[0].status.source_ns >= 1000000000L {
      let report = baseline.compare(estimate_load(window[:]))
      writer.write(report.stringify() + "\n")
      window.clear()
    }
    window.push(sample)
  }
}
