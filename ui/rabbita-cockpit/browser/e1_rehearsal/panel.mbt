///|
using @hand {
  type Rig,
  type Preview,
  type LookAtHand,
  type HandCamera,
  load_rig,
  forearm_tip,
}

///|
using @host {
  type V,
  v,
  call,
  call_void,
  prop,
  put,
  get,
  make,
  invoke,
  obj,
  scalar,
  truthy,
  exists,
  global_value,
}

///|
priv struct Panel {
  root : V
  viewer : V
  video : VideoPair
  names : Array[String]
  rig : Rig
  reach : Reach
  lift : Recording
  mut source : Recording
  mut cursor : Int32
  mut left : Bool
  mut timer : Int32
  mut request : Int32
}

///|
fn panel_markup() -> String {
  (
    #|<div class="e1-tools">
    #|  <strong>Noetix E1 · 50 Hz</strong>
    #|  <span id="e1-kind"></span><span id="e1-clip" translate="no"></span>
    #|  <strong id="e1-preview" hidden>Edited pose · simulation only</strong>
    #|  <button type="button" id="e1-bundled" hidden>Use sample lift</button>
    #|</div>
    #|<div class="e1-pair">
    #|  <div class="e1-scene">
    #|    <canvas tabindex="0" aria-label="E1 pose · drag to orbit"></canvas>
    #|    <button type="button" id="e1-view">Reset view</button>
    #|  </div>
    #|  <video aria-label="Local video" muted playsinline preload="auto" hidden></video>
    #|  <div class="e1-inspector">
    #|    <div class="e1-tools">
    #|      <label><span>Inspect arm</span>
    #|        <select id="e1-side"><option value="left">Left arm</option><option value="right">Right arm</option></select>
    #|      </label>
    #|      <button type="button" id="e1-peak">Peak elbow bend</button>
    #|    </div>
    #|    <dl>
    #|      <div><dt>Shoulder pitch</dt><dd id="e1-shoulder"></dd></div>
    #|      <div><dt>Elbow pitch</dt><dd id="e1-angle"></dd></div>
    #|      <div><dt>Elbow range</dt><dd id="e1-range"></dd></div>
    #|      <div><dt>Tip XYZ (mm)</dt><dd id="e1-tip"></dd></div>
    #|      <div id="e1-policy" hidden><dt>Raw / unsent</dt><dd id="e1-candidates"></dd></div>
    #|    </dl>
    #|    <div class="e1-adjust">
    #|      <label><span>Simulated joint</span>
    #|        <select id="e1-axis">
    #|          <option value="elbow_pitch">Elbow pitch</option><option value="elbow_yaw">Elbow yaw</option>
    #|          <option value="shoulder_pitch">Shoulder pitch</option><option value="shoulder_roll">Shoulder roll</option>
    #|          <option value="shoulder_yaw">Shoulder yaw</option><option value="waist_yaw">Waist yaw</option>
    #|        </select>
    #|      </label>
    #|      <label><span id="e1-delta" translate="no"></span>
    #|        <input id="e1-adjust" type="range" step="0.1" aria-label="Preview angle in degrees">
    #|      </label>
    #|    </div>
    #|    <div class="e1-tools">
    #|      <button type="button" id="e1-mark">Mark tip</button>
    #|      <button type="button" id="e1-fit" disabled>Fit arm</button>
    #|      <button type="button" id="e1-reset" disabled>Discard edits</button>
    #|    </div>
    #|    <p id="e1-goal" hidden><span>Target frame · tip distance</span> <strong id="e1-miss" translate="no"></strong></p>
    #|    <p>Mark the tip, seek to a nearby frame and fit the arm. Seeking clears edits.</p>
    #|    <p>Geometry only. Contact and grasp are untested.</p>
    #|  </div>
    #|</div>
    #|<div class="e1-transport">
    #|  <button type="button" id="e1-play">Play</button>
    #|  <input type="range" min="0" step="1" value="0" id="e1-time" aria-label="Replay frame">
    #|  <span id="e1-timecode" translate="no"></span>
    #|</div>
    #|<div class="e1-files">
    #|  <div>
    #|    <label>Recorded E1 actor trace<input type="file" id="e1-tape" accept=".json,application/json"></label>
    #|    <p id="e1-import-status" role="status">Use an unpublished policy replay JSON file.</p>
    #|  </div>
  )
}

///|
fn node(root : V, selector : String) -> V {
  call(root, "querySelector", [v(selector)])
}

///|
fn write(el : V, value : String) -> Unit {
  put(el, "textContent", v(value)) |> ignore
}

///|
fn fixed(n : Double, places : Int32) -> String {
  @host.string(call(v(n), "toFixed", [v(places)]))
}

///|
fn degrees(angle : Double) -> String {
  fixed(angle * 180.0 / @math.PI, 1) + "°"
}

///|
fn Panel::at(self : Panel, id : String) -> V {
  node(self.root, "#e1-" + id)
}

///|
fn Panel::render(self : Panel) -> Unit {
  let index = self.cursor
  let column = elbow_column(self.names, self.left)
  let pitch = if self.left {
    "l_arm_shoulder_pitch_joint"
  } else {
    "r_arm_shoulder_pitch_joint"
  }
  guard self.rig.preview(self.source.rows[index], self.reach.edits, self.left)
    is Some({ row, point, .. }) else {
    return
  }
  let mm = [point.x, point.y, point.z].map(x => fixed(1000 * x, 0))
  write(self.at("tip"), mm.join(" / "))
  // The lift travels several metres. Follow the base in the viewer only,
  // so measurements and annotations remain in recording coordinates.
  put(self.viewer, "anchor", v(([row[0], row[1]] : FixedArray[Double])))
  |> ignore
  self.render_reach(row, point)
  call_void(self.viewer, "pose", [
    v(FixedArray::makei(row.length(), i => row[i])),
  ])
  call_void(self.viewer, "render", [])
  write(self.at("angle"), degrees(row[column]))
  let (lo, hi) = self.rig.limits(self.names[column - 7]).unwrap()
  write(self.at("range"), degrees(lo) + " … " + degrees(hi))
  write(
    self.at("shoulder"),
    degrees(row[7 + self.names.search(pitch).unwrap()]),
  )
  if self.source.candidates is Some(pairs) {
    let (raw, constrained) = pairs[index]
    write(
      self.at("candidates"),
      degrees(raw[column]) + " / " + degrees(constrained[column]),
    )
  }
  put(self.at("time"), "value", v(index)) |> ignore
  let seconds = fixed(index.to_double() / 50.0, 2)
  write(self.at("timecode"), "#" + index.to_string() + " · " + seconds + " s")
  self.video.sync(index * 20, self.timer != 0)
}

///|
fn Panel::pause(self : Panel) -> Unit {
  if self.timer != 0 {
    invoke(global_value("cancelAnimationFrame"), [v(self.timer)]) |> ignore
    self.timer = 0
    write(self.at("play"), "Play")
    self.video.sync(self.cursor * 20, false)
  }
}

///|
fn Panel::seek(self : Panel, frame : Int32) -> Unit {
  self.pause()
  self.reach.edits.clear()
  self.cursor = frame
  self.render()
}

///|
fn Panel::toggle_play(self : Panel) -> Unit {
  if self.timer != 0 {
    self.pause()
    return
  }
  let last = self.source.rows.length() - 1
  if self.cursor == last {
    self.seek(0)
  } else if !self.reach.edits.is_empty() {
    self.seek(self.cursor)
  }
  let start = @host.number(call(global_value("performance"), "now", [])) -
    self.cursor.to_double() * 20
  fn tick(now : Double) -> Unit {
    let next = ((now - start) / 20.0).to_int().clamp(min=self.cursor, max=last)
    if next != self.cursor {
      self.cursor = next
      self.render()
    }
    if next == last {
      self.pause()
    } else {
      self.timer = @host.number(
        invoke(global_value("requestAnimationFrame"), [v(tick)]),
      ).to_int()
    }
  }
  write(self.at("play"), "Pause")
  tick(start + self.cursor.to_double() * 20)
}

///|
fn Panel::select(self : Panel, source : Recording) -> Unit {
  self.pause()
  self.video.clear()
  self.reach.target = None
  write(self.at("mark"), "Mark tip")
  self.source = source
  let built_in = source.candidates is None
  write(
    self.at("kind"),
    if built_in {
      "Simulated lift"
    } else {
      "Recorded input · fixed base"
    },
  )
  write(self.at("clip"), source.id)
  put(self.at("bundled"), "hidden", v(built_in)) |> ignore
  put(self.at("policy"), "hidden", v(built_in)) |> ignore
  put(self.at("time"), "max", v(source.rows.length() - 1)) |> ignore
  call_void(self.viewer, "setView", [v("front")])
  self.seek(0)
}

///|
fn Panel::load(self : Panel, file : V, parser : V, names : V) -> V {
  self.pause()
  self.request += 1
  let ticket = self.request
  write(self.at("import-status"), "Reading recording…")
  @host.promise(() => {
    let source = local_recording(parser, names, file) catch {
      _ => {
        if ticket == self.request {
          write(
            self.at("import-status"),
            "Cannot read this E1 trace. The previous recording is still selected.",
          )
        }
        return @host.undef()
      }
    }
    if ticket == self.request {
      self.select(source)
      write(
        self.at("import-status"),
        "Recorded input selected. Predictions were never sent.",
      )
    }
    @host.undef()
  })
}

///|
fn Panel::connect(self : Panel, parser : V, names : V) -> Unit {
  self.select(self.lift)
  put(self.at("play"), "onclick", v(() => self.toggle_play())) |> ignore
  put(
    self.at("time"),
    "oninput",
    v(() => self.seek(scalar(self.at("time"), "valueAsNumber").to_int())),
  )
  |> ignore
  put(
    self.at("peak"),
    "onclick",
    v(() => self.seek(self.source.peak(elbow_column(self.names, self.left)))),
  )
  |> ignore
  put(
    self.at("side"),
    "onchange",
    v(() => {
      self.left = @host.text(self.at("side"), "value") == "left"
      self.reach.target = None
      write(self.at("mark"), "Mark tip")
      self.seek(self.cursor)
    }),
  )
  |> ignore
  put(
    self.at("view"),
    "onclick",
    v(() => call_void(self.viewer, "setView", [v("front")])),
  )
  |> ignore
  put(
    self.at("tape"),
    "onchange",
    v(() => {
      let file = get(self.at("tape"), "files.0")
      if exists(file) {
        put(self.at("tape"), "value", v("")) |> ignore
        self.load(file, parser, names) |> ignore
      }
    }),
  )
  |> ignore
  put(
    self.at("bundled"),
    "onclick",
    v(() => {
      self.request += 1
      self.select(self.lift)
      write(
        self.at("import-status"),
        "Use an unpublished policy replay JSON file.",
      )
    }),
  )
  |> ignore
}

///|
fn Panel::close(self : Panel) -> Unit {
  self.request += 1
  self.pause()
  self.video.clear()
  close_viewer(self.viewer)
}

///|
fn close_viewer(viewer : V) -> Unit {
  for name in ["visibility", "observer"] {
    call_void(prop(viewer, name), "disconnect", [])
  }
  for name in ["controls", "renderer"] {
    @host.optional_method(prop(viewer, name), "dispose", []) |> ignore
  }
}

///|
fn viewer_names(joints : V) -> Array[String] {
  Array::makei(23, i => @host.string(@host.lookup(joints, v(i))))
}

///|
fn mount(root : V, bindings : V) -> V {
  @host.promise(() => {
    let engine = prop(bindings, "dependency_0")
    let assets = @host.wait(() => invoke(prop(engine, "loadAssets"), []))
    let lift = bundled_lift(engine)
    guard truthy(prop(root, "isConnected")) else { return @host.undef() }
    let joints = get(assets, "manifest.robot.joints")
    let names = viewer_names(joints)
    let xml = @host.text(assets, "xml.documentElement.outerHTML")
    guard load_rig(xml, names) is Some(rig) else {
      fail("E1 scene unavailable")
    }
    put(root, "innerHTML", v(panel_markup() + video_markup() + "</div>"))
    |> ignore
    let viewer = @host.checked(() => {
      make(prop(engine, "E1Viewer"), [node(root, "canvas"), assets])
    })
    let panel : Panel = {
      root,
      viewer,
      video: mount_video(root),
      rig,
      reach: new_reach(viewer, prop(bindings, "dependency_2")),
      names,
      lift,
      source: lift,
      cursor: 0,
      left: true,
      timer: 0,
      request: 0,
    }
    panel.connect(get(bindings, "dependency_1.parsePolicyReplay"), joints)
    panel.connect_reach()
    v(() => panel.close())
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  obj([
    ("mountRehearsal", v((root : V) => mount(root, bindings))),
    ("mountObservation", v((root : V) => mount_observation(root, bindings))),
  ])
}
