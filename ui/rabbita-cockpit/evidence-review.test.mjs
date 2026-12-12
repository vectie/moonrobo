import test from 'node:test'
import assert from 'node:assert/strict'
import { JSDOM } from 'jsdom'
import { jobSummary, jobReview, reviewPanels } from './evidence-review.js'

const onTable = x_um => ({ x_um, y_um: 0, z_um: 0, contact: false, supported: true })
const held = x_um => ({ x_um, y_um: 0, z_um: 200, contact: true, supported: false })
const jobs = [
  { scenario: 'complete', completed: true, failure_stage: '', stopped: true, recovery_required: false,
    object_trace: [onTable(0), onTable(0), held(0), held(500), held(1000), onTable(1000), onTable(1000)] },
  { scenario: 'missed-grasp', completed: false, failure_stage: 'pick', stopped: true, recovery_required: false,
    object_trace: Array(4).fill(onTable(250)) },
  { scenario: 'interrupted', completed: false, failure_stage: 'carry', stopped: true, recovery_required: true,
    object_trace: [onTable(0), onTable(0), held(0), held(500), held(500), held(500)] },
].map(job => ({ ...job, observations: job.object_trace.map(() => ({})) }))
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

const manual = {
  source: 'Manual', object: 'Cup', route: 'A → B', finish: 'Upright', reference: 'ref-1',
  failure_stage: '', completed: true, minutes: 2.5, interventions: 2,
}
test('missing object evidence is unknown and comparisons require identical conditions', () => {
  const broken = { ...jobs[0], object_trace: jobs[0].object_trace.slice(0, -1) }
  const report = jobReview([broken, ...jobs.slice(1)], [
    manual,
    { ...manual, reference: 'ref-2', source: 'Physical T1', completed: false, failure_stage: 'pick' },
    { ...manual, reference: 'ref-3', object: 'Plate' },
    { ...manual, reference: 'ref-4', route: 'A → C' },
    { ...manual, reference: 'ref-5', finish: 'On side' },
  ])
  assert.equal(report.passed, false)
  assert.equal(report.summary['T1 simulation'].failures.unknown, 1)
  assert.equal(report.summary['T1 simulation'].completed, 0)
  assert.equal(report.comparisons.length, 4)
  assert.deepEqual(report.comparisons[0].references, ['ref-1', 'ref-2'])
  assert.equal(report.comparisons[0].summary.Manual.scheduled, 1)
  assert.equal(report.comparisons[0].summary['Physical T1'].failures.pick, 1)
})

async function open(t, fetchImpl) {
  const { window } = new JSDOM('<div id="app"><div id="panel"></div></div>')
  t.after(() => window.close())
  const app = window.document.getElementById('app')
  app.simulateJobs = () => JSON.stringify(jobs)
  const el = name => app.querySelector('[data-' + name + ']')
  const panels = reviewPanels(app, 'http://127.0.0.1:5290', fetchImpl)
  panels.attach('#panel', panels.mount)
  el('job').open = true
  el('job').dispatchEvent(new window.Event('toggle'))
  await new Promise(resolve => setImmediate(resolve))
  const form = app.querySelector('form')
  function submit(row) {
    for (const key of ['object', 'route', 'finish', 'reference', 'source', 'minutes', 'interventions']) {
      form.elements.namedItem(key).value = row[key]
    }
    form.elements.namedItem('stage').value = row.failure_stage
    form.requestSubmit()
  }
  function showRows() {
    el('attempts').open = true
    el('attempts').dispatchEvent(new window.Event('toggle'))
  }
  return { el, submit, showRows }
}

test('only explicit save posts new observations, then a fresh cockpit can reopen them', async t => {
  const calls = []
  let saved = []
  const fetchImpl = async (url, { method, body }) => {
    assert.equal(url, 'http://127.0.0.1:5290/api/moonrobo/job-observations')
    calls.push(method)
    if (method === 'POST') saved.push(...JSON.parse(body).observations)
    return Response.json({ observations: saved })
  }
  const { el, submit } = await open(t, fetchImpl)
  assert.match(el('book').textContent, /No saved attempts/)
  assert.match(el('objects').textContent, /0 → 1000/)
  assert.match(el('objects').textContent, /Pick failed/)
  assert.match(el('objects').textContent, /Recovery required/)
  submit(manual)
  submit(manual)
  assert.match(el('book').textContent, /unique/)
  el('replay').click()
  assert.deepEqual(calls, ['GET'])
  await el('save-attempts').onclick()
  assert.deepEqual(saved, [manual])
  assert.equal(el('undo').disabled, true)
  assert.equal(el('save-attempts').disabled, true)
  const newRow = { ...manual, reference: '<b>pick</b>', completed: false, failure_stage: 'unstarted', minutes: 0 }
  submit(newRow)
  await el('save-attempts').onclick()
  assert.deepEqual(saved, [manual, newRow])
  const restored = await open(t, fetchImpl)
  assert.deepEqual(calls, ['GET', 'POST', 'POST', 'GET'])
  assert.match(restored.el('workload').textContent, /1 \/ 2/)
  assert.equal(restored.el('rows').rows.length, 0)
  restored.showRows()
  assert.match(restored.el('rows').textContent, /<b>pick<\/b>/)
  assert.equal(restored.el('rows').querySelector('b'), null)
  assert.equal(restored.el('rows').rows[0].cells[0].firstChild.getAttribute('translate'), 'no')
})

test('save conflict and a lost acknowledgement retain drafts until a matching read', async t => {
  let response = Response.json({ observations: [] })
  const { el, submit, showRows } = await open(t, async () => response)
  submit(manual)
  showRows()
  response = Response.json({ code: 'observation-conflict' }, { status: 409 })
  await el('save-attempts').onclick()
  assert.match(el('book').textContent, /different details/)
  assert.equal(el('save-attempts').disabled, false)
  response = Response.json({ observations: [] })
  await el('save-attempts').onclick()
  assert.match(el('book').textContent, /Save failed/)
  assert.equal(el('rows').rows.length, 1)
  response = Response.json({ observations: [manual] })
  await el('load-attempts').onclick()
  assert.equal(el('rows').rows.length, 1)
  assert.equal(el('undo').disabled, true)
  response = Response.json({ observations: [{ ...manual, source: 'T1 simulation' }] })
  await el('load-attempts').onclick()
  assert.match(el('book').textContent, /Unable to load/)
  assert.match(el('rows').textContent, /ref-1/)
})

test('refresh failure remains distinct from an empty book after undo', async t => {
  const { el, submit } = await open(t, async () => new Response(null, { status: 503 }))
  assert.match(el('book').textContent, /Unable to load/)
  submit(manual)
  assert.match(el('book').textContent, /Unsaved/)
  el('undo').click()
  assert.match(el('book').textContent, /Unable to load/)
})
