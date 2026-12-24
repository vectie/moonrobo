///|
// A return ends at feedback confirmation. Only LookAtHand supplies a
// continuation. The shoulder-only bench keeps its original two-axis scope.
fn return_session(
  now_ms : Int64,
  q : ArrayView[Double],
  settle_ms~ : Int64,
  band_rad~ : Double,
  include_elbow~ : Bool,
  after_confirm? : (Array[Double], Array[Double]) -> @body.Motion? raise,
) -> @body.Session raise {
  guard q.length() == @pose.JOINT_COUNT else { fail("expected 23 E1 axes") }
  let body = @body.e1()
  let moving = [
    body.index("left_shoulder_roll").unwrap(),
    body.index("right_shoulder_roll").unwrap(),
  ]
  if include_elbow {
    moving.push(body.index("left_elbow_pitch").unwrap())
  }
  @body.Session::begin(now_ms, q, settle_ms~, band_rad~, after_confirm?, prepare=(
    opening,
    settled,
  ) => {
    if include_elbow {
      for row in [opening, settled] {
        let ready = @pose.left_arm_ready_rad(row)
        for id, value in row {
          guard moving.contains(id) || value == ready[id] else {
            fail("left arm preparation cannot move E1 slot \{id}")
          }
        }
      }
    }
    // Session gives the task a copy. Preserve every other opening reference.
    for id in moving {
      opening[id] = settled[id]
    }
    let path = if include_elbow {
      @pose.ShoulderReturn::for_left_hand(opening)
    } else {
      @pose.ShoulderReturn::new(opening)
    }
    let duration_ms = if include_elbow && moving.all(id => opening[id] == 0.0) {
      0L
    } else {
      @pose.SHOULDER_RETURN_MS
    }
    { duration_ms, at_ms: ms => path.at_ms(ms), }
  })
}

///|
/// Return both shoulder rolls and left elbow pitch to zero, then release.
/// This task has no camera, reach plan or automatic follow-up action.
pub fn arm_return_session(
  now_ms : Int64,
  q : ArrayView[Double],
  settle_ms~ : Int64,
  band_rad~ : Double,
) -> @body.Session raise {
  return_session(now_ms, q, settle_ms~, band_rad~, include_elbow=true)
}
