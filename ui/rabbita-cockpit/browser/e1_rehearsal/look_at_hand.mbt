///|
/// Simulated head attached to the turning torso. Lens values come from the
/// E1's rectified 640 x 480 color stream. The mount is an estimate only.
priv struct HandCamera {
  eye : @geo.Vec3
  forward : @geo.Vec3
  right : @geo.Vec3
  down : @geo.Vec3
  fx : Double
  fy : Double
  cx : Double
  cy : Double
}

///|
fn Rig::hand_camera(self : Rig, row : Array[Double]) -> HandCamera? {
  guard row.length() == 30 else { return None }
  let root = @art.orientation(row[6], row[3], row[4], row[5]) catch {
    _ => return None
  }
  let yaw = row[self.editable["waist_yaw_joint"].0]
  let torso = root.mul_basis3(@geo.yaw_basis3(yaw))
  let waist = @geo.vec3(row[0], row[1], row[2]).add(
    root.mul_vec3(@geo.vec3(0.039315, 0, 0.027475)),
  )
  let pitch = 20.9 * @math.PI / 180
  let forward = torso.mul_vec3(
    @geo.vec3(@math.cos(pitch), 0, -@math.sin(pitch)),
  )
  let right = torso.mul_vec3(@geo.vec3(0, -1, 0))
  Some({
    // The shipped head extends 96 mm forward of the waist yaw axis.
    eye: waist.add(torso.mul_vec3(@geo.vec3(0.110, 0, 0.549))),
    forward,
    right,
    down: forward.cross(right),
    fx: 382.87549,
    fy: 381.89377,
    cx: 317.75241,
    cy: 246.83856,
  })
}

///|
/// Keep off-screen coordinates so the next simulated correction has a sign.
fn HandCamera::pixel(self : HandCamera, point : @geo.Vec3) -> (Double, Double)? {
  let d = point.sub(self.eye)
  let z = d.dot(self.forward)
  guard z > 0.02 else { return None }
  Some(
    (
      self.cx + self.fx * d.dot(self.right) / z,
      self.cy + self.fy * d.dot(self.down) / z,
    ),
  )
}

///|
/// Project the distal segment of the shipped elbow-yaw mesh. Its endpoint
/// alone can enter the picture while most of the hand is still below it.
fn HandCamera::hand(self : HandCamera, pose : Preview) -> (Double, Double)? {
  let wrist = pose.forearm.transform_point(@geo.vec3(0, 0, -0.165))
  guard self.pixel(wrist) is Some((x, y)) &&
    self.pixel(pose.point) is Some((u, v)) else {
    return None
  }
  Some(((x + u) / 2, (y + v) / 2))
}

///|
priv struct LookAtHand {
  camera : HandCamera
  left : Bool
  start : Preview
  end : Preview
  rise_ticks : Int32
}

///|
/// Flex and turn the forearm, then use projected error to adjust shoulder
/// pitch and inward rotation. Leave both shoulder rolls in the measured
/// row. Even passing the original roll as an edit would clamp it to the
/// model stop. Each side starts from its own natural stance.
fn Rig::look_at_hand(
  self : Rig,
  row : Array[Double],
  left : Bool,
  slow~ : Bool = false,
) -> LookAtHand? {
  guard self.hand_camera(row) is Some(camera) &&
    self.preview(row, {}, left) is Some(start) else {
    return None
  }
  let arm = if left { "l_arm_" } else { "r_arm_" }
  let sign = if left { 1.0 } else { -1.0 }
  let pitch = arm + "shoulder_pitch_joint"
  let yaw = arm + "shoulder_yaw_joint"
  let edits : Map[String, Double] = Map([
    (pitch, -0.4),
    (yaw, -sign * 0.25),
    (arm + "elbow_pitch_joint", -@math.PI / 2),
    (arm + "elbow_yaw_joint", sign * 1.1),
  ])
  for _ in 0..<12 {
    guard self.preview(row, edits, left) is Some(end) &&
      camera.hand(end) is Some((x, y)) else {
      return None
    }
    let dx = x - camera.cx
    let dy = y - camera.cy
    if dx * dx + dy * dy <= 4 {
      return Some({
        camera,
        left,
        start,
        end,
        rise_ticks: if slow {
          750
        } else {
          100
        },
      })
    }
    edits[pitch] -= (0.75 * dy / camera.fy).clamp(min=-0.2, max=0.2)
    edits[yaw] += (0.85 * dx / camera.fx).clamp(min=-0.2, max=0.2)
  }
  None
}

///|
/// One second looking at 50 Hz, then mirror the rise exactly.
fn LookAtHand::last(self : LookAtHand) -> Int32 {
  self.rise_ticks * 2 + 50
}

///|
/// Freeze all positions at the selected sample. Only interpolate deltas
/// from that snapshot. A later sensor reading cannot move a held target.
fn LookAtHand::pose(self : LookAtHand, rig : Rig, tick : Int32) -> Preview? {
  guard tick >= 0 && tick <= self.last() else { return None }
  let i = tick.min(self.last() - tick)
  if i == 0 {
    return Some(self.start)
  }
  if i >= self.rise_ticks {
    return Some(self.end)
  }
  let t = i.to_double() / self.rise_ticks.to_double()
  let u = t * t * (3 - 2 * t)
  let row = self.start.row.mapi((j, x) => x + u * (self.end.row[j] - x))
  rig.preview(row, {}, self.left)
}
