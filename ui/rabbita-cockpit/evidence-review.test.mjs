import { installTestDialogs } from './test-dom-harness.mjs'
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
  installTestDialogs(window)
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
  const field = key => form.elements.namedItem(key)
  function select(value) {
    field('entry').value = value
    field('entry').dispatchEvent(new window.Event('change'))
  }
  return { el, submit, showRows, field, select, form }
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
  assert.equal(el('simulation').open, false)
  assert.equal(el('objects').rows.length, 0)
  const simulation = el('simulation')
  simulation.open = true
  simulation.dispatchEvent(new simulation.ownerDocument.defaultView.Event('toggle'))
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

const plan = {
  name: 'Cup <run>', object: 'Cup', route: 'A → B', finish: 'Upright',
  attempts: ['m1', 'm2', 'm3', 't1', 't2', 't3'].map(reference => ({
    reference, source: reference.startsWith('m') ? 'Manual' : 'Physical T1',
  })),
}

function stagePlan(ui, refs = 'm1, m2, m3') {
  ui.select('plan')
  ui.field('plan').value = plan.name
  for (const field of ['object', 'route', 'finish']) ui.field(field).value = plan[field]
  ui.field('manualRefs').value = refs
  ui.field('t1Refs').value = 't1，t2，t3'
  ui.form.requestSubmit()
}

test('six scheduled jobs keep missing reports distinct from non-starts after reload and retry', async t => {
  const saved = { plans: [], observations: [manual] }, posts = []
  let drop = false
  const fetchImpl = async (_url, { method, body }) => {
    if (method === 'POST') {
      const batch = JSON.parse(body)
      posts.push(batch)
      if (batch.plans) saved.plans.push(...batch.plans)
      for (const row of batch.observations) {
        if (!saved.observations.some(old => old.reference === row.reference)) saved.observations.push(row)
      }
      if (drop) { drop = false; throw new Error('Lost reply') }
    }
    return Response.json(saved)
  }
  const author = await open(t, fetchImpl)
  stagePlan(author)
  assert.equal(posts.length, 0)
  assert.equal(author.el('save-attempts').textContent, 'Save plan to RoboBook')
  assert.equal(author.form.querySelector('fieldset').disabled, true)
  await author.el('save-attempts').onclick()
  assert.deepEqual(posts, [{ observations: [], plans: [plan] }])
  assert.equal(author.field('entry').value, '')
  const ui = await open(t, fetchImpl)
  assert.equal(ui.el('planned').hidden, false)
  assert.equal(ui.el('plan-results').querySelector('run'), null)
  assert.ok(ui.el('plan-results').querySelector('caption[translate=no]').textContent.includes(plan.name))
  const cells = (view, i) => Array.from(view.el('plans').rows[i].cells, cell => cell.textContent)
  assert.deepEqual(cells(ui, 2), ['Missing reports', '3 (m1, m2, m3)', '3 (t1, t2, t3)'])
  function record(id, stage, minutes, interventions) {
    ui.select('ref:' + id)
    for (const key of ['source', 'reference', 'object', 'route', 'finish']) assert.equal(ui.field(key).disabled, true)
    assert.equal(ui.field('reference').value, id)
    assert.equal(ui.field('source').value, id.startsWith('m') ? 'Manual' : 'Physical T1')
    assert.equal(ui.field('route').value, 'A → B')
    ui.field('stage').value = stage
    ui.field('minutes').value = minutes
    ui.field('interventions').value = interventions
    ui.form.requestSubmit()
  }
  for (const ref of ['m1', 'm2', 'm3']) record(ref, '', 2, 0)
  record('t1', '', 1, 0)
  await ui.el('save-attempts').onclick()
  assert.deepEqual(cells(ui, 0), ['Source', 'Manual', 'Physical T1'])
  assert.deepEqual(cells(ui, 1), ['Completed / scheduled', '3 / 3', '1 / 3'])
  assert.deepEqual(cells(ui, 2), ['Missing reports', '0', '2 (t2, t3)'])
  assert.deepEqual(cells(ui, 3), ['Active minutes', '6', '1'])
  assert.deepEqual(cells(ui, 4), ['Interventions', '0', '0'])
  assert.deepEqual(cells(ui, 5), ['Minutes per completion', '—', '—'])
  assert.deepEqual(cells(ui, 6), ['Failures by stage', '—', '—'])
  record('t2', 'carry', 2, 1)
  record('t3', 'unstarted', 2, 1)
  drop = true
  await ui.el('save-attempts').onclick()
  assert.match(ui.el('book').textContent, /Save failed/)
  await ui.el('save-attempts').onclick()
  assert.deepEqual(posts.at(-2), posts.at(-1))
  const restored = await open(t, fetchImpl)
  assert.deepEqual(cells(restored, 1), ['Completed / scheduled', '3 / 3', '1 / 3'])
  assert.deepEqual(cells(restored, 2), ['Missing reports', '0', '0'])
  assert.deepEqual(cells(restored, 3), ['Active minutes', '6', '5'])
  assert.deepEqual(cells(restored, 4), ['Interventions', '0', '2'])
  assert.deepEqual(cells(restored, 5), ['Minutes per completion', '2', '5'])
  assert.match(cells(restored, 6)[2], /Carry × 1.*Did not start × 1/)
  assert.equal(restored.field('entry').querySelectorAll('optgroup').length, 0)
  restored.showRows()
  assert.equal(restored.el('rows').rows[0].cells[4].textContent, '—')
  assert.equal(restored.el('rows').rows[1].cells[4].textContent, plan.name)
  const review = jobReview(jobs, saved.observations, saved.plans)
  assert.deepEqual(review.comparisons[0].references, [manual.reference])
  assert.equal(review.plans[0].summary['Physical T1'].minutes_per_completion, 5)
})

test('zero deliveries cannot yield a cost per completion and changed conditions cannot join a plan', () => {
  const failed = { ...manual, reference: 'm1', failure_stage: 'pick', completed: false }
  const single = { ...plan, attempts: [plan.attempts[0]] }
  const result = jobReview(jobs, [failed], [single]).plans[0].summary.Manual
  assert.equal(result.minutes_per_completion, null)
  assert.equal(result.missing, 0)
  assert.throws(() => jobReview(jobs, [{ ...failed, finish: 'On side' }], [single]), /conflicts/)
  assert.throws(() => jobReview(jobs, [failed, failed], [single]), /conflicts/)
})

test('plan errors preserve editable inputs and a lost acknowledgement recovers on a matching refresh', async t => {
  let saved = { observations: [manual] }
  const ui = await open(t, async () => Response.json(saved))
  for (const refs of ['ref-1', 'r1,r1', 'r1,,r2']) {
    stagePlan(ui, refs)
    assert.match(ui.el('book').textContent, /unique plan/)
    assert.equal(ui.el('save-attempts').disabled, true)
  }
  stagePlan(ui)
  await ui.el('save-attempts').onclick()
  assert.match(ui.el('book').textContent, /Save failed/)
  saved = { ...saved, plans: [{ ...plan, route: 'A → C' }] }
  await ui.el('load-attempts').onclick()
  assert.match(ui.el('book').textContent, /already in use/)
  assert.equal(ui.field('route').value, 'A → B')
  saved.plans = [plan]
  await ui.el('load-attempts').onclick()
  assert.equal(ui.el('undo').disabled, true)
  assert.equal(ui.el('save-attempts').disabled, true)
  stagePlan(ui)
  assert.equal(ui.field('plan').value, plan.name)
  assert.match(ui.el('book').textContent, /unique plan/)
})

function returnToPlan(t, fetchImpl) {
  const { window } = new JSDOM('<main id="app"></main>')
  installTestDialogs(window)
  t.after(() => window.close())
  const app = window.document.querySelector('main')
  const remembered = [], changes = []
  app.simulateJobs = () => assert.fail('No offline simulation during inspection')
  const panels = reviewPanels(app, 'http://127.0.0.1:5290', fetchImpl, {
    remember: name => remembered.push(name),
    changed: summary => changes.push(summary),
  })
  function mount() {
    app.innerHTML = '<div id="review"></div>'
    panels.attach('#review', panels.mount)
  }
  return { window, app, panels, remembered, changes, mount, el: name => app.querySelector('[data-' + name + ']') }
}

test('Operate restores only confirmed counts, opens the exact plan, and never submits a draft', async t => {
  const saved = {
    plans: [plan, { ...plan, name: 'Other', attempts: [{ source: 'Manual', reference: 'another' }] }],
    observations: plan.attempts.slice(0, 4).map(a => ({ ...manual, ...a })),
  }
  const calls = []
  const { window, app, panels, remembered, changes, mount, el } = returnToPlan(t, async (_url, { method, body }) => {
    calls.push(method)
    if (method === 'POST') saved.observations.push(...JSON.parse(body).observations)
    return Response.json(saved)
  })
  assert.equal(await panels.restore(''), null)
  assert.deepEqual(calls, [])
  const summary = await panels.restore(plan.name)
  assert.deepEqual(summary, { name: plan.name, status: 'ready', scheduled: 6, recorded: 4, missing: 2, complete: false })
  assert.deepEqual(remembered, [])
  panels.openPlan(plan.name)
  mount()
  assert.equal(el('job').open, true)
  assert.equal(el('job').querySelector('summary'), window.document.activeElement)
  assert.equal(el('active-plan').value, plan.name)
  assert.equal(el('missing-count').textContent, '2')
  assert.deepEqual([...el('missing-refs').querySelectorAll('button')].map(b => b.dataset.chooseRef), ['t2', 't3'])
  el('choose-ref').click()
  const field = name => app.querySelector('[name=' + name + ']')
  assert.equal(field('entry').value, 'ref:t2')
  assert.equal(field('stage'), window.document.activeElement)
  assert.equal(remembered.at(-1), plan.name)
  assert.equal(panels.hasDraft(), false)
  field('minutes').value = '1.5'
  field('minutes').dispatchEvent(new window.Event('input', { bubbles: true }))
  assert.equal(panels.hasDraft(), true)
  mount()
  panels.openPlan(plan.name)
  assert.equal(field('entry').value, 'ref:t2')
  assert.equal(field('minutes').value, '1.5')
  app.querySelector('[data-choose-ref="t3"]').click()
  window.document.querySelector('[data-keep]').click()
  await Promise.resolve()
  assert.equal(field('entry').value, 'ref:t2')
  assert.equal(field('minutes').value, '1.5')
  field('interventions').value = '0'
  app.querySelector('form').requestSubmit()
  assert.equal(panels.hasDraft(), true)
  assert.equal(changes.at(-1).missing, 2)
  assert.equal(el('missing-count').textContent, '2')
  assert.deepEqual(calls, ['GET'])
  await el('save-attempts').onclick()
  assert.equal(changes.at(-1).missing, 1)
  assert.equal(panels.hasDraft(), false)
  saved.observations.push({ ...manual, ...plan.attempts.at(-1) })
  await el('load-attempts').onclick()
  assert.equal(changes.at(-1).complete, true)
  assert.equal(el('plan-results').open, true)
  assert.equal(el('complete').hidden, false)
  assert.deepEqual(calls, ['GET', 'POST', 'GET'])
})

test('a missing plan cannot open another plan and old responses cannot repopulate a switched book', async t => {
  let respond
  const delayed = new Promise(resolve => { respond = resolve })
  const replies = [delayed, Response.json({ plans: [plan], observations: [] }), new Response('', { status: 503 })]
  const { panels, remembered, changes, mount, el } = returnToPlan(t, (_url, { method }) => {
    assert.equal(method, 'GET')
    return replies.shift()
  })
  const old = panels.restore(plan.name)
  panels.reset()
  assert.deepEqual(await panels.restore('missing'), { name: 'missing', status: 'missing' })
  panels.openPlan('missing')
  mount()
  assert.equal(el('coverage').hidden, true)
  assert.equal(el('active-plan').value, '')
  assert.equal(el('unavailable').hidden, false)
  respond(Response.json({ plans: [plan], observations: [] }))
  assert.equal(await old, null)
  assert.equal(changes.length, 1)
  assert.deepEqual(remembered, [])
  assert.deepEqual(await panels.restore('missing'), { name: 'missing', status: 'error' })
  assert.match(el('book').textContent, /Unable to load/)
  assert.equal(el('unavailable').hidden, true)
  assert.deepEqual(replies, [])
})

test('the plan picker keeps an unfinished report on cancel and opens the chosen results on confirmation', async t => {
  const previous = { ...plan, name: 'Prior shift', attempts: [{ source: 'Manual', reference: 'prior-1' }] }
  const calls = []
  const { window, app, panels, remembered, changes, mount, el } = returnToPlan(t, (_url, { method }) => {
    calls.push(method)
    return Response.json({ plans: [previous, plan], observations: [{ ...manual, reference: 'prior-1' }] })
  })
  await panels.restore(plan.name)
  mount()
  panels.openPlan(plan.name)
  const picker = el('active-plan')
  const choose = name => {
    picker.value = name
    picker.dispatchEvent(new window.Event('change', { bubbles: true }))
  }
  const more = el('missing-refs').querySelector('details')
  more.querySelector('summary').click()
  more.querySelector('[data-choose-ref="t3"]').click()
  const form = app.querySelector('form')
  const minutes = form.elements.namedItem('minutes')
  minutes.value = '1.75'
  minutes.dispatchEvent(new window.Event('input', { bubbles: true }))

  choose(previous.name)
  window.document.querySelector('[data-keep]').click()
  await Promise.resolve()
  assert.equal(picker.value, plan.name)
  assert.equal(form.elements.namedItem('reference').value, 't3')
  assert.equal(minutes.value, '1.75')
  assert.equal(remembered.at(-1), plan.name)
  assert.equal(changes.at(-1).missing, 6)

  choose(previous.name)
  window.document.querySelector('[data-discard]').click()
  await Promise.resolve()
  assert.equal(remembered.at(-1), previous.name)
  assert.equal(changes.at(-1).complete, true)
  assert.equal(el('saved-count').textContent, '1 / 1')
  assert.equal(el('plan-results').open, true)
  assert.equal(panels.hasDraft(), false)
  assert.equal(minutes.value, '')
  choose(plan.name)
  assert.equal(el('plan-results').open, false)
  assert.equal(el('missing-count').textContent, '6')

  // A completed plan also displays the unplanned entry form. Just browsing
  // its results must preserve a reference already typed into that form.
  const entry = form.elements.namedItem('entry')
  entry.value = ''
  entry.dispatchEvent(new window.Event('change', { bubbles: true }))
  const reference = form.elements.namedItem('reference')
  reference.value = 'manual-next'
  reference.dispatchEvent(new window.Event('input', { bubbles: true }))
  choose(previous.name)
  assert.equal(window.document.querySelector('[data-discard-dialog]'), null)
  assert.equal(el('plan-results').open, true)
  assert.equal(reference.value, 'manual-next')
  assert.equal(panels.hasDraft(), true)
  assert.deepEqual(calls, ['GET'])
})

test('a staged non-start survives remount, can be undone, and closes reporting only after explicit save', async t => {
  const solo = { ...plan, attempts: [{ source: 'Simpler platform', reference: 'cart-1' }] }
  const saved = { plans: [solo], observations: [] }
  const calls = []
  const { app, panels, changes, mount, el } = returnToPlan(t, (_url, { method, body }) => {
    calls.push(method)
    if (method === 'POST') saved.observations.push(...JSON.parse(body).observations)
    return Response.json(saved)
  })
  await panels.restore(solo.name)
  mount()
  panels.openPlan(solo.name)
  function stage() {
    el('choose-ref').click()
    const form = app.querySelector('form')
    form.elements.namedItem('stage').value = 'unstarted'
    form.elements.namedItem('minutes').value = '0'
    form.elements.namedItem('interventions').value = '0'
    form.requestSubmit()
  }
  stage()
  mount()
  panels.openPlan(solo.name)
  assert.match(el('missing-refs').textContent, /Unsaved/)
  assert.equal(el('saved-count').textContent, '0 / 1')
  el('undo').click()
  assert.equal(el('choose-ref').dataset.chooseRef, 'cart-1')
  assert.equal(el('save-attempts').disabled, true)
  stage()
  assert.equal(changes.at(-1).complete, false)
  assert.deepEqual(calls, ['GET'])
  await el('save-attempts').onclick()
  assert.deepEqual(calls, ['GET', 'POST'])
  assert.equal(changes.at(-1).complete, true)
  assert.equal(el('saved-count').textContent, '1 / 1')
  const cells = Array.from(el('plans').rows, row => row.cells[1].textContent.trim())
  assert.deepEqual(cells, ['Simpler platform', '0 / 1', '0', '0', '0', '—', 'Did not start × 1'])
})
