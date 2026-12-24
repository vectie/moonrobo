///|
/// A single software ownership interval spans the opening hold, three-axis
/// zero return and slow lift. The previous endpoint remains held until the
/// measured row is both settled and on the permitted side of each boundary.
pub fn[R : @body.Kinematics] left_hand_session(
  rig : R,
  now_ms : Int64,
  q : ArrayView[Double],
  settle_ms~ : Int64,
  band_rad~ : Double,
) -> @body.Session raise {
  let body = @body.e1()
  return_session(now_ms, q, settle_ms~, band_rad~, include_elbow=true, after_confirm=(
    ready,
    measured,
  ) => {
    if @pose.left_arm_ready_rad(measured) != measured {
      return None
    }
    guard body.look_at_hand(rig, ready, true, slow=true) is Some(path) else {
      fail("left hand cannot reach the estimated E1 camera center")
    }
    guard @pose.left_arm_ready_rad(path.end.row) == path.end.row else {
      fail("left hand solution outside E1 arm travel")
    }
    Some(path.motion())
  })
}
