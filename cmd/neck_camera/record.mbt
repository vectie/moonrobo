///|
priv struct Recording {
  directory : String
  count : Int32
  elf_socket : String
  atlas_socket : String
  mirror_dir : String
  rgbd_dir : String?
  pending : @deque.Deque[Picture]
}

///|
fn recording_args(args : ArrayView[String]) -> Recording? raise {
  guard args is ["--observe", ..] else { return None }
  guard args
    is [
      "--observe",
      directory,
      frames,
      elf_socket,
      atlas_socket,
      mirror_dir,
      .. options,
    ] else {
    fail(
      "usage: --observe NEW_DIRECTORY FRAMES ELF_SOCKET ATLAS_SOCKET ATLAS_MIRROR_DIRECTORY [--rgbd ELF_RUN_DIRECTORY]",
    )
  }
  fn remote_dir(path : String) {
    path.has_prefix("/") &&
    path
    .iter()
    .all(c => {
      c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '/' | '_' | '-' | '.')
    })
  }
  let rgbd_dir = match options {
    [] => None
    ["--rgbd", dir] if remote_dir(dir) => Some(dir)
    _ => fail("Provide --rgbd followed by an absolute ELF run directory")
  }
  let count = @string.parse_int(frames)
  guard count > 0 && remote_dir(mirror_dir) else {
    fail(
      "Provide a positive frame count and a literal absolute mirror directory",
    )
  }
  Some({
    directory,
    count,
    elf_socket,
    atlas_socket,
    mirror_dir,
    rgbd_dir,
    pending: @deque.Deque([]),
  })
}

///|
// Estimate offset using the midpoint of the shortest round trip over
// each already-open connection. Keep that RTT with the estimate.
async fn measure_clock(socket : String, host : String) -> Clock {
  @async.with_task_group(group => {
    let (reader, output) = @process.read_from_process()
    defer reader.close()
    let (input, writer) = @process.write_to_process()
    defer writer.close()
    let child = @process.spawn(
      group,
      "ssh",
      [
        "-S", socket, "-o", "BatchMode=yes", host, "exec stdbuf -oL date -f - +%s%3N",
      ],
      stdin=input,
      stdout=output,
    )
    let mut best : Clock = { offset_ms: 0, rtt_ms: 2147483647, }
    for _ in 0..<7 {
      let before = now()
      writer.write("now\n")
      guard reader.read_until("\n") is Some(line) else {
        fail("Clock unavailable on \{host}: \{child.wait()}")
      }
      let after = now()
      let remote = @string.parse_int64(line.trim())
      let rtt_ms = (after - before).to_int()
      if rtt_ms < best.rtt_ms {
        best = { rtt_ms, offset_ms: ((before + after) / 2L - remote).to_int(), }
      }
    }
    best
  })
}

///|
async fn read_mirror(rec : Recording, timeline : Timeline) -> Unit {
  @async.with_task_group(group => {
    let (reader, output) = @process.read_from_process()
    defer reader.close()
    let child = @process.spawn(
      group,
      "ssh",
      [
        "-S",
        rec.atlas_socket,
        "-o",
        "BatchMode=yes",
        "pblaze3-host",
        "cd \{rec.mirror_dir} && export PATH=$HOME/.moon/bin:$PATH && exec moon run follow.mbtx latest.json --timed",
      ],
      stdout=output,
      no_wait=true,
    )
    while reader.read_until("\n") is Some(line) {
      let received_ms = now()
      timeline.observe(@json.from_json(@json.parse(line)), received_ms)
    }
    fail("Atlas follower exited: \{child.wait()}")
  })
}

///|
async fn record_pairs(rec : Recording, timeline : Timeline) -> Int64 {
  let dir = rec.directory
  let mut start_ms = 0L
  for ;; {
    guard rec.pending.front() is Some(frame) && timeline.ready(frame, now()) else {
      @async.sleep(5)
      continue
    }
    ignore(rec.pending.pop_front())
    if frame.sequence == 1 {
      start_ms = timeline.camera_time(frame)
    }
    let base = "\{dir}/media/imports/\{frame.sequence}"
    let pair = timeline.pair(frame)
    @fs.write_file(base + ".jpg", frame.jpeg, create_mode=CreateNew)
    @fs.write_file(base + ".json", pair.stringify(), create_mode=CreateNew)
    // Publish only complete pairs. Seeking readers open immutable filenames.
    let latest : Json = {
      "sequence": Json(frame.sequence),
      "received_ms": Json(frame.received_ms.to_double()),
      "start_ms": Json(start_ms.to_double()),
    }
    @fs.write_file(dir + "/latest.tmp", latest.stringify())
    @fs.rename(dir + "/latest.tmp", dir + "/latest.json", replace=true)
    if frame.sequence == rec.count {
      return start_ms
    }
  }
}
