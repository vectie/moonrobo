///|
priv struct TrackingErrors {
  squared : Map[String, Double]
}

///|
fn TrackingErrors::new() -> TrackingErrors {
  { squared: Map([]), }
}

///|
/// Read the scored transition's post-action state against its next reference
/// frame. The terminating transition contributes; later padding never does.
fn TrackingErrors::record(
  self : TrackingErrors,
  kin : @aligned.Kinematics,
  motion : @aligned.MotionLibrary,
  transition : @aligned.Transition,
  active_axes : Int32,
  pre_action : Bool,
) -> Unit raise {
  let packed = if pre_action { transition.s } else { transition.s1 }
  guard packed.length() == @aligned.state_dim && packed.all(@numeric.finite) else {
    fail("tracking metrics require a finite complete state")
  }
  let frame = transition.frame + (if pre_action { 0 } else { 1 })
  let state = @aligned.unflatten_state(packed)
  let reference = motion.states[frame]
  let (joint, root_position, root_rotation) = @aligned.squared_pose_errors(
    state,
    reference,
    active_axes~,
  )
  let root = @aligned.vec_sub(state.p, reference.p)
  let bodies = kin.forward(state)
  let refs = motion.bodies[frame]
  guard !bodies.is_empty() && bodies.length() == refs.length() else {
    fail("tracking metrics require matching, nonempty reference bodies")
  }
  let mut world = 0.0
  let mut relative = 0.0
  for b, body in bodies {
    let difference = @aligned.vec_sub(body.p, refs[b].p)
    world += norm_squared(difference)
    relative += norm_squared(@aligned.vec_sub(difference, root))
  }
  for
    (name, value) in [
      ("joint_rmse_rad", joint),
      ("root_position_rmse_m", root_position),
      ("root_orientation_rmse_rad", root_rotation),
      ("body_position_rmse_m", world / bodies.length().to_double()),
      (
        "root_relative_body_position_rmse_m",
        relative / bodies.length().to_double(),
      ),
    ] {
    self.squared[name] = self.squared.get(name).unwrap_or(0.0) + value
  }
}

///|
fn TrackingErrors::rmse(
  self : TrackingErrors,
  executed_steps : Int32,
) -> Map[String, Double] {
  let result = Map([])
  for name, sum in self.squared {
    result[name] = (sum / executed_steps.to_double()).sqrt()
  }
  result
}

///|
fn norm_squared(values : Array[Double]) -> Double {
  values.fold(init=0.0, (total, x) => total + x * x)
}
