import { downloadEvidence } from './evidence-export.js'
import { assignments, attemptBook, attemptFields, conditions, sources } from './job-observations.js'

// "scheduled" is the recorded count in v1 exports. A saved plan supplies a
// real denominator, independent of the number of observations received.
export function jobSummary(rows) {
  const counts = new Map()
  for (const row of rows) {
    const group = counts.get(row.source) ?? { scheduled: 0, completed: 0, minutes: 0, interventions: 0, failures: {} }
    group.scheduled++
    if (row.completed) group.completed++
    else group.failures[row.failure_stage] = (group.failures[row.failure_stage] || 0) + 1
    for (const key of ['minutes', 'interventions']) {
      const value = row[key]
      if (value == null || group[key] == null) group[key] = null
      else if (!Number.isFinite(value) || value < 0 || (key === 'interventions' && !Number.isInteger(value))) throw new Error('Invalid workload')
      else group[key] += value
    }
    counts.set(row.source, group)
  }
  return Object.fromEntries(counts)
}

function planReview(plan, recorded) {
  const rows = [], missing = [], scheduled = new Map()
  for (const attempt of plan.attempts) {
    const { reference, source } = attempt
    const row = recorded.get(reference)
    scheduled.set(source, (scheduled.get(source) ?? 0) + 1)
    if (!row) missing.push(reference)
    else rows.push(row)
  }
  const totals = jobSummary(rows)
  const summary = {}
  for (const [source, count] of scheduled) {
    const group = totals[source] ?? { scheduled: 0, completed: 0, minutes: null, interventions: null, failures: {} }
    summary[source] = {
      ...group, scheduled: count, recorded: group.scheduled, missing: count - group.scheduled,
      minutes_per_completion: missing.length || !group.completed || group.minutes == null ? null : group.minutes / group.completed,
    }
  }
  return { ...plan, missing, summary }
}

export function jobReview(jobs, observations, plans = []) {
  const expected = [['complete', ''], ['missed-grasp', 'pick'], ['interrupted', 'carry']]
  const simulated = jobs.map(job => {
    const trace = job.object_trace
    const known = trace?.length >= 4 && trace.length === job.observations?.length &&
      trace.every(o => o && Number.isFinite(o.x_um) && Number.isFinite(o.y_um) && Number.isFinite(o.z_um) &&
        typeof o.supported === 'boolean' && typeof o.contact === 'boolean')
    const result = known ? job : { ...job, completed: false, failure_stage: 'unknown', stopped: false }
    return { ...result, source: 'T1 simulation' }
  })
  const passed = simulated.length === expected.length && expected.every(([scenario, stage], index) => {
    const job = simulated[index]
    return job.scenario === scenario && job.failure_stage === stage && job.completed === !stage && job.stopped
  })
  const attempts = [...simulated, ...observations]
  // Keep the v1 workload totals in exports. Only display platform comparisons
  // within groups that share the same object, journey and completion criterion.
  const groups = new Map(), assigned = assignments(plans), recorded = new Map()
  for (const row of observations) {
    const plan = assigned.get(row.reference)
    if (plan) {
      if (recorded.has(row.reference) || row.source !== plan.source || conditions.some(k => row[k] !== plan[k])) {
        throw new Error('Observation conflicts with plan')
      }
      recorded.set(row.reference, row)
      continue
    }
    const { object, route, finish } = row
    const key = JSON.stringify([object, route, finish])
    if (!groups.has(key)) groups.set(key, { object, route, finish, rows: [] })
    groups.get(key).rows.push(row)
  }
  const comparisons = Array.from(groups.values(), ({ object, route, finish, rows }) => ({
    object, route, finish, references: rows.map(row => row.reference), summary: jobSummary(rows),
  }))
  return { format: 'moonrobo.job-review.v1', task: 'pick-carry-place', passed, expected,
    attempts, summary: jobSummary(attempts), comparisons, plans: plans.map(plan => planReview(plan, recorded)) }
}

const outcomes = {
  '': 'Completed', pick: 'Pick failed', carry: 'Carry interrupted', place: 'Place failed',
  stop: 'Stop failed', unstarted: 'Did not start', unknown: 'Object unobserved',
}
const stages = { ...outcomes, pick: 'Pick', carry: 'Carry', place: 'Place', stop: 'Stop' }

function renderObjectTrace(body, attempts) {
  const names = { complete: 'In reach', 'missed-grasp': 'Out of reach', interrupted: 'Interrupted' }
  body.replaceChildren()
  for (const job of attempts) {
    const row = body.insertRow()
    row.insertCell().textContent = names[job.scenario]
    if (job.failure_stage === 'unknown') {
      const cell = row.insertCell()
      cell.colSpan = 4
      cell.textContent = 'Object unobserved'
      continue
    }
    const trace = job.object_trace
    const end = trace.at(-1)
    row.insertCell().textContent = trace[0].x_um + ' → ' + end.x_um
    row.insertCell().textContent = Math.max(...trace.map(o => o.z_um))
    row.insertCell().textContent = end.supported ? 'Table' : end.contact ? 'Gripper' : 'Object unobserved'
    row.insertCell().textContent = job.recovery_required ? 'Recovery required' : outcomes[job.failure_stage]
  }
}

function renderFailures(cell, failures) {
  const entries = Object.entries(failures)
  if (!entries.length) cell.textContent = '—'
  for (const [key, count] of entries) {
    const label = cell.ownerDocument.createElement('span')
    label.textContent = stages[key]
    if (cell.hasChildNodes()) cell.append(cell.ownerDocument.createElement('br'))
    cell.append(label, ' × ' + count)
  }
}

// A plan compares at most three sources. Keep them side by side even on a
// phone so the cost per completion stays visible alongside the other totals.
function renderPlan(body, plan) {
  body.replaceChildren()
  body.closest('table').caption.textContent = [plan.name, plan.object, plan.route, plan.finish].join(' · ')
  function header(row, text, scope) {
    const th = body.ownerDocument.createElement('th')
    th.scope = scope
    th.textContent = text
    row.append(th)
  }
  function metric(text) {
    const row = body.insertRow()
    header(row, text, 'row')
    return row
  }
  const sources = body.insertRow()
  header(sources, 'Source', 'col')
  const completed = metric('Completed / scheduled')
  const missing = metric('Missing reports')
  const minutes = metric('Active minutes')
  const interventions = metric('Interventions')
  const cost = metric('Minutes per completion')
  const failures = metric('Failures by stage')
  const unreported = new Set(plan.missing)
  for (const [source, group] of Object.entries(plan.summary)) {
    header(sources, source, 'col')
    completed.insertCell().textContent = group.completed + ' / ' + group.scheduled
    const pending = missing.insertCell()
    pending.textContent = group.missing
    if (group.missing) {
      const refs = plan.attempts.filter(a => a.source === source && unreported.has(a.reference))
      pending.setAttribute('translate', 'no')
      pending.append(' (' + refs.map(a => a.reference).join(', ') + ')')
    }
    minutes.insertCell().textContent = group.minutes ?? '—'
    interventions.insertCell().textContent = group.interventions ?? '—'
    cost.insertCell().textContent = group.minutes_per_completion ?? '—'
    renderFailures(failures.insertCell(), group.failures)
  }
}

function renderWorkload(body, groups, simulated) {
  body.replaceChildren()
  function summary(rows) {
    for (const [source, group] of Object.entries(rows)) {
      const row = body.insertRow()
      const values = [source, group.completed + ' / ' + group.scheduled, group.minutes, group.interventions]
      for (const value of values) {
        row.insertCell().textContent = value ?? '—'
      }
      renderFailures(row.insertCell(), group.failures)
    }
  }
  if (simulated) summary({ 'T1 simulation': simulated })
  for (const group of groups) {
    const cell = body.insertRow().insertCell()
    cell.colSpan = 5
    cell.setAttribute('translate', 'no')
    cell.textContent = [group.object, group.route, group.finish].join(' · ')
    summary(group.summary)
  }
}

function renderAttempts(body, book) {
  const doc = body.ownerDocument
  const observations = book.rows()
  body.replaceChildren()
  for (const [i, attempt] of observations.entries()) {
    const tr = body.insertRow()
    for (const key of attemptFields) {
      const cell = tr.insertCell()
      if (key === 'reference' && i >= observations.length - book.drafts) {
        const label = doc.createElement('span')
        label.textContent = 'Unsaved'
        cell.append(label, ' ')
      }
      const raw = doc.createElement('span')
      raw.setAttribute('translate', 'no')
      raw.textContent = attempt[key]
      cell.append(raw)
    }
    const plan = tr.insertCell()
    plan.setAttribute('translate', 'no')
    plan.textContent = book.assignments.get(attempt.reference)?.name ?? '—'
    tr.insertCell().textContent = attempt.source
    tr.insertCell().textContent = outcomes[attempt.failure_stage]
    tr.insertCell().textContent = attempt.minutes
    tr.insertCell().textContent = attempt.interventions
  }
}

const referenceFields = ['manualRefs', 'simplerRefs', 't1Refs']

// A planned observation gets its identity and conditions from one saved
// reference. Keep user labels separate from the translated form controls.
function comparisonForm(form, view, render, choosePlan) {
  const { book } = view
  const field = key => form.elements.namedItem(key)
  const entry = field('entry')
  let staged = null
  const selected = () => entry.value.startsWith('ref:') ? entry.value.slice(4) : ''
  const names = fields => Object.fromEntries(fields.map(key => [key, field(key).value.trim()]))
  const planKeys = ['plan', ...referenceFields], observedKeys = ['source', 'reference', 'stage', 'minutes', 'interventions']
  function mode() {
    const choosing = entry.value === 'choose'
    const planning = entry.value === 'plan'
    const reference = selected()
    const assignment = book.assignments.get(reference)
    for (const k of [...planKeys, ...observedKeys, ...conditions]) {
      const input = field(k)
      const hidden = choosing || (planKeys.includes(k) ? !planning : observedKeys.includes(k) && planning)
      const bound = !!assignment && [...attemptFields, 'source'].includes(k)
      input.parentElement.hidden = hidden || bound
      input.disabled = hidden || bound
    }
    if (assignment) {
      field('reference').value = reference
      for (const key of [...conditions, 'source']) field(key).value = assignment[key]
    }
    form.querySelector('[data-assigned]').hidden = !assignment
    form.querySelector('[data-assigned-source]').textContent = assignment?.source ?? ''
    form.querySelector('[data-assigned-conditions]').textContent = assignment ? conditions.map(k => assignment[k]).join(' · ') : ''
    form.querySelector('[data-plan-hint]').hidden = !planning
    form.querySelector('[data-effort]').hidden = planning || choosing
    form.querySelector('[type=submit]').hidden = choosing
    form.querySelector('[type=submit]').textContent = planning ? 'Add plan' : 'Add attempt'
  }
  function rememberInput() {
    view.input = Object.fromEntries(Array.from(form.elements).filter(el => el.name).map(el => [el.name, el.value]))
  }
  form.addEventListener('input', event => {
    if (event.target !== entry) rememberInput()
  })
  entry.onchange = () => {
    if (view.input && view.input.entry !== entry.value) {
      const question = form.querySelector('[data-change-entry]').textContent
      if (!form.ownerDocument.defaultView.confirm(question)) {
        entry.value = view.input.entry
        return false
      }
      view.input = null
      const next = entry.value
      form.reset()
      entry.value = next
    }
    field('reference').value = ''
    mode()
    const plan = book.assignments.get(selected())
    if (plan) choosePlan(plan.name)
    return true
  }
  form.onsubmit = event => {
    event.preventDefault()
    if (entry.value === 'choose') return
    const before = book.drafts + Number(!!book.planDraft)
    if (entry.value === 'plan') {
      const attempts = referenceFields.flatMap((key, index) => {
        const text = field(key).value.trim()
        if (!text) return []
        return text.split(/[,，]/).map(ref => ({ reference: ref.trim(), source: sources[index] }))
      })
      if (book.plan({ name: field('plan').value.trim(), ...names(conditions), attempts })) view.input = null
    } else {
      const failure_stage = field('stage').value
      const added = book.add({
        ...names(attemptFields), source: field('source').value, failure_stage, completed: !failure_stage,
        minutes: field('minutes').valueAsNumber, interventions: field('interventions').valueAsNumber,
      }, !!selected())
      if (added) {
        view.input = null
        field('reference').value = ''
        field('stage').value = ''
        field('minutes').value = ''
        field('interventions').value = ''
      }
    }
    render()
    if (book.drafts + Number(!!book.planDraft) > before) form.closest('[data-job]').querySelector('[data-book]').focus()
  }
  return (reviews) => {
    const previous = view.input?.entry ?? entry.value
    entry.querySelectorAll('optgroup').forEach(node => node.remove())
    for (const plan of reviews) {
      if (!plan.missing.length) continue
      const group = form.ownerDocument.createElement('optgroup')
      group.setAttribute('translate', 'no')
      group.label = plan.name
      for (const ref of plan.missing) {
        const option = form.ownerDocument.createElement('option')
        option.value = 'ref:' + ref
        option.textContent = ref
        group.append(option)
      }
      entry.append(group)
    }
    entry.value = previous
    if (view.input) {
      for (const [key, value] of Object.entries(view.input)) field(key).value = value
    }
    if (entry.selectedIndex === -1) {
      entry.value = previous.startsWith('ref:') ? 'choose' : ''
      field('reference').value = ''
    }
    if (entry.value === 'choose' && !reviews.some(p => p.name === view.active && p.missing.length)) entry.value = ''
    if (book.planDraft) {
      const plan = book.planDraft
      entry.value = 'plan'
      field('plan').value = plan.name
      for (const key of conditions) field(key).value = plan[key]
      referenceFields.forEach((key, i) => {
        field(key).value = plan.attempts.filter(a => a.source === sources[i]).map(a => a.reference).join(', ')
      })
    } else if (staged && book.plans.some(plan => plan.name === staged.name)) {
      form.reset()
    }
    staged = book.planDraft
    mode()
  }
}

// The shell owns the book/robot scope and stores only the saved plan name.
// A staged observation never changes the count offered on Operate.
function savedComparison(view) {
  const { book, active: name, read } = view
  if (!name || read === 'idle') return null
  const plan = book.plans.find(p => p.name === name)
  if (read !== 'ready' || !plan) return { name, status: read === 'ready' ? 'missing' : 'error' }
  const saved = book.savedReferences
  const scheduled = plan.attempts.length
  const recorded = plan.attempts.filter(a => saved.has(a.reference)).length
  return { name, status: 'ready', scheduled, recorded, missing: scheduled - recorded, complete: recorded === scheduled }
}

export function reviewPanels(app, hostUrl, fetchImpl = fetch, { remember, changed } = {}) {
  const doc = app.ownerDocument
  const fresh = () => ({ book: attemptBook(hostUrl, fetchImpl), active: '', read: 'idle', pending: null, input: null })
  let view = fresh(), current = null
  function choosePlan(name) {
    view.active = name
    const summary = savedComparison(view)
    if (summary?.status === 'ready') remember?.(name)
    changed?.(summary)
    current?.showCoverage()
  }
  function sync(write = false) {
    if (view.pending) return view.pending
    const target = view
    const { book } = target
    const newPlan = book.planDraft?.name
    target.pending = book.sync(write).then(success => {
      if (target !== view) return null
      target.pending = null
      target.read = success ? 'ready' : 'error'
      if (success && newPlan && !book.planDraft) {
        target.active = newPlan
        remember?.(newPlan)
      } else if (success && !target.active && book.plans.length === 1 && current?.opened()) {
        target.active = book.plans[0].name
        remember?.(target.active)
      }
      current?.render()
      const summary = savedComparison(target)
      if (summary) changed?.(summary)
      return summary
    })
    current?.controls()
    return target.pending
  }
  async function restore(name) {
    if (!name) return null
    view.active = name
    return sync()
  }
  function openPlan(name) {
    view.active = name
    view.queued = true
    view.showMissing = true
    if (current?.slot.isConnected) current.open()
  }
  function hasDraft() {
    return !!(view.input || view.book.drafts || view.book.planDraft)
  }
  function reset() {
    view = fresh()
    if (current?.slot.isConnected) mount(current.slot)
    else current = null
  }
  const mounted = new WeakSet()
  const attach = (selector, mount) => {
    const slot = app.querySelector(selector)
    if (slot && !mounted.has(slot)) { mounted.add(slot); mount(slot) }
  }
  function mount(slot) {
    const { book } = view
    slot.innerHTML = `<section class="panel review-panel">
      <div class="panel-heading"><h2>Review outcomes</h2></div>
      <div class="panel-body">
        <details data-job class="t1-work"><summary>T1 · Pick, carry and place</summary>
          <p data-unavailable role="status" hidden>Saved comparison unavailable. Choose another plan or refresh.</p>
          <section data-planned hidden>
            <label><span>Planned comparisons</span><select data-active-plan></select></label>
            <div data-coverage hidden>
              <span><span>Reports saved</span> <strong data-saved-count></strong></span>
              <span data-missing-label><span>Missing reports</span> <strong data-missing-count></strong></span>
              <span data-complete>All reports saved</span>
            </div>
            <div data-missing-refs></div>
          </section>
          <div data-actions>
            <p data-book role="status" tabindex="-1"></p>
            <button type="button" data-save-attempts disabled>Save attempts to RoboBook</button>
            <button type="button" data-undo disabled>Undo last entry</button>
            <button type="button" data-load-attempts>Refresh attempts</button>
          </div>
          <form><fieldset><legend>Record an observed comparison</legend>
          <label>Entry<select name="entry"><option value="">Unplanned observation</option><option value="plan">Plan a comparison</option><option value="choose" disabled hidden>Choose a missing report</option></select></label>
          <span data-change-entry hidden>Discard the unfinished entry and switch reports?</span>
          <div data-assigned hidden><strong data-assigned-source></strong> <span data-assigned-conditions translate="no"></span></div>
          <label>Plan name<input name="plan" maxlength="180" required pattern=".*\\S.*"></label>
          <label>Object<input name="object" required maxlength="180" pattern=".*\\S.*"></label>
          <label>Route<input name="route" required maxlength="180" pattern=".*\\S.*"></label>
          <label>Finish condition<input name="finish" required maxlength="180" pattern=".*\\S.*"></label>
          <p data-plan-hint>Separate references with commas. Leave unused sources blank.</p>
          <label>Manual references<input name="manualRefs"></label>
          <label>Simpler platform references<input name="simplerRefs"></label>
          <label>Physical T1 references<input name="t1Refs"></label>
          <label>Source<select name="source"><option value="Manual">Manual</option><option value="Simpler platform">Simpler platform</option><option value="Physical T1">Physical T1</option></select></label>
          <label>Outcome<select name="stage"><option value="">Completed</option><option value="pick">Pick failed</option><option value="carry">Carry interrupted</option><option value="place">Place failed</option><option value="stop">Stop failed</option><option value="unstarted">Did not start</option></select></label>
          <label>Active minutes<input name="minutes" type="number" min="0" step="any" required></label>
          <label>Interventions<input name="interventions" type="number" min="0" max="2147483647" step="1" required></label>
          <label>Attempt reference<input name="reference" required maxlength="180" pattern=".*\\S.*"></label>
          <button type="submit">Add attempt</button>
          <p data-effort>Include setup and recovery in active minutes. Compare attempts only under matching conditions.</p>
          </fieldset></form>
          <details data-plan-results hidden><summary>Comparison results</summary>
            <div class="review-scroll"><table><caption translate="no"></caption>
            <tbody data-plans></tbody></table></div>
            <p>Minutes per completion include all attempts and require every report and at least one completion.</p>
          </details>
          <details data-attempts hidden><summary>Attempt reference</summary>
            <div class="review-scroll"><table><thead><tr><th>Attempt reference</th><th>Object</th><th>Route</th><th>Finish condition</th><th>Plan name</th><th>Source</th><th>Outcome</th><th>Active minutes</th><th>Interventions</th></tr></thead>
            <tbody data-rows></tbody></table></div>
          </details>
          <details data-unplanned hidden><summary>Unplanned observations</summary>
            <div class="review-scroll"><table><thead><tr><th>Source</th><th>Completed / recorded</th><th>Active minutes</th><th>Interventions</th><th>Failures by stage</th></tr></thead>
            <tbody data-workload></tbody></table></div>
            <p>Missing measurements are shown as a dash.</p>
          </details>
          <details data-simulation><summary>Offline tabletop simulation</summary>
            <p>Tabletop simulation. The same closing command tests two object positions. A stopped hand can still hold a load.</p>
            <p data-result role="status"></p>
            <div class="review-scroll"><table><thead><tr><th>Scenario</th><th>Object X (µm)</th><th>Lift (µm)</th><th>Final support</th><th>Outcome</th></tr></thead>
            <tbody data-objects></tbody></table></div>
            <div class="review-scroll"><table><thead><tr><th>Source</th><th>Completed / recorded</th><th>Active minutes</th><th>Interventions</th><th>Failures by stage</th></tr></thead>
            <tbody data-simulation-workload></tbody></table></div>
            <p>Missing measurements are shown as a dash.</p>
            <button type="button" data-replay>Repeat simulation</button>
          </details>
          <button type="button" data-export>Save handoff</button>
        </details>
        <details data-hold><summary>E1 · Hold attempt · 2026-11-23</summary>
          <p>Archived records from separate runs</p>
          <dl><dt>Receive-only shadow</dt><dd data-shadow></dd><dt>Supervised physical attempt</dt><dd data-trial></dd></dl>
          <p data-boundary role="status"></p>
          <p>Owner · Controls. Reopen after offline review of the leg drift and handback evidence.</p>
          <button type="button" data-handoff disabled>Save handoff</button>
        </details>
      </div></section>`
    const el = name => slot.querySelector('[data-' + name + ']')
    const form = slot.querySelector('form')
    const entry = form.elements.namedItem('entry')
    const picker = el('active-plan')
    const results = el('plan-results')
    let jobs, report, showing = ''
    const updateForm = comparisonForm(form, view, render, choosePlan)
    function switchEntry(value) {
      if (entry.value === value) return true
      entry.value = value
      return entry.onchange()
    }
    function controls() {
      el('book').textContent = book.message()
      form.querySelector('fieldset').disabled = book.busy || !!book.planDraft
      picker.disabled = book.busy || !!book.planDraft
      for (const button of el('missing-refs').querySelectorAll('button')) button.disabled = book.busy || !!book.planDraft
      el('undo').disabled = book.busy || !(book.drafts || book.planDraft)
      el('save-attempts').disabled = el('undo').disabled
      el('job').classList.toggle('has-drafts', !!(book.drafts || book.planDraft))
      el('save-attempts').textContent = book.planDraft ? 'Save plan to RoboBook' : 'Save attempts to RoboBook'
      el('load-attempts').disabled = book.busy
    }
    function showCoverage() {
      const summary = savedComparison(view)
      const active = summary?.status === 'ready' && report?.plans.find(plan => plan.name === summary.name)
      picker.value = active ? active.name : ''
      el('unavailable').hidden = summary?.status !== 'missing'
      el('coverage').hidden = !active
      el('missing-refs').replaceChildren()
      results.hidden = !active
      if (!active) return
      el('saved-count').textContent = summary.recorded + ' / ' + summary.scheduled
      el('missing-label').hidden = summary.complete
      el('missing-count').textContent = summary.missing
      el('complete').hidden = !summary.complete
      const saved = book.savedReferences
      const missing = active.attempts.filter(a => !saved.has(a.reference))
      const available = new Set(active.missing)
      let more
      for (const [i, { reference, source }] of missing.entries()) {
        if (i === 3) {
          more = doc.createElement('details')
          const label = doc.createElement('summary')
          label.textContent = 'More missing reports'
          more.append(label)
          el('missing-refs').append(more)
        }
        const pending = !available.has(reference)
        const item = doc.createElement(pending ? 'span' : 'button')
        const id = doc.createElement('span'), label = doc.createElement('span')
        id.setAttribute('translate', 'no')
        id.textContent = reference
        label.textContent = pending ? 'Unsaved' : source
        item.append(id, label)
        if (!pending) {
          item.type = 'button'
          item.dataset.chooseRef = reference
          item.onclick = () => {
            if (switchEntry('ref:' + reference)) form.elements.namedItem('stage').focus()
          }
        }
        const list = more || el('missing-refs')
        list.append(item)
      }
      const resultView = active.name + '/' + summary.complete
      if (showing !== resultView) {
        showing = resultView
        results.open = summary.complete
        if (summary.complete) form.before(results)
        else form.after(results)
      }
      renderPlan(el('plans'), active)
    }
    picker.onchange = () => {
      const next = picker.value
      const missing = report.plans.some(plan => plan.name === next && plan.missing.length)
      if (!switchEntry(missing ? 'choose' : '')) {
        picker.value = view.active
        return
      }
      choosePlan(next)
    }
    function render() {
      const observations = book.rows()
      report = jobReview(jobs ?? [], observations, book.plans)
      if (book.planDraft) report.draft_plan = book.planDraft
      if (book.drafts) report.draft_references = observations.slice(-book.drafts).map(row => row.reference)
      el('unplanned').hidden = !report.comparisons.length
      renderWorkload(el('workload'), report.comparisons)
      el('planned').hidden = !report.plans.length
      const first = doc.createElement('option')
      first.value = ''
      first.textContent = 'Choose a comparison'
      first.disabled = true
      picker.replaceChildren(first)
      for (const plan of report.plans) {
        const option = doc.createElement('option')
        option.setAttribute('translate', 'no')
        option.textContent = option.value = plan.name
        picker.append(option)
      }
      showCoverage()
      if (view.showMissing && view.read !== 'idle') {
        view.showMissing = false
        if (!view.input && !book.planDraft && savedComparison(view)?.missing) entry.value = 'choose'
      }
      updateForm(report.plans)
      el('attempts').hidden = !observations.length
      if (el('attempts').open) renderAttempts(el('rows'), book)
      controls()
    }
    el('attempts').addEventListener('toggle', () => {
      if (el('attempts').open) renderAttempts(el('rows'), book)
      else el('rows').replaceChildren()
    })
    function open() {
      el('job').open = true
      if (view.read === 'idle') void sync()
      render()
      if (view.queued) {
        view.queued = false
        el('job').querySelector('summary').focus()
      }
    }
    el('job').addEventListener('toggle', () => {
      if (!report && el('job').open && book === view.book) open()
    })
    function simulate() {
      jobs = JSON.parse(app.simulateJobs())
      render()
      el('result').textContent = report.passed ? 'All three expected outcomes and stops reproduced.' : 'Unexpected outcome. Review the recorded steps.'
      renderObjectTrace(el('objects'), report.attempts.slice(0, jobs.length))
      renderWorkload(el('simulation-workload'), [], report.summary['T1 simulation'])
    }
    el('simulation').addEventListener('toggle', () => {
      if (!jobs && el('simulation').open) simulate()
    })
    el('save-attempts').onclick = () => sync(true)
    el('load-attempts').onclick = () => sync(false)
    el('replay').onclick = simulate
    el('export').onclick = () => {
      if (!jobs) simulate()
      downloadEvidence(doc, 't1-jobs.json', report)
    }
    el('undo').onclick = () => { book.undo(); render() }
    el('hold').addEventListener('toggle', async () => {
      if (!el('hold').open) return
      try {
        const { holdReview } = await import('./hold-review.js')
        const evidence = holdReview()
        el('shadow').textContent = evidence.shadow.active_ms + ' ms'
        el('trial').textContent = evidence.trial.wire_duration_ms + ' / ' + evidence.trial.requested_active_ms + ' ms'
        el('boundary').textContent = evidence.reproduced ? 'Shadow passed. The physical trial stopped on leg drift. Takeover remains unqualified.' : 'Archive changed. Review the original evidence.'
        el('handoff').disabled = false
        el('handoff').onclick = () => downloadEvidence(doc, 'e1-hold-review.json', evidence)
      } catch { el('boundary').textContent = 'Archive unavailable.' }
    })
    current = { slot, open, opened: () => slot.isConnected && el('job').open, showCoverage, render, controls }
    if (view.queued) open()
  }
  return { attach, mount, restore, openPlan, reset, hasDraft }
}
