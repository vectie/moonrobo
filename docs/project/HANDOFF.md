# MoonRobo handoff

## 2026-11-29 · MoonBit 1.0 RC1 migration

- The qualified compiler is `moonc v1.0.0-rc1+3c0520448`; distinguish the
  release candidate from a final 1.0.0 release. Native warning-denied checks
  include the learning and hardware packages but do not execute them.
- Preserve JSON field names when renaming newly reserved identifiers. The
  solver `solver_module`, pipeline `pipeline_module`, telemetry
  `analysis_method`, and capture `method_name` fields retain their original
  wire names through derive-field renames.
- Cancellation no longer follows ordinary `Error` catches. Resource cleanup
  uses `errdefer`; retain the real failure text for synchronous telemetry.
  Keep the Python scene owner alive even when only its child handles are read.
- Cockpit uses Rabbita 0.17.2 components and the supported command runtime.
  Legacy routine execution remains disabled. Test-only wire helpers live in
  white-box files. The 82 cockpit UI tests pass; root robot/hardware/training
  tests were not run.
- Detailed evidence and remaining suite-wide validation are tracked by
  `../../../lunanexa/output/moonbit1-suite-migration-20261128/` on this Mac.
  The pre-existing untracked MoonWatt prototype remains separate from migration
  commits; its JS compiler check and 44 pure tests were qualified independently.
