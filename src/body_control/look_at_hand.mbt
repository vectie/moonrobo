///|
/// A model supplies forward kinematics and optical frames in one world.
/// The first camera is the torso-mounted observer for this task.
pub(open) trait Kinematics {
  fn preview(Self, Array[Double], Map[String, Double], Bool) -> Preview?
  fn cameras(Self, Array[Double]) -> Array[Camera]?
}

///|
pub struct LookAtHand {
  camera : Camera
  left : Bool
  start : Preview
  end : Preview
  rise_ticks : Int32
}

///|
/// Flex and turn the forearm, then use projected error to adjust shoulder
/// pitch and inward rotation. Each side starts from its own measured
/// stance. Both shoulder rolls stay at their original readings.
pub fn[R : Kinematics] Body::look_at_hand(
  self : Body,
  rig : R,
  row : Array[Double],
  left : Bool,
  slow~ : Bool = false,
) -> LookAtHand? {
  guard rig.cameras(row) is Some([camera, ..]) &&
    rig.preview(row, {}, left) is Some(start) else {
    return None
  }
  let arm = if left { "left_" } else { "right_" }
  let side = if left { 1.0 } else { -1.0 }
  let axis = if !left && self.mirrored_right_axes { -1.0 } else { 1.0 }
  fn key(role : String) -> String {
    self.joints[self.index(arm + role).unwrap()].model_name
  }
  let pitch = key("shoulder_pitch")
  let yaw = key("shoulder_yaw")
  // A 90 degree fold can exhaust the lateral reach of a wider shoulder.
  // Try successively deeper folds without changing roll or the lens.
  for fold in [90.0, 105.0, 120.0] {
    let edits : Map[String, Double] = Map([
      (pitch, -0.4),
      (yaw, -axis * side * 0.25),
      (key("elbow_pitch"), -fold * @math.PI / 180),
      (key("forearm_rotation"), axis * side * 1.1),
    ])
    for _ in 0..<16 {
      guard rig.preview(row, edits, left) is Some(end) &&
        camera.hand(end) is Some((x, y)) else {
        break
      }
      let dx = x - camera.cx
      let dy = y - camera.cy
      if dx * dx + dy * dy <= 4 &&
        camera.in_frame(end.wrist) &&
        camera.in_frame(end.point) {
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
      edits[yaw] += axis * (0.85 * dx / camera.fx).clamp(min=-0.2, max=0.2)
    }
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
pub fn[R : Kinematics] LookAtHand::pose(
  self : LookAtHand,
  rig : R,
  tick : Int32,
) -> Preview? {
  guard tick >= 0 && tick <= self.last() else { return None }
  let i = tick.min(self.last() - tick)
  if i == 0 {
    return Some(self.start)
  }
  if i >= self.rise_ticks {
    return Some(self.end)
  }
  rig.preview(
    self.interpolate(i.to_double() / self.rise_ticks.to_double()),
    {},
    self.left,
  )
}

///|
fn LookAtHand::interpolate(self : LookAtHand, t : Double) -> Array[Double] {
  if t <= 0 {
    return self.start.row.copy()
  }
  if t >= 1 {
    return self.end.row.copy()
  }
  let u = t * t * (3 - 2 * t)
  self.start.row.mapi((j, x) => x + u * (self.end.row[j] - x))
}

///|
/// The same lift, one-second dwell and return on the session clock.
pub fn LookAtHand::motion(self : LookAtHand) -> Motion {
  let duration_ms = self.last().to_int64() * 20L
  let rise = self.rise_ticks.to_double() * 20
  {
    duration_ms,
    at_ms: ms => self.interpolate(ms.min(duration_ms - ms).to_double() / rise),
  }
}
