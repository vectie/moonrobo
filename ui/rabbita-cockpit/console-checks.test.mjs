import test from 'node:test'
import assert from 'node:assert/strict'
import { JSDOM } from 'jsdom'
import { consoleEvidence, mountConsoleChecks, replayCheck } from './console-checks.js'

const check = (id, revision, terminal = 'closed') => ({
  id, receipt: { inventory: { revision, enumeration: 'present', board_id: id },
    evidence: { handshake_verified: true }, samples: 1, terminal, last_sample: { event: 'sample' } }
})

test('T1B2 never implies a panel and a previous observation cannot clear a new build', () => {
  const records = [check('new', 'R01'), check('old', 'R2'), check('first', 'R1')]
  const observations = [{ check_id: 'old', sent: 'Ready', observed: 'Blank' }]
  assert.equal(consoleEvidence(records, observations, 0).panel, 'Input only')
  const prior = consoleEvidence(records, observations, 1)
  assert.equal(prior.panel, 'TFT')
  assert.match(prior.display, /differs/)
  assert.deepEqual(prior.changed, [])
  assert.equal(consoleEvidence(records, observations, 2).panel, 'OLED')
  assert.match(consoleEvidence(records, observations, 2).display, /unverified/)
})

function handset(id, board, firmware, time) {
  const row = check(id, 'R2')
  Object.assign(row.receipt.inventory, { board_id: board, firmware, host: 'bench' })
  row.receipt.started_ms = String(time)
  return row
}

test('compare only a named board against its own newest inventory', () => {
  const first = handset('a1', '000000000000000a', 'v1', 1000)
  const other = handset('b2', '000000000000000b', 'v2', 2000)
  const latest = handset('a2', '000000000000000a', 'v2', 3000)
  assert.deepEqual(consoleEvidence([other, first], [], 1).changed, [])
  assert.deepEqual(consoleEvidence([latest, other, first], [], 2).changed, ['firmware'])
  latest.receipt.terminal = 'wrong-device'
  assert.deepEqual(consoleEvidence([latest, other, first], [], 2).changed, [])
  latest.receipt.inventory.board_id = first.receipt.inventory.board_id = ''
  latest.receipt.terminal = 'closed'
  assert.deepEqual(consoleEvidence([latest, first], [], 1).changed, [])
})

test('a missing handshake, wrong USB identity or unverified panel cannot establish a match', () => {
  const row = handset('a1', '000000000000000a', 'v1', 1000)
  assert.equal(consoleEvidence([row], [], 0).matched, true)
  row.receipt.evidence.usb = { status: 'mismatch' }
  assert.equal(consoleEvidence([row], [], 0).matched, false)
  delete row.receipt.evidence
  const selected = consoleEvidence([row], [{ check_id: 'a1', sent: 'Unverified', observed: 'Unverified' }], 0)
  assert.equal(selected.matched, false)
  assert.match(selected.display, /unverified/)
})

test('saved checks reopen input coverage and the selected panel poll using only GET', async () => {
  const dom = new JSDOM('<div id="checks"></div>')
  try {
    const slot = dom.window.document.querySelector('#checks')
    const first = handset('a1', '000000000000000a', 'v1', 1000)
    const other = handset('b2', '000000000000000b', 'v2', 2000)
    Object.assign(first.receipt.evidence, {
      usb: { status: 'matched', identity: '2e8a:000a', product: 'T1 R2' },
      hello: 'T1B2 HELLO 000000000000000a',
      axes: [{ name: 'x', neutral: true }, { name: 'y', neutral: true, positive: true, negative: true, returned: true }],
      buttons: [{ name: 'L1', pressed: true, released: true }],
    })
    const calls = []
    const fetchImpl = async (url, options) => {
      calls.push([url, options.method])
      return { ok: true, json: async () => ({
        checks: [first, other],
        observations: [{ check_id: 'a1', sequence: 11, sent_at_ms: 82, at_ms: 90, sent: 'Ready', observed: 'Blank' }],
      }) }
    }
    mountConsoleChecks({ app: slot, slot, hostUrl: '', frames: [], fetchImpl })
    await slot.querySelector('[data-refresh]').onclick()
    const select = slot.querySelector('[data-record]')
    assert.match(select.options[0].textContent, /000000000000000b/)
    const area = slot.querySelector('[data-evidence]')
    assert.doesNotMatch(area.textContent, /Blank/)
    select.value = '1'
    select.onchange()
    assert.match(area.textContent, /T1B2 HELLO 000000000000000a/)
    assert.match(area.textContent, /2e8a:000a/)
    assert.match(area.textContent, /Control coverage 2 \/ 3/)
    assert.match(area.textContent, /Still to check x/)
    assert.match(area.textContent, /#11 · \+82 ms · Ready \/ Blank/)
    assert.doesNotMatch(area.textContent, /Configuration changed/)
    assert.deepEqual(calls, [['/api/moonrobo/console-checks', 'GET']])
  } finally {
    dom.window.close()
  }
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
