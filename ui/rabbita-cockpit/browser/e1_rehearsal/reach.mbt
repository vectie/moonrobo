///|
/// A mark deliberately survives a seek within this arm and recording.
/// Joint edits belong to just one sample.
priv struct Reach {
  tip : @host.V
  mark : @host.V
  mut target : (Int32, @geo.Vec3)?
  mut edits : Map[String, Double]
}

///|
fn new_reach(viewer : @host.V, rend : @host.V) -> Reach {
  fn marker(radius : Double, color : Int32) -> @host.V {
    let geometry = @host.make(@host.prop(rend, "SphereGeometry"), [
      @host.v(radius),
      @host.v(16),
      @host.v(12),
    ])
    let paint = @host.make(@host.prop(rend, "MeshBasicMaterial"), [
      @host.obj([("color", @host.v(color))]),
    ])
    let mesh = @host.make(@host.prop(rend, "Mesh"), [geometry, paint])
    @host.call_void(@host.prop(viewer, "scene"), "add", [mesh])
    mesh
  }
  {
    tip: marker(0.026, 0x1464d2),
    mark: marker(0.020, 0xef7515),
    target: None,
    edits: {},
  }
}

///|
fn Panel::axis(self : Panel) -> String {
  let key = @host.text(self.at("axis"), "value")
  match key {
    "waist_yaw" => "waist_yaw_joint"
    _ => (if self.left { "l_arm_" } else { "r_arm_" }) + key + "_joint"
  }
}

///|
fn Panel::render_reach(
  self : Panel,
  row : Array[Double],
  point : @geo.Vec3,
) -> Unit {
  fn place(mesh : @host.V, p : @geo.Vec3) {
    @host.call_void(@host.prop(mesh, "position"), "set", [
      @host.v(p.x - row[0]),
      @host.v(p.y - row[1]),
      @host.v(p.z),
    ])
  }
  place(self.reach.tip, point)
  let marked = self.reach.target is Some(_)
  @host.put(self.reach.mark, "visible", @host.v(marked)) |> ignore
  @host.put(self.at("goal"), "hidden", @host.v(!marked)) |> ignore
  @host.put(self.at("fit"), "disabled", @host.v(!marked)) |> ignore
  let original = self.reach.edits.is_empty()
  @host.put(self.at("reset"), "disabled", @host.v(original)) |> ignore
  @host.put(self.at("preview"), "hidden", @host.v(original)) |> ignore
  if self.reach.target is Some((sample, goal)) {
    place(self.reach.mark, goal)
    let residual = fixed(point.sub(goal).length() * 1000, 1)
    write(self.at("miss"), "#" + sample.to_string() + " · " + residual + " mm")
  }
  let axis = self.axis()
  let (lower, upper) = self.rig.limits(axis).unwrap()
  let index = 7 + self.names.search(axis).unwrap()
  let slider = self.at("adjust")
  let scale = 180.0 / @math.PI
  // HTML steps start at min. Align the grid to tenths of a degree so
  // keyboard users can reach 0° exactly even with radian joint stops.
  @host.put(slider, "min", @host.v((lower * scale * 10).ceil() / 10)) |> ignore
  @host.put(slider, "max", @host.v((upper * scale * 10).floor() / 10)) |> ignore
  @host.put(slider, "value", @host.v(row[index] * scale)) |> ignore
  @host.call_void(slider, "setAttribute", [
    @host.v("aria-valuetext"),
    @host.v(degrees(row[index])),
  ])
  let before = self.source.rows[self.cursor][index]
  write(
    self.at("delta"),
    if before == row[index] {
      degrees(before)
    } else {
      degrees(before) + " → " + degrees(row[index])
    },
  )
}

///|
fn Panel::connect_reach(self : Panel) -> Unit {
  @host.put(
    self.at("axis"),
    "onchange",
    @host.v(() => {
      self.pause()
      self.render()
    }),
  )
  |> ignore
  @host.put(
    self.at("adjust"),
    "oninput",
    @host.v(() => {
      self.pause()
      let degrees = @host.scalar(self.at("adjust"), "valueAsNumber")
      self.reach.edits[self.axis()] = degrees * @math.PI / 180
      self.render()
    }),
  )
  |> ignore
  @host.put(self.at("reset"), "onclick", @host.v(() => self.seek(self.cursor)))
  |> ignore
  @host.put(
    self.at("mark"),
    "onclick",
    @host.v(() => {
      self.pause()
      let row = self.source.rows[self.cursor]
      if self.reach.target is Some(_) {
        self.reach.target = None
        write(self.at("mark"), "Mark tip")
      } else if self.rig.preview(row, self.reach.edits, self.left) is Some(pose) {
        self.reach.target = Some((self.cursor, pose.point))
        write(self.at("mark"), "Clear target")
      }
      self.render()
    }),
  )
  |> ignore
  @host.put(
    self.at("fit"),
    "onclick",
    @host.v(() => {
      self.pause()
      if self.reach.target is Some((_, goal)) {
        self.reach.edits = self.rig.fit(
          self.source.rows[self.cursor],
          self.reach.edits,
          self.left,
          goal,
        )
        self.render()
      }
    }),
  )
  |> ignore
}
