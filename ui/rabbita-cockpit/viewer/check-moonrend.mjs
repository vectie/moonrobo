// Integration check against locally staged E1 and G1 assets. No live endpoints.
import assert from 'node:assert/strict'
import { readFile } from 'node:fs/promises'
import { createRequire } from 'node:module'
import { pathToFileURL } from 'node:url'
const { chromium } = createRequire(import.meta.url)(process.env.PLAYWRIGHT_MODULE || 'playwright')
const ui = new URL('../', import.meta.url)
const models = process.env.G1_DESCRIPTION
  ? pathToFileURL(process.env.G1_DESCRIPTION + '/')
  : new URL('../../target/learning/g1-aligned-data/g1_description/', ui)
const origin = 'https://cockpit.invalid'
const browser = await chromium.launch({ channel: 'chrome', args: ['--enable-unsafe-swiftshader'] })
try {
  for (const rig of ['e1', 'g1', 'editor']) {
    const errors = []
    const page = await browser.newPage({ viewport: { width: 800, height: 560 }, serviceWorkers: 'block' })
    page.on('pageerror', (e) => errors.push(e.stack))
    page.on('console', (m) => {
      if (m.type() === 'error' || /GL_INVALID|WebGL: INVALID|GL_OUT_OF_MEMORY/.test(m.text()))
        errors.push(m.text())
    })
    await page.route('**/*', async (route) => {
      const url = new URL(route.request().url())
      if (url.origin !== origin) return route.abort()
      if (url.pathname === '/g1/check.html')
        return route.fulfill({
          contentType: 'text/html',
          body: '<!doctype html><canvas style="width:780px;height:520px"></canvas>',
        })
      const base = url.pathname.startsWith('/meshes/') ? models : ui
      const file = new URL('.' + url.pathname, base)
      if (!file.href.startsWith(base.href)) return route.abort()
      try {
        const body = await readFile(file)
        const contentType = /\.m?js$/.test(file.pathname)
          ? 'text/javascript'
          : file.pathname.endsWith('.html')
            ? 'text/html'
            : 'application/octet-stream'
        return route.fulfill({ contentType, body })
      } catch {
        errors.push('Asset missing ' + url.pathname)
        return route.fulfill({ status: 404 })
      }
    })
    if (rig === 'editor') {
      await page.goto(origin + '/g1/check.html')
      await page.evaluate(async () => {
        const R = await import('../moonrend-v1.mjs')
        const { createUrdfTransformEditor, URDF_TRANSFORM_COMMIT_EVENT } =
          await import('../viewer/urdf-transform-controls.js')
        const canvas = document.querySelector('canvas')
        const renderer = new R.WebGLRenderer({ canvas })
        renderer.setSize(780, 520)
        const camera = new R.PerspectiveCamera(45, 1.5, 0.1, 100)
        camera.position.z = 5
        const scene = new R.Scene(),
          robotGroup = new R.Group()
        const part = new R.Mesh(
          new R.BoxGeometry(0.35, 0.35, 0.35),
          new R.MeshBasicMaterial({ color: 0xbbbbbb }),
        )
        part.matrixAutoUpdate = false
        robotGroup.add(part)
        scene.add(robotGroup)
        const orbitControls = new R.OrbitControls(camera, canvas)
        orbitControls.update()
        const editor = createUrdfTransformEditor({
          mount: document.body,
          scene,
          camera,
          renderer,
          robotGroup,
          orbitControls,
        })
        const visual = { link_name: 'test', index: 0 }
        editor.setViewport({ links: [{ name: 'test' }], visuals: [visual], visual_instances: [visual] })
        editor.setSelection('visual:test:0', part)
        window.addEventListener(URDF_TRANSFORM_COMMIT_EVENT, (e) => {
          window.commit = e.detail
        })
        window.redraw = () => renderer.render(scene, camera)
        window.teardown = () => {
          editor.dispose()
          orbitControls.dispose()
          renderer.dispose()
          return renderer.resources.size
        }
        window.redraw()
      })
      const drag = async (x, y, dx, dy) => {
        await page.mouse.move(x, y)
        await page.mouse.down()
        await page.mouse.move(x + dx, y + dy, { steps: 5 })
        await page.mouse.up()
        await page.evaluate(() => window.redraw())
        return page.evaluate(() => JSON.parse(document.body.dataset.meshViewerTransformDraft))
      }
      const move = await drag(431, 268, 36, 0)
      assert.equal(move.phase, 'preview')
      assert.ok(move.local.xyz.x > 0)
      await page.getByRole('button', { name: 'Revert' }).click()
      assert.equal(
        await page.evaluate(() => JSON.parse(document.body.dataset.meshViewerTransformDraft).local.xyz.x),
        0,
      )
      await page.getByRole('button', { name: 'Rotate' }).click()
      await page.evaluate(() => window.redraw())
      const rotate = await drag(441, 225, 14, 14)
      assert.equal(rotate.mode, 'rotate')
      assert.equal(rotate.phase, 'preview')
      await page.getByRole('button', { name: 'Apply' }).click()
      const result = await page.evaluate(() => window.commit)
      assert.equal(result.nodeId, 'visual:test:0')
      assert.ok(Object.values(result.local.rpy).some((v) => Math.abs(v) > 0.1))
      console.log('URDF local translation, revert and rotation', result.local)
      assert.equal(await page.evaluate(() => window.teardown()), 0)
    } else if (rig === 'e1') {
      await page.goto(origin + '/e1/moonrend-test.html')
      await page.waitForFunction(() => document.querySelector('output').value !== 'starting')
      const result = await page.locator('output').textContent()
      console.log('E1', result)
      assert.match(result, /^Passed/)
    } else {
      await page.goto(origin + '/g1/check.html')
      const result = await page.evaluate(async () => {
        const { Viewer } = await import('./viewer.js')
        const { dynamics, visuals } = await import('./physics.js')
        const engine = dynamics(await (await fetch('../public/heldout/g1-model/scene.xml')).text())
        const files = new Map()
        for (const name of new Set([...engine.meshes, ...engine.colliders])) {
          files.set(name, new Uint8Array(await (await fetch('/' + name)).arrayBuffer()))
        }
        engine.attach(files)
        const data = engine.createState()
        data.qpos[2] = 0.8
        data.qpos[3] = 1
        engine.evaluate(data, 4)
        const model = visuals(engine, files)
        const viewer = new Viewer(document.querySelector('canvas'), model, () => {})
        const sim = { clip: [{ p: [0, 0, 0.8] }], data, refData: data, wmData: data, prediction: true }
        viewer.update(sim)
        const gl = viewer.renderer.getContext()
        const all = viewer.renderer.info.render.triangles
        viewer.lane = 'physics'
        viewer.update(sim)
        const solo = viewer.renderer.info.render.triangles
        viewer.overlay.goal = true
        viewer.update(sim)
        const ghost = viewer.renderer.info.render.triangles
        const pixels = new Uint8Array(gl.drawingBufferWidth * gl.drawingBufferHeight * 4)
        gl.readPixels(0, 0, gl.drawingBufferWidth, gl.drawingBufferHeight, gl.RGBA, gl.UNSIGNED_BYTE, pixels)
        const colors = new Set(new Uint32Array(pixels.buffer)).size
        window.checkViewer = viewer
        return { all, solo, ghost, colors, gl: gl.getError(), meshes: model.ngeom }
      })
      console.log('G1', result)
      assert.equal(result.gl, 0)
      assert.equal(result.meshes, 35)
      assert.ok(
        result.colors > 100 && result.solo > 10000 && result.ghost > result.solo && result.all > result.solo,
      )
    }
    if (process.env.MOONREND_IMAGES && rig !== 'editor')
      await page.screenshot({ path: process.env.MOONREND_IMAGES + '/' + rig + '.png' })
    if (rig === 'g1') await page.evaluate(() => window.checkViewer.dispose())
    assert.deepEqual(errors, [])
    await page.close()
  }
} finally {
  await browser.close()
}
