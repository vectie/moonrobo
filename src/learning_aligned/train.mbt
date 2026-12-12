///|
pub(all) struct CollectorFrame {
  state : State
  previous : Array[Double]
  xi : Array[Double]
  frame : Int32
  episode_step : Int32
}

///|
#derive(Debug)
pub(all) struct TrainingCounters {
  mut physical_transitions : Int32
  mut imagined_transitions : Int64
  mut actor_updates : Int32
  mut model_updates : Int32
  mut critic_updates : Int32
  mut model_fit_transition_slots : Int64
}

///|
/// One production run can exceed 52 billion world slots. Keep the original
/// numeric checkpoint representation, including for previous Int32 runs.
pub impl ToJson for TrainingCounters with fn to_json(self) {
  {
    "physical_transitions": Json(self.physical_transitions),
    "imagined_transitions": Json(self.imagined_transitions.to_double()),
    "actor_updates": Json(self.actor_updates),
    "model_updates": Json(self.model_updates),
    "critic_updates": Json(self.critic_updates),
    "model_fit_transition_slots": Json(
      self.model_fit_transition_slots.to_double(),
    ),
  }
}

///|
pub impl @json.FromJson for TrainingCounters with fn from_json(value, path) {
  guard value
    is {
      "physical_transitions": physical,
      "imagined_transitions": Number(imagined, ..),
      "actor_updates": actor,
      "model_updates": world,
      "critic_updates": critic,
      "model_fit_transition_slots": Number(slots, ..),
      ..
    } &&
    [imagined, slots].all(n => {
      n >= 0.0 && n <= 9007199254740991.0 && n.to_int64().to_double() == n
    }) else {
    raise @json.JsonDecodeError((path, "invalid aligned training counters"))
  }
  {
    physical_transitions: @json.from_json(physical),
    imagined_transitions: imagined.to_int64(),
    actor_updates: @json.from_json(actor),
    model_updates: @json.from_json(world),
    critic_updates: @json.from_json(critic),
    model_fit_transition_slots: slots.to_int64(),
  }
}

///|
pub fn TrainingCounters::new() -> TrainingCounters {
  {
    physical_transitions: 0,
    imagined_transitions: 0,
    actor_updates: 0,
    model_updates: 0,
    critic_updates: 0,
    model_fit_transition_slots: 0,
  }
}

///|
#derive(Debug)
pub(all) struct TrainingOptions {
  iterations : Int32
  warmup_steps : Int32
  world_only_iterations : Int32
  update_to_data : Double
  learning_rate_decay_iterations : Int32
  action_noise : Double
}

///|
#derive(Debug, ToJson)
pub(all) struct IterationMetrics {
  iteration : Int32
  learning_rate : Double
  world : WorldFitMetrics
  policy : PolicyMetrics?
  actor_readiness : ActorReadiness?
}

///|
pub struct TrainingRunner {
  learner : Learner
  replay : ReplayBuffer
  counters : TrainingCounters
  histories : Array[Array[Array[Double]]]
  actor_catalog : String
  mut iteration : Int32
  mut step_accumulator : Double
  priv mut grad_pending : Bool
}

///|
pub fn TrainingRunner::new(
  learner : Learner,
  capacity : Int32,
  num_envs : Int32,
) -> TrainingRunner raise {
  let actor_catalog = learner.motion.require_actor_horizon(
    learner.config.horizon,
  )
  {
    learner,
    replay: ReplayBuffer::new(capacity, num_envs),
    counters: TrainingCounters::new(),
    histories: Array::makei(num_envs, _ => []),
    actor_catalog,
    iteration: 0,
    step_accumulator: 0.0,
    grad_pending: false,
  }
}

///|
fn TrainingRunner::collect(
  self : TrainingRunner,
  steps : Int32,
  inspect_env : () -> Array[CollectorFrame] raise,
  step_env : (Array[Array[Double]]) -> Array[Transition] raise,
  action_noise : Double,
) -> Unit raise {
  for _ in 0..<steps {
    guard self.counters.physical_transitions <=
      2147483647 - self.histories.length() else {
      fail("collector counter exceeds the native checkpoint range")
    }
    let frames = inspect_env()
    guard frames.length() == self.histories.length() else {
      fail("physical adapter environment count differs")
    }
    let observations : Array[Array[Double]] = []
    let goals : Array[Array[Double]] = []
    for i, frame in frames {
      let obs = observation(
        frame.state,
        frame.previous,
        frame.xi,
        self.learner.default_q,
        self.learner.motion.states[frame.frame],
        self.learner.mode,
      )
      let noisy = if self.learner.config.observation_noise {
        let widths = observation_noise(self.learner.mode)
        Array::makei(obs.length(), j => {
          obs[j] + (self.learner.rng.uniform() * 2.0 - 1.0) * widths[j]
        })
      } else {
        obs
      }
      let history = if frame.episode_step == 0 || self.histories[i].is_empty() {
        Array::makei(self.learner.config.hist, _ => noisy.copy())
      } else {
        let next = self.histories[i][1:].to_owned()
        next.push(noisy)
        next
      }
      self.histories[i] = history
      observations.push(noisy)
      goals.push(
        self.learner.motion.goal(frame.frame, self.learner.config.goal_frames),
      )
    }
    self.learner.policy.update_normalizers(observations, goals)
    let actions : Array[Array[Double]] = []
    for i in 0..<frames.length() {
      let action = self.learner.policy
        .forward(self.histories[i], goals[i])
        .map(x => {
          (x + action_noise * self.learner.rng.normal()).max(-20.0).min(20.0)
        })
      for j in self.learner.wm.active_joints..<29 {
        action[j] = 0.0
      }
      actions.push(action)
    }
    let transitions = step_env(actions)
    self.replay.add(transitions)
    self.learner.wm.observe_batch(transitions)
    self.counters.physical_transitions += frames.length()
  }
}

///|
fn TrainingRunner::collect_outer(
  self : TrainingRunner,
  options : TrainingOptions,
  inspect_env : () -> Array[CollectorFrame] raise,
  step_env : (Array[Array[Double]]) -> Array[Transition] raise,
) -> (Double, ActorReadiness?) raise {
  let c = self.learner.config
  let ratio = (self.iteration.to_double() /
  options.learning_rate_decay_iterations.to_double()).min(1.0)
  let lr = c.learning_rate *
    (0.03 + 0.97 * 0.5 * (1.0 + @math.cos(@math.PI * ratio)))
  self.step_accumulator += 1.0 / options.update_to_data
  let collect_steps = self.step_accumulator.to_int()
  self.step_accumulator -= collect_steps.to_double()
  self.collect(collect_steps, inspect_env, step_env, options.action_noise)
  let readiness = if self.iteration >= options.world_only_iterations {
    Some(
      self.replay.ensure_actor_ready(
        f => self.learner.motion.clip_end[self.learner.motion.clip_id[f]],
        c.horizon,
        c.wm_window,
        steps => {
          self.collect(steps, inspect_env, step_env, options.action_noise)
        },
        context=self.actor_catalog + "; iteration=\{self.iteration + 1}",
      ),
    )
  } else {
    None
  }
  (lr, readiness)
}

///|
// The adapter callbacks must provide actual physical transitions. There is no synthetic fallback.
pub fn TrainingRunner::run(
  self : TrainingRunner,
  options : TrainingOptions,
  inspect_env : () -> Array[CollectorFrame] raise,
  step_env : (Array[Array[Double]]) -> Array[Transition] raise,
  on_iteration : (IterationMetrics) -> Unit raise,
) -> Unit raise {
  guard !self.grad_pending &&
    options.iterations >= self.iteration &&
    options.update_to_data > 0.0 &&
    finite(options.update_to_data) &&
    options.learning_rate_decay_iterations > 0 else {
    fail("invalid training iteration or UTD configuration")
  }
  let c = self.learner.config
  if !self.replay.can_sample_windows(c.wm_window) {
    self.collect(
      options.warmup_steps.max(c.wm_window),
      inspect_env,
      step_env,
      options.action_noise,
    )
  }
  for it in self.iteration..<options.iterations {
    let (lr, actor_readiness) = self.collect_outer(
      options, inspect_env, step_env,
    )
    self.learner.opt_wm.set_learning_rate(lr)
    self.learner.opt_policy.set_learning_rate(lr)
    self.learner.opt_critic.set_learning_rate(lr)
    let world = self.learner.fit_world_model(self.replay)
    self.counters.model_updates += c.wm_batches
    self.counters.model_fit_transition_slots += c.wm_batches.to_int64() *
      c.wm_batch.to_int64() *
      c.wm_window.to_int64()
    let policy = if it >= options.world_only_iterations {
      let metrics = self.learner.update_policy(self.replay)
      self.counters.actor_updates += 1
      self.counters.critic_updates += metrics.critic_updates
      self.counters.imagined_transitions += metrics.imagined_steps.to_int64()
      Some(metrics)
    } else {
      None
    }
    self.iteration = it + 1
    on_iteration({
      iteration: it + 1,
      learning_rate: lr,
      world,
      policy,
      actor_readiness,
    })
  }
}

///|
pub fn TrainingRunner::checkpoint(
  self : TrainingRunner,
  identity : Json,
  environment : Json,
) -> TrainingCheckpoint {
  {
    identity,
    learner: self.learner.snapshot(),
    replay: self.replay.snapshot(),
    environment,
    histories: self.histories.map(h => h.map(row => row.copy())),
    iteration: self.iteration,
    counters: { ..self.counters, },
    step_accumulator: self.step_accumulator,
  }
}

///|
pub fn TrainingRunner::restore(
  self : TrainingRunner,
  saved : TrainingCheckpoint,
  exact_physics_resume : Bool,
) -> Unit raise {
  guard !self.grad_pending else {
    fail("reconstruct an idle runner before restoring")
  }
  self.learner.restore(saved.learner)
  self.iteration = saved.iteration
  self.step_accumulator = saved.step_accumulator
  let c = self.counters
  c.physical_transitions = saved.counters.physical_transitions
  c.imagined_transitions = saved.counters.imagined_transitions
  c.actor_updates = saved.counters.actor_updates
  c.model_updates = saved.counters.model_updates
  c.critic_updates = saved.counters.critic_updates
  c.model_fit_transition_slots = saved.counters.model_fit_transition_slots
  guard saved.histories.length() == self.histories.length() else {
    fail("checkpoint environment count differs")
  }
  if exact_physics_resume {
    self.replay.restore(saved.replay)
    for i, h in saved.histories {
      self.histories[i] = h.map(row => row.copy())
    }
  } else {
    self.replay.restore([])
    for i in 0..<self.histories.length() {
      self.histories[i] = []
    }
  }
}
