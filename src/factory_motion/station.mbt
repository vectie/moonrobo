///|
/// The floor frame and extents match the Factory 01 workcell drawing.
/// MoonPhys uses metres and half extents.
priv struct Solid {
  shape : @phys.CollisionShape
  pose : @geo.Transform3
}

///|
fn block(name : String, centre : @geo.Vec3, half : @geo.Vec3) -> Solid {
  {
    shape: @phys.collision_box(name, half),
    pose: @geo.transform3(@geo.identity_basis3(), centre),
  }
}

///|
fn hardware(
  name : String,
  x0 : Double,
  x1 : Double,
  y0 : Double,
  y1 : Double,
  z0 : Double,
  z1 : Double,
) -> Solid {
  block(
    name,
    @geo.vec3(x0 + x1, y0 + y1, z0 + z1).scale(0.0005),
    @geo.vec3(x1 - x0, y1 - y0, z1 - z0).scale(0.0005),
  )
}

///|
/// Open rectangles. The PCBA seat itself is an intended mating surface.
/// Side rails are checked during approach, lift and traverse.
fn rim(
  obstacles : Array[Solid],
  id : String,
  centre : @geo.Vec3,
  outer_x : Double,
  outer_y : Double,
  top : Double,
  wall : Double,
) -> Unit {
  let height = (top - 0.780).max(0.001)
  let p = @geo.vec3(centre.x, centre.y, top - height / 2)
  for sign in [-1.0, 1.0] {
    obstacles.push(
      block(
        id + "-x",
        p.add(@geo.vec3(sign * (outer_x - wall) / 2, 0, 0)),
        @geo.vec3(wall, outer_y, height).scale(0.5),
      ),
    )
    obstacles.push(
      block(
        id + "-y",
        p.add(@geo.vec3(0, sign * (outer_y - wall) / 2, 0)),
        @geo.vec3(outer_x, wall, height).scale(0.5),
      ),
    )
  }
}

///|
fn station(job : Job, c : Scenario, clearance : Clearance) -> Array[Solid] {
  let deck = hardware("deck", 0, 670, -50, 450, 760, 780)
  let objects = [
    hardware("mount", 14, 126, -35, 77, 780, 794),
    hardware("camera-post", 600, 630, 340, 370, 780, 1040),
    hardware("feeder", 570, 650, 70, 175, 780, 805),
    hardware("inspection", 340, 588, 283, 427, 780, 787),
  ]
  let from = metres(c.pick_mm)
  let to = metres(c.place_mm)
  let board = metres(job.board_mm)
  let tray = block(
    "tray",
    from,
    @geo.vec3(board.x + 0.012, board.y + 0.012, 0).scale(0.5),
  )
  let console = job.product_id == "robot-console"
  let nest = if console {
    block(
      "rear-shell",
      to.add(@geo.vec3(0, 0.0195, 0)),
      @geo.vec3(0.23230, 0.11569, 0).scale(0.5),
    )
  } else {
    block(
      "fixture",
      to,
      @geo.vec3(board.x + 0.008, board.y + 0.008, 0).scale(0.5),
    )
  }
  // Station hardware can interfere even when the moving board clears it.
  // Compare the outer XY footprints of all deck-mounted equipment.
  for part in [tray, nest] {
    let name = part.shape.shape_id
    let h = part.shape.half_extents_m
    let p = part.pose.translation
    let d = p.sub(deck.pose.translation)
    let side = deck.shape.half_extents_m.sub(h)
    clearance.record(
      (side.x - d.x.abs()).min(side.y - d.y.abs()),
      name,
      "deck-edge",
    )
    clearance.record(d.z - side.z - board.z, name, "deck-height")
    for fixed in objects {
      clearance.footprint(part, fixed)
    }
  }
  clearance.footprint(tray, nest)
  objects.push(deck)
  objects.push(hardware("camera-arm", 444, 630, 340, 370, 1040, 1070))
  objects.push(hardware("lens", 444, 484, 335, 375, 990, 1040))
  rim(
    objects,
    "tray",
    from,
    tray.shape.half_extents_m.x * 2,
    tray.shape.half_extents_m.y * 2,
    from.z + 0.004,
    0.004,
  )
  rim(
    objects,
    nest.shape.shape_id,
    nest.pose.translation,
    nest.shape.half_extents_m.x * 2,
    nest.shape.half_extents_m.y * 2,
    to.z + (if console { 0.0234 } else { 0.004 }),
    0.002,
  )
  if c.platform == "t1" {
    objects.push(hardware("torso", -90, 90, -155, 155, 930, 1280))
  }
  objects
}

///|
/// Exact axis-aligned box gap for the nominal aligned board transfer.
/// A separating-axis contact test alone may report the first separating
/// coordinate, underestimating the gap to a diagonally distant box.
fn box_gap(a : Solid, b : Solid) -> Double {
  let d = a.pose.translation.sub(b.pose.translation)
  let h = a.shape.half_extents_m.add(b.shape.half_extents_m)
  let x = d.x.abs() - h.x
  let y = d.y.abs() - h.y
  let z = d.z.abs() - h.z
  let distance = @geo.vec3(x.max(0), y.max(0), z.max(0)).length()
  distance + x.max(y).max(z).min(0)
}

///|
priv struct Clearance {
  mut gap : Double
  mut pair : String
}

///|
fn Clearance::record(
  self : Clearance,
  value : Double,
  a : String,
  b : String,
) -> Unit {
  if value < self.gap {
    self.gap = value
    self.pair = a + "/" + b
  }
}

///|
fn Clearance::footprint(self : Clearance, a : Solid, b : Solid) -> Unit {
  let d = a.pose.translation.sub(b.pose.translation)
  let half = a.shape.half_extents_m.add(b.shape.half_extents_m)
  let dx = d.x.abs() - half.x
  let dy = d.y.abs() - half.y
  let gap = @geo.vec3(dx.max(0), dy.max(0), 0).length() + dx.max(dy).min(0)
  self.record(gap, a.shape.shape_id, b.shape.shape_id)
}

///|
/// Cover a segment with enclosing spheres. Each radius includes half
/// the spacing in quadrature, so narrow obstacles between centres count.
fn Clearance::sweep_link(
  self : Clearance,
  name : String,
  a : @geo.Vec3,
  b : @geo.Vec3,
  radius : Double,
  objects : Array[Solid],
) -> Unit {
  let segment = b.sub(a)
  let count = 8
  let step = segment.scale(1.0 / count.to_double())
  let ball = @phys.collision_sphere(
    name,
    (radius * radius + step.length_squared() / 4).sqrt(),
  )
  for i in 0..<=count {
    let pose = @geo.transform3(
      @geo.identity_basis3(),
      a.add(step.scale(i.to_double())),
    )
    for solid in objects {
      let hit = @phys.collision_pair_contact(
        ball,
        pose,
        solid.shape,
        solid.pose,
      )
      self.record(hit.separation_m, name, solid.shape.shape_id)
    }
  }
}

///|
fn Clearance::payload(
  self : Clearance,
  top : @geo.Vec3,
  board : @geo.Vec3,
  objects : Array[Solid],
) -> Unit {
  let load = block(
    "board",
    top.sub(@geo.vec3(0, 0, board.z / 2)),
    board.scale(0.5),
  )
  for solid in objects {
    self.record(box_gap(load, solid), "board", solid.shape.shape_id)
  }
  // Common pickup tool. Its 12 mm radius cup must stay on the board.
  self.record(board.x.min(board.y) / 2 - 0.012, "cup", "board-edge")
  self.sweep_link(
    "cup",
    top.add(@geo.vec3(0, 0, 0.014)),
    top.add(@geo.vec3(0, 0, 0.050)),
    0.012,
    objects,
  )
}

///|
fn Clearance::arm(self : Clearance, p : Pose, objects : Array[Solid]) -> Unit {
  let q = p.joints
  self.sweep_link("upper-arm", q[2], q[3], 0.038, objects)
  self.sweep_link("forearm", q[3], q[5], 0.032, objects)
  self.sweep_link("wrist", q[5], q[6], 0.0325, objects)
  self.sweep_link(
    "holder",
    q[6],
    p.tip.add(@geo.vec3(0, 0, 0.050)),
    0.022,
    objects,
  )
}
