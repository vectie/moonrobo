///|
/// DDS publishes named motors. MoonRend expects fixed XYZ, XYZW and the
/// manifest's joint order. An incomplete sample must not reuse the last pose.
fn measured_row(names : Array[String], pose : V) -> FixedArray[Double]? {
  guard exists(pose) else { return None }
  let source = prop(pose, "names")
  let angles = prop(pose, "q")
  let ori = prop(pose, "ori")
  guard scalar(source, "length") == 23 &&
    scalar(angles, "length") == 23 &&
    scalar(ori, "length") == 4 else {
    return None
  }
  let row = FixedArray::make(30, 0.0)
  row[2] = 0.85
  for i in 0..<4 {
    row[3 + i] = @host.number(@host.lookup(ori, v(i)))
  }
  for i, name in names {
    let slot = call(source, "indexOf", [v(name)])
    guard @host.number(slot) >= 0 else { return None }
    row[7 + i] = @host.number(@host.lookup(angles, slot))
  }
  Some(row)
}

///|
async fn read_observation(url : String) -> V {
  let response = @host.wait(() => {
    invoke(global_value("fetch"), [v(url), obj([("cache", v("no-store"))])])
  })
  if scalar(response, "status") == 404 {
    return @host.absent
  }
  guard truthy(prop(response, "ok")) else { fail("Observation unavailable") }
  @host.wait(() => call(response, "json", []))
}

///|
fn Observation::cancel(self : Observation) -> Unit {
  self.discard_shadow()
  self.request += 1
  self.pending = false
  invoke(global_value("clearTimeout"), [v(self.replay_timer)]) |> ignore
}

///|
fn Observation::change(self : Observation, mode : Transport) -> Unit {
  self.cancel()
  self.mode = mode
  self.controls()
}

///|
fn observation_now() -> Double {
  @host.number(call(global_value("performance"), "now", []))
}

///|
fn Observation::toggle(self : Observation) -> Unit {
  if self.mode == Replay || (self.mode == Follow && !self.stopped) {
    self.change(Paused)
    put(self.at("time"), "value", v(self.cursor)) |> ignore
    return
  }
  self.change(Replay)
  if self.cursor == self.latest {
    self.replay_origin = observation_now() - self.start_ms
    self.show(1)
  } else {
    self.replay_origin = observation_now() - self.camera_ms
    self.show(self.cursor + 1)
  }
}

///|
/// A single monotonic origin keeps network and decode time from accumulating
/// as drift. Preserve irregular intervals, including gaps in the recording.
fn replay_delay(origin : Double, camera_ms : Double, now : Double) -> Double {
  (origin + camera_ms - now).max(0)
}

///|
/// The 80 ms mirror can release three consecutive pictures together.
/// Enter at the latest frame. Give ordinary bursts one paint per picture
/// and skip a longer backlog without adding a fixed playout delay.
fn Observation::next_live(self : Observation) -> Int32? {
  if self.mode == Follow && !self.pending && self.latest > self.cursor {
    if self.stopped || self.cursor == 0 || self.latest - self.cursor > 4 {
      Some(self.latest)
    } else {
      Some(self.cursor + 1)
    }
  } else {
    None
  }
}

///|
fn Observation::show(self : Observation, sequence : Int32) -> Unit {
  self.request += 1
  let ticket = self.request
  self.pending = true
  fn current() {
    ticket == self.request && self.active()
  }
  @host.promise(() => {
    let base = self.api + sequence.to_string()
    let image = @host.create("Image", [])
    put(image, "id", v("e1-obs-image")) |> ignore
    put(image, "alt", v("D455")) |> ignore
    put(image, "src", v(base + ".jpg")) |> ignore
    let result = @host.wrap_async(() => {
      let ready = @host.wait(() => {
        call(global_value("Promise"), "all", [
          @host.sequence([
            @host.promise(() => read_observation(base + ".json")),
            call(image, "decode", []),
          ]),
        ])
      })
      let frame = @host.lookup(ready, v(0))
      guard exists(frame) && scalar(frame, "sequence") == sequence.to_double() else {
        fail("Missing observation")
      }
      frame
    })
    guard current() else { return @host.undef() }
    guard result is Ok(frame) else {
      self.pending = false
      if self.mode == Replay {
        self.change(Paused)
      }
      put(self.at("error"), "hidden", v(false)) |> ignore
      put(self.at("time"), "value", v(self.cursor)) |> ignore
      return @host.undef()
    }
    fn display() {
      guard current() else { return }
      self.pending = false
      self.last_display = observation_now()
      put(prop(image, "dataset"), "cameraMs", prop(frame, "camera_ms"))
      |> ignore
      put(prop(image, "dataset"), "receivedMs", prop(frame, "received_ms"))
      |> ignore
      put(prop(image, "dataset"), "pairedMs", prop(frame, "paired_ms"))
      |> ignore
      self.present(frame, image)
      if self.mode == Replay {
        if self.cursor == self.latest {
          self.change(Paused)
        } else {
          self.show(self.cursor + 1)
        }
      } else if self.next_live() is Some(next) {
        self.show(next)
      }
    }
    if self.mode == Replay {
      let delay = replay_delay(
        self.replay_origin,
        scalar(frame, "camera_ms"),
        observation_now(),
      )
      self.replay_timer = @host.number(
        invoke(global_value("setTimeout"), [v(display), v(delay)]),
      ).to_int()
    } else if self.mode == Follow &&
      !self.stopped &&
      observation_now() - self.last_display < 16 {
      // Only a burst needs to yield to the next paint. An ordinary frame
      // can update the picture, model and inspector as soon as it decodes.
      invoke(global_value("requestAnimationFrame"), [v(display)]) |> ignore
    } else {
      display()
    }
    @host.undef()
  })
  |> ignore
}

///|
async fn Observation::refresh(self : Observation) -> String {
  let query = if self.mode == Follow && !self.stopped && self.latest > 0 {
    "?after=\{self.latest}"
  } else {
    ""
  }
  let latest = read_observation(self.api + "latest.json" + query)
  guard self.active() else { return "" }
  guard exists(latest) else {
    if self.latest != 0 {
      self.change(Follow)
      self.cursor = 0
      self.latest = 0
      for id in ["body", "gap", "error"] {
        put(self.at(id), "hidden", v(true)) |> ignore
      }
    }
    return "Waiting for D455 frames"
  }
  if !exists(self.viewer) {
    self.load_viewer()
    guard self.active() else { return "" }
  }
  let start = scalar(latest, "start_ms")
  if self.start_ms != start {
    self.start_ms = start
    self.cursor = 0
    self.change(Follow)
  }
  let latest_sequence = scalar(latest, "sequence").to_int()
  let now = @host.number(call(global_value("Date"), "now", []))
  let stopped = now - scalar(latest, "received_ms") > 2000
  if self.stopped != stopped || self.latest != latest_sequence {
    let update = self.stopped != stopped ||
      (self.mode == Paused && self.latest == self.cursor)
    self.stopped = stopped
    self.latest = latest_sequence
    put(self.at("time"), "max", v(self.latest)) |> ignore
    if update {
      self.controls()
    }
  }
  if self.next_live() is Some(next) {
    self.show(next)
  }
  if self.stopped {
    "Capture stopped"
  } else if self.mode == Follow {
    "Live"
  } else {
    "Recording"
  }
}

///|
/// Check once per display interval including time spent reading latest.json.
/// An idle disclosure only checks for new recordings.
fn poll_delay(live : Bool, elapsed : Double) -> Double {
  if live {
    (1000.0 / 60 - elapsed).max(0)
  } else {
    600
  }
}

///|
fn Observation::poll(self : Observation) -> Unit {
  @host.promise(() => {
    let started = observation_now()
    let visible = !truthy(prop(global_value("document"), "hidden"))
    let status = if visible {
      self.refresh() catch {
        _ => "Observation unavailable. Retrying…"
      }
    } else {
      self.status
    }
    guard self.active() else { return @host.undef() }
    if status != self.status {
      self.status = status
      write(self.at("status"), status)
    }
    let interval = poll_delay(
      visible && self.mode == Follow && status == "Live",
      observation_now() - started,
    )
    self.poll_timer = @host.number(
      invoke(global_value("setTimeout"), [v(() => self.poll()), v(interval)]),
    ).to_int()
    @host.undef()
  })
  |> ignore
}
