import { askToDiscard } from './discard-dialog.js'
// The local value is a bookmark. All outcomes, coverage counts and actions
// are derived anew from the active book before the bookmark is offered.
const replayKeys = [
  'seed', 'trialKey', 'timeS', 'mode', 'checkpointChecksum', 'physicsChecksum',
  'clipId', 'clipTimeS', 'modelChecksum',
]

export function viewReference(value, recorded) {
  if (!recorded) return value?.kind === 'plan' && typeof value.name === 'string' && value.name.trim()
    ? { kind: 'plan', name: value.name } : null
  if (value?.kind !== 'g1' || typeof value.experimentId !== 'string' || !value.experimentId ||
      !['experiments', 'results', 'replay'].includes(value.section)) return null
  const ref = { kind: 'g1', experimentId: value.experimentId, section: value.section }
  for (const key of replayKeys) {
    if (!Object.hasOwn(value, key)) continue
    const item = value[key]
    if (typeof item !== 'string' && !Number.isFinite(item) && item !== null) return null
    ref[key] = item
  }
  return ref
}

function draw(slot, summary, recorded, open) {
  slot.replaceChildren()
  if (!summary) {
    delete slot.dataset.state
    return
  }
  const element = (tag, value, cls = '') => {
    const node = slot.ownerDocument.createElement(tag)
    node.className = cls
    if (value) node.textContent = value
    return node
  }
  const row = element('section', '', 'saved-view')
  const body = element('div')
  const title = element('h2', summary.name, 'work-title')
  title.setAttribute('translate', 'no')
  body.append(title)
  const ready = summary.status === 'ready'
  const copy = element('p', '', 'work-reason')
  let label
  if (!ready) {
    label = recorded ? 'View experiments' : 'Open library'
    copy.textContent = summary.status === 'missing'
      ? 'This saved view is no longer in this RoboBook.'
      : 'Could not check this saved view. Refresh to try again.'
  } else if (recorded) {
    label = 'Reopen experiment'
    copy.textContent = 'Recorded simulation'
  } else {
    label = summary.complete ? 'View completed comparison' : 'Continue comparison'
    copy.append(element('span', 'Missing reports'), ' · ', String(summary.missing),
      '   /   ', element('span', 'Recorded attempts'), ' · ', String(summary.recorded))
  }
  body.append(copy)
  const button = element('button', label, 'resume-action')
  button.type = 'button'
  button.onclick = open
  row.append(body, button)
  slot.dataset.state = summary.status
  slot.append(row)
}

export function workMemory(app, validateG1) {
  const win = app.ownerDocument.defaultView
  let key = '', recorded = false, slot, panels, ref, summary, generation = 0
  let checked = false, available = false
  const remember = value => {
    if (!available) return
    const bookmark = viewReference(value, recorded)
    if (!bookmark) return
    ref = bookmark
    try { win.localStorage.setItem(key, JSON.stringify(ref)) } catch { /* session only */ }
  }
  const open = () => {
    if (!available || !slot?.isConnected || !ref || !summary) return
    if (summary.status === 'ready') {
      if (recorded) {
        win.dispatchEvent(new win.CustomEvent('moonrobo:reopen-view', { detail: { ...ref } }))
        return
      }
      panels.openPlan(ref.name)
    }
    app.querySelector('[data-workspace="data"]')?.click()
    if (recorded) win.requestAnimationFrame(() => app.querySelector('#section-experiments')?.click())
  }
  function show(value) {
    summary = value
    if (available && slot?.isConnected) draw(slot, summary, recorded, open)
  }
  win.addEventListener('moonrobo:view-changed', event => {
    if (recorded && available) {
      remember(event.detail)
      // Only validate the new position if the operator returns to Overview.
      checked = false
      generation++
    }
  })
  const hooks = {
    remember(name) { remember({ kind: 'plan', name }) },
    changed(value) {
      if (!recorded && ref && ref.name === value?.name) show(value)
    },
  }
  function sync(controller) {
    panels = controller
    const shell = app.querySelector('.app-shell')
    if (!shell) return
    const { book, robotId, robotContext, snapshotState } = shell.dataset
    const isG1 = robotContext === 'g1-simulation'
    const scope = book && robotId && JSON.stringify(['moonrobo.view.v1', book, robotId])
    // A transient failure is not a switch. Hide the link while checking
    // identity, but do not discard the operator's in-memory draft.
    if (!scope || snapshotState === 'loading' || (!isG1 && snapshotState !== 'ready')) {
      if (available) {
        generation++
        show(null)
        available = checked = false
        slot = null
      }
      return
    }
    available = true
    if (scope !== key) {
      generation++
      if (key) controller.reset()
      key = scope
      recorded = isG1
      summary = ref = slot = null
      checked = false
      try { ref = viewReference(JSON.parse(win.localStorage.getItem(key)), recorded) } catch { /* no bookmark */ }
    }
    const next = shell.querySelector('#saved-work')
    if (slot !== next) {
      slot = next
      if (slot) draw(slot, summary, recorded, open)
    }
    if (!slot || !ref || checked) return
    checked = true
    const revision = ++generation
    show(null)
    const request = recorded ? validateG1(ref) : controller.restore(ref.name)
    request.then(result => {
      if (revision === generation && result && result.name === (recorded ? ref.experimentId : ref.name) && result !== summary) show(result)
    })
  }
  // Prompt before losing an unsaved comparison. Changing workspaces within
  // the same robot is safe and leaves drafts in the panel controller.
  let confirmed
  async function guardSwitch(event) {
    if (event === confirmed) return
    const picker = event.target
    const select = event.type === 'change' && picker.id === 'workspace-robot'
    if (!select && !(event.type === 'click' && picker.closest?.('.robot-context-empty button'))) return
    if (!panels?.hasDraft()) return
    const current = app.querySelector('.app-shell').dataset.robotContext
    if (select && picker.value === current) return
    const next = picker.value
    if (select) picker.value = current
    event.stopImmediatePropagation()
    if (await askToDiscard(app.ownerDocument, 'Discard unsaved comparison entries and switch robots?')) {
      if (select) picker.value = next
      confirmed = new win.Event(event.type, { bubbles: true })
      picker.dispatchEvent(confirmed)
      confirmed = null
    }
  }
  app.addEventListener('change', guardSwitch, true)
  app.addEventListener('click', guardSwitch, true)
  win.addEventListener('beforeunload', event => {
    if (panels?.hasDraft()) { event.preventDefault(); event.returnValue = true }
  })
  return { hooks, sync }
}
