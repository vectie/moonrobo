// Pair by requested conditions. Elapsed duration is an outcome and must never
// be used to shrink the comparison window after a fall.
const fields = ['case_id', 'seed', 'reference_start_step', 'reference_start_time_s',
  'requested_seconds', 'scoring', 'body_sha256', 'scene_sha256', 'joints_sha256',
  'reference_sha256', 'simulator_version', 'clock_hz', 'evaluation_mode']
const channels = ['root_height_m', 'upright_z', 'contacts', 'root_position_error_m',
  'body_position_error_m', 'root_orientation_error_rad']
const tolerance = 1e-9

export function pairLearningTrial(report, index) {
  const candidate = report.candidate.trials[index]
  if (!candidate) throw new Error('Select a recorded trial.')
  const sameCase = report.baseline.trials.filter(row =>
    row.case_id === candidate.case_id && row.seed === candidate.seed)
  const matches = sameCase.filter(row => fields.every(key => row[key] === candidate[key]))
  const mismatch = matches.length === 1 ? [] : sameCase.length
    ? fields.filter(key => sameCase.every(row => row[key] !== candidate[key])) : ['case_id', 'seed']
  return { candidate, baseline: matches.length === 1 ? matches[0] : null, mismatch }
}

export function firstDifference({ baseline, candidate }) {
  if (!baseline) return null
  let j = 0
  for (const [index, frame] of candidate.replay.entries()) {
    while (baseline.replay[j]?.time_s < frame.time_s - tolerance) j++
    const other = baseline.replay[j]
    if (!other) break
    if (Math.abs(frame.time_s - other.time_s) > tolerance) continue
    const channel = channels.find(key => Number.isFinite(frame[key]) && Number.isFinite(other[key]) &&
      Math.abs(frame[key] - other[key]) > tolerance)
    if (channel) return { index, time_s: frame.time_s, channel, baseline: other[channel], candidate: frame[channel] }
  }
  return null
}

export function trialHorizon(evidence, trial) {
  if (Number.isFinite(trial.requested_seconds)) return trial.requested_seconds
  if (evidence.evaluation_mode === 'fresh-ten-second') return 10
  if (evidence.evaluation_mode === 'repeat-two-second' || evidence.evaluation_mode === 'fresh-two-second') return 2
  if (!evidence.evaluation_mode || evidence.evaluation_mode === 'original') {
    return evidence.original_duration_s ?? evidence.followup?.original_duration_s ?? null
  }
  return null
}

export function incomplete(trial, horizon = trial.requested_seconds) {
  return trial.failed || ['fall', 'fallen'].includes(trial.end_reason) ||
    (Number.isFinite(horizon) && (!Number.isFinite(trial.simulated_seconds) ||
      Math.abs(trial.simulated_seconds - horizon) > tolerance))
}

const hashFields = ['body_sha256', 'scene_sha256', 'joints_sha256', 'reference_sha256']
const basis = ['task', ...hashFields, 'simulator_version', 'clock_hz', 'scoring', 'evaluation_mode']
const filled = value => typeof value === 'string' && Boolean(value.trim())
const digest = value => typeof value === 'string' && /^(sha256:)?[a-f0-9]{64}$/.test(value)
const uniqueList = values => Array.isArray(values) && values.length > 0 &&
  values.every(filled) && new Set(values).size === values.length

// An operator fills in the parts a historical physics report cannot establish.
// This is a review worksheet. It cannot launch work or qualify a policy.
export function reviewDraft(evidence, checkpoint, index, quality) {
  const pair = pairLearningTrial(evidence.report, index)
  const trial = pair.candidate
  const context = Object.fromEntries(basis.map(key => [key, trial[key] ?? '']))
  context.evaluation_mode = evidence.evaluation_mode || 'original'
  const horizon = trialHorizon(evidence, trial)
  return {
    format: 'moonrobo.trial-review.v1', source: 'recorded-simulation',
    experiment_id: evidence.experiment_id, training_seed: evidence.seed,
    physics: evidence.data_ref, checkpoint, ...pair, horizon,
    quality, difference: firstDifference(pair),
    expected: { completed: true, requested_seconds: horizon, limits: evidence.report.tracking_quality_target?.maximum_per_trial || null },
    result: { completed: !incomplete(trial, horizon) && Number.isFinite(horizon), end_reason: trial.end_reason, last: trial.replay.at(-1) },
    plan: { ...context, baseline: '', reference_samples: [], held_out: [], stopping_rule: '',
      frozen_actor_sha256: checkpoint?.checksum || '', baseline_context: { ...context } },
  }
}

export function trainingReview(draft, plan) {
  const { candidate, baseline, horizon, checkpoint } = draft
  const missing = [], changed = []
  for (const key of basis) {
    const valid = key === 'clock_hz' ? Number.isFinite(plan[key]) && plan[key] > 0
      : hashFields.includes(key) ? digest(plan[key]) : filled(plan[key])
    if (!valid) missing.push(key)
    else if (plan.baseline_context?.[key] !== plan[key] ||
      (draft.plan[key] !== '' && draft.plan[key] !== plan[key])) changed.push(key)
  }
  for (const key of ['baseline', 'stopping_rule']) if (!filled(plan[key])) missing.push(key)
  if (!uniqueList(plan.reference_samples)) missing.push('reference_samples')
  if (!uniqueList(plan.held_out) || plan.held_out.some(id => plan.reference_samples?.includes?.(id) || id === candidate.case_id)) missing.push('held_out')
  if (!digest(plan.frozen_actor_sha256) || plan.frozen_actor_sha256 !== checkpoint?.checksum) missing.push('frozen_actor_sha256')
  if (!filled(candidate.case_id) || !Number.isSafeInteger(candidate.seed) ||
      !Number.isSafeInteger(candidate.reference_start_step) || candidate.reference_start_step < 0) missing.push('clip_seed_origin')
  if (!Number.isFinite(horizon) || horizon <= 0) missing.push('requested_seconds')
  if (!baseline) missing.push('matching_baseline')
  if (!draft.expected.limits || !draft.quality) missing.push('tracking_limits')
  const failed = Boolean(incomplete(candidate, horizon) || draft.quality?.passed === false)
  return { missing, changed, failed, reviewable: !missing.length && !changed.length && !failed }
}
