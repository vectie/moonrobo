# Vectie T1 handheld console R0 replay

Run the example from MoonRobo’s root.

~~~sh
moon run cmd/t1_console_sim -- examples/t1-console/replay.json
moon test --target native src/t1_console_sim
~~~

The replay accepts an ordered JSON array. A `sample` has a monotonic simulator
`at_ms` and a report containing `sequence`, `x`, `y`, `enable`, `grip`
and `pause`. Axes are signed integers from −1000 to +1000. The three
switch fields are logical booleans. A `tick` with `at_ms` lets the virtual
watchdog run without a sample. A `disconnect` ends the session.

This example starts with Enable already held, then observes a neutral release
and a new squeeze. Two enabled samples move the simulated cursor, and a held
Grip toggles once. Release produces no step. The tick reaches the 100 ms
timeout and the following held report produces no step. The final disconnect
preserves the position of (1150, −250) µm.

The package uses a rectangular simulated workspace and one bounded position
increment per accepted report. A separate USB input adapter, fixed-rate motion
limits, a reviewed fixture gate and measured stop response are needed before
the console can drive a physical T1. The replay uses file input and simulated
outputs.

## R2 wire replay

```sh
moon run --target native cmd/t1_console_bench -- --r2-replay examples/t1-console/r2-wire-replay.json
```

The capture pairs each T1B2 reply with the poll nonce and host timestamp.
Nonces must be unique and reply sequences must increase, including after a
watchdog timeout. The example records Ready, Enabled, two simulated steps,
a release, and a final timeout. It finishes at 920 µm along the X axis.

## Save a bench check in a RoboBook

Open **Robot → Simulator → Check console** to review saved checks. The
cockpit only reads records. Its bundled R2 wire replay runs locally and
cannot open a USB device. Changing simulation targets has no effect on
the recorded handset or the physical robot.

On the named bench host, copy this inventory to a local JSON file and
replace the example values with the USB inventory and the actual
assembly record. The host, USB identity, firmware and MoonLink build
reference are operator declarations. Use four hexadecimal digits each for
the expected vendor and product ID in `usb_identity` (`VID:PID`). Legacy
free-text descriptions remain readable but cannot establish a match.

```json
{
  "host": "bench-name",
  "enumeration": "absent",
  "usb_identity": "",
  "board_id": "",
  "revision": "unknown",
  "firmware": "",
  "moonlink_build": "",
  "port": "",
  "seconds": 5
}
```

```sh
moon run --target native cmd/t1_console_bench -- --record BOOK inventory.json
moon run --target native cmd/t1_console_bench -- --observe BOOK CHECK_ID SEQUENCE Ready
```

* An inventory of `absent`, `bootloader` or `wrong-device` or an assembly
  revision of `unknown` records the blocker and exits unsuccessfully without
  opening the port. Supply the observed USB identity unless absent.
* Only use `present` with a known assembly after checking the inventory.
  Supply the exact USB CDC port, 16 lowercase hex board ID, firmware and
  MoonLink build reference. Use R1 for OLED, R2 for TFT and R01 for
  input-only. R2 and R01 both use T1B2. Saved sessions last 1–60 seconds.
  The original streaming options remain available.
* For a named CDC port, the recorder reads USB descriptors using macOS
  `ioreg` or Linux `udevadm` before opening the port. A missing port, a
  different VID/PID or an R2/R01 product that conflicts with the declared
  assembly stops the check before any poll. Unavailable metadata leaves
  USB identity unverified. The monitor separately checks the protocol and
  board ID in the actual HELLO before it sends any sample request.
* Note the sequence while looking at the panel, or identify it from an
  independently timed recording. Record the observed state with the second
  command using Ready, Enabled, Unverified, Blank or Other. The receipt
  links the poll send offset, reply offset, sent indication and observation
  entry time. Older captures have only the reply offset.
  Local faults may override the sent indication. No observation leaves the
  display unverified. R01 rejects this step. Its separate video display
  still needs its own test.
* Save the check ID even after an error. A failed check returns a nonzero
  exit code. Inspect the terminal reason before considering another session.
  Raw events live under BOOK/moondata as SHA-256 blobs. Immutable receipts
  and panel annotations are in BOOK/runs/console-checks. The read-only
  endpoint GET /api/moonrobo/console-checks checks digests and excludes
  damaged entries. Hashes detect changes and do not authenticate a person.
  Keep these local files private when sharing a RoboBook.

## Interpret one saved check

Select the host, revision, board ID and capture time in **Saved bench checks**.
Configuration changes are relative to the newest inventory for the same
board ID. A different handset in the same book cannot change that comparison.
Firmware and MoonLink references still come from the inventory.

Expand **Control coverage** for that session. A neutral stream alone
demonstrates a link. For each stick axis the monitor looks for neutral
(−80 through +80), travel beyond the deadband in both directions and
a return to neutral. For each ordinary button it looks for an initial
release, a press and a final release. R1 has two axes plus Enable and Grip.
R2 and R01 have four axes and fourteen ordinary buttons. Fn/Pause stops
the session and needs a separate check. These counts describe observed
inputs only. They cannot verify calibration, panel pixels or robot motion.
