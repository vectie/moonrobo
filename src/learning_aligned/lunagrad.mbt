///|
fn TrainingRunner::check_grad_profile(
  self : TrainingRunner,
  options : TrainingOptions,
) -> Unit raise {
  let learner = self.learner
  let c = learner.config
  let expected = { ..LearnerConfig::default(), learning_rate: c.learning_rate, }
  let counters = self.counters
  guard !self.grad_pending &&
    learner.wm.active_joints == 29 &&
    learner.default_q == default_joint_positions() &&
    learner.mode == Smc &&
    Json(c) == Json(expected) &&
    learner.reward_cfg == RewardConfig::default() &&
    c.learning_rate.is_finite() &&
    c.learning_rate > 0.0 &&
    options.iterations >= self.iteration &&
    self.iteration >= 0 &&
    options.iterations <= 320000 &&
    options.world_only_iterations >= 0 &&
    options.update_to_data.is_finite() &&
    options.update_to_data > 0.0 &&
    1.0 / options.update_to_data <= 2147483646.0 &&
    options.action_noise.is_finite() &&
    options.action_noise >= 0.0 &&
    options.warmup_steps >= 0 &&
    options.learning_rate_decay_iterations > 0 &&
    self.step_accumulator >= 0.0 &&
    self.step_accumulator < 1.0 &&
    self.replay.capacity >= c.wm_window &&
    counters.model_updates == self.iteration * 10 &&
    counters.model_fit_transition_slots ==
    counters.model_updates.to_int64() * 16384L &&
    counters.actor_updates ==
    (self.iteration - options.world_only_iterations).max(0) &&
    counters.imagined_transitions == counters.actor_updates.to_int64() * 131072L &&
    counters.critic_updates == counters.actor_updates * 20 &&
    counters.model_updates == learner.opt_wm.steps &&
    counters.actor_updates == learner.opt_policy.steps &&
    counters.critic_updates == learner.opt_critic.steps else {
    fail(
      "LunaGrad requires the single-rank G1 SMC recipe and consistent native counters",
    )
  }
}

///|
async fn TrainingRunner::write_grad_inputs(
  self : TrainingRunner,
  root : String,
  policy : Bool,
  rate : Double,
  rig : Json,
) -> Unit {
  let learner = self.learner
  let norms = [
    learner.wm.input_norm.save(),
    learner.wm.output_norm.save(),
    learner.policy.obs_norm.save(),
    learner.policy.goal_norm.save(),
    learner.critic.norm.save(),
  ]
  let groups = learner.grad_groups()
  let snapshot : Json = {
    "schema": "moonrobo.supermimic.native-learner.v1",
    "fit_policy": Json(policy),
    "outer": Json(self.iteration),
    "metadata": { "normalizers": Json(norms) },
    "optimizer_metadata": Json(groups.map(group => group.metadata(rate))),
  }
  for i, group in groups {
    if i == 0 || policy {
      group.write_parent(root)
    }
  }
  @fs.write_file(
    root + "/initial.json",
    snapshot.stringify(),
    create_mode=CreateNew,
  )
  let before = learner.rng.state()
  let updates : Array[Json] = []
  for draw in 0..<10 {
    grad_world_draw(
      root + "/draw-\{draw}",
      self.replay.sample_world_fields(
        2048,
        8,
        n => learner.rng.index(n),
        max_values=3358720L,
      ),
    )
    updates.push({ "outer": Json(self.iteration), "learning_rate": Json(rate) })
  }
  let plan : Map[String, Json] = {
    "schema": "moonrobo.supermimic.materialized-world-plan.v1",
    "start_step": Json(learner.opt_wm.steps),
    "first_outer": Json(self.iteration),
    "updates": Json(updates),
    "batch_directory": Json(root),
    "normalizers": Json([norms[0], norms[1]]),
    "sampler_state_before": Json(before),
  }
  if policy {
    @fs.write_file(root + "/rig.json", rig.stringify(), create_mode=CreateNew)
    self.grad_policy_draw(root + "/policy")
    plan["policy_directory"] = Json(root + "/policy")
  }
  plan["sampler_state_after"] = Json(learner.rng.state())
  @fs.write_file(
    root + "/plan.json",
    Json(plan).stringify(),
    create_mode=CreateNew,
  )
}

///|
async fn TrainingRunner::adopt_grad_result(
  self : TrainingRunner,
  root : String,
  policy : Bool,
  rate : Double,
) -> Json {
  let learner = self.learner
  let expected : Json = {
    "schema": "lunagrad.supermimic.native-result.v1",
    "outer": Json(self.iteration),
    "fit_policy": Json(policy),
    "learning_rate": Json(rate),
    "world_step": Json(learner.opt_wm.steps + 10),
    "actor_step": Json(learner.opt_policy.steps + (if policy { 1 } else { 0 })),
    "critic_step": Json(
      learner.opt_critic.steps + (if policy { 20 } else { 0 }),
    ),
  }
  guard grad_json(root + "/result.json") == expected else {
    fail("LunaGrad did not complete the requested iteration")
  }
  let staged = []
  for group in learner.grad_groups() {
    if group.name == "world" || policy {
      let name = if group.name == "policy" { "actor" } else { group.name }
      staged.push(group.stage(root + "/" + name + "/checkpoint", rate))
    }
  }
  let report : Map[String, Json] = {
    "iteration": Json(self.iteration + 1),
    "learning_rate": Json(rate),
    "backend": "lunagrad-supermimic-fp32-v1",
  }
  let file = @fs.open(root + "/world/trace.jsonl", mode=ReadOnly)
  defer file.close()
  let size = file.size()
  guard file.kind() is Regular && size > 0L && size <= 65536L else {
    fail("invalid LunaGrad world trace extent")
  }
  let world_trace = @utf8.decode(
    file.read_exactly_at(size.to_int(), position=0L),
  )
  let losses = []
  let mut index = 0
  for line in world_trace.split("\n") {
    if line.is_empty() {
      continue
    }
    let value = @json.parse(line)
    guard value is { "step": step, .. } &&
      step == Json(learner.opt_wm.steps + index) else {
      fail("world update counter mismatch")
    }
    if index > 0 {
      guard value
        is {
          "outer": outer,
          "learning_rate": lr,
          "loss": Number(loss, ..),
          "gradient_norm": Number(gradient_norm, ..),
          ..
        } &&
        outer == Json(self.iteration) &&
        lr == Json(rate) &&
        finite(loss) &&
        finite(gradient_norm) &&
        gradient_norm >= 0.0 else {
        fail("invalid LunaGrad world loss")
      }
      losses.push(loss)
    }
    index += 1
  }
  guard losses.length() == 10 else { fail("incomplete LunaGrad world updates") }
  report["world_model"] = {
    "wm_updates": 10,
    "logical_losses": Json(losses),
    "wm_loss": Json(losses.fold(init=0.0, (total, x) => total + x) / 10.0),
  }
  if policy {
    let actor = grad_json(root + "/actor/scope.json")
    let critic = grad_json(root + "/critic/scope.json")
    let cut = grad_json(root + "/critic-cut/scope.json")
    let wm = Json(learner.opt_wm.steps + 10)
    let parent = Json(learner.opt_policy.steps)
    guard actor
      is {
        "schema": "supermimic-trained-actor-native-fp32-replay-v1",
        "actor_step": actor_step,
        "world_step": world_step,
        "next_step": next_step,
        "learning_rate": actor_rate,
        "windows": 4096,
        "horizon": 32,
        "loss": Number(pi, ..),
        "raw_norm": Number(norm, ..),
        ..
      } &&
      actor_step == parent &&
      world_step == wm &&
      next_step == Json(learner.opt_policy.steps + 1) &&
      actor_rate == Json(rate) &&
      finite(pi) &&
      finite(norm) &&
      norm >= 0.0 &&
      critic
      is {
        "schema": "supermimic-trained-critic-fit-fp32-v1",
        "start_step": start,
        "learning_rate": critic_rate,
        "trace": Array(trace),
        ..
      } &&
      start == Json(learner.opt_critic.steps) &&
      critic_rate == Json(rate) &&
      trace.length() == 20 &&
      cut
      is {
        "schema": "supermimic-trained-critic-cut-fp32-v1",
        "producer": "lunagrad",
        "world_step": cut_world,
        "actor_step": cut_actor,
        "normalizer": next_norm,
        ..
      } &&
      cut_world == wm &&
      cut_actor == parent else {
      fail("incomplete LunaGrad policy or critic metrics")
    }
    let values = trace.mapi((i, row) => {
      guard row
        is {
          "step": step,
          "loss": Number(loss, ..),
          "raw_norm": Number(raw, ..),
          ..
        } &&
        step == Json(learner.opt_critic.steps + i + 1) &&
        finite(loss) &&
        finite(raw) &&
        raw >= 0.0 else {
        fail("invalid LunaGrad critic trace")
      }
      loss
    })
    report["policy"] = {
      "pi_loss": Json(pi),
      "pi_gradnorm": Json(norm),
      "critic_updates": 20,
      "v_loss": Json(values.fold(init=0.0, (total, x) => total + x) / 20.0),
      "actor_updates": 1,
      "imagined_steps": 131072,
      "critic_tail": true,
    }
    let next : NormSnapshot = @json.from_json(next_norm)
    // Validate into an independent normalizer before touching live state.
    let checked = RunningNorm::new(914)
    checked.load(next)
    let before = learner.critic.norm.count
    let count = if before >= 2.0e8 {
      before
    } else {
      (Float::from_double(before) + Float::from_int(33 * 4096)).to_double()
    }
    guard next.count == count else {
      fail("wrong critic normalizer generation")
    }
    learner.critic.norm.load(next)
  }
  // No await or other fallible operation after publishing the first bank.
  for update in staged {
    update.apply()
  }
  self.counters.model_updates += 10
  self.counters.model_fit_transition_slots += 163840L
  if policy {
    self.counters.actor_updates += 1
    self.counters.imagined_transitions += 131072L
    self.counters.critic_updates += 20
  }
  self.iteration += 1
  Json(report)
}

///|
/// Train the full G1 SMC recipe via LunaGrad's portable FP32 iteration.
/// Keep the runner exclusive to this invocation. A failed iteration consumes
/// sampler draws and may have advanced the simulator. Reconstruct the runner
/// and restore the last completed checkpoint before trying again.
///
/// ```mbt check
/// test {
///   let drive = async fn(
///     runner : @learning_aligned.TrainingRunner,
///     options : @learning_aligned.TrainingOptions,
///     inspect_env : () -> Array[@learning_aligned.CollectorFrame] raise,
///     step_env : (Array[Array[Double]]) -> Array[@learning_aligned.Transition] raise,
///     dispatch : async (String) -> Unit,
///     scratch : String,
///   ) -> Unit {
///     runner.run_lunagrad(options, inspect_env, step_env, scratch, dispatch, _ => {
///       ()
///     })
///   }
///   ignore(drive)
/// }
/// ```
pub async fn TrainingRunner::run_lunagrad(
  self : TrainingRunner,
  options : TrainingOptions,
  inspect_env : () -> Array[CollectorFrame] raise,
  step_env : (Array[Array[Double]]) -> Array[Transition] raise,
  scratch : String,
  dispatch : async (String) -> Unit,
  on_iteration : (Json) -> Unit raise,
) -> Unit {
  self.check_grad_profile(options)
  let rig = grad_rig(self.learner.kin, self.learner.default_q)
  guard scratch.has_prefix("/") && scratch != "/" else {
    fail("expected a fresh absolute LunaGrad scratch directory")
  }
  self.grad_pending = true
  guard !@fs.exists(scratch) else {
    self.grad_pending = false
    fail("LunaGrad scratch directory already exists")
  }
  if !self.replay.can_sample_windows(8) {
    self.collect(
      options.warmup_steps.max(8),
      inspect_env,
      step_env,
      options.action_noise,
    )
  }
  while self.iteration < options.iterations {
    @fs.mkdir(scratch, permission=448)
    defer @fs.rmdir(scratch, recursive=true)
    let root = @fs.realpath(scratch)
    let (rate, readiness) = self.collect_outer(options, inspect_env, step_env)
    let policy = readiness is Some(_)
    self.write_grad_inputs(root, policy, rate, rig)
    dispatch(root)
    let row = self.adopt_grad_result(root + "/candidate", policy, rate)
    if row is Object(fields) {
      fields["actor_readiness"] = Json(readiness)
    }
    on_iteration(row)
  }
  self.grad_pending = false
}
