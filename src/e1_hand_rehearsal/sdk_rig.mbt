///|
/// Adapt the cockpit's floating XYZ + XYZW root to the shared E1 body's
/// 23 joints in SDK order. The root is common to the camera and the arm.
pub struct SdkRig {
  priv rig : Rig
}

///|
pub fn SdkRig::load(xml : String) -> SdkRig raise {
  let names = @body.e1().joints.map(j => j.model_name)
  guard load_rig(xml, names) is Some(rig) else {
    fail("E1 MJCF does not match the named body axes")
  }
  { rig, }
}

///|
fn paired(q : Array[Double]) -> Array[Double] {
  [0.0, 0, 0.85, 0, 0, 0, 1, ..q]
}

///|
pub impl @body.Kinematics for SdkRig with fn cameras(self, row) {
  self.rig.hand_camera(paired(row)).map(c => [c])
}

///|
pub impl @body.Kinematics for SdkRig with fn preview(self, row, edits, left) {
  guard self.rig.preview(paired(row), edits, left) is Some(p) else {
    return None
  }
  Some({ ..p, row: p.row[7:].to_owned(), })
}
