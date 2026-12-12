import { downloadEvidence } from './evidence-export.js'
import { attemptBook, attemptFields } from './job-observations.js'

// Group by evidence source, counting every scheduled attempt. Blank human
// effort is unknown. A missing observation must never make a job look cheaper.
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

export function jobReview(jobs, observations) {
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
  const groups = new Map()
  for (const row of observations) {
    const { object, route, finish } = row
    const key = JSON.stringify([object, route, finish])
    if (!groups.has(key)) groups.set(key, { object, route, finish, rows: [] })
    groups.get(key).rows.push(row)
  }
  const comparisons = Array.from(groups.values(), ({ object, route, finish, rows }) => ({
    object, route, finish, references: rows.map(row => row.reference), summary: jobSummary(rows),
  }))
  return { format: 'moonrobo.job-review.v1', task: 'pick-carry-place', passed, expected,
    attempts, summary: jobSummary(attempts), comparisons }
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

function renderWorkload(body, report) {
  const doc = body.ownerDocument
  body.replaceChildren()
  function summary(rows) {
    for (const [source, group] of Object.entries(rows)) {
      const row = body.insertRow()
      for (const value of [source, group.completed + ' / ' + group.scheduled, group.minutes, group.interventions]) {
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
  if (report.summary['T1 simulation']) summary({ 'T1 simulation': report.summary['T1 simulation'] })
  for (const group of report.comparisons) {
    const cell = body.insertRow().insertCell()
    cell.colSpan = 5
    cell.setAttribute('translate', 'no')
    cell.textContent = [group.object, group.route, group.finish].join(' · ')
    summary(group.summary)
  }
}

function renderAttempts(body, observations, drafts) {
  const doc = body.ownerDocument
  body.replaceChildren()
  for (const [i, attempt] of observations.entries()) {
    const tr = body.insertRow()
    for (const key of attemptFields) {
      const cell = tr.insertCell()
      if (key === 'reference' && i >= observations.length - drafts) {
        const label = doc.createElement('span')
        label.textContent = 'Unsaved'
        cell.append(label, ' ')
      }
      const raw = doc.createElement('span')
      raw.setAttribute('translate', 'no')
      raw.textContent = attempt[key]
      cell.append(raw)
    }
    tr.insertCell().textContent = attempt.source
    tr.insertCell().textContent = outcomes[attempt.failure_stage]
    tr.insertCell().textContent = attempt.minutes
    tr.insertCell().textContent = attempt.interventions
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
          <div class="review-scroll"><table><thead><tr><th>Source</th><th>Completed / scheduled</th><th>Active minutes</th><th>Interventions</th><th>Failures by stage</th></tr></thead>
          <tbody data-workload></tbody></table></div>
          <p>Missing measurements are shown as a dash.</p>
          <details data-attempts hidden><summary>Attempt reference</summary>
            <div class="review-scroll"><table><thead><tr><th>Attempt reference</th><th>Object</th><th>Route</th><th>Finish condition</th><th>Source</th><th>Outcome</th><th>Active minutes</th><th>Interventions</th></tr></thead>
            <tbody data-rows></tbody></table></div>
          </details>
          <form><fieldset><legend>Record an observed comparison</legend>
          <label>Object<input name="object" required maxlength="180" pattern=".*\\S.*"></label>
          <label>Route<input name="route" required maxlength="180" pattern=".*\\S.*"></label>
          <label>Finish condition<input name="finish" required maxlength="180" pattern=".*\\S.*"></label>
          <label>Source<select name="source"><option value="Manual">Manual</option><option value="Simpler platform">Simpler platform</option><option value="Physical T1">Physical T1</option></select></label>
          <label>Outcome<select name="stage"><option value="">Completed</option><option value="pick">Pick failed</option><option value="carry">Carry interrupted</option><option value="place">Place failed</option><option value="stop">Stop failed</option><option value="unstarted">Did not start</option></select></label>
          <label>Active minutes<input name="minutes" type="number" min="0" step="any" required></label>
          <label>Interventions<input name="interventions" type="number" min="0" max="2147483647" step="1" required></label>
          <label>Attempt reference<input name="reference" required maxlength="180" pattern=".*\\S.*"></label>
          <button type="submit">Add attempt</button><button type="button" data-undo>Undo last entry</button>
          </fieldset></form>
          <p data-book role="status"></p>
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
    function controls() {
      el('book').textContent = book.message()
      form.querySelector('fieldset').disabled = book.busy
      el('undo').disabled = !book.drafts
      el('save-attempts').disabled = book.busy || !book.drafts
      el('load-attempts').disabled = book.busy
    }
    function render() {
      const observations = book.rows()
      report = jobReview(jobs, observations)
      el('result').textContent = report.passed ? 'All three expected outcomes and stops reproduced.' : 'Unexpected outcome. Review the recorded steps.'
      renderObjectTrace(el('objects'), report.attempts.slice(0, jobs.length))
      renderWorkload(el('workload'), report)
      el('attempts').hidden = !observations.length
      if (el('attempts').open) renderAttempts(el('rows'), observations, book.drafts)
      controls()
    }
    el('attempts').addEventListener('toggle', () => {
      if (el('attempts').open) renderAttempts(el('rows'), book.rows(), book.drafts)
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
    form.onsubmit = event => {
      event.preventDefault()
      const field = key => form.elements.namedItem(key)
      const failure_stage = field('stage').value
      const added = book.add({
        ...Object.fromEntries(attemptFields.map(key => [key, field(key).value.trim()])),
        source: field('source').value, failure_stage, completed: !failure_stage,
        minutes: field('minutes').valueAsNumber, interventions: field('interventions').valueAsNumber,
      })
      if (added) field('reference').value = ''
      render()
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
  }
  return { attach, mount }
}
