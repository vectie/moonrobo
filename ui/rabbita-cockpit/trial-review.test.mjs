import test from 'node:test'
import assert from 'node:assert/strict'
import { failureWindow, firstDifference, pairLearningTrial, reviewDraft, trainingReview, trialHorizon } from './trial-review.js'
import { filterExperiments } from './results-data.js'
const digest = 'a'.repeat(64)
const trial = {
  case_id: 'stoop', seed: 21, reference_start_step: 0, requested_seconds: 2, simulated_seconds: 2,
  scoring: 'fixed-v1', clock_hz: 50, end_reason: 'time_limit', failed: false,
  replay: [{ time_s: 1, contacts: 1 }, { time_s: 2, contacts: 0 }],
}
function evidence(other = trial, candidate = trial) {
  return { report: { candidate: { trials: [candidate] }, baseline: { trials: [other] },
    tracking_quality_target: { maximum_per_trial: { joint_rmse_rad: .1 } } } }
}

test('only compares shared samples under matching clip, seed, clock, score, origin and planned horizon', () => {
  for (const key of ['case_id', 'seed', 'reference_start_step', 'requested_seconds', 'clock_hz', 'scoring', 'body_sha256', 'reference_sha256']) {
    const pair = pairLearningTrial(evidence({ ...trial, [key]: 'different' }).report, 0)
    assert.equal(pair.baseline, null)
    assert.ok(pair.mismatch.includes(key))
  }
  const prior = { ...trial, replay: [{ time_s: .5, contacts: 0 }, { time_s: 2, contacts: 1 }] }
  const diff = firstDifference(pairLearningTrial(evidence(prior).report, 0))
  assert.equal(diff.index, 1)
  assert.equal(diff.channel, 'contacts')
  assert.equal(firstDifference({ candidate: trial, baseline: { replay: [{ time_s: .5 }] } }), null)
  assert.equal(trialHorizon({ evaluation_mode: 'fresh-ten-second', original_duration_s: 2 }, {}), 10)
})

test('a shorter run, unbound actor, changed body or leaked case keeps training on hold', () => {
  const draft = reviewDraft(evidence(), { checksum: digest }, 0, { passed: true })
  assert.equal(trainingReview(draft, draft.plan).reviewable, false)
  const context = { ...draft.plan.baseline_context, task: 'stoop', body_sha256: digest, scene_sha256: digest, joints_sha256: digest,
    reference_sha256: digest, simulator_version: 'fixture' }
  const plan = { ...draft.plan, ...context, baseline_context: context, reference_samples: ['stoop'],
    held_out: ['reach'], stopping_rule: 'first fall', baseline: 'v1' }
  assert.equal(trainingReview(draft, plan).reviewable, true)
  assert.deepEqual(trainingReview(draft, { ...plan, body_sha256: 'b'.repeat(64) }).changed, ['body_sha256'])
  for (const change of [{ held_out: ['stoop'] }, { frozen_actor_sha256: 'b'.repeat(64) }, { stopping_rule: '' }]) {
    assert.equal(trainingReview(draft, { ...plan, ...change }).reviewable, false)
  }
  for (const change of [{ simulated_seconds: .5 }, { end_reason: 'fall' }]) {
    const stopped = reviewDraft(evidence(trial, { ...trial, ...change }), { checksum: digest }, 0, { passed: true })
    assert.equal(trainingReview(stopped, plan).reviewable, false)
    assert.equal(stopped.result.completed, false)
  }
})

test('a failed candidate remains searchable inside an otherwise passing experiment', () => {
  const list = [{ experiment_id: 'stoop', candidates: [{ producer_qualified: true }, { producer_qualified: false }] }]
  assert.equal(filterExperiments(list, 'sto', 'failed', []).length, 1)
})

test('empty metadata cannot prove a pair, and changes on either side are preserved', () => {
  const data = evidence()
  const unknown = pairLearningTrial(data.report, 0)
  assert.equal(unknown.comparison, 'provisional')
  assert.ok(unknown.unknown.includes('scene_sha256'))
  assert.ok(unknown.baseline)
  data.report.candidate.scene_sha256 = 'b'.repeat(64)
  const partial = reviewDraft(data, { checksum: digest }, 0, { passed: true })
  assert.equal(partial.comparison, 'provisional')
  assert.equal(partial.plan.scene_sha256, 'b'.repeat(64))
  assert.equal(partial.plan.baseline_context.scene_sha256, '')
  data.report.baseline.scene_sha256 = digest
  const draft = reviewDraft(data, { checksum: digest }, 0, { passed: true })
  assert.equal(draft.plan.scene_sha256, 'b'.repeat(64))
  assert.equal(draft.plan.baseline_context.scene_sha256, digest)
  assert.equal(draft.comparison, 'unmatched')
  assert.equal(draft.baseline, null)
  assert.ok(draft.mismatch.includes('scene_sha256'))
  const changed = { ...draft.plan, baseline_context: { ...draft.plan.baseline_context, scene_sha256: 'b'.repeat(64) } }
  assert.ok(trainingReview(draft, changed).changed.includes('scene_sha256'))
})

test('bound parents supply recorded conditions and protect the full training set against leakage', () => {
  const candidate = { ...trial, episode_id: 'candidate', body_sha256: digest }
  const baseline = { ...candidate, episode_id: 'baseline' }
  const data = evidence(baseline, candidate)
  data.report.evaluation_protocol = { kind: 'reference-remainder' }
  Object.assign(data.report.tracking_quality_target, {
    format: trial.scoring, dt_s: .02, reference_ids: ['stoop', 'crawl'], reference_manifest_sha256: digest,
  })
  data.report.training = { source_study_sha256: 'b'.repeat(64) }
  data.reference_context = { status: 'bound', study_sha256: 'sha256:' + 'b'.repeat(64),
    reference_manifest_sha256: 'sha256:' + digest, simulator_version: 'MuJoCo 3.3.7', scene_sha256: digest,
    clip_hashes: { stoop: digest }, dt_s: .02, joints_sha256: digest, training_ids: ['stoop', 'other'] }
  const draft = reviewDraft(data, { checksum: digest }, 0, { passed: true })
  assert.equal(draft.comparison, 'matched')
  assert.equal(draft.plan.baseline, 'baseline')
  assert.deepEqual(draft.plan.reference_samples, ['stoop', 'crawl'])
  const plan = { ...draft.plan, stopping_rule: 'First fall', held_out: ['walk'] }
  assert.equal(trainingReview(draft, plan).reviewable, true)
  for (const id of ['stoop', 'crawl', 'other', ' other ']) {
    const altered = { ...plan, reference_samples: ['stoop'], held_out: [id] }
    assert.ok(trainingReview(draft, altered).missing.includes('held_out'))
  }
  for (const wrong of [{ study_sha256: digest }, { reference_manifest_sha256: 'b'.repeat(64) }, { dt_s: .01 }]) {
    const changed = { ...data, reference_context: { ...data.reference_context, ...wrong } }
    const conflict = reviewDraft(changed, { checksum: digest }, 0, { passed: true })
    assert.equal(conflict.comparison, 'provisional')
    assert.equal(conflict.plan.scene_sha256, '')
    assert.ok(trainingReview(conflict, plan).missing.includes('reference_context'))
  }
})

test('an earlier error requires five consecutive samples, a known clock and a failed run', () => {
  const replay = Array.from({length: 201}, (_, i) => ({ time_s: i / 50, body_position_error_m: i < 5 ? .06 : .05 }))
  const failed = { ...trial, failed: true, replay }
  assert.deepEqual(failureWindow(failed, 5, 50), { start: 100, earlier: 4 })
  assert.equal(failureWindow(failed, 5, undefined).earlier, null)
  assert.equal(failureWindow({ ...trial, replay, simulated_seconds: 4 }, 4, 50), null)
  replay.splice(2, 1)
  assert.equal(failureWindow(failed, 5, 50).earlier, null)
})

test('only the bound per-side model can supply missing body evidence', () => {
  const data = evidence()
  const model = { body_sha256: 'b'.repeat(64), scene_sha256: digest, simulator_version: 'MuJoCo 3.3.7' }
  data.report.evaluation_protocol = { kind: 'reference-remainder' }
  data.report.body_sha256 = model.body_sha256
  Object.assign(data.report.tracking_quality_target, {
    format: trial.scoring, reference_manifest_sha256: digest, dt_s: .02,
  })
  const source = data.reference_context = {
    status: 'bound', study_sha256: digest, reference_manifest_sha256: digest, training_ids: ['stoop'],
    clip_hashes: { stoop: digest }, dt_s: .02, joints_sha256: digest, scene_sha256: digest,
    simulator_version: model.simulator_version, models: { candidate: model },
  }
  const read = () => pairLearningTrial(data.report, 0, data)
  assert.equal(read().comparison, 'provisional')
  assert.equal(read().recorded.baseline.body_sha256, '')
  assert.equal(read().recorded.candidate.body_sha256, model.body_sha256)
  source.models.baseline = { ...model, body_sha256: 'sha256:' + model.body_sha256 }
  assert.equal(read().comparison, 'matched')
  data.report.source_study_sha256 = 'c'.repeat(64)
  assert.equal(read().comparison, 'provisional')
  assert.equal(read().recorded.baseline.body_sha256, '')
  data.report.source_study_sha256 = digest
  assert.equal(read().comparison, 'matched')
  for (const [key, value] of Object.entries({ body_sha256: digest, scene_sha256: 'c'.repeat(64), simulator_version: 'MuJoCo 4.0.1' })) {
    source.models.baseline = { ...model, [key]: value }
    assert.ok(read().mismatch.includes(key))
    assert.equal(read().baseline, null)
  }
  source.status = 'unbound'
  assert.equal(read().recorded.candidate.body_sha256, '')
  assert.equal(read().comparison, 'provisional')
})
