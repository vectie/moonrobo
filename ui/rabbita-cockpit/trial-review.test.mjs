import test from 'node:test'
import assert from 'node:assert/strict'
import { firstDifference, pairLearningTrial, reviewDraft, trainingReview, trialHorizon } from './trial-review.js'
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
