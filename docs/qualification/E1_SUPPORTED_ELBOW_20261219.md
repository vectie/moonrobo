# Phase 5 · E1 supported left elbow, 19 December 2026

## Whole-body takeover review

**No motor or mode commands were sent.** MoonRobo observed the E1 without
taking control. Powered hold, left-hand lift, stop and handback remain unverified.

### What happened at the earlier switches

Both November Ethernet captures show the first outgoing motor frame
before the mode request. The first changed left shoulder roll is timed
from that request to an incoming status packet on the same Atlas clock.

| Supported 5° run | First motor frame, epoch s | Mode request, epoch s | Lead | First changed roll |
| --- | ---: | ---: | ---: | ---: |
| 1 | 1795421336.207936 | 1795421336.207983 | 47 µs | 15.231 ms, packet 6022854 |
| 2 | 1795421689.530858 | 1795421689.530908 | 50 µs | 20.289 ms, packet 6145982 |

This establishes wire order only. Neither capture identifies the firmware
cycle that changed ownership. The subsequent [shoulder movement](#shoulder-movement-before-the-elbow-fold)
preceded the first elbow change in both trials.

### What the transfer calculation resolves

The [offline reviewer](../../cmd/e1_elbow_shadow/hold_transfer.mbt)
expresses the outgoing proportional and derivative terms around one
measured pose, preserving the old response to position and speed errors.
It uses the existing [effort match](../../src/e1_elbow_control/holding_effort.mbt)
as the endpoint. A quintic blend changes stiffness, damping and feedforward
together over the three-second replay. Both endpoints have the same modeled
effort at the initial position and velocity. All intermediate blends retain
that effort at that state. The reviewer never sends a command.

The [regression](../../cmd/e1_elbow_shadow/hold_transfer_wbtest.mbt)
uses the measured left shoulder and the known MoonRobo command at proposal
20 from each November trial. A hypothetical second takeover that copied
the angles and cleared the holding bias would reduce modeled left shoulder
effort by 1.469 and 1.488 Nm. With the matched transfer the difference at
the tested points was below 10⁻¹² Nm. These are calculations after MoonRobo
had taken control. They do not measure the original factory effort or
predict the physical joint trajectory.

### Current E1 measurements

The receive-only inventory exposed robot status, with motor and mode
topics on the subscription side. It supplied neither active target angles
nor gains. Of 3,465 consecutive status packets (3215247–3218711), 2,697
reported zero torque for all 23 physical joints. At packets 3215250 and
3215251, left roll position and velocity were identical while reported
torque went from 0 to 0.369 Nm. These values have no command provenance.

Capture `cap-e1-d455-1797692308144` recorded 300 images at 29.964 fps.
The first five had no paired pose. All remaining 295 matched the
corresponding raw status timestamps and all 23 positions. The second
status trace contained 11,013 consecutive packets with zero motor error
flags. The camera observed the room. No hand lift was recorded.

Starting with frame 75 (packet 3378369), the [three-second offline review](../../deploy/e1/README.md)
kept 23 position targets fixed for 151 samples. The existing detector
confirmed 10 isolated ankle recoveries. The largest accepted change in
measured position was 0.022°. Both rolls remained at −4.688° left and
+3.355° right, outside the [E1 joint table](https://web.noetixrobotics.com/docs/%E9%80%9A%E7%94%A8%E4%BA%BA%E5%BD%A2%E6%9C%BA%E5%99%A8%E4%BA%BA/E1%20%E7%BB%BC%E5%90%88%E4%BD%BF%E7%94%A8%E6%96%87%E6%A1%A3/).
With no outgoing command, `modeled_transfer` was null. This leaves the
factory handover and the unit's shoulder mapping unresolved. The existing
elbow sender does not support a four-axis LookAtHand lift.

## Supported hold and slow 90° replay

**The powered hold did not start. The 90° movement ran only in simulation.**
The [new observation](../evidence/e1-supported-hold90-20261219.json)
uses 194 seconds of fresh E1 feedback. The Atlas subscriber created no
motor or mode writer. Its CycloneDDS trace contained 67,625 consecutive
status packets with zero motor error flags. The application consumed
66,771 samples before closing. The separate receive-only checks before
and after observation passed with 691 and 690 samples. This run used
an application trace. The independent Ethernet audit below belongs to
the earlier run.

After one second, packet 1739278 established the natural starting pose.
The supported planner, run locally with no sender, stopped at shoulder
slots 1 and 12 before emitting any target. Their signed readings remained
−4.623° and +1.475°. Neither angle changed during the hold window.

| Check | Outcome |
| --- | --- |
| Three-second supported hold replay | 260 feedback updates, 12 confirmed ankle recoveries, 0.022° maximum accepted leg drift, zero elbow drift |
| Slow fold with the recorded elbow | Following check stopped at 13.661 s after 683 candidate frames. The uncommanded elbow remained still as the reference passed −5°. |
| Slow fold with simulated elbow tracking | All 9,001 frames over 180 s. The reference reached −90° relative to the starting angle and returned exactly. All 108,012 leg targets stayed fixed. |
| Feedback after the replay window | The next three seconds contained 1,039 status records. The observer cannot verify factory ownership. |

The hold computes leg compensation. The suspended `elbow90` planner
uses fixed motor records for the other joints. The replay shares the
measured pose across these calculations and produces no command stream
or admission receipt. A stationary observation cannot verify a powered
hold, physical stop or factory handback.

## Earlier result · Natural stance on the live E1

**The knee check passed. Both shoulder targets remain outside SDK travel.**
The [new capture](../evidence/e1-supported-natural-shadow-20261219.json)
used the supported planner from `7d5de4e3` in an isolated Atlas build.
The installed November controller and sender were left in place. The
updated native sender was tested separately without connecting it to E1.

After one stationary second, packet 1304586 established the baseline.
Both knees were in their ordinary SDK range at +9.672° and +10.437°.
The right knee varied by one reported increment across the capture.
The left elbow started at −0.01093° and stayed there.

| Shoulder roll | Earlier capture | New capture | Change during new trial |
| --- | ---: | ---: | ---: |
| Left, SDK 1 | −4.579° | −4.623° | 0° |
| Right, SDK 12 | +1.475° | +1.475° | 0° |

The fresh readings define zero **change** for this run. They do not
determine encoder calibration. The new left reading was −0.0806818 rad,
below the [assembly model](../../ui/rabbita-cockpit/public/e1/assets/scene.xml)
minimum of −0.08 rad. The [Noetix SDK](https://web.noetixrobotics.com/docs/%E9%80%9A%E7%94%A8%E4%BA%BA%E5%BD%A2%E6%9C%BA%E5%99%A8%E4%BA%BA/E1%20SDK%E5%BC%80%E5%8F%91%E6%8C%87%E5%8D%97/)
specifies 0° to 135° left and −135° to 0° right. The 0.039° discrepancy
with the assembly model alone cannot locate the physical stop. The
full-body hold commands both shoulder positions with gain. Substituting
zero would also request a real movement.

### Shoulder movement before the elbow fold

The two [November powered trials](../E1_SUPPORTED_ELBOW_5DEG_20261123.md)
kept the shoulder targets fixed. Both recorded their largest left roll
change during the initial three-second hold. Times below are measured
from the planner's first proposal, using the feedback recorded with
each proposal in `targets.ndjson`.

| Run | Left roll start | First change over 1° | Largest signed change | First changed elbow target |
| --- | ---: | ---: | ---: | ---: |
| 1 | −2.568° | 128 ms | −1.683° at 230 ms | 3,030 ms |
| 2 | −2.612° | 127 ms | −1.705° at 232 ms | 3,021 ms |

Both changes fit the operator's 5° relative allowance. The new starting
position is already more negative than either trial's lowest reading.
These recordings do not establish how much travel remains at this stance.
Reducing the elbow fold would leave the initial hold unchanged.

### December observation and stop

The live observation completed 18.502 seconds and 1,607 guarded updates
through frame 750. The internal reference reached −5° and returned to
zero. The detector confirmed recovery of 103 isolated ankle samples.
Maximum accepted leg change was 0.02186°. Replay used the same start
and end packets and reproduced the stance and return. The recorded
arrival clock yielded 1,606 updates, one fewer than the live planner.

The planner emitted one stop and zero targets. Its nonzero exit and
`software_stage_completed = false` indicate that the observation could
not qualify the hold. Atlas captured 10,705 Ethernet packets with zero
kernel drops. The independent decoder matched 759,240 motor fields on
10,545 consecutive samples. No motor or mode writer was created. The
next three seconds contained 1,040 more status records within that capture.
The final receive-only preflight passed with 690 samples.

The disconnected planner rejected this recording before any target.
The shadow audit and handback tool both rejected the stopped session.
No powered tracking, physical stop or factory handback was exercised.
For a powered run, obtain a supported stance within SDK travel or a
verified Noetix mapping for this unit, then repeat the live shadow.

## Earlier Ethernet capture and natural standing pose

**Atlas capture verified. Normal SDK commissioning remains blocked.**
The operator identified the natural standing pose as the starting point.
The [measured baseline and audit](../evidence/e1-sdk-stance-20261219.json)
retain all 23 physical positions in SDK order from packet 825369. The
reserved record is excluded. No encoder setting, gain or target was changed.

The earlier replay checked leg travel and elbow motion. A hold also sends
positions for both shoulders. In the full [Noetix E1 SDK joint table](https://web.noetixrobotics.com/docs/%E9%80%9A%E7%94%A8%E4%BA%BA%E5%BD%A2%E6%9C%BA%E5%99%A8%E4%BA%BA/E1%20SDK%E5%BC%80%E5%8F%91%E6%8C%87%E5%8D%97/),
two positions fall outside the published intervals.

| Joint | Natural start | SDK travel | Recorded change |
| --- | ---: | ---: | ---: |
| Left shoulder roll, SDK 1 | −4.579° | 0° to +135° | 0° |
| Right shoulder roll, SDK 12 | +1.475° | −135° to 0° | 0° |

Both readings were constant across all 10,450 status samples. They fit the
[assembly model](../E1_COMMISSIONING_FINDINGS.md#shoulder-offsets-and-ankle-telemetry).
The model does not specify this unit's mapping from raw feedback to accepted
setpoints. Setting either angle to zero would command a change. Keep the
signed observation as the baseline. For powered commissioning, resolve the
mapping with Noetix or verify a supported stance within the published ranges.

### Evidence from the E1

The operator authenticated `sudo` in the Atlas terminal. The deployed
receive-only supported shadow captured 10,610 Ethernet packets on `eno1`
with zero kernel drops. The independent decoder matched all 752,400
position, velocity and torque fields across sequences 825022–835471.
The outbound capture contained DDS built-in writers only. The launcher
used a file sink and created no motor or mode publishers.

The deployed planner stopped on the November knee exception before its
first target. There were zero mode requests and zero motor frames.
The next three seconds included 1,087 status samples. The final
receive-only preflight passed with 689 samples. This establishes
continued feedback after the planner exited. The E1 never transferred
control. A physical stop and operator handback remain untested.

### Replay from the current baseline

The local normal-range review replayed 18.5 s from the measured stance.
The left elbow started at −0.01093°. Only its simulated position target
changed, peaking at a −5° offset and returning exactly to the starting
target. The measured elbow stayed still. The detector confirmed recovery
of 90 isolated ankle samples. Maximum accepted leg drift was 0.715°.
The new report separates the reference return from
`stance.within_sdk_ranges = false`.

The release build reproduced the same report. A recording cut at 5,000
packets produced no completion report. The handback tool rejected a copy
of the stopped shadow session and issued no receipt. Capture access was
session-scoped. No persistent privilege or controller changes were made on Atlas.

## Initial preflight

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

## Conditions after the initial check

Reassess the supported stance and elbow extension against the commissioning
procedure. Do not use the old knee value as a target, round the elbow into
range or reuse the November shadow receipt. The Atlas launcher's packet
capture also needs local terminal authentication, unavailable in this SSH
session. The controller, profiles and permissions on Atlas were unchanged.

A future attempt needs a fresh preflight and live shadow for the assessed
setup. Record actual tracking, stop, disconnect and the local operator's
factory-control observation separately before advancing to a free reach.

## Follow-up · Fresh stance and full-rate replay

The [second observation](../evidence/e1-stance-review-20261219.json)
separates two questions. Are the legs within ordinary SDK travel and
stable enough to replay the fold? **Yes, on this recording.** Can the
deployed controller accept this pose? **No.** Its measured-pose profile
was made for a particular negative right-knee reading. Using that angle
as the desired posture for every supported E1 would be a mistake.

The initial and final discovery checks received 687 and 690 samples
respectively. Neither saw a competing publisher. On Atlas the CycloneDDS
subscriber logged 8,325 consecutive status packets in 24.003 s. The
observer processed 8,239 samples in its own window. These counts overlap.
The last packet's positions, velocities and error flags matched the
observer's last sample for all 24 slots. No motor errors were reported.

| Measured quantity | Result |
| --- | --- |
| Left knee | +9.650° to +9.672° |
| Right knee | +10.415° to +10.437° |
| Left elbow | −0.01093° in every packet of this window |
| Largest accepted leg change during replay | 0.715° |
| Ankle samples withheld and confirmed recovered during replay | 92 |

The one positive elbow reading in the earlier observation remains in that
record. A quiet interval cannot establish clearance for future motion.
The 228-pose mirror showed ankle changes as large as 11.22°. Only the
consecutive packets allowed the existing detector to check the next sample
for recovery. No smoothing, changes to limits or encoder writes were used.

The [offline review](../../cmd/e1_elbow_shadow/supported_review.mbt)
uses a fresh second of telemetry, checks ordinary SDK leg travel and
replays the supported controller in recorded time. It completed 1,598
updates with a −5° peak and zero final reference offset. The recorded
elbow remained stationary. Cutting the recording after 4,900 packets
stopped the replay without producing a completion report.

Replaying the same recording through the installed Atlas planner with
rebased arrival times emitted one knee-mismatch stop and zero targets.
No sender was attached. This confirms a commissioning mismatch even
when the ordinary SDK check succeeds.

Atlas denied direct capture on `eno1`. The [CycloneDDS trace](https://cyclonedds.io/docs/cyclonedds/latest/config/config_file_reference.html)
uses reconstructed packet headers. It can establish the status payloads
received by that participant. Independent wire capture still requires
authentication in the stage's terminal. The installed planner and transport
both require the November exception. A supported trial from this stance
needs a commissioned nominal-stance path with a fresh live shadow.
Powered tracking, physical stop and operator handback remain open.
