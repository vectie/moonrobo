///|
#derive(Eq)
priv enum Transport {
  Follow
  Paused
  Replay
}

///|
priv struct Observation {
  root : V
  engine : V
  api : String
  mut viewer : V
  mut names : Array[String]
  mut row : FixedArray[Double]?
  mut stamp : String
  mut xml : String
  mut rend : V
  mut shadow : Shadow?
  mut fold_curve : Array[Double]
  mut mode : Transport
  mut status : String
  mut latest : Int32
  mut start_ms : Double
  mut stopped : Bool
  mut cursor : Int32
  mut camera_ms : Double
  mut replay_origin : Double
  mut last_display : Double
  mut request : Int32
  mut pending : Bool
  mut poll_timer : Int32
  mut replay_timer : Int32
  mut closed : Bool
}

///|
fn observation_markup() -> String {
  (
    #|<div class="e1-tools">
    #|  <strong id="e1-obs-status" role="status">Loading D455 and measured pose…</strong>
    #|  <span id="e1-obs-mode" hidden></span>
    #|  <span>Read only · fixed base position</span>
    #|  <strong id="e1-obs-gap" hidden>Capture gap before this frame</strong>
    #|</div>
    #|<p id="e1-obs-error" role="status" hidden>Frame unavailable. Try another frame or go live.</p>
    #|<div id="e1-obs-body" hidden>
    #|  <div class="e1-pair">
    #|    <div id="e1-obs-picture">
    #|      <img id="e1-obs-image" alt="D455">
    #|      <div id="e1-obs-eye-panel" hidden>
    #|        <canvas id="e1-obs-eye" width="640" height="480" aria-label="Simulated D455 view"></canvas>
    #|        <strong id="e1-obs-eye-label">Simulated D455 view</strong>
    #|      </div>
    #|      <button type="button" id="e1-obs-board" aria-label="Pick a target with the pointer or arrow keys" hidden>
    #|        <span id="e1-obs-board-label">Virtual target plane</span>
    #|        <span id="e1-obs-cross"></span>
    #|      </button>
    #|    </div>
    #|    <div id="e1-obs-scene" class="e1-scene">
    #|      <canvas tabindex="0" aria-label="E1 pose · drag to orbit"></canvas>
    #|      <button type="button" id="e1-obs-view">Reset view</button>
    #|      <strong id="e1-obs-previewing" hidden>Motion preview · simulation only</strong>
    #|      <p id="e1-obs-unpaired" hidden>No paired joint sample for this frame.</p>
    #|    </div>
    #|  </div>
    #|  <div class="e1-transport">
    #|    <button type="button" id="e1-obs-play">Pause</button>
    #|    <button type="button" id="e1-obs-live">Go live</button>
    #|    <input type="range" min="1" step="1" value="1" id="e1-obs-time" aria-label="D455 frame">
    #|    <span id="e1-obs-timecode" translate="no"></span>
    #|  </div>
    #|  <div class="e1-tools">
    #|    <label><span>Measured joint</span><select id="e1-obs-joint" translate="no"></select></label>
    #|    <strong id="e1-obs-angle" translate="no"></strong>
    #|    <button type="button" id="e1-obs-inspect" hidden>Inspect depth</button>
    #|    <button type="button" id="e1-obs-reach" disabled>Preview motion</button>
    #|    <dl>
    #|      <div><dt>Camera age at receipt</dt><dd id="e1-obs-age" translate="no"></dd></div>
    #|      <div><dt>Pose − camera</dt><dd id="e1-obs-skew" translate="no"></dd></div>
    #|    </dl>
    #|  </div>
  ) +
  shadow_markup() +
  "</div>"
}

///|
fn Observation::at(self : Observation, id : String) -> V {
  node(self.root, "#e1-obs-" + id)
}

///|
fn Observation::active(self : Observation) -> Bool {
  !self.closed && truthy(prop(self.root, "isConnected"))
}

///|
fn Observation::angle(self : Observation) -> Unit {
  let index = scalar(self.at("joint"), "selectedIndex").to_int()
  let value = match self.row {
    Some(row) => degrees(row[7 + index])
    None => "—"
  }
  write(self.at("angle"), value)
}

///|
fn Observation::controls(self : Observation) -> Unit {
  let following = self.mode == Follow
  let play = if self.mode == Replay || (following && !self.stopped) {
    "Pause"
  } else if self.cursor == self.latest {
    "Replay"
  } else {
    "Play"
  }
  write(self.at("play"), play)
  put(self.at("mode"), "hidden", v(following)) |> ignore
  if !following {
    write(
      self.at("mode"),
      if self.mode == Replay {
        "Playing"
      } else {
        "Paused"
      },
    )
  }
  write(self.at("live"), if self.stopped { "Latest frame" } else { "Go live" })
  put(self.at("live"), "disabled", v(following)) |> ignore
}

///|
fn Observation::present(self : Observation, frame : V, image : V) -> Unit {
  // Commit the decoded picture, pose and inspector in the same browser turn.
  self.cursor = scalar(frame, "sequence").to_int()
  self.camera_ms = scalar(frame, "camera_ms")
  self.stamp = @host.text(frame, "camera_us")
  self.row = measured_row(self.names, prop(frame, "pose"))
  call_void(self.at("image"), "replaceWith", [image])
  put(self.at("body"), "hidden", v(false)) |> ignore
  put(self.at("error"), "hidden", v(true)) |> ignore
  put(self.at("gap"), "hidden", v(!truthy(prop(frame, "gap")))) |> ignore
  let missing = self.row is None
  put(
    self.at("inspect"),
    "hidden",
    v(!exists(prop(frame, "depth_us")) || missing || truthy(prop(frame, "gap"))),
  )
  |> ignore
  put(self.at("reach"), "disabled", v(missing || truthy(prop(frame, "gap"))))
  |> ignore
  put(node(self.root, "#e1-obs-scene canvas"), "hidden", v(missing)) |> ignore
  put(self.at("view"), "hidden", v(missing)) |> ignore
  put(self.at("unpaired"), "hidden", v(!missing)) |> ignore
  if self.row is Some(row) {
    call_void(self.viewer, "pose", [v(row)])
    call_void(self.viewer, "render", [])
    let skew = scalar(frame, "skew_ms")
    let sign = if skew > 0 { "+" } else { "" }
    write(self.at("skew"), sign + fixed(skew, 0) + " ms")
  } else {
    write(self.at("skew"), "—")
  }
  self.angle()
  let age = scalar(frame, "received_ms") - self.camera_ms
  write(self.at("age"), fixed(age, 0) + " ms")
  put(self.at("time"), "value", v(self.cursor)) |> ignore
  let elapsed = fixed((self.camera_ms - self.start_ms) / 1000, 3)
  write(
    self.at("timecode"),
    "#" + self.cursor.to_string() + " · " + elapsed + " s",
  )
  if self.mode == Paused || (self.mode == Follow && self.stopped) {
    self.controls()
  }
}

///|
async fn Observation::load_viewer(self : Observation) -> Unit {
  let assets = @host.wait(() => invoke(prop(self.engine, "loadAssets"), []))
  guard self.active() else { return }
  self.viewer = @host.checked(() => {
    @host.make(prop(self.engine, "E1Viewer"), [
      node(self.root, "#e1-obs-scene canvas"),
      assets,
    ])
  })
  call_void(self.viewer, "setView", [v("front")])
  self.xml = @host.text(assets, "xml.documentElement.outerHTML")
  self.names = viewer_names(get(assets, "manifest.robot.joints"))
  let select = self.at("joint")
  for name in self.names {
    call_void(select, "add", [@host.create("Option", [v(name), v(name)])])
  }
  put(select, "value", v("l_arm_elbow_pitch_joint")) |> ignore
}

///|
fn Observation::new(root : V, engine : V) -> Observation {
  let base = @host.text(global_value("globalThis"), "__MOONROBO_HOST_URL")
  {
    root,
    engine,
    api: base + "/api/e1-observation/",
    viewer: @host.absent,
    names: [],
    row: None,
    stamp: "",
    xml: "",
    rend: @host.absent,
    shadow: None,
    fold_curve: [],
    mode: Follow,
    status: "",
    latest: 0,
    start_ms: 0,
    stopped: false,
    cursor: 0,
    camera_ms: 0,
    replay_origin: 0,
    last_display: 0,
    request: 0,
    pending: false,
    poll_timer: 0,
    replay_timer: 0,
    closed: false,
  }
}

///|
fn mount_observation(root : V, bindings : V) -> V {
  let panel = Observation::new(root, prop(bindings, "dependency_0"))
  put(root, "innerHTML", v(observation_markup())) |> ignore
  panel.rend = prop(bindings, "dependency_2")
  let offsets = get(bindings, "dependency_4.default.offset_degrees")
  panel.fold_curve = Array::makei(scalar(offsets, "length").to_int(), i => {
    @host.number(@host.lookup(offsets, v(i)))
  })
  panel.connect_shadow()
  put(panel.at("joint"), "onchange", v(() => panel.angle())) |> ignore
  put(
    panel.at("view"),
    "onclick",
    v(() => call_void(panel.viewer, "setView", [v("front")])),
  )
  |> ignore
  put(
    panel.at("time"),
    "oninput",
    v(() => {
      let target = scalar(panel.at("time"), "valueAsNumber").to_int()
      panel.change(Paused)
      panel.show(target)
    }),
  )
  |> ignore
  put(panel.at("play"), "onclick", v(() => panel.toggle())) |> ignore
  put(
    panel.at("live"),
    "onclick",
    v(() => {
      panel.change(Follow)
      panel.cursor = 0
      if panel.next_live() is Some(next) {
        panel.show(next)
      }
    }),
  )
  |> ignore
  panel.poll()
  v(() => {
    panel.closed = true
    panel.cancel()
    invoke(global_value("clearTimeout"), [v(panel.poll_timer)]) |> ignore
    if exists(panel.viewer) {
      close_viewer(panel.viewer)
    }
  })
}
