///|
/// A level, one-axis guide. Local X is the horizontal projection of
/// base forward. The block may translate along X but cannot turn or lift.
priv struct Guide {
  origin : @geo.Vec3
  yaw : Double
}

///|
fn Guide::world(self : Guide, p : @geo.Vec3) -> @geo.Vec3 {
  self.origin.add(@geo.yaw_basis3(self.yaw).mul_vec3(p))
}

///|
fn Guide::in_guide(self : Guide, p : @geo.Vec3) -> @geo.Vec3 {
  @geo.yaw_basis3(-self.yaw).mul_vec3(p.sub(self.origin))
}

///|
priv struct BlockSample {
  x : Double
  touching : Bool
  speed : Double
}

///|
priv struct PushTrial {
  guide : Guide
  arm : Array[Preview]
  block : Array[BlockSample]
  first_touch : Int32?
  release : Int32?
}

///|
fn PushTrial::pose(self : PushTrial, tick : Int32) -> Preview {
  let last = self.arm.length() - 1
  self.arm[last - (last - tick).abs()]
}

///|
fn PushTrial::phase(self : PushTrial, tick : Int32) -> String {
  if tick == 0 || tick == self.block.length() - 1 {
    "Measured pose"
  } else if self.block[tick].touching {
    if self.first_touch == Some(tick) {
      "Touch"
    } else {
      "Push"
    }
  } else if self.release == Some(tick) {
    "Release"
  } else if tick >= self.arm.length() {
    "Retreat"
  } else {
    "Approach"
  }
}

///|
let block_half : @geo.Vec3 = @geo.vec3(0.034, 0.04, 0.05)

///|
let rail_half : @geo.Vec3 = @geo.vec3(0.14, 0.06, 0.008)

///|
let rail_center : @geo.Vec3 = @geo.vec3(0.44, 0, -0.058)

///|
let slider_shape : @phys.CollisionShape = @phys.collision_box(
  "slider", block_half,
)

///|
let rail_shape : @phys.CollisionShape = @phys.collision_box("guide", rail_half)

///|
let tip_shape : @phys.CollisionShape = @phys.collision_sphere("tip", 0.026)

///|
fn at_rest(p : @geo.Vec3) -> @geo.Transform3 {
  @geo.transform3(@geo.identity_basis3(), p)
}

///|
/// One 20 ms step per simulated pose. Integrate free sliding
/// under dry friction, then resolve closing speed in the moving tip's
/// frame. Only a normal push against the back face is supported.
fn BlockSample::advance(
  self : BlockSample,
  from : @geo.Vec3,
  to : @geo.Vec3,
) -> BlockSample? {
  let dt = 0.02
  let deceleration = 0.3 * 9.81
  let velocity = to.sub(from).scale(1 / dt)
  let mut speed = self.speed
  let mut x = self.x
  let t = dt.min(speed / deceleration)
  x += (speed - 0.5 * deceleration * t) * t
  speed = (speed - deceleration * dt).max(0)
  let tip = at_rest(to)
  if @phys.collision_pair_contact(
      tip_shape,
      tip,
      rail_shape,
      at_rest(rail_center),
    ).in_contact {
    return None
  }
  let box = at_rest(@geo.vec3(x, 0, 0))
  let hit = @phys.collision_pair_contact(slider_shape, box, tip_shape, tip)
  let touching = hit.in_contact
  if touching {
    guard hit.normal.x < -0.999 else { return None }
    let relative = @phys.rigid_body_state(
      "slider",
      0.1,
      0,
      box.translation,
      @geo.vec3(speed, 0, 0).sub(velocity),
    )
    let response = @phys.resolve_collision_manifold(
      relative,
      @phys.collision_contact_manifold("push", [hit]),
      @phys.material_contact_model("inelastic", 0, 0),
    )
    x = response.after.position.x
    speed = (response.after.velocity.x + velocity.x).max(0)
  }
  Some({ x, speed, touching, })
}

///|
/// Integrate the object forward even on retreat. Reversing the block's
/// samples along with the arm would silently attach it to the tool.
fn push_trace(
  guide : Guide,
  arm : Array[Preview],
  start : Double,
) -> PushTrial? {
  let block : Array[BlockSample] = [{ x: start, speed: 0, touching: false, }]
  let mut first_touch = None
  let mut release = None
  let last = arm.length() - 1
  let mut from = guide.in_guide(arm[0].point)
  for i in 1..<=(last * 2) {
    let to = guide.in_guide(arm[last - (last - i).abs()].point)
    let prior = block[i - 1]
    guard prior.advance(from, to) is Some(next) else { return None }
    if next.touching {
      if first_touch is None {
        first_touch = Some(i)
      }
      release = None
    } else if prior.touching {
      release = Some(i)
    }
    block.push(next)
    from = to
  }
  Some({ guide, arm, block, first_touch, release, })
}

///|
/// Same motion for every block placement. The achieved MoonPhys tip
/// drives the contact calculation.
fn Rig::push(
  self : Rig,
  row : Array[Double],
  left : Bool,
  start : Double,
) -> PushTrial? {
  guard row.length() == 30 else { return None }
  let orientation = @art.orientation(row[6], row[3], row[4], row[5]) catch {
    _ => return None
  }
  let yaw = @math.atan2(orientation.yx, orientation.xx)
  let root = @geo.vec3(row[0], row[1], row[2])
  let guide : Guide = {
    yaw,
    origin: root.add(
      @geo.yaw_basis3(yaw).mul_vec3(
        @geo.vec3(0, if left { 0.21 } else { -0.21 }, 0.08),
      ),
    ),
  }
  let inverse = @art.orientation(row[6], -row[3], -row[4], -row[5]) catch {
    _ => return None
  }
  let pre = guide.world(@geo.vec3(0.26, 0, 0))
  guard self.shadow(row, left, inverse.mul_vec3(pre.sub(root)), 0.03)
    is Some(approach) &&
    approach.miss <= 0.002 else {
    return None
  }
  let arm = approach.samples
  let prefix = if left { "l_arm_" } else { "r_arm_" }
  let mut edits = Map([])
  for joint, axis in self.editable {
    if joint.has_prefix(prefix) {
      edits[joint] = arm[20].row[axis.0]
    }
  }
  for i in 1..<=20 {
    let u = i.to_double() / 20
    let x = 0.26 + 0.12 * u * u * (3.0 - 2.0 * u)
    let goal = guide.world(@geo.vec3(x, 0, 0))
    edits = self.fit(row, edits, left, goal)
    guard self.preview(row, edits, left) is Some(pose) else { return None }
    arm.push(pose)
  }
  let poses = [arm[0]]
  for i in 1..<arm.length() {
    for part in 1..<=5 {
      guard self.between(arm[i - 1], arm[i], part, left) is Some(pose) else {
        return None
      }
      poses.push(pose)
    }
  }
  push_trace(guide, poses, start)
}
