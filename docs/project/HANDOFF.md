# MoonRobo handoff

## PICO 4 adapter

- PICO Browser needs a trusted HTTPS origin for an immersive session over the
  LAN. The camera relay stays on loopback. The adapter terminates TLS and
  proxies only camera reads. Localhost works for the desktop preview.
- WebXR's forward axis is −Z. Convert the headset orientation relative to the
  trigger press so positive pan turns right and positive tilt looks down. Keep
  a fixed camera panel in view and freeze the simulated neck on tracking loss.
- The desktop demo and WebXR session share the same preview model. Connect
  physical input only through the neck controller's existing execution gate.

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
- MoonBit workspace builds put native executables under
  `_build/native/debug/build/vectie/moonrobo/cmd/`. Compare the bundle's
  paths with the artifact paths printed by Moon when upgrading the toolchain.
  Lepusa places executable resources beside the launcher in `Contents/MacOS`
  and keeps static UI and seed data in `Contents/Resources`.
- Vite emits the offline console as a static asset from the shared simulator
  engine. The D455 viewer belongs to the loopback relay because its stream
  and status URLs are relative to that origin.
- The desktop loopback listener can reopen a port with closed TCP connections
  in TIME_WAIT. Keep the active-listener check before enabling address reuse.
  BSD can otherwise bind a loopback address beside an active wildcard listener.
- Cockpit uses Rabbita 0.17.2 components and the supported command runtime.
  Legacy routine execution remains disabled. Test-only wire helpers live in
  white-box files. The 82 cockpit UI tests pass; root robot/hardware/training
  tests were not run.
- Detailed evidence and remaining suite-wide validation are tracked by
  `../../../lunanexa/output/moonbit1-suite-migration-20261128/` on this Mac.
  The pre-existing untracked MoonWatt prototype remains separate from migration
  commits; its JS compiler check and 44 pure tests were qualified independently.
