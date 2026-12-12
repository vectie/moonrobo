import test from 'node:test'
import assert from 'node:assert/strict'
import { jobSummary, jobReview } from './evidence-review.js'

const jobs = [
  { scenario: 'complete', completed: true, failure_stage: '', stopped: true },
  { scenario: 'missed-grasp', completed: false, failure_stage: 'pick', stopped: true },
  { scenario: 'interrupted', completed: false, failure_stage: 'carry', stopped: true },
]
test('unstarted attempts count and simulation is never credited as human effort or physical work', () => {
  const review = jobReview(jobs, [
    { source: 'Manual', completed: true, minutes: 2.5, interventions: 0 },
    { source: 'Manual', completed: false, failure_stage: 'unstarted', minutes: 0, interventions: 1 },
    { source: 'Simpler platform', completed: true, minutes: 1, interventions: 0 },
  ])
  assert.equal(review.passed, true)
  assert.deepEqual(review.summary['T1 simulation'], { completed: 1, scheduled: 3, failures: { pick: 1, carry: 1 }, minutes: null, interventions: null })
  assert.deepEqual(review.summary.Manual, { completed: 1, scheduled: 2, failures: { unstarted: 1 }, minutes: 2.5, interventions: 1 })
  assert.equal(review.summary['Physical T1'], undefined)
  assert.equal(review.summary['Simpler platform'].scheduled, 1)
})

test('incomplete schedules, missed stops and invalid workload cannot pass silently', () => {
  assert.equal(jobReview(jobs.slice(1), []).passed, false)
  assert.equal(jobReview(jobs.map(row => ({ ...row, stopped: false })), []).passed, false)
  assert.throws(() => jobSummary([{ source: 'Manual', minutes: -1 }]))
  assert.throws(() => jobSummary([{ source: 'Manual', interventions: .5 }]))
})
