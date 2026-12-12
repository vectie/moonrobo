import test from 'node:test'
import assert from 'node:assert/strict'
import { JSDOM } from 'jsdom'
import { viewReference, workMemory } from './work-memory.js'

const plan = { kind: 'plan', name: 'Cup <run>' }
const ready = { name: plan.name, status: 'ready', missing: 2, recorded: 4 }
const recorded = { kind: 'g1', experimentId: 'winter', section: 'replay',
  seed: 0, trialKey: 'left', checkpointChecksum: 'checkpoint', physicsChecksum: 'physics',
  timeS: 0, mode: 'candidate', clipId: 'step', clipTimeS: 0.26, modelChecksum: 'model' }

function setup(t, validate) {
  const { window } = new JSDOM(`<main class="app-shell" data-book="/robot" data-robot-id="e1"
    data-robot-context="workspace" data-snapshot-state="ready">
    <select id="workspace-robot"><option>workspace</option><option>g1-simulation</option></select>
    <button data-workspace="data"></button><aside id="saved-work"></aside></main>`,
    { url: 'http://localhost/', pretendToBeVisual: true })
  t.after(() => window.close())
  const app = window.document.body
  const scope = app.querySelector('main').dataset
  const memory = workMemory(app, validate)
  const slot = app.querySelector('aside')
  const calls = []
  const panels = {
    async restore(name) { calls.push(['read', name]); return ready },
    reset() { calls.push(['reset']) },
    openPlan(name) { calls.push(['open', name]) },
    hasDraft: () => false,
  }
  const save = value => window.localStorage.setItem(
    JSON.stringify(['moonrobo.view.v1', scope.book, scope.robotId]), JSON.stringify(value))
  const sync = () => memory.sync(panels)
  return { window, app, scope, slot, panels, save, sync, calls, hooks: memory.hooks }
}

test('only a view identifier and replay position survive serialization', () => {
  for (const view of [plan, recorded]) {
    const extra = { ...view, approval: 'old', command: 'old', receipt: {}, target: 5, coverage: 42 }
    assert.deepEqual(viewReference(extra, view === recorded), view)
    assert.equal(viewReference(extra, view !== recorded), null)
  }
  assert.equal(viewReference({ ...recorded, seed: {} }, true), null)
  assert.equal(viewReference({ ...recorded, section: 'command' }, true), null)
})

test('a saved plan is read once, never opened implicitly, and rechecked after refresh', async t => {
  const h = setup(t)
  h.save({ ...plan, complete: true })
  await h.sync()
  await h.sync()
  assert.equal(h.slot.querySelector('button').textContent, 'Continue comparison')
  assert.equal(h.slot.querySelector('h2').textContent, plan.name)
  assert.deepEqual(h.calls, [['read', plan.name]])
  h.slot.querySelector('button').click()
  assert.deepEqual(h.calls.at(-1), ['open', plan.name])
  h.panels.hasDraft = () => true
  h.scope.snapshotState = 'error'
  await h.sync()
  assert.equal(h.slot.textContent, '')
  h.panels.restore = async () => ({ ...ready, missing: 0, recorded: 6, complete: true })
  h.scope.snapshotState = 'ready'
  await h.sync()
  assert.equal(h.slot.querySelector('button').textContent, 'View completed comparison')
  assert.equal(h.calls.length, 2)
  h.hooks.changed({ name: plan.name, status: 'missing' })
  h.slot.querySelector('button').click()
  assert.equal(h.calls.length, 2)
  assert.match(h.slot.textContent, /no longer/)
})

test('a late lookup cannot cross a book or robot change', async t => {
  const h = setup(t)
  h.save(plan)
  let respond
  h.panels.restore = () => new Promise(resolve => { respond = resolve })
  h.sync()
  h.scope.book = '/other'
  await h.sync()
  respond(ready)
  await h.sync()
  assert.equal(h.slot.textContent, '')
  assert.deepEqual(h.calls, [['reset']])
  h.scope.book = '/robot'
  h.scope.robotId = 'other'
  await h.sync()
  assert.equal(h.slot.textContent, '')
})

test('a recorded-only book reopens the validated experiment and both recorded cursors on request', async t => {
  const h = setup(t, async view => ({ status: 'ready', name: view.experimentId }))
  h.scope.robotId = h.scope.robotContext = 'g1-simulation'
  h.scope.snapshotState = 'error'
  h.save(recorded)
  let opened
  h.window.addEventListener('moonrobo:reopen-view', event => { opened = event.detail })
  await h.sync()
  assert.equal(opened, undefined)
  h.slot.querySelector('button').click()
  assert.deepEqual(opened, recorded)
  assert.deepEqual(h.calls, [])
})

test('canceling a switch preserves the current robot and any unsaved comparison', t => {
  const h = setup(t)
  h.sync()
  h.panels.hasDraft = () => true
  const picker = h.app.querySelector('select')
  let changes = 0
  picker.onchange = () => changes++
  for (const allowed of [false, true]) {
    h.window.confirm = () => allowed
    picker.value = 'g1-simulation'
    picker.dispatchEvent(new h.window.Event('change', { bubbles: true }))
    assert.equal(picker.value, allowed ? 'g1-simulation' : 'workspace')
    assert.equal(changes, Number(allowed))
  }
})
