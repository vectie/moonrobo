///|
/// Squared pose errors in radians and metres, with the joint error averaged
/// across the active axes. Velocities are not part of the tracking metric.
pub fn squared_pose_errors(
  state : State,
  reference : State,
  active_axes~ : Int32 = 29,
) -> (Double, Double, Double) raise {
  guard active_axes > 0 &&
    active_axes <= state.q.length() &&
    active_axes <= reference.q.length() &&
    state.p.length() == 3 &&
    reference.p.length() == 3 &&
    state.rotation.length() == 9 &&
    reference.rotation.length() == 9 else {
    fail("pose comparison geometry differs")
  }
  let joint = for j in 0..<active_axes; sum = 0.0 {
    let delta = state.q[j] - reference.q[j]
    continue sum + delta * delta
  } nobreak {
    sum / active_axes.to_double()
  }
  let root = vec_sub(state.p, reference.p)
  let rotation = so3_log(mat_mul(transpose(state.rotation), reference.rotation))
  let square = fn(values : Array[Double]) {
    values.fold(init=0.0, (total, x) => total + x * x)
  }
  (joint, square(root), square(rotation))
}
