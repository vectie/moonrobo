///|
/// Paired full/stopped policy-input parameter gradients, strict logit-RMS calibration and actual physics returns.
pub async fn run_gradient_route(
  diagnostic_path : String,
  library : String,
  scene : String,
  output : String,
) -> Unit {
  let diagnostic_path = @fs.realpath(diagnostic_path)
  let output = @fs.realpath(output)
  let started = @async.now()
  let charter = @artifacts.load_json(output + "/config.json")
  verify_hash(
    diagnostic_path + "/report.json",
    text(charter, "diagnostic_report_sha256"),
  )
  let diagnostic = @artifacts.load_json(diagnostic_path + "/report.json")
  let action_path = @fs.realpath(text(diagnostic, "source_study"))
  verify_hash(
    action_path + "/report.json",
    text(diagnostic, "source_report_sha256"),
  )
  let action_report = @artifacts.load_json(action_path + "/report.json")
  let baseline_path = @fs.realpath(text(action_report, "source_study"))
  verify_hash(
    baseline_path + "/report.json",
    text(charter, "baseline_report_sha256"),
  )
  let baselines = @artifacts.load_json(baseline_path + "/report.json")
  let source = @fs.realpath(text(baselines, "source_study"))
  verify_hash(source + "/report.json", text(charter, "source_report_sha256"))
  let previous = @artifacts.load_json(source + "/report.json")
  let learning = merge(field(previous, "config"), { "actor_critic_tail": false })
  let config = merge(learning, charter)
  let references_path = @fs.realpath(text(baselines, "references"))
  let (manifest, references) = @reference.load_references(references_path)
  verify_hash(
    references_path + "/manifest.json",
    text(previous, "reference_manifest_sha256"),
  )
  let dt = number(field(manifest, "layout"), "dt_s")
  let runtime = @native_physics.Runtime::open(library, scene)
  let source_records = record_map(previous)
  let baseline_records = record_map(baselines)
  let methods : Array[String] = @json.from_json(field(charter, "methods"))
  let seeds : Array[Int32] = @json.from_json(field(charter, "seeds"))
  let gradient_routes : Array[String] = @json.from_json(
    field(charter, "gradient_routes"),
  )
  guard gradient_routes.contains("full") &&
    gradient_routes.contains("stop-policy-inputs") else {
    fail("gradient-route comparison requires both declared routes")
  }
  let clip_ids : Array[Int32] = @json.from_json(
    field(charter, "probe_clip_indices"),
  )
  let amplitudes : Array[Double] = @json.from_json(
    field(charter, "logit_rms_steps"),
  )
  let signs : Array[Double] = @json.from_json(field(charter, "probe_signs"))
  @fs.mkdir(output + "/directions", recursive=true)
  let records : Array[Json] = []
  let rows : Array[Json] = []
  let baseline_trials : Array[Json] = []
  let mut new_records = 0
  let mut reused_records = 0
  for route_method in methods {
    for seed in seeds {
      let original = @reference.select_run(previous, route_method, seed)
      let old = @reference.select_run(baselines, route_method, seed)
      let actor_path = child(baseline_path, text(old, "before_checkpoint"))
      let model_path = child(baseline_path, text(old, "model_checkpoint"))
      verify_hash(actor_path, text(old, "before_sha256"))
      verify_hash(model_path, text(old, "model_sha256"))
      let (actor, metadata) = @reference.load_reference_actor(actor_path)
      let geometry = @reference.kinematics_from_spec(metadata.kinematics)
      let (model, _) = @reference.load_reference_dynamics(model_path)
      let frozen_model = model.network.parameters.copy()
      let base_state = Json(actor)
      let base = actor.parameters()
      let schedule = @reference.ReferenceSchedule::new(
        references.map(r => try! r.clip()),
        geometry,
        [0, 500, 1000],
        dt,
      )
      let cycles = array(original, "cycles")
      let training_ids : Array[String] = @json.from_json(
        field(cycles[cycles.length() - 1], "training_episode_ids"),
      )
      let training = @reference.restore_record_group(
        source,
        training_ids.map(id => source_records[id]),
        actor,
        schedule,
        number(learning, "gamma"),
      )
      let origin_ids = Sampler::new(
        integer(charter, "gradient_origin_seed_base") + seed,
        optional_adapter(config),
      ).indices(
        training.points.length(),
        integer(charter, "gradient_origin_samples"),
      )
      let calibration_ids = Sampler::new(
        integer(charter, "calibration_origin_seed_base") + seed,
        optional_adapter(config),
      ).indices(
        training.points.length(),
        integer(charter, "calibration_origin_samples"),
      )
      let gradient_batch = origin_ids.map(i => training.points[i])
      let calibration = calibration_ids.map(i => training.points[i])
      let (full_forward, full_active, full_gradient) = objective(
        model,
        actor,
        gradient_batch,
        geometry,
        schedule,
        learning,
        @reference.Full,
        true,
      )
      let (stopped_forward, stopped_active, stopped_gradient) = objective(
        model,
        actor,
        gradient_batch,
        geometry,
        schedule,
        learning,
        @reference.StopPolicyInputs,
        true,
      )
      guard full_forward == stopped_forward && full_active == stopped_active else {
        fail("backward-route ablation changed forward controller")
      }
      let full_norm = norm(full_gradient)
      let stopped_norm = norm(stopped_gradient)
      guard @numeric.finite(full_norm) &&
        @numeric.finite(stopped_norm) &&
        full_norm > 0 &&
        stopped_norm > 0 else {
        fail("invalid actor parameter direction")
      }
      let cosine = dot(full_gradient, stopped_gradient) /
        (full_norm * stopped_norm)
      let comparisons : Map[Int32, Json] = Map([])
      for comparison in array(old, "comparisons") {
        comparisons[integer(comparison, "clip_index")] = comparison
      }
      let baseline_returns : Array[Json] = []
      for clip in clip_ids {
        let comparison = comparisons[clip]
        let record = @reference.inherited_record(
          baseline_records[text(comparison, "before_episode_id")],
          baseline_path,
        )
        guard text(field(record, "behavior"), "sha256") ==
          text(old, "before_sha256") else {
          fail("baseline actor mismatch")
        }
        records.push(record)
        reused_records += 1
        baseline_trials.push(field(comparison, "before_trial"))
        baseline_returns.push(field(comparison, "actual_before"))
      }
      for route_string in gradient_routes {
        let feedback = route(route_string)
        let gradient = if feedback == @reference.Full {
          full_gradient
        } else {
          stopped_gradient
        }
        let gradient_norm = norm(gradient)
        let direction = gradient.map(v => v / gradient_norm)
        actor.set_parameters(base)
        let direction_path = output +
          "/directions/" +
          route_method +
          "-seed-" +
          seed.to_string() +
          "-" +
          route_string +
          ".moon.json"
        let direction_sha = save_direction(
          direction_path,
          actor,
          direction,
          text(old, "before_sha256"),
          {
            "gradient_route": Json(route_string),
            "gradient_norm": Json(gradient_norm),
          },
        )
        let initial_means = raw_means(actor, calibration, schedule)
        actor.set_parameters(
          Array::makei(base.length(), i => base[i] + 0.001 * direction[i]),
        )
        let response = rms_difference(
            raw_means(actor, calibration, schedule),
            initial_means,
          ) /
          0.001
        guard @numeric.finite(response) && response >= 0.00000001 else {
          fail("parameter direction has no calibration response")
        }
        actor.set_parameters(base)
        let outcomes : Array[Json] = []
        let all_trials : Array[Json] = []
        for amplitude in amplitudes {
          for sign in signs {
            let (coefficient, achieved, iterations) = @reference.calibrate_direction(
              base,
              direction,
              amplitude,
              sign,
              response,
              parameters => {
                actor.set_parameters(parameters)
                raw_means(actor, calibration, schedule)
              },
            )
            let (predicted_after, _, _) = objective(
              model,
              actor,
              gradient_batch,
              geometry,
              schedule,
              learning,
              @reference.Full,
              false,
            )
            let behavior : Json = {
              "checkpoint": Json(actor_path),
              "sha256": Json(text(old, "before_sha256")),
              "direction_file": Json(direction_path),
              "direction_sha256": Json(direction_sha),
              "coefficient": Json(coefficient),
            }
            let role = "gradient-" +
              route_string +
              "-amp-" +
              amplitude.to_string() +
              "-sign-" +
              sign.to_string()
            let folder = output +
              "/" +
              route_method +
              "/seed-" +
              seed.to_string()
            let group = @reference.physical_group(
              runtime,
              references,
              schedule,
              actor,
              geometry,
              learning,
              seed,
              5,
              role,
              folder,
              output,
              behavior,
              [0],
              clip_ids,
              route_method,
            )
            records.append(group.records)
            all_trials.append(group.trials)
            new_records += group.records.length()
            let returns = physical_returns(
              group.batch,
              clip_ids,
              number(learning, "gamma"),
            )
            let mut prefix_change = 0.0
            let mut full_change = 0.0
            for i in 0..<returns.length() {
              prefix_change += number(returns[i], "prefix_return") -
                number(baseline_returns[i], "prefix_return")
              full_change += number(returns[i], "full_return") -
                number(baseline_returns[i], "full_return")
            }
            outcomes.push({
              "target_logit_rms": Json(amplitude),
              "achieved_logit_rms": Json(achieved),
              "sign": Json(sign),
              "coefficient": Json(coefficient),
              "calibration_iterations": Json(iterations),
              "predicted_after": Json(predicted_after),
              "predicted_change": Json(predicted_after - full_forward),
              "trials": Json(group.trials),
              "returns": Json(returns),
              "mean_prefix_change": Json(
                prefix_change / returns.length().to_double(),
              ),
              "mean_full_change": Json(
                full_change / returns.length().to_double(),
              ),
            })
          }
        }
        actor.set_parameters(base)
        rows.push({
          "method": Json(route_method),
          "seed": Json(seed),
          "gradient_route": Json(route_string),
          "base_actor": Json(actor_path),
          "base_actor_sha256": Json(text(old, "before_sha256")),
          "model_checkpoint": Json(model_path),
          "model_sha256": Json(text(old, "model_sha256")),
          "training_episode_ids": Json(training_ids),
          "gradient_origin_indices": Json(origin_ids),
          "calibration_origin_indices": Json(calibration_ids),
          "equal_forward_objective": true,
          "forward_objective": Json(full_forward),
          "active_imagined_steps": Json(full_active),
          "gradient_norm": Json(gradient_norm),
          "route_gradient_cosine": Json(cosine),
          "full_gradient_projection": Json(dot(full_gradient, direction)),
          "surrogate_gradient_projection": Json(
            dot(stopped_gradient, direction),
          ),
          "direction_file": Json(direction_path),
          "direction_sha256": Json(direction_sha),
          "outcomes": Json(outcomes),
          "trials": Json(all_trials),
          "baseline_returns": Json(baseline_returns),
        })
      }
      guard model.network.parameters == frozen_model &&
        Json(actor) == base_state else {
        fail("gradient probe did not restore frozen base")
      }
    }
  }
  ignore(
    @artifacts.save_json(output + "/report.json", {
      "format": "moonrobo.moonbit-reference-gradient-route.v1",
      "config": config,
      "source_study": Json(source),
      "source_report_sha256": Json(text(charter, "source_report_sha256")),
      "diagnostic_study": Json(diagnostic_path),
      "diagnostic_source_sha256": Json(
        text(charter, "diagnostic_report_sha256"),
      ),
      "baseline_study": Json(baseline_path),
      "baseline_report_sha256": Json(text(charter, "baseline_report_sha256")),
      "references": Json(references_path),
      "reference_manifest_sha256": field(previous, "reference_manifest_sha256"),
      "initial": {
        "role": "same-seed-cycle-5-starting-policies",
        "trials": Json(baseline_trials),
      },
      "runs": Json(rows),
      "physical_records": Json(records),
      "new_physical_records": Json(new_records),
      "reused_physical_records": Json(reused_records),
      "provider_seconds": Json((@async.now() - started).to_double() / 1000),
      "physical_execution_allowed": false,
      "release_qualified": false,
      "scope": field(charter, "budget_and_selection"),
    }),
  )
}
