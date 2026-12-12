///|
fn option(args : Array[String], name : String) -> String? raise {
  for i, arg in args {
    if arg == name {
      guard i + 1 < args.length() else { fail("missing option value: " + name) }
      return Some(args[i + 1])
    }
  }
  None
}

///|
fn required(args : Array[String], name : String) -> String raise {
  guard option(args, name) is Some(value) else {
    fail("required option: " + name)
  }
  value
}

///|
fn[T : FromJson] setting(config : Json, name : String, fallback : T) -> T raise {
  guard config is Object(fields) else {
    fail("training config must be a JSON object")
  }
  match fields.get(name) {
    Some(value) => @json.from_json(value)
    None => fallback
  }
}

///|
fn learner_config(config : Json) -> @aligned.LearnerConfig raise {
  let d = @aligned.LearnerConfig::default()
  {
    wm_hidden: setting(config, "wm_hidden", d.wm_hidden),
    policy_hidden: setting(config, "pi_hidden", d.policy_hidden),
    critic_hidden: setting(config, "critic_hidden", d.critic_hidden),
    hist: setting(config, "hist", d.hist),
    goal_frames: setting(config, "goal_frames", d.goal_frames),
    horizon: setting(config, "horizon", d.horizon),
    wm_window: setting(config, "wm_window", d.wm_window),
    wm_batches: setting(config, "wm_batches", d.wm_batches),
    wm_batch: setting(config, "wm_batch", d.wm_batch),
    policy_batch: setting(config, "pi_batch", d.policy_batch),
    learning_rate: setting(config, "lr", d.learning_rate),
    gamma: setting(config, "gamma", d.gamma),
    lam: setting(config, "lam", d.lam),
    critic_epochs: setting(config, "critic_epochs", d.critic_epochs),
    critic_minibatches: setting(
      config,
      "critic_minibatches",
      d.critic_minibatches,
    ),
    observation_noise: setting(config, "observation_noise", d.observation_noise),
  }
}

///|
fn physics_settings(
  config : @tracking.EnvironmentConfig,
  scene : String,
  env : ExecutionEnvironment,
) -> Json {
  {
    "backend": Json(env.backend),
    "native_artifact": env.native_identity,
    "friction": 1.0,
    "randomization": config.randomization && !config.eval_mode,
    "observation_noise": false,
    "self_collisions": config.self_collisions,
    "reset_noise": config.reset_noise && !config.eval_mode,
    "scene": Json(scene),
    "physics_substep_seconds": Json(config.physics_dt),
    "physics_substeps": Json(@math.round(0.02 / config.physics_dt).to_int()),
    "control_seconds": 0.02,
    "context_resampling": Json(config.context_resampling),
    "simulated_replica_count": Json(env.replicas),
    "measured_replica_count": 1,
    "episode_time_limit_disabled": Json(config.eval_mode),
  }
}

///|
fn evaluate_native(
  learner : @aligned.Learner,
  env : ExecutionEnvironment,
  config : @tracking.EnvironmentConfig,
  scene : String,
  identity : Json,
  checkpoint_sha256 : String,
  initialization : Json,
) -> Json raise {
  let summary = learner.evaluate(
    {
      eval_mode: true,
      auto_reset: false,
      timeout_disabled: true,
      observation_noise: false,
      domain_randomization: false,
      simulated_replica_count: env.replicas,
    },
    frame => (env.evaluation_reset_fn)(frame),
    () => env.inspect()[0],
    action => (env.evaluation_step_fn)(action),
  )
  let report = summary.report_json(
    learner.motion.names,
    physics_settings(config, scene, env),
  )
  if report is Object(fields) {
    fields["identity"] = identity
    fields["checkpoint_sha256"] = Json(checkpoint_sha256)
    fields["initialization"] = initialization
  }
  report
}

///|
async fn main {
  let args = @env.args()
  guard args.length() >= 2 else {
    fail(
      "usage: aligned <train|evaluate|export|verify|inspect-bundle> [--library moonphys] --scene PATH --manifest PATH --config PATH --output PATH [--resume PATH]",
    )
  }
  let command = args[1]
  guard [
    "train", "evaluate", "export", "verify", "compile", "convert-usd", "inspect-bundle",
  ].contains(command) else {
    fail("unsupported aligned command")
  }
  if command == "inspect-bundle" {
    guard option(args, "--physics-library") is None else {
      fail("Only static manifest inspection is supported")
    }
    let scene = required(args, "--scene")
    let digest = @artifacts.sha256(@fs.read_file(scene).binary())
    let inspected = @gpu_native.inspect_bundle(
      required(args, "--physics-artifact"),
      digest,
      self_collisions=!args.contains("--disable-self-collisions"),
      expected_manifest_sha256?=option(args, "--manifest-sha256"),
    )
    println(inspected.stringify(indent=2))
    return
  }
  if command == "convert-usd" {
    let receipt = @usd.convert_usd(
      option(args, "--library").unwrap_or("moonphys"),
      required(args, "--mjcf"),
      required(args, "--usd-output"),
      self_collisions=!args.contains("--disable-self-collisions"),
    )
    println(receipt.stringify(indent=2))
    return
  }
  if command == "compile" {
    let directory = required(args, "--description")
    let receipt = @assets.compile_description(
      option(args, "--library").unwrap_or("moonphys"),
      directory,
      self_collisions=!args.contains("--disable-self-collisions"),
    )
    println(receipt.stringify(indent=2))
    return
  }
  let scene = required(args, "--scene")
  let manifest = option(args, "--manifest")
  let config_path = required(args, "--config")
  let output = required(args, "--output")
  let config = @json.parse(@utf8.decode(@fs.read_file(config_path).binary()))
  if option(args, "--numeric-backend") is Some(value) &&
    config is Object(fields) {
    fields["numeric_backend"] = Json(value)
  }
  guard !args.contains("--distributed") &&
    !setting(config, "distributed", false) else {
    fail(
      "Distributed G1 training is unsupported. Use the single-device LunaGrad profile.",
    )
  }
  let reference_storage : String = setting(config, "reference_storage", "eager")
  guard ["eager", "mmap"].contains(reference_storage) else {
    fail("unsupported native reference storage")
  }
  let motion_cache_dir : String = setting(
    config,
    "motion_cache_dir",
    output + ".reference-cache",
  )
  let max_reference_gather_frames : Int32 = setting(
    config, "max_reference_gather_frames", 131072,
  )
  let library = option(args, "--library").unwrap_or("moonphys")
  let backend : String = setting(config, "backend", "moonphys")
  guard backend == "moonphys" &&
    library == "moonphys" &&
    option(args, "--physics-library") is None else {
    fail(
      "Aligned execution requires MoonPhys. External simulation and GPU graph replay are unsupported.",
    )
  }
  let device : String = setting(config, "device", "cpu")
  guard device == "cpu" && setting(config, "amp", "none") == "none" else {
    fail(
      "native collection requires device=cpu and amp=none. LunaGrad handles FP32 updates on CUDA device 0.",
    )
  }
  let config_learner = learner_config(config)
  let (numeric_backend, observation_mode) = aligned_recipe(
    config, config_learner,
  )
  let lunagrad = numeric_backend == "lunagrad-supermimic-fp32-v1"
  if lunagrad && config is Object(fields) {
    fields["observation_mode"] = Json(observation_mode)
    fields["numeric_backend"] = Json(numeric_backend)
  }
  let mode = match observation_mode {
    "paper" => @aligned.Paper
    "smc" => @aligned.Smc
    "observable" => @aligned.Observable
    _ => fail("unsupported observation mode")
  }
  // Check fresh jobs before loading a scene or the complete motion catalog.
  // A same-step resume, export or evaluation needs no accelerator.
  let preflight = if command == "train" &&
    lunagrad &&
    option(args, "--resume") is None {
    Some(installed_lunagrad())
  } else {
    None
  }
  let prototype = @sim.Runtime::open(
    library,
    scene,
    require_position_servos=false,
  )
  let kin = @tracking.kinematics(prototype)
  let loaded = match manifest {
    Some(path) =>
      @aligned.load_motion_manifest(
        path,
        kin,
        split=option(args, "--split").unwrap_or(
          setting(config, "split", "train"),
        ),
        storage=reference_storage,
        cache_dir=motion_cache_dir,
        max_gather_frames=max_reference_gather_frames,
      )
    None =>
      @aligned.load_motion_directory(
        required(args, "--motion-dir"),
        kin,
        source_fps=setting(config, "source_fps", 30.0),
        storage=reference_storage,
        cache_dir=motion_cache_dir,
        max_gather_frames=max_reference_gather_frames,
      )
  }
  let scene_sha256 = @artifacts.sha256(@fs.read_file(scene).binary())
  if command == "verify" {
    let report : Json = {
      "format": "moonrobo.aligned-motion-verification.v1",
      "manifest_sha256": Json(loaded.manifest_sha256),
      "model_sha256": Json(scene_sha256),
      "physics_profile": prototype.physics_profile(),
      "model_identity": prototype.model_identity().unwrap_or(Json::null()),
      "clip_count": Json(loaded.motion.names.length()),
      "resampled_frames": Json(loaded.motion.states.length()),
      "reset_bins": Json(loaded.motion.bins.length()),
      "control_dt": 0.02,
      "all_clip_hashes_verified": true,
      "reference_storage": Json(reference_storage),
      "reference_backend": Json(
        if reference_storage == "mmap" {
          "native-f64le-fixed-window-shards"
        } else {
          "native-f64-eager"
        },
      ),
      "hardware_execution": false,
    }
    @fs.write_file(
      output,
      @utf8.encode(report.stringify(indent=2) + "\n"),
      create_mode=CreateOrTruncate,
    )
    return
  }
  let seed : UInt32 = setting(config, "seed", 1U)
  let learner = @aligned.Learner::new(
    kin,
    loaded.motion,
    config=config_learner,
    mode~,
    seed~,
  )
  let identity : Json = {
    "backend": Json(prototype.version()),
    "physics_artifact_manifest_sha256": Json::null(),
    "physics_adapter_library_sha256": Json::null(),
    "device": "cpu",
    "numeric_backend": Json(numeric_backend),
    "reference_storage": Json(reference_storage),
    "reference_backend": Json(
      if reference_storage == "mmap" {
        "native-f64le-fixed-window-shards"
      } else {
        "native-f64-eager"
      },
    ),
    "scene": Json(scene),
    "scene_sha256": Json(scene_sha256),
    "manifest_sha256": Json(loaded.manifest_sha256),
    "motions": Json(
      Array::makei(loaded.motion.names.length(), i => {
        "name": Json(loaded.motion.names[i]),
        "sha256": Json(loaded.motion.source_sha256[i]),
      }),
    ),
    "split": Json(loaded.split),
    "observation_mode": Json(observation_mode),
    "physics_substep_seconds": Json(setting(config, "physics_dt", 0.005)),
    "context_resampling": Json(setting(config, "context_resampling", "episode")),
    "self_collisions": Json(setting(config, "self_collisions", true)),
    "config": config,
  }
  if identity is Object(fields) {
    fields["model_identity"] = prototype.model_identity().unwrap()
  }
  let resume_path = option(args, "--resume")
  if resume_path is Some(path) {
    guard !path.has_suffix(".pt") && !path.has_suffix(".pth") else {
      fail(
        "Torch checkpoints support --weights only; Torch RNG/optimizer/physics state is not a MoonBit resume",
      )
    }
  }
  let weights = option(args, "--weights")
  guard resume_path is None || weights is None else {
    fail(
      "--weights is a fresh weights-only import and cannot be combined with --resume",
    )
  }
  let mut initialization = match weights {
    Some(path) =>
      learner.load_weights(
        path,
        scene_sha256,
        expected_sha256?=option(args, "--weights-sha256"),
      )
    None => Json::null()
  }
  if command == "train" && resume_path is None && @fs.exists(output) {
    fail("existing run: pass --resume to preserve and continue replay")
  }
  if command == "export" {
    guard resume_path is Some(path) else {
      fail("export requires --resume MoonBit checkpoint")
    }
    let saved = @aligned.load_training_checkpoint(path, identity)
    let dataset = @aligned.decode_replay(
      saved.replay,
      loaded.motion,
      @tracking.joint_layout(prototype),
      scene,
      scene_sha256,
      mode~,
      goal_frames=config_learner.goal_frames,
    )
    @fs.write_file(
      output,
      @utf8.encode(dataset.stringify() + "\n"),
      create_mode=CreateOrTruncate,
    )
    return
  }
  let evaluating = command == "evaluate"
  let started = @async.now()
  let n : Int32 = if evaluating { 1 } else { setting(config, "num_envs", 1) }
  guard n > 0 else { fail("num_envs must be positive") }
  let environment_config : @tracking.EnvironmentConfig = {
    gamma: config_learner.gamma,
    eval_mode: evaluating,
    auto_reset: !evaluating,
    self_collisions: setting(config, "self_collisions", true),
    randomization: !evaluating,
    reset_noise: setting(config, "reset_noise", true),
    max_episode_steps: setting(config, "max_episode_steps", 500),
    physics_dt: setting(config, "physics_dt", 0.005),
    context_resampling: setting(config, "context_resampling", "episode"),
  }
  let env = execution_environment(
    prototype,
    loaded.motion,
    environment_config,
    seed,
    n,
  )
  errdefer (env.close_fn)()
  if evaluating {
    let checkpoint_path = match resume_path {
      Some(path) => {
        let saved = @aligned.load_training_checkpoint(path, identity)
        learner.restore(saved.learner)
        path
      }
      None =>
        match weights {
          Some(path) => path
          None => fail("evaluation requires --weights or --resume")
        }
    }
    let digest = @artifacts.sha256(@fs.read_file(checkpoint_path).binary())
    let report = evaluate_native(
      learner, env, environment_config, scene, identity, digest, initialization,
    )
    @fs.write_file(
      output,
      @utf8.encode(report.stringify(indent=2) + "\n"),
      create_mode=CreateOrTruncate,
    )
    (env.close_fn)()
    return
  }
  let runner = @aligned.TrainingRunner::new(
    learner,
    setting(config, "buffer_steps", 1000),
    n,
  )
  let mut current_iteration = 0
  let mut resume_kind = if weights is Some(_) {
    "weights-only-fresh"
  } else {
    "fresh"
  }
  if resume_path is Some(path) {
    let saved = @aligned.load_training_checkpoint(path, identity)
    let exact = env.restore(saved.environment)
    runner.restore(saved, exact)
    resume_kind = if exact { "exact" } else { "warm-reset-refill" }
    initialization = {
      "mode": Json(resume_kind),
      "source_path": Json(path),
      "source_sha256": Json(@artifacts.sha256(@fs.read_file(path).binary())),
      "optimizer_restored": true,
      "rng_restored": true,
      "replay_restored": Json(exact),
      "physical_state_restored": Json(exact),
    }
    current_iteration = saved.iteration
  }
  let iterations : Int32 = match option(args, "--iterations") {
    Some(text) => @json.from_json(@json.parse(text))
    None => setting(config, "iterations", 1)
  }
  guard iterations >= current_iteration else {
    fail("target iteration precedes resumed checkpoint")
  }
  let options : @aligned.TrainingOptions = {
    iterations,
    warmup_steps: setting(config, "warmup_steps", 64),
    world_only_iterations: setting(config, "wm_only_iters", 500),
    update_to_data: setting(config, "utd", 0.4),
    learning_rate_decay_iterations: setting(config, "lr_decay_iters", 250000),
    action_noise: setting(config, "action_noise", 0.1),
  }
  let checkpoint_every : Int32 = setting(config, "checkpoint_every", 2000)
  guard checkpoint_every > 0 else { fail("checkpoint_every must be positive") }
  let rows : Array[Json] = []
  let mut digest = ""
  while current_iteration < options.iterations {
    let until = ((current_iteration / checkpoint_every + 1) * checkpoint_every).min(
      options.iterations,
    )
    if lunagrad {
      let home = match preflight {
        Some(value) => value
        None => installed_lunagrad()
      }
      let scratch = if output.has_prefix("/") {
        output
      } else {
        @fs.realpath(".") + "/" + output
      }
      runner.run_lunagrad(
        { ..options, iterations: until, },
        () => env.inspect(),
        actions => env.step(actions),
        scratch + ".lunagrad",
        directory => {
          let status = @process.run(home + "/lunagrad-supermimic", [
            "train-iteration-fp32", directory,
          ])
          guard status == 0 else {
            fail(
              "LunaGrad exited with status \{status}. Check the installed worker, GPU architecture, CUDA runtime and cuBLAS.",
            )
          }
        },
        row => {
          rows.push(row)
          println(row.stringify())
        },
      )
    } else {
      runner.run(
        { ..options, iterations: until, },
        () => env.inspect(),
        actions => env.step(actions),
        metrics => {
          let row = metrics.report_json()
          rows.push(row)
          println(row.stringify())
        },
      )
    }
    let saved = runner.checkpoint(identity, Json(env.snapshot()))
    digest = @aligned.save_training_checkpoint(output + ".tmp", saved)
    @fs.rename(output + ".tmp", output, replace=true)
    let result : Json = {
      "checkpoint_sha256": Json(digest),
      "iteration": Json(saved.iteration),
      "counters": Json(saved.counters),
      "hardware_execution": false,
    }
    println(result.stringify())
    current_iteration = until
  }
  if digest == "" {
    digest = @aligned.save_training_checkpoint(
      output + ".tmp",
      runner.checkpoint(identity, Json(env.snapshot())),
    )
    @fs.rename(output + ".tmp", output, replace=true)
  }
  let native_sources = @aligned.source_provenance(
    option(args, "--native-source-root").unwrap_or("src/learning_aligned"),
  )
  let dependencies : Json = {
    "torch": Json::null(),
    "numeric_backend": Json(
      if lunagrad {
        numeric_backend
      } else {
        "MoonBit scalar Float64 reverse-mode AD"
      },
    ),
    "physics_artifact": env.native_identity,
    "module_metadata_sha256": Json(
      @artifacts.sha256(@fs.read_file("moon.mod").binary()),
    ),
  }
  let report = learner.training_report(
    identity,
    config,
    resume_kind,
    current_iteration,
    runner.counters,
    (@async.now() - started).to_double() / 1000.0,
    rows,
    digest,
    physics_settings(environment_config, scene, env),
    Json::object({}),
    native_sources,
    dependencies,
    initialization~,
  )
  let report_path = option(args, "--report").unwrap_or(output + ".report.json")
  @fs.write_file(
    report_path,
    @utf8.encode(report.stringify(indent=2) + "\n"),
    create_mode=CreateOrTruncate,
  )
  (env.close_fn)()
  if args.contains("--evaluate") {
    let eval_loaded = match option(args, "--evaluation-manifest") {
      Some(path) =>
        @aligned.load_motion_manifest(
          path,
          kin,
          split=option(args, "--evaluation-split").unwrap_or("test"),
          storage=reference_storage,
          cache_dir=motion_cache_dir,
          max_gather_frames=max_reference_gather_frames,
        )
      None => loaded
    }
    let eval_learner = @aligned.Learner::new(
      kin,
      eval_loaded.motion,
      config=config_learner,
      mode~,
      seed~,
    )
    let imported = eval_learner.load_weights(
      output,
      scene_sha256,
      expected_sha256=digest,
    )
    let eval_config = {
      ..environment_config,
      eval_mode: true,
      auto_reset: false,
      randomization: false,
      reset_noise: false,
    }
    let eval_n = 1
    let eval_env = execution_environment(
      prototype.new_instance(),
      eval_loaded.motion,
      eval_config,
      seed,
      eval_n,
    )
    errdefer (eval_env.close_fn)()
    let eval_identity : Json = {
      "training_identity": identity,
      "evaluation_manifest_sha256": Json(eval_loaded.manifest_sha256),
      "evaluation_split": Json(eval_loaded.split),
      "evaluation_catalog": eval_loaded.manifest,
    }
    let evaluation = evaluate_native(
      eval_learner, eval_env, eval_config, scene, eval_identity, digest, imported,
    )
    let evaluation_path = option(args, "--evaluation-output").unwrap_or(
      output + ".evaluation.json",
    )
    @fs.write_file(
      evaluation_path,
      @utf8.encode(evaluation.stringify(indent=2) + "\n"),
      create_mode=CreateOrTruncate,
    )
    let receipt : Json = { "evaluation_file": Json(evaluation_path) }
    println(receipt.stringify())
    (eval_env.close_fn)()
  }
}
