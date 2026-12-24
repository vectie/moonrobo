///|
fn[R : @body.Kinematics] slow_left_lift(
  rig : R,
  ready : Array[Double],
) -> @body.LookAtHand raise {
  guard @body.e1().look_at_hand(rig, ready, true, slow=true) is Some(path) else {
    fail("left hand cannot reach the estimated E1 camera center")
  }
  return path
}

///|
/// Software timeline from a single measured row, in SDK order. The pair
/// contains the lift start time and the reference through the raised pose.
/// For example, `let (lift_ms, motion) = nearest_left_hand(rig, q)`.
pub fn[R : @body.Kinematics] nearest_left_hand(
  rig : R,
  q : ArrayView[Double],
) -> (Int64, @body.Motion) raise {
  let opening = q.to_owned()
  let ready = @pose.nearest_pose_rad(opening)
  let hold_ms = 3000L
  let recovery_ms = if opening == ready { 0L } else { @pose.SHOULDER_RETURN_MS }
  let lift_ms = hold_ms + recovery_ms
  let path = slow_left_lift(rig, ready)
  let lift = path.motion()
  // The existing symmetric motion also contains a dwell and descent.
  // This request ends at the top of the slow rise.
  let rise_ms = path.rise_ticks.to_int64() * 20L
  let timeline : @body.Motion = {
    duration_ms: lift_ms + rise_ms,
    at_ms: elapsed => {
      if elapsed <= hold_ms {
        return opening.copy()
      }
      if elapsed >= lift_ms {
        return (lift.at_ms)((elapsed - lift_ms).min(rise_ms))
      }
      let t = (elapsed - hold_ms).to_double() / recovery_ms.to_double()
      opening.mapi((id, angle) => {
        if angle == ready[id] {
          angle
        } else {
          angle + (ready[id] - angle) * t
        }
      })
    },
  }
  (lift_ms, timeline)
}

///|
/// Hold the measured opening, then raise the right hand with both shoulder
/// rolls and the rest of the body held at their opening angles.
pub fn[R : @body.Kinematics] right_hand_lift(
  rig : R,
  q : ArrayView[Double],
) -> (Int64, @body.Motion) raise {
  let opening = q.to_owned()
  guard @body.e1().look_at_hand(rig, opening, false, slow=true) is Some(path) else {
    fail("right hand cannot reach the estimated E1 camera center")
  }
  let hold_ms = 3000L
  let rise_ms = path.rise_ticks.to_int64() * 20L
  let lift = path.motion()
  let timeline : @body.Motion = {
    duration_ms: hold_ms + rise_ms,
    at_ms: elapsed => {
      (lift.at_ms)((elapsed - hold_ms).clamp(min=0L, max=rise_ms))
    },
  }
  (hold_ms, timeline)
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
  return_session(now_ms, q, settle_ms~, band_rad~, include_elbow=true, after_confirm=(
    ready,
    measured,
  ) => {
    if @pose.left_arm_ready_rad(measured) != measured {
      return None
    }
    let path = slow_left_lift(rig, ready)
    guard @pose.left_arm_ready_rad(path.end.row) == path.end.row else {
      fail("left hand solution outside E1 arm travel")
    }
    Some(path.motion())
  })
}
