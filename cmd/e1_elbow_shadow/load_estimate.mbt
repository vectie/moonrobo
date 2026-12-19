///|
/// Preserve the distinction between an effort observation and a motor
/// command. Slot 23 is a reserved record, even when it reports torque.
priv struct LoadReading {
  status : @ankle.Packet
  tau : Array[Double]
}

///|
fn load_reading(line : String) -> LoadReading raise {
  let raw = @json.parse(line)
  let status = status_packet(raw)
  guard raw is { "packet": { "tau": values, .. }, .. } else {
    fail("full status with reported torque required")
  }
  let tau : Array[Double] = @json.from_json(values)
  guard tau.length() == 24 else { fail("incomplete torque sample") }
  { status, tau, }
}

///|
fn middle(values : Array[Double]) -> Double {
  values.sort()
  let n = values.length()
  (values[(n - 1) / 2] + values[n / 2]) / 2
}

///|
/// Diagnostic only. Compare two interpretations of intermittent zeros
/// and keep the number of observations behind the conditional estimate.
/// The drift is a static spring approximation, not a dynamics rollout.
fn estimate_load(history : ArrayView[LoadReading]) -> Json raise {
  guard history.length() > 0 else { fail("missing pre-switch data") }
  let seed = history[history.length() - 1].status
  let hold = status_sample(seed).stand_candidate()
  let start = seed.source_ns - 1000000000L
  let mut first = 0
  while history[first].status.source_ns <= start {
    first += 1
  }
  let window = history[first:]
  for i in 1..<window.length() {
    let previous = window[i - 1].status
    let current = window[i].status
    guard current.source_ns > previous.source_ns &&
      current.seq == previous.seq + 1 else {
      fail("discontinuous load history")
    }
  }
  let rows : Array[Json] = []
  for slot in 0..<23 {
    let reported = []
    let nonzero = []
    let step = []
    let m = hold[slot]
    for sample in window {
      let p = sample.status
      guard p.error[slot] == 0 else { fail("motor error during observation") }
      let tau = sample.tau[slot]
      reported.push(tau)
      if tau != 0 {
        nonzero.push(tau)
        // Compare the measured state against the candidate anchored at
        // the last pose. Include measured speed in the damping term.
        step.push(modeled_effort(m, p.q[slot], p.qd[slot]) - tau)
      }
    }
    let conditional : Json = if nonzero.is_empty() {
      Json::null()
    } else {
      let load = middle(nonzero)
      {
        "median_nm": load,
        "median_effort_change_nm": middle(step),
        "static_shift_deg": -load / m.kp / @ankle.RAD,
      }
    }
    rows.push({
      "slot": Json(slot),
      "angle_deg": m.position / @ankle.RAD,
      "nonzero_samples": Json(nonzero.length()),
      "all_reports_median_nm": middle(reported),
      "nonzero_only": conditional,
    })
  }
  {
    "format": "moonrobo.e1-static-load-estimate.v1",
    "published": false,
    "power_qualified": false,
    "factory_command_identified": false,
    "sequence": Json(seed.seq),
    "source_ns": seed.source_ns.to_string(),
    "window_ms": 1000,
    "sample_span_ms": (seed.source_ns - window[0].status.source_ns).to_double() /
    1000000,
    "samples": Json(window.length()),
    "joints": Json(rows),
  }
}

///|
/// Stop decoding at the selected packet. Later observations are never
/// available to the estimator, even for a recorded powered trial.
async fn read_load_until(
  reader : &@io.Reader,
  seq : Int32,
) -> (Json, @ankle.Packet) {
  let mut history : Array[LoadReading] = []
  while reader.read_until("\n") is Some(line) {
    if line.trim().is_empty() {
      continue
    }
    let reading = load_reading(line)
    history.push(reading)
    if reading.status.seq == seq {
      return (estimate_load(history[:]), reading.status)
    }
    // Bound memory on long recordings. A gap before the observation
    // window has no bearing on the samples inside it.
    let start = reading.status.source_ns - 1000000000L
    if history[0].status.source_ns < start - 1000000000L {
      let mut first = 0
      while history[first].status.source_ns <= start {
        first += 1
      }
      history = history[first:].to_owned()
    }
  }
  fail("missing selected sequence")
}

///|
async fn review_load(recording : String, seq : Int32, output : String) -> Unit {
  let file = @fs.open(recording, mode=ReadOnly)
  defer file.close()
  let (report, _) = read_load_until(file, seq)
  @fs.write_file(output, report.stringify(indent=2), create_mode=CreateNew)
}
