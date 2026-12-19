///|
/// Reuse the E1 viewer's 751-sample fold curve scaled to the supported
/// 5-degree profile. A mirrored right arm is a simulation only.
priv struct ElbowTrial {
  baseline : Array[Double]
  joint : String
  column : Int32
  left : Bool
  curve : Array[Double]
}

///|
fn Rig::elbow_trial(
  self : Rig,
  row : Array[Double],
  left : Bool,
  curve : Array[Double],
) -> ElbowTrial? {
  let joint = if left {
    "l_arm_elbow_pitch_joint"
  } else {
    "r_arm_elbow_pitch_joint"
  }
  guard self.editable.get(joint) is Some((column, (low, high))) &&
    row.length() == 30 &&
    curve.length() == 751 &&
    row[column] <= high &&
    row[column] - 5.0 * @math.PI / 180 >= low else {
    return None
  }
  Some({ baseline: row.copy(), joint, column, left, curve, })
}

///|
fn ElbowTrial::pose(self : ElbowTrial, rig : Rig, tick : Int32) -> Preview? {
  // At 50 Hz, 150 initial hold intervals, 750 motion intervals and
  // 25 final hold intervals include the original row at both endpoints.
  guard tick >= 0 && tick <= 925 else { return None }
  let index = (tick - 150).clamp(min=0, max=750)
  let offset = self.curve[index] / 18 * @math.PI / 180
  rig.preview(
    self.baseline,
    Map([(self.joint, self.baseline[self.column] + offset)]),
    self.left,
  )
}

///|
fn elbow_phase(tick : Int32) -> String {
  if tick < 150 {
    "Initial hold"
  } else if tick <= 525 {
    "Flexion"
  } else if tick < 900 {
    "Return"
  } else {
    "Final hold"
  }
}
