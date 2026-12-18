///|
fn video_markup() -> String {
  (
    #|<div class="e1-video">
    #|  <div class="e1-video-controls">
    #|    <label>Local video<input id="e1-video-file" type="file" accept="video/*"></label>
    #|    <label hidden>Video offset (ms)<input id="e1-video-offset" type="number" value="0" step="1"></label>
    #|    <button id="e1-video-remove" type="button" hidden>Remove video</button>
    #|  </div>
    #|  <p role="status">Optional. The file stays on this device.</p>
    #|</div>
  )
}

///|
priv struct VideoPair {
  player : @host.V
  picker : @host.V
  offset : @host.V
  remove : @host.V
  status : @host.V
  mut url : String
  mut message : String
  mut at_ms : Int32
  mut playing : Bool
}

///|
/// MoonCast's positive offset delays the source on the replay timeline.
/// Invert that mapping to seek the video. A clip ends at its duration.
fn video_seconds(
  at_ms : Int32,
  offset_ms : Double,
  duration : Double,
) -> Double? {
  let target = (at_ms.to_double() - offset_ms) / 1000.0
  if target >= 0 && target < duration {
    Some(target)
  } else {
    None
  }
}

///|
fn VideoPair::show(
  self : VideoPair,
  message : String,
  visible~ : Bool = false,
) -> Unit {
  if self.message == message {
    return
  }
  self.message = message
  if !visible && !@host.truthy(@host.prop(self.player, "paused")) {
    @host.call_void(self.player, "pause", [])
  }
  @host.put(self.player, "hidden", @host.v(!visible)) |> ignore
  @host.put(self.status, "textContent", @host.v(message)) |> ignore
}

///|
fn VideoPair::release(self : VideoPair) -> Unit {
  if self.url != "" {
    @host.call_void(self.player, "pause", [])
    @host.call_void(self.player, "removeAttribute", [@host.v("src")])
    @host.call_void(self.player, "load", [])
    @host.call_void(@host.global_value("URL"), "revokeObjectURL", [
      @host.v(self.url),
    ])
    self.url = ""
  }
  @host.put(self.offset, "value", @host.v("0")) |> ignore
}

///|
fn VideoPair::clear(self : VideoPair) -> Unit {
  self.release()
  @host.put(self.picker, "value", @host.v("")) |> ignore
  @host.put(self.remove, "hidden", @host.v(true)) |> ignore
  @host.put(@host.prop(self.offset, "parentElement"), "hidden", @host.v(true))
  |> ignore
  self.show("Optional. The file stays on this device.")
}

///|
fn VideoPair::fail_video(self : VideoPair) -> Unit {
  self.release()
  @host.put(@host.prop(self.offset, "parentElement"), "hidden", @host.v(true))
  |> ignore
  self.show("Cannot play this video. Choose another file.")
}

///|
fn VideoPair::sync(self : VideoPair, at_ms : Int32, playing : Bool) -> Unit {
  self.at_ms = at_ms
  self.playing = playing
  self.align()
}

///|
fn VideoPair::align(self : VideoPair) -> Unit {
  let player = self.player
  if self.url == "" || @host.scalar(player, "readyState") < 1 {
    return
  }
  let duration = @host.scalar(player, "duration")
  guard duration.is_finite() &&
    duration > 0 &&
    @host.scalar(player, "videoWidth") > 0 else {
    self.fail_video()
    return
  }
  let offset = @host.scalar(self.offset, "valueAsNumber")
  guard offset.is_finite() && offset.trunc() == offset else {
    self.show("Enter whole milliseconds.")
    return
  }
  guard video_seconds(self.at_ms, offset, duration) is Some(target) else {
    self.show("Outside the video. Check the offset or move the timeline.")
    return
  }
  self.show("Manual alignment. Positive offsets delay the video.", visible=true)
  let paused = @host.truthy(@host.prop(player, "paused"))
  if !self.playing && !paused {
    @host.call_void(player, "pause", [])
  }
  // During playback let the decoder advance, correcting only visible drift.
  // Pause and scrub use the exact cursor, including after a backwards seek.
  let tolerance = if self.playing && !paused { 0.08 } else { 0.0005 }
  if (@host.scalar(player, "currentTime") - target).abs() > tolerance {
    @host.put(player, "currentTime", @host.v(target)) |> ignore
  }
  let waiting = @host.truthy(@host.prop(player, "seeking")) ||
    @host.scalar(player, "readyState") < 2
  @host.put(
    @host.prop(player, "style"),
    "visibility",
    @host.v(if waiting { "hidden" } else { "" }),
  )
  |> ignore
  if self.playing && paused {
    let url = self.url
    @host.call_void(@host.call(player, "play", []), "catch", [
      @host.v((error : @host.V) => {
        if self.url == url && @host.text(error, "name") != "AbortError" {
          self.fail_video()
        }
      }),
    ])
  }
}

///|
fn mount_video(root : @host.V) -> VideoPair {
  fn element(selector : String) -> @host.V {
    @host.call(root, "querySelector", [@host.v(selector)])
  }
  let pair : VideoPair = {
    player: element(".e1-pair video"),
    picker: element("#e1-video-file"),
    offset: element("#e1-video-offset"),
    remove: element("#e1-video-remove"),
    status: element(".e1-video [role=status]"),
    url: "",
    message: "Optional. The file stays on this device.",
    at_ms: 0,
    playing: false,
  }
  @host.put(
    pair.picker,
    "onchange",
    @host.v(() => {
      let file = @host.get(pair.picker, "files.0")
      if !@host.exists(file) {
        pair.clear()
        return
      }
      pair.release()
      pair.url = @host.string(
        @host.call(@host.global_value("URL"), "createObjectURL", [file]),
      )
      pair.show("Loading video…")
      @host.put(pair.remove, "hidden", @host.v(false)) |> ignore
      @host.put(
        @host.prop(pair.offset, "parentElement"),
        "hidden",
        @host.v(false),
      )
      |> ignore
      @host.put(pair.player, "src", @host.v(pair.url)) |> ignore
    }),
  )
  |> ignore
  @host.put(pair.remove, "onclick", @host.v(() => pair.clear())) |> ignore
  @host.put(pair.offset, "oninput", @host.v(() => pair.align())) |> ignore
  for event in ["onloadeddata", "onseeked", "oncanplay"] {
    @host.put(pair.player, event, @host.v(() => pair.align())) |> ignore
  }
  @host.put(
    pair.player,
    "onerror",
    @host.v(() => {
      if @host.exists(@host.prop(pair.player, "error")) {
        pair.fail_video()
      }
    }),
  )
  |> ignore
  pair
}
