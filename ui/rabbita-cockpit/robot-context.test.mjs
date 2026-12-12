import test from 'node:test'
import assert from 'node:assert/strict'
import { resolveRobotContext, experimentsForRobot, assertRobotReplay, installRobotContext } from './robot-context.js'

test('leaving recorded work clears only its deep link and keeps browser history state', () => {
  const state = { moonroboView: true, page: 1 }
  const window = {
    location: new URL('http://localhost/?robot=g1-simulation&experiment=first&view=replay&lang=en'),
    history: { state, replaceState(next, _, url) {
      assert.equal(next, state)
      assert.equal(url.search, '?robot=workspace&lang=en')
    } },
  }
  installRobotContext({ window })
  window.__moonroboRememberRobot('workspace')
})

test('ordinary and explicit robot launches do not wait for the registry', async () => {
  for (const search of ['', '?robot=g1-simulation&experiment=recorded']) {
    const window = { location: { search }, localStorage: { getItem: () => '' } }
    let requests = 0
    const { ready } = installRobotContext({ window, fetchImpl: async () => { requests += 1 } })
    await ready
    assert.equal(requests, 0)
    assert.equal(window.__MOONROBO_ROBOT_CONTEXT, search ? 'g1-simulation' : 'workspace')
  }
})

test('legacy links resolve from the registry and failed registry requests can be retried', async () => {
  const registry = { experiment_robot_ids: { recorded: 'g1-simulation' } }
  const window = { location: { search: '?experiment=recorded' }, localStorage: { getItem: () => '' } }
  let requests = 0
  const fetchImpl = async () => {
    requests += 1
    return { ok: true, json: async () => registry }
  }
  const context = installRobotContext({ window, fetchImpl })
  await context.ready
  assert.equal(window.__MOONROBO_ROBOT_CONTEXT, 'g1-simulation')
  assert.equal(await context.loadRegistry(), registry)
  assert.equal(requests, 1)

  const retry = installRobotContext({
    window,
    fetchImpl: async () => ++requests === 2 ? { ok: false } : { ok: true, json: async () => registry },
  })
  await retry.ready
  assert.equal(window.__MOONROBO_ROBOT_CONTEXT, 'workspace')
  assert.equal(await retry.loadRegistry(), registry)
  assert.equal(requests, 3)
})

test('explicit robot selection survives stale experiment links; shared links select their registered robot', () => {
  const experimentRobotIds = { recorded: 'g1-simulation' }
  assert.equal(resolveRobotContext({ search: '?robot=workspace&experiment=recorded', stored: 'g1-simulation', experimentRobotIds }), 'workspace')
  assert.equal(resolveRobotContext({ search: '?experiment=recorded', stored: 'workspace', experimentRobotIds }), 'g1-simulation')
  assert.equal(resolveRobotContext({ stored: 'g1-simulation' }), 'g1-simulation')
  assert.equal(resolveRobotContext({ search: '?robot=unknown&experiment=unregistered', stored: 'unknown' }), 'workspace')
})

test('experiment ownership is derived from source manifests and missing ownership is excluded', () => {
  const registry = { experiments: ['g1', 'e1', 'missing'].map(experiment_id => ({ experiment_id })), experiment_robot_ids: { g1: 'g1-simulation', e1: 'noetix-e1-lab-01' } }
  assert.deepEqual(experimentsForRobot(registry, 'g1-simulation').map(e => e.experiment_id), ['g1'])
  assert.deepEqual(experimentsForRobot(registry, 'noetix-e1-lab-01').map(e => e.experiment_id), ['e1'])
  assert.deepEqual(experimentsForRobot({ experiments: registry.experiments }, 'g1-simulation'), [])
})

test('model and replay reject a foreign or unidentified robot instead of substituting geometry', () => {
  const g1 = { source: { model_ref: 'mujoco-menagerie:revision:unitree_g1/scene_mjx.xml' } }
  assert.equal(assertRobotReplay(g1, 'g1-simulation'), g1)
  assert.throws(() => assertRobotReplay(g1, 'workspace'), /different robot/)
  assert.throws(() => assertRobotReplay({ source: { model_ref: 'unitree_h1/scene.xml' } }, 'g1-simulation'), /different robot/)
  assert.throws(() => assertRobotReplay({}, 'g1-simulation'), /different robot/)
})
