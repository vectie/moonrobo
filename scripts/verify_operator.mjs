// Smoke test the existing host with a disposable E1 example. Refuse to send
// any write request, including when a regression would otherwise submit one.
import assert from 'node:assert/strict'
import { createRequire } from 'node:module'
import { fileURLToPath } from 'node:url'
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
  let scenario = 'long-name'
  const longName = 'Noetix E1 Lab 01 · North entrance calibration table 2026 / 左侧试验台'
  const conditions = { object: 'Cup', route: 'A → B', finish: 'Upright' }
  const attempts = ['m1', 'm2', 'm3', 't1', 't2', 't3'].map(reference => ({
    reference, source: reference.startsWith('m') ? 'Manual' : 'Physical T1',
  }))
  const plan = { name: 'Cup <run>', ...conditions, attempts }
  let saved = 4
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
    if (url.pathname === '/api/moonrobo/job-observations') {
      return route.fulfill({ json: { plans: saved ? [plan] : [],
        observations: attempts.slice(0, saved).map(item => ({ ...conditions, ...item,
          failure_stage: '', completed: true, minutes: 2.5, interventions: 0 })) } })
    }
    if (scenario === 'scale' && url.pathname === '/api/moonrobo/executions') {
      const executions = Array.from({ length: 1000 }, (_, index) => ({
        status: 'verified', verified: true, unresolved: false,
        snapshot: { task_id: 'same-task', snapshot_id: 'snapshot-' + index,
          receipt_id: 'receipt-' + index, captured_at_ms: String(index + 1) },
      }))
      return route.fulfill({ json: { execution_count: 1000, verified_count: 1000,
        latest_snapshot_id: 'snapshot-999', latest: executions.at(-1), executions } })
    }
    if (url.pathname === '/api/cockpit/snapshot') {
      if (scenario === 'long-name') {
        const snapshot = await (await route.fetch()).json()
        snapshot.robot.label = longName
        return route.fulfill({ json: snapshot })
      }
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
    if (['uncertain', 'undated', 'shared-id'].includes(scenario) && url.pathname === '/api/moonrobo/executions') {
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
      if (scenario === 'shared-id') {
        const other = { ...open, command_outcome_status: 'feedback-mismatch',
          snapshot: { ...open.snapshot, receipt_id: 'receipt-2', bridge_request_id: 'bridge-2', captured_at_ms: '3500' } }
        return route.fulfill({ json: { execution_count: 3, verified_count: 1,
          latest_snapshot_id: 'closed-2', latest, executions: [open, other, latest] } })
      }
      return route.fulfill({ json: { execution_count: 4, verified_count: 2,
        latest_snapshot_id: 'closed-2', latest, executions: [closed, failed, open, latest] } })
    }
    return route.continue()
  })
  const click = selector => page.locator(selector).first().click()
  const enter = name => click('[data-workspace="' + name + '"]')
  const wait = text => page.getByText(text, { exact: false }).first().waitFor()
  const fits = async () => assert.ok(await page.evaluate(() => document.body.scrollWidth <= innerWidth))
  const inView = async selector => {
    const element = page.locator(selector).first()
    await element.waitFor()
    assert.ok(await element.evaluate(node => {
      const { left, right, top, bottom } = node.getBoundingClientRect()
      const header = document.querySelector('.cockpit-header').getBoundingClientRect()
      const nav = document.querySelector('.cockpit-nav').getBoundingClientRect()
      return left >= 0 && right <= innerWidth && top >= (node.closest('.cockpit-header') ? 0 : header.bottom) &&
        bottom <= (nav.top > innerHeight / 2 ? nav.top : innerHeight)
    }), selector + ' must be visible before scrolling at ' + page.viewportSize().width + 'px')
  }
  const checkOverview = async action => {
    const identity = page.locator('.robot-name')
    for (const [width, height] of [[1280, 720], [640, 360], [390, 844], [320, 620]]) {
      await page.setViewportSize({ width, height })
      await fits()
      assert.equal(await identity.textContent(), longName)
      assert.ok(await identity.evaluate(el => el.scrollWidth <= el.clientWidth && el.scrollHeight <= el.clientHeight))
      await inView('.header-action.emergency')
      await inView(action)
      assert.ok(await page.locator('.header-action.emergency').evaluate(el => el.getBoundingClientRect().height >= 44))
    }
  }
  await page.goto(host.href, { waitUntil: 'domcontentloaded' })
  const languages = page.locator('#moonsuite-language select')
  await languages.selectOption('en-US')
  await wait('Open Vectie T1 simulator')
  await checkOverview('.operator-next-action')
  await page.setViewportSize({ width: 1360, height: 890 })
  scenario = 'example'
  await page.reload({ waitUntil: 'domcontentloaded' })
  await wait('Sample workspace')
  await wait('Open Vectie T1 simulator')
  assert.equal(await page.locator('.moonrobo-mesh-viewer,.command-editor').count(), 0)
  await page.locator('#section-control').focus()
  await page.keyboard.press('ArrowRight')
  await page.locator('#section-command[aria-selected=true]:focus').waitFor()
  await page.locator('.command-editor').waitFor()
  assert.equal(await page.locator('.command-editor input:invalid').count(), 0)
  const preview = page.locator('[data-mesh-viewer-loaded]').first()
  await preview.waitFor()
  // The optional E1 assembly has 50 geometry instances. Wait for the
  // terminal state rather than confusing partial geometry with a slow load.
  await page.waitForFunction(() => document.querySelector('[data-load-state="ready"], [data-load-state="partial"]'), null, { timeout: 120000 })
  assert.equal(await preview.getAttribute('data-load-state'), 'ready', await preview.getAttribute('data-mesh-viewer-status'))
  const objects = Number(await preview.getAttribute('data-mesh-viewer-loaded'))
  assert.ok(objects > 0)
  if (process.env.MOONROBO_SEED === '1') assert.equal(objects, 6)
  await click('#section-telemetry')
  const viewerLinks = page.locator('.camera-viewer-links a')
  await viewerLinks.first().waitFor()
  assert.deepEqual(await viewerLinks.evaluateAll(links => links.map(a => [a.href, a.target])), [
    ['http://127.0.0.1:4195/', '_blank'], ['http://127.0.0.1:4196/', '_blank'],
  ])
  // Exercise the click without reaching either optional local service.
  await page.context().route(/^http:\/\/127\.0\.0\.1:419[56]\//, route =>
    route.fulfill({ contentType: 'text/html', body: '<title>Viewer fixture</title>' }))
  for (const link of await viewerLinks.all()) {
    const [viewer] = await Promise.all([page.waitForEvent('popup'), link.click()])
    await viewer.waitForLoadState('domcontentloaded')
    assert.equal(await viewer.title(), 'Viewer fixture')
    await viewer.close()
    assert.ok(await page.locator('#section-telemetry[aria-selected=true]').isVisible())
  }
  const replay = '[data-open-workspace-tool="telemetry-review"]'
  const projection = fileURLToPath(new URL('../fixtures/cockpit-telemetry-plot.json', import.meta.url))
  for (const [language, width] of [['zh-Hans', 320], ['en-US', 390]]) {
    await page.setViewportSize({ width, height: 720 })
    await languages.selectOption(language)
    await click(replay)
    const zh = language === 'zh-Hans'
    await wait(zh ? '历史遥测 · 离线查看' : 'Historical telemetry · offline inspection')
    assert.equal(await page.locator('#tr-start').inputValue(), '')
    await page.locator('#tr-file').setInputFiles(projection)
    await wait(zh ? '所选时间范围内共 6 条观测' : '6 recorded observations')
    await page.locator('#tr-compare').selectOption('1')
    await click('#tr-pin')
    await click('#tr-next')
    const measurement = await page.locator('#tr-measurement').textContent()
    assert.ok(measurement.includes(zh ? '时间差（当前 − 参考）：100 ms' : 'Signed elapsed (current − reference): 100 ms'))
    assert.ok(measurement.includes('9007199254740993'))
    assert.ok(measurement.includes('temperature.c (°C)'))
    assert.equal(await page.locator('#tr-plot svg').count(), 2)
    assert.ok(await page.locator('#telemetry-review-dialog').evaluate(el => el.scrollWidth <= el.clientWidth))
    await page.locator('#tr-start').fill('9')
    await page.locator('#tr-end').fill('2')
    await click('#tr-window')
    await wait(zh ? '起始时间不能晚于结束时间' : 'Window start must not exceed end')
    await click('#tr-reset')
    assert.equal(await page.locator('#tr-start').inputValue(), '9007199254740993')
    await page.keyboard.press('Escape')
    await page.locator(replay + ':focus').waitFor()
  }
  await page.setViewportSize({ width: 1360, height: 890 })
  await click('#section-activity')
  await wait('Latest Receipt')
  await click('#section-control')
  const started = performance.now()
  await click('.operator-next-action')
  await click('.console-check > summary')
  await wait('Expected timeout and repeated nonce rejection confirmed.')
  await page.locator('[data-refresh]:enabled').first().waitFor()
  const elapsedMs = Math.round(performance.now() - started)
  const simulator = page.frameLocator('#robot-console-simulator')
  await simulator.locator('#e1').click()
  await page.waitForFunction(() => document.getElementById('simulation-target')?.textContent === 'Noetix E1')
  assert.equal(await page.locator('#workspace-robot').inputValue(), 'workspace')
  const stickColor = () => simulator.locator('.side').first().evaluate(el => getComputedStyle(el).color)
  const darkDeckLabel = await stickColor()
  await languages.selectOption('zh-Hans')
  await wait('两次仿真步进')
  await click('[data-theme-toggle]')
  await page.setViewportSize({ width: 390, height: 844 })
  await simulator.locator('html[data-theme="light"] #pause').hover()
  await simulator.locator('#stats').filter({ hasText: /帧 \d+/ }).waitFor()
  assert.equal(await stickColor(), darkDeckLabel, 'The simulator deck stays dark in both themes')
  const contrast = await simulator.locator('#pause').evaluate(button => {
    const luminance = rgb => {
      const [r, g, b] = rgb.match(/\d+/g).map(n => Number(n) / 255)
        .map(v => v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4)
      return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }
    const style = getComputedStyle(button)
    const a = luminance(style.color), b = luminance(style.backgroundColor)
    return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05)
  })
  assert.ok(contrast >= 4.5, 'Light-theme pause text must remain readable on hover')
  await fits()
  await enter('data')
  await click('[data-job] summary')
  const entry = page.locator('[data-job] [name="entry"]')
  await entry.waitFor()
  await page.locator('[data-missing-count]').filter({ hasText: /^2$/ }).waitFor()
  assert.ok(await entry.evaluate(node => node.getBoundingClientRect().bottom <= innerHeight - 64))
  await click('[data-job] [data-simulation] > summary')
  await wait('三种预期结果')
  await click('[data-hold] summary')
  await wait('影子测试通过')
  await fits()
  const picker = page.locator('#workspace-robot')
  const returnToWorkspace = async () => {
    await picker.selectOption('workspace')
    // A robot change is persisted after rendering. Reload only once that
    // navigation has committed and the book is available again.
    await page.waitForURL(url => url.searchParams.get('robot') === 'workspace')
    await page.locator('.app-shell[data-robot-context="workspace"][data-snapshot-state="ready"] [data-job]').waitFor()
  }
  await picker.selectOption('g1-simulation')
  await wait('此 RoboBook 暂无 G1 实验')
  assert.equal(await page.locator('.review-panel').count(), 0)
  await click('#section-replay')
  assert.equal(await page.locator('#lw-show-recordings').isHidden(), true)
  await returnToWorkspace()
  await languages.selectOption('en-US')
  await page.reload({ waitUntil: 'domcontentloaded' })
  await wait('Continue comparison')
  assert.equal(await page.locator('#saved-work h2').textContent(), plan.name)
  await click('.resume-action')
  await page.locator('[data-job][open]').waitFor()
  assert.equal(await page.locator('[data-active-plan]').inputValue(), plan.name)
  assert.deepEqual(await page.locator('[data-choose-ref]').evaluateAll(
    nodes => nodes.map(node => node.dataset.chooseRef)), ['t2', 't3'])
  await fits()
  // Keep an unfinished observation across navigation and a canceled robot switch.
  await click('[data-choose-ref="t2"]')
  const minutes = page.locator('[data-job] [name="minutes"]')
  await minutes.fill('1.75')
  await enter('operate')
  await click('.resume-action')
  await minutes.waitFor()
  assert.equal(await entry.inputValue(), 'ref:t2')
  assert.equal(await minutes.inputValue(), '1.75')
  const switchWithDraft = async discard => {
    await picker.selectOption('g1-simulation')
    const dialog = page.locator('[data-discard-dialog][open]')
    assert.match(await dialog.innerText(), /Discard unsaved comparison entries/)
    assert.ok(await dialog.locator('[data-keep]').evaluate(el => el === document.activeElement))
    if (discard) await click('[data-discard]')
    else await page.keyboard.press('Escape')
    await dialog.waitFor({ state: 'detached' })
  }
  await switchWithDraft(false)
  assert.equal(await picker.inputValue(), 'workspace')
  assert.equal(await minutes.inputValue(), '1.75')
  await switchWithDraft(true)
  await wait('No G1 experiments in this RoboBook')
  await returnToWorkspace()
  saved = 6
  await page.reload({ waitUntil: 'domcontentloaded' })
  await wait('View completed comparison')
  await click('.resume-action')
  const comparison = page.locator('[data-plan-results][open] .review-scroll')
  await comparison.waitFor()
  assert.deepEqual(await comparison.getByRole('row').filter({ hasText: 'Minutes per completion' })
    .getByRole('cell').allTextContents(), ['2.5', '2.5'])
  assert.ok(await comparison.evaluate(el => el.scrollWidth <= el.clientWidth), 'Both costs must fit the phone')
  saved = 0
  await page.reload({ waitUntil: 'domcontentloaded' })
  await wait('This saved view is no longer in this RoboBook.')
  await click('.resume-action')
  await page.locator('[data-job] summary').first().waitFor()
  assert.equal(await page.locator('[data-job][open]').count(), 0)
  saved = 4
  await enter('tasks')
  await click('#section-history')
  await enter('diagnostics')
  await click('#section-readiness')
  await page.getByRole('button', { name: 'Inspect connection', exact: true }).first().click()
  await page.locator('#section-connection[aria-selected=true]').waitFor()
  await click('.inspection-back')
  await page.locator('#section-readiness[aria-selected=true]').waitFor()
  await enter('operate')
  for (const [mode, text] of [['stale', 'No fresh telemetry'], ['missing', 'Workspace unavailable'],
    ['example', 'Open Vectie T1 simulator'], ['uncertain', 'Review attempt']]) {
    scenario = mode
    await page.reload({ waitUntil: 'domcontentloaded' })
    await wait(text)
    assert.equal(await page.locator('.operator-next-action.is-danger').count(), 0)
  }
  for (const [width, height] of [[1280,720],[390,844]]) {
    await page.setViewportSize({ width, height })
    await inView('.operator-next-action')
    await inView('.header-action.emergency')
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
  await cards.nth(3).waitFor()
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
  await click('.history-jump')
  await page.locator('.attempt-detail').waitFor()
  assert.equal(await cards.count(), 1)
  assert.equal(await cards.getByText('receipt-1', { exact: true }).count(), 1)
  await click('.history-clear')
  await cards.nth(3).waitFor()
  assert.equal(await cards.count(), 4)
  await enter('operate')
  scenario = 'missing'
  await click('.cockpit-global-actions [aria-label="Refresh evidence"]')
  await wait('Workspace unavailable')
  await wait('Last known unresolved attempts')
  assert.equal(await page.locator('.attempt-overview .attempt-receipt').textContent(), 'receipt-1')
  assert.equal(await page.locator('.attempt-overview').getByText('receipt-latest').count(), 0)
  scenario = 'undated'
  await page.reload({ waitUntil: 'domcontentloaded' })
  await enter('tasks')
  await click('#section-history')
  await wait('Unknown capture time')
  await click('.history-undated summary')
  await wait('receipt-failed')
  assert.equal(await cards.count(), 1)
  scenario = 'scale'
  await page.reload({ waitUntil: 'domcontentloaded' })
  await enter('tasks')
  await click('#section-history')
  await page.locator('.history-more').waitFor()
  assert.equal(await cards.count(), 10)
  await click('.history-more')
  await cards.nth(19).waitFor()
  assert.equal(await cards.count(), 20)
  await page.locator('.history-filter input').fill('receipt-0')
  await wait('receipt-0')
  assert.equal(await cards.count(), 1)
  await fits()

  // Both pending rows share their task and snapshot. Follow the receipt
  // through a language change and two keyboard returns to the original view.
  scenario = 'shared-id'
  await page.reload({ waitUntil: 'domcontentloaded' })
  await wait('Review attempts')
  await page.locator('.operator-next-action').press('Enter')
  await cards.nth(1).waitFor()
  assert.equal(await cards.count(), 2)
  assert.equal(await page.locator('.attempt-detail').count(), 0)
  const conflict = cards.filter({ hasText: 'receipt-2' }).locator('.attempt-link')
  await conflict.press('Enter')
  await page.locator('.attempt-detail:focus').waitFor()
  const detail = page.locator('.attempt-detail')
  assert.equal(await detail.locator('.attempt-receipt').textContent(), 'receipt-2')
  assert.equal(await detail.locator('.attempt-feedback').textContent(), 'Conflicting evidence')
  assert.equal(await detail.getByText('bridge-2', { exact: true }).count(), 1)
  await languages.selectOption('zh-Hans')
  await wait('返回')
  assert.equal(await detail.locator('.attempt-receipt').textContent(), 'receipt-2')
  await page.locator('.inspection-back').press('Enter')
  await conflict.waitFor()
  assert.equal(await conflict.evaluate(el => el === document.activeElement), true)
  assert.equal(await cards.count(), 2)
  await page.locator('.inspection-back').press('Enter')
  await page.locator('.operator-next-action:focus').waitFor()
  await languages.selectOption('en-US')

  scenario = 'long-name'
  await page.reload({ waitUntil: 'domcontentloaded' })
  await wait('Open Vectie T1 simulator')
  await wait('Continue comparison')
  await checkOverview('.resume-action')
  assert.deepEqual(errors, [])
  assert.deepEqual(writes, [])
  assert.deepEqual(external, [])
  console.log(JSON.stringify({ objects, elapsedMs, cockpitClicks: 2, writes, external, errors }))
} finally {
  await browser.close()
}
