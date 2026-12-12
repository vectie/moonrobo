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

function renderWorkload(body, groups, simulated) {
  const doc = body.ownerDocument
  body.replaceChildren()
  function summary(rows) {
    for (const [source, group] of Object.entries(rows)) {
      const row = body.insertRow()
      const values = [source, group.completed + ' / ' + group.scheduled]
      if (group.missing !== undefined) values.push(group.missing)
      values.push(group.minutes, group.interventions)
      if (group.minutes_per_completion !== undefined) values.push(group.minutes_per_completion)
      for (const value of values) {
        row.insertCell().textContent = value ?? '—'
      }
      const cell = row.insertCell()
      const failures = Object.entries(group.failures)
      if (!failures.length) cell.textContent = '—'
      for (const [key, count] of failures) {
        const label = doc.createElement('span')
        label.textContent = stages[key]
        cell.append(label, ' × ' + count + '  ')
      }
    }
  }
  if (simulated) summary({ 'T1 simulation': simulated })
  for (const group of groups) {
    const cell = body.insertRow().insertCell()
    cell.colSpan = group.name ? 7 : 5
    cell.setAttribute('translate', 'no')
    cell.textContent = [group.name, group.object, group.route, group.finish].filter(Boolean).join(' · ')
    summary(group.summary)
    if (group.missing?.length) {
      const row = body.insertRow()
      row.insertCell().textContent = 'Missing reports'
      const refs = row.insertCell()
      refs.colSpan = 6
      refs.setAttribute('translate', 'no')
      refs.textContent = group.missing.join(', ')
    }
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
function comparisonForm(form, book, render) {
  const field = key => form.elements.namedItem(key)
  const entry = field('entry')
  let staged = null
  const selected = () => entry.value.startsWith('ref:') ? entry.value.slice(4) : ''
  const names = fields => Object.fromEntries(fields.map(key => [key, field(key).value.trim()]))
  const planKeys = ['plan', ...referenceFields], observedKeys = ['source', 'reference', 'stage', 'minutes', 'interventions']
  function mode() {
    const planning = entry.value === 'plan'
    const reference = selected()
    const assignment = book.assignments.get(reference)
    for (const k of [...planKeys, ...observedKeys, ...conditions]) {
      const input = field(k)
      const hidden = planKeys.includes(k) ? !planning : observedKeys.includes(k) && planning
      input.parentElement.hidden = hidden
      input.disabled = hidden || (!!assignment && [...attemptFields, 'source'].includes(k))
    }
    if (assignment) {
      field('reference').value = reference
      for (const key of [...conditions, 'source']) field(key).value = assignment[key]
    }
    form.querySelector('[data-plan-hint]').hidden = !planning
    form.querySelector('[type=submit]').textContent = planning ? 'Add plan' : 'Add attempt'
  }
  entry.onchange = () => {
    field('reference').value = ''
    mode()
  }
  form.onsubmit = event => {
    event.preventDefault()
    if (entry.value === 'plan') {
      const attempts = referenceFields.flatMap((key, index) => {
        const text = field(key).value.trim()
        if (!text) return []
        return text.split(/[,，]/).map(ref => ({ reference: ref.trim(), source: sources[index] }))
      })
      book.plan({ name: field('plan').value.trim(), ...names(conditions), attempts })
    } else {
      const failure_stage = field('stage').value
      const added = book.add({
        ...names(attemptFields), source: field('source').value, failure_stage, completed: !failure_stage,
        minutes: field('minutes').valueAsNumber, interventions: field('interventions').valueAsNumber,
      }, !!selected())
      if (added) {
        field('reference').value = ''
        field('minutes').value = ''
        field('interventions').value = ''
      }
    }
    render()
  }
  return (reviews) => {
    const previous = entry.value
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
    if (entry.selectedIndex === -1) {
      entry.value = ''
      field('reference').value = ''
    }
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

export function reviewPanels(app, hostUrl, fetchImpl = fetch) {
  const doc = app.ownerDocument
  const book = attemptBook(hostUrl, fetchImpl)
  let updateCurrent
  const mounted = new WeakSet()
  const attach = (selector, mount) => {
    const slot = app.querySelector(selector)
    if (slot && !mounted.has(slot)) { mounted.add(slot); mount(slot) }
  }
  function mount(slot) {
    slot.innerHTML = `<section class="panel review-panel">
      <div class="panel-heading"><h2>Review outcomes</h2></div>
      <div class="panel-body">
        <details data-job><summary>T1 · Pick, carry and place</summary>
          <p>Tabletop simulation. The same closing command tests two object positions. A stopped hand can still hold a load.</p>
          <p data-result role="status"></p>
          <div class="review-scroll"><table><thead><tr><th>Scenario</th><th>Object X (µm)</th><th>Lift (µm)</th><th>Final support</th><th>Outcome</th></tr></thead>
          <tbody data-objects></tbody></table></div>
          <button type="button" data-replay>Repeat simulation</button>
          <p>Include setup and recovery in active minutes. Compare attempts only under matching conditions.</p>
          <div class="review-scroll"><table><thead><tr><th>Source</th><th>Completed / recorded</th><th>Active minutes</th><th>Interventions</th><th>Failures by stage</th></tr></thead>
          <tbody data-workload></tbody></table></div>
          <p>Missing measurements are shown as a dash.</p>
          <section data-planned hidden>
            <h3>Planned comparisons</h3>
            <div class="review-scroll"><table><thead><tr><th>Source</th><th>Completed / scheduled</th><th>Missing reports</th><th>Active minutes</th><th>Interventions</th><th>Minutes per completion</th><th>Failures by stage</th></tr></thead>
            <tbody data-plans></tbody></table></div>
            <p>Minutes per completion include all attempts and require every report and at least one completion.</p>
          </section>
          <details data-attempts hidden><summary>Attempt reference</summary>
            <div class="review-scroll"><table><thead><tr><th>Attempt reference</th><th>Object</th><th>Route</th><th>Finish condition</th><th>Plan name</th><th>Source</th><th>Outcome</th><th>Active minutes</th><th>Interventions</th></tr></thead>
            <tbody data-rows></tbody></table></div>
          </details>
          <form><fieldset><legend>Record an observed comparison</legend>
          <label>Entry<select name="entry"><option value="">Unplanned observation</option><option value="plan">Plan a comparison</option></select></label>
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
          </fieldset></form>
          <p data-book role="status"></p>
          <button type="button" data-undo>Undo last entry</button>
          <button type="button" data-save-attempts disabled>Save attempts to RoboBook</button>
          <button type="button" data-load-attempts>Refresh attempts</button>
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
    let jobs, report
    const updateForm = comparisonForm(form, book, render)
    function controls() {
      el('book').textContent = book.message()
      form.querySelector('fieldset').disabled = book.busy || !!book.planDraft
      el('undo').disabled = book.busy || !(book.drafts || book.planDraft)
      el('save-attempts').disabled = el('undo').disabled
      el('save-attempts').textContent = book.planDraft ? 'Save plan to RoboBook' : 'Save attempts to RoboBook'
      el('load-attempts').disabled = book.busy
    }
    function render() {
      const observations = book.rows()
      report = jobReview(jobs, observations, book.plans)
      if (book.planDraft) report.draft_plan = book.planDraft
      if (book.drafts) report.draft_references = observations.slice(-book.drafts).map(row => row.reference)
      el('result').textContent = report.passed ? 'All three expected outcomes and stops reproduced.' : 'Unexpected outcome. Review the recorded steps.'
      renderObjectTrace(el('objects'), report.attempts.slice(0, jobs.length))
      renderWorkload(el('workload'), report.comparisons, report.summary['T1 simulation'])
      el('planned').hidden = !report.plans.length
      renderWorkload(el('plans'), report.plans)
      updateForm(report.plans)
      el('attempts').hidden = !observations.length
      if (el('attempts').open) renderAttempts(el('rows'), book)
      controls()
    }
    el('attempts').addEventListener('toggle', () => {
      if (el('attempts').open) renderAttempts(el('rows'), book)
      else el('rows').replaceChildren()
    })
    async function sync(write) {
      const done = book.sync(write)
      if (report) controls()
      else render()
      await done
      updateCurrent()
    }
    el('job').addEventListener('toggle', () => {
      if (jobs || !el('job').open) return
      updateCurrent = render
      jobs = JSON.parse(app.simulateJobs())
      if (book.busy) render()
      else void sync(false)
    })
    el('save-attempts').onclick = () => sync(true)
    el('load-attempts').onclick = () => sync(false)
    el('replay').onclick = () => { jobs = JSON.parse(app.simulateJobs()); render() }
    el('export').onclick = () => downloadEvidence(doc, 't1-jobs.json', report)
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
  }
  return { attach, mount }
}
