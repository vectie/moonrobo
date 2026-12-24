///|
pub const SHOULDER_RETURN_MS : Int64 = 10000L

///|
/// Reference for one ten-second return of both shoulder rolls to zero.
/// Angles use SDK motor order in radians, excluding the reserved slot.
pub struct ShoulderReturn {
  priv start : Array[Double]
  priv include_left_elbow : Bool
}

///|
/// Freeze one complete measurement. Subsequent feedback never changes the
/// start of the line or the references for the other 21 joints.
///
///     let path = @e1_pose.ShoulderReturn::new(positions[:23])
pub fn ShoulderReturn::new(measured : ArrayView[Double]) -> Self raise {
  guard measured.length() == JOINT_COUNT else {
    fail("expected 23 E1 joint angles in SDK ID order")
  }
  for id, angle in measured {
    guard angle.is_finite() else { fail("invalid angle for E1 motor \{id}") }
  }
  { start: measured.to_owned(), include_left_elbow: false, }
}

///|
/// Use the same ten-second ramp for both rolls and left elbow pitch.
/// The normal shoulder-only constructor continues to hold the elbow.
///
///     let path = @e1_pose.ShoulderReturn::for_left_hand(positions[:23])
pub fn ShoulderReturn::for_left_hand(
  measured : ArrayView[Double],
) -> Self raise {
  { ..ShoulderReturn::new(measured), include_left_elbow: true, }
}

///|
/// Sample by elapsed time, independent of the caller's tick rate.
/// For example, path.at_ms(5000L) halves both opening roll angles. A sample
/// at or after ten seconds holds zero without starting another action.
pub fn ShoulderReturn::at_ms(self : Self, elapsed_ms : Int64) -> Array[Double] {
  let pose = self.start.copy()
  if elapsed_ms >= SHOULDER_RETURN_MS {
    pose[1] = 0.0
    pose[12] = 0.0
    if self.include_left_elbow {
      pose[3] = 0.0
    }
  } else if elapsed_ms > 0L {
    let remaining = (SHOULDER_RETURN_MS - elapsed_ms).to_double() /
      SHOULDER_RETURN_MS.to_double()
    pose[1] *= remaining
    pose[12] *= remaining
    if self.include_left_elbow {
      pose[3] *= remaining
    }
  }
  pose
}
