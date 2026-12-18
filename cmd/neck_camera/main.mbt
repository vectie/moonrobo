///|
struct Camera {
  recent : @deque.Deque[Picture]
  mut pts_us : Int64
  mut sequence : Int32
  mut updated : Int64
  mut fps : Int32
  mut window_start : Int64
  mut window_frames : Int32
}

///|
fn now() -> Int64 {
  @env.now().reinterpret_as_int64()
}

///|
// SSH can deliver a few pictures in a single read. Preserve short bursts
// for each MJPEG reader. New and lagging readers start at the live edge.
fn next_picture(recent : @deque.Deque[Picture], previous : Int32) -> Picture? {
  guard recent.back() is Some(latest) && latest.sequence != previous else {
    return None
  }
  let index = recent.length() - (latest.sequence - previous)
  if previous >= 0 && index >= 0 && index < recent.length() {
    Some(recent[index])
  } else {
    Some(latest)
  }
}

///|
async fn capture_once(
  camera : Camera,
  ssh_socket : String,
  device : String,
  recording : Recording?,
) -> Unit {
  @async.with_task_group(group => {
    let (reader, output) = @process.read_from_process()
    defer reader.close()
    let child = @process.spawn(
      group,
      "ssh",
      [
        "-S",
        ssh_socket,
        "-o",
        "BatchMode=yes",
        "-o",
        "ConnectTimeout=5",
        "-o",
        "ServerAliveInterval=5",
        "-o",
        "ServerAliveCountMax=2",
        "elf@192.168.2.192",
        if recording is Some({ rgbd_dir: Some(dir), count, .. }) {
          "cd \{dir} && mkdir -m700 depth && exec ./capture \{count} depth"
        } else {
          stamped_command(device)
        },
      ],
      stdout=output,
      no_wait=true,
    )
    read_stamped(reader, (pts_us, depth_us, frame) => {
      let now = now()
      camera.pts_us = pts_us
      camera.updated = now
      camera.sequence += 1
      let picture : Picture = {
        sequence: camera.sequence,
        pts_us,
        depth_us,
        received_ms: now,
        jpeg: frame,
      }
      if camera.recent.length() == 4 {
        ignore(camera.recent.pop_front())
      }
      camera.recent.push_back(picture)
      if recording is Some(rec) && camera.sequence <= rec.count {
        rec.pending.push_back(picture)
      }
      camera.window_frames += 1
      if now - camera.window_start >= 1000L {
        camera.fps = (camera.window_frames.to_int64() *
        1000L /
        (now - camera.window_start)).to_int()
        camera.window_start = now
        camera.window_frames = 0
      }
    })
    println("Camera capture exited: \{child.wait()}")
  })
}

///|
async fn send_bytes(
  conn : @http.ServerConnection,
  content_type : String,
  bytes : Bytes,
) -> Unit {
  conn.send_response(200, "OK", extra_headers={
    "Content-Type": content_type,
    "Content-Length": bytes.length().to_string(),
  })
  conn.write(bytes)
  conn.end_response()
}

///|
async fn main {
  let args = @env.args()
  if args.get(1) is Some("--fit-base" | "--fit-floor") {
    calibrate(args[1:])
    return
  }
  let recording = recording_args(args[1:])
  let ssh_socket = match recording {
    Some(rec) => rec.elf_socket
    None => args.get(1).unwrap_or("/tmp/moonrobo-elf2-neck-20261125.sock")
  }
  let device = (if recording is None { args.get(2) } else { None }).unwrap_or(
    "/dev/v4l/by-id/usb-Intel_R__RealSense_TM__Depth_Camera_455_Intel_R__RealSense_TM__Depth_Camera_455_025523050943-video-index0",
  )
  // The path is passed through SSH's remote shell; accept only literal device paths.
  guard device.has_prefix("/dev/") &&
    device
    .iter()
    .all(c => {
      c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '/' | '_' | '-' | '.')
    }) else {
    abort("Camera device must be a literal /dev path")
  }
  let viewer_code = @fs.read_file("cmd/neck_camera/viewer.generated.js").binary()
  let html = @fs.read_file("cmd/neck_camera/viewer.html").binary()
  let camera : Camera = {
    recent: @deque.Deque([]),
    pts_us: 0L,
    sequence: 0,
    updated: 0L,
    fps: 0,
    window_start: now(),
    window_frames: 0,
  }
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:4195"), headers={
    "Cache-Control": "no-store",
    "X-Content-Type-Options": "nosniff",
    "Referrer-Policy": "no-referrer",
  })
  defer server.close()
  println("MoonRobo live camera: http://127.0.0.1:4195/")
  let start_ms = @async.with_task_group(group => {
    if recording is Some(rec) {
      let elf = measure_clock(rec.elf_socket, "elf@192.168.2.192")
      let atlas = measure_clock(rec.atlas_socket, "pblaze3-host")
      let timeline = Timeline::new(elf, atlas)
      @fs.mkdir(rec.directory, permission=0o700, allow_exist=false)
      @fs.mkdir(rec.directory + "/media/imports", recursive=true)
      group.spawn_bg(() => read_mirror(rec, timeline))
      group.spawn_bg(() => {
        let start = record_pairs(rec, timeline)
        group.return_immediately(start)
      })
    }
    group.spawn_bg(() => {
      if recording is Some({ rgbd_dir: Some(_), count, .. }) {
        capture_once(camera, ssh_socket, device, recording)
        guard camera.sequence == count else {
          fail(
            "D455 RGB-D capture ended at frame \{camera.sequence} of \{count}",
          )
        }
        return
      }
      for ;; {
        capture_once(camera, ssh_socket, device, recording) catch {
          err => println("Camera reconnect: \{err}")
        }
        camera.fps = 0
        @async.sleep(2000)
      }
    })
    server.run_forever(allow_failure=true, (request, _body, conn) => {
      guard request.meth is Get else {
        conn.send_response(405, "Method Not Allowed")
        conn.end_response()
        return
      }
      let path = request.path.split("?").collect()[0].to_owned()
      match path {
        "/" | "/neck-camera.html" =>
          send_bytes(conn, "text/html; charset=utf-8", html)
        "/viewer.generated.js" =>
          send_bytes(conn, "text/javascript; charset=utf-8", viewer_code)
        "/status" => {
          let age = if camera.updated == 0L {
            -1L
          } else {
            now() - camera.updated
          }
          let live = age >= 0L && age < 1500L
          conn.send_response(200, "OK", extra_headers={
            "Content-Type": "application/json",
          })
          conn.write_string(
            "{\"live\":\{live},\"sequence\":\{camera.sequence},\"camera_us\":\"\{camera.pts_us}\",\"received_ms\":\{camera.updated},\"frame_age_ms\":\{age},\"fps\":\{if live { camera.fps } else { 0 }}}",
          )
          conn.end_response()
        }
        "/snapshot.jpg" =>
          if camera.recent.back() is Some(frame) &&
            now() - camera.updated < 1500L {
            send_bytes(conn, "image/jpeg", frame.jpeg)
          } else {
            conn.send_response(503, "Camera Unavailable")
            conn.end_response()
          }
        "/stream.mjpg" => {
          conn.send_response(200, "OK", extra_headers={
            "Content-Type": "multipart/x-mixed-replace; boundary=moonframe",
            "X-Accel-Buffering": "no",
          })
          conn.flush()
          let mut previous = -1
          let mut last_sent = now()
          for ;; {
            if next_picture(camera.recent, previous) is Some(picture) &&
              now() - picture.received_ms < 1500L {
              let frame = picture.jpeg
              conn.write_string(
                "--moonframe\r\nContent-Type: image/jpeg\r\nContent-Length: \{frame.length()}\r\nX-Frame-Id: \{picture.sequence}\r\nX-Camera-Us: \{picture.pts_us}\r\n\r\n",
              )
              conn.write(frame)
              conn.write_string("\r\n")
              conn.flush()
              previous = picture.sequence
              last_sent = now()
              continue
            }
            if now() - last_sent > 5000L {
              break
            }
            @async.sleep(20)
          }
          conn.write_string("--moonframe--\r\n")
          conn.end_response()
        }
        _ => {
          conn.send_response(404, "Not Found")
          conn.end_response()
        }
      }
    })
    0L
  })
  if recording is Some(rec) {
    finish_recording(rec.directory, rec.count, start_ms)
    println("E1 observations: \{rec.directory}/summary.json")
  }
}
