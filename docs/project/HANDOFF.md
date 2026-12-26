# MoonRobo handoff

## 2026-12-24 · First powered right-hand LookAtHand

- ELF ran `look-right` directly on `eth0`. The capture contained one mode
  request and eight motor frames over 14.4 ms. ID 13 held +1.934° in the
  commands and feedback. The left and right shoulder roll targets held
  −8.273° and +3.901°.
- The sender stopped on `source telemetry expired` and deleted its DDS
  participant before the lift. The independent receiver recorded 1,042
  samples in the three-second observation window. The planner continued
  to log proposed references until it exited. Use the packet capture to
  establish which targets left the host. Physical handback remained for
  the on-site operator to confirm.
- Initial corrupt D455 buffers carried old timestamps and exhausted the
  timestamp-limited recording before the first valid frame. The next
  recording assigned presentation timestamps to decoded frames and
  captured 1,410 frames at 30 fps. Use the separate host timing log and
  raw joint timestamps for synchronization.
- Private video and logs remain on ELF in
  `~/moonrobo/e1-core/runs/look-right-live-3gvd6s`.

## 2026-12-24 · Powered LookAtHand with five-frame following

- ELF ran the stage directly over `eth0`. The recorded targets held
  all 23 positions during the opening, then changed only both shoulder
  rolls during boundary return. Just before lift, the roll targets
  were −0.011° and +0.005°. Feedback was −3.202° and +3.158°.
- The first lift target was at 13.002 s. At 17.335 s the planner
  stopped on motor 2 (left shoulder yaw). The latest target was
  −6.307° and the first five outlying feedback frames reported
  −1.279°, a 5.028° difference.
- The sender published 8,082 motor frames and one mode request before
  deleting its DDS participant. The independent capture retained
  1,046 samples during the three-second observation after disconnect.
  Physical handback is for the on-site operator to verify. The ELF run
  files are in `~/moonrobo/e1-core/runs/look-left-five-cOPeL0Oc`.

## 2026-12-24 · Single-packet ankle roll excursions

- The powered `look-left` capture contains isolated excursions on both
  ankle roll slots, 10 and 21. The core omits following-error checks
  during the opening hold and the boundary return. It begins them
  after emitting the first lift target. The planner counts every raw
  feedback frame for each physical motor. Five consecutive outlying
  frames on any one motor stop the stage. A return within tolerance
  clears that motor's count. The raw capture retains the original values.
- The preflight reader, independent observer and LookAtHand planner
  retain the reserved status record at slot 23 in the received layout.
  They no longer interpret its fields as motor health.

## 2026-12-24 · First powered LookAtHand run on ELF

- The `.192` coordinator ran directly over `eth0` and issued one mode
  request and 727 motor frames. It stopped after 1.568 s during the
  opening hold. Neither the boundary return nor the lift started.
- The left ankle roll target stayed at +1.993°. The status frames
  around the stop read +1.759°, −9.890° and +1.759°. The first sample
  after the spike arrived 2.9 ms later. These are encoder reports.
  The single excursion tripped the planner's existing following limit.
- The sender deleted its DDS participant. The coordinator recorded
  1,040 further status samples during its post-disconnect observation.
  The on-site operator confirmed factory control was restored. The run data are in
  `~/moonrobo/e1-core/runs/look-left-mp7fv6Ka` on ELF.

## 2026-12-24 · LookAtHand sender on ELF

- The `--with-sender` build adds `bin/e1_sender` and the core's
  `look-left-live` input. The [new stage](../../deploy/e1/README.md#shadow-and-explicit-powered-stages)
  uses the existing January publication and stop loop. The stage
  coordinator supplies current decoded feedback.
- The LookAtHand stage uses current preflight and decoded feedback.
  Pass `-` for the coordinator's handback argument. Prior handback
  stays part of the legacy elbow and actor workflows that require it.
  Building the sender and running the telemetry service never open
  its motor or mode writers.

## 2026-12-24 · Continuous motor readings on ELF

- The user service `moonrobo-e1-telemetry.service` runs
  [`link record`](../../deploy/e1/README.md#latest-motor-values-on-elf)
  on ELF. It replaces `/run/user/1000/moonrobo-e1/latest.json` in
  memory. The source and receive timestamps distinguish a new sample
  from the last sample retained during a gap.
- Source `1798124414830700247` was saved from the stream. The board
  generated 1,401 left-hand references from that snapshot. These are
  target angles. The live stream records actual angles, velocities,
  torques and error codes. No motor writer was started.

## 2026-12-24 · Motor frame encoding on ELF

- [Local encoder pipeline](../../firmware/e1/README.md#motor-frame-encoding-on-elf)
  runs on `.192`. Its packet constructor is shared with the existing
  January sender. The reader and deployment connection bypassed Atlas.
- Source `1798123679310208183` supplied the opening from 582 received
  samples. The selected sample contained 23 body motor readings with
  zero error codes. The timeline kept the left elbow at its measured
  value through the three-second hold and ten-second shoulder return.
  The encoder produced 1,401 frames through 28 seconds in software.
- The live January entry still validates its existing stage set. The
  encoder only prepares packets in memory. No mode or motor command
  was sent, and powered motion was not observed.

## 2026-12-24 · Nearest-boundary left-hand reference

- [`bench look-left --nearest`](../../firmware/e1/README.md#nearest-boundary-lookathand)
  uses all 23 readings. Omitting `--nearest` selects the older three-axis
  zeroing bench, which also changes a positive in-range elbow angle.
- On ELF, source `1798123050628925647` gave two corrections, IDs 1
  and 12. The remaining 21 references held their initial angles until
  the lift at 13 s. Wrist and tip first projected into the estimated
  frame at 21.88 s. The software rise ended at 28 s.
- The Ethernet reader and the SSH deployment both ran without Atlas.
  The measurements were real, the reference times and projections were
  computed, and no motor or mode commands were sent.

## 2026-12-24 · E1 cable moved to ELF

- [Current wiring](../../firmware/e1/README.md#current-wiring) puts the
  direct reader and the shared core on ELF (`.192`). Atlas (`.191`,
  `QaQ`) is for compute. Its former `~/moonrobo/e1-core/bin/driver`
  was removed. Treat the Atlas commands and recordings below as historical.
- [ELF setup](../../deploy/e1/README.md#direct-elf-opening) uses `eth0`
  with `192.168.55.101/24`. `MoonRobo-E1` now persists under
  `/etc/NetworkManager/system-connections/` with autoconnect priority 100.
  The original in-memory profile had no autoconnect. Reloading the saved
  profile preserved the direct route to `192.168.55.102` and the Wi-Fi
  default route. No reboot or automatic motion service was involved.
- Stage with `--with-link`. For the ARM64 CycloneDDS 11.1.0 Python build
  use matching Python headers. Supply private include paths through
  `CPATH`. Overriding the distribution's entire `CFLAGS` changed the
  build and caused an assertion in `serdata_to_sample` during reception.
- A former sender check incorrectly applied the January fold's zero
  elbow ceiling to raw measurements. The reader preserves every angle.
  Only feedback presence and raw error codes go into the separate
  [motor log](../qualification/E1_MOTOR_FEEDBACK_20261224.md).
  The log cannot confirm drive enablement.
  The log runs after the session and supplies no inputs to it.
- [Direct measurements](../qualification/E1_LOOK_AT_HAND_20261219.md#direct-elf-feedback--24-december)
  matched 328 complete observer events and four one-shot references.
  Keep source timestamps as strings. E1 and ELF differed by roughly
  1,591 s. Measure durations with one monotonic clock.
- `link arm-opening` stops after one local reference. No motor writer,
  loaded hold, physical return or handback was tested.

## 2026-12-24 · Standalone Atlas hold retired

- ELF at `.192` owns [one measured reference](../../firmware/e1/README.md#one-measured-reference).
  The installed ARM64 binary returned all 23 saved angles unchanged in
  a CLI test with a synthetic timestamp. This test had no motor output.
- Before its removal the Atlas `~/moonrobo/e1-core/bin/driver` rejected `--stage hold`
  during argument parsing. Both launchers and the planner dropped the
  standalone live and shadow routes. Use `MOONROBO_E1_CONTROLLER` for
  the supported elbow planner.
- Four private [Atlas launchers](../../deploy/e1/README.md#feedback-driven-actor-elbows)
  had their own stage selectors outside this checkout. Their sources and
  the two installed release executables were updated directly on Atlas.
  Reinstalling an older November wrapper would restore its obsolete menu.
- [Prior handback](../../deploy/e1/README.md#shadow-and-explicit-powered-stages)
  remains a dependency of live `elbow`, `typing-elbows` and default
  `actor-elbows`. No current stage issues a new qualifying hold receipt.
  Preserve the old records for analysis. A successful reference capture
  on ELF supplies no evidence of control transfer or stability.

## 2026-12-24 · Left arm preparation

- For LookAtHand, an empty interval report can still require movement.
  The [ELF software task](../../firmware/e1/README.md#left-hand-bench)
  returns SDK IDs 1, 3 and 12 to zero even when the initial readings
  lie within travel. The older shoulder-only task keeps ID 3 fixed.
  The remaining Atlas elbow stages keep shoulders fixed and cannot run
  this three-axis trajectory.
- [Opening intervals and board result](../qualification/E1_LOOK_AT_HAND_20261219.md#arm-recovery-and-opening-check--24-december).
  The SDK accepts +0.011° at elbow ID 3. The sender's elbow interval
  ends at zero. Comparing the SDK table alone allowed startup to advance
  past the roll corrections and fail at the elbow. Preserve raw sensor
  values and use the task-specific boundary for preparation.
- The stationary path previously constructed the gentle fold even for
  a hold. Keep the fold excursion in the relative motion check. The
  shared session confirms the boundary from feedback before solving
  the slow lift. Only the software board executes that sequence.

## 2026-12-24 · E1 feedback on ELF

- The [live D455 comparison](../qualification/E1_LOOK_AT_HAND_20261219.md#atlas-to-elf-feedback-and-d455--24-december)
  matched all 23 angles on ELF for 300 distinct frame poses. Use one
  Atlas receiver with `receive DIR --camera` for both followers. The
  installed 80 ms mirror could pair every frame while reusing 120 poses
  for 300 frames. Count distinct `source_ns` strings as well as pairs.
- Stopping the receiver expires the mirror while `eno1` still has
  carrier. A terminal `last_good` is historical. The estimated optical
  projection cannot certify hand visibility or a powered hold.

## 2026-12-20 · MoonLink and MoonMold body integration

- [Shared LookAtHand runs](../qualification/E1_T1_LOOK_AT_HAND.md) use
  the same session as the E1 roll bench. Follow the named parent for
  each camera. Forearm rotation moves T1's wrist camera even if wrist
  pitch and yaw are held. The right arm already has reflected URDF axes.
  Do not apply the E1 sign twice.
- With the R01 pose, the left arm needed 105° elbow flexion to center
  the projected segment with roll fixed. Keeping the 90° fold and iterating
  shoulder corrections alone diverged. A paired E1 recording still
  uses its own root, joints and camera parameters.
- MoonLink owns dimensions, joint axes, revisions and assembly evidence.
  MoonMold evaluates and exports geometry. MoonRobo owns kinematics, task
  execution and replay. The upper-body R01 scene contains 48 envelopes,
  including front and forearm cameras. A rendered lens alone supplies no
  calibrated optical frame.
- MoonLink's R01 kinematic URDF uses single quotes. A double-quote-only
  attribute reader discarded the link and joint names. Load the original
  XML directly. R01 has no collision geometry. The separate Wrist65 R03
  study has a 66 mm wrist spacing instead of R01's 24 mm. Replaying its
  1 kg side grasp matched all 1,601 archived samples after the parser fix.

## 2026-12-20 · Atlas eno1 and ELF

- The E1 Ethernet interface belongs to Atlas (`.191`). ELF (`.192`)
  currently has management connectivity over Wi-Fi. Check carrier on Atlas
  even when both SSH sessions work.
- The E1 mirror orders joints by model name. In the November 19 capture
  the shoulder rolls appear at zero-based indices 14 and 19, mapping to
  SDK IDs 1 and 12. Use the receiver's `joint-map.json` with the names
  in each sample. Keep `source_ns` as a decimal string throughout.
- The [direct SSH pipe](../../firmware/e1/README.md#current-wiring)
  ran between Atlas and ELF without routing sample data through the Mac.
  The two machines use a separate SSH login from the Mac. The installed
  follower and ELF observer matched all 23 angles on saved input. Carrier
  was still zero during the live check. No actuator command was sent.

## 2026-12-20 · ELF control core

- The [native bench](../../firmware/e1/README.md) runs on ELF
  (`192.168.2.192`, Linux ARM64). It has its own clock and software joint
  model. The startup position can come from a single saved frame. Later
  observations, including the initial displacement, come from the model.
  No physical takeover, motor output or handback occurred.
- ELF was reachable over Wi-Fi while the Atlas E1 link (`eno1`) reported
  `NO-CARRIER`. An SSH connection to ELF alone establishes no live motor
  feedback. The standalone executable has no DDS or motor transport.
- The staged build needs the matching MoonBit UTF and backtrace sources in
  addition to the environment and runtime. The source bundle passed the
  normal, stop and blocked-feedback tests with GCC 11 on ELF.

## 2026-12-20 · Shoulder roll reference

- [Ten-second return](../../deploy/e1/README.md#ten-second-shoulder-return)
  starts from the unmodified measured frame. Projecting the reading to
  the nearest boundary first would erase both starting offsets. Sample
  the fixed starting angles by elapsed time. Replacing them with each
  new reading would change the speed.
- The reference is independent of the live startup wait. Its endpoint
  supplies no measured feedback or control handover.

## 2026-12-20 · E1 startup order

- The [SDK stance startup](../../deploy/e1/README.md#natural-starting-pose)
  now waits for measured recovery before constructing the stationary
  detector. Starting that detector at the outlying pose would count
  shoulder recovery as drift from the old reference. The original
  startup deadline still runs during the wait.
- The planner's stdout goes directly to the command sender. Keep
  `await-range` diagnostics on stderr (`planner.log`). The current owner
  must supply the movement. This change adds no motor command for recovery
  or LookAtHand. The supported elbow still has its own fold limits.

## 2026-12-20 · Joint boundaries and the SDK standing pose

- [`sdk-boundary-pose`](../../deploy/e1/README.md#nearest-in-range-pose)
  joins readings by motor ID. The RoboBook names slot 23
  `waist_2_joint`, but the January status record reserves that slot.
  Counting it as a joint produces a spurious correction. Keep the measured
  radians intact when calculating the 23-joint endpoint. The optional
  degree ranges apply only to that calculation.
- The standalone `actor-elbows` source bundle needs `src/e1_pose` for
  the SDK table. The staging script now uses MoonBit script frontmatter
  and the workspace's async version. Its older 0.20.2 dependency failed
  to compile with the current toolchain.
- Returning an outlying angle to its nearest bound leaves in-range
  targets unchanged. The delivered SDK's `LowController::handleStandMode`
  interpolates a whole-body pose, including hips, knees and ankles.
  Its `standJointAngles_` comes from `standjointState_` in
  `include/lowcontroller.h`, in the order defined in `include/common.h`.
  The user and policy defaults in `ning_user.yaml` and `e1_ac.yaml`
  describe different poses. None establishes the modified unit's
  shoulder encoder limits. See the [source identification](../qualification/E1_HOLD_LOAD_20261219.md#who-stopped-the-shoulder-targets).

## 2026-12-20 · Right shoulder and natural rest

- [Operator movement identified right shoulder roll](../qualification/E1_LOOK_AT_HAND_20261219.md#right-shoulder-identification-and-proposed-ready-pose--20-december)
  as ID 12. Outward travel decreased its reading. The two rest samples
  differed by 1.224°. Keep observed rest separate from a calibrated zero
  or a powered ready pose.
- The suspended hold also validates the gentle elbow fold. The latest
  positive ID 3 reading would fail the fold's first zero-offset point.
  No physical rejection occurred. The earlier successful hold shadows
  used a slightly negative elbow reading.

## 2026-12-20 · Settling in the powered November captures

- [November 19 feedback](../qualification/E1_HOLD_LOAD_20261219.md#did-the-powered-e1-settle-on-november-19)
  shows stable ankle medians from 5 to 180 s under repeated elbow motion.
  Relative to the 5 s orientation the IMU rotated at most 0.343° and
  0.503°. Relative to the initial pose the first second reached about
  5.56°. Report the reference and interval with each measurement. Neither
  run tested a stationary five-second hold before elbow motion.

## 2026-12-20 · Suspended hold and delayed movement

- The [two live zero-feedforward shadows](../qualification/E1_HOLD_LOAD_20261219.md#two-real-time-shadow-runs)
  completed with current readings and fixed targets. The suspended
  planner did not encounter the supported elbow profile's 5° check.
  No command writers existed. The 0.138° historical repeat error
  measures agreement between two sets of offsets.
- For the [November 19 short send](../qualification/E1_HOLD_LOAD_20261219.md#what-happened-after-a-36-ms-send),
  inspect `wire_window.post_send_windows` alongside the raw peaks.
  Both ankle pitch medians were still about 5.2° from the starting pose
  600–700 ms after the last of 19 packets.

## 2026-12-20 · November 19 torque recovery

- The original November 19 JSON exports omit torque. [Recover it](../../deploy/e1/README.md#compare-live-load-with-an-archived-hold)
  from the matching wire status, keeping the motor command feedforward
  separate. For the [repeat comparison](../qualification/E1_HOLD_LOAD_20261219.md#recovered-suspended-loads-and-live-comparison--20-december)
  use the optional second seed to exclude later feedback. A one-second
  window anchored at the first input packet can cross the switch. Adding
  a static load correction increased prediction error on all three
  comparisons. No powered trial used these estimates.

## 2026-12-20 · E1 support under load

- The [live support reader](../../deploy/e1/README.md#observe-support-on-the-live-status-stream)
  separates offset from the starting pose and motion between windows.
  The November 23 operator chose the relative 5° allowance. The November
  19 suspended runs had already changed the elbow target by 1.023 s.
  Calling the first three seconds a stationary hold mixes two phases.
  Compare [the original target times and feedback](../qualification/E1_LOOK_AT_HAND_20261219.md#live-support-observation--20-december)
  before interpreting an ankle offset as ongoing drift.

## 2026-12-20 · E1 ankle recovery

- The [November 19 comparison](../qualification/E1_LOOK_AT_HAND_20261219.md#ankle-recovery-review--20-december)
  found two right-roll offsets consistent with measured velocity.
  The recorded hold review now explains both, then stops on sustained
  left ankle pitch displacement. Use the original source timestamps and keep
  the pre-switch reference. Do not infer a stationary hold from a
  completed suspended elbow trajectory.

## 2026-12-19 · Whole-body takeover

- A [shoulder range stop](../qualification/E1_HOLD_LOAD_20261219.md#who-stopped-the-shoulder-targets)
  in the supported planner or sender comes from MoonRobo's table comparison.
  November 19 motor packets carried both signed rolls unchanged. For a
  first-target audit use the planner's exact telemetry source timestamp.
  The last pre-send packet can differ. The first second of measured
  motion can extend past a short send window.
- Measure the [movement after a short send](../qualification/E1_HOLD_LOAD_20261219.md#short-transfer-and-movement-after-the-last-packet)
  using `measure_trial.mbtx --wire-ns` with timestamps from the motor
  capture. Left shoulder roll peaked 103 ms after the last motor frame.
  Planner timestamps and sender teardown describe different intervals.
- The [holding load comparison](../qualification/E1_HOLD_LOAD_20261219.md)
  found that torque-based estimates predicted shoulder movement direction
  but a simple history average performed better on repeated poses. The
  current left roll is outside the eight November 23 starts in that set.
  Use the measured sample span and report count. Some actor recordings
  have a gap just before their one-second observation window.
- The [two packet captures](../qualification/E1_SUPPORTED_ELBOW_20261219.md#whole-body-takeover-review)
  show a motor frame before the mode request. Use the same capture clock
  for both events. A proposal timestamp does not locate the switch.
- Reusing measured positions can discard the previous holding effort.
  The [offline comparison](../../deploy/e1/README.md) needs an outgoing
  control law matched to the same sample. A sensor `tau` field or a later
  MoonRobo proposal cannot reconstruct the factory command. A null
  `modeled_transfer` means the effort change is unknown.

## 2026-12-19 · LookAtHand

- [Run the hold and hand review together](../qualification/E1_LOOK_AT_HAND_20261219.md#from-one-measured-pose-through-hold-and-hand-projection)
  with `--review-look-at-hand`. The four-axis simulation shares the
  cockpit model. Replaying the November 19 roll pairs alone passes. The
  original full-trace review stopped at right ankle recovery. A successful
  observation with no targets does not qualify a powered hold.
- The [left-arm observation](../qualification/E1_LOOK_AT_HAND_20261219.md#left-hand-with-both-shoulder-rolls-fixed--physical-preflight)
  has continuous sequence numbers but a 15.711 ms application arrival
  interval. Check both source and arrival clocks. Zero drift in this
  passive trace cannot establish roll tracking under power.
- A preview that copies a measured shoulder roll must leave it unchanged.
  Earlier previews clamped even identical edits to the assembly limits.
  The natural stance replay preserves both signed samples for all 1,551
  ticks at the default pace and 251 ticks in the short preview. Freeze
  the entire starting row once. Copying each feedback sample into the
  target would allow the reference to drift.
- Match the frame's `pose.source_ns` to the original SDK packet, then
  check the full-rate stream **before** sampling at 50 Hz. In the
  [whole-body replay](../qualification/E1_LOOK_AT_HAND_20261219.md#slow-lift-from-the-measured-whole-body-pose),
  sampling first hid the next packet that confirmed recovery at ankle
  slot 21. The numeric hold test does not perform SDK command admission.
- A centered projection can still be occluded. The initial virtual eye
  was 61 mm forward of the waist yaw axis, inside the head mesh, which
  reaches 96 mm. The [simulated mount](../qualification/E1_LOOK_AT_HAND_20261219.md)
  uses 110 mm. Verify the rendered eye pass as well as the projection.
  This offset is a rendering assumption. Keep it out of hardware calibration.
- The observation panel now has two canvases. Target the orbit canvas
  explicitly when loading the viewer and hiding an unpaired pose. The eye
  pass is a simulation. Discarding the preview restores the original JPEG.

## 2026-12-19 · Supported hold and 90° elbow replay

- [The new review](../qualification/E1_SUPPORTED_ELBOW_20261219.md)
  separates three seconds of supported hold feedback from the suspended
  `elbow90` path. The two calculations use different leg feedback.
  A successful simulated return cannot establish physical handback.
- Use `--review-hold90` on full-rate recordings. Both the short and
  slow references can peak at −90°. Derive the duration, midpoint and
  stop condition from the clip. A fixed 751-frame limit had truncated
  the slow shadow before the first 16 seconds had elapsed.

## 2026-12-19 · E1 supported natural-stance shadow

- [The fresh live shadow](../qualification/E1_SUPPORTED_ELBOW_20261219.md)
  accepted normal knees with `deploy/e1/supported-sdk-stance.json`. The
  Atlas test used an isolated planner build. The installed November
  launcher still selects the older profile and sender.
- Shoulder roll stayed constant within each recording, but the left
  baseline changed from −4.579° to −4.623° between recordings. The
  latter falls below the assembly model's −0.08 rad limit. A natural
  pose defines relative movement only. Preserve both raw signs.
- Compare the [initial powered hold](../qualification/E1_SUPPORTED_ELBOW_20261219.md#shoulder-movement-before-the-elbow-fold)
  separately from the fold. The two November runs reached peak left
  shoulder displacement within 232 ms, before any elbow target changed.
- Frame 750 with zero target events is possible in observation mode.
  The stopped session cannot supply the SDK-stance audit. The following
  1,040 feedback records show continued reception after planner exit.
  They cannot identify the physical controller.

## 2026-12-19 · E1 natural stance and independent capture

- The [Atlas Ethernet run](../qualification/E1_SUPPORTED_ELBOW_20261219.md)
  verified all 10,450 decoded samples. The natural starting pose is
  packet 825369. Shoulder rolls at SDK 1 and 12 stayed at −4.579° and
  +1.475°. Both fit the assembly model and fall outside the SDK table.
  Preserve raw signs. A stationary target still goes to the motor.
- Check `stance.within_sdk_ranges` separately from the replay's final
  offset. A shadow planner stop left a diagnostic line after its JSON
  stop event. Count events by kind. A shadow has no command owner or
  physical handback. Capture authentication applied only to that terminal.

## 2026-12-19 · E1 supported elbow preflight

- A [full-rate follow-up](../qualification/E1_SUPPORTED_ELBOW_20261219.md#follow-up--fresh-stance-and-full-rate-replay)
  showed that both knees were within ordinary SDK travel. The installed
  planner and sender require the separate November exception. Use
  `e1_elbow_shadow --review-supported` for an offline comparison. The
  CycloneDDS application trace lacks independent wire evidence. Never
  use the downsampled mirror to classify a one-packet ankle excursion.
- [The actual E1](../qualification/E1_SUPPORTED_ELBOW_20261219.md) passed
  DDS discovery with a +10.415° right knee. The supported owner requires
  the exact November raw-pose exception (−0.273°) even in shadow. The
  5° drift budget does not apply to this check. No takeover occurred.
- The left elbow crossed zero in one of 475 mirror poses. Preserve the
  sign when diagnosing startup or tracking stops. The Atlas follower's
  termination message damaged its first redirected row. A bounded pipe
  retained complete rows on the second capture.

## E1 upper-body and contact rehearsal

- All 1,725 poses in the December 18 RGB-D capture have a left elbow of
  +0.000190735 rad. The ordinary angle label rounds to 0.0°. The stricter
  supported elbow profile requires a starting angle at or below zero.
  Show the full discrepancy on rejection and leave the recording intact.
  A right-arm mirror exercises the simulator only.
- The [trial checks](../qualification/E1_MOTION_REHEARSAL.md) separate
  command return, feedback and physical handback. The archived left elbow
  still had a −1.33° offset at the end of the active stage.
- Reverse the arm keyframes for withdrawal, then advance block dynamics
  forward at each tick. Reversing a combined arm and object trace would
  pull the released object back. Use the FK tip at each tick for contact.

## 2026-12-18 · E1 registered RGB-D

- The D455 SDK can repeat a stale depth sample across startup color frames.
  Match increasing global timestamps within half a frame after warmup.
  The active color profile has nonzero inverse Brown–Conrady coefficients.
  Rectify color as well as projecting depth. A zero sample stays missing.
- The [RGB-D run](../qualification/E1_RGBD_20261218.md) spooled 600 KiB
  per frame in ELF tmpfs. Budget space before recording and copy the
  verified depth directory beside the local media before clearing the spool.
  Look up depth by the color timestamp. Frame counters started 29 apart.
- A floor fit leaves horizontal translation and yaw undetermined. The
  outward view contained no E1 landmark. Never import the rehearsal's
  nominal root height or a test mount as a measured camera pose.

## 2026-12-18 · E1 reach preview

- ELF exposed D455 Z16 on the video capture interface at USB 1.0. The
  by-ID index 0 was color. Confirm formats before reading either device.
  Starting color first, then depth a second later with eight buffers,
  sustained [both streams at 29.96 fps](../qualification/E1_SHADOW_REACH_20261218.md).
  Matching dimensions alone cannot register depth to color.
- A straight E1 elbow can trap a local fit at its extension stop. The
  shadow compares a bent seed and preserves the original first and last
  samples. A small simulated residual gives no bound on physical error.
  Archived strokes showed roughly 30 mm p95 separation between commanded
  and feedback-derived tip positions.
- The depth importer requires the exact camera and transform timestamps.
  A pose seek must also invalidate a pending file read. The ordinary RGB
  recording supplies no calibrated extrinsics or depth.

## 2026-12-18 · ELF storage

- The 28.9 GiB eMMC is split between root and a persistent `/userdata`
  filesystem. The [verified migration](../qualification/E1_ELF_STORAGE_20261218.md)
  restored 5.2 GiB of root headroom. Conda and pip keep their home paths.
  Check both mounts if either appears missing. The x11vnc display retry
  loop is a noisy syslog source. Its remote access settings are unchanged.

## 2026-12-18 · E1 paired video and measured pose

- On ELF, V4L2 timestamp auto-detection reported “Unknown timestamps”
  after long uptime. Use `mono2abs` for this D455. Converting a wall clock
  twice, comparing DDS directly to ELF, or using local receipt order all
  give misleading pairings. The DDS clock differed by about 26 minutes.
- The committed mirror file can change between stat and read. The timed
  follower reads both through one open handle. The deployed September
  Moon toolchain needs the [older import syntax](../../cmd/neck_camera/README.md#paired-e1-observations).
- High-quality JPEG at `-q:v 5` fell behind by seconds on the original
  route. The [current 30 fps path](../qualification/E1_LOW_LATENCY_20261218.md)
  uses one 4:2:0 JPEG encode at `-q:v 13`. A fixed four-frame delay adds
  133 ms. Keep source cadence for replay and follow the newest pair live.
- Run a single Atlas receiver with `receive DIR --camera` for paired
  capture. The regular 80 ms mirror skips samples. A late atomic write
  can make a DDS timestamp look 105 ms newer if the clock is re-anchored
  to that write. Keep the established mapping through the delay and recovery.
- Distinguish the Atlas–ELF LAN hop from the Mac access route. This Mac
  needed LunaNexa to reach Atlas. Check the SSH peer when reusing a socket
  because the master already selected its route.
- An ELF filesystem with free inodes can still reject an SSH key write
  when ordinary user blocks reach zero. Check available blocks and verify
  a fresh key-only session with control connection reuse disabled.

## 2026-12-18 · E1 replay and reach rehearsal

- The bundled `7k-lift` travels several metres. A view anchored to frame
  zero goes blank by frame 476. Follow root XY for rendering, subtract the
  same offset from both markers and measure distances in recording space.
  Replay quaternions use XYZW. MoonPhys uses WXYZ and a floating base
  contributes six velocity columns versus seven pose entries.
- Use the hinge stops for manual angles. The MJCF position servos have
  unbounded controls. A range input steps from its minimum, so round
  degree endpoints inward to the slider grid. In WebKit the old minimum
  made 15° snap to 15.045626°.
- Build the rehearsal via `npm run build:browser`. Trimming literal tabs
  and newlines from the generated MJCF lexer changes XML parsing. Keep
  them escaped by the package's esbuild option.
- The full example has 50 geometry instances. Only the compact packaged
  seed uses `MOONROBO_SEED=1` (six). See the [reproduction notes](../qualification/E1_REHEARSAL_20261218.md).

## 2026-12-13 · Shared-compute diagnostics

- `scripts/stage_trial_control.mbtx` writes the standalone MoonBit control
  and guard into a fresh staging folder. It accepts `saved`, `padding` or
  `precision` and a destination. This step uses only checkout files. The
  three experiment launchers also transfer and run on the original host.
- The host needs a compatible native MoonBit toolchain and the original
  October dataset, checkpoint and image. `scripts/trial_runner.mbtx` checks
  the reference adapter hashes before launching. The PyTorch comparison
  depends on that installation's SharedProbe. The two geometry checks also
  depend on its compiler contract and two corrected geometry modules.
  These frozen references cannot be recreated from the application alone.
- For offline validation, run
  `moon -C scripts/trial_control run --target native . -- cpu-check`.
  Set `MOONROBO_TRIAL_LIBPYTHON` and `MOONROBO_TRIAL_PYTHON` to a matching
  shared library and Python executable with PyTorch installed. The CPU test
  checks saved tensors, backward hooks, FX names, strides, MLP compilation
  selection and comparison metrics. CUDA replay, timing and precision
  comparisons remain unverified.

## 2026-12-13 · MoonBit browser, E1 and learning tools

- Edit browser logic under `ui/rabbita-cockpit/browser`. Run
  `npm run build:browser` followed by `npm run check:browser` there. The
  checked-in JavaScript and external Playwright probes are generated.
  Renderer assets are a separate MoonRend release. Exercise the standalone
  console with a real browser clock. Virtual time can outpace frame delivery
  and trigger the camera timeout.
- Desktop E1 sidecars use the native CLI. The January deployment has its own
  compiled MoonBit driver. See `deploy/e1/README.md` for build paths and the
  required CPython and pinned CycloneDDS binding. Run `verify-codec` before
  interpreting wire captures. Passing offline guards and matching IDL type
  IDs does not establish hardware timing or physical handback.
- `providers/motion_learning` contains the native memory planner, streaming
  boundary comparison and static FX diagnostics. The latter use CPython AST
  APIs only for syntax and canonicalization. No models, GPUs, devices or DDS
  participants were exercised during this migration.

## 2026-12-13 · Packaged cockpit workflows

- Launch the macOS bundle with an isolated home and the bundled E1 book.
  The sample frame stays at zero. Submit two different questions, then
  evaluate and preview two different commands. Check that both messages,
  four receipts and two dry runs survive. Activity uses the latest action
  time because the book lists files alphabetically.
- Verify draft switching inside WebKit. The packaged runtime silently
  declines browser confirmation prompts. The in-app dialog covers robot
  changes, T1 reports, Design and Trials. Rabbita also captures ordinary
  anchor clicks, including links that request a new window. The camera and
  headset links need the browser's default click action.
- Run `scripts/verify_operator.mjs` against the packaged loopback URL with
  `MOONROBO_SEED=1`. It checks both languages, phone layouts, offline
  telemetry, draft recovery and history without sending writes. For editor
  save, restore, trial import and report persistence, use disposable books.
  After Preview, change the size again before Save Edit and check both the
  saved source and the geometry panel.
- For a recording-only book, select `?robot=g1-simulation` explicitly.
  The archived example has its own 48-study index. An empty workspace
  registry must leave it intact. Check the replay cursor above the phone
  navigation and reopen the same recording after reload.
- The package pass used local simulation, recordings and dry runs. It
  exercised viewer links with stand-in pages. Live bridges, physical motion,
  camera feeds and headset tracking were outside this pass.

## 2026-12-13 · Compact E1 simulation training

- The native [E1 CPU profile](../../src/learning_e1_training/README.md)
  runs the scalar world model, actor and critic on a prepared dataset.
  E1 shares the 29-channel layout. Use its own 23 or 24 neutral positions.
  Mask padded channels in collection, model fitting and imagined policy
  updates. Projecting only at the physical environment still lets the
  optimizer learn through fictitious joints.
- The bundled 23-axis reference test checks both physical and padded output
  biases, two training iterations and refusal to overwrite the result. It is
  a compact simulation diagnostic. It has no distributed, resume or hardware
  semantics. Keep the LunaGrad G1 worker restricted to the qualified G1 profile.

## 2026-12-13 · Independent cockpit previews

The main cockpit build leaves three separate output directories untouched.
After a renderer or physics change, check those previews for obsolete
bundles too. In `ui/rabbita-cockpit`, use `npm run build:e1-live` for
`dist-e1-live`, `npm run build -- --outDir dist-e1-review` for
`dist-e1-review` and `npm run build:compare` for
`../../target/robo-public/site`. Serve the comparison at its `/robo/` base.
These local builds do not publish the site or connect to a live robot.

## 2026-12-12 · MoonRend cockpit views

- The viewer modules import the local scene v1 ES module. After
  `npm run build:g1-physics`, run `node viewer/check-moonrend.mjs` in
  the cockpit with Chrome and Playwright installed. Set `G1_DESCRIPTION`
  to the G1 description directory with original meshes if the aligned
  data directory is absent. Packed collision meshes cannot supply the
  binary STL visuals for this test.
- The editor uses a local Z-up origin inside a Y-up scene. Exercise
  translation, revert and rotation through the pointer and check the
  emitted local transform. Checking only drawn triangle counts misses
  frame conversion errors.

## 2026-12-12 · MoonPhys CPU and browser

- The retired SDK exporter also had independent container entry points.
  Its four Spark gate scripts, generated gate helper and image builders
  are retired. The dated APIC results and [frozen configs](../migration-baselines/apic-producer/configs)
  remain available to interpret prior measurements. Use `prepare-model` and
  `collide-native` for offline MoonPhys checks. They do not export GPU graphs.
- [MoonPhys setup](../../src/learning_physics/MOONPHYS.md) and
  [validation](MOONPHYS_EVIDENCE.md) cover the G1 and E1 paths.
  Keep the solver package and cockpit bridge in sync. Build the generated
  ES module with `npm run build:g1-physics` before direct browser tests.
- G1's default root sits at z = 0. Supply a motion frame or valid standing
  state before stepping. Evaluate sliding friction at the foot because the
  pelvis can pitch forward while the foot remains planted.
- A packed mesh and its source STL are distinct simulation inputs.
  Pin the collision geometry alongside the scene. Historical films and
  solver results keep their provenance. MoonPhys rejects checkpoints
  from external simulators.
- The aligned runner scripts require MoonBit script frontmatter and the
  same async package version as the native module.
- Use `scripts/verify_g1_physics.mbtx` with absolute repo and output
  paths. Native executable locations depend on the workspace. The
  verifier invokes the packages directly and keeps its build inside the
  supplied output path. Verify transition repeatability separately from
  a controller's ability to balance.
- Menagerie `scene.xml` and `scene_mjx.xml` each include another file.
  Preserve both scene digests. The MJX model uses named contact pairs
  even when the geometry masks suppress automatic contacts. Resolve
  initial ground penetration separately from velocity impulses.
- The Noetix 24-axis assembly URDF has zero joint effort metadata. Use
  kinematic inspection only. Keep the calibrated scene and original
  vendor references separate during E1 model qualification. The suspended
  E1 simulator accepts one rigid weld at the free root's initial pose.
  It rejects configured relative poses, soft constraints and multi-body
  welds. Offline model preparation and collision queries use the MJCF
  directly. Keep binary-model records read-only.

## 2026-12-12 · Native FP32 training

- Current G1 provenance hashes the MoonBit provider sources. The collector
  from the earlier Linux qualification hashed a retired provider tree,
  so rebuild the collector for the current workspace. Keep earlier binaries
  and reports separate from current-run evidence.
- Study scripts still pass some filenames as inert native operation selectors.
  Source snapshots now contain MoonBit files. An archive that needs an
  unavailable RNG sequence must fail verification. The stream-v2 budgets
  describe historical archives and cannot admit a LunaGrad run.

- [LunaGrad training](../../src/learning_aligned/LUNAGRAD.md) uses
  `src/learning_aligned/cmd`. The former separate GPU command was retired
  because it required another tensor runtime even for external optimization.
- The banked ABI uses `liblunagrad_banked.so`. The ordinary CUDA plugin
  exports a different interface. Parent state at step zero omits moments
  and requires a unit critic normalizer until the first policy update.
- The 13,108th full outer iteration overflows a signed 32-bit world slot
  counter. Keep both large counters at 64 bits in memory and numeric in
  the existing JSON schema. Recover from a failed worker using a fresh
  runner because simulation and random draws have already advanced.
- A real G1 run completed 20 world, one actor and 20 critic updates,
  then the collector exited 139 before writing the original all-JSON
  checkpoint. Keep large learner planes in the single-file F64LE layout.
  The earlier world-only JSON file loaded successfully despite its
  836 MB size. A world-only check misses the post-policy failure.

## 2026-12-12 · Reopening recorded work

- A timer tick used to discard slow execution replies. Let each live group
  finish. Invalidate it on deliberate refresh or a changed selection. Keep
  parsed evidence within one host request so missing feedback is detected
  on the next one.
- Reusing a native `<details>` by list position can expand someone else's
  receipt after filtering. Key by the record and check the single undated
  failure as well as a large book.
- Console tests must create their own book even when `target/` is absent.
  Running the receipt tests alone exposed an accidental dependency on other
  suites. Only native tests can use the USB monitor's entropy and port APIs.
  Use `moon test --target js main` in the cockpit to select the UI package.
- Legacy T1 `scheduled` counts recorded rows. Only a saved plan can identify
  missing reports. An observed non-start consumes its reference and counts
  toward active minutes.
- G1 scene and joint names can stay identical when an included mass changes.
  Compare the model actually loaded for each side. Debug and Release also
  produced different numeric replay hashes on the same actor. Match build
  profiles and keep the complete schedule for fixed studies and passes.
  See the [follow-up checks](../qualification/MOONROBO_AFTER_REFACTOR_20261212.md#follow-up-verification).

## 2026-12-12 · Receipt visibility

- A passing text lookup can still leave the operator looking at the wrong
  part of the page. After Review attempt and expanding Evidence references,
  the receipt began below the viewport on both laptop and phone. Measure
  visibility before any test helper scrolls. The [redesign proposal](COCKPIT_REDESIGN.md)
  records both layouts and the exact fixture.

## 2026-12-13 · Resuming cockpit work

- A recorded G1 research book may have a MoonData root and no workspace
  robot snapshot. Requesting that snapshot returned HTTP 500 and labelled
  valid experiments offline. Use the MoonData root for recorded views.
  Keep explicit links separate from URLs generated while browsing.
- A snapshot ID can occur on several attempts. Keep receipt, bridge,
  task and capture identity together. A failed refresh may retain pending
  rows for inspection. Clear them on book or robot changes and never
  carry forward a verified count or command authority from an old read.
- The default X value of 0.10 failed native number-input validation with
  the integer step. Check fractional axes and keyboard tab focus in the
  [operator smoke test](../../scripts/verify_operator.mjs).
- The picker can change before the workspace URL and book have caught up.
  In reload tests wait for both `robot=workspace` and the ready library.
  Check the simulator action on a first visit and the saved comparison
  action on return. At compact heights the secondary action can be below
  the fold.

## 2026-12-12 · Comparing evidence across attempts

- Reuse the host execution report for display. Saved flags can outlive the
  supporting files. Filename order mixes task ID and time. Older attempts
  can remain unresolved even when the newest one is verified. Keep the
  snapshot producer's telemetry source and the current refresh revision.
- Compare the same handset only. Fn/Pause ends the monitor before an
  accepted sample. R2 has 14 ordinary button checks plus that stop check.
  New panel records retain the send offset. Older ones have the reply offset.
- The T1 interruption stops the hand with a suspended object. Preserve
  recovery status and operator drafts after failed save acknowledgements.
  A matching attempt reference is idempotent only with identical details.
- G1 First difference picked frame one on 486 pairs. All lack a separate
  body digest despite a bound scene and joint map. Keep comparison status,
  replay bookmarks and scoring separate. See the [baseline](../qualification/MOONROBO_EVIDENCE_20261212.md)
  and [verification](MOONROBO_NEXT_DECISIONS.md#verification).

## 2026-12-12 · Operator workflow verification

- A status fetch used to dispatch a ready task. Keep passive responses
  separate from explicit steps. Ignore outdated approvals after draft edits.
  The host serializes Int64 times as decimal strings. A second stringify
  loses their display value. Zero means the turn has no usable timestamp.
- Rabbita can reuse adjacent divs across tabs. Use separate mount points
  for external UI and test switching from the library to G1 with both
  outcome reviews open. Recheck that an empty registry has no replay action.
- Test the shipped six-piece URDF in a real packaged application-data path.
  The local E1 assembly uses STL, while the seed uses OBJ and primitives.
  Asset URLs must be relative to the RoboBook, even under Application Support.
- A T1B2 hello cannot distinguish R2 TFT from R01 input-only. The status
  sent for poll N precedes sample N. Never use the simulated response as
  independent panel evidence. See the [operator guide](../OPERATOR_WORKFLOW.md).

## 2026-12-12 · Interpreting the cockpit

- The example snapshot builds a mock bridge with age zero. Verify the source
  before interpreting freshness. The gateway loop and product capability
  percentages have different denominators. A saved approval message can
  coexist with a blocked live runtime.
- Check both the outer workspace and the embedded simulator target. The E1
  example can open a T1 simulation. A packaged G1 results export can also
  coexist with an empty workspace registry. See the
  [read-only reproduction](../qualification/READ_ONLY_COCKPIT_20261212.md).

## General Robot Console R01

- `src/robot_console_sim` shares the R2 simulated input path and separates the
  T1 and E1 pose state. Include source, generation, monotonic sequence and
  capture time checks when presenting each simulated JPEG frame. A transport
  change must clear enable and require neutral before a new enable.
- `scripts/package_robot_console_sim.mbtx` packages the MoonBit JS engine with
  its standalone browser view. The R2 firmware builder's `--input-only`
  variant disables the SPI status display and keeps T1B2 on USB. The default
  still builds the R2 status-display firmware.

## PICO 4 adapter

- PICO Browser needs a trusted HTTPS origin for an immersive session over the
  LAN. The camera relay stays on loopback. The adapter terminates TLS and
  proxies only camera reads. Localhost works for the desktop preview.
- WebXR's forward axis is −Z. Convert the headset orientation relative to the
  trigger press so positive pan turns right and positive tilt looks down. Keep
  a fixed camera panel in view and freeze the simulated neck on tracking loss.
- The desktop demo and WebXR session share the same preview model. Connect
  physical input only through the neck controller's existing execution gate.

## T1 R2 carrier

- The Pico SDK path under `firmware/t1_console_r2/pico` uses manual TinyUSB
  servicing and a scanline-at-a-time TFT update during input polling. Keep
  the CDC transmit FIFO large enough to queue a whole T1B2 reply atomically.
  The MoonBit build validates boot2 and the Cortex-M0+ vectors before writing
  UF2 and replays reports emitted by the firmware's own host-built core.
- Keep the display's enable inhibition latched across sampled interruptions
  and link loss. A new Ready reply with Enable released clears the latch.

- For the current MCP23017, wire Y to GPB0 and leave GPA7/GPB7 unused. The
  carrier firmware remaps GPB0 to the same T1B2 button bit. The R1 adapter
  still uses the original two-axis input contract.
- The R2 USB command drives only the native fixture. Its simulation evidence
  carries planar travel, wrist position and gripper state. The replay command
  uses the same parser and sample path with no serial device. Check nonce and
  sequence order separately from the fixture because it holds its terminal
  watchdog state after a timeout.

## 2026-11-29 · Offline T1 clearance

- The compact viewport URDF parser expects double-quoted XML attributes. The
  T1 packaging export normalizes generated attributes before using it.
- Validate the URDF tree and raw vector components before sampling. The
  interactive viewport substitutes zero for an invalid numeric component.
- The clearance command evaluates named collision proxies through the viewport
  FK. Visual mesh placement and the internal drive/bearing section still need
  their own checks.

## 2026-11-29 · MoonBit 1.0 RC1 migration

- The qualified compiler is `moonc v1.0.0-rc1+3c0520448`. Distinguish the
  release candidate from a final 1.0.0 release. Native warning-denied checks
  include the learning and hardware packages but do not execute them.
- Preserve JSON field names when renaming newly reserved identifiers. The
  solver `solver_module`, pipeline `pipeline_module`, telemetry
  `analysis_method`, and capture `method_name` fields retain their original
  wire names through derive-field renames.
- Cancellation no longer follows ordinary `Error` catches. Resource cleanup
  uses `errdefer`. Retain the real failure text for synchronous telemetry.
  Keep the Python scene owner alive even when only its child handles are read.
- MoonBit workspace builds put native executables under
  `_build/native/debug/build/vectie/moonrobo/cmd/`. Compare the bundle's
  paths with the artifact paths printed by Moon when upgrading the toolchain.
  Lepusa places executable resources beside the launcher in `Contents/MacOS`
  and keeps static UI and seed data in `Contents/Resources`.
- Vite emits the offline console as a static asset from the shared simulator
  engine. The D455 viewer belongs to the loopback relay because its stream
  and status URLs are relative to that origin.
- The desktop loopback listener can reopen a port with closed TCP connections
  in TIME_WAIT. Keep the active-listener check before enabling address reuse.
  BSD can otherwise bind a loopback address beside an active wildcard listener.
- Cockpit uses Rabbita 0.17.2 components and the supported command runtime.
  Legacy routine execution remains disabled. Test-only wire helpers live in
  white-box files. The 82 cockpit UI tests pass. Root robot/hardware/training
  tests were not run.
- Detailed evidence and remaining suite-wide validation are tracked by
  `../../../lunanexa/output/moonbit1-suite-migration-20261128/` on this Mac.
  The pre-existing untracked MoonWatt prototype remains separate from migration
  commits. Its JS compiler check and 44 pure tests were qualified independently.

## 2026-12-01 · MuJoCo CPU upgrade check

- On macOS ARM64, both MuJoCo 3.3.7 and 4.0.1 ran the pinned Menagerie G1 CPU
  experiment through the Python provider and the MoonBit native CLI. The 11
  native physics and reference-direction tests passed on each version. Build
  each native candidate in a fresh target directory using headers from the
  exact shared library release.
- Repeated Python datasets matched byte for byte within each version. The
  datasets differed across versions, and the native position-control wave
  trial at seed 1 changed from 62 to 63 control steps before falling. Bind
  replay evidence to the engine release and scene assets. Reports are in the
  ignored `target/mujoco-upgrade-4.0.1/` directory. The CPU dependency pin and
  the separate Isaac Lab/Newton/MuJoCo Warp stack retain their current versions.

## 2026-12-03 · SuperMimic APIC continuation

- Keep physical state and host episode/sampler state paired at one boundary.
  Use binary sidecars for numeric state; a JSON round-trip dropped the sign
  of zero in a saved action. The host fixture verifies continuation without
  reapplying context or resetting worlds.
- Retained sm121 G1 graph bundles are under `output/spark-runtime-20261024/`.
  The RTX 2080 validation host can check the native ABI source, but the graph
  continuation gate needs a Spark with safe memory headroom. Do not treat an
  exported numeric union as proof of exact physics resume.
- In bounded external learner mode, keep two applied outers instead of one:
  recovering the newest reruns the receipt verifier against its predecessor's
  three optimizer banks. Do not use a segment's absence from the newest
  replay manifest alone to authorize deletion. The four-outer retirement
  fixture protects segments that remain in the previous recovery window.
- A LunaRein APIC run must start from an opt-in paired `stream-v2` checkpoint
  (`--checkpoint-exact-apic`) produced by local training. A warm checkpoint
  does not become exact by changing a flag on resume. The pending external
  journal keeps the solver union and host episode sidecars together; expiry
  checks both protected pairs. Test the actual GPU cold restore before a
  sustained Spark run. Do not classify metadata-only or mock checks as
  simulator restart evidence.
- Evaluate an applied LunaRein generation from its own actor bank, not
  the local startup checkpoint. Use `--external-outer` with a retained
  collector journal; its per-outer normalizers are part of the policy.
  The parameter reader is shared with collector adoption. Bitwise matches
  on recorded actions do not establish full-clip policy quality.
- The opt-in GPU `evaluate --batched-clips` path assigns one clip per
  active world, like stock SMC, while retaining the scalar actor forward and
  shared per-clip scoring. Keep measured transitions distinct from all
  simulated steps, which include idle and finished worlds. A host fixture
  tests the schedule; qualify serial-versus-batched on physical APIC before
  interpreting performance or quality.
- `evaluate --tracking-rmse` uses the same post-action tracking calculation
  on serial and batched paths. The falling transition is included; idle
  slots are not. Stock `evaluate.py --record` stores pre-action states and
  omits the final post-action state, so align samples explicitly before
  comparing RMSE. Return and fall comparison is unaffected by that boundary.
- Use `--tracking-rmse-pre-action` with `cmd/supermimic_tracking` to pair
  stock NPZ and native tracking results. The comparison checks clip
  names, horizons and boundary, and does not subtract errors for unequal
  active prefix lengths. Keep the input motion catalog and scene provenance
  with both outputs; a score report is not proof of their identity.

## Factory 01 transfer screen

- See [the offline check](../FACTORY_MOTION.md) for the job format and
  modeled assumptions. The 25 mm forward, 15 mm right T2 tray displacement
  overlaps the standard inspection plate by 12 mm even if the board path
  clears the station. Check the side rails and installed footprints together.
- The archived Wrist65 R03 shoulder is 180 mm lower than the R04-derived
  one. Copying its final pose misses the target by over 200 mm on either
  new chain. A zero joint margin in a nominal transfer leaves no allowance
  for uncertainty. No result here releases motion or validates a cup seal.
