///|
/// Compact, offline E1 optimization. Only the model and optimizer state are
/// exported. This is a fresh run, without distributed or deployment semantics.
pub async fn train_scalar(
  directory : String,
  output : String,
  iterations : Int32,
) -> Json {
  guard iterations > 0 && !@fs.exists(output) else {
    fail("E1 training requires positive iterations and a fresh output file")
  }
  let dataset = open_dataset(directory)
  let robot = dataset.robot
  let runtime = @sim.Runtime::open("moonphys", directory + "/scene.xml")
  let kin = @tracking.kinematics(
    runtime,
    names=robot.joints,
    tracked_names=robot.tracked,
    root_name="base_link",
  )
  let motion = load_motion(directory, dataset, kin, "train")
  let config = Config::smoke()
  config.validate()
  let env = Environment::new(
    [runtime],
    robot,
    motion,
    config={
      ..@tracking.EnvironmentConfig::default(),
      randomization: config.randomization,
      reset_noise: config.reset_noise,
      max_episode_steps: config.max_episode_steps,
      gamma: config.learner.gamma,
    },
    seed=config.seed.reinterpret_as_uint(),
  )
  let learner = @aligned.Learner::new(
    kin,
    motion,
    config=config.learner,
    mode=@aligned.Smc,
    physical_defaults=robot.default_q,
    seed=config.seed.reinterpret_as_uint(),
  )
  let runner = @aligned.TrainingRunner::new(
    learner,
    config.replay_steps,
    config.environments,
  )
  let mut last = Json::null()
  runner.run(
    config.options(iterations),
    () => env.inspect(),
    actions => env.step(actions),
    metrics => {
      guard metrics.policy is Some(policy) &&
        @numeric.finite(metrics.world.loss) &&
        @numeric.finite(policy.policy_loss) &&
        @numeric.finite(policy.critic_loss) &&
        @numeric.finite(policy.gradient_norm) else {
        fail("Invalid E1 scalar update")
      }
      last = Json(metrics)
    },
  )
  let state = learner.snapshot()
  guard state.parameters.all(row => row.all(@numeric.finite)) else {
    fail("Nonfinite E1 model")
  }
  let report : Json = {
    "format": "moonrobo.e1-scalar-training.v1",
    "numeric_backend": "moonbit-scalar-f64",
    "physics_version": Json(runtime.version()),
    "model_identity": Json(runtime.model_identity()),
    "dataset": Json(dataset),
    "config": Json(config),
    "reward": "aligned-scalar",
    "iterations": Json(runner.iteration),
    "counters": Json(runner.counters),
    "last": last,
    "simulation_only": true,
    "hardware_qualified": false,
    "resume_supported": false,
  }
  let result : Json = { "report": report, "learner": Json(state) }
  @fs.write_file(
    output,
    @utf8.encode(result.stringify()),
    create_mode=CreateNew,
  )
  report
}
