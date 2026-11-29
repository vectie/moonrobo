///|
/// Original training-report metric names, independent of the checkpoint format.
pub fn IterationMetrics::report_json(self : IterationMetrics) -> Json {
  let fields : Map[String, Json] = {
    "iteration": Json(self.iteration),
    "learning_rate": Json(self.learning_rate),
    "actor_readiness": Json(self.actor_readiness),
    "actor_readiness_scope": "extra steps lower effective update/data ratio",
    "world_model": {
      "wm_loss": Json(self.world.loss),
      "wm_err8": Json(self.world.last_error),
      "wm_updates": Json(self.world.updates),
    },
  }
  if self.policy is Some(p) {
    fields["policy"] = {
      "pi_loss": Json(p.policy_loss),
      "v_loss": Json(p.critic_loss),
      "pi_gradnorm": Json(p.gradient_norm),
      "imag_rew": Json(p.imagined_reward),
      "imag_survival": Json(p.imagined_survival),
      "actor_updates": 1,
      "critic_updates": Json(p.critic_updates),
      "imagined_steps": Json(p.imagined_steps),
      "critic_tail": true,
    }
  }
  Json::object(fields)
}

///|
/// Hash the preserved comparison sources and the native implementation separately.
pub async fn source_provenance(
  python_root : String,
  native_root : String,
) -> (Json, Json) {
  let python : Map[String, Json] = Map([])
  for name in @fs.readdir(python_root, sort=true) {
    if name.has_suffix(".py") {
      python[name] = Json(
        @artifacts.sha256(@fs.read_file(python_root + "/" + name).binary()),
      )
    }
  }
  let native : Map[String, Json] = Map([])
  for
    subdir in [
      "", "assets/", "physics/", "cmd/", "usd/", "native/", "gpu_protocol/", "gpu_native/",
      "producer/", "producer/native/", "storage/",
    ] {
    let dir = native_root + "/" + subdir
    for name in @fs.readdir(dir, sort=true) {
      if name.has_suffix(".mbt") ||
        name.has_suffix(".cpp") ||
        name.has_suffix(".c") ||
        name.has_suffix(".cu") ||
        name.has_suffix(".h") ||
        name == "moon.pkg" ||
        name == "CMakeLists.txt" {
        native[subdir + name] = Json(
          @artifacts.sha256(@fs.read_file(dir + name).binary()),
        )
      }
    }
  }
  (Json::object(python), Json::object(native))
}

///|
pub fn Learner::training_report(
  self : Learner,
  identity : Json,
  config : Json,
  resume_kind : String,
  iteration : Int32,
  counters : TrainingCounters,
  wall_seconds : Double,
  updates : Array[Json],
  checkpoint_sha256 : String,
  physics_settings : Json,
  python_sources : Json,
  native_sources : Json,
  dependencies : Json,
  initialization? : Json,
) -> Json raise {
  guard finite(wall_seconds) && wall_seconds >= 0.0 else {
    fail("invalid training report wall time")
  }
  let profile = match config {
    Object(fields) => fields.get("profile").unwrap_or(Json::null())
    _ => Json::null()
  }
  {
    "format": "moonrobo.supermimic-aligned-training.v1",
    "profile": profile,
    "identity": identity,
    "config": config,
    "resume_kind": Json(resume_kind),
    "iteration": Json(iteration),
    "counters": Json(counters),
    "wall_seconds_this_invocation": Json(wall_seconds),
    "updates": Json(updates),
    "result_scope": Json(
      if profile == Json("cpu-smoke") ||
        profile == Json("smc-protocol-cpu-check") {
        "method-integration smoke"
      } else {
        "training"
      },
    ),
    "hardware_execution": false,
    "checkpoint_sha256": Json(checkpoint_sha256),
    "physics_settings": physics_settings,
    "source_files": python_sources,
    "moonbit_source_files": native_sources,
    "parameters": {
      "wm": Json(self.wm.net.parameters.length()),
      "pi": Json(
        self.policy.encoder.parameters.length() +
        self.policy.decoder.parameters.length(),
      ),
      "critic": Json(self.critic.net.parameters.length()),
    },
    "motion_frames": Json(self.motion.states.length()),
    "dependencies": dependencies,
    "initialization": initialization.unwrap_or(Json::null()),
    "numerical_parity": "MoonBit float64; RNG and reduction order differ from Torch; differential execution deferred",
  }
}
