# Vectie T1 upper-body R01

[MoonLink at a3cef47](https://github.com/vectie/moonlink/tree/a3cef47ff03e7d1fd7d530796d04f80afb46f4e0/cad/t1-upper-body)
supplies the original single-quoted `t1-upper-body.urdf` and `pose.json`.
The two files in [model](model) preserve the exported bytes. This is the
fixed-torso assembly with 24 mm wrist spacing. Its 14 revolute joints
and two fixed tool frames do not describe the separate Wrist65 R03 study.

The logical 28-axis order follows
[MoonLink joint wiring](https://github.com/vectie/moonlink/blob/a3cef47ff03e7d1fd7d530796d04f80afb46f4e0/data/r02/joint-wiring.csv).
The two grippers are auxiliary channels. The first 14 slots describe
the legs and waist. They are held constant outside this URDF's arm trees.
No masses, collisions or qualified actuator limits are supplied here.

The [MoonRobo camera mounts](../../src/body_control/optical.mbt) use the
[MoonMold scene's lens centers](https://github.com/vectie/moonlink/blob/a3cef47ff03e7d1fd7d530796d04f80afb46f4e0/models/t1-scenes/upper_body.mbt).
The front optical frame attaches to the shoulder frame. Wrist optical
frames attach to the respective forearm rotation links, upstream of wrist
pitch and yaw. Origins convert from millimeters into meters once. All
three lenses use a provisional 640 × 480 pinhole with 384 px focal length
and a centered principal point. The assumed boresight is parent +X.
Optical +X is image right, +Y down and +Z forward. These are design
assumptions for simulation. The CAD exports contain no measured optics.
