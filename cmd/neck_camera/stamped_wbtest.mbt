///|
async test "D455 PTS follows exact JPEG lengths across SSH chunks and gaps" {
  let reader = @io.MemoryReader() <| writer => {
    writer.write("#software: Lavf\n#tb 0: 1/100")
    writer.write("0000\n#codec_id 0: mjpeg\n0, 11, 1762560000")
    writer.write("000000, 66667, 7, 0x0, S=1, Quality stats\n")
    writer.write(b"\xff\xd8\n\xff")
    writer.write(b"\xd9\xff\xd90, 12, 1762560000133333, 66667, 5, 0x0\n\xff")
    writer.write(b"\xd8\x03\xff\xd9")
  }
  defer reader.close()
  let frames = []
  read_stamped(reader, (pts, _, jpeg) => frames.push((pts, jpeg)))
  assert_eq(frames.length(), 2)
  assert_eq(frames[0], (1762560000000000L, b"\xff\xd8\n\xff\xd9\xff\xd9"))
  assert_eq(frames[1], (1762560000133333L, b"\xff\xd8\x03\xff\xd9"))
}

///|
async test "D455 never publishes an incomplete JPEG or an unknown clock" {
  for
    input in [
      b"#tb 0: 1/1000000\n0, 0, 1, 66667, 5, 0x0\n\xff\xd8", b"#tb 0: 1/15\n0, 0, 1, 1, 4, 0x0\n\xff\xd8\xff\xd9",
      b"#tb 0: 1/1000000\n0, 0, 1, 66667, 4, 0x0\nabcd",
    ] {
    let reader = @io.MemoryReader() <| writer => { writer.write(input) }
    defer reader.close()
    let mut published = false
    let result = Some(read_stamped(reader, (_, _, _) => published = true)) catch {
      _ => None
    }
    assert_true(result is None)
    assert_false(published)
  }
}

///|
// MOONROBO_FFMPEG_TEST=1 exercises the actual muxer on synthetic frames.
async test "FFmpeg tee preserves epoch PTS and JPEG ordering without a camera" {
  if @env.get_env_var("MOONROBO_FFMPEG_TEST") != Some("1") {
    return
  }
  let (code, output, errors) = @process.collect_output("ffmpeg", [
    "-nostdin",
    "-hide_banner",
    "-loglevel",
    "error",
    "-itsoffset",
    "1762560000",
    "-f",
    "lavfi",
    "-i",
    "testsrc=size=96x48:rate=30:duration=0.2",
    "-map",
    "0:v:0",
    "-copyts",
    "-fps_mode",
    "passthrough",
    "-enc_time_base",
    "1:1000000",
    "-c:v",
    "mjpeg",
    "-pix_fmt",
    "yuvj420p",
    "-q:v",
    "13",
    "-threads",
    "1",
    "-f",
    "tee",
    STAMPED_OUTPUT,
  ])
  guard code == 0 else { fail(errors.text()) }
  let reader = @io.MemoryReader() <| writer => { writer.write(output) }
  defer reader.close()
  let timestamps = []
  read_stamped(reader, (pts, _, _) => timestamps.push(pts))
  assert_eq(timestamps, [
    1762560000000000L, 1762560000033333L, 1762560000066667L, 1762560000100000L, 1762560000133333L,
    1762560000166667L,
  ])
}

///|
async test "the JPEG published by the relay is stored unchanged beside its pose" {
  let root = @fs.tmpdir(prefix="e1-jpeg-")
  defer @fs.rmdir(root, recursive=true)
  @fs.mkdir(root + "/media/imports", recursive=true)
  let rec = recording_args(["--observe", root, "1", "elf", "atlas", "/mirror"]).unwrap()
  let jpeg = b"\xff\xd8\xff\xe1\x00\x06E1\x00\x01\xff\xd9"
  rec.pending.push_back({
    sequence: 1,
    pts_us: 1000000L,
    depth_us: Some(999967L),
    received_ms: 1015L,
    jpeg,
  })
  let clock : Clock = { offset_ms: 0, rtt_ms: 1, }
  let timeline = Timeline::new(clock, clock)
  timeline.observe(example_pose("2000000000", 1000), 1012L)
  assert_eq(record_pairs(rec, timeline), 1000L)
  assert_eq(@fs.read_file(root + "/media/imports/1.jpg").binary(), jpeg)
  assert_true(
    @fs.read_file(root + "/media/imports/1.json").json()
    is {
      "sequence": 1,
      "camera_us": "1000000",
      "depth_us": "999967",
      "skew_ms": 0,
      ..
    },
  )
}

///|
async test "the D455 adapter keeps both camera clocks in microseconds" {
  let rec = recording_args([
    "--observe", "local", "30", "elf", "atlas", "/mirror", "--rgbd", "/tmp/session",
  ]).unwrap()
  assert_eq(rec.rgbd_dir, Some("/tmp/session"))
  let reader = @io.MemoryReader() <| writer => {
    writer.write(
      "#tb 0: 1/1000000\n0, 12, 1797593858938477, 33333, 5, 0, depth_us=1797593858938444\n",
    )
    writer.write(b"\xff\xd8\x00\xff\xd9")
  }
  defer reader.close()
  let times = []
  read_stamped(reader, (color, depth, _) => times.push((color, depth)))
  assert_eq(times, [(1797593858938477L, Some(1797593858938444L))])
}
