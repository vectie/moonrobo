import test from 'node:test'
import assert from 'node:assert/strict'
import { consoleEvidence, replayCheck } from './console-checks.js'

const check = (id, revision, terminal = 'closed') => ({
  id, receipt: { inventory: { revision, enumeration: 'present', board_id: id }, samples: 1, terminal, last_sample: { event: 'sample' } }
})

test('T1B2 never implies a panel and a previous observation cannot clear a new build', () => {
  const records = [check('new', 'R01'), check('old', 'R2'), check('first', 'R1')]
  const observations = [{ check_id: 'old', sent: 'Ready', observed: 'Blank' }]
  assert.equal(consoleEvidence(records, observations, 0).panel, 'Input only')
  const prior = consoleEvidence(records, observations, 1)
  assert.equal(prior.panel, 'TFT')
  assert.match(prior.display, /differs/)
  assert.deepEqual(prior.changed, ['board_id', 'revision'])
  assert.equal(consoleEvidence(records, observations, 2).panel, 'OLED')
  assert.match(consoleEvidence(records, observations, 2).display, /unverified/)
})

test('terminal faults, unknown assemblies and zero samples cannot pass input', () => {
  for (const reason of ['DeviceMismatch','absent','bootloader','wrong-device','ResponseTimeout','LinkLost']) {
    assert.equal(consoleEvidence([check('id', 'R2', reason)], [], 0).matched, false)
  }
  const empty = check('id', 'R2')
  empty.receipt.samples = 0
  assert.equal(consoleEvidence([empty], [], 0).matched, false)
  assert.equal(consoleEvidence([check('id', 'unknown')], [], 0).matched, false)
})

test('expected timeout cannot hide a changed endpoint or repeated nonce accepted after timeout', () => {
  const frames = [{ nonce: '0123456789abcde0' }]
  const run = (x_um, repeated) => replayCheck(value => JSON.parse(value).length === 1
    ? JSON.stringify([{ planar: { dx_um: 600 } }, { planar: { dx_um: 320, y_um: 0, x_um, status: 'TimedOut' } }])
    : repeated, frames)
  assert.equal(run(920, 'RejectedSequence').passed, true)
  assert.equal(run(919, 'RejectedSequence').passed, false)
  assert.equal(run(920, '[]').passed, false)
  assert.equal(frames.length, 1)
})
