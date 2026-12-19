# Phase 5 · E1 supported left elbow, 19 December 2026

**Blocked before takeover.** The operator confirmed support, clearance and a
supervisor at the stop. MoonRobo read the E1 through Atlas, created no motor
or mode writer and sent no commands. No live shadow, powered trial, physical
stop or factory handback was completed. There is no execution or handback
receipt. The [evidence record](../evidence/e1-supported-elbow-preflight-20261219.json)
identifies the private logs and the profiles used for comparison.

## What the E1 reported

Three receive-only checks collected 666, 660 and 662 status samples. A
separate 18.5 s observation collected 6,167. All 8,155 samples had the
expected 24 ordered SDK records, finite positions and velocities, and
zero motor error flags. The readers found one status source and no competing
command publisher. Discovery does not identify the physical control mode.

Each of the four saved final samples had the same right knee reading.
Two separate joint recordings confirmed it across 475 distinct timestamps.
The first had 251 complete poses over 22.641 s. A termination message
overwrote the start of its first row, which was excluded. The second used
a bounded capture of 224 intact poses over 19.450 s. These are downsampled
observations. They cannot establish packet continuity for an active trial.

| SDK slot | Observation | Effect on the supported trial |
| --- | --- | --- |
| 19, right knee | +0.18177318572998047 rad (+10.415°) | Inside the ordinary SDK range. The November profile requires −0.00476837158203125 rad (−0.273°) exactly. |
| 3, left elbow | 474 poses at −0.00019073486328125 rad and one at +0.00019073486328125 rad | Both round to 0.0° at one decimal. The positive sample exceeds the extension limit by 0.01093°. |

The [supported planner](../../cmd/e1_commission/supported_elbow.mbt) checks
the [measured pose](../../src/e1_actor_elbows/current_pose.mbt) before
creating the trial in either mode. The [November exception](../E1_CURRENT_POSE_COMMISSIONING_20261123.md)
covers one raw reading. The [5° allowance](../E1_SUPPORTED_ELBOW_5DEG_20261123.md)
applies to tracking and drift after admission. The two baselines differ
by 10.688°. Neither measurement authorizes any leg movement.

## Offline checks

The local release planner ran with `--shadow` and no sender. The first
check repeated the last 24 motor records from `passive.json` with synthetic
3 ms timing using [the replay utility](../../deploy/e1/replay_input.mbtx).
This isolates the pose decision. It supplies no live timing evidence.

| Input | Planner output |
| --- | --- |
| Frozen measured snapshot | One knee mismatch stop, zero targets |
| Buffered synthetic input that expired | One stale telemetry stop, zero targets |
| Synthetic stream cut after 2,000 packets | 386 shadow targets, one terminal end-of-stream stop, no completion report |
| Full synthetic reference | 1,622 shadow targets in 18,501 ms. Only slot 3 changed. −5° at frame 375, exact target return at frame 750, one completion stop. |

The elbow regression checks both observed signs, including a latched stop
on crossing zero. The [handback test](../../deploy/e1/handback_schema_test.mbtx)
checks a synthetic completed hold and six rejection cases. A supported
elbow session cannot issue the ordinary hold receipt. No test here measures
powered following, stopping distance or factory control after disconnect.

The native workspace reported 1,841 passes with macOS Accelerate selected
for MoonNum. Six optional fixture checks printed skips. Separate runs
passed 43 driver tests, 13 network-free Atlas validator tests, the handback
schema test and 26 cockpit rehearsal tests with the November elbow archive.
The changes only affect diagnostics and tests. Joint limits, gains and
the pose admission rule are unchanged.

## Before the next attempt

Reassess the supported stance and elbow extension against the commissioning
procedure. Do not use the old knee value as a target, round the elbow into
range or reuse the November shadow receipt. The Atlas launcher's packet
capture also needs local terminal authentication, unavailable in this SSH
session. The controller, profiles and permissions on Atlas were unchanged.

A future attempt needs a fresh preflight and live shadow for the assessed
setup. Record actual tracking, stop, disconnect and the local operator's
factory-control observation separately before advancing to a free reach.
