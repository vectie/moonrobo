///|
priv struct Shadow {
  rig : Rig
  markers : Reach
  mut plane : TargetPlane
  mut path : ShadowPath?
  mut u : Int32
  mut v : Int32
}

///|
fn shadow_markup() -> String {
  (
    #|<section id="e1-obs-shadow" hidden>
    #|  <div class="e1-tools">
    #|    <label><span>Preview arm</span>
    #|      <select id="e1-obs-side"><option value="left">Left arm</option><option value="right">Right arm</option></select>
    #|    </label>
    #|    <strong id="e1-obs-source" role="status"></strong>
    #|    <span id="e1-obs-coords" translate="no"></span>
    #|  </div>
    #|  <p id="e1-obs-problem" role="status" hidden></p>
    #|  <div id="e1-obs-path" hidden>
    #|    <div class="e1-transport">
    #|      <span id="e1-obs-phase"></span>
    #|      <input type="range" min="0" max="40" step="1" id="e1-obs-step" aria-label="Approach, reach and return">
    #|    </div>
    #|    <div class="e1-tools">
    #|      <span>Tip miss at reach</span><strong id="e1-obs-miss" translate="no"></strong>
    #|      <span>Minimum plane clearance</span><strong id="e1-obs-clearance" translate="no"></strong>
    #|    </div>
    #|  </div>
    #|  <p id="e1-obs-instructions">Pick a point or use arrow keys. Scrub the simulated path. Only forearm clearance above a plane is estimated.</p>
    #|  <p id="e1-obs-optical" hidden>Choose a pixel for camera XYZ. A measured camera-to-base transform is needed to preview this reach.</p>
    #|  <details><summary>Use aligned depth for this frame</summary>
    #|    <label>Calibrated depth JSON<input type="file" id="e1-obs-depth" accept=".json,application/json"></label>
    #|  </details>
    #|</section>
  )
}

///|
fn Observation::measured(self : Observation, shadow : Shadow) -> Unit {
  shadow.path = None
  for mesh in [shadow.markers.tip, shadow.markers.mark] {
    put(mesh, "visible", v(false)) |> ignore
  }
  put(self.at("path"), "hidden", v(true)) |> ignore
  write(self.at("coords"), "")
  if self.row is Some(row) {
    call_void(self.viewer, "pose", [v(row)])
    call_void(self.viewer, "render", [])
  }
}

///|
fn Observation::discard_shadow(self : Observation) -> Unit {
  guard self.shadow is Some(shadow) else { return }
  self.measured(shadow)
  self.shadow = None
  for mesh in [shadow.markers.tip, shadow.markers.mark] {
    call_void(prop(self.viewer, "scene"), "remove", [mesh])
    call_void(prop(mesh, "material"), "dispose", [])
    call_void(prop(mesh, "geometry"), "dispose", [])
  }
  for id in ["shadow", "board", "previewing"] {
    put(self.at(id), "hidden", v(true)) |> ignore
  }
  write(self.at("reach"), "Preview reach")
  put(self.at("inspect"), "disabled", v(false)) |> ignore
}

///|
fn Observation::step_shadow(self : Observation, step : Int32) -> Unit {
  guard self.shadow is Some(shadow) && shadow.path is Some(path) else { return }
  let sample = path.sample(step)
  for
    (mesh, p) in [
      (shadow.markers.tip, sample.point),
      (shadow.markers.mark, path.target),
    ] {
    put(mesh, "visible", v(true)) |> ignore
    call_void(prop(mesh, "position"), "set", [v(p.x), v(p.y), v(p.z)])
  }
  call_void(self.viewer, "pose", [v(FixedArray::makei(30, i => sample.row[i]))])
  call_void(self.viewer, "render", [])
  let phase = if step == 0 || step == 40 {
    "Measured pose"
  } else if step < 20 {
    "Approach"
  } else if step == 20 {
    "Reach"
  } else {
    "Return"
  }
  write(self.at("phase"), phase)
  put(self.at("step"), "value", v(step)) |> ignore
}

///|
fn Observation::pick(self : Observation, u : Int32, y : Int32) -> Unit {
  guard self.shadow is Some(shadow) && self.row is Some(row) else { return }
  shadow.u = u.clamp(min=0, max=639)
  shadow.v = y.clamp(min=0, max=479)
  let style = prop(self.at("cross"), "style")
  put(style, "left", v(fixed((shadow.u.to_double() + 0.5) / 6.4, 3) + "%"))
  |> ignore
  put(style, "top", v(fixed((shadow.v.to_double() + 0.5) / 4.8, 3) + "%"))
  |> ignore
  let left = @host.text(self.at("side"), "value") == "left"
  let problem = self.at("problem")
  guard shadow.plane.lift(shadow.u, shadow.v) is Some(point) else {
    self.measured(shadow)
    put(problem, "hidden", v(false)) |> ignore
    write(problem, "No valid depth here. Pick another point.")
    return
  }
  let xyz = [point.x, point.y, point.z].map(x => fixed(1000 * x, 0)).join(" / ")
  write(
    self.at("coords"),
    "(" +
    shadow.u.to_string() +
    ", " +
    shadow.v.to_string() +
    ") → XYZ " +
    xyz +
    " mm",
  )
  put(problem, "hidden", v(true)) |> ignore
  guard shadow.plane.optical_to_base is Some(_) else { return }
  guard shadow.rig.shadow(
      row[:].to_owned(),
      left,
      point,
      shadow.plane.support_z_m,
    )
    is Some(path) else {
    self.measured(shadow)
    put(problem, "hidden", v(false)) |> ignore
    write(problem, "Cannot fit this pose.")
    return
  }
  shadow.path = Some(path)
  write(self.at("miss"), fixed(path.miss * 1000, 1) + " mm")
  write(self.at("clearance"), fixed(path.clearance * 1000, 1) + " mm")
  put(problem, "hidden", v(path.clearance > 0 && path.miss <= 0.002)) |> ignore
  if path.clearance <= 0 {
    write(problem, "The forearm intersects the support plane.")
  } else if path.miss > 0.002 {
    write(problem, "The fitted tip misses the target by more than 2 mm.")
  }
  put(self.at("path"), "hidden", v(false)) |> ignore
  self.step_shadow(20)
}

///|
fn Observation::depth_mode(self : Observation, optical : Bool) -> Unit {
  put(self.at("previewing"), "hidden", v(optical)) |> ignore
  put(self.at("instructions"), "hidden", v(optical)) |> ignore
  put(prop(self.at("side"), "parentElement"), "hidden", v(optical)) |> ignore
  put(self.at("optical"), "hidden", v(!optical)) |> ignore
  write(
    self.at("reach"),
    if optical {
      "Close depth"
    } else {
      "Discard preview"
    },
  )
}

///|
fn Observation::begin_shadow(
  self : Observation,
  inspect~ : Bool = false,
) -> Unit {
  if self.shadow is Some(_) {
    self.change(Paused)
    return
  }
  guard self.row is Some(_) &&
    self.cursor > 0 &&
    load_rig(self.xml, self.names) is Some(rig) else {
    return
  }
  self.change(Paused)
  put(self.at("time"), "value", v(self.cursor)) |> ignore
  self.shadow = Some({
    rig,
    markers: new_reach(self.viewer, self.rend),
    plane: practice_plane(),
    path: None,
    u: 0,
    v: 0,
  })
  put(self.at("shadow"), "hidden", v(false)) |> ignore
  put(self.at("inspect"), "disabled", v(true)) |> ignore
  self.depth_mode(inspect)
  if inspect {
    self.inspect_depth()
    return
  }
  put(self.at("board"), "hidden", v(false)) |> ignore
  write(self.at("source"), "Virtual target plane · 350 mm forward")
  put(self.at("board"), "className", v("e1-practice")) |> ignore
  self.pick(
    if @host.text(self.at("side"), "value") == "left" {
      170
    } else {
      469
    },
    290,
  )
}

///|
fn decode_plane(data : String, stamp : String) -> TargetPlane? {
  let input : RegisteredDepth = @json.from_json(@json.parse(data)) catch {
    _ => return None
  }
  registered_plane(input, stamp)
}

///|
fn Observation::import_depth(self : Observation, file : V) -> Unit {
  guard self.shadow is Some(shadow) else { return }
  self.request += 1
  let ticket = self.request
  self.measured(shadow)
  put(self.at("board"), "hidden", v(true)) |> ignore
  put(self.at("problem"), "hidden", v(true)) |> ignore
  write(self.at("source"), "Reading aligned depth…")
  @host.promise(() => {
    let result = @host.wrap_async(() => @host.wait(() => call(file, "text", [])))
    guard self.active() && ticket == self.request else { return @host.undef() }
    guard result is Ok(data) &&
      decode_plane(@host.string(data), self.stamp) is Some(plane) else {
      write(
        self.at("source"),
        "Choose calibrated depth for this exact frame with a stationary camera.",
      )
      return @host.undef()
    }
    shadow.plane = plane
    self.depth_mode(false)
    put(self.at("board"), "className", v("")) |> ignore
    put(self.at("board"), "hidden", v(false)) |> ignore
    write(self.at("source"), "Imported depth · base coordinates")
    self.pick(shadow.u, shadow.v)
    @host.undef()
  })
  |> ignore
}

///|
fn Observation::connect_shadow(self : Observation) -> Unit {
  let board = self.at("board")
  put(self.at("reach"), "onclick", v(() => self.begin_shadow())) |> ignore
  put(self.at("inspect"), "onclick", v(() => self.begin_shadow(inspect=true)))
  |> ignore
  put(
    self.at("step"),
    "oninput",
    v(() => self.step_shadow(scalar(self.at("step"), "valueAsNumber").to_int())),
  )
  |> ignore
  put(
    self.at("side"),
    "onchange",
    v(() => {
      if self.shadow is Some(s) && !truthy(prop(board, "hidden")) {
        self.pick(if s.plane.depth is None { 639 - s.u } else { s.u }, s.v)
      }
    }),
  )
  |> ignore
  put(
    board,
    "onclick",
    v((event : V) => {
      guard scalar(event, "detail") > 0 else { return }
      let rect = call(board, "getBoundingClientRect", [])
      let x = (scalar(event, "clientX") - scalar(rect, "left")) /
        scalar(rect, "width")
      let y = (scalar(event, "clientY") - scalar(rect, "top")) /
        scalar(rect, "height")
      self.pick((x * 640).to_int(), (y * 480).to_int())
    }),
  )
  |> ignore
  put(
    board,
    "onkeydown",
    v((event : V) => {
      guard self.shadow is Some(s) else { return }
      let d = if truthy(prop(event, "shiftKey")) { 1 } else { 8 }
      let (dx, dy) = match @host.text(event, "key") {
        "ArrowLeft" => (-d, 0)
        "ArrowRight" => (d, 0)
        "ArrowUp" => (0, -d)
        "ArrowDown" => (0, d)
        _ => return
      }
      call_void(event, "preventDefault", [])
      self.pick(s.u + dx, s.v + dy)
    }),
  )
  |> ignore
  let input = self.at("depth")
  put(
    input,
    "onchange",
    v(() => {
      let file = get(input, "files.0")
      if exists(file) {
        put(input, "value", v("")) |> ignore
        self.import_depth(file)
      }
    }),
  )
  |> ignore
}
