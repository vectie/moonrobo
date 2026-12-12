// A draft lives for the cockpit session, including workspace remounts. Only
// Save posts rows. A refresh cannot replace a draft or double-count a retry.
export const conditions = ['object', 'route', 'finish']
export const attemptFields = ['reference', ...conditions]
export const sources = ['Manual', 'Simpler platform', 'Physical T1']
const keys = [...attemptFields, 'source', 'failure_stage', 'completed', 'minutes', 'interventions']
const conflict = 'Attempt reference already saved with different details. Undo the entry and use a new reference.'
const planConflict = 'Plan name or reference already in use. Undo the draft and refresh.'
const readFailed = 'Unable to load attempts. Refresh to try again.'
const named = value => typeof value === 'string' && value.trim() === value && value.length > 0 && value.length <= 180
const matches = (a, b, fields) => fields.every(k => a[k] === b[k])

function valid(row) {
  return row && attemptFields.every(key => named(row[key])) && sources.includes(row.source) &&
    ['', 'pick', 'carry', 'place', 'stop', 'unstarted'].includes(row.failure_stage) &&
    row.completed === !row.failure_stage && Number.isFinite(row.minutes) && row.minutes >= 0 &&
    Number.isInteger(row.interventions) && row.interventions >= 0 && row.interventions <= 2147483647
}

// Each named plan owns its references, even before the first observation.
export function assignments(plans) {
  const names = new Set(), refs = new Map()
  for (const plan of plans) {
    if (!plan || !named(plan.name) || names.has(plan.name) || !conditions.every(k => named(plan[k])) ||
        !Array.isArray(plan.attempts) || !plan.attempts.length) throw new Error('Invalid plan')
    names.add(plan.name)
    for (const attempt of plan.attempts) {
      if (!named(attempt?.reference) || refs.has(attempt.reference) || !sources.includes(attempt.source)) throw new Error('Invalid reference')
      const { name, object, route, finish } = plan
      refs.set(attempt.reference, { name, object, route, finish, source: attempt.source })
    }
  }
  return refs
}

function samePlan(a, b) {
  return matches(a, b, conditions) && a.attempts.length === b.attempts.length &&
    a.attempts.every((entry, i) => matches(entry, b.attempts[i], ['reference', 'source']))
}

export function attemptBook(hostUrl, fetchImpl) {
  const url = hostUrl + '/api/moonrobo/job-observations'
  let saved = [], drafts = [], busy = false, status = '', unreadable = false
  let plans = [], planDraft = null, refs = new Map()
  const rows = () => [...saved, ...drafts]
  function message() {
    if (status) return status
    if (planDraft) return 'Unsaved plan. Save or undo before recording attempts.'
    if (drafts.length) return 'Unsaved attempts. Save to the RoboBook or export a handoff before reloading.'
    if (unreadable) return readFailed
    return saved.length || plans.length ? 'Saved attempts loaded.' : 'No saved attempts in this RoboBook.'
  }
  async function sync(write = false) {
    if (busy || (write && !drafts.length && !planDraft)) return
    busy = true
    status = write ? 'Saving attempts…' : 'Reading saved attempts…'
    try {
      const response = await fetchImpl(url, write ? {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ observations: drafts, plans: planDraft ? [planDraft] : undefined }),
      } : { method: 'GET', cache: 'no-store' })
      if (response.status === 409 && (await response.json()).code === 'observation-conflict') {
        status = planDraft ? planConflict : conflict
        return
      }
      if (!response.ok) throw new Error()
      const { observations, plans: receivedPlans = [] } = await response.json()
      if (!Array.isArray(observations) || !observations.every(valid) || !Array.isArray(receivedPlans)) throw new Error()
      const assigned = assignments(receivedPlans)
      const byRef = new Map(observations.map(row => [row.reference, row]))
      if (byRef.size !== observations.length) throw new Error()
      const loadedPlans = new Map(receivedPlans.map(plan => [plan.name, plan]))
      if (!plans.every(plan => loadedPlans.has(plan.name) && samePlan(plan, loadedPlans.get(plan.name)))) throw new Error()
      const aligned = row => !assigned.has(row.reference) || matches(row, assigned.get(row.reference), [...conditions, 'source'])
      if (!observations.every(aligned)) throw new Error()
      const acknowledged = planDraft && loadedPlans.get(planDraft.name)
      if (planDraft) {
        if (acknowledged ? !samePlan(planDraft, acknowledged) :
          planDraft.attempts.some(a => assigned.has(a.reference) || byRef.has(a.reference))) { status = planConflict; return }
        if (write && !acknowledged) throw new Error()
      }
      for (const draft of drafts) {
        const received = byRef.get(draft.reference)
        if (refs.has(draft.reference) !== assigned.has(draft.reference) ||
            !aligned(draft) || (received && !matches(draft, received, keys))) {
          status = conflict
          return
        }
        if (write && !received) throw new Error()
      }
      saved = observations
      plans = receivedPlans
      refs = assigned
      if (acknowledged) planDraft = null
      drafts = drafts.filter(row => !byRef.has(row.reference))
      unreadable = false
      status = !write ? '' : acknowledged ? 'Plan saved to this RoboBook.' : 'Attempts saved to this RoboBook.'
      return true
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
    get savedReferences() { return new Set(saved.map(row => row.reference)) },
    get plans() { return plans },
    get planDraft() { return planDraft },
    get assignments() { return refs },
    plan(plan) {
      if (busy || planDraft) return false
      if (drafts.length) { status = 'Save or undo the current drafts first.'; return false }
      try {
        assignments([...plans, plan])
        const recorded = new Set(saved.map(row => row.reference))
        if (plan.attempts.some(a => recorded.has(a.reference))) throw new Error()
      } catch {
        status = 'Use a unique plan name and at least one new attempt reference.'
        return false
      }
      planDraft = plan
      status = ''
      return true
    },
    add(row, planned = false) {
      if (busy || planDraft || !valid(row)) return false
      const expected = refs.get(row.reference)
      if (!!expected !== planned || (planned && !matches(row, expected, [...conditions, 'source']))) {
        status = 'Use a unique attempt reference.'
        return false
      }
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
      if (planDraft) planDraft = null
      else drafts.pop()
      status = ''
    },
  }
}
