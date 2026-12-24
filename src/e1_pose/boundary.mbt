///|
/// The status array has an extra reserved slot after the physical joints.
pub const JOINT_COUNT : Int32 = 23

///|
pub const RAD_PER_DEG : Double = 0.017453292519943295

///|
/// SDK development guide dated 29 January 2026, joint table on pages 10–11.
/// Bounds use the degree column, avoiding the typo in right hip yaw radians.
/// Slot 23 in the January status array is reserved.
pub fn sdk_travel_deg(slot : Int32) -> (Double, Double)? {
  Some(
    match slot {
      0 | 11 => (-163.0, 163.0)
      1 => (0.0, 135.0)
      12 => (-135.0, 0.0)
      2 | 13 => (-150.0, 150.0)
      3 | 14 => (-130.0, 10.0)
      4 | 15 => (-160.0, 160.0)
      5 => (-40.0, 53.0)
      6 => (-40.0, 35.0)
      7 | 18 => (-85.0, 50.0)
      8 | 19 => (0.0, 135.0)
      9 | 20 => (-58.0, 24.0)
      10 | 22 => (-90.0, 90.0)
      16 => (-53.0, 40.0)
      17 => (-35.0, 40.0)
      21 => (-15.0, 15.0)
      _ => return None
    },
  )
}

///|
/// Project a measured pose in SDK ID order onto the joint intervals.
/// For example, a reading of -7° with limits [-5°, 100°] becomes -5°.
/// In-range readings keep their original radians. This computes an endpoint
/// only, without constructing motor commands or a transition trajectory.
pub fn nearest_pose_rad(
  measured : ArrayView[Double],
  limits_deg~ : Map[Int32, (Double, Double)] = {},
) -> Array[Double] raise {
  guard measured.length() == JOINT_COUNT else {
    fail("expected 23 E1 joint angles in SDK ID order")
  }
  for id, (lower, upper) in limits_deg {
    guard id >= 0 &&
      id < JOINT_COUNT &&
      lower.is_finite() &&
      upper.is_finite() &&
      lower <= upper else {
      fail("invalid degree limits for E1 motor \{id}")
    }
  }
  Array::makei(JOINT_COUNT, id => {
    let angle = measured[id]
    guard angle.is_finite() else { fail("invalid angle for E1 motor \{id}") }
    let (lower, upper) = limits_deg
      .get(id)
      .unwrap_or(sdk_travel_deg(id).unwrap())
    angle.clamp(min=lower * RAD_PER_DEG, max=upper * RAD_PER_DEG)
  })
}

///|
/// The E1 degree table admits a positive elbow pitch. The commissioning
/// sender ends its left elbow interval at zero. For a relative fold the
/// opening also needs room below it for the full requested excursion.
/// This is a destination, never a substitute for the measured starting row.
pub fn left_arm_ready_rad(
  measured : ArrayView[Double],
  fold_deg~ : Double = 0.0,
) -> Array[Double] raise {
  let (lower, _) = sdk_travel_deg(3).unwrap()
  guard fold_deg >= 0 && fold_deg <= -lower else {
    fail("invalid relative left elbow fold")
  }
  nearest_pose_rad(measured, limits_deg={ 3: (lower + fold_deg, 0.0) })
}
