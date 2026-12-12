// A draft lives for the cockpit session, including workspace remounts. Only
// Save posts rows. A refresh cannot replace a draft or double-count a retry.
export const attemptFields = ['reference', 'object', 'route', 'finish']
const sources = ['Manual', 'Simpler platform', 'Physical T1']
const keys = [...attemptFields, 'source', 'failure_stage', 'completed', 'minutes', 'interventions']
const conflict = 'Attempt reference already saved with different details. Undo the entry and use a new reference.'
const readFailed = 'Unable to load attempts. Refresh to try again.'

function valid(row) {
  const named = value => typeof value === 'string' && value.trim() === value && value.length > 0 && value.length <= 180
  return row && attemptFields.every(key => named(row[key])) && sources.includes(row.source) &&
    ['', 'pick', 'carry', 'place', 'stop', 'unstarted'].includes(row.failure_stage) &&
    row.completed === !row.failure_stage && Number.isFinite(row.minutes) && row.minutes >= 0 &&
    Number.isInteger(row.interventions) && row.interventions >= 0 && row.interventions <= 2147483647
}

export function attemptBook(hostUrl, fetchImpl) {
  const url = hostUrl + '/api/moonrobo/job-observations'
  let saved = [], drafts = [], busy = false, status = '', unreadable = false
  const rows = () => [...saved, ...drafts]
  function message() {
    if (status) return status
    if (drafts.length) return 'Unsaved attempts. Save to the RoboBook or export a handoff before reloading.'
    if (unreadable) return readFailed
    return saved.length ? 'Saved attempts loaded.' : 'No saved attempts in this RoboBook.'
  }
  async function sync(write = false) {
    if (busy || (write && !drafts.length)) return
    busy = true
    status = write ? 'Saving attempts…' : 'Reading saved attempts…'
    try {
      const response = await fetchImpl(url, write ? {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ observations: drafts }),
      } : { method: 'GET', cache: 'no-store' })
      if (response.status === 409 && (await response.json()).code === 'observation-conflict') {
        status = conflict
        return
      }
      if (!response.ok) throw new Error()
      const { observations } = await response.json()
      if (!Array.isArray(observations) || !observations.every(valid)) throw new Error()
      const byRef = new Map(observations.map(row => [row.reference, row]))
      if (byRef.size !== observations.length) throw new Error()
      for (const draft of drafts) {
        const received = byRef.get(draft.reference)
        if (received && keys.some(key => received[key] !== draft[key])) { status = conflict; return }
        if (write && !received) throw new Error()
      }
      saved = observations
      drafts = drafts.filter(row => !byRef.has(row.reference))
      unreadable = false
      status = write ? 'Attempts saved to this RoboBook.' : ''
    } catch {
      if (!write) unreadable = true
      status = write ? 'Save failed. Retry or export the handoff.' : readFailed
    } finally {
      busy = false
    }
  }
  return {
    rows, message, sync,
    get busy() { return busy },
    get drafts() { return drafts.length },
    add(row) {
      if (busy || !valid(row)) return false
      if (rows().some(other => other.reference === row.reference)) {
        status = 'Use a unique attempt reference.'
        return false
      }
      drafts.push(row)
      status = ''
      return true
    },
    undo() {
      if (busy) return
      drafts.pop()
      status = ''
    },
  }
}
