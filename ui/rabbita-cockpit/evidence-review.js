import { downloadEvidence } from './evidence-export.js'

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
  const passed = jobs.length === expected.length && expected.every(([scenario, stage], index) => {
    const job = jobs[index]
    return job.scenario === scenario && job.failure_stage === stage && job.completed === !stage && job.stopped
  })
  const attempts = [...jobs.map(job => ({ ...job, source: 'T1 simulation' })), ...observations]
  return { format: 'moonrobo.job-review.v1', task: 'pick-carry-place', passed, expected, attempts, summary: jobSummary(attempts) }
}

export function reviewPanels(app) {
  const doc = app.ownerDocument
  const observations = []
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
          <p>Logical simulation with a gripper latch. A safe end here means disconnected, stationary and holding the last grip state.</p>
          <p data-result role="status"></p>
          <div class="review-scroll"><table><thead><tr><th>Source</th><th>Completed / scheduled</th><th>Active minutes</th><th>Interventions</th><th>Failures by stage</th></tr></thead>
          <tbody></tbody></table></div>
          <p>Missing measurements are shown as a dash.</p>
          <form><fieldset><legend>Record an observed comparison</legend>
          <label>Source<select name="source"><option value="Manual">Manual</option><option value="Simpler platform">Simpler platform</option><option value="Physical T1">Physical T1</option></select></label>
          <label>Outcome<select name="stage"><option value="">Completed</option><option value="pick">Pick failed</option><option value="carry">Carry interrupted</option><option value="place">Place failed</option><option value="stop">Stop failed</option><option value="unstarted">Did not start</option></select></label>
          <label>Active minutes<input name="minutes" type="number" min="0" step="any" required></label>
          <label>Interventions<input name="interventions" type="number" min="0" step="1" required></label>
          <label>Attempt reference<input name="reference" required maxlength="180" pattern=".*[^ ].*"></label>
          <button type="submit">Add attempt</button><button type="button" data-undo>Undo last entry</button>
          </fieldset></form>
          <p>Entries stay in this tab until you reload. Save the handoff to keep them.</p>
          <button type="button" data-replay>Repeat simulation</button>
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
    function render() {
      report = jobReview(jobs, observations)
      el('result').textContent = report.passed ? 'All three expected outcomes and stops reproduced.' : 'Unexpected outcome. Review the recorded steps.'
      const body = slot.querySelector('tbody')
      body.replaceChildren()
      for (const [source, group] of Object.entries(report.summary)) {
        const tr = doc.createElement('tr')
        const stages = { pick: 'Pick', carry: 'Carry', place: 'Place', stop: 'Stop', unstarted: 'Did not start' }
        const failures = Object.entries(group.failures)
        for (const value of [source, group.completed + ' / ' + group.scheduled, group.minutes, group.interventions]) {
          const td = doc.createElement('td')
          td.textContent = value ?? '—'
          tr.append(td)
        }
        const stagesCell = doc.createElement('td')
        if (!failures.length) stagesCell.textContent = '—'
        for (const [key, count] of failures) {
          const label = doc.createElement('span')
          label.textContent = stages[key]
          stagesCell.append(label, ' × ' + count + '  ')
        }
        tr.append(stagesCell)
        body.append(tr)
      }
      el('undo').disabled = !observations.length
    }
    const run = () => { jobs = JSON.parse(app.simulateJobs()); render() }
    el('job').addEventListener('toggle', () => { if (!jobs && el('job').open) run() })
    el('replay').onclick = run
    el('export').onclick = () => downloadEvidence(doc, 't1-jobs.json', report)
    form.onsubmit = event => {
      event.preventDefault()
      const field = name => form.elements.namedItem(name)
      const reference = field('reference').value.trim()
      if (!reference || observations.some(row => row.reference === reference)) {
        el('result').textContent = 'Use a unique attempt reference.'
        return
      }
      const failure_stage = field('stage').value
      observations.push({ reference, source: field('source').value, failure_stage, completed: !failure_stage,
        minutes: field('minutes').valueAsNumber, interventions: field('interventions').valueAsNumber })
      field('reference').value = ''
      render()
    }
    el('undo').onclick = () => { observations.pop(); render() }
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
