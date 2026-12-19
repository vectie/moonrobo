///|
/// Report measured displacement and ongoing motion separately. There is
/// no target, stage receipt or position threshold in this status reader.
priv struct SupportObserver {
  origin : @ankle.Packet
  window : Array[@ankle.Packet]
  mut previous : Array[Double]?
  mut window_index : Int64
}

///|
fn SupportObserver::new(first : @ankle.Packet) -> SupportObserver {
  { origin: first, window: [first], previous: None, window_index: 0L, }
}

///|
/// Nonoverlapping 100 ms windows on the robot clock. Keep the raw span
/// alongside the median so isolated ankle excursions remain visible.
fn SupportObserver::observe(self : SupportObserver, p : @ankle.Packet) -> Json? {
  let index = (p.source_ns - self.origin.source_ns) / 100000000L
  if index == self.window_index {
    self.window.push(p)
    return None
  }
  let data = self.window
  let center = Array::makei(23, i => middle(data.map(packet => packet.q[i])))
  let joints : Array[Json] = center.mapi((i, angle) => {
    let mut lo = angle
    let mut hi = angle
    let mut errors = 0
    for packet in data {
      lo = lo.min(packet.q[i])
      hi = hi.max(packet.q[i])
      if packet.error[i] != 0 {
        errors += 1
      }
    }
    {
      "slot": Json(i),
      "median_deg": angle / @ankle.RAD,
      "offset_deg": (angle - self.origin.q[i]) / @ankle.RAD,
      "change_deg": match self.previous {
        Some(last) => Json((angle - last[i]) / @ankle.RAD)
        None => Json::null()
      },
      "median_speed_deg_s": middle(data.map(packet => packet.qd[i].abs())) /
      @ankle.RAD,
      "raw_span_deg": (hi - lo) / @ankle.RAD,
      "motor_error_samples": Json(errors),
    }
  })
  let result : Json = {
    "kind": "support-observation",
    "published": false,
    "origin_seq": Json(self.origin.seq),
    "elapsed_ms": Json((self.window_index + 1L).to_double() * 100),
    "first_seq": Json(data[0].seq),
    "last_seq": Json(data.last().unwrap().seq),
    "last_source_ns": data.last().unwrap().source_ns.to_string(),
    "samples": Json(data.length()),
    "joints": Json(joints),
  }
  self.previous = if index == self.window_index + 1L {
    Some(center)
  } else {
    None
  }
  self.window_index = index
  data.clear()
  data.push(p)
  Some(result)
}

///|
async fn observe_support() -> Unit {
  let reader : &@io.Reader = @stdio.stdin
  let writer : &@io.Writer = @stdio.stdout
  let observer = SupportObserver::new(read_status())
  while reader.read_until("\n") is Some(line) {
    if observer.observe(parse_status_line(line)) is Some(report) {
      writer.write(report.stringify() + "\n")
    }
  }
}
