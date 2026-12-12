// Pair by requested conditions. Elapsed duration is an outcome and must never
// be used to shrink the comparison window after a fall.
const alignment = ['reference_start_step', 'reference_start_time_s', 'requested_seconds']
const hashes = ['body_sha256', 'scene_sha256', 'joints_sha256', 'reference_sha256']
const basis = ['task', ...hashes, 'simulator_version', 'clock_hz', 'scoring', 'evaluation_mode']
const channels = ['root_height_m', 'upright_z', 'contacts', 'root_position_error_m',
  'body_position_error_m', 'root_orientation_error_rad']
const tolerance = 1e-9
const filled = value => typeof value === 'string' && Boolean(value.trim())
const digest = value => typeof value === 'string' && /^(sha256:)?[a-f0-9]{64}$/.test(value)
const bare = value => digest(value) ? value.replace(/^sha256:/, '') : value
const valid = (key, value) => key === 'clock_hz' ? Number.isFinite(value) && value > 0
  : hashes.includes(key) ? digest(value) : filled(value)
const uniqueList = values => Array.isArray(values) && values.length > 0 &&
  values.every(id => filled(id) && id === id.trim()) && new Set(values).size === values.length

// Only a manifest bound to this physics report and its study can supply
// shared reference metadata. Older payloads still support trace inspection.
function referenceContext(report, source) {
  const target = report.tracking_quality_target
  const study = report.training?.source_study_sha256 ?? report.source_study_sha256
  if (source?.status !== 'bound' || !digest(source.reference_manifest_sha256) ||
      bare(source.reference_manifest_sha256) !== bare(target?.reference_manifest_sha256) ||
      !digest(source.study_sha256) || (study && bare(source.study_sha256) !== bare(study)) ||
      (target.dt_s != null && source.dt_s !== target.dt_s) ||
      !uniqueList(source.training_ids)) return null
  return source
}

function conditions(report, side, trial, evidence, reference) {
  const target = report.tracking_quality_target
  const dt = target?.dt_s ?? reference?.dt_s
  const loaded = reference?.models?.[side]
  const shared = {
    task: report.evaluation_protocol?.kind,
    evaluation_mode: evidence.evaluation_mode ?? report.evaluation_mode ?? 'original',
    clock_hz: Number.isFinite(dt) && dt > 0 ? 1 / dt : undefined,
    scoring: target?.format,
    reference_sha256: reference?.clip_hashes?.[trial.case_id],
    scene_sha256: reference?.scene_sha256,
    simulator_version: reference?.simulator_version,
    joints_sha256: reference?.joints_sha256,
  }
  const values = {}, conflicts = []
  for (const key of basis) {
    // Only the individual evaluations can identify the loaded bodies. The
    // shared scene names an include that may have changed between runs.
    const sharedValue = key === 'body_sha256' ? undefined : report[key]
    const recorded = [trial[key], report[side][key], loaded?.[key], sharedValue, shared[key]]
      .filter(v => v != null && v !== '').map(v => hashes.includes(key) ? bare(v) : v)
    values[key] = recorded[0] ?? ''
    if (new Set(recorded).size > 1) conflicts.push(key)
  }
  return { values, conflicts }
}

export function pairLearningTrial(report, index, evidence = {}) {
  const candidate = report.candidate.trials[index]
  if (!candidate) throw new Error('Select a recorded trial.')
  const reference = referenceContext(report, evidence.reference_context)
  const left = conditions(report, 'candidate', candidate, evidence, reference)
  const sameCase = report.baseline.trials.filter(row =>
    row.case_id === candidate.case_id && row.seed === candidate.seed)
  const matches = sameCase.filter(row => alignment.every(key => row[key] === candidate[key]))
  const prior = matches.length === 1 ? matches[0] : null
  const right = prior ? conditions(report, 'baseline', prior, evidence, reference) : null
  let mismatch
  if (!sameCase.length) mismatch = ['case_id', 'seed']
  else if (matches.length > 1) mismatch = ['ambiguous_baseline']
  else if (!prior) mismatch = alignment.filter(key => sameCase.some(row => row[key] !== candidate[key]))
  else {
    const conflicts = new Set([...left.conflicts, ...right.conflicts])
    for (const key of basis) {
      const a = left.values[key], b = right.values[key]
      // A known value on just one side is a gap. Keep that side intact.
      if ((a !== '' && !valid(key, a)) || (b !== '' && !valid(key, b)) ||
          (a !== '' && b !== '' && a !== b)) conflicts.add(key)
    }
    mismatch = [...conflicts]
  }
  const unknown = basis.filter(key => !valid(key, left.values[key]) || !valid(key, right?.values[key]))
  if (candidate.reference_start_step == null) unknown.push('reference_start_step')
  if (!Number.isFinite(trialHorizon(evidence, candidate))) unknown.push('requested_seconds')
  if ((evidence.reference_context || report.tracking_quality_target?.reference_manifest_sha256) &&
      !reference?.clip_hashes?.[candidate.case_id]) unknown.push('reference_context')
  return {
    candidate, baseline: mismatch.length ? null : prior, mismatch, unknown,
    comparison: mismatch.length ? 'unmatched' : unknown.length ? 'provisional' : 'matched',
    recorded: { candidate: left.values, baseline: right?.values ?? {} },
  }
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

// Bookmarks are only for navigation. A gap breaks the five-sample streak.
export function failureWindow(trial, horizon, clockHz) {
  if (!incomplete(trial, horizon)) return null
  const frames = trial.replay
  const start = frames.findIndex(frame => frame.time_s >= frames.at(-1).time_s - 2 - tolerance)
  let streak = 0
  for (let i = 0; i < start && valid('clock_hz', clockHz); i++) {
    const frame = frames[i]
    if (i && Math.abs(frame.time_s - frames[i-1].time_s - 1 / clockHz) > tolerance) streak = 0
    streak = Number.isFinite(frame.body_position_error_m) && frame.body_position_error_m > 0.05 ? streak + 1 : 0
    if (streak === 5) return { start, earlier: i }
  }
  return { start, earlier: null }
}

// An operator fills in the parts a historical physics report cannot establish.
// This is a review worksheet. It cannot launch work or qualify a policy.
export function reviewDraft(evidence, checkpoint, index, quality) {
  const { report } = evidence
  const pair = pairLearningTrial(report, index, evidence)
  const trial = pair.candidate
  const horizon = trialHorizon(evidence, trial)
  const source = referenceContext(report, evidence.reference_context)
  const target = report.tracking_quality_target
  const known = [source?.training_ids, report.training?.reference_ids, target?.reference_ids]
  const trainingIds = [...new Set(known.filter(Array.isArray).flat().filter(filled))]
  const seen = new Set([...report.candidate.trials, ...report.baseline.trials].map(t => t.case_id))
  return {
    format: 'moonrobo.trial-review.v1', source: 'recorded-simulation',
    experiment_id: evidence.experiment_id, training_seed: evidence.seed,
    physics: evidence.data_ref, checkpoint, ...pair, horizon,
    reference_context: source, training_ids: trainingIds, evaluated_ids: [...seen],
    quality, difference: firstDifference(pair), window: failureWindow(trial, horizon, pair.recorded.candidate.clock_hz),
    expected: { completed: true, requested_seconds: horizon, limits: evidence.report.tracking_quality_target?.maximum_per_trial || null },
    result: { completed: !incomplete(trial, horizon) && Number.isFinite(horizon), end_reason: trial.end_reason, last: trial.replay.at(-1) },
    plan: { ...pair.recorded.candidate, baseline: pair.baseline?.episode_id || '',
      reference_samples: uniqueList(target?.reference_ids) ? [...target.reference_ids] : [],
      held_out: [], stopping_rule: '', frozen_actor_sha256: checkpoint?.checksum || '',
      baseline_context: { ...pair.recorded.baseline } },
  }
}

export function trainingReview(draft, plan) {
  const { candidate, baseline, horizon, checkpoint } = draft
  const missing = [], changed = []
  for (const key of basis) {
    const current = plan[key], prior = plan.baseline_context?.[key]
    if (!valid(key, current)) missing.push(key)
    if (!valid(key, prior)) missing.push('baseline_context.' + key)
    const fixed = draft.recorded
    if ((valid(key, current) && valid(key, prior) && bare(current) !== bare(prior)) ||
        (fixed.candidate[key] && bare(fixed.candidate[key]) !== bare(current)) ||
        (fixed.baseline[key] && bare(fixed.baseline[key]) !== bare(prior))) changed.push(key)
  }
  for (const key of ['baseline', 'stopping_rule']) if (!filled(plan[key])) missing.push(key)
  if (baseline?.episode_id && plan.baseline !== baseline.episode_id) changed.push('baseline')
  if (!uniqueList(plan.reference_samples)) missing.push('reference_samples')
  const seen = new Set([...draft.training_ids, ...draft.evaluated_ids,
    ...(Array.isArray(plan.reference_samples) ? plan.reference_samples : [])])
  if (!uniqueList(plan.held_out) || plan.held_out.some(id => seen.has(id))) missing.push('held_out')
  if (draft.unknown.includes('reference_context')) missing.push('reference_context')
  if (!digest(plan.frozen_actor_sha256) || plan.frozen_actor_sha256 !== checkpoint?.checksum) missing.push('frozen_actor_sha256')
  if (!filled(candidate.case_id) || !Number.isSafeInteger(candidate.seed) ||
      !Number.isSafeInteger(candidate.reference_start_step) || candidate.reference_start_step < 0) missing.push('clip_seed_origin')
  if (!Number.isFinite(horizon) || horizon <= 0) missing.push('requested_seconds')
  if (!baseline) missing.push('matching_baseline')
  if (!draft.expected.limits || !draft.quality) missing.push('tracking_limits')
  const failed = Boolean(incomplete(candidate, horizon) || draft.quality?.passed === false)
  return { missing, changed, failed, reviewable: !missing.length && !changed.length && !failed }
}
