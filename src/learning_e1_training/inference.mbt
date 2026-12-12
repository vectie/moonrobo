///|
/// Embodiment-aware frozen inference. Public actions contain only physical axes.
pub struct Actor {
  robot : Profile
  spec : @inference.ActorSpec
  predict : (Array[Array[Double]], Array[Double]) -> Array[Double] raise
  release : () -> Unit raise
}

///|
pub fn Actor::forward_embedded(
  self : Actor,
  history : Array[Array[Double]],
  goal : Array[Double],
) -> Array[Double] raise {
  self.robot.project((self.predict)(history, goal))
}

///|
pub fn Actor::close(self : Actor) -> Unit raise {
  (self.release)()
}

///|
pub fn Actor::forward(
  self : Actor,
  history : Array[Array[Double]],
  goal : Array[Double],
) -> Array[Double] raise {
  self.forward_embedded(history, goal)[:self.robot.joints.length()].to_owned()
}

///|
fn evaluate_motion(
  actor : Actor,
  rt : @sim.Runtime,
  kin : @aligned.Kinematics,
  robot : Profile,
  motion : @aligned.MotionLibrary,
  split : String,
  clip_indices? : Array[Int32],
  replay? : PanelReplay,
) -> Json raise {
  let physics = {
    ..@tracking.EnvironmentConfig::default(),
    eval_mode: true,
    auto_reset: false,
    randomization: false,
    reset_noise: false,
  }
  let env = Environment::new([rt], robot, motion, config=physics)
  let settings : @aligned.EvaluationSettings = {
    eval_mode: true,
    auto_reset: false,
    timeout_disabled: true,
    observation_noise: false,
    domain_randomization: false,
    simulated_replica_count: 1,
  }
  let result = @inference.evaluate_policy(
    actor.spec,
    (history, goals) => actor.forward_embedded(history, goals),
    motion,
    settings,
    frame => env.reset(frame~),
    () => env.inspect()[0],
    action => {
      let tr = env.step([robot.project(action)])[0]
      if replay is Some(writer) {
        writer.capture(tr, motion)
        writer.capture_workflow(tr, motion, kin, () => env.inspect()[0].state)
      }
      tr
    },
    clip_indices?,
    default_q=robot.embed(robot.default_q),
    strict_kin=kin,
    active_axes=robot.joints.length(),
  )
  guard rt.version() == Moonphys_version else { fail("E1 requires MoonPhys") }
  result.report_json(motion.names, {
    "robot": Json(robot.id),
    "split": Json(split),
    "backend": "native-moonphys",
  })
}
