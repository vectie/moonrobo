import { downloadEvidence } from './evidence-export.js'
import { experimentsForRobot } from './robot-context.js'
import { toolTabs, selectToolTab } from './tool-tabs.js'
import { trialHorizon, incomplete, reviewDraft, trainingReview } from './trial-review.js'
export { pairLearningTrial } from './trial-review.js'

const escape = value => String(value).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c])
const number = (value, digits = 3) => Number.isFinite(value) ? value.toFixed(digits) : 'Unavailable'
const trialKey = trial => JSON.stringify([trial.case_id, trial.seed, trial.reference_start_step ?? null])
const followups = { 'repeat-two-second': 'Repeat 2 s trials', 'fresh-two-second': 'Fresh 2 s trials', 'fresh-ten-second': 'Extended 10 s trials' }
const missingTrial = 'The saved trial or sample has changed or is missing. Choose a candidate to inspect its current trials.'
const originLabel = trial => trial.reference_start_step == null ? '' : ` · reference origin ${number(trial.reference_start_time_s)} s · requested ${number(trial.requested_seconds)} s`
const qualityLabels = { completion: 'full duration', joint_rmse_rad: 'joint RMSE', body_position_rmse_m: 'body position RMSE', root_position_rmse_m: 'root position RMSE', root_orientation_rmse_rad: 'root angle RMSE' }

export function learningTrialQuality(report, trial) {
  const limits = report.tracking_quality_target?.maximum_per_trial
  if (report.evaluation_protocol?.kind !== 'reference-remainder' || !limits) return null
  if (Object.keys(qualityLabels).filter(key => key !== 'completion').some(key => !Number.isFinite(limits[key]) || limits[key] < 0)) return null
  const failures = []
  if (trial.failed || trial.end_reason === 'fall' || !Number.isFinite(trial.requested_seconds) || !Number.isFinite(trial.simulated_seconds) || Math.abs(trial.simulated_seconds - trial.requested_seconds) > 1e-9) failures.push('completion')
  for (const [metric, limit] of Object.entries(limits)) {
    if (!Number.isFinite(limit) || !Number.isFinite(trial[metric]) || trial[metric] > limit) failures.push(metric)
  }
  return { passed: failures.length === 0, failures }
}

export function inspectLearningExperiments(payload) {
  if (payload?.physical_execution_allowed !== false || !Array.isArray(payload.experiments)) throw new Error('Learning experiment list is unavailable.')
  for (const experiment of payload.experiments) {
    if (experiment.format !== 'moonrobo.learning-experiment.v1' || experiment.physical_execution_allowed !== false || !Array.isArray(experiment.candidates)) throw new Error('Unsupported experiment summary.')
  }
  return payload.experiments
}

async function readEvidence(hostUrl, fetchImpl, path = '', saved = false) {
  const response = await fetchImpl(`${hostUrl.replace(/\/$/, '')}/api/moondata/learning-experiments${path}`, { method: 'GET' })
  if (saved && response.status === 404) throw new Error(missingTrial)
  if (!response.ok) throw new Error(`Cannot read registered evidence (HTTP ${response.status}).`)
  return response.json()
}

export async function readLearningRegistry(hostUrl, fetchImpl) {
  const registry = await readEvidence(hostUrl, fetchImpl)
  inspectLearningExperiments(registry)
  return registry
}

export function savedCandidate(experiment, view) {
  if (!Number.isSafeInteger(view.seed) || !view.trialKey || !Number.isFinite(view.timeS) ||
      (view.mode !== 'original' && !Object.hasOwn(followups, view.mode))) return
  const matches = experiment?.candidates.filter(candidate => candidate.seed === view.seed)
  if (matches?.length === 1 && (matches[0].checkpoint_ref?.checksum ?? null) === view.checkpointChecksum) return matches[0]
}

export function inspectLearningPhysics(payload, experimentId, seed, mode = 'original') {
  if (payload?.format !== 'moonrobo.learning-physics.v1' || payload.experiment_id !== experimentId || payload.seed !== seed || (payload.evaluation_mode || 'original') !== mode || payload.physical_execution_allowed !== false || !payload.data_ref?.checksum) throw new Error('Physics evidence does not match the selected candidate and evaluation.')
  if (payload.followup != null && (payload.followup.format !== 'moonrobo.g1-candidate-followup.v1' || payload.followup.physical_execution_allowed !== false || !Array.isArray(payload.followup.candidates))) throw new Error('Unsupported follow-up evidence.')
  if (payload.original_duration_s != null && (!Number.isFinite(payload.original_duration_s) || payload.original_duration_s <= 0)) throw new Error('Invalid original evaluation duration.')
  for (const group of ['baseline', 'candidate']) {
    const trials = payload.report?.[group]?.trials
    if (!Array.isArray(trials)) throw new Error(`Missing ${group} trials.`)
    const keys = new Set()
    for (const trial of trials) {
      if (typeof trial.case_id !== 'string' || !trial.case_id || !Number.isSafeInteger(trial.seed)) throw new Error('Invalid recorded trial identity.')
      const key = trialKey(trial)
      if (trial.reference_start_step != null && (!Number.isInteger(trial.reference_start_step) || trial.reference_start_step < 0)) throw new Error('Invalid reference origin.')
      if (keys.has(key) || !Array.isArray(trial.replay) || !trial.replay.length) throw new Error('Missing or ambiguous recorded trial.')
      keys.add(key)
      let time = -Infinity
      for (const frame of trial.replay) {
        if (!Number.isFinite(frame.time_s) || frame.time_s <= time || !Number.isFinite(frame.root_height_m) || !Number.isFinite(frame.upright_z) || !Number.isFinite(frame.contacts)) throw new Error('Invalid recorded physics sample.')
        time = frame.time_s
      }
      if (group === 'candidate' && payload.report.evaluation_protocol?.kind === 'reference-remainder') {
        if (!Array.isArray(trial.reference_replay) || !trial.reference_replay.length || !Number.isFinite(trial.requested_seconds)) throw new Error('Missing planned reference remainder.')
        let previous = -Infinity
        for (const frame of trial.reference_replay) {
          if (!Number.isFinite(frame.time_s) || frame.time_s <= previous || !Number.isFinite(frame.root_height_m) || !Number.isFinite(frame.upright_z)) throw new Error('Invalid planned reference sample.')
          previous = frame.time_s
        }
        if (Math.abs(previous - trial.requested_seconds) > 1e-9) throw new Error('Incomplete planned reference remainder.')
      }
    }
  }
  if (!payload.report.candidate.trials.length) throw new Error('No candidate trials were recorded.')
  return payload
}

export function learningObservation(trial, time) {
  return trial?.replay.find(frame => Math.abs(frame.time_s - time) < 1e-9) || null
}

const traceX = (t, end) => 4 + (end > 0 ? t / end : 0) * 688
const cursorPath = (t, end) => `M ${traceX(t, end)} 8 V 176`

export function learningTraceSVG(pair, channel, label, cursor) {
  const tracks = [pair.baseline && { trial: pair.baseline, name: 'Baseline', style: 'le-baseline' }, { trial: pair.candidate, name: 'Candidate', style: 'le-candidate' }].filter(Boolean)
  const reference = pair.candidate.reference_replay
  if (reference?.length && reference.every(frame => Number.isFinite(frame[channel]))) tracks.push({ trial: { replay: reference, end_reason: 'reference_end' }, name: 'Reference', style: 'le-reference' })
  const frames = tracks.flatMap(({ trial }) => trial.replay)
  let min = Math.min(...frames.map(frame => frame[channel])), max = Math.max(...frames.map(frame => frame[channel]))
  const padding = (max - min || Math.max(Math.abs(max), 1)) * 0.12
  min -= padding; max += padding
  // The shared axis includes the planned remainder even for error channels
  // without a reference curve. Missing observations remain absent.
  const end = Math.max(reference?.at(-1)?.time_s ?? 0, ...tracks.map(({ trial }) => trial.replay.at(-1).time_s))
  const x = t => traceX(t, end)
  const y = value => 176 - (value - min) / (max - min) * 168
  const lines = tracks.map(({ trial, name, style }) => {
    const points = trial.replay.map(frame => `${x(frame.time_s)},${y(frame[channel])}`).join(' ')
    const last = trial.replay.at(-1)
    return `<polyline class="${style}" points="${points}"/><circle class="${style}-end" cx="${x(last.time_s)}" cy="${y(last[channel])}" r="4"><title>${name} ended: ${escape(trial.end_reason)} at ${last.time_s} s</title></circle>`
  }).join('')
  const current = pair.candidate.replay[cursor]
  return `<figure><figcaption>${escape(label)}</figcaption><div class="le-chart-body"><div class="le-y-axis"><span>${number(max)}</span><span>${number(min)}</span></div><svg viewBox="0 0 700 184" preserveAspectRatio="none" role="img" aria-label="${escape(label)} by simulated time; dashed baseline and solid candidate"><path class="le-axis" d="M 4 8 V 176 H 696"/>${lines}<path class="le-cursor" data-end="${end}" d="${cursorPath(current.time_s, end)}"/></svg></div><div class="le-chart-scale"><span>0 s</span><span>${number(end)} s</span></div></figure>`
}

// Render traces once per selection. Scrubbing only updates the shared time
// and the cursor on each chart, even when the reference outlasts the trial.
function trialPlots(pair, cursor) {
  const charts = [['root_height_m', 'Root height (m)'], ['upright_z', 'Root upright Z (unitless)'],
    ['root_position_error_m', 'Root position error (m)'], ['body_position_error_m', 'Body position error (m)'],
    ['root_orientation_error_rad', 'Root angle error (rad)']]
  return charts.filter(([channel]) => [pair.baseline, pair.candidate].every(trial =>
    !trial || trial.replay.every(frame => Number.isFinite(frame[channel]))))
    .map(([channel, label]) => learningTraceSVG(pair, channel, label, cursor)).join('')
}

function missingPlanFields(plan) {
  const missing = Object.fromEntries(Object.entries(plan).filter(([, value]) =>
    value === '' || (Array.isArray(value) && !value.length)))
  if (plan.baseline_context) {
    const baseline = missingPlanFields(plan.baseline_context)
    if (Object.keys(baseline).length) missing.baseline_context = baseline
  }
  return missing
}

export function mountLearningExperiments({ root, dialog, embedded = false, hostUrl = '', fetchImpl = globalThis.fetch.bind(globalThis), robotId = '', onTrial }) {
  if (!root || (!dialog && !embedded)) return null
  root.setAttribute('data-tool-workspace', '')
  root.innerHTML = `<header class="digital-trials-heading"><div><p class="eyebrow">MoonData / Learning</p><h2 id="learning-experiments-title">Learning experiments</h2></div><button id="le-close" type="button">Close</button></header>
    <div class="le-toolbar"><span class="le-recorded-badge">Recorded simulation</span><a href="./results.html">Results overview ↗</a><button id="le-refresh" type="button" aria-label="Refresh experiments" title="Refresh experiments"><span class="robo-glyph glyph-refresh" aria-hidden="true"></span></button></div>
    ${toolTabs('le', [['compare', 'Compare', 'compare'], ['inspect', 'Trial', 'telemetry'], ['replay', '3D replay', 'replay']])}
    <p id="le-status" role="status" aria-live="polite">Open to load registered experiments.</p>
    <section id="le-panel-compare" role="tabpanel" aria-labelledby="le-tab-compare">
    <label for="le-experiment">Experiment</label><select id="le-experiment"></select>
    <div id="le-comparison" class="le-table-wrap" tabindex="0" aria-label="Experiment comparison"></div>
    </section>
    <section id="le-panel-inspect" role="tabpanel" aria-labelledby="le-tab-inspect" hidden>
    <p id="le-empty-inspector">${embedded ? '' : 'Choose a candidate in Compare to inspect its trials.'}</p>
    <section id="le-inspector" hidden aria-labelledby="le-selection"><h3 id="le-selection"></h3>
      <label for="le-evaluation">Recorded evaluation</label><select id="le-evaluation"></select><details><summary>评测范围</summary><p id="le-scope"></p></details>
      <p id="le-quality-summary" hidden></p><button id="le-first-passing" type="button" aria-controls="le-trial" hidden>Inspect first trial meeting limits</button>
      <label for="le-trial">Recorded trial</label><select id="le-trial"></select>
      <p id="le-trial-quality" role="status" hidden></p>
      <p id="le-limit" hidden><span id="le-exceeded">Limit exceeded</span> <code id="le-metrics" translate="no"></code></p>
      <div class="trial-review">
        <button type="button" id="le-first-failed">Inspect first failure</button>
        <button type="button" id="le-tail" hidden>Last 2 seconds</button>
        <button type="button" id="le-earlier" hidden aria-describedby="le-bookmark">Earlier tracking error</button>
        <span id="le-bookmark" hidden>First five consecutive samples above 5 cm of body error. Navigation only.</span>
        <span>Current sample</span><code id="le-time" translate="no"></code>
        <span id="le-match" role="status"></span>
        <button type="button" id="le-divergence">First difference</button>
        <span id="le-difference" role="status"></span><code id="le-values" translate="no"></code>
        <details><summary>Before a long training run</summary>
          <p>Review the frozen actor on this recorded trial. Fill in the missing comparison conditions and held-out cases.</p>
          <details><summary>Saved conditions</summary><pre id="le-conditions" translate="no"></pre></details>
          <label for="le-plan">Evaluation plan · JSON</label><textarea rows="7" id="le-plan" spellcheck="false" translate="no"></textarea>
          <button type="button" id="le-assess">Recheck trial</button>
          <button type="button" id="le-export">Save comparison</button>
          <p id="le-decision" role="status"></p><code id="le-reasons" translate="no"></code>
        </details>
      </div>
      <details><summary>试验详情</summary><p id="le-trial-summary"></p></details><p class="le-legend"><span class="le-baseline-key">Dashed: baseline physics</span><span class="le-candidate-key">Solid: candidate physics</span><span id="le-reference-legend" class="le-reference-key" hidden>Dotted: planned reference</span></p>
      <div id="le-plots" class="le-plots"></div>
      <details><summary>How to read the chart</summary><p id="le-track-note">Simulated time from reset. Lines connect recorded observations and stop when each trial ends. Reference and world-model tracks are not included in this report.</p></details>
      <div class="le-toolbar"><button id="le-prev" type="button">Previous sample</button><button id="le-next" type="button">Next sample</button><button id="le-end" type="button">Last sample</button></div>
      <label for="le-cursor">Candidate observation</label><input id="le-cursor" type="range" min="0" max="0" step="1">
      <details><summary>Sample details</summary><p id="le-observation" role="status" aria-live="polite"></p></details>
      <details><summary>Evidence and checkpoint references</summary><pre id="le-provenance"></pre></details>
    </section></section>
    <section id="le-panel-replay" role="tabpanel" aria-labelledby="le-tab-replay" hidden><div id="le-replay-mount"></div></section>`
  const el = name => root.querySelector(`#le-${name}`)
  let experiments = [], evidence = null, active = null, cursor = 0, generation = 0, pending = Promise.resolve(), opener = null
  let draft, planKey
  const plans = new Map()
  function clearInspection() {
    evidence = active = draft = planKey = null
    el('inspector').hidden = true
    el('empty-inspector').hidden = false
    el('plots').replaceChildren()
    el('provenance').textContent = el('scope').textContent = ''
    el('quality-summary').hidden = el('first-passing').hidden = el('trial-quality').hidden = true
  }
  function renderComparison() {
    const ei = Math.max(0, experiments.findIndex(value => value.experiment_id === el('experiment').value))
    const experiment = experiments[ei]
    if (!experiment) { el('comparison').innerHTML = '<p>No learning experiments are registered in this workspace.</p>'; return }
    if (!experiment.candidates.length) {
      el('comparison').innerHTML = `<p>This experiment uses a full-motion evaluation. <a href="./results.html?evaluation=${encodeURIComponent(experiment.experiment_id)}#motions">View the recorded results ↗</a></p>`
      return
    }
    el('comparison').innerHTML = `<table><caption>Baseline → candidate · recorded simulation</caption><thead><tr><th scope="col">Seed</th><th scope="col">Survival, s</th><th scope="col">Falls / trials</th><th scope="col">Joint RMSE, rad</th><th scope="col">Result</th><th scope="col">Trials</th></tr></thead><tbody>${experiment.candidates.map((candidate, ci) => `<tr><th scope="row">${escape(candidate.seed)}</th><td>${number(candidate.baseline.mean_survival_s)} → ${number(candidate.candidate.mean_survival_s)}</td><td>${escape(candidate.candidate.falls)} / ${escape(candidate.candidate.trials)}</td><td>${number(candidate.baseline.mean_joint_rmse_rad, 4)} → ${number(candidate.candidate.mean_joint_rmse_rad, 4)}</td><td><span class="${candidate.producer_qualified ? 'le-reported-pass' : 'le-failed'}">${candidate.producer_qualified ? 'Provider reports pass' : 'Not qualified'}</span></td><td><button type="button" data-experiment="${ei}" data-candidate="${ci}" aria-label="Inspect ${escape(experiment.experiment_id)} training seed ${escape(candidate.seed)} trials">Inspect trials</button></td></tr>`).join('')}</tbody></table>`
  }
  function assess(save = false) {
    if (!evidence || !draft) return
    try {
      const edits = JSON.parse(el('plan').value)
      if (!edits || typeof edits !== 'object' || Array.isArray(edits)) throw new Error()
      const plan = { ...draft.plan, ...edits, baseline_context: { ...draft.plan.baseline_context, ...edits.baseline_context } }
      const review = trainingReview(draft, plan)
      el('decision').textContent = review.changed.length ? 'Conditions changed. Repeat the frozen comparison.'
        : review.failed ? 'Stop. The recorded candidate failed or ended early.'
        : review.reviewable ? 'Ready for human review of held-out cases.' : 'Missing evidence. Keep the long run on hold.'
      el('reasons').textContent = [...review.changed, ...review.missing].join(', ')
      if (save) downloadEvidence(root.ownerDocument, 'trial-comparison.json', { ...draft, plan, review })
    } catch {
      el('decision').textContent = 'Check the evaluation plan JSON.'
      el('reasons').textContent = ''
    }
  }
  function selectTrial(sample) {
    if (!evidence) return
    const index = Number(el('trial').value)
    const trial = evidence.report.candidate.trials[index]
    const checkpoint = experiments[active.ei].candidates[active.ci].checkpoint_ref
    draft = reviewDraft(evidence, checkpoint, index, active.assessed[index])
    const diff = draft.difference
    el('match').textContent = draft.comparison === 'unmatched' ? 'Unmatched baseline'
      : draft.unknown.includes('reference_context') ? 'Unverified reference metadata.'
        : draft.comparison === 'provisional' ? 'Provisional comparison. Some conditions are unknown.' : 'Recorded conditions match.'
    el('tail').hidden = !draft.window
    el('earlier').hidden = el('bookmark').hidden = draft.window?.earlier == null
    el('divergence').disabled = !diff
    el('difference').textContent = !draft.baseline ? '' : diff ? 'First shared sample with a difference' : 'No difference found at shared sample times.'
    el('values').textContent = diff ? ` ${diff.time_s} s · ${diff.channel} · ${number(diff.baseline, 6)} → ${number(diff.candidate, 6)}` : draft.mismatch.join(', ')
    el('conditions').textContent = JSON.stringify({ clip: trial.case_id, seed: trial.seed,
      start: trial.reference_start_step ?? null, horizon_s: draft.horizon, end: draft.result.end_reason,
      ...draft.recorded, baseline_id: draft.plan.baseline, actor: checkpoint?.checksum,
      study: draft.reference_context?.study_sha256, manifest: draft.reference_context?.reference_manifest_sha256,
      reference_samples: draft.plan.reference_samples, training_ids: draft.training_ids, evaluated_ids: draft.evaluated_ids,
      limits: draft.expected.limits }, null, 2)
    planKey = JSON.stringify([evidence.data_ref.checksum, checkpoint?.checksum, evidence.evaluation_mode,
      draft.reference_context?.study_sha256, draft.reference_context?.reference_manifest_sha256, trialKey(trial)])
    el('plan').value = plans.get(planKey) ?? JSON.stringify(missingPlanFields(draft.plan), null, 2)
    assess()
    cursor = sample ?? draft.window?.start ?? 0
    renderTrial()
  }
  function renderTrial() {
    if (!evidence) return
    const pair = draft, trial = pair.candidate
    const tracking = Number.isFinite(trial.body_position_rmse_m) ? ` · body RMSE ${number(trial.body_position_rmse_m, 4)} m · root position RMSE ${number(trial.root_position_rmse_m, 4)} m · root angle RMSE ${number(trial.root_orientation_rmse_rad, 4)} rad` : ''
    el('trial-summary').textContent = `Case ${trial.case_id} · evaluation seed ${trial.seed}${originLabel(trial)} · candidate ended: ${trial.end_reason} at ${number(trial.simulated_seconds)} s · joint RMSE ${number(trial.joint_rmse_rad, 4)} rad${tracking}. Baseline: ${pair.baseline ? `${pair.baseline.end_reason} at ${number(pair.baseline.simulated_seconds)} s` : 'unavailable'}.`
    const quality = draft.quality
    const failures = draft.result.completed ? quality?.failures ?? [] : []
    el('limit').hidden = !failures.length
    el('exceeded').hidden = !failures.some(key => Number.isFinite(trial[key]))
    el('metrics').textContent = failures.map(key => `${key}  ${number(trial[key], 5)} / ${draft.expected.limits[key]}`).join(' · ')
    el('trial-quality').hidden = !quality
    if (quality) {
      el('trial-quality').className = quality.passed ? 'le-reported-pass' : 'le-failed'
      const suite = experiments[active.ei].candidates[active.ci].producer_qualified ? 'provider reports pass' : 'not qualified'
      el('trial-quality').textContent = quality.passed ? `Individual trial meets the fixed tracking limits. Full recorded suite: ${suite}.` : `Individual trial does not meet: ${quality.failures.map(key => qualityLabels[key] || key).join(', ')}.`
      if (embedded) el('trial-quality').textContent = quality.passed ? `本条轨迹达标 · 完整候选${experiments[active.ei].candidates[active.ci].producer_qualified ? '记录达标' : '未达标'}` : `本条轨迹未达标 · ${quality.failures.length} 项未满足跟踪限值`
    }
    el('plots').innerHTML = trialPlots(pair, cursor)
    el('reference-legend').hidden = !trial.reference_replay?.length
    el('track-note').textContent = trial.reference_replay?.length ? 'Time from the restored origin. Physics stops at each trial end; the planned reference continues to its full remainder. World-model predictions are not included.' : 'Simulated time from reset. Lines connect recorded observations and stop when each trial ends. Reference and world-model tracks are not included in this report.'
    el('cursor').max = String(trial.replay.length - 1)
    seek(cursor)
  }
  function seek(index) {
    if (!evidence || !draft || !Number.isInteger(index)) return
    const trial = draft.candidate
    cursor = Math.max(0, Math.min(index, trial.replay.length - 1))
    const frame = trial.replay[cursor], baseline = learningObservation(draft.baseline, frame.time_s)
    const describe = sample => sample ? `height ${number(sample.root_height_m)} m; upright Z ${number(sample.upright_z)}; contacts ${sample.contacts}` : 'no observation at this time (not interpolated)'
    for (const path of el('plots').querySelectorAll?.('.le-cursor') ?? []) {
      path.setAttribute('d', cursorPath(frame.time_s, Number(path.dataset.end)))
    }
    el('time').textContent = `${number(frame.time_s)} / ${number(trial.replay.at(-1).time_s)} s`
    el('cursor').value = String(cursor)
    el('prev').disabled = cursor === 0; el('next').disabled = cursor === trial.replay.length - 1; el('end').disabled = el('next').disabled
    const planned = learningObservation({ replay: trial.reference_replay || [] }, frame.time_s)
    el('observation').textContent = `Observation ${cursor + 1}/${trial.replay.length} · ${number(frame.time_s)} s. Candidate: ${describe(frame)}. Baseline: ${describe(baseline)}.${planned ? ` Reference: height ${number(planned.root_height_m)} m; upright Z ${number(planned.upright_z)}.` : ''}`
    onTrial?.({
      seed: evidence.seed, mode: evidence.evaluation_mode || 'original',
      checkpointChecksum: experiments[active.ei].candidates[active.ci].checkpoint_ref?.checksum ?? null,
      physicsChecksum: evidence.data_ref.checksum, trialKey: trialKey(trial), timeS: frame.time_s,
    })
  }
  async function inspect(ei, ci, mode = 'original', saved) {
    const experiment = experiments[ei], candidate = experiment?.candidates[ci]
    if (!candidate) return
    const token = ++generation
    clearInspection(); el('status').textContent = `Loading ${experiment.experiment_id}, training seed ${candidate.seed}…`
    try {
      const suffix = mode === 'original' ? '' : `/${encodeURIComponent(mode)}`
      const path = `/${encodeURIComponent(experiment.experiment_id)}/physics/${candidate.seed}${suffix}`
      const result = inspectLearningPhysics(await readEvidence(hostUrl, fetchImpl, path, saved), experiment.experiment_id, candidate.seed, mode)
      if (token !== generation) return
      evidence = result
      const followup = evidence.followup?.candidates.find(value => value.seed === candidate.seed)
      const originalDuration = evidence.original_duration_s ?? evidence.followup?.original_duration_s
      const protocol = evidence.report.evaluation_protocol
      const remainders = protocol?.kind === 'reference-remainder' ? protocol.origins_s.map(origin => protocol.clip_duration_s - origin) : null
      const labels = { original: remainders ? `Reference remainders (${remainders.join('/')} s)` : originalDuration ? `Original ${originalDuration} s trials` : 'Original recorded trials', ...followups }
      const modes = ['original', ...(followup?.evaluations || []).map(value => value.mode).filter(value => value in labels)]
      el('evaluation').replaceChildren(...modes.map(value => { const option = root.ownerDocument.createElement('option'); option.value = value; option.textContent = labels[value]; return option }))
      el('evaluation').value = mode
      el('scope').textContent = followup ? `Original reported pass applies to ${originalDuration} s trials only. Follow-up: ${followup.evaluations.map(value => `${labels[value.mode] || value.mode}: ${value.summary.falls}/${value.summary.trials} falls, mean survival ${number(value.summary.mean_survival_s)} s`).join('; ')}.` : originalDuration ? `Maximum trial duration: ${originalDuration} s. Each recorded trial stops at its fall or time limit. Only the original evaluation is registered.` : 'Only the original recorded trials are registered for this candidate. Their duration does not establish longer-term stability.'
      el('selection').textContent = `${experiment.experiment_id} · training seed ${candidate.seed}`
      if (embedded) el('selection').textContent = `候选 ${candidate.seed} · 轨迹`
      if (remainders) el('scope').textContent = `Known training references · clips ${protocol.clip_duration_s} s · origins ${protocol.origins_s.join('/')} s · remaining durations ${remainders.join('/')} s. Qualification includes each trial's joint, body and root tracking limits.`
      if (evidence.report.baseline_role) el('scope').textContent += ` Baseline: ${evidence.report.baseline_role}.`
      const trials = evidence.report.candidate.trials
      let restored, sample
      if (saved) {
        restored = trials.findIndex(trial => trialKey(trial) === saved.trialKey)
        sample = trials[restored]?.replay.findIndex(frame => frame.time_s === saved.timeS) ?? -1
        if (saved.physicsChecksum !== evidence.data_ref.checksum || !modes.includes(mode) || sample < 0) throw new Error(missingTrial)
      }
      const assessed = trials.map(trial => learningTrialQuality(evidence.report, trial))
      const failed = trials.findIndex((trial, i) =>
        incomplete(trial, trialHorizon(evidence, trial)) || assessed[i]?.passed === false)
      active = { ei, ci, assessed, failed }
      if (assessed.every(Boolean)) {
        const passing = assessed.filter(value => value.passed).length
        el('quality-summary').hidden = false
        el('quality-summary').textContent = `${passing}/${trials.length} individual trials meet all fixed tracking limits. Full recorded suite: ${candidate.producer_qualified ? 'provider reports pass' : 'not qualified'}.`
        if (embedded) el('quality-summary').textContent = `${passing} / ${trials.length} 条轨迹达标 · 完整候选${candidate.producer_qualified ? '记录达标' : '未达标'}`
        el('first-passing').hidden = passing === 0
      }
      el('trial').replaceChildren(...trials.map((trial, index) => { const option = root.ownerDocument.createElement('option'); option.value = String(index); option.textContent = `${trial.case_id} · evaluation seed ${trial.seed}${originLabel(trial)} · ${trial.end_reason}${assessed[index] ? assessed[index].passed ? ' · meets tracking limits' : ' · outside tracking limits' : ''}`; return option }))
      el('first-failed').hidden = failed < 0
      el('trial').value = String(restored ?? Math.max(0, failed))
      el('provenance').textContent = `Experiment: ${experiment.experiment_id}\nSelected update: ${candidate.selected_update}\nEvaluation: ${labels[mode] || mode}\nCheckpoint: ${candidate.checkpoint_ref.uri}\nCheckpoint checksum: ${candidate.checkpoint_ref.checksum}\nPhysics evidence: ${evidence.data_ref.uri}\nPhysics checksum: ${evidence.data_ref.checksum}\nSource: MuJoCo physics simulation\nPhysical execution allowed: false`
      if (evidence.report.training) el('provenance').textContent += `\nActor origins: ${evidence.report.training.actor_origin_sampling}\nStudy SHA-256: ${evidence.report.training.source_study_sha256}\nPaired physical records: ${evidence.report.training.physical_records_new} new / ${evidence.report.training.physical_records_reused} reused`
      if (evidence.report.training?.model_replay_mode) el('provenance').textContent += `\nTraining cycles: ${evidence.report.training.cycles}\nDynamics replay: ${evidence.report.training.model_replay_mode}\nInitial windows retained: ${evidence.report.training.initial_anchor_windows} / ${evidence.report.training.model_replay_window_capacity} window capacity`
      el('inspector').hidden = false; el('empty-inspector').hidden = true; selectTrial(sample)
      if (!embedded) selectToolTab(root, 'le-panel-inspect')
      el('status').textContent = `${trials.length} candidate trials loaded. ${trials.filter(trial => trial.failed).length} ended in falls.`
      if (embedded) el('status').textContent = `${trials.length} 条试验 · ${trials.filter(trial => trial.failed).length} 条因跌倒终止`
      el('selection').setAttribute('tabindex', '-1')
      if (!saved) el('selection').focus()
    } catch (error) { if (token === generation) { clearInspection(); el('status').textContent = error.message } }
  }
  function restoreTrial(view) {
    const ei = experiments.findIndex(value => value.experiment_id === view.experimentId)
    const candidate = savedCandidate(experiments[ei], view)
    if (!candidate) {
      el('status').textContent = missingTrial
      return
    }
    pending = inspect(ei, experiments[ei].candidates.indexOf(candidate), view.mode, view)
    return pending
  }
  async function refresh() {
    const token = ++generation
    const selectedId = el('experiment').value
    clearInspection(); experiments = []; el('comparison').replaceChildren(); el('refresh').disabled = true; el('status').textContent = 'Loading registered experiments…'
    try {
      const resultPayload = await readLearningRegistry(hostUrl, fetchImpl)
      if (token !== generation) return
      experiments = robotId ? experimentsForRobot(resultPayload, robotId) : resultPayload.experiments
      el('experiment').replaceChildren(...experiments.map(value => { const option = root.ownerDocument.createElement('option'); option.value = value.experiment_id; option.textContent = value.experiment_id; return option }))
      if (experiments.some(value => value.experiment_id === selectedId)) el('experiment').value = selectedId
      renderComparison()
      el('status').textContent = `${experiments.length} experiments · recorded simulation only`
      return { experiments, experiment_robot_ids: resultPayload.experiment_robot_ids || {}, replayIds: Array.isArray(resultPayload.replay_experiment_ids) ? resultPayload.replay_experiment_ids : [] }
    } catch (error) { if (token === generation) { el('comparison').textContent = 'Experiment list unavailable.'; el('status').textContent = error.message } }
    finally { el('refresh').disabled = false }
  }
  if (!embedded) root.ownerDocument.addEventListener('click', event => {
    const button = event.target.closest?.('[data-open-learning-experiments]')
    if (button) { opener = button; dialog.showModal(); selectToolTab(root, 'le-panel-compare'); pending = refresh() }
  })
  el('comparison').addEventListener('click', event => {
    const button = event.target.closest?.('[data-experiment]')
    if (button) pending = inspect(Number(button.dataset.experiment), Number(button.dataset.candidate))
  })
  el('refresh').addEventListener('click', () => { pending = refresh() })
  el('experiment').addEventListener('change', () => { ++generation; clearInspection(); renderComparison() })
  el('evaluation').addEventListener('change', () => { if (active) pending = inspect(active.ei, active.ci, el('evaluation').value) })
  el('trial').addEventListener('change', () => selectTrial())
  el('first-failed').addEventListener('click', () => {
    if (!active || active.failed < 0) return
    el('trial').value = String(active.failed)
    selectTrial()
  })
  el('tail').addEventListener('click', () => seek(draft?.window?.start))
  el('earlier').addEventListener('click', () => seek(draft?.window?.earlier))
  el('divergence').addEventListener('click', () => seek(draft?.difference?.index))
  el('assess').addEventListener('click', () => assess())
  el('plan').addEventListener('input', () => { plans.set(planKey, el('plan').value); el('decision').textContent = 'Recheck the edited plan.'; el('reasons').textContent = '' })
  el('export').addEventListener('click', () => assess(true))
  el('first-passing').addEventListener('click', () => {
    if (!evidence) return
    const index = active.assessed.findIndex(quality => quality?.passed)
    if (index >= 0) { el('trial').value = String(index); selectTrial() }
  })
  el('cursor').addEventListener('input', () => seek(Number(el('cursor').value)))
  el('prev').addEventListener('click', () => seek(cursor - 1))
  el('next').addEventListener('click', () => seek(cursor + 1))
  el('end').addEventListener('click', () => seek(draft?.candidate.replay.length - 1))
  el('close').addEventListener('click', () => dialog?.close())
  dialog?.addEventListener('close', () => { ++generation; el('refresh').disabled = false; opener?.focus() })
  if (embedded) el('panel-inspect').hidden = false
  return {
    restoreTrial,
    refresh: () => { pending = refresh(); return pending },
    inspect: (ei, ci, mode) => { pending = inspect(ei, ci, mode); return pending },
    selectExperiment(id) { if (experiments.some(value => value.experiment_id === id)) { el('experiment').value = id; ++generation; clearInspection(); renderComparison(); if (embedded) el('status').textContent = '' } },
    whenIdle: () => pending,
  }
}
