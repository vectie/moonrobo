# MoonRobo handoff

## 2026-12-12 · Reopening recorded work

- A timer tick used to discard slow execution replies. Let each live group
  finish. Invalidate it on deliberate refresh or a changed selection. Keep
  parsed evidence within one host request so missing feedback is detected
  on the next one.
- Reusing a native `<details>` by list position can expand someone else's
  receipt after filtering. Key by the record and check the single undated
  failure as well as a large book.
- Console tests must create their own book even when `target/` is absent.
  Running the receipt tests alone exposed an accidental dependency on other
  suites. Only native tests can use the USB monitor's entropy and port APIs.
  Use `moon test --target js main` in the cockpit to select the UI package.
- Legacy T1 `scheduled` counts recorded rows. Only a saved plan can identify
  missing reports. An observed non-start consumes its reference and counts
  toward active minutes.
- G1 scene and joint names can stay identical when an included mass changes.
  Compare the model actually loaded for each side. Debug and Release also
  produced different numeric replay hashes on the same actor. Match build
  profiles and keep the complete schedule for fixed studies and passes.
  See the [follow-up checks](../qualification/MOONROBO_AFTER_REFACTOR_20261212.md#follow-up-verification).

## 2026-12-12 · Receipt visibility

- A passing text lookup can still leave the operator looking at the wrong
  part of the page. After Review attempt and expanding Evidence references,
  the receipt began below the viewport on both laptop and phone. Measure
  visibility before any test helper scrolls. The [redesign proposal](COCKPIT_REDESIGN.md)
  records both layouts and the exact fixture.

## 2026-12-13 · Resuming cockpit work

- A recorded G1 research book may have a MoonData root and no workspace
  robot snapshot. Requesting that snapshot returned HTTP 500 and labelled
  valid experiments offline. Use the MoonData root for recorded views.
  Keep explicit links separate from URLs generated while browsing.
- A snapshot ID can occur on several attempts. Keep receipt, bridge,
  task and capture identity together. A failed refresh may retain pending
  rows for inspection. Clear them on book or robot changes and never
  carry forward a verified count or command authority from an old read.
- The default X value of 0.10 failed native number-input validation with
  the integer step. Check fractional axes and keyboard tab focus in the
  [operator smoke test](../../scripts/verify_operator.mjs).
- The picker can change before the workspace URL and book have caught up.
  In reload tests wait for both `robot=workspace` and the ready library.
  Check the simulator action on a first visit and the saved comparison
  action on return. At compact heights the secondary action can be below
  the fold.

## 2026-12-12 · Comparing evidence across attempts

- Reuse the host execution report for display. Saved flags can outlive the
  supporting files. Filename order mixes task ID and time. Older attempts
  can remain unresolved even when the newest one is verified. Keep the
  snapshot producer's telemetry source and the current refresh revision.
- Compare the same handset only. Fn/Pause ends the monitor before an
  accepted sample. R2 has 14 ordinary button checks plus that stop check.
  New panel records retain the send offset. Older ones have the reply offset.
- The T1 interruption stops the hand with a suspended object. Preserve
  recovery status and operator drafts after failed save acknowledgements.
  A matching attempt reference is idempotent only with identical details.
- G1 First difference picked frame one on 486 pairs. All lack a separate
  body digest despite a bound scene and joint map. Keep comparison status,
  replay bookmarks and scoring separate. See the [baseline](../qualification/MOONROBO_EVIDENCE_20261212.md)
  and [verification](MOONROBO_NEXT_DECISIONS.md#verification).

## 2026-12-12 · Operator workflow verification

- A status fetch used to dispatch a ready task. Keep passive responses
  separate from explicit steps. Ignore outdated approvals after draft edits.
  The host serializes Int64 times as decimal strings. A second stringify
  loses their display value. Zero means the turn has no usable timestamp.
- Rabbita can reuse adjacent divs across tabs. Use separate mount points
  for external UI and test switching from the library to G1 with both
  outcome reviews open. Recheck that an empty registry has no replay action.
- Test the shipped six-piece URDF in a real packaged application-data path.
  The local E1 assembly uses STL, while the seed uses OBJ and primitives.
  Asset URLs must be relative to the RoboBook, even under Application Support.
- A T1B2 hello cannot distinguish R2 TFT from R01 input-only. The status
  sent for poll N precedes sample N. Never use the simulated response as
  independent panel evidence. See the [operator guide](../OPERATOR_WORKFLOW.md).

## 2026-12-12 · Interpreting the cockpit

- The example snapshot builds a mock bridge with age zero. Verify the source
  before interpreting freshness. The gateway loop and product capability
  percentages have different denominators. A saved approval message can
  coexist with a blocked live runtime.
- Check both the outer workspace and the embedded simulator target. The E1
  example can open a T1 simulation. A packaged G1 results export can also
  coexist with an empty workspace registry. See the
  [read-only reproduction](../qualification/READ_ONLY_COCKPIT_20261212.md).

## General Robot Console R01

- `src/robot_console_sim` shares the R2 simulated input path and separates the
  T1 and E1 pose state. Include source, generation, monotonic sequence and
  capture time checks when presenting each simulated JPEG frame. A transport
  change must clear enable and require neutral before a new enable.
- `scripts/package_robot_console_sim.mbtx` packages the MoonBit JS engine with
  its standalone browser view. The R2 firmware builder's `--input-only`
  variant disables the SPI status display and keeps T1B2 on USB. The default
  still builds the R2 status-display firmware.

## PICO 4 adapter

- PICO Browser needs a trusted HTTPS origin for an immersive session over the
  LAN. The camera relay stays on loopback. The adapter terminates TLS and
  proxies only camera reads. Localhost works for the desktop preview.
- WebXR's forward axis is −Z. Convert the headset orientation relative to the
  trigger press so positive pan turns right and positive tilt looks down. Keep
  a fixed camera panel in view and freeze the simulated neck on tracking loss.
- The desktop demo and WebXR session share the same preview model. Connect
  physical input only through the neck controller's existing execution gate.

## T1 R2 carrier

- The Pico SDK path under `firmware/t1_console_r2/pico` uses manual TinyUSB
  servicing and a scanline-at-a-time TFT update during input polling. Keep
  the CDC transmit FIFO large enough to queue a whole T1B2 reply atomically.
  The MoonBit build validates boot2 and the Cortex-M0+ vectors before writing
  UF2 and replays reports emitted by the firmware's own host-built core.
- Keep the display's enable inhibition latched across sampled interruptions
  and link loss. A new Ready reply with Enable released clears the latch.

- For the current MCP23017, wire Y to GPB0 and leave GPA7/GPB7 unused. The
  carrier firmware remaps GPB0 to the same T1B2 button bit. The R1 adapter
  still uses the original two-axis input contract.
- The R2 USB command drives only the native fixture. Its simulation evidence
  carries planar travel, wrist position and gripper state. The replay command
  uses the same parser and sample path with no serial device. Check nonce and
  sequence order separately from the fixture because it holds its terminal
  watchdog state after a timeout.

## 2026-11-29 · Offline T1 clearance

- The compact viewport URDF parser expects double-quoted XML attributes. The
  T1 packaging export normalizes generated attributes before using it.
- Validate the URDF tree and raw vector components before sampling. The
  interactive viewport substitutes zero for an invalid numeric component.
- The clearance command evaluates named collision proxies through the viewport
  FK. Visual mesh placement and the internal drive/bearing section still need
  their own checks.

## 2026-11-29 · MoonBit 1.0 RC1 migration

- The qualified compiler is `moonc v1.0.0-rc1+3c0520448`. Distinguish the
  release candidate from a final 1.0.0 release. Native warning-denied checks
  include the learning and hardware packages but do not execute them.
- Preserve JSON field names when renaming newly reserved identifiers. The
  solver `solver_module`, pipeline `pipeline_module`, telemetry
  `analysis_method`, and capture `method_name` fields retain their original
  wire names through derive-field renames.
- Cancellation no longer follows ordinary `Error` catches. Resource cleanup
  uses `errdefer`. Retain the real failure text for synchronous telemetry.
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
  white-box files. The 82 cockpit UI tests pass. Root robot/hardware/training
  tests were not run.
- Detailed evidence and remaining suite-wide validation are tracked by
  `../../../lunanexa/output/moonbit1-suite-migration-20261128/` on this Mac.
  The pre-existing untracked MoonWatt prototype remains separate from migration
  commits. Its JS compiler check and 44 pure tests were qualified independently.

## 2026-12-01 · MuJoCo CPU upgrade check

- On macOS ARM64, both MuJoCo 3.3.7 and 4.0.1 ran the pinned Menagerie G1 CPU
  experiment through the Python provider and the MoonBit native CLI. The 11
  native physics and reference-direction tests passed on each version. Build
  each native candidate in a fresh target directory using headers from the
  exact shared library release.
- Repeated Python datasets matched byte for byte within each version. The
  datasets differed across versions, and the native position-control wave
  trial at seed 1 changed from 62 to 63 control steps before falling. Bind
  replay evidence to the engine release and scene assets. Reports are in the
  ignored `target/mujoco-upgrade-4.0.1/` directory. The CPU dependency pin and
  the separate Isaac Lab/Newton/MuJoCo Warp stack retain their current versions.
