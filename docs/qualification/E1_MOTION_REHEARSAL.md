# E1 upper-body and contact rehearsal

[Operator steps](../OPERATOR_WORKFLOW.md#how-do-i-rehearse-an-elbow-fold-or-a-push)
· [Phase plan](../project/E1_OBSERVATION_AND_REACH.md)

The offline portions of Phases 5 and 6 run inside the existing D455
observation panel. They start from one frozen 23-joint pose and measured
base orientation. The root position is the viewer's nominal position.
This review used [recorded RGB-D frame 82](E1_RGBD_20261218.md) and local
archives. No new device session, command writer, execution receipt or
physical handback was created.

## Phase 5 · Single joint and free reach

The [elbow rehearsal](../../ui/rabbita-cockpit/browser/e1_rehearsal/elbow_trial.mbt)
scales the existing 751-sample E1 fold curve from 90° to 5°. Timing follows
the [supported profile](../../deploy/e1/supported-elbow-5deg.json) with an
initial 3 s hold, 15 s flexion and return, and 0.5 s final hold. Tests
compared all 926 poses, including both endpoints, with the cosine
reference used by the native controller. Only the selected elbow changes.
The right side mirrors the left reference for rehearsal.

The measured left elbow in all 1,725 room frames was +0.01093°. It rounds
to 0.0° on the main display but lies beyond the model's extension limit.
The preview reports +0.011° and offers another arm or frame. The recorded
right arm started at −1.8°, reached −6.8° and returned to −1.8° in the
simulation. The measured joint inspector retained its original value.

The archived [supported left-elbow trial](../E1_SUPPORTED_ELBOW_5DEG_20261123.md)
provided a second check. Its initial angle and the simulation reproduced
the −5° commanded peak and exact command return. Measured peak was −4.656°,
last active offset −1.333°, and offset after three seconds −0.044°. The
planner and sender recorded stage completion. Physical handback remained
unverified. This is a comparison with an earlier run, with only its initial
elbow angle applied to the test fixture.

Free reach still uses the [existing arm fit and clearance estimate](E1_SHADOW_REACH_20261218.md).
The model interpolates the selected joints between its 21 outward keyframes,
then retraces the path. The four-second duration is a display choice.
Stopping resets to the selected row. Scrubbing pauses playback. Switching
arms or tasks rebuilds from the original sample. Seeking to another
observation discards the proposal and cancels the animation.

## Phase 6 · Push and withdraw

The E1 scene lacks an actuated gripper. The first [contact task](../../ui/rabbita-cockpit/browser/e1_rehearsal/push.mbt)
uses a sphere of radius 26 mm at the forearm proxy to push an orange
68 × 80 × 100 mm block. The virtual fixture constrains the block to one
axis. Its center is 210 mm to the chosen side and 80 mm above the base.
X follows the horizontal projection of base forward. A 100 g block,
sliding friction coefficient 0.3 and zero restitution are assumptions.

The arm approaches X = 260 mm, advances toward X = 380 mm and withdraws.
At 20 ms intervals, MoonPhys forward kinematics determines the tip from
joint angles. MoonPhys tests sphere–box contact and resolves closing
velocity in the tip frame. The block slides under dry friction between
contacts. A guide collision or unsupported contact direction rejects
the preview. Retreat always integrates the block forward in time.
The resulting 401 samples cover eight seconds, independently of display
refresh rate.

| Start X | First touch | Release | Left travel | Right travel | Final X, left / right |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 350 mm | 2.66 s | 4.02 s | 90.0 mm | 89.9 mm | 440.0 / 439.9 mm |
| 400 mm | 3.24 s | 4.02 s | 40.0 mm | 39.9 mm | 440.0 / 439.9 mm |
| 500 mm | No contact | — | 0.0 mm | 0.0 mm | 500.0 / 500.0 mm |

Times are sampled simulation events. Results are rounded to 0.1 mm for
inspection. No physical accuracy is implied. The same arm trajectory
was used at all three placements. Tests verified release, final rest,
the unchanged opposite arm and lower body, and exact return of the
measured arm. The no-contact case shows that finishing the arm trajectory
does not guarantee an object moved.

## Verification

Production Chrome exercised the three tasks, switching sides, a stop,
a seek during playback, full push playback, depth inspection and import,
and layouts at widths 320, 390 and 1360. The browser reported no writes,
external requests or errors. D455 replay measured 29.89 presentations/s.
The 50 Hz simulation clock is independent of recorded video cadence.

The local run passed 68 native and 148 cockpit tests. To include the
private archives, set the following environment variables to absolute
paths. No footage or telemetry is checked in.

| Variable | Directory |
| --- | --- |
| `MOONROBO_E1_RGBD` | December 18 room capture, including the frame 82 floor fit |
| `MOONROBO_E1_SUPPORTED` | Archived first 5° trial containing planner, transport and measured-motion JSON |
| `MOONROBO_E1_STROKES` | Original raised-drums targets and status logs |

```sh
moon test --target native src/e1_elbow_control tests/e1_ankle_shadow cmd/e1_elbow_shadow src/e1_actor_elbows src/bridge_execution src/mock_bridge
(cd ui/rabbita-cockpit && moon test --target js main browser/e1_rehearsal)
MOONROBO_VERIFY_FRAME=82 MOONROBO_VERIFY_DEPTH=1 node scripts/verify_operator.mjs "$COCKPIT_URL"
```

The last command uses a built cockpit serving that room capture with
Chrome and Playwright available. The ordinary simulator requires no
archived controller records.

## Still open

- The outward camera needs a surveyed transform and an independent target
  check before the photograph can locate a physical reach in the base frame.
- A supervised trial needs an authorized device owner, a fresh baseline
  and actual feedback, stop and handback evidence through the existing
  bridge and RoboBook workflow.
- The virtual guide models tip contact only. A physical task needs the
  fitted tool geometry, support, contact sensing and payload, plus
  independent measurement of object travel and release. Other links,
  grip forces, balance and self-collision are outside this model.
