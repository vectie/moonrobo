import { downloadEvidence } from './evidence-export.js'

// Only the native tool knows how to open the handset. The JS MoonBit target
// shares its parser and console simulation, including validation after timeout.
export function replayCheck(decode, frames) {
  const simulation = JSON.parse(decode(JSON.stringify(frames)))
  const steps = simulation.filter(({ planar: p }) => p.dx_um || p.dy_um).length
  const end = simulation.at(-1)?.planar
  const nonce = frames[0].nonce
  const repeated = { at_ms: 220, nonce, reply: `T1B2 R ${nonce} 6 0 0 0 0 2048 2048 2048 2048 0 3` }
  const rejection = decode(JSON.stringify([...frames, repeated]))
  const expected = { steps: 2, x_um: 920, y_um: 0, status: 'TimedOut', repeated: 'RejectedSequence' }
  const result = { steps, x_um: end?.x_um, y_um: end?.y_um, status: end?.status, repeated: rejection }
  return { source: 'offline-replay', fixture: 'T1B2', frames, repeated, expected, result, simulation,
    passed: Object.keys(expected).every(key => expected[key] === result[key]) }
}

// The picker is newest first. A different handset cannot supersede this one.
function changedInventory(checks, current) {
  if (!/^[a-f0-9]{16}$/.test(current.board_id)) return []
  const other = checks.find(({ receipt }) => receipt.inventory.board_id === current.board_id &&
    receipt.inventory.enumeration === 'present' && receipt.inventory.revision !== 'unknown' &&
    !['absent', 'wrong-device', 'DeviceMismatch'].includes(receipt.terminal) &&
    receipt.evidence?.handshake_verified !== false)
  if (!other) return []
  return ['host', 'revision', 'firmware', 'moonlink_build', 'usb_identity']
    .filter(key => current[key] !== other.receipt.inventory[key])
}

const usbLabels = {
  matched: 'USB VID/PID matches',
  mismatch: 'USB identity or assembly mismatch',
  observed: 'Observed USB identity',
  absent: 'Selected port absent',
}

export function consoleEvidence(checks, observations, index) {
  const { id, receipt } = checks[index]
  const { inventory, samples, terminal, evidence } = receipt
  const changed = changedInventory(checks, inventory)
  const panel = ({ R1: 'OLED', R2: 'TFT', R01: 'Input only' })[inventory.revision] || 'Unknown revision'
  const observed = observations.filter(entry => entry.check_id === id)
  const matched = inventory.enumeration === 'present' && ['R1','R2','R01'].includes(inventory.revision)
    && terminal === 'closed' && samples > 0 && receipt.last_sample?.event === 'sample'
    && evidence?.handshake_verified === true && !['mismatch', 'absent'].includes(evidence.usb?.status)
  const display = inventory.revision === 'R01' ? 'No Feather panel. Check video separately.'
    : inventory.revision === 'unknown' ? 'Identify the assembly before checking its display.'
    : observed.some(entry => entry.observed !== 'Unverified' && entry.sent !== entry.observed) ? 'Panel differs from sent status.'
    : !observed.length || observed.some(entry => !['Ready', 'Enabled'].includes(entry.observed))
      ? 'Panel unverified. Record a timed observation.' : 'Observed status matches the selected polls.'
  return { id, receipt, inventory, panel, observed, matched, changed, display }
}

function showCoverage(doc, area, evidence, row) {
  if (!evidence?.axes?.length) return
  const { axes, buttons } = evidence
  const details = doc.createElement('details')
  const summary = doc.createElement('summary')
  summary.textContent = 'Control coverage'
  const count = doc.createElement('code')
  const remaining = [...axes.filter(a => !a.neutral || !a.negative || !a.positive || !a.returned),
    ...buttons.filter(b => !b.pressed || !b.released)]
  const total = axes.length + buttons.length
  count.textContent = (total - remaining.length) + ' / ' + total
  summary.append(' ', count)
  details.append(summary)
  const list = (label, controls, key) => {
    const names = controls.filter(control => control[key]).map(control => control.name)
    row(label, names.join(' · ') || '—', details)
  }
  list('Neutral', axes, 'neutral')
  list('Negative travel', axes, 'negative')
  list('Positive travel', axes, 'positive')
  list('Returned to neutral', axes, 'returned')
  list('Pressed', buttons, 'pressed')
  list('Released', buttons, 'released')
  if (remaining.length) row('Still to check', remaining.map(c => c.name).join(' · '), details)
  row(evidence.pause_fault ? 'Pause stopped the session.' : 'Pause requires a separate stop check.', undefined, details)
  area.append(details)
}

export function mountConsoleChecks({ app, hostUrl, frames, fetchImpl = fetch, slot }) {
  const doc = app.ownerDocument
  slot.innerHTML = `<details class="console-check"><summary>Check console</summary>
    <div class="console-columns"><section><h3>T1 · Offline replay</h3><p data-replay role="status"></p>
    <p>USB and display remain unverified.</p><button type="button" data-run>Run offline check</button>
    <button type="button" data-save hidden>Save comparison</button></section>
    <section><h3>Saved bench checks</h3><p data-status role="status"></p>
    <select data-record aria-label="Saved bench checks" hidden></select><div data-evidence></div>
    <button type="button" data-refresh>Refresh checks</button>
    <details><summary>How to record a check</summary>
    <p>Identify the assembly and USB device on the bench host. Use the native tool with your inventory.</p>
    <code translate="no">moon run --target native cmd/t1_console_bench -- --record BOOK inventory.json</code>
    <p>See the inventory example in</p><code translate="no">examples/t1-console/README.md</code></details>
    </section></div></details>`
  const el = name => slot.querySelector('[data-' + name + ']')
  let report
  function run() {
    try {
      report = replayCheck(app.replayConsole, frames)
      el('replay').textContent = report.passed ? 'Passed. Two simulated steps ended at 920 µm. Expected timeout and repeated nonce rejection confirmed.' : 'Replay differs from the fixture. Inspect the comparison.'
      el('save').hidden = false
    } catch {
      el('save').hidden = true
      el('replay').textContent = 'Replay unavailable. Check the bundled fixture.'
    }
  }
  function show(checks, observations) {
    const evidence = consoleEvidence(checks, observations, Number(el('record').value))
    const { receipt, inventory, matched, observed, changed, display, panel } = evidence
    const area = el('evidence')
    area.replaceChildren()
    function row(label, value, parent = area) {
      const p = doc.createElement('p')
      const title = doc.createElement('span')
      title.textContent = label
      p.append(title)
      if (value !== undefined) {
        const raw = doc.createElement('code')
        raw.setAttribute('translate', 'no')
        raw.textContent = value
        p.append(' ', raw)
      }
      parent.append(p)
    }
    row('Recorded on', inventory.host + ' · ' + new Date(Number(receipt.started_ms)).toLocaleString())
    if (changed.length) row('Configuration changed. Recheck affected evidence.', changed.join(', '))
    row('Declared USB inventory', [inventory.enumeration, inventory.usb_identity, inventory.board_id].filter(Boolean).join(' · '))
    const usb = receipt.evidence?.usb
    row(usbLabels[usb?.status] || 'USB identity unverified',
      [usb?.identity, usb?.product, inventory.port].filter(Boolean).join(' · ') || undefined)
    row(receipt.evidence?.handshake_verified ? 'Board ID and protocol matched' : 'Handshake unverified',
      receipt.evidence?.hello || undefined)
    row(matched ? 'Input samples recorded' : 'Input unconfirmed', receipt.samples + ' · ' + receipt.terminal)
    if (receipt.last_sample) row('Last sample', '#' + receipt.last_sample.sequence + ' · ' + receipt.last_sample.at_ms + ' ms')
    showCoverage(doc, area, receipt.evidence, row)
    row(panel)
    row(display)
    for (const entry of observed) row('Sent / observed', '#' + entry.sequence + ' · +' +
      (entry.sent_at_ms ?? entry.at_ms) + ' ms · ' + entry.sent + ' / ' + entry.observed)
    row('Firmware / MoonLink build', [inventory.firmware, inventory.moonlink_build].filter(Boolean).join(' · ') || '—')
    const refs = doc.createElement('details')
    refs.innerHTML = '<summary>Evidence references</summary><code translate="no"></code>'
    refs.querySelector('code').textContent = evidence.id + '\n' + receipt.raw_uri
    area.append(refs)
  }
  async function refresh() {
    el('refresh').disabled = true
    el('record').hidden = true
    el('evidence').replaceChildren()
    el('status').textContent = 'Reading saved checks…'
    try {
      const response = await fetchImpl(hostUrl + '/api/moonrobo/console-checks', { method: 'GET', cache: 'no-store' })
      if (!response.ok) throw new Error()
      const { checks, observations, damaged } = await response.json()
      checks.sort((a, b) => Number(b.receipt.started_ms) - Number(a.receipt.started_ms))
      el('status').textContent = damaged ? 'Damaged records excluded. Check the original capture.' :
        checks.length ? 'Historical evidence only. No device connected by this view.' : 'No saved checks in this RoboBook.'
      if (!checks.length) return
      el('record').replaceChildren(...checks.map(({ receipt }, index) => {
        const opt = doc.createElement('option')
        opt.value = String(index)
        opt.textContent = [receipt.inventory.host, receipt.inventory.revision, receipt.inventory.board_id,
          new Date(Number(receipt.started_ms)).toLocaleString()].filter(Boolean).join(' · ')
        return opt
      }))
      el('record').hidden = false
      el('record').onchange = () => show(checks, observations)
      show(checks, observations)
    } catch {
      el('status').textContent = 'Saved checks unavailable. Refresh to retry.'
    } finally { el('refresh').disabled = false }
  }
  el('save').onclick = () => downloadEvidence(doc, 't1-offline-replay.json', report)
  el('run').onclick = run
  el('refresh').onclick = refresh
  slot.querySelector('details').addEventListener('toggle', event => {
    if (event.target.open && !report) { run(); void refresh() }
  })
}
