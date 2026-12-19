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
pub type LookAtHand = @body.LookAtHand

///|
pub impl @body.Kinematics for Rig with fn preview(self, row, edits, left) {
  self.preview(row, edits, left)
}

///|
pub impl @body.Kinematics for Rig with fn cameras(self, row) {
  self.hand_camera(row).map(c => [c])
}

///|
/// Preserve the cockpit's paired-row interface and use the shared solver.
pub fn Rig::look_at_hand(
  self : Rig,
  row : Array[Double],
  left : Bool,
  slow~ : Bool = false,
) -> LookAtHand? {
  @body.e1().look_at_hand(self, row, left, slow~)
}
