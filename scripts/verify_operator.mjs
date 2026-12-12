// Smoke test the existing host with a disposable E1 example. Refuse to send
// any write request, including when a regression would otherwise submit one.
import assert from 'node:assert/strict'
import { createRequire } from 'node:module'
import { performance } from 'node:perf_hooks'
const { chromium } = createRequire(import.meta.url)('playwright')
const host = new URL(process.argv[2])
assert.equal(host.hostname, '127.0.0.1')
assert.equal(host.protocol, 'http:')
const browser = await chromium.launch({ executablePath: process.env.CHROME_BIN, headless: true })
try {
  const page = await browser.newPage({ viewport: { width: 1360, height: 890 }, serviceWorkers: 'block' })
  page.setDefaultTimeout(20000)
  const writes = [], errors = [], external = []
  let scenario = 'example'
  page.on('pageerror', error => errors.push(String(error)))
  await page.route('**/*', async route => {
    const request = route.request()
    const url = new URL(request.url())
    if (!['GET', 'HEAD'].includes(request.method())) {
      writes.push(url.pathname)
      return route.abort()
    }
    if (['data:', 'blob:'].includes(url.protocol)) return route.continue()
    if (url.origin !== host.origin) { external.push(url.origin); return route.abort() }
    if (url.pathname === '/api/cockpit/snapshot') {
      if (scenario === 'missing') return route.fulfill({ status: 503, json: { message: 'unavailable' } })
      if (scenario === 'stale') {
        const snapshot = await (await route.fetch()).json()
        snapshot.sidecar.command_available = true
        snapshot.telemetry_source = 'Live'
        snapshot.telemetry.frame_id = 'stale-fixture'
        snapshot.bridge.telemetry_stale = true
        return route.fulfill({ json: snapshot })
      }
    }
    if (['uncertain', 'undated'].includes(scenario) && url.pathname === '/api/moonrobo/executions') {
      const closed = { status: 'verified', unresolved: false, verified: true,
        snapshot: { task_id: 'example-attempt', snapshot_id: 'try-1', receipt_id: 'receipt-old', captured_at_ms: '1000' } }
      const failed = { status: 'failed', unresolved: false, verified: false,
        snapshot: { task_id: 'example-attempt', snapshot_id: 'try-2', receipt_id: 'receipt-failed',
          captured_at_ms: scenario === 'undated' ? '0' : '2000' } }
      if (scenario === 'undated') return route.fulfill({ json: { execution_count: 1, verified_count: 0,
        latest_snapshot_id: '', executions: [failed] } })
      const open = { status: 'outcome-unconfirmed', unresolved: true, verified: false,
        snapshot: { task_id: 'example-attempt', snapshot_id: 'open-1', receipt_id: 'receipt-1',
          bridge_request_id: 'bridge-1', captured_at_ms: '3000' } }
      const latest = { status: 'verified', unresolved: false, verified: true,
        snapshot: { task_id: 'independent', snapshot_id: 'closed-2', receipt_id: 'receipt-latest', captured_at_ms: '4000' } }
      return route.fulfill({ json: { execution_count: 4, verified_count: 2,
        latest_snapshot_id: 'closed-2', latest, executions: [closed, failed, open, latest] } })
    }
    return route.continue()
  })
  const click = selector => page.locator(selector).first().click()
  const enter = name => click('[data-workspace="' + name + '"]')
  const wait = text => page.getByText(text, { exact: false }).first().waitFor()
  const fits = async () => assert.ok(await page.evaluate(() => document.body.scrollWidth <= innerWidth))
  await page.goto(host.href, { waitUntil: 'domcontentloaded' })
  const languages = page.locator('#moonsuite-language select')
  await languages.selectOption('en-US')
  await wait('Sample workspace')
  await wait('Open Vectie T1 simulator')
  assert.equal(await page.locator('.moonrobo-mesh-viewer,.command-editor').count(), 0)
  await click('#section-command')
  await page.locator('.command-editor').waitFor()
  const preview = page.locator('[data-mesh-viewer-loaded]').first()
  await preview.waitFor()
  // The optional E1 assembly has 50 geometry instances. Wait for the
  // terminal state rather than confusing partial geometry with a slow load.
  await page.waitForFunction(() => document.querySelector('[data-load-state="ready"], [data-load-state="partial"]'), null, { timeout: 120000 })
  assert.equal(await preview.getAttribute('data-load-state'), 'ready', await preview.getAttribute('data-mesh-viewer-status'))
  const objects = Number(await preview.getAttribute('data-mesh-viewer-loaded'))
  assert.ok(objects > 0)
  if (process.env.MOONROBO_SEED === '1') assert.equal(objects, 6)
  await click('#section-control')
  const started = performance.now()
  await click('.operator-next-action')
  await click('.console-check > summary')
  await wait('Expected timeout and repeated nonce rejection confirmed.')
  await page.locator('[data-refresh]:enabled').first().waitFor()
  const elapsedMs = Math.round(performance.now() - started)
  await page.frameLocator('#robot-console-simulator').locator('#e1').click()
  await page.waitForFunction(() => document.getElementById('simulation-target')?.textContent === 'Noetix E1')
  assert.equal(await page.locator('#workspace-robot').inputValue(), 'workspace')
  await languages.selectOption('zh-Hans')
  await wait('两次仿真步进')
  await click('[data-theme-toggle]')
  await page.setViewportSize({ width: 390, height: 844 })
  await fits()
  await enter('data')
  await click('[data-job] summary')
  await wait('三种预期结果')
  await click('[data-hold] summary')
  await wait('影子测试通过')
  await fits()
  await page.locator('#workspace-robot').selectOption('g1-simulation')
  await wait('此 RoboBook 暂无 G1 实验')
  assert.equal(await page.locator('.review-panel').count(), 0)
  await click('#section-replay')
  assert.equal(await page.locator('#lw-show-recordings').isHidden(), true)
  await page.locator('#workspace-robot').selectOption('workspace')
  await languages.selectOption('en-US')
  await enter('tasks')
  await click('#section-history')
  await enter('diagnostics')
  await click('#section-readiness')
  await enter('operate')
  for (const [mode, text] of [['stale', 'No fresh telemetry'], ['missing', 'Workspace unavailable'],
    ['example', 'Open Vectie T1 simulator'], ['uncertain', 'Review attempt']]) {
    scenario = mode
    await page.reload({ waitUntil: 'domcontentloaded' })
    await wait(text)
    assert.equal(await page.locator('.operator-next-action.is-danger').count(), 0)
  }
  const inView = async selector => {
    const element = page.locator(selector).first()
    await element.waitFor()
    assert.ok(await element.evaluate(node => {
      const { left, right, top, bottom } = node.getBoundingClientRect()
      const header = document.querySelector('.cockpit-header').getBoundingClientRect()
      const nav = document.querySelector('.cockpit-nav').getBoundingClientRect()
      return left >= 0 && right <= innerWidth && top >= header.bottom &&
        bottom <= (nav.top > innerHeight / 2 ? nav.top : innerHeight)
    }), selector + ' must be visible before scrolling')
  }
  for (const [width, height] of [[1280,720],[390,844]]) {
    await page.setViewportSize({ width, height })
    await click('.operator-next-action')
    await inView('.attempt-detail .attempt-receipt')
    await inView('.attempt-detail .attempt-feedback')
    assert.equal(await page.locator('.attempt-detail .attempt-receipt').textContent(), 'receipt-1')
    await wait('bridge-1')
    await click('.inspection-back')
    await page.locator('.operator-next-action:focus').waitFor()
  }
  await click('.attempt-all')
  const cards = page.locator('.execution-history .execution-attempt')
  assert.equal(await cards.count(), 4)
  for (const id of ['receipt-1', 'receipt-old', 'receipt-failed', 'receipt-latest']) {
    assert.equal(await cards.getByText(id, { exact: true }).count(), 1)
  }
  await page.locator('.history-filter input').fill('receipt-failed')
  await cards.nth(1).waitFor({ state: 'detached' })
  assert.equal(await cards.first().evaluate(el => el.open), false)
  await click('.history-closed .execution-attempt > summary')
  await wait('receipt-failed')
  assert.equal(await cards.count(), 1)
  await fits()
  await enter('diagnostics')
  await click('#section-readiness')
  await click('.execution-attempt summary')
  await click('.history-jump')
  await page.locator('.attempt-detail').waitFor()
  assert.equal(await cards.count(), 1)
  assert.equal(await cards.getByText('receipt-1', { exact: true }).count(), 1)
  await click('.history-clear')
  await cards.nth(3).waitFor()
  assert.equal(await cards.count(), 4)
  scenario = 'undated'
  await page.reload({ waitUntil: 'domcontentloaded' })
  await enter('tasks')
  await click('#section-history')
  await wait('Unknown capture time')
  await click('.history-undated summary')
  await wait('receipt-failed')
  assert.equal(await cards.count(), 1)
  await fits()
  assert.deepEqual(errors, [])
  assert.deepEqual(writes, [])
  assert.deepEqual(external, [])
  console.log(JSON.stringify({ objects, elapsedMs, cockpitClicks: 2, writes, external, errors }))
} finally {
  await browser.close()
}
