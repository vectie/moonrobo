///|
priv struct ExecutionEnvironment {
  inspect_fn : () -> Array[@aligned.CollectorFrame] raise
  step_fn : (Array[Array[Double]]) -> Array[@aligned.Transition] raise
  snapshot_fn : () -> Json
  restore_fn : (Json) -> Bool raise
  evaluation_reset_fn : (Int32) -> Unit raise
  evaluation_step_fn : (Array[Double]) -> @aligned.Transition raise
  close_fn : () -> Unit
  replicas : Int32
  backend : String
  native_identity : Json
}

///|
fn ExecutionEnvironment::inspect(
  self : ExecutionEnvironment,
) -> Array[@aligned.CollectorFrame] raise {
  (self.inspect_fn)()
}

///|
fn ExecutionEnvironment::step(
  self : ExecutionEnvironment,
  actions : Array[Array[Double]],
) -> Array[@aligned.Transition] raise {
  (self.step_fn)(actions)
}

///|
fn ExecutionEnvironment::snapshot(self : ExecutionEnvironment) -> Json {
  (self.snapshot_fn)()
}

///|
fn ExecutionEnvironment::restore(
  self : ExecutionEnvironment,
  saved : Json,
) -> Bool raise {
  (self.restore_fn)(saved)
}

///|
fn execution_environment(
  prototype : @sim.Runtime,
  motion : @aligned.MotionLibrary,
  settings : @tracking.EnvironmentConfig,
  seed : UInt32,
  n : Int32,
) -> ExecutionEnvironment raise {
  let runtimes = [prototype]
  for _ in 1..<n {
    runtimes.push(prototype.new_instance())
  }
  let physical = @tracking.Environment::new(
    runtimes,
    motion,
    config=settings,
    seed~,
  )
  return {
    inspect_fn: () => physical.inspect(),
    step_fn: actions => physical.step(actions),
    snapshot_fn: () => Json(physical.snapshot()),
    restore_fn: saved => physical.restore(@json.from_json(saved)),
    evaluation_reset_fn: frame => physical.reset(ids=[0], frames=[frame]),
    evaluation_step_fn: action => physical.step([action])[0],
    close_fn: () => (),
    replicas: n,
    backend: prototype.version(),
    native_identity: prototype.physics_profile(),
  }
}
