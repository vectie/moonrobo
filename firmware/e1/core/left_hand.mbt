///|
// The three named axes start at settled feedback, even when already in
// range. Keep every other reference at its original acquisition value.
fn prepare_arm(
  opening : Array[Double],
  settled : Array[Double],
) -> @body.Motion raise {
  let start = opening.copy()
  let ready = @pose.left_arm_ready_rad(settled)
  let initial = @pose.left_arm_ready_rad(opening)
  for i, angle in settled {
    if i is (1 | 3 | 12) {
      start[i] = angle
    } else if angle != ready[i] || opening[i] != initial[i] {
      fail("left arm preparation cannot move E1 slot \{i}")
    }
  }
  let path = @pose.ShoulderReturn::for_left_hand(start)
  let duration = if start == path.at_ms(@pose.SHOULDER_RETURN_MS) {
    0L
  } else {
    @pose.SHOULDER_RETURN_MS
  }
  { duration_ms: duration, at_ms: ms => path.at_ms(ms), }
}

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
  guard q.length() == @pose.JOINT_COUNT else { fail("expected 23 E1 axes") }
  let body = @body.e1()
  @body.Session::begin(now_ms, q, settle_ms~, band_rad~, prepare=prepare_arm, after_confirm=(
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
