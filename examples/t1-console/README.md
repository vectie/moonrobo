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
