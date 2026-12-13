///|
async fn csv_rows(path : String) -> Int64 {
  let file = @fs.open(path, mode=ReadOnly)
  defer file.close()
  let size = file.size()
  let mut rows = 0L
  let mut newline = true
  for offset = 0L; offset < size; {
    let count = (size - offset).min(4194304L)
    let bytes = file.read_exactly_at(count.to_int(), position=offset)
    for byte in bytes {
      newline = byte == b'\n'
      if newline {
        rows += 1L
      }
    }
    continue offset + count
  }
  guard file.size() == size else {
    fail("motion file changed during preflight")
  }
  if newline {
    rows
  } else {
    rows + 1L
  }
}

///|
fn resampled_frames(n : Int64, fps : Double) -> Int64 raise {
  guard n >= 2L && fps > 0.0 && fps.is_finite() else {
    fail("motion clips need at least two rows and finite positive FPS")
  }
  let frames = @math.floor((n - 1L).to_double() / fps / 0.02) + 1.0
  guard frames <= 9007199254740991.0 else {
    fail("resampling exceeds exact range")
  }
  frames.to_int64()
}

///|
/// Count rows directly, ignoring any unverified catalog frame counts.
pub async fn motion_size(
  motion_dir : String,
  manifest_path? : String,
) -> MotionSize {
  let files = []
  let mut fps = 30.0
  match manifest_path {
    None =>
      for name in @fs.readdir(motion_dir, sort=true) {
        if name.has_suffix(".csv") {
          files.push(motion_dir + "/" + name)
        }
      }
    Some(path) => {
      guard @json.parse(@fs.read_file(path).text())
        is {
          "format": String("moonrobo.aligned-motion-catalog.v1"),
          "source_fps": source,
          "clips": Array(clips),
          "splits": { "train": Array(train), .. },
          ..
        } else {
        fail("unsupported motion manifest")
      }
      fps = match source {
        Number(n, ..) => n
        String(v) => @string.parse_double(v)
        _ => fail("invalid source_fps")
      }
      let paths = Map([])
      let root = match path.rev_find("/") {
        Some(i) => path[:i + 1].to_owned()
        None => ""
      }
      for clip in clips {
        guard clip is { "id": id, "path": String(name), .. } else {
          fail("invalid motion clip")
        }
        paths[id.stringify()] = if name.has_prefix("/") {
          name
        } else {
          root + name
        }
      }
      for id in train {
        guard paths.get(id.stringify()) is Some(name) else {
          fail("training clip absent from catalog")
        }
        files.push(name)
      }
    }
  }
  guard !files.is_empty() else {
    fail("no G1 CSV motion clips available for memory preflight")
  }
  let mut total = 0L
  let mut samples = 0L
  let mut largest = 0L
  for file in files {
    let rows = csv_rows(file)
    total = plus(total, rows)
    samples = plus(samples, resampled_frames(rows, fps))
    largest = largest.max(rows)
  }
  {
    source_frames: total,
    resampled_frames: samples,
    largest_source_clip: largest,
    clips: files.length(),
  }
}

///|
fn available_kb(text : String) -> Int64? raise {
  for line in text.split("\n") {
    if line.has_prefix("MemAvailable:") {
      let parts = line.split(" ").filter(p => !p.is_empty()).to_array()
      guard parts is [_, value, "kB"] else {
        fail("invalid MemAvailable units")
      }
      return Some(mul(@string.parse_int64(value), 1024L))
    }
  }
  None
}

///|
pub async fn host_available_memory_bytes() -> Int64? {
  if !@fs.exists("/proc/meminfo") {
    return None
  }
  guard available_kb(@fs.read_file("/proc/meminfo").text()) is Some(host) else {
    return None
  }
  let root = "/sys/fs/cgroup/"
  for
    (limit, usage, v1) in [
      ("memory.max", "memory.current", false),
      ("memory/memory.limit_in_bytes", "memory/memory.usage_in_bytes", true),
    ] {
    if @fs.exists(root + limit) && @fs.exists(root + usage) {
      let raw = @fs.read_file(root + limit).text().trim()
      if raw == "max" {
        return Some(host)
      }
      let cap = @string.parse_int64(raw)
      if v1 && cap >= 1152921504606846976L {
        return Some(host)
      }
      let used = @string.parse_int64(@fs.read_file(root + usage).text().trim())
      guard cap >= 0L && used >= 0L else {
        fail("invalid cgroup memory counter")
      }
      return Some(host.min((cap - used).max(0L)))
    }
  }
  Some(host)
}

///|
pub async fn host_memory_observation() -> Json {
  let out : Map[String, Json] = {
    "scope": "host/cgroup accounting; not a complete unified GPU memory peak",
    "host_available_bytes": Json(
      host_available_memory_bytes().map(n => n.to_double()),
    ),
  }
  let root = "/sys/fs/cgroup/"
  for
    (key, name) in [
      ("cgroup_current_bytes", "memory.current"),
      ("cgroup_peak_bytes", "memory.peak"),
    ] {
    if @fs.exists(root + name) {
      let raw = @fs.read_file(root + name).text().trim()
      if !raw.is_empty() && raw.iter().all(c => c >= '0' && c <= '9') {
        out[key] = Json(@string.parse_int64(raw).to_double())
      }
    }
  }
  if @fs.exists(root + "memory.events") {
    let events = Map([])
    for line in @fs.read_file(root + "memory.events").text().split("\n") {
      if !line.is_empty() {
        guard line.split(" ").to_array() is [key, value] else {
          fail("invalid cgroup memory event")
        }
        events[key.to_owned()] = @string.parse_int64(value).to_double()
      }
    }
    out["cgroup_events"] = Json(events)
  }
  Json(out)
}
