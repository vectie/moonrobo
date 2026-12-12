import '/styles.css'
import { mountConsoleChecks } from './console-checks.js'
import { reviewPanels } from './evidence-review.js'
import { installInspectionFocus } from './inspection.js'
import frames from '../../examples/t1-console/r2-wire-replay.json'
import '/workspace.css'
import { installToolTabs } from './tool-tabs.js'
import '/viewer/urdf-stl-viewer.js'
import { mountDigitalTrials } from './digital-trials.js'
import { mountDesignWorkbench } from './design-workbench.js'
import { mountTelemetryReview } from './telemetry-review.js'
import { mountLearningWorkspace, validateG1View } from './learning-workspace.js'
import { workMemory } from './work-memory.js'
import { installRobotContext } from './robot-context.js'
import { mountRecordedRobot } from './recorded-robot.js'
import './learning-replay.css'
import './workbench.css'
import './replay-stage.css'
import './moonvis.css'
import './cockpit.css'
import './attempt-review.css'
import './diagnostics.css'
import './tasks.css'
import './t1-work.css'

mountTelemetryReview({
  root: document.getElementById('telemetry-review-panel'),
  dialog: document.getElementById('telemetry-review-dialog'),
  launcher: document.getElementById('telemetry-review-open'),
})

globalThis.__MOONROBO_PUBLIC_BASE = import.meta.env.BASE_URL

globalThis.__MOONROBO_HOST_URL =
  import.meta.env.VITE_MOONROBO_HOST_URL ||
  globalThis.__MOONROBO_HOST_URL ||
  (globalThis.location?.origin &&
    `${globalThis.location.origin}${import.meta.env.BASE_URL.replace(/\/$/, '')}`) ||
  'http://127.0.0.1:5290'

mountDigitalTrials({
  root: document.getElementById('digital-trials-panel'),
  dialog: document.getElementById('digital-trials-dialog'),
  launcher: document.getElementById('digital-trials-open'),
  hostUrl: globalThis.__MOONROBO_HOST_URL,
})

mountDesignWorkbench({
  root: document.getElementById('design-workbench-panel'),
  dialog: document.getElementById('design-workbench-dialog'),
  launcher: document.getElementById('design-workbench-open'),
  hostUrl: globalThis.__MOONROBO_HOST_URL,
})

const app = document.getElementById('app')
installInspectionFocus(app)

// Rabbita routes every anchor click through the SPA, including target="_blank".
// Let the web view open these two viewer links with its normal browser action.
app.addEventListener('click', event => {
  if (event.target.closest?.('.camera-viewer-links a[target="_blank"]')) event.stopPropagation()
}, true)

async function startCockpit() {
  const hostUrl = globalThis.__MOONROBO_HOST_URL
  const parking = document.getElementById('learning-workspace-parking')
  const { ready, loadRegistry } = installRobotContext({ hostUrl })
  await ready
  await import('/main.js')
  const memory = workMemory(app, view => validateG1View(view, hostUrl))
  const panels = reviewPanels(app, hostUrl, fetch, memory.hooks)
  const syncEvidence = () => {
    memory.sync(panels)
    panels.attach('#console-checks', slot => mountConsoleChecks({ app, hostUrl, frames, slot }))
    panels.attach('#evidence-review', panels.mount)
  }
  new MutationObserver(syncEvidence).observe(app, {
    childList: true, subtree: true,
    attributeFilter: ['data-book', 'data-robot-id', 'data-robot-context', 'data-snapshot-state'],
  })
  syncEvidence()
  mountLearningWorkspace({ app, parking, hostUrl })
  mountRecordedRobot({ app, parking, loadRegistry, hostUrl })
}

void startCockpit().catch(error => {
  console.error('MoonRobo cockpit startup failed', error)
  if (app.querySelector('.app-shell')) return
  app.replaceChildren(document.getElementById('cockpit-start-error').content.cloneNode(true))
  app.querySelector('button').addEventListener('click', () => location.reload())
})
installToolTabs(document)

window.addEventListener('message', event => {
  const simulator = document.getElementById('robot-console-simulator')
  if (!simulator || event.origin !== location.origin || event.source !== simulator.contentWindow) return
  const { type, height, target } = event.data || {}
  if (type === 'moonrobo:console-target' && ['vectie-t1', 'noetix-e1'].includes(target)) {
    const label = document.getElementById('simulation-target')
    if (label) label.textContent = target === 'vectie-t1' ? 'Vectie T1' : 'Noetix E1'
  }
  if (type === 'moonrobo:console-resize' && Number.isFinite(height) && height >= 1 && height <= 5000) {
    simulator.style.height = `${Math.ceil(height)}px`
  }
})

// The MoonBit tabs are rerendered; delegate keyboard and tool navigation.
document.addEventListener('keydown', (event) => {
  const tab = event.target.closest?.('.workspace-tab')
  if (!tab || !['ArrowLeft', 'ArrowRight', 'Home', 'End'].includes(event.key)) return
  const tabs = [...tab.closest('[role="tablist"]').querySelectorAll('[role="tab"]')]
  const index = tabs.indexOf(tab)
  const next = event.key === 'Home' ? 0 : event.key === 'End' ? tabs.length - 1
    : (index + (event.key === 'ArrowRight' ? 1 : -1) + tabs.length) % tabs.length
  event.preventDefault()
  const destination = tabs[next]
  destination.focus()
  destination.click()
  // Rabbita can replace the activated tab while updating its selection.
  if (!destination.isConnected && destination.id) document.getElementById(destination.id)?.focus()
})

document.addEventListener('click', (event) => {
  const trigger = event.target.closest?.('[data-open-workspace-tool]')
  if (!trigger) return
  const tool = trigger.dataset.openWorkspaceTool
  if (!['design-workbench', 'digital-trials', 'telemetry-review'].includes(tool)) return
  const dialog = document.getElementById(`${tool}-dialog`)
  if (!dialog || dialog.open) return
  dialog.addEventListener('close', () => {
    const launcher = trigger.isConnected ? trigger : app.querySelector(`[data-open-workspace-tool="${tool}"]`)
    launcher?.focus()
  }, { once: true })
  document.getElementById(`${tool}-open`)?.click()
})
