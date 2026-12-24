# LookAtHand on E1 and T1

20 December 2026 · Kinematic simulation · [Main entry](../../cmd/main/main.mbt)

Run from the MoonRobo repository root. Both input models are in this
checkout. No robot, login, sibling CAD checkout or device publisher is used.

```sh
moon run --target native cmd/main -- look-at-hand > look-at-hand.json
jq '.runs[] | {platform, side, front_entry_ms_from_lift, peak: .peak.center_px, returned_to_start}' look-at-hand.json
moon test --target native src/urdf src/body_control src/hand_sim firmware/e1/core
moon -C ui/rabbita-cockpit test --target js browser/e1_rehearsal
```

For a slow right-hand rehearsal from an E1 feedback snapshot, pass the
recorded SDK row to the same command.

```sh
moon run --target native cmd/main -- look-at-hand e1-right "$READING_JSON" > look-at-right-hand.json
```

The simulated lift and descent take 15 seconds each, with a one-second
pause in view. Both shoulder rolls and the 17 other axes hold their
recorded angles. The report contains a 50 Hz simulated trajectory and
the wrist and tip projections in the estimated D455 view.

## From engineering model to observation

```text
MoonLink R01 dimensions and pose → MoonMold assembly and lens centers
                 │                                   │
                 └── URDF + pose → T1 forward kinematics + optical mounts
E1 scene + manifest → MoonPhys forward kinematics + estimated D455 mount
                                 │
                                 ▼
              named joints + world poses + front image error
                                 │
                                 ▼
           hold → solve → lift → dwell → return → confirm → release
             ▲                         │
             └──── simulated joint feedback at 50 Hz
```

MoonLink owns the assembly revision, BOM and engineering record.
MoonMold owns editable solids and their derived exports. MoonRobo reads a
pinned model and owns the task, kinematics and result. Keep board-specific
work in MoonWatt and clocks and device access in the host OS. See the
[current Atlas and ELF split](../../firmware/e1/README.md#current-wiring).
This run uses a deterministic software clock.

The [body definition](../../src/body_control/body.mbt) maps roles to model
joint names. Angles are in radians. Lengths are in meters. A slot is an
index in that body's vector. Never replay one body's vector on another.

| Input | E1 | T1 |
| --- | --- | --- |
| Model | [23-axis MJCF](../../ui/rabbita-cockpit/public/e1/assets/scene.xml) | [Upper-body R01](../../examples/vectie-t1/README.md) |
| Opening | Packaged default in manifest order, joined by name to SDK slots 0–22 | R01 left and right arm poses converted from degrees at load |
| Other positions | Floating root kept outside the task, SDK slot 23 reserved | 28 logical positions, 14 modeled arm axes, legs and waist fixed outside the URDF, two separate gripper channels |
| Left and right shoulder roll slots | 1 and 12 | 15 and 22 |
| Forearm rotation | Elbow yaw hinge | Forearm rotation hinge |
| Projected segment | Distal 104 mm of the elbow-yaw link with a lateral tip offset | Wrist yaw origin to tool center |
| Front camera | Rectified D455 RGB intrinsics, estimated mount on the waist yaw link | Shoulder frame with the R01 lens center and assumed pinhole optics |
| Additional cameras | None in this model | Left and right forearm cameras follow their own links |

Each [optical frame](../../src/body_control/optical.mbt) has +X right,
+Y down and +Z forward. Projection uses the actual principal point.
Horizontal and vertical FOV are about 79.78° × 64.28° for E1 and
79.61° × 64.01° for T1. The first camera supplies the target image.
The wrist camera poses are recorded separately.

The [shared session](../../src/body_control/session.mbt) waits for 500 ms
of settled software feedback. The [solver](../../src/body_control/look_at_hand.mbt)
uses shoulder pitch and yaw, elbow pitch and forearm rotation on one arm.
The two roll positions and every other axis remain at their opening values.
The right T1 arm already reflects its axes in the URDF. Applying E1's
right-side angle sign again would reverse its correction. The planner
tries 90°, 105° and 120° elbow folds in order until both projected endpoints
fit and the segment midpoint lies within two pixels of the principal point.

## Observed output

Each row is an independent trial. Entry time begins at lift, after the
settling window. Error is Euclidean pixel distance at the one-second dwell.

| Body | Hand | Both endpoints enter | Elbow pitch | Midpoint x, y (px) | Error (px) |
| --- | --- | ---: | ---: | ---: | ---: |
| E1 | Left | 1.12 s | −90° | 318.44, 247.08 | 0.72 |
| E1 | Right | 1.12 s | −90° | 317.09, 247.09 | 0.71 |
| T1 | Left | 0.68 s | −105° | 319.21, 241.32 | 1.54 |
| T1 | Right | 0.92 s | −90° | 320.36, 240.87 | 0.94 |

The lift and return each take two seconds. The report retains 251 poses
per trial including both endpoints. All four passed the 50-sample dwell,
exact return, stationary-axis and software release checks. The complete
session took 6.02 s of simulated time, including endpoint confirmation.
The [regression](../../src/hand_sim/run_test.mbt) checks the projected
endpoints and reverse trajectory directly.

Native debug and release builds agreed on all 1,004 image membership
decisions, moving axes, entry times and outcomes. Maximum differences
were 2.85 × 10⁻¹³ pixels and 4.45 × 10⁻¹⁶ radians or less. The two JSON
files differ in floating-point digits.

The plant follows requested angles ideally. The previous tick feeds the
session. The image test checks two projected endpoints. It does not
establish occlusion, collision clearance, motor tracking, camera calibration
or physical handback. The [separate E1 record](E1_LOOK_AT_HAND_20261219.md)
covers physical observations. The 66 mm Wrist65 R03 clearance study has
different geometry and cannot establish clearance for R01.
