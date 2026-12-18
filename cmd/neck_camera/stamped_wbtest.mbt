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
  read_stamped(reader, (pts, jpeg) => frames.push((pts, jpeg)))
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
    let result = Some(read_stamped(reader, (_, _) => published = true)) catch {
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
    "testsrc=size=96x48:rate=15:duration=0.21",
    "-map",
    "0:v:0",
    "-copyts",
    "-fps_mode",
    "passthrough",
    "-enc_time_base",
    "1:1000000",
    "-c:v",
    "mjpeg",
    "-q:v",
    "5",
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
  read_stamped(reader, (pts, _) => timestamps.push(pts))
  assert_eq(timestamps, [
    1762560000000000L, 1762560000066667L, 1762560000133333L, 1762560000200000L,
  ])
}

///|
async test "compressed 30 Hz transport preserves epoch PTS across both FFmpeg processes" {
  if @env.get_env_var("MOONROBO_FFMPEG_TEST") != Some("1") {
    return
  }
  @async.with_task_group(group => {
    let (input, output) = @process.pipe()
    let encoder = @process.spawn(
      group,
      "ffmpeg",
      [
        "-nostdin", "-loglevel", "error", "-itsoffset", "1762560000", "-f", "lavfi",
        "-i", "testsrc=size=96x48:rate=30:duration=0.2", "-map", "0:v:0", "-copyts",
        "-fps_mode", "passthrough", "-enc_time_base", "1:1000000", "-pix_fmt", "yuv420p",
        "-c:v", "libx264", "-preset", "ultrafast", "-tune", "zerolatency", "-f",
        "nut", "-flush_packets", "1", "pipe:1",
      ],
      stdout=output,
    )
    let (code, bytes, errors) = @process.collect_output(
      "ffmpeg",
      decode_args(),
      stdin=input,
    )
    guard code == 0 else { fail(errors.text()) }
    assert_eq(encoder.wait(), 0)
    let reader = @io.MemoryReader() <| writer => { writer.write(bytes) }
    defer reader.close()
    let timestamps = []
    read_stamped(reader, (pts, _) => timestamps.push(pts))
    assert_eq(timestamps, [
      1762560000000000L, 1762560000033333L, 1762560000066667L, 1762560000100000L,
      1762560000133333L, 1762560000166667L,
    ])
  })
}
