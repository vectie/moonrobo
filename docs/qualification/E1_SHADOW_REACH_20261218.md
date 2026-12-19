# E1 reach preview from a measured pose

2026-12-18 · [Operator steps](../OPERATOR_WORKFLOW.md#how-do-i-preview-a-reach-from-a-measured-frame)
· [Phase plan](../project/E1_OBSERVATION_AND_REACH.md)

## What passed

[Phase 3](E1_LOW_LATENCY_20261218.md) paired all 1,650 frames in the
final recording. The camera faced the room and neither measured arm moved.
An independent visible event shared by the image and joint timelines is
still missing. The 5 / 10 ms median and p95 timestamp skew describes
pairing, with uncertainty in the underlying clocks.

The Phase 4 preview freezes the exact displayed frame. The existing
MoonPhys rig, MoonNum transforms and MoonRend viewer work on a separate
copy of its 23 measured joints and base orientation. No motor writer,
mode request, trained actor or network planner runs in this path.
The 3D marker represents a forearm mesh proxy. The preview changes only
the selected arm's five joints.

The solver fits a point 50 mm short of the target where possible and
then fits the goal. For a straight elbow, a second bent seed reduced one
fixture's error from 176.8 to 0.27 mm. The path has 21 outward poses,
including the starting sample, and reverses over those same poses to
return exactly. The [motion rehearsal](E1_MOTION_REHEARSAL.md) now
interpolates these keyframes on a four-second simulation timeline.
MoonPhys computes the lowest point of a 40 mm radius forearm
capsule against a level support plane at each sample. The virtual support
is 350 mm below the base origin. This excludes other links, self-contact,
obstacles, swept volume between samples, loads and dynamics.

### Production browser replay

On frame 82 of `cap-e1-d455-1797588727008`, the virtual camera used a
350 mm depth plane and mirrored targets on the two sides. The fixed
base is at 0.85 m for display. All target coordinates below are base
relative. All distances are simulated.

| Arm | Pixel | Target XYZ in mm | Tip miss | Minimum plane clearance |
| --- | --- | --- | ---: | ---: |
| Left | 170, 290 | 350, 209, 79 | 0.2 mm | 69.8 mm |
| Right | 469, 290 | 350, −209, 79 | 0.2 mm | 69.1 mm |

The [operator probe](../../ui/rabbita-cockpit/browser/scripts_verify_operator/observation.mbt)
checked both arms, pointer and keyboard selection, return, discard, seek,
a mismatched depth file and an exact-frame synthetic file with a single
valid pixel. Moving to an invalid pixel cleared the fit. The earlier
recording passed with paired frame 105 and unpaired frame 103. Chrome
replayed 29.89 and 29.91 pictures/s respectively. The 320, 390 and
1,360 px runs reported no writes, external requests or browser errors.

## D455 on ELF

A local V4L2 test read 640 × 480 color YUYV and depth Z16 to a null sink.
The camera enumerated on USB 3 at 5 Gbit/s. On this boot the USB 1.0
interface was depth and 1.3 was color. Recheck with `v4l2-ctl` on each boot.

| Test | Result |
| --- | --- |
| Depth alone | 29.99 fps |
| Both opened together with default buffers | Color 29.96 fps. Depth initially below 20 fps. |
| Depth first, eight buffers, then color | Starting color briefly slowed depth. |
| Color first, eight buffers, then depth after one second | Both reported 29.96 fps across ten seconds of overlap. |

V4L2 delivered 395 color and 305 depth frames in the last test. Both
devices were released. Color retained 640 × 480 at 30 Hz. When the
original idle depth format of 256 × 144 was restored, the driver selected
its advertised 90 Hz interval despite reporting 30 Hz before streaming.
Select 640 × 480 and 30 Hz together for the next depth run.

This first test checked sensor delivery on ELF. Raw Z16 has its own optics,
units and timestamps. The [subsequent RGB-D recording](E1_RGBD_20261218.md)
registered depth to rectified RGB pixels. The robot transform remains open.

## Aligned depth input

Only use a rectified 640 × 480 image and depth registered to that image.
The local JSON input contains these top-level fields.

| Field | Meaning |
| --- | --- |
| `camera_us`, `pose_us` | Decimal strings. Both must match the displayed camera PTS. The pose time identifies the optical-to-base transform at exposure. |
| `stationary` | Boolean. Only a stationary camera is supported. This is a declaration from the data producer. |
| `fx`, `fy`, `cx`, `cy` | Rectified color intrinsics in pixels. |
| `optical_to_base_xyzw` | Rotation quaternion with scalar last. Optical coordinates point right, down and forward. |
| `origin_m` | Optical origin in the E1 base frame, three coordinates in metres. |
| `support_z_m` | Height of the level support relative to the base origin, along world vertical. |
| `aligned_mm` | Row-major array of 307,200 integer axial depths in mm. Zero means missing. |

For a selected pixel the [projection](../../ui/rabbita-cockpit/browser/e1_rehearsal/shadow.mbt)
computes `[(u−cx)Z/fx, (v−cy)Z/fy, Z]` in metres and applies the supplied
optical-to-base transform. It then applies the measured root orientation
once for display. Import never estimates depth from the RGB image.
The test file uses invented optical parameters solely for software checks.

## Held-out E1 motion

Two earlier suspended raised-drums recordings from 2026-11-19 provide
independent feedback for a model comparison. For each active arm the
[archive test](../../ui/rabbita-cockpit/browser/e1_rehearsal/shadow_motion_wbtest.mbt)
selects the four stroke intervals with reference frames 3100 through 6299.
It joins each target to its input status by exact DDS nanosecond stamp,
maps the 23 named slots and evaluates commanded and measured poses with
the same forward model at a fixed base.

| Recording | Matched commands | Tip separation p50 / p95 | Outward / return halfway offsets in ms, by stroke |
| --- | ---: | --- | --- |
| Original | 5,616 | 18.8 / 30.2 mm | 252 / 253, 126 / 390, 241 / 263, 183 / 299 |
| Repeat | 5,625 | 18.5 / 30.0 mm | 218 / 276, 137 / 344, 240 / 287, 195 / 275 |

Each offset compares the first crossing of half of each path's own
excursion along the commanded stroke direction. Using a single absolute
threshold instead produced earlier outward crossings and later returns
because of tracking offsets. Receipt times include planner sampling.
These are trajectory differences. They cannot establish motor latency,
optical tip accuracy or the performance of the new simulated reach.

To repeat, set the environment variable to either original directory
containing `targets.ndjson` and `status.ndjson`, then run from the cockpit.

```sh
cd ui/rabbita-cockpit
MOONROBO_E1_STROKES=/absolute/path/to/real-raised-drums moon test --target js browser/e1_rehearsal
```

## Remaining evidence

The next physical evidence is a visible joint event synchronized with
telemetry, a measured camera-to-base transform for the registered image,
and a measured support scene. Moving-camera use also needs time-aligned
head pose and motion detection. Validate a held-out reach against an
independent tip measurement before considering supervised physical work.
The archived strokes do not qualify a new control or manipulation trial.
