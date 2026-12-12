// Import only the evidence fields used here. The originals also contain bench
// paths and operator notes which do not belong in a public cockpit bundle.
import { active_ms, independent_position_feedback_audit_passed, command_writers_created,
  powered_takeover_qualified as shadowQualified, sha256 as shadowHashes } from '../../docs/evidence/e1-position-hold-shadow-20261123.json'
import { requested_active_ms, wire_duration_ms, hold_completed, automatic_retry_performed,
  guard_stop_reason, powered_takeover_qualified, successful_hold_handback_receipt_issued,
  sha256 as trialHashes } from '../../docs/evidence/e1-position-hold-trial-20261123.json'

export function holdReview() {
  const shadow = { active_ms, independent_position_feedback_audit_passed, command_writers_created,
    powered_takeover_qualified: shadowQualified, sha256: shadowHashes }
  const trial = { requested_active_ms, wire_duration_ms, hold_completed, automatic_retry_performed,
    guard_stop_reason, powered_takeover_qualified, successful_hold_handback_receipt_issued, sha256: trialHashes }
  const reproduced = active_ms === 15000 && independent_position_feedback_audit_passed === true &&
    command_writers_created === false && shadowQualified === false && requested_active_ms === 1000 &&
    wire_duration_ms > 0 && wire_duration_ms < requested_active_ms && hold_completed === false &&
    guard_stop_reason === 'stationary joint outside tolerance' && automatic_retry_performed === false &&
    powered_takeover_qualified === false && successful_hold_handback_receipt_issued === false
  return { issue: 'e1-hold-leg-drift', owner: 'controls', reopen: 'Review offline drift and handback evidence',
    date: '2026-11-23', shadow, trial, reproduced, expected: 'Shadow does not establish physical takeover' }
}
