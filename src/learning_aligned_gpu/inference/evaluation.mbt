///|
/// Backend-independent full-clip protocol. A frozen policy supplies numeric
/// actions; inference runtime selection does not change observations or scoring.
pub fn evaluate_policy(
  spec : ActorSpec,
  forward : (Array[Array[Double]], Array[Double]) -> Array[Double] raise,
  motion : @aligned.MotionLibrary,
  settings : @aligned.EvaluationSettings,
  reset_frame : (Int32) -> Unit raise,
  inspect_frame : () -> @aligned.CollectorFrame raise,
  step_action : (Array[Double]) -> @aligned.Transition raise,
  clip_indices? : Array[Int32],
  default_q~ : Array[Double] = @aligned.default_joint_positions(),
  strict_kin? : @aligned.Kinematics,
  active_axes~ : Int32 = 29,
  tracking_pre_action~ : Bool = false,
) -> @aligned.EvaluationSummary raise {
  spec.validate()
  let clips = evaluation_clips(motion, settings, clip_indices)
  let summaries : Array[@aligned.ClipSummary] = []
  guard active_axes > 0 && active_axes <= 29 else {
    fail("invalid active joint count")
  }
  for index in clips {
    let start = motion.clip_start[index]
    let expected = motion.clip_end[index] - start
    reset_frame(start)
    let mut history : Array[Array[Double]] = []
    let rewards = []
    let tracking = strict_kin.map(_ => TrackingErrors::new())
    let mut terminated = false
    let mut termination_frame : Int32? = None
    for step in 0..<expected {
      let frame = inspect_frame()
      history = evaluation_history(
        spec, motion, frame, history, default_q, start, step,
      )
      let action = forward(history, motion.goal(frame.frame, spec.goal_frames))
      let tr = step_action(action)
      check_evaluation_transition(tr, frame.frame, frame.episode_step)
      rewards.push(tr.r)
      if (tracking, strict_kin) is (Some(errors), Some(kin)) {
        errors.record(kin, motion, tr, active_axes, tracking_pre_action)
      }
      terminated = tr.terminated
      if terminated {
        termination_frame = Some(step + 1)
      }
      if tr.done() {
        break
      }
    }
    let trial : @aligned.ClipEvaluation = {
      clip_id: motion.names[index],
      expected_steps: expected,
      rewards,
      terminated,
      strict_rmse: tracking.map(errors => errors.rmse(rewards.length())),
      termination_frame,
    }
    // Reduce and release this clip's rewards before reading the next clip.
    summaries.push(@aligned.summarize_evaluations([trial]).per_clip[0])
  }
  summarize_clips(summaries)
}

///|
fn evaluation_clips(
  motion : @aligned.MotionLibrary,
  settings : @aligned.EvaluationSettings,
  clip_indices : Array[Int32]?,
) -> Array[Int32] raise {
  guard settings.eval_mode &&
    !settings.auto_reset &&
    settings.timeout_disabled &&
    !settings.observation_noise &&
    !settings.domain_randomization &&
    settings.simulated_replica_count > 0 else {
    fail(
      "actor evaluation requires full-clip settings without noise, randomization or autoreset",
    )
  }
  let clips = clip_indices.unwrap_or(
    Array::makei(motion.names.length(), i => i),
  )
  guard !clips.is_empty() && clips.length() <= 200000 else {
    fail("evaluation requires 1..200000 clips")
  }
  guard motion.names.length() <= 200000 else {
    fail("evaluation catalog exceeds 200000-clip bound")
  }
  let seen = Array::make(motion.names.length(), false)
  let mut planned_steps = 0L
  for index in clips {
    guard index >= 0 && index < motion.names.length() && !seen[index] else {
      fail("evaluation clips must be distinct valid indices")
    }
    seen[index] = true
    let length = motion.clip_end[index] - motion.clip_start[index]
    guard length > 0 && length <= 1000000 else {
      fail(
        "evaluation requires 1..1000000 transitions per complete clip; it never truncates a clip to fit memory",
      )
    }
    planned_steps += length.to_int64()
  }
  guard planned_steps <=
    2147483647L / settings.simulated_replica_count.to_int64() else {
    fail(
      "evaluation exceeds report counter capacity; select smaller full-clip sets",
    )
  }
  clips
}

///|
fn evaluation_history(
  spec : ActorSpec,
  motion : @aligned.MotionLibrary,
  frame : @aligned.CollectorFrame,
  history : Array[Array[Double]],
  default_q : Array[Double],
  start : Int32,
  step : Int32,
) -> Array[Array[Double]] raise {
  guard frame.frame == start + step && frame.episode_step == step else {
    fail("evaluation adapter reset or frame progression differs from full clip")
  }
  let obs = @aligned.observation(
    frame.state,
    frame.previous,
    frame.xi,
    default_q,
    motion.states[frame.frame],
    spec.mode(),
  )
  if history.is_empty() {
    Array::makei(spec.hist, _ => obs.copy())
  } else {
    let next = history[1:].to_owned()
    next.push(obs)
    next
  }
}

///|
fn check_evaluation_transition(
  transition : @aligned.Transition,
  frame : Int32,
  step : Int32,
) -> Unit raise {
  guard transition.frame == frame &&
    transition.ep_step == step &&
    @numeric.finite(transition.r) else {
    fail("evaluation transition does not match inspected frame")
  }
}

///|
fn sum_precisely(values : Array[Double]) -> Double {
  let mut sum = 0.0
  let mut correction = 0.0
  for value in values {
    let next = sum + value
    correction += if sum.abs() >= value.abs() {
      sum - next + value
    } else {
      value - next + sum
    }
    sum = next
  }
  sum + correction
}

///|
// Rows are already checked by the shared aligned full-clip summarizer. Combine
// those rows with the same equal-clip/frame-weighted aggregation and schema.
fn summarize_clips(
  rows : Array[@aligned.ClipSummary],
) -> @aligned.EvaluationSummary {
  let incomplete = rows.filter(x => !x.protocol_complete).map(x => x.clip_id)
  {
    max_step_reward: 0.1,
    norm_return: sum_precisely(rows.map(x => x.normalized_return)) /
    rows.length().to_double(),
    norm_return_framew: sum_precisely(rows.map(x => x.undiscounted_return)) /
    sum_precisely(rows.map(x => x.maximum_full_clip_return)),
    failed: rows.filter(x => x.failed).map(x => x.clip_id),
    completed: rows.filter(x => x.completed_full_duration).length(),
    incomplete_protocol_clips: incomplete,
    missing_clips: [],
    unexpected_clips: [],
    benchmark_complete: incomplete.is_empty(),
    physical_steps: rows.fold(init=0, (total, x) => total + x.executed_steps),
    strict_evaluated: rows.filter(x => x.strict_passed is Some(_)).length(),
    strict_passed: rows.filter(x => x.strict_passed == Some(true)).length(),
    strict_all_passed: !rows.is_empty() &&
    rows.all(x => x.strict_passed == Some(true)),
    per_clip: rows,
  }
}
