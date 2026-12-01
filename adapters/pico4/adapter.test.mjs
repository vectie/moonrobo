import assert from 'node:assert/strict'
import { once } from 'node:events'
import test from 'node:test'
import { createAdapter } from './server.mjs'
import { NeckPreview, headTarget, testOrientation } from './pose.mjs'

const neutral = testOrientation(0, 0)
const quaternion = ({ x, y, z, w }) => [x, y, z, w]

test('PICO head rotation uses the E1 pan and tilt signs and bounds', () => {
  for (const [yaw, pitch, expected] of [
    [45, 0, [30, 0]], [-45, 0, [-30, 0]],
    [0, 45, [0, 30]], [0, -45, [0, -30]], [18, -14, [18, -14]]
  ]) {
    const angles = headTarget(quaternion(neutral), quaternion(testOrientation(yaw, pitch)))
    angles.forEach((angle, axis) => assert.ok(Math.abs(angle - expected[axis]) < 1e-9))
  }
  const angled = quaternion(testOrientation(15, -17))
  for (const angle of headTarget(angled, angled.map(component => -component))) {
    assert.ok(Math.abs(angle) < 1e-9)
  }
})

test('preview requires release before engagement, holds on interruption and never catches up', () => {
  const neck = new NeckPreview()
  const right = testOrientation(30, 0)
  neck.update(0, right, true)
  assert.equal(neck.active, false)
  neck.update(10, neutral, false)
  neck.update(20, neutral, true)
  neck.update(69, right, true)
  assert.deepEqual(neck.position, [0, 0])
  neck.update(70, right, true)
  assert.deepEqual(neck.position, [1, 0])
  neck.update(210, right, true)
  assert.deepEqual(neck.position, [2, 0])
  neck.update(361, right, true)
  assert.equal(neck.active, false)
  neck.update(400, right, true)
  assert.deepEqual(neck.target, [2, 0])
  neck.update(410, right, false)
  neck.update(420, right, true)
  assert.deepEqual(neck.target, [2, 0])
  neck.update(470, null, true)
  assert.equal(neck.active, false)
})

test('adapter exposes only its assets and the read-only camera routes', async t => {
  const requests = []
  const server = createAdapter({
    fetchCamera: async url => {
      requests.push(url.pathname)
      return url.pathname === '/status'
        ? new Response('{"live":true}', { status: 200 })
        : new Response(null, { status: 503 })
    }
  })
  server.listen(0, '127.0.0.1')
  t.after(() => server.close())
  await once(server, 'listening')
  const base = `http://127.0.0.1:${server.address().port}`
  const page = await fetch(base)
  assert.match(await page.text(), /PICO 4 adapter/)
  assert.equal(page.headers.get('permissions-policy'), 'xr-spatial-tracking=(self)')
  assert.equal((await fetch(base + '/app.mjs')).status, 200)
  assert.equal((await fetch(base + '/snapshot.jpg')).status, 503)
  assert.deepEqual(await (await fetch(base + '/status')).json(), { live: true })
  assert.equal((await fetch(base + '/execute', { method: 'POST', body: '{}' })).status, 405)
  assert.equal((await fetch(base + '/execute')).status, 404)
  assert.deepEqual(requests, ['/snapshot.jpg', '/status'])
})
