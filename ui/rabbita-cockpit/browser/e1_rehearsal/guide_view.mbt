///|
priv struct GuideView {
  rail : V
  block : V
  camera : @geo.Vec3
  target : @geo.Vec3
}

///|
fn place(vertex : V, p : @geo.Vec3) -> Unit {
  call_void(vertex, "set", [v(p.x), v(p.y), v(p.z)])
}

///|
fn read_vertex(vertex : V) -> @geo.Vec3 {
  @geo.vec3(scalar(vertex, "x"), scalar(vertex, "y"), scalar(vertex, "z"))
}

///|
fn Observation::guide_view(
  self : Observation,
  guide : Guide,
  left : Bool,
) -> GuideView {
  fn box(half : @geo.Vec3, color : Int32) -> V {
    let geometry = make(prop(self.rend, "BoxGeometry"), [
      v(half.x * 2),
      v(half.y * 2),
      v(half.z * 2),
    ])
    let material = make(prop(self.rend, "MeshStandardMaterial"), [
      obj([("color", v(color))]),
    ])
    let mesh = make(prop(self.rend, "Mesh"), [geometry, material])
    call_void(prop(mesh, "quaternion"), "set", [
      v(0),
      v(0),
      v(@math.sin(guide.yaw / 2)),
      v(@math.cos(guide.yaw / 2)),
    ])
    call_void(prop(self.viewer, "scene"), "add", [mesh])
    mesh
  }
  let eye = get(self.viewer, "camera.position")
  let center = get(self.viewer, "controls.target")
  let view = {
    rail: box(rail_half, 0x486577),
    block: box(block_half, 0xed7826),
    camera: read_vertex(eye),
    target: read_vertex(center),
  }
  place(prop(view.rail, "position"), guide.world(rail_center))
  place(prop(view.block, "position"), guide.world(@geo.vec3(0.35, 0, 0)))
  place(
    eye,
    guide.world(@geo.vec3(0.76, if left { 1.26 } else { -1.26 }, 0.36)),
  )
  place(center, guide.world(@geo.vec3(0.22, 0, 0.02)))
  call_void(prop(self.viewer, "controls"), "update", [])
  view
}

///|
fn GuideView::close(self : GuideView, viewer : V) -> Unit {
  for mesh in [self.rail, self.block] {
    call_void(prop(viewer, "scene"), "remove", [mesh])
    call_void(prop(mesh, "material"), "dispose", [])
    call_void(prop(mesh, "geometry"), "dispose", [])
  }
  place(get(viewer, "camera.position"), self.camera)
  place(get(viewer, "controls.target"), self.target)
  call_void(prop(viewer, "controls"), "update", [])
}

///|
fn guide_mm(x : Double) -> String {
  fixed(x * 1000, 1) + " mm"
}

///|
fn Observation::display_block(
  self : Observation,
  view : GuideView,
  trial : PushTrial,
  tick : Int32,
) -> Unit {
  let sample = trial.block[tick]
  place(
    prop(view.block, "position"),
    trial.guide.world(@geo.vec3(sample.x, 0, 0)),
  )
  write(self.at("coords"), "X = " + guide_mm(sample.x))
  write(
    self.at("source"),
    if sample.touching {
      "In contact"
    } else {
      "Separated"
    },
  )
}

///|
fn Observation::preview_push(
  self : Observation,
  s : Shadow,
  row : Array[Double],
  left : Bool,
) -> Unit {
  let start = scalar(self.at("block"), "value") / 1000
  write(self.at("source"), "")
  guard s.rig.push(row, left, start) is Some(trial) else {
    write(
      self.at("problem"),
      "Cannot approach the guide from this pose. Choose another arm or frame.",
    )
    put(self.at("problem"), "hidden", v(false)) |> ignore
    return
  }
  s.guide = Some(self.guide_view(trial.guide, left))
  let final_x = trial.block[trial.block.length() - 1].x
  fn event(tick : Int32?) {
    match tick {
      Some(step) => fixed(step.to_double() / 10, 1) + " s"
      None => "—"
    }
  }
  write(
    self.at("touch"),
    if trial.first_touch is None {
      "No contact"
    } else {
      event(trial.first_touch)
    },
  )
  write(self.at("release"), event(trial.release))
  write(self.at("travel"), guide_mm(final_x - start))
  write(self.at("final"), guide_mm(final_x))
  self.show_motion(s, Slide(trial), trial.arm.length() - 1)
}
