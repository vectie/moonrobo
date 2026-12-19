///|
pub type HandCamera = @body.Camera

///|
/// Resolve the mount from the same named MJCF body as the arms.
pub fn Rig::hand_camera(self : Rig, row : Array[Double]) -> HandCamera? {
  guard row.length() == self.columns.length() else { return None }
  let q = self.columns.map(col => row[col])
  let motion = self.tree.forward({ q, v: self.velocity, }) catch {
    _ => return None
  }
  Some(@body.e1_front().at(motion.frames[self.camera_parent].pose))
}

///|
pub struct LookAtHand {
  camera : HandCamera
  left : Bool
  start : Preview
  end : Preview
  rise_ticks : Int32
}

///|
/// Flex and turn the forearm, then use projected error to adjust shoulder
/// pitch and inward rotation. Each side starts from its own measured
/// stance. Both shoulder rolls stay at their original readings.
pub fn Rig::look_at_hand(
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
pub fn LookAtHand::last(self : LookAtHand) -> Int32 {
  self.rise_ticks * 2 + 50
}

///|
/// Freeze all positions at the selected sample. Only interpolate deltas
/// from that snapshot. A later sensor reading cannot move a held target.
pub fn LookAtHand::pose(self : LookAtHand, rig : Rig, tick : Int32) -> Preview? {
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
