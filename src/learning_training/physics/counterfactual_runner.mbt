///|
/// Complete train-only physical counterfactual collection from restored integration states.
pub async fn run_counterfactual(
  library : String,
  scene : String,
  config_path : String,
  experiment_path : String,
  policies_directory : String,
  output : String,
) -> Unit {
  let config = @artifacts.load_json(config_path)
  let experiment = @artifacts.load_json(experiment_path)
  let runtime = @native_physics.Runtime::open(library, scene)
  let policy_seeds : Array[Int32] = @json.from_json(
    field(config, "policy_seeds"),
  )
  let reset_seeds : Array[Int32] = @json.from_json(field(config, "reset_seeds"))
  let snapshots : Array[Int32] = @json.from_json(
    field(config, "snapshot_steps"),
  )
  guard policy_seeds.length() == reset_seeds.length() else {
    fail("counterfactual policy/reset seed lengths differ")
  }
  let cases : Array[Json] = @json.from_json(field(experiment, "cases"))
  let branch_config : BranchConfig = {
    branch_steps: integer(config, "branch_steps"),
    pulse_steps: integer(config, "pulse_steps"),
    dt: number(experiment, "control_dt_s"),
    fall_height: number(config, "fall_height_m"),
    fall_upright: number(config, "fall_upright_z"),
  }
  let episodes : Array[@native_physics.Episode] = []
  let episode_json : Array[Json] = []
  let trials : Array[Json] = []
  let parents : Array[Json] = []
  let omitted : Array[Json] = []
  let checkpoint_digests : Map[String, Json] = Map([])
  let mut restore_error = 0.0
  let mut falls = 0
  let mut transitions = 0
  let mut late_transitions = 0
  for index in 0..<policy_seeds.length() {
    let policy_seed = policy_seeds[index]
    let reset_seed = reset_seeds[index]
    let checkpoint_path = actor_path(policies_directory, policy_seed)
    let checkpoint_bytes = @fs.read_file(checkpoint_path).binary()
    let digest = @artifacts.sha256(checkpoint_bytes)
    let actor = @training.actor_from_checkpoint(
      @training.load_learning_checkpoint(
        checkpoint_path,
        "g1-actor",
        expected_sha256=digest,
      ),
    )
    checkpoint_digests[checkpoint_path] = Json(digest)
    let predict = (obs, goal) => actor.predict(obs, goal)
    for case_json in cases {
      if text(case_json, "split") != "train" {
        continue
      }
      let case : @native_physics.Case = @json.from_json(case_json)
      guard ["stand", "pose_offset"].contains(case.motion) else {
        fail("counterfactual branch goals must be constant")
      }
      let rng = @numeric.Rng::new(reset_seed.reinterpret_as_uint())
      let origins : Map[Int32, BranchOrigin] = Map([])
      let controls : Array[Array[Double]] = []
      let trace = fn(
        step : Int32,
        action : Array[Double],
        goal : Array[Double],
      ) -> Unit {
        if snapshots.contains(step) {
          let previous = if step == 0 {
            try! runtime.clip_control(
              runtime.q_indices().map(i => runtime.state()[i]),
            )
          } else {
            controls[step - 1]
          }
          origins[step] = {
            integration: runtime.integration(),
            previous,
            goal,
            start_step: step,
            parent_episode_id: "pending",
          }
        }
        controls.push(action.copy())
      }
      let offset = if case.motion == "pose_offset" {
        let limits = field(case_json, "goal_offset_rad")
        Some(
          @native_physics.pose_offset(
            runtime.joint_names(),
            number(limits, "lower"),
            number(limits, "waist"),
            number(limits, "upper"),
            runtime.joint_names().map(_ => 2 * rng.uniform() - 1),
          ),
        )
      } else {
        None
      }
      let (parent, parent_trial) = runtime.rollout(
        case,
        reset_seed,
        "policy",
        number(experiment, "duration_s"),
        branch_config.dt,
        () => rng.normal(),
        fall_height=branch_config.fall_height,
        fall_upright=branch_config.fall_upright,
        policy=predict,
        offset?,
        trace~,
      )
      let parent_id = parent.id + "-" + digest
      let saved_origins : Array[Json] = []
      for start in snapshots {
        guard origins.get(start) is Some(raw_origin) else {
          omitted.push({
            "parent_episode_id": Json(parent_id),
            "start_step": Json(start),
            "reason": "parent-already-ended",
          })
          continue
        }
        let origin : BranchOrigin = {
          ..raw_origin,
          parent_episode_id: parent_id,
        }
        saved_origins.push({
          "integration": Json(origin.integration),
          "start_step": Json(origin.start_step),
          "previous": Json(origin.previous),
          "goal": Json(origin.goal),
          "parent_episode_id": Json(parent_id),
        })
        let pulse_rng = @numeric.Rng::new(
          reset_seed.reinterpret_as_uint() ^
          (policy_seed.reinterpret_as_uint() * 0x9E3779B9U) ^
          (start.reinterpret_as_uint() * 0x85EBCA6BU) ^
          1931U,
        )
        let bound = number(config, "pulse_clip_rad")
        let std = number(config, "pulse_std_rad")
        guard bound >= 0 && std >= 0 else { fail("negative pulse scale") }
        let delta = Array::makei(origin.goal.length(), _ => {
          let v = std * pulse_rng.normal()
          if v < -bound {
            -bound
          } else if v > bound {
            bound
          } else {
            v
          }
        })
        for sign in [0, 1, -1] {
          let episode_id = parent_id +
            "-step-" +
            start.to_string() +
            "-branch-" +
            sign.to_string()
          let pulse = delta.map(v => sign.to_double() * v)
          let (episode, trial) = branch_rollout(
            runtime, origin, case, predict, pulse, branch_config, episode_id,
          )
          if sign == 0 {
            restore_error = @cmp.maximum(
              restore_error,
              unperturbed_replay_error(parent, start, episode),
            )
          }
          if trial.failed {
            falls += 1
          }
          transitions += episode.steps.length()
          for step in episode.steps {
            if step.time_s >= 2 {
              late_transitions += 1
            }
          }
          let row = episode.to_json()
          match row {
            Object(fields) => {
              fields["parent_episode_id"] = Json(parent_id)
              fields["parent_step"] = Json(start)
              fields["perturbation_rad"] = Json(pulse)
              fields["pulse_steps"] = Json(branch_config.pulse_steps)
            }
            _ => ()
          }
          episodes.push(episode)
          episode_json.push(row)
          trials.push({
            "episode_id": Json(episode.id),
            "case_id": Json(case.id),
            "parent_step": Json(start),
            "steps": Json(episode.steps.length()),
            "failed": Json(trial.failed),
            "end_reason": Json(trial.end_reason),
            "branch_seconds": Json(trial.simulated_seconds),
            "parent_elapsed_seconds": Json(start.to_double() * branch_config.dt),
            "joint_rmse_rad": Json(trial.joint_rmse_rad),
            "pulse_sign": Json(sign),
            "replay": Json(trial.replay),
          })
        }
      }
      parents.push({
        "episode_id": Json(parent_id),
        "case_id": Json(case.id),
        "policy_seed": Json(policy_seed),
        "reset_seed": Json(reset_seed),
        "steps": Json(parent.steps.length()),
        "end_reason": Json(parent_trial.end_reason),
        "origins": Json(saved_origins),
      })
    }
  }
  let dataset = runtime.dataset(
    episodes,
    text(experiment, "source_revision"),
    dt=branch_config.dt,
    episode_json~,
  )
  match dataset {
    Object(fields) => {
      fields["dataset_id"] = Json("g1-counterfactual-physical-branches")
      fields["provenance"] = Json(
        runtime.version() +
        " restored pre-fall training states with paired action pulses and retained source-family ownership",
      )
    }
    _ => ()
  }
  let summary : Json = {
    "episodes": Json(episodes.length()),
    "transitions": Json(transitions),
    "falls": Json(falls),
    "branch_time_limits": Json(episodes.length() - falls),
    "after_two_second_transitions": Json(late_transitions),
    "maximum_unperturbed_replay_error": Json(restore_error),
    "omitted_origins": Json(omitted.length()),
  }
  let report : Json = {
    "format": "moonrobo.moonbit-counterfactual-collection.v1",
    "config": config,
    "experiment": experiment,
    "checkpoint_sha256": Json(checkpoint_digests),
    "summary": summary,
    "parents": Json(parents),
    "omitted": Json(omitted),
    "trials": Json(trials),
    "physical_execution_allowed": false,
    "scope": "training-only finite branches, not qualification trials",
    "parity_status": "awaiting-python-comparison",
  }
  if !@fs.exists(output) {
    @fs.mkdir(output)
  }
  ignore(@artifacts.save_json(output + "/dataset.json", dataset))
  ignore(@artifacts.save_json(output + "/report.json", report))
  ignore(@artifacts.save_json(output + "/summary.json", summary))
}
