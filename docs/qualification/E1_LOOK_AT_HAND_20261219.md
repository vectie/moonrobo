# LookAtHand on E1 · 19 December 2026

**Both arms passed in simulation. The physical arm did not move under
MoonRobo control.** The inspected D455 frame shows the room without a hand.
[Operator steps](../OPERATOR_WORKFLOW.md#how-do-i-see-the-hand-from-the-e1s-point-of-view)

## Simulation

[LookAtHand](../../ui/rabbita-cockpit/browser/e1_rehearsal/look_at_hand.mbt)
works on a copy of one paired pose. It bends the elbow, turns the forearm
and adjusts shoulder pitch and yaw from projected pixel error. The target
is the optical center. The estimator averages projections of the distal tip
and a second point 165 mm along the elbow-yaw link. This is simulated
feedback. There is no hand detector running on camera pixels.

MoonPhys computes both the hand geometry and the displayed pose. MoonRend
renders an eye view and an orbit view of that same pose. The five-second
preview includes a one-second hold and restores the original measured row.
Only four joints of the selected arm change. Both shoulder rolls retain
their measured values during all 251 samples, including the turn and
return. These timings have no physical qualification.

The virtual lens uses this D455's 640 × 480 rectified intrinsics. Its pitch
of 20.9° is based on a floor estimate. The assumed optical center is 110 mm
forward and 549 mm above the waist yaw axis. The original 61 mm forward
offset put the lens inside the head. The model shell extends to 96 mm.
The mesh test now checks the lens position and projects all distal vertices
of both arms. A physical camera-to-base transform remains
[unmeasured](E1_RGBD_20261218.md#what-closes-the-calibration-gap).

## Live camera and pose

The final receive-only run used capture `cap-e1-d455-1797689336992`.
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

To reproduce with the private capture, set `CAPTURE` to its absolute path.

```sh
(cd ui/rabbita-cockpit && MOONROBO_LOOK_FRAME="$CAPTURE/media/imports/75.json" moon test --target js browser/e1_rehearsal)
MOONROBO_VERIFY_FRAME=75 node scripts/verify_operator.mjs "$COCKPIT_URL"
```

Set `MOONROBO_LOOK_FRAMES` to an empty local directory for the operator
check to export both views together as `left-%d.png` and `right-%d.png`.
Each sequence starts at zero and contains 125 frames at 25 fps sampled
from the simulation clock.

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
to −4.645° and +3.355°. Each final value was consistent across the last
camera run and its post-check. Use a fresh baseline for any later trial.

There were no motor or mode publishers from this test and no neck commands.
The [supported hold](E1_SUPPORTED_ELBOW_20261219.md) needs a stance inside
the SDK command ranges or verified unit-specific calibration. Its elbow-only
scope does not cover the four simulated axes. A supervised multi-joint
trial still needs its own physical controller qualification, measured
tracking, stop, handback and visible hand in the original D455 frames.
