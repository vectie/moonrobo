# LookAtHand on E1 · 19 December 2026

**Both arms passed in simulation. The physical arm did not move under
MoonRobo control.** The inspected D455 frame shows the room without a hand.
[Operator steps](../OPERATOR_WORKFLOW.md#how-do-i-see-the-hand-from-the-e1s-point-of-view)

## Direct ELF feedback · 24 December

After the Ethernet cable moved, E1 (`192.168.55.102`) sent status
directly to ELF (`eth0`, `192.168.55.101/24`, 1 Gbit/s link).
Wi-Fi retained `192.168.2.192` and its default route. Atlas
(`192.168.2.191`) no longer had carrier on `eno1`. The [installed package](../../deploy/e1/README.md#direct-elf-opening)
contains the telemetry reader and the MoonRobo core.

A separate status read collected 301 healthy samples. The latest
24 records, including reserved slot 23, had zero motor error codes.
The final installed build then returned the following opening receipts.
Each run submitted one newly received status after discovery and preparation.

| Run | Healthy samples | Receiver to reference | Exact positions and timestamp |
| --- | ---: | ---: | --- |
| 1 | 593 | 1.733 ms | 23 of 23, yes |
| 2 | 592 | 1.678 ms | 23 of 23, yes |
| 3 | 590 | 1.729 ms | 23 of 23, yes |
| After removing build files | 592 | 1.746 ms | 23 of 23, yes |

Times cover the local sample handling and reference exchange on ELF.
They exclude network transit, camera latency and actuator response.
The last source stamp was `1798122108889164286`. All four rows agreed
on left shoulder roll −5.388°, right shoulder roll +1.475° and left
elbow pitch +0.011°. The SDK comparison identified the two shoulders.
The requested zero endpoint included the elbow as well. The first
reference preserved the signs and values of every joint.

The direct observation pipeline delivered 328 distinct source stamps
over 8.593 s. Each event matched the input time and all 23 angles
after the name-to-ID join. The final mirror file also matched the
last input. Ending the reader produced `end-of-stream` on `eth0`.
The first status timestamp and local mirror time differed by about
1,591 s. These two clocks cannot measure one-way latency.

No mode request or motor command was sent. The software task stopped
after the opening reference. The run did not test load transfer,
ten-second physical return, handback or hand visibility. The camera
measurements below predate the cable change.

## Arm recovery and opening check · 24 December

**The ARM64 software session completed. Physical control stayed with
the existing owner.** The earlier full-body reading identified three
differences from the left-arm ready pose.

| SDK slot | Joint | Opening | Nearest ready angle |
| --- | --- | ---: | ---: |
| 1 | Left shoulder roll | −4.623° | 0° |
| 3 | Left elbow pitch | +0.011° | 0° |
| 12 | Right shoulder roll | +1.475° | 0° |

The [E1 table](https://web.noetixrobotics.com/docs/%E9%80%9A%E7%94%A8%E4%BA%BA%E5%BD%A2%E6%9C%BA%E5%99%A8%E4%BA%BA/E1%20%E7%BB%BC%E5%90%88%E4%BD%BF%E7%94%A8%E6%96%87%E6%A1%A3/)
allows positive left elbow pitch up to 10°. The January sender stops at
zero. Atlas retired the standalone stationary check with the `hold`
stage later that day. [ELF reference capture](../../firmware/e1/README.md#one-measured-reference)
keeps measured angles unchanged. The supported 5° fold still reserves
5° of travel below the opening.
The sender still compares the original seed, feedback and target.

On ELF the [left-hand bench](../../firmware/e1/README.md#left-hand-bench)
used a fresh preflight snapshot. Software joints followed one tick behind.
The session held for 500 ms, ran the ten-second boundary line, confirmed
the returned row and started the lift at 11.02 s. Both projected endpoints
first entered the estimated image 8.90 s into the lift. At the top the
wrist projected to (272, 328) and the tip to (362, 168). After 50 dwell
samples the model returned to the ready pose. The adapter acknowledged
software release at 42.52 s on the simulated clock.

During the live run, Atlas received the ELF observer's first feedback
event over the management LAN. The [retired sender check](../../deploy/e1/README.md#direct-elf-opening)
returned the same source timestamp and slots 1, 3 and 12. All 896 ELF
observations across 20.354 s identified those same slots. Direct status
checks before and after collected 672 and 669 samples with no motor errors.
The D455 recorded 300 frames at 29.96 fps. Each matched a distinct ELF
sample on all 23 positions. Absolute skew was 6 / 11 ms p50 / p95.
The hand remained outside the observed view.

Only feedback reached the sender's interval check. A calculated endpoint
cannot replace the starting measurement. The current interface has no
powered recovery from these angles or four-axis LookAtHand stage.
No mode request, powered hold, lift, physical stop or handback occurred.

## Atlas to ELF feedback and D455 · 24 December

**Live feedback and recording passed. Powered hold and LookAtHand remain
untested.** Atlas reported carrier and 1 Gbit/s on `eno1`. One receiver
read E1 status. The [ELF core](../../firmware/e1/README.md#paired-d455-observation)
ran on the camera board, receiving the named mirror directly from Atlas
over SSH. The Mac recorded the D455 and a second view of the same mirror.
The initial and final direct status reads returned 670 and 679 samples
with no motor errors. Neither created a command writer.

| Atlas receiver | Paired D455 frames | Distinct matching source timestamps on ELF | Absolute skew p50 / p95 |
| --- | ---: | ---: | ---: |
| Installed 80 ms mirror | 300 / 300 | 120 | 21 / 40 ms |
| Installed mirror, repeat | 296 / 300 | 117 | 21 / 40 ms |
| MoonRobo `receive --camera` | 300 / 300 | 300 | 5 / 11 ms |

In the repeat, two mirror intervals of 194 and 390 ms overlapped frame
119 and frames 298–300. Those four frames retained null poses. In the
final run the median mirror interval was 22 ms and the longest was 42 ms.
The 640 × 480 camera delivered 29.60 fps by frame timestamps. Estimated
capture-to-recorder age was 61 / 83 ms p50 / p95, distinct from pairing
skew. The original 300 JPEG payloads matched the exported MOV packets
byte for byte. The recording and raw telemetry stay local.

For each pair, join the camera's `pose.source_ns` to the observer's
`sample.source_ns` as strings. Map each pose name through the receiver's
joint map and compare its value with `measured_rad_sdk_order` at that ID.
All 6,900 comparisons matched in the final clip. The observer recorded
824 measurements in 17.924 s including the time outside the clip.
The estimated wrist and tip never projected together inside the image.
Inspection of the original view showed no left hand. The mount remains
an estimate.

Left and right shoulder roll stayed at −4.623° and +1.475°. These signed
readings fall outside the [local supported-elbow check](../../deploy/e1/native/driver/supported_sdk_stance.mbt).
The earlier suspended hold also constructed a fold path. Its zero-offset
check would have rejected the measured +0.011° elbow pitch locally.
No firmware rejection occurred. The ELF observer
has no actuator publisher and the elbow sender has no four-axis reach.
No control transfer, powered stability check, stop or handback occurred.

Eight left and thirteen right ankle roll readings differed from the
respective baselines. Each reverted by the next mirror sample. These
sparse samples cannot resolve the physical motion between readings.
The three ELF bench cases exercised software joints only.

## Right shoulder identification and proposed ready pose · 20 December

The operator moved the robot's right shoulder and returned it to rest.
Four direct status reads gave the following final samples. The times
are local read completion times. These are separate observations with
no trajectory recorded between them.

| Observation | Samples | Left roll, ID 1 | Right roll, ID 12 | Left elbow pitch, ID 3 |
| --- | ---: | ---: | ---: | ---: |
| 01:04:19 before movement | 662 | −4.688° | +3.355° | −0.011° |
| 01:11:49 right arm out | 664 | −5.278° | −47.637° | −0.011° |
| 01:13:03 returned | 674 | −5.366° | +2.131° | +0.011° |
| 01:15:11 latest read | 669 | −5.366° | +2.131° | +0.011° |

ID 12 changed by −50.992° outward and +49.768° on return. This
supports the [right shoulder mapping](../../deploy/e1/e1-joints.json)
and the direction of outward travel. The returned reading differed
from the initial reading by 1.224°. No left-only movement established
the other shoulder's zero. These readings establish neither end stops
nor a pair of powered ready-pose targets.

Keep natural rest, holding the measured pose, opening the shoulders
to a ready pose, and raising the left hand as distinct stages. The
[November powered trials](E1_HOLD_LOAD_20261219.md#did-the-powered-e1-settle-on-november-19)
kept both shoulder targets fixed during elbow movement. They did not
exercise the transition to a ready pose or the four-axis reach.

The December 20 left elbow reading was +0.00019073486328125 rad. At
that revision even a hold-only request constructed the gentle fold
path before accepting the hold. Its first offset is
zero and the [path check](../../src/e1_elbow_control/path.mbt#L237)
requires every target to be at most zero. This specific sample would
fail that local comparison. This is a source-code finding. No planner
or shadow ran, no motor or mode commands were sent, and no hand video
was recorded during this check.

## Live support observation · 20 December

The [5° allowance](../E1_SUPPORTED_ELBOW_5DEG_20261123.md) came from
the operator for the November 23 supported trial. It measures feedback
error relative to a fixed leg target. The [E1 joint table](https://web.noetixrobotics.com/docs/%E9%80%9A%E7%94%A8%E4%BA%BA%E5%BD%A2%E6%9C%BA%E5%99%A8%E4%BA%BA/E1%20%E7%BB%BC%E5%90%88%E4%BD%BF%E7%94%A8%E6%96%87%E6%A1%A3/)
gives absolute left ankle pitch travel of −58° to +24°. Neither value
measures whether the ankle is still moving.

The [live reader](../../deploy/e1/README.md#observe-support-on-the-live-status-stream)
used the exact status packet named by each first proposal as the origin
for the historical comparison. Elbow timing is the difference between
planner receipt times for the first changed slot 3 target and the first
proposal. The last three columns use slot 9 feedback on the robot clock.
Offsets are 100 ms medians relative to the initial sample. Change is
the difference between the two windows ending at 2.9 and 3.0 seconds.

| Run | Origin sequence | First elbow target change | Offset at 1 s | Offset at 3 s | Change at 3 s |
| --- | ---: | ---: | ---: | ---: | ---: |
| Nov 19 pipeline | 210004 | 1,022 ms | −5.323° | −5.356° | 0.000° |
| Nov 19 repeat | 316929 | 1,023 ms | −5.216° | −5.116° | 0.000° |
| Nov 23 supported 1 | 6022848 | 3,030 ms | +0.509° | +0.509° | 0.000° |
| Nov 23 supported 2 | 6145974 | 3,021 ms | +0.475° | +0.475° | 0.000° |

In both November 19 runs the left ankle pitch offset exceeded 5°
before the elbow target changed.
The final windows had equal left ankle pitch medians while right ankle
roll still changed by +0.272° and +0.147°. The three seconds included
an elbow command change. They cannot establish a stationary whole-body
hold or a transferable offset correction.

### Live run under factory control

The receive-only Atlas subscriber delivered 18,689 consecutive packets
(5151015–5169703) without motor errors. The application capture produced
537 complete windows in real time. Reprocessing the same data yielded
byte-identical output. Across all 23 joints, the largest absolute median
offset was 0.022°. Left ankle pitch stayed within 0.011° of its initial
reading by this measure. Raw within-window spans reached 11.195°.
Shoulder rolls remained at −4.688° and +3.355°.

Capture `cap-e1-d455-1797697342046` recorded 900 frames at 29.964 fps.
894 matched the full-rate recording by source timestamp and all 23
positions. Six lacked a matching pose. The D455 saw the room without
a hand. Only the status publisher was visible before and after the run.
The [factory holding effort and shoulder mapping](E1_HOLD_LOAD_20261219.md#current-supported-stance)
remain unresolved. No motor, neck or mode commands were sent. Powered
hold, hand lift, stop and handback remain unverified in this stance.

## Ankle recovery review · 20 December

The 0.1° return test is a MoonRobo decision. It compared two readings
as if the joint had stayed still during the missing interval. The
[recorded hold review](../../internal/e1_ankle_shadow/hold_history.mbt)
now checks whether the endpoint velocities explain the displacement.
It uses their mean times the elapsed robot time and ignores both angle
and velocity in the intervening spike. Both velocities must agree with
the direction of travel. The residual uses the same 0.1° tolerance.
No recorded angles are replaced. The live control checks are unchanged.

| November 19 archive | Right roll interval | Measured | Expected | Residual | Next stop in replay |
| --- | ---: | ---: | ---: | ---: | --- |
| Pipeline | 5.735 ms | +0.103° | +0.094° | +0.009° | Left ankle pitch, packet 210126 at 351 ms |
| Repeat | 5.732 ms | +0.165° | +0.140° | +0.025° | Left ankle pitch, packet 317043 at 327 ms |

Both [suspended runs](E1_HOLD_LOAD_20261219.md#signed-shoulders-in-earlier-motor-packets)
kept the shoulder and left ankle targets fixed. Compared with the initial
reading at packet 210004 or 316929, left ankle pitch exceeded 5° in
757 of 920 and 651 of 931 packets from the stop through three seconds.
Median signed changes over the final 100 ms were −5.356° and −5.116°.
An isolated spike cannot explain that duration. The two November 23
traces used the legacy knee exception and stop at slot 19 under the
ordinary stance profile. Neither historical profile is evidence of a
stationary hold at the current pose.

### Current E1

Capture `cap-e1-d455-1797696525322` recorded 840 frames at 29.964 fps.
All 835 paired images matched the full-rate recording by timestamp and
23 joint positions. Five lacked a pose. The 14,582 consecutive status
packets had no motor errors. Right ankle roll had 185 excursions from
−1.176° to −8.404°. Each immediately returned to its preceding value.
Both shoulder rolls remained at −4.688° and +3.355°.

Frame 75 matched packet 4867187. The offline hold completed 151 updates
with all 23 references fixed, seven withheld ankle samples and no need
for the new motion comparison. Peak accepted change was 0.715°. The
four-axis simulation kept both rolls fixed, projected the left hand
center into view after 8.26 seconds and returned to the original pose.
The actual D455 recorded the room. No mode or motor commands were sent.
The outgoing factory control law remained unavailable. Physical takeover,
hold and lift were not tested.

## From one measured pose through hold and hand projection

The [native reviewer](../../cmd/e1_elbow_shadow/hand_review.mbt) now uses
the same [four-axis simulation](../../src/e1_hand_rehearsal/look_at_hand.mbt)
as the cockpit. Use [the replay command](../../deploy/e1/README.md) with
the original D455 frame and full-rate feedback. An unchanged joint edit
preserves the recorded value exactly, even outside a model hinge limit.
The passive supported planner can finish observation in this stance
without reporting a completed command trial. Powered admission is unchanged.

### Live recording

In capture `cap-e1-d455-1797695797926` the E1 sent 18,740 consecutive
status packets from 4608345 through 4627084 with no motor errors.
Left and right shoulder rolls remained at −4.688° and +3.355°.
Of 1,200 frames at 29.964 fps, 1,199 matched all 23 positions by
source timestamp. Frame 415 lacked a paired pose and produced no review.
The receive-only checks before and after the capture found only the
status publisher. No mode, motor or neck commands were sent.

### Replay from frame 75

The hold used packets 4610707–4611747 and the original source clock.
It kept all 23 position references fixed across 151 updates and confirmed
13 transient ankle recoveries. The largest accepted measured change was
0.022° under the existing controller. The factory control law was absent
and the modeled transfer remained null.

The simulation then moved only left shoulder pitch and yaw, elbow pitch
and forearm rotation. Both rolls and 17 other joints stayed fixed.
The projected hand center first entered the simulated view 8.26 seconds
into the 15-second lift. It reached (317.53, 247.89) pixels. The one-second
pause and 15-second return ended at the exact captured pose. The maximum
step was 0.180° per 20 ms. The 31-second simulation video is separate
from the 40-second recording of the room.

The built cockpit replayed the recording at 29.89 presentations per
second. The operator test covered both arms at desktop and phone widths,
with zero writes, external requests or browser errors. The left-hand
movie contains 775 simulated views sampled at 25 fps.

### Historical comparison

The [two suspended trials](E1_HOLD_LOAD_20261219.md#signed-shoulders-in-earlier-motor-packets)
supplied signed roll pairs for regression tests with otherwise stationary
feedback. Replaying their actual full-body measurements from the first
target's source packet gave different results. Both runs reached the
existing ankle check during settling.

| November 19 archive | Right ankle roll before, during and after spike | Change across spike | Stop sequence |
| --- | --- | ---: | ---: |
| Pipeline | −0.803°, −10.240°, −0.699° | +0.103° | 210059 |
| Repeat | −2.027°, −11.573°, −1.862° | +0.165° | 316969 |

The existing detector compares the recovery with the preceding good
sample using 0.1°. Both histories exceed that difference. Neither
establishes a stationary takeover under today's controller.

Separate wall-clock replays on the laptop stopped on stale telemetry
and an expired ankle confirmation. Repeating the measured start on a
synthetic 3 ms clock exercised the passive completion path through
reference frame 750, with zero targets and no qualification receipt.
These exercises never tested physical ownership, tracking or handback.

## Slow lift from the measured whole-body pose

Capture `cap-e1-d455-1797690656953` paired 210 of 210 images at
29.963 fps. The Atlas trace contained 7,616 consecutive status packets
with no motor errors. Frame 75 matched packet 2795264 by source timestamp
and all 23 joint angles after mapping names to SDK slots. The two shoulder
rolls read −4.688° and +3.355° throughout the trace and in the post-check.

The [numeric hold test](../../cmd/e1_elbow_shadow/measured_hold_wbtest.mbt)
froze this packet once and replayed three seconds of recorded feedback.
The full-rate detector confirmed recovery of 14 isolated ankle samples.
Across 151 samples at 50 Hz, the largest accepted joint change was
0.022° and all 23 position targets stayed at the original readings.
Slot 23 is reserved. This check does not open a sender or establish
that the robot will track these targets under power.

The left-arm simulation used the same frame. It changed shoulder pitch,
shoulder yaw, elbow pitch and elbow yaw, with a largest step of 0.180°
per 20 ms. The other 19 joints and the base pose stayed fixed. The
estimated hand center reached (318, 248) in the virtual camera.
The original pose was restored exactly. The phone and desktop checks
covered both arms and both timings. No physical lift was attempted.
Slowing the lift leaves the [initial powered hold](E1_SUPPORTED_ELBOW_20261219.md#shoulder-movement-before-the-elbow-fold)
unchanged.

## Left hand with both shoulder rolls fixed · physical preflight

The [follow-up recording](../evidence/e1-left-look-20261219.json)
contains 20 seconds of D455 video with the left arm at rest. No mode,
motor or neck commands were sent. The video does not demonstrate a lift.
The original JPEG payloads matched all 600 frames of the local MJPEG
movie. The MP4 is a viewing copy. Both use the mean source rate of
29.964 fps. The private capture retains the individual timestamps.

The Atlas subscriber recorded 11,043 consecutive sequence numbers with
no motor errors. All five left arm positions and the right shoulder roll
were unchanged throughout, including left and right rolls of −4.645° and
+3.355°. The relay paired 587 images to 225 distinct pose timestamps.
Every paired left arm and right roll agreed with the full-rate trace.
The remaining 13 images have no associated pose.

The [supported elbow planner](../../cmd/e1_commission/supported_elbow.mbt)
ran disconnected on the recording. It rejected the initial hold at slots
1 and 12 before producing any targets. A separate recorded-time review
stopped at packet 2647692. The source interval was 2.876 ms but the
application trace received the packet 15.711 ms after its predecessor.
That exceeded the standing check's 6 ms interval despite continuous
sequence numbers. Neither check exercised physical control.

Leaving shoulder roll out of a simulation edit preserves the original
angle. The full-body sender still commands those two joints with gain.
The commissioned elbow path cannot execute shoulder pitch, shoulder yaw
and forearm rotation for this task. No four-axis hardware run took place.

## Simulation

[LookAtHand](../../src/e1_hand_rehearsal/look_at_hand.mbt)
works on a copy of one paired pose. It bends the elbow, turns the forearm
and adjusts shoulder pitch and yaw from projected pixel error. The target
is the optical center. The estimator averages projections of the distal tip
and a second point 165 mm along the elbow-yaw link. This is simulated
feedback. There is no hand detector running on camera pixels.

MoonPhys computes both the hand geometry and the displayed pose. MoonRend
renders an eye view and an orbit view of that same pose. The default
preview rises for 15 seconds, pauses for one second and reverses the
same interpolation for 15 seconds. The short preview uses two seconds
each way. The tests check all 1,551 and 251 samples respectively,
including both endpoints. These timings have no physical qualification.

The virtual lens uses this D455's 640 × 480 rectified intrinsics. Its pitch
of 20.9° is based on a floor estimate. The assumed optical center is 110 mm
forward and 549 mm above the waist yaw axis. The original 61 mm forward
offset put the lens inside the head. The model shell extends to 96 mm.
The mesh test now checks the lens position and projects all distal vertices
of both arms. A physical camera-to-base transform remains
[unmeasured](E1_RGBD_20261218.md#what-closes-the-calibration-gap).

## Live camera and pose

The earlier receive-only run used capture `cap-e1-d455-1797689336992`.
MoonRobo paired all 1,980 D455 images at 29.965 fps without a reported
gap. Atlas used the installed 80 ms mirror. Multiple frames can share one
joint sample. The absolute pairing skew was 21 / 40 ms p50 / p95.
Chrome displayed 29.97 fps in its live sample with estimated capture-to-paint
age of 113 / 139 ms p50 / p95. This estimate uses software clocks.

The browser froze frame 75 at camera timestamp `1797689339443022`, with a
pose 7 ms earlier. The left and right elbow readings were −0.011° and
−1.803°. Both arms stayed down across the paired samples. The initial
simulation used a preset shoulder roll of ±0.14 rad and placed the hand
centers at (318, 247) and (317, 247). The revised simulation preserved the
natural rolls of −4.645° and +3.355° and reached (318, 248) for each hand
in separate runs. The operator check exercised both sides, the
return, stop and restoring the measured image at desktop and phone widths.
It recorded zero writes, external calls and browser errors.

To reproduce the slow lift with the private capture, set `CAPTURE` to
its absolute directory and `FEEDBACK` to the matching decoded full-rate
status recording in NDJSON. Load the same capture in the cockpit.

```sh
export MOONROBO_LOOK_FRAME="$CAPTURE/media/imports/75.json"
(cd ui/rabbita-cockpit && moon test --target js browser/e1_rehearsal)
MOONROBO_LOOK_FEEDBACK="$FEEDBACK" moon test --target native cmd/e1_elbow_shadow
MOONROBO_LOOK_RISE=15 MOONROBO_VERIFY_FRAME=75 node scripts/verify_operator.mjs "$COCKPIT_URL"
```

Set `MOONROBO_LOOK_FRAMES` to an empty local directory for the operator
check to export both views together as `left-%d.png` and `right-%d.png`.
Each sequence starts at zero and samples the simulation clock at 25 fps.
The command above exports 775 frames per arm. Omit `MOONROBO_LOOK_RISE`
to export the short preview with 125 frames per arm.

## Physical trial status

The receive-only checks before and after testing read 1,029 and 1,035
status samples. A separate 25-second Atlas subscriber trace contained 8,669
consecutive status packets with zero motor error flags. Replaying that
trace in recorded time confirmed both shoulder rolls were outside the
[SDK ranges](https://web.noetixrobotics.com/docs/%E9%80%9A%E7%94%A8%E4%BA%BA%E5%BD%A2%E6%9C%BA%E5%99%A8%E4%BA%BA/E1%20SDK%E5%BC%80%E5%8F%91%E6%8C%87%E5%8D%97/).
The detached supported planner stopped at slots 1 and 12 before producing
a target. A separate paced shadow replay expired waiting for ankle
confirmation. Neither run produced a successful hold receipt.

The shoulder readings changed between captures, from −4.623° and +1.475°
to −4.645° and +3.355°, then to −4.688° and +3.355° in the slow-lift
recording. Use a fresh baseline for any later trial.

There were no motor or mode publishers from this test and no neck commands.
The [supported hold](E1_SUPPORTED_ELBOW_20261219.md) needs a stance inside
the SDK command ranges or verified unit-specific calibration. Its elbow-only
scope does not cover the four simulated axes. A supervised multi-joint
trial still needs its own physical controller qualification, measured
tracking, stop, handback and visible hand in the original D455 frames.
