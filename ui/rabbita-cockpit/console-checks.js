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

export function consoleEvidence(checks, observations, index) {
  const { id, receipt } = checks[index]
  const { inventory, samples, terminal } = receipt
  const latest = checks[0].receipt.inventory
  const changed = ['host', 'board_id', 'revision', 'firmware', 'moonlink_build', 'usb_identity']
    .filter(key => inventory[key] !== latest[key])
  const panel = ({ R1: 'OLED', R2: 'TFT', R01: 'Input only' })[inventory.revision] || 'Unknown revision'
  const observed = observations.filter(entry => entry.check_id === id)
  const matched = inventory.enumeration === 'present' && ['R1','R2','R01'].includes(inventory.revision)
    && terminal === 'closed' && samples > 0 && receipt.last_sample?.event === 'sample'
  const display = inventory.revision === 'R01' ? 'No Feather panel. Check video separately.'
    : inventory.revision === 'unknown' ? 'Identify the assembly before checking its display.'
    : !observed.length ? 'Panel unverified. Record a timed observation.'
    : observed.some(entry => entry.sent !== entry.observed) ? 'Panel differs from sent status.' : 'Observed status matches the selected polls.'
  return { id, receipt, inventory, panel, observed, matched, changed, display }
}

export function installConsoleChecks({ app, hostUrl, frames, fetchImpl = fetch }) {
  const doc = app.ownerDocument
  let mounted
  function mount(slot) {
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
      function row(label, value) {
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
        area.append(p)
      }
      row('Recorded on', inventory.host + ' · ' + new Date(Number(receipt.started_ms)).toLocaleString())
      if (changed.length) row('Configuration changed. Recheck affected evidence.', changed.join(', '))
      row('Recorded USB inventory', [inventory.enumeration, inventory.usb_identity, inventory.board_id].filter(Boolean).join(' · '))
      row(matched ? 'Input samples recorded' : 'Input unconfirmed', receipt.samples + ' · ' + receipt.terminal)
      if (receipt.last_sample) row('Last sample', '#' + receipt.last_sample.sequence + ' · ' + receipt.last_sample.at_ms + ' ms')
      row(panel)
      row(display)
      for (const entry of observed) row('Sent / observed', '#' + entry.sequence + ' · +' + entry.at_ms + ' ms · ' + entry.sent + ' / ' + entry.observed)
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
          opt.textContent = [receipt.inventory.host, receipt.inventory.revision, new Date(Number(receipt.started_ms)).toLocaleString()].join(' · ')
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
  function sync() {
    const slot = app.querySelector('#console-checks')
    if (slot && slot !== mounted) mount(slot)
    mounted = slot
  }
  new MutationObserver(sync).observe(app, { childList: true, subtree: true })
  sync()
}
