///|
// Offsets are added to remote wall time to obtain relay time.
#derive(ToJson)
priv struct Clock {
  offset_ms : Int32
  rtt_ms : Int32
}

///|
priv struct Picture {
  sequence : Int32
  pts_us : Int64
  depth_us : Int64?
  received_ms : Int64
  jpeg : Bytes
}

///|
#derive(FromJson)
priv struct Status {
  source_ns : String
  names : Array[String]
  q : Array[Double]
  ori : Array[Double]
}

///|
#derive(FromJson)
priv struct Mirror {
  mirror_ms : Double
  status : Status
}

///|
priv struct Sample {
  raw : Mirror
  received_ms : Int64
  time_ms : Int64
  source_offset_ms : Int64
}

///|
priv struct Timeline {
  elf : Clock
  atlas : Clock
  poses : @deque.Deque[Sample]
  mut previous_us : Int64
  mut reset : Bool
}

///|
fn Timeline::new(elf : Clock, atlas : Clock) -> Timeline {
  { elf, atlas, poses: @deque.Deque([]), previous_us: 0L, reset: false, }
}

///|
// Anchor the independent DDS clock to the atomic mirror commit. Use
// the lowest observed delay in the recent window to discount write jitter.
fn Timeline::observe(
  self : Timeline,
  raw : Mirror,
  received_ms : Int64,
) -> Unit raise {
  let source_ms = @string.parse_int64(raw.status.source_ns) / 1000000L
  let mirrored = raw.mirror_ms.to_int64()
  let offset = mirrored - source_ms
  if self.poses.back() is Some(last) {
    if last.raw.status.source_ns == raw.status.source_ns {
      return
    }
    // A late mirror commit increases the apparent offset. Keep mapping
    // that sample by its DDS time instead of making it look fresh. Compare
    // recovery against the established clock, not the late commit.
    let previous_source = last.raw.mirror_ms.to_int64() - last.source_offset_ms
    let anchor = last.time_ms -
      previous_source -
      self.atlas.offset_ms.to_int64()
    if source_ms < previous_source ||
      anchor - offset > 100L ||
      mirrored < last.raw.mirror_ms.to_int64() {
      self.poses.clear()
      self.reset = true
    }
  }
  if self.poses.length() == 32 {
    ignore(self.poses.pop_front())
  }
  let mut best = offset
  for sample in self.poses {
    best = best.min(sample.source_offset_ms)
  }
  self.poses.push_back({
    raw,
    received_ms,
    source_offset_ms: offset,
    time_ms: source_ms + best + self.atlas.offset_ms.to_int64(),
  })
}

///|
fn Timeline::camera_time(self : Timeline, frame : Picture) -> Int64 {
  frame.pts_us / 1000L + self.elf.offset_ms.to_int64()
}

///|
// Allow one mirror interval (~85 ms) plus the observed return trip.
// Include transit time in that budget. A late image or a stalled mirror
// should not start another full wait after arrival.
fn Timeline::ready(self : Timeline, frame : Picture, now_ms : Int64) -> Bool {
  let camera_ms = self.camera_time(frame)
  now_ms - camera_ms >= 135L ||
  now_ms - frame.received_ms >= 100L ||
  (self.poses.back() is Some(last) && last.time_ms >= camera_ms)
}

///|
fn Timeline::pair(
  self : Timeline,
  frame : Picture,
  paired_ms~ : Int64 = now(),
) -> Json {
  let camera_ms = self.camera_time(frame)
  let elapsed = frame.pts_us - self.previous_us
  let jump = self.previous_us != 0L && (elapsed <= 0L || elapsed > 250000L)
  let dropped = self.previous_us != 0L && elapsed > 50000L
  self.previous_us = frame.pts_us
  let mut closest = None
  let mut skew = 0L
  // A full 80 ms mirror interval away is no longer a nearby observation.
  if !jump && !self.reset {
    for sample in self.poses {
      let delta = sample.time_ms - camera_ms
      if delta.abs() < 80L && (closest is None || delta.abs() < skew.abs()) {
        closest = Some(sample)
        skew = delta
      }
    }
  }
  self.reset = false
  let pose : Json = match closest {
    None => Json::null()
    Some(sample) => {
      let status = sample.raw.status
      {
        "source_ns": Json(status.source_ns),
        "mirror_ms": Json(sample.raw.mirror_ms),
        "received_ms": Json(sample.received_ms.to_double()),
        "time_ms": Json(sample.time_ms.to_double()),
        "names": Json(status.names),
        "q": Json(status.q),
        "ori": Json(status.ori),
      }
    }
  }
  let payload : Json = {
    "sequence": Json(frame.sequence),
    "camera_us": Json(frame.pts_us.to_string()),
    "camera_ms": Json(camera_ms.to_double()),
    "received_ms": Json(frame.received_ms.to_double()),
    "paired_ms": Json(paired_ms.to_double()),
    "clock": {
      "elf_to_relay": Json(self.elf),
      "atlas_to_relay": Json(self.atlas),
      "dds_to_atlas": "minimum recent mirror_ms minus source_ms",
    },
    "gap": Json(dropped || closest is None),
    "pose": pose,
    "skew_ms": if closest is None {
      Json::null()
    } else {
      Json(skew.to_int())
    },
  }
  if frame.depth_us is Some(stamp) && payload is Object(fields) {
    fields["depth_us"] = Json(stamp.to_string())
  }
  payload
}
