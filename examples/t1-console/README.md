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
reference are operator declarations. The monitor independently checks
the board ID and protocol and captures the replies.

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
* Note the sequence while looking at the panel, or identify it from an
  independently timed recording. Record the observed state with the second
  command using Ready, Enabled, Unverified, Blank or Other. The receipt
  links the poll offset, sent indication and observation entry time.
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
