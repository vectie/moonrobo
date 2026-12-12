import test from 'node:test'
import assert from 'node:assert/strict'
import { JSDOM } from 'jsdom'
import { mountLearningWorkspace, validateG1View } from './learning-workspace.js'
import { mountRecordedRobot } from './recorded-robot.js'
import { inspectLearningExperiments, inspectLearningPhysics, pairLearningTrial, learningObservation, learningTraceSVG, learningTrialQuality, mountLearningExperiments } from './learning-experiments.js'

const frame = (time_s, root_height_m = .7) => ({ time_s, root_height_m, upright_z: .8, contacts: 2 })
const trial = (seed, replay = [frame(.02), frame(.04)]) => ({ case_id: 'stand', seed, failed: true, end_reason: 'fall', simulated_seconds: replay.at(-1).time_s, joint_rmse_rad: .12, replay })
const stats = { trials: 1, falls: 1, mean_survival_s: .04, mean_joint_rmse_rad: .12 }
const reference = { uri: 'moondata://blobs/sha256/ab/abcdef', checksum: 'sha256:abcdef' }
const candidate = { seed: 0, selected_update: 100, baseline: stats, candidate: stats, producer_qualified: false, checkpoint_ref: reference }
const experiment = id => ({ format: 'moonrobo.learning-experiment.v1', experiment_id: id, physical_execution_allowed: false, candidates: [candidate] })
const listing = { experiments: [experiment('first'), experiment('warm')], physical_execution_allowed: false }
const physics = id => ({ format: 'moonrobo.learning-physics.v1', experiment_id: id, seed: 0, data_ref: reference, physical_execution_allowed: false,
  report: { baseline: { trials: [trial(20)] }, candidate: { trials: [trial(20, [frame(.02), frame(.04), frame(.06, .4)])] } } })

test('physics pairing follows case and evaluation seed, including absent baseline observations', () => {
  const payload = physics('warm')
  payload.report.baseline.trials.unshift(trial(21))
  const report = inspectLearningPhysics(payload, 'warm', 0).report
  const pair = pairLearningTrial(report, 0)
  assert.equal(pair.baseline.seed, 20)
  assert.equal(learningObservation(pair.baseline, .06), null)
  assert.equal(learningObservation(pair.baseline, .03), null)
  assert.equal(learningObservation(pair.baseline, .04).time_s, .04)
  report.baseline.trials = []
  assert.equal(pairLearningTrial(report, 0).baseline, null)
})

test('evidence checks selection binding and chronology before plotting', () => {
  assert.equal(inspectLearningExperiments(listing).length, 2)
  assert.throws(() => inspectLearningExperiments({ ...listing, physical_execution_allowed: true }))
  assert.throws(() => inspectLearningPhysics(physics('first'), 'warm', 0), /match/)
  const payload = physics('warm')
  payload.report.candidate.trials[0].replay[1].time_s = .02
  assert.throws(() => inspectLearningPhysics(payload, 'warm', 0), /sample/)
  const pair = pairLearningTrial(physics('warm').report, 0)
  const svg = learningTraceSVG(pair, 'root_height_m', 'Root height (m)', 2)
  assert.match(svg, /Baseline ended: fall at 0.04 s/)
  assert.match(svg, /Candidate ended: fall at 0.06 s/)
  assert.doesNotMatch(svg, /NaN|Infinity/)
})

class Element {
  constructor() { this.listeners = new Map(); this.value = ''; this.disabled = false; this.hidden = false; this.textContent = ''; this.dataset = {} }
  set innerHTML(value) { this.markup = value }
  addEventListener(type, fn) { this.listeners.set(type, fn) }
  async dispatch(type) { if (!(this.disabled && type === 'click')) await this.listeners.get(type)?.({ target: this }) }
  replaceChildren(...values) { this.children = values; if (values.length) this.value = values[0].value }
  setAttribute() {}
  focus() { this.focused = true }
  showModal() { this.open = true }
  close() { this.open = false; this.listeners.get('close')?.() }
}
function harness(responses, options = {}) {
  const root = new Element(), dialog = new Element(), elements = new Map(), requests = []
  root.ownerDocument = { createElement: () => new Element(), addEventListener() {} }
  root.querySelector = selector => { if (!elements.has(selector)) elements.set(selector, new Element()); return elements.get(selector) }
  const api = mountLearningExperiments({ root, dialog, ...options, hostUrl: 'https://host.invalid/book/', fetchImpl: async (url, options) => {
    requests.push({ url, ...options }); const response = responses.shift(); if (response instanceof Error) throw response
    const payload = typeof response === 'function' ? await response() : response
    return { ok: true, json: async () => payload }
  } })
  return { root, dialog, api, requests, el: name => root.querySelector(`#le-${name}`) }
}

test('workbench compares failed policies and inspects terminal samples using read-only requests', async () => {
  const h = harness([listing, { ...physics('warm'), original_duration_s: 10 }])
  assert.equal(h.requests.length, 0)
  await h.api.refresh(); await h.api.inspect(1, 0)
  assert.match(h.el('comparison').markup, /Not qualified/)
  assert.equal(h.el('inspector').hidden, false)
  assert.match(h.el('scope').textContent, /Maximum trial duration: 10 s/)
  assert.equal(h.el('evaluation').children[0].textContent, 'Original 10 s trials')
  await h.el('end').dispatch('click')
  assert.match(h.el('observation').textContent, /Baseline: no observation at this time/)
  assert.equal(h.el('next').disabled, true)
  assert.match(h.el('provenance').textContent, /Physics checksum: sha256:abcdef/)
  assert.ok(h.requests.every(request => request.method === 'GET' && !request.body))
  assert.equal(h.requests[1].url, 'https://host.invalid/book/api/moondata/learning-experiments/warm/physics/0')
})

test('experiment selection avoids an all-candidates wall and retains aligned records', async () => {
  const aligned = { ...experiment('aligned'), candidates: [] }
  const h = harness([{ ...listing, experiments: [...listing.experiments, aligned] }])
  await h.api.refresh()
  h.api.selectExperiment('warm')
  assert.match(h.el('comparison').markup, /Inspect warm training seed/)
  assert.doesNotMatch(h.el('comparison').markup, /Inspect first training seed/)
  h.api.selectExperiment('aligned')
  assert.match(h.el('comparison').markup, /full-motion evaluation/)
  assert.equal(h.el('inspector').hidden, true)
})

test('embedded evidence loads without a dialog and returns the live replay inventory', async () => {
  const h = harness([{ ...listing, replay_experiment_ids: ['warm'] }, physics('warm')], { dialog: null, embedded: true })
  const registry = await h.api.refresh()
  assert.deepEqual(registry.replayIds, ['warm'])
  h.api.selectExperiment('warm')
  await h.api.inspect(1, 0)
  assert.equal(h.el('panel-inspect').hidden, false)
  assert.equal(h.el('inspector').hidden, false)
  assert.equal(h.el('selection').textContent, '候选 0 · 轨迹')
  assert.ok(h.requests.every(request => request.method === 'GET' && !request.body))
})

test('robot-scoped inspector excludes foreign experiments and fails closed without source ownership', async () => {
  const h = harness([{ ...listing, experiment_robot_ids: { warm: 'g1-simulation', first: 'noetix-e1-lab-01' } }, listing], { dialog: null, embedded: true, robotId: 'g1-simulation' })
  const registered = await h.api.refresh()
  assert.deepEqual(registered.experiments.map(value => value.experiment_id), ['warm'])
  assert.doesNotMatch(h.el('comparison').markup, /Inspect first/)
  const unavailable = await h.api.refresh()
  assert.equal(unavailable.experiments.length, 0)
  assert.doesNotMatch(h.el('comparison').markup, /Inspect warm/)
})

test('switching candidates ignores late evidence and a failed refresh clears the old inspector', async () => {
  let resolve
  const delayed = new Promise(done => { resolve = done })
  const h = harness([listing, () => delayed, physics('warm'), new Error('Host unavailable')])
  await h.api.refresh()
  const first = h.api.inspect(0, 0)
  await h.api.inspect(1, 0)
  resolve(physics('first')); await first
  assert.equal(h.el('selection').textContent, 'warm · training seed 0')
  await h.api.refresh()
  assert.equal(h.el('inspector').hidden, true)
  assert.match(h.el('status').textContent, /Host unavailable/)
  assert.equal(h.el('comparison').textContent, 'Experiment list unavailable.')
})

test('the editor asks for missing fields independently and reuses drafts only for the same evidence and actor', async () => {
  const payload = physics('first')
  payload.report.candidate.trials[0].body_sha256 = 'a'.repeat(64)
  const changedActor = structuredClone(listing)
  changedActor.experiments[0].candidates[0].checkpoint_ref.checksum = 'sha256:' + 'b'.repeat(64)
  const h = harness([listing, payload, payload, changedActor, payload])
  await h.api.refresh(); await h.api.inspect(0, 0)
  const original = h.el('plan').value
  const blanks = JSON.parse(original)
  assert.equal('body_sha256' in blanks, false)
  assert.equal(blanks.baseline_context.body_sha256, '')
  assert.equal('evaluation_mode' in blanks, false)
  h.el('plan').value = JSON.stringify({ ...blanks, held_out: ['test'] })
  await h.el('plan').dispatch('input')
  await h.api.inspect(0, 0)
  assert.deepEqual(JSON.parse(h.el('plan').value).held_out, ['test'])
  await h.api.refresh(); await h.api.inspect(0, 0)
  assert.equal(h.el('plan').value, original)
})

test('a short reported pass keeps extended failures visible and loads their own recorded trace', async () => {
  const original = physics('warm')
  original.followup = { format: 'moonrobo.g1-candidate-followup.v1', physical_execution_allowed: false, original_duration_s: 2,
    candidates: [{ seed: 0, evaluations: [{ mode: 'fresh-ten-second', summary: { trials: 1, falls: 1, mean_survival_s: .06 } }] }] }
  const extended = structuredClone(original)
  extended.evaluation_mode = 'fresh-ten-second'
  const h = harness([listing, original, extended])
  await h.api.refresh(); await h.api.inspect(1, 0)
  assert.match(h.el('scope').textContent, /2 s trials only/)
  assert.match(h.el('scope').textContent, /Extended 10 s trials: 1\/1 falls/)
  h.el('evaluation').value = 'fresh-ten-second'
  await h.el('evaluation').dispatch('change'); await h.api.whenIdle()
  assert.equal(h.el('evaluation').value, 'fresh-ten-second')
  assert.match(h.requests.at(-1).url, /\/warm\/physics\/0\/fresh-ten-second$/)
  assert.match(h.el('provenance').textContent, /Evaluation: Extended 10 s trials/)
  assert.throws(() => inspectLearningPhysics(original, 'warm', 0, 'fresh-ten-second'), /match/)
})

test('reference trials pair by origin and keep planned remainder visible after a fall', async () => {
  const payload = physics('warm')
  payload.report.evaluation_protocol = { kind: 'reference-remainder', clip_duration_s: 30, origins_s: [0, 10, 20] }
  payload.report.candidate.trials = [0, 500, 1000].map((origin, index) => ({ ...trial(7300), reference_start_step: origin,
    reference_start_time_s: index * 10, requested_seconds: 30 - index * 10,
    body_position_rmse_m: .001, root_position_rmse_m: .002, root_orientation_rmse_rad: .003,
    reference_replay: [frame(.02), frame(30 - index * 10)] }))
  payload.report.baseline.trials = payload.report.candidate.trials.map(value => ({ ...value })).reverse()
  inspectLearningPhysics(payload, 'warm', 0)
  assert.equal(pairLearningTrial(payload.report, 1).baseline.reference_start_step, 500)
  const svg = learningTraceSVG(pairLearningTrial(payload.report, 1), 'root_height_m', 'Height', 0)
  assert.match(svg, /le-reference/)
  assert.match(svg, /Reference ended: reference_end at 20 s/)
  const h = harness([listing, payload])
  await h.api.refresh(); await h.api.inspect(1, 0)
  assert.match(h.el('evaluation').children[0].textContent, /30\/20\/10 s/)
  assert.match(h.el('scope').textContent, /remaining durations 30\/20\/10 s/)
  h.el('trial').value = '1'; await h.el('trial').dispatch('change')
  assert.match(h.el('trial-summary').textContent, /reference origin 10.000 s · requested 20.000 s/)
  assert.match(h.el('trial-summary').textContent, /body RMSE 0.0010 m/)
  assert.equal(h.el('reference-legend').hidden, false)
  assert.match(h.el('observation').textContent, /Reference: height/)
  payload.report.candidate.trials[1].reference_replay.at(-1).time_s = 19
  assert.throws(() => inspectLearningPhysics(payload, 'warm', 0), /Incomplete planned/)
})

test('individual tracking quality distinguishes completion, limits and the full policy gate', async () => {
  const payload = physics('warm')
  payload.report.evaluation_protocol = { kind: 'reference-remainder', clip_duration_s: 30, origins_s: [20] }
  payload.report.tracking_quality_target = { maximum_per_trial: { joint_rmse_rad: .03, body_position_rmse_m: .05, root_position_rmse_m: .05, root_orientation_rmse_rad: .1 } }
  const completed = { ...trial(7300), reference_start_step: 1000, reference_start_time_s: 20, requested_seconds: 10,
    simulated_seconds: 10, failed: false, end_reason: 'time_limit', replay: [frame(.02), frame(10)],
    joint_rmse_rad: .02, body_position_rmse_m: .03, root_position_rmse_m: .04, root_orientation_rmse_rad: .06,
    reference_replay: [frame(.02), frame(10)] }
  const inaccurate = { ...completed, case_id: 'inaccurate', root_orientation_rmse_rad: .15 }
  const fallen = { ...completed, case_id: 'fall', failed: true, end_reason: 'fall' }
  payload.report.candidate.trials = [fallen, inaccurate, completed]
  payload.report.baseline.trials = structuredClone(payload.report.candidate.trials)
  assert.equal(learningTrialQuality(payload.report, completed).passed, true)
  assert.deepEqual(learningTrialQuality(payload.report, inaccurate).failures, ['root_orientation_rmse_rad'])
  assert.equal(learningTrialQuality(payload.report, fallen).passed, false)
  assert.equal(learningTrialQuality({ ...payload.report, tracking_quality_target: { maximum_per_trial: {} } }, completed), null)
  const h = harness([listing, payload])
  await h.api.refresh(); await h.api.inspect(1, 0)
  assert.match(h.el('quality-summary').textContent, /1\/3 individual trials.*Full recorded suite: not qualified/)
  assert.match(h.el('comparison').markup, /Not qualified/)
  await h.el('first-passing').dispatch('click')
  assert.equal(h.el('trial').value, '2')
  assert.match(h.el('trial-quality').textContent, /meets the fixed tracking limits.*not qualified/)
  h.el('trial').value = '1'; await h.el('trial').dispatch('change')
  assert.match(h.el('trial-quality').textContent, /root angle RMSE/)
  assert.match(h.el('metrics').textContent, /root_orientation_rmse_rad.*0\.15.*0\.1/)
  assert.equal(h.el('tail').hidden, true)
  assert.equal(h.el('earlier').hidden, true)
  await h.el('first-passing').dispatch('click')
  assert.equal(h.el('limit').hidden, true)
  assert.equal(h.el('earlier').hidden, true)
})

test('short failure opens the entire trace and retains terminal and exact difference navigation', async () => {
  const data = physics('first')
  data.report.candidate.trials[0].replay[1].contacts = 1
  const h = harness([listing, data], { embedded: true })
  await h.api.refresh(); await h.api.inspect(0, 0)
  await h.el('first-failed').dispatch('click')
  assert.equal(h.el('cursor').value, '0')
  await h.el('end').dispatch('click')
  assert.equal(h.el('cursor').value, '2')
  await h.el('divergence').dispatch('click')
  assert.equal(h.el('cursor').value, '1')
  assert.match(h.el('values').textContent, /contacts/)
  assert.match(h.el('decision').textContent, /Stop/)
  h.el('plan').value = '{'
  await h.el('assess').dispatch('click')
  assert.match(h.el('decision').textContent, /JSON/)
  assert.equal(h.requests.length, 2)
})

test('the window and earlier marker move all synchronized cursors without rebuilding the plots', async () => {
  const data = physics('first')
  const frames = Array.from({length: 201}, (_, i) =>
    ({ ...frame(i / 50), body_position_error_m: i < 5 ? .06 : 0 }))
  const candidate = { ...trial(20, frames), clock_hz: 50, reference_replay: [...frames, frame(8)] }
  data.report.baseline.trials = [structuredClone(candidate)]
  data.report.candidate.trials = [candidate]
  candidate.replay[0].contacts = 0
  const { window } = new JSDOM('<main></main>')
  const root = window.document.querySelector('main')
  const el = name => root.querySelector('#le-' + name)
  const requests = []
  const app = mountLearningExperiments({ root, embedded: true, fetchImpl: async (url, { method }) => {
    requests.push(method)
    return { ok: true, json: () => url.endsWith('/0') ? data : listing }
  } })
  await app.refresh()
  await app.inspect(0, 0)
  assert.equal(el('cursor').value, '100')
  assert.match(el('observation').textContent, /2\.000 s.*Baseline: height.*Reference: height/)
  assert.match(el('match').textContent, /Provisional/)
  const plots = Array.from(root.querySelectorAll('path.le-cursor'))
  assert.equal(plots.length, 3)
  assert.equal(plots[0].getAttribute('d'), 'M 176 8 V 176')
  assert.equal(el('earlier').hidden, false)
  el('earlier').click()
  assert.equal(el('cursor').value, '4')
  for (const path of plots) {
    assert.ok(path.isConnected)
    assert.ok(Math.abs(Number(path.getAttribute('d').split(' ')[1]) - 10.88) < 1e-9)
  }
  el('divergence').click()
  assert.equal(el('cursor').value, '0')
  el('tail').click()
  assert.equal(el('cursor').value, '100')
  el('end').click()
  assert.equal(el('cursor').value, '200')
  assert.equal(plots[0].getAttribute('d'), 'M 348 8 V 176')
  assert.deepEqual(requests, ['GET', 'GET'])
  window.close()
})

const recorded = {
  ...listing, experiment_robot_ids: { first: 'g1-simulation', warm: 'g1-simulation' }, replay_experiment_ids: ['warm'],
}
const replay = {
  format: 'moonrobo.pose-replay.v1', experiment_id: 'warm', source: { model_ref: 'unitree_g1/g1.xml' },
  model: {
    id: 'g1', sha256: 'a'.repeat(64), coordinate_system: 'right-handed-z-up', bodies: [{ id: 'root', name: 'root' }],
    visuals: [{ id: 'pelvis', body_id: 'root', local_position: [0, 0, 0], local_quaternion_wxyz: [1, 0, 0, 0], geometry: { kind: 'sphere', radius: 0.1 } }],
  },
  clips: ['walk', 'step'].map(id => ({ id, tracks: [{ id: 'main', kind: 'physics', frames: [0, 1].map(time_s => ({
    time_s, bodies: [{ body_id: 'root', position: [0, 0, time_s], quaternion_wxyz: [1, 0, 0, 0] }],
  })) }] })),
}

// Exercise the actual controllers and pose sampler. Only the Rabbita tabs and
// WebGL surface need substitutes in a headless DOM.
function workspace(t, responses, search = '', generated = false) {
  const { window } = new JSDOM('<main></main><div id="parking"></div><button data-workspace="data"></button>', {
    url: 'https://host.invalid/book/' + search, pretendToBeVisual: true,
  })
  if (generated) window.history.replaceState({ moonroboView: true }, '')
  window.ResizeObserver = class { observe() {} disconnect() {} }
  window.scrollTo = () => {}
  const { document } = window, app = document.querySelector('main'), slot = document.createElement('div')
  const el = id => document.getElementById(id)
  const views = [], requests = [], frames = []
  window.addEventListener('moonrobo:view-changed', event => views.push(event.detail))
  document.querySelector('[data-workspace]').onclick = () => {
    if (slot.parentNode) return
    slot.dataset.learningSection = 'experiments'
    app.append(slot)
  }
  for (const section of ['experiments', 'results', 'replay']) {
    const button = document.createElement('button')
    button.id = 'section-' + section
    button.onclick = () => { slot.dataset.learningSection = section }
    app.append(button)
  }
  const api = mountLearningWorkspace({
    app, parking: el('parking'), hostUrl: 'https://host.invalid/book/',
    fetchImpl: async (url, options) => {
      requests.push({ url, ...options })
      const result = responses.shift()
      if (result instanceof Error) throw result
      return { ok: true, json: async () => typeof result === 'function' ? result() : result }
    },
    loadViewer: async () => ({ createPoseReplayViewer: () => ({
      dispose() {}, setModel() {}, fitCamera() {}, clearTracks() {}, setFrame(_, frame) { frames.push(frame.time_s) },
    }) }),
  })
  const idle = async () => { await Promise.resolve(); await api.whenIdle() }
  const reopen = async detail => { window.dispatchEvent(new window.CustomEvent('moonrobo:reopen-view', { detail })); await idle() }
  const change = (id, value, event = 'change') => {
    el(id).value = value
    el(id).dispatchEvent(new window.Event(event))
  }
  t.after(() => { api.dispose(); window.close() })
  return { el, slot, views, requests, frames, window, idle, reopen, change }
}

test('an empty G1 book identifies the disabled picker and links to the exported example from every data tab', async t => {
  const h = workspace(t, [{ ...recorded, experiments: [], replay_experiment_ids: [] }, recorded])
  h.window.document.querySelector('[data-workspace="data"]').click()
  await h.idle()
  assert.ok(h.el('lw-experiment').disabled)
  assert.match(h.el('lw-experiment').selectedOptions[0].textContent, /No experiments/)
  for (const tab of ['experiments', 'results', 'replay']) {
    h.el('section-' + tab).click()
    await h.idle()
    const link = h.el('lw-' + tab).querySelector('.lw-empty .lw-overview-link')
    assert.equal(link.closest('[hidden]'), null)
    assert.equal(new URL(link.href).searchParams.get('archive'), '1')
  }
  assert.equal(h.el('lw-show-recordings').hidden, true)
  assert.equal(h.requests.length, 1)
  h.el('section-experiments').click()
  await h.idle()
  h.el('lw-refresh').click()
  await h.idle()
  assert.equal(h.el('lw-experiment').disabled, false)
  assert.equal(h.el('lw-replay-help').hidden, true)
})

test('the G1 model preview opens the same initial recording as the experiment picker regardless of registry order', async t => {
  const registry = { ...recorded, experiments: [experiment('warm'), experiment('first')], replay_experiment_ids: ['warm', 'first'] }
  const h = workspace(t, [registry])
  const doc = h.window.document, app = doc.querySelector('main')
  const slot = doc.createElement('div')
  slot.id = 'recorded-robot-slot'
  app.append(slot)
  const request = Promise.withResolvers()
  const model = mountRecordedRobot({
    app, parking: h.el('parking'), loadRegistry: async () => registry,
    fetchImpl: async url => { request.resolve(url); return { ok: false } },
  })
  t.after(() => model.dispose())
  const preview = await request.promise
  slot.remove()
  doc.querySelector('[data-workspace="data"]').click()
  await h.idle()
  const selected = h.el('lw-experiment').value
  assert.equal(selected, 'first')
  assert.equal(preview, `/api/moondata/learning-experiments/${selected}/replay`)
})

test('G1 keeps the exact trial sample and an independent paused 3D cursor through tabs, refresh and reopen', async t => {
  const data = physics('warm')
  Object.assign(data.report.candidate.trials[0], { failed: false, end_reason: 'time_limit', requested_seconds: .06 })
  data.report.candidate.trials.push({ ...trial(20), reference_start_step: 1000 })
  const reordered = structuredClone(data)
  reordered.report.candidate.trials.reverse()
  const h = workspace(t, [recorded, data, replay, recorded, reordered], '?experiment=warm&view=results')
  await h.idle()
  assert.equal(h.window.history.state.moonroboView, true)
  h.el('le-comparison').querySelector('button').click()
  await h.idle()
  h.change('le-trial', '0')
  h.el('le-first-failed').click()
  h.el('le-end').click()
  assert.equal(h.views.at(-1).timeS, .04)
  h.el('section-replay').click()
  await h.idle()
  h.change('lr-action', 'step')
  h.change('lr-time', '.625', 'input')
  const saved = h.views.at(-1)
  assert.deepEqual(saved, {
    kind: 'g1', experimentId: 'warm', section: 'replay', seed: 0, mode: 'original',
    trialKey: '["stand",20,1000]', timeS: .04, checkpointChecksum: reference.checksum, physicsChecksum: reference.checksum,
    clipId: 'step', clipTimeS: .625, modelChecksum: replay.model.sha256,
  })
  h.el('section-results').click()
  await h.idle()
  assert.equal(h.el('le-trial').value, '1')
  assert.equal(h.el('le-cursor').value, '1')
  assert.equal(h.requests.length, 3)
  h.el('lw-refresh').click()
  await h.idle()
  assert.equal(h.el('le-trial').value, '0')
  assert.equal(h.el('le-cursor').value, '1')
  assert.equal(h.requests.length, 5)

  const next = workspace(t, [recorded, replay, reordered], '?experiment=first&view=results', true)
  assert.equal(next.requests.length, 0)
  await next.reopen(saved)
  assert.deepEqual(next.frames, [.625])
  assert.equal(next.el('lr-action').value, 'step')
  assert.equal(next.el('lr-play').getAttribute('aria-pressed'), 'false')
  assert.equal(next.requests.length, 2)
  next.el('section-results').click()
  await next.idle()
  assert.equal(next.el('le-trial').value, '0')
  assert.equal(next.el('le-cursor').value, '1')
  next.el('section-replay').click()
  await next.idle()
  assert.equal(next.el('lr-time').value, '0.625')
  assert.equal(next.requests.length, 3)
  assert.ok([...h.requests, ...next.requests].every(request => request.method === 'GET' && !request.body))
})

test('a missing experiment link returns to the list without selecting the newest record or overwriting the saved view', async t => {
  const h = workspace(t, [recorded], '?experiment=absent&view=replay')
  await h.idle()
  assert.equal(h.slot.dataset.learningSection, 'experiments')
  assert.equal(h.el('lw-experiment').selectedIndex, -1)
  assert.match(h.el('lw-status').textContent, /unavailable.*absent/)
  assert.equal(h.views.length, 0)
  assert.equal(h.requests.length, 1)
  h.el('lw-cards').querySelector('[data-lw-experiment="first"]').click()
  await h.idle()
  assert.equal(h.views.at(-1).experimentId, 'first')
  assert.equal(h.el('lw-status').dataset.error, 'false')
})

test('a shared G1 link opens its registered experiment even when another record sorts first', async t => {
  const h = workspace(t, [recorded], '?experiment=first&view=results')
  await h.idle()
  assert.equal(h.el('lw-experiment').value, 'first')
  assert.equal(h.slot.dataset.learningSection, 'results')
  assert.equal(h.requests.length, 1)
  assert.deepEqual(h.views, [{ kind: 'g1', experimentId: 'first', section: 'results' }])
})

test('G1 refuses a changed actor, missing exact sample, changed recording and unregistered mode', async t => {
  const view = { kind: 'g1', experimentId: 'warm', section: 'results', seed: 0, mode: 'original',
    trialKey: '["stand",20,null]', timeS: .03, physicsChecksum: reference.checksum, checkpointChecksum: reference.checksum }
  const h = workspace(t, [recorded, recorded, recorded, physics('warm'), recorded, replay])
  await h.reopen({ ...view, checkpointChecksum: 'changed' })
  assert.match(h.el('le-status').textContent, /missing/)
  await h.reopen({ ...view, mode: '..' })
  assert.equal(h.requests.length, 2)
  await h.reopen(view)
  assert.equal(h.el('le-inspector').hidden, true)
  assert.match(h.el('le-status').textContent, /missing/)
  await h.reopen({ ...view, section: 'replay', clipId: 'removed', clipTimeS: 0, modelChecksum: replay.model.sha256 })
  assert.equal(h.el('lr-player').hidden, true)
  assert.match(h.el('lr-status').textContent, /unavailable/)
  assert.deepEqual(h.frames, [])
  h.change('lr-action', 'walk')
  assert.deepEqual(h.frames, [0])
})

test('Operate validates against the current G1 registry and does not poll after a failed reopen', async t => {
  const view = { kind: 'g1', experimentId: 'warm', section: 'results' }
  const lookup = registry => validateG1View(view, '', async () => ({ ok: true, json: async () => registry }))
  assert.deepEqual(await lookup(recorded), { status: 'ready', name: 'warm' })
  assert.equal((await lookup(listing)).status, 'missing')
  assert.equal((await lookup({ ...recorded, physical_execution_allowed: true })).status, 'error')
  const h = workspace(t, [new Error('offline'), recorded])
  await h.reopen(view)
  await h.idle()
  assert.equal(h.el('lw-status').dataset.error, 'true')
  assert.equal(h.requests.length, 1)
  h.el('lw-refresh').click()
  await h.idle()
  assert.equal(h.el('lw-experiment').value, 'warm')
  assert.equal(h.requests.length, 2)
})

test('G1 resumes a non-default candidate and evaluation only while its exact physics report is available', async t => {
  const registry = structuredClone(recorded)
  const actor = { uri: 'moondata://blobs/sha256/ab/abc007', checksum: 'sha256:abc007' }
  const warm = registry.experiments.find(row => row.experiment_id === 'warm')
  warm.candidates.push({ ...candidate, seed: 7, checkpoint_ref: actor })
  const report = {
    ...physics('warm'), seed: 7, evaluation_mode: 'fresh-ten-second',
    followup: { format: 'moonrobo.g1-candidate-followup.v1', physical_execution_allowed: false, original_duration_s: 2,
      candidates: [{ seed: 7, evaluations: [{ mode: 'fresh-ten-second', summary: stats }] }] },
  }
  const replaced = { ...report, data_ref: { uri: 'moondata://blobs/sha256/de/def123', checksum: 'sha256:def123' } }
  const h = workspace(t, [registry, report, registry, replaced])
  const saved = { kind: 'g1', experimentId: 'warm', section: 'results', seed: 7, mode: 'fresh-ten-second',
    checkpointChecksum: actor.checksum, physicsChecksum: reference.checksum, trialKey: '["stand",20,null]', timeS: .06 }
  await h.reopen(saved)
  assert.equal(h.requests.length, 2)
  assert.match(h.requests[1].url, /\/warm\/physics\/7\/fresh-ten-second$/)
  assert.equal(h.el('le-inspector').hidden, false)
  assert.equal(h.el('le-evaluation').value, saved.mode)
  assert.equal(h.el('le-cursor').value, '2')
  h.el('le-prev').click()
  assert.deepEqual(h.views.at(-1), { ...saved, timeS: .04 })

  // The actor, trial and sample still match, but the evidence has been replaced.
  await h.reopen(h.views.at(-1))
  assert.equal(h.el('le-inspector').hidden, true)
  assert.match(h.el('le-status').textContent, /changed or is missing/)
  assert.equal(h.requests.length, 4)
})

test('a late G1 recording cannot overwrite a newer reopen of another clip in the same experiment', async t => {
  const started = Promise.withResolvers(), delayed = Promise.withResolvers()
  const h = workspace(t, [recorded, () => { started.resolve(); return delayed.promise }, recorded, replay])
  const saved = { kind: 'g1', experimentId: 'warm', section: 'replay', modelChecksum: replay.model.sha256 }
  const first = h.reopen({ ...saved, clipId: 'walk', clipTimeS: .25 })
  await started.promise
  const latest = { ...saved, clipId: 'step', clipTimeS: .75 }
  await h.reopen(latest)
  assert.equal(h.requests[1].signal.aborted, true)
  const updates = h.views.length
  delayed.resolve(replay)
  await first
  assert.equal(h.views.length, updates)
  assert.deepEqual(h.views.at(-1), latest)
  assert.deepEqual(h.frames, [.75])
  assert.equal(h.el('lr-action').value, 'step')
  assert.equal(h.el('lr-time').value, '0.75')
})

test('G1 checks the recording source, model and timeline before drawing a saved frame', async t => {
  const foreign = { ...replay, source: { model_ref: 'another_robot/scene.xml' } }
  const changed = { ...replay, model: { ...replay.model, sha256: 'b'.repeat(64) } }
  const h = workspace(t, [recorded, foreign, recorded, changed, recorded, replay, recorded, replay])
  const saved = { kind: 'g1', experimentId: 'warm', section: 'replay', clipId: 'step', clipTimeS: 0, modelChecksum: replay.model.sha256 }
  await h.reopen(saved)
  assert.match(h.el('lr-status').textContent, /different robot/)
  await h.reopen(saved)
  assert.match(h.el('lr-status').textContent, /unavailable/)
  await h.reopen({ ...saved, clipTimeS: 1.1 })
  assert.equal(h.el('lr-player').hidden, true)
  assert.deepEqual(h.frames, [])
  await h.reopen(saved)
  assert.deepEqual(h.frames, [0])
  assert.equal(h.el('lr-action').value, 'step')
  assert.equal(h.el('lr-play').getAttribute('aria-pressed'), 'false')
})
