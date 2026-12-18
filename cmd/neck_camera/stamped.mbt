///|
// Flush the framecrc row and the corresponding JPEG in order on one SSH
// stdout. The two outputs share an encoder, so the size is for these bytes.
const STAMPED_OUTPUT = "[f=framecrc:flush_packets=1]pipe:1|[f=image2pipe:flush_packets=1]pipe:1"

///|
// The commissioned D455 supplies monotonic V4L2 timestamps. Convert to
// ELF wall time explicitly. Auto-detection fails on ELF after long uptime.
fn stamped_command(device : String, compressed~ : Bool) -> String {
  let capture = "ffmpeg -nostdin -hide_banner -loglevel error -f v4l2 -input_format yuyv422 -video_size 640x480 -framerate 30 -timestamps mono2abs -i \{device} -map 0:v:0 -copyts -vsync 0 -enc_time_base 1:1000000"
  if compressed {
    // NUT carries full epoch PTS. B-frames would delay the matching pose.
    capture +
    " -pix_fmt yuv420p -c:v libx264 -preset ultrafast -tune zerolatency -g 30 -crf 21 -maxrate 1600k -bufsize 300k -threads 2 -f nut -flush_packets 1 pipe:1"
  } else {
    // Keep the camera-only viewer usable without a local FFmpeg install.
    capture + " -c:v mjpeg -q:v 13 -threads 1 -f tee '\{STAMPED_OUTPUT}'"
  }
}

///|
fn decode_args() -> Array[String] {
  [
    "-nostdin",
    "-hide_banner",
    "-loglevel",
    "error",
    "-probesize",
    "32",
    "-analyzeduration",
    "1",
    "-threads",
    "1",
    "-f",
    "nut",
    "-i",
    "pipe:0",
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
    "4",
    "-threads",
    "1",
    "-f",
    "tee",
    STAMPED_OUTPUT,
  ]
}

///|
async fn read_stamped(
  reader : &@io.Reader,
  yield_frame : (Int64, Bytes) -> Unit,
) -> Unit {
  let mut microseconds = false
  while reader.read_until("\n") is Some(line) {
    if line.has_prefix("#") {
      if line.has_prefix("#tb ") {
        microseconds = line.trim() == "#tb 0: 1/1000000"
      }
      continue
    }
    // framecrc: stream, DTS, PTS, duration, byte count, CRC, optional side data.
    let fields = line.split(",").collect()
    guard microseconds && fields.length() >= 6 && fields[0].trim() == "0" else {
      fail("Expected D455 framecrc in microseconds")
    }
    let pts_us = @string.parse_int64(fields[2].trim())
    let size = @string.parse_int(fields[4].trim())
    guard size >= 4 && size <= 2_000_000 else {
      fail("Invalid D455 JPEG size \{size}")
    }
    let jpeg = reader.read_exactly(size)
    guard jpeg.has_prefix(b"\xff\xd8") && jpeg.has_suffix(b"\xff\xd9") else {
      fail("D455 timestamp and JPEG are out of sync")
    }
    yield_frame(pts_us, jpeg)
  }
}
