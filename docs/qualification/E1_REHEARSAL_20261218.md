# Noetix E1 offline rehearsal checks

2026-12-18 · [Operator steps](../OPERATOR_WORKFLOW.md#can-the-e1-arm-reach-a-point-from-a-different-pose) · [Phase plan](../project/E1_OBSERVATION_AND_REACH.md)

## Observed in the production cockpit

The source was the bundled `panel-7000/7k-lift.f32` MuJoCo rollout,
574 samples at 50 Hz. The elbow minimum on each side identifies a mark.
Seeking ten samples earlier keeps the mark in world coordinates and
discards pose edits. The values below are distances between two model
points in the same recording, rounded to 0.1 mm.

| Arm | Mark | Edit frame | Before fit | After fit |
| --- | --- | --- | --- | --- |
| Left | 433 at 8.66 s | 423 | 80.8 mm | 0.8 mm |
| Right | 476 at 9.52 s | 466 | 197.6 mm | 0.3 mm |

Discarding the left fit restored 80.8 mm. Changing arms cleared the
target. The robot remained visible at the right peak after correcting
the camera anchor. English and Simplified Chinese preserved the active
preview. Both 320 px and 390 px layouts fit without horizontal scrolling.

The replay accepted an existing local recorded-input actor JSON and
displayed the two unsent predictions separately from measured angles.
A separate local D455 test clip exercised media decoding, seeking,
playback, pause, out-of-range hiding and release on recording change.
At frame 476 the video element read 9.52 s at zero offset and 9.02 s at
+500 ms. This clip depicted a different experiment. The check establishes
the cursor mapping only. No media or local actor trace was added to Git.

## Implementation and limits

- [MoonRend](../../ui/rabbita-cockpit/browser/e1_viewer/main.mbt) supplies
  the existing viewer and verified E1 meshes. The [replay](../../ui/rabbita-cockpit/browser/e1_rehearsal/replay.mbt)
  accepts the existing unpublished policy format without running an actor.
- The [forward model](../../ui/rabbita-cockpit/browser/e1_rehearsal/kinematics.mbt)
  uses MoonRobo's MJCF loader and MoonPhys articulation. The forearm point
  approximates the centroid of the distal 2 mm of each packed mesh within
  1 mm. It is not a calibrated tool center.
- The [fit](../../ui/rabbita-cockpit/browser/e1_rehearsal/fit.mbt) uses the
  MoonPhys point Jacobian and a MoonNum damped least-squares solve. It
  accepts improvements within hinge limits. The waist stays at the chosen
  value. A distant target retains a visible nonzero residual. The solver
  does not test dynamic feasibility, self-collision or grasp.
- No DDS, external neck controller, robot command, cloud inference or
  live camera was used. LunaNexa's workspace media and inference routes
  remain options for a future hosted review.

## Verification

Use the repositories in both MoonBit workspaces and the installed cockpit
dependencies. The JS checks name the cockpit packages explicitly because
the enclosing workspace also contains native-only filesystem tools.

```sh
moon test --target native src/replay src/desktop_host src/e1_actor_shadow src/learning_physics src/e1_actor_reference src/e1_actor_control ../lunakine/actor
cd ui/rabbita-cockpit
moon check --target js main browser
moon test --target js main browser/e1_rehearsal
npm run build
npm run check:browser
```

- 52 native tests, 133 cockpit MoonBit tests (including 11 rehearsal
  tests), and 136 generated browser modules passed their checks.
- 216 Node tests passed without skips using
  `node --test --test-concurrency=2 *.test.mjs e1/*.test.mjs`. Supply
  [native trial paths](../retained-digital-trials.md), an empty
  `MOONROBO_TRIAL_JOURNEY_DIR` and the local
  [reference registry host](../../ui/rabbita-cockpit/README.md#local-results-and-read-only-smoke).
- From the repository root run `node scripts/verify_operator.mjs http://127.0.0.1:PORT/`
  with Playwright and Chrome available. The [new journey](../../ui/rabbita-cockpit/browser/scripts_verify_operator/rehearsal.mbt)
  checks the left residual, rollback, manual edit, arm change, right peak
  and compact layouts. It ran against the native host serving the production
  UI on a disposable full E1 example and a copy of the packaged RoboBook
  seed. Both runs reported zero writes, external requests and page errors.
  The compact seed requires `MOONROBO_SEED=1`. These were host tests,
  independent of desktop packaging.
