# E1 deployment

**ELF (`.192`) connects directly to E1 over `eth0`.** The board runs
[MoonRobo's shared core](../../firmware/e1/README.md) and a receive-only
`link`. Atlas (`.191`, host `QaQ`) is reserved for compute. Its former
`~/moonrobo/e1-core/bin/driver` has been removed. Neither its old
`eno1` relay nor its launchers participate in the current path.

The January commissioning driver and archived trial tools describe
a separate historical setup. The ELF package excludes that publisher.

See [findings and trial results](../../docs/E1_COMMISSIONING_FINDINGS.md) before
using this on a different firmware or unit. The robot exposes 24 motor records
for 23 modeled joints plus reserved slot 23. Mode 2 is a request, not a reported
firmware acknowledgement. Endpoint deletion is not physical handback evidence.

## Latest motor values on ELF

The `record` command subscribes to DDS status and replaces one JSON
file with the latest sample. It uses the [ELF environment](#direct-elf-opening).
The JSON contains the source timestamp, the ELF receipt time and all
motor records as received, including their raw error codes.

```sh
bin/link record "$XDG_RUNTIME_DIR/latest-e1.json"
```

The stream keeps the last values and their timestamp across a feedback
gap. It writes no history to disk. Playback, actuator decisions and old
handback reports are outside this recording path.

## Direct ELF opening

[Stage the board package](../../firmware/e1/README.md#build-on-elf-without-installing-moonbit)
using `--with-link`. The current ARM64 installation uses CPython 3.10
and a private CycloneDDS 11.1.0 C library and Python binding under
`dds-11.1.0`. Both are runtime dependencies of `link` only.
On ELF use a new output filename for each measurement.

```sh
cd ~/moonrobo/e1-core
ip route get 192.168.55.102
export MOONROBO_E1_DIR="$PWD"
export MOONROBO_E1_PYTHON=/usr/bin/python3
export MOONROBO_E1_LIBPYTHON=libpython3.10.so.1.0
export CYCLONEDDS_HOME="$PWD/dds-11.1.0"
export PYTHONPATH="$CYCLONEDDS_HOME/python"
export LD_LIBRARY_PATH="$CYCLONEDDS_HOME/lib"
export CYCLONEDDS_URI="file://$PWD/dds-elf.xml"
bin/link arm-opening "opening-$(date +%s).json"
```

The route should say `dev eth0 src 192.168.55.101`. NetworkManager
persists `MoonRobo-E1` in
`/etc/NetworkManager/system-connections/MoonRobo-E1.nmconnection`.
The profile selects the dedicated port before automatic Ethernet DHCP.
Wi-Fi keeps the default route. On a replacement ELF with no such profile,
create it once with the cable connected.

```sh
sudo nmcli connection add type ethernet ifname eth0 con-name MoonRobo-E1 \
  connection.autoconnect yes connection.autoconnect-priority 100 \
  ipv4.method manual ipv4.addresses 192.168.55.101/24 \
  ipv4.never-default yes ipv6.method disabled
```

To persist an existing temporary profile in place, use
`sudo nmcli connection modify MoonRobo-E1 connection.autoconnect yes connection.autoconnect-priority 100`.
Check `nmcli -f NAME,DEVICE,AUTOCONNECT,FILENAME connection show`
for the file under `/etc`. This enables the network only.

The [DDS profile](dds-elf.example.xml) selects the Ethernet interface
and E1 peer, leaving management traffic separate.

The reader starts its local `bin/e1_core arm-return` child, waits for
a complete stream, prepares the task, drains queued samples and submits
a new status. Compare `source_ns` and slots 0–22 with the returned
`arm_return.reference`. Slot 23 remains in the raw receipt only.
`matched` and `fresh` report the exchange. The elapsed time begins at
local sample receipt. The reader closes the task after that reference
and creates no command writer. This does not verify takeover, loaded
stability, a physical stop or handback.

After the exchange ends, the reader writes `<receipt>.joints.md`
from the saved receipt. This separate process lists feedback presence
and raw error codes for IDs 0–22. It does not compare angles, select
actions or indicate drive enablement. Logging errors go to stderr.
Regenerate the same log from a saved opening with
`bin/e1_core joint-log "$(cat opening.json)" > opening.json.joints.md`.

## Nearest in-range pose

Run the MoonRobo command from the repository root on a saved preflight
file (`last_motors[].pos`) or an SDK snapshot (`joints[].position`).
Both formats use radians and identify rows by `motor_id`.

```sh
moon run cmd/main --target native -- sdk-boundary-pose examples/noetix-e1 angles.json
moon run cmd/main --target native -- sdk-boundary-pose examples/noetix-e1 angles.json limits.json
```

The first form uses the SDK degree table. The second replaces only the
named intervals for this calculation. For example, with this illustrative
`limits.json`, a left shoulder reading of −7° becomes −5°, a reading of
102° becomes 100°, and all values in between the bounds stay unchanged.

```json
{"limits_deg":{"arm_l2_joint":[-5,100]}}
```

`changed` lists each correction in degrees with its joint name, ID and
range source. Compare `measured_rad_sdk_order` and
`bounded_rad_sdk_order` by motor ID 0–22. The reserved slot is omitted.
The command computes an endpoint only. It leaves the input file, control
limits and robot untouched.

## Ten-second shoulder return

Generate a pose timeline from the same saved preflight or SDK snapshot.

```sh
moon run cmd/main --target native -- sdk-shoulder-return examples/noetix-e1 angles.json > shoulder-return.json
```

Both shoulder rolls (IDs 1 and 12) start at their measured signed angles
and reach zero together at 10 seconds. Each travels at its own constant
angular speed. The other 21 references retain their exact opening values.
The 501 frames include both endpoints at 20 ms intervals.
`elapsed_ms` is time from the start and `position_rad_sdk_order` contains
the 23 physical angles in radians. This command only exports a reference.
It does not change modes, publish motor commands or start an elbow trial.

## Build and dependencies

For the direct board installation use [the ELF package](#direct-elf-opening).
The following commands build the historical commissioning tools.

From the repository root:

```sh
moon build cmd/e1_commission --target native
moon test src/e1_elbow_control tests/e1_ankle_shadow cmd/e1_elbow_shadow --target native
```

Build the standalone driver in the checkout before deployment. The driver
uses the CPython shared library to call the pinned CycloneDDS 11.1.0 binding.
This preserves its dynamic type discovery and exact January IDL identifiers.
The dependency exposes those APIs through Python. No application script or
source evaluator is loaded. The desktop SDK collector and writer use their
separate native adapter. The deployment scripts pin async 0.22.11.

From `deploy/e1`, install the matching SDK environment. The deployment used
Linux CPython 3.10. The shared library and virtual environment must match.
When a wheel is unavailable, CycloneDDS also needs its native runtime and
headers. The following checks do not create a participant or open a device.

```sh
python3.10 -m venv .venv
.venv/bin/pip install -r requirements.txt
export MOONROBO_E1_DIR="$PWD"
export MOONROBO_E1_PYTHON="$PWD/.venv/bin/python"
export MOONROBO_E1_LIBPYTHON=libpython3.10.so.1.0
export MOONROBO_E1_BIN="$PWD/native/_build/native/release/build/vectie/e1-commission/driver/driver.exe"
(cd native && moon test driver --target native && moon build driver --target native --release)
"$MOONROBO_E1_BIN" verify-codec
```

Copy the built binary and deployment data together. When installed elsewhere,
point `MOONROBO_E1_BIN` at that executable and `MOONROBO_E1_DIR` at the
directory containing the joint map and profiles. Each command is explicit.
The codec check validates both type IDs and does not qualify hardware timing.

Packet inspection additionally needs `tcpdump`, `iproute2`, the compiled
status decoder library and capture privileges. SDK-free decoder/guard tests:

The [SDK migration/build notes](../../src/sdk_e1_native/MIGRATION.md) describe
the decoder and vendor-adapter build variants. These tests need neither the
vendor archive nor a robot:

```sh
cmake -S src/sdk_e1_native -B /tmp/e1-status-tests -DMOONROBO_E1_STATUS_TESTS_ONLY=ON
cmake --build /tmp/e1-status-tests
ctest --test-dir /tmp/e1-status-tests --output-on-failure
```

## Receive-only telemetry and website

On ELF use the same environment as the [opening](#direct-elf-opening).
Start a single receiver for both the mirror and the observer.

```sh
bin/link receive /tmp/e1-mirror --stream eth0 | bin/e1_core observe
```

For a [paired D455 recording](../../cmd/neck_camera/README.md#paired-e1-observations)
insert `--camera` before `--stream` in this `receive` invocation. The reader then writes
every new sample from its existing 20 ms loop to the same atomic file.
Without this option the usual 80 ms write interval remains in effect.
Run one receiver, and point the camera follower at its directory.

`receive` dynamically resolves the advertised status schema, validates IDs
0–23 and writes 23 named joint positions plus IMU to an atomic local pose file.
It creates no motor or mode publishers. The website fixes root position; IMU
provides orientation. For an SSH relay, run `follow.mbtx` remotely and pipe its
output to `relay.mbtx LOCAL_POSE_JSON` locally. A stale source stops refreshing
the file rather than replaying old telemetry.

The optional `--stream eth0` labels the observer events. The DDS
profile chooses the actual interface. The stream sends the joint map
once, then the timestamp and contents of each atomic mirror update.
A gap of 800 ms without new status ends that stream. See the
[local camera pipeline](../../firmware/e1/README.md#paired-d455-observation)
for the two processes on ELF.

From `ui/rabbita-cockpit`, set `MOONROBO_E1_LIVE_FILE` to that local file and run
`npm run dev:e1-live`; open `/e1-live.html`. The left pane is measured telemetry,
the right is a labeled reference preview. The endpoint accepts local GET only;
an expired file yields HTTP 503. Preview controls remain local to the page.

Use only one status observer during a trial. Stop this standalone receiver
before launching the packet observer below; its decoder can update the same
mirror through `MIRROR_DIR`. Duplicate RTPS DATA from concurrent subscriptions
previously tripped continuity checks. Restart the receiver after disconnection.

For a recorded training gesture, set `MOONROBO_E1_REPLAY_FILE` to a private
`moonrobo.e1-gesture-replay.v1` tape before starting the live site. The
`/__e1_replay` endpoint is local, same-origin, GET-only and remains available
if the separate live feed goes offline. The right-hand source selector switches
between reference joint poses and recorded, unsent Actor PD targets; those
targets are not predicted physical motion. The left pane stays on current
telemetry. Playback and scrubbing never publish robot commands.

Create a tape using the original hash-verified dataset and saved shadow run:

```text
moon run scripts/prepare_e1_gesture_replay.mbtx DATASET SHADOW_TRACE SHADOW_REPORT NEW_TAPE_JSON
```

The helper keeps reference, actor-target and measured channels separate, uses
the run's recorded reference steps/heading alignment, and fixes displayed root
position as the live mirror does. Playback uses actual recorded sample times.
`/e1-live.html?play=1` starts the visual replay after loading, except when reduced
motion is requested. This entry point does not start an SDK or inference session.
See the [minimum-motion results](../../docs/E1_MINIMUM_MOTION_20261120.md) for the
typing reference, live-shadow measurements and remaining control qualification.

## Observe support on the live status stream

Feed the full-rate decoder's NDJSON output to standard input. A live
pipe and a saved status file use the same 24 SDK slots and source clock.
From the repository root, with `STATUS_STREAM` pointing at the decoded
pipe or file, run

```sh
moon run --target native cmd/e1_elbow_shadow -- --observe-support < "$STATUS_STREAM"
```

Each line covers one 100 ms window for all 23 physical joints. A packet
in the next window closes the preceding one. The final open window is
omitted. For each joint, `offset_deg` compares the median angle to the
first raw reading. `change_deg` compares adjacent window medians and is
null at startup or after a missing window. Check `raw_span_deg` and
`median_speed_deg_s` alongside both measures. A persistent load offset
can coexist with little recent movement. This reader sends no commands
and does not certify a hold. See the [E1 measurements](../../docs/qualification/E1_LOOK_AT_HAND_20261219.md#live-support-observation--20-december).

## Compare live load with an archived hold

For older Ethernet archives missing `packet.tau`, supply the original
status writer GUID and new file paths. Keep the source export unchanged.

```sh
moon run scripts/audit_e1_torque_capture.mbtx -- \
  "$RUN/wire.pcap" "$RUN/status.ndjson" "$STATUS_GUID" "$RUN/recovery.json" \
  --recover-tau "$RUN/recovered.ndjson"
moon run scripts/audit_e1_torque_capture.mbtx -- \
  "$RUN/wire.pcap" "$RUN/recovered.ndjson" "$STATUS_GUID" "$RUN/check.json"
```

Set `PRIOR` to a full-rate status file with torque, and `SEED` to the
sequence matching the first target's source timestamp. Use a prior with
unchanged positions through the first second. The comparison reads
the measured offset during 900–1000 ms and reports one estimate for
each completed second of incoming decoded status.

```sh
moon run --target native cmd/e1_elbow_shadow -- \
  --compare-load "$PRIOR" "$SEED" < "$STATUS_STREAM"
```

For example, compare the two November 19 runs with the first as the
prior. Supplying the second seed stops input there, before the second
run's measured displacement becomes available to the estimator.

```sh
moon run --target native cmd/e1_elbow_shadow -- \
  --compare-load "$PRIOR" 210004 316929 < "$REPEAT"
```

Compare `prior_offset_deg` and `load_adjusted_prediction_deg` with the
repeat's measured offset at 1000 ms. The [trial results](../../docs/qualification/E1_HOLD_LOAD_20261219.md#recovered-suspended-loads-and-live-comparison--20-december)
show that the adjustment increased prediction error. This command only
reads status and prints diagnostics.

## Review a recorded supported stance

From the repository root, use full-rate decoded status with original
sequence numbers and timestamps. The 23-joint display mirror omits the
information needed to resolve isolated ankle samples.

```sh
moon run --target native cmd/e1_elbow_shadow -- --review-supported \
  deploy/e1/supported-elbow-5deg.json "$RUN/status.ndjson" "$RUN/stance-review.json"
```

This preserves the 23 physical joint positions in `stance.baseline_rad_sdk_order`
and runs the supported reference on recorded feedback. Check
`stance.within_sdk_ranges` and `stance.outside_sdk_ranges` for absolute
joint travel, including the stationary arms and the full planned fold.
The [December review](../../docs/qualification/E1_SUPPORTED_ELBOW_20261219.md)
shows a completed replay with two out-of-range shoulders. The report
contains no live shadow proof or handback receipt.

To review just the takeover, choose the full-rate status sequence for
the desired initial pose. Supply `-` when only sensor readings exist.

```sh
moon run --target native cmd/e1_elbow_shadow -- --review-takeover \
  deploy/e1/supported-elbow-5deg.json "$RUN/status.ndjson" "$START_SEQUENCE" \
  - "$RUN/takeover.json"
```

The reviewer checks three seconds of recorded feedback against 23 fixed
position targets. Without the outgoing control law, `modeled_transfer`
is null. To compare with a known law offline, replace `-` with a single
JSON record containing the same `telemetry_source_ns` string and a
`motors` array in SDK order. Each of its 24 records uses `motor_id`,
`pos`, `vel`, `kp`, `kd` and `tau` as in the recorded planner output.
Here `tau` is commanded feedforward. Never substitute measured motor torque.
The [comparison](../../docs/qualification/E1_SUPPORTED_ELBOW_20261219.md#whole-body-takeover-review)
holds the measured state fixed to isolate the effect of changing controllers.
It emits only a report and cannot verify the old command was active.

In the recorded hold, `settling_recoveries` lists ankle changes that
exceeded the stationary return tolerance but agreed with the direction
and displacement estimated from both endpoint velocities. The estimate
spans the withheld packet on the robot clock. The recorded angles remain
unchanged. A later stop reports the last such recovery separately.
This comparison runs only in offline hold and hand review. The live
detector still applies its original return test.

To review the left hand from the same D455 pose as the hold, run from
the project root with the full-rate recording and one paired frame.

```sh
moon run --target native cmd/e1_elbow_shadow -- --review-look-at-hand \
  deploy/e1/supported-elbow-5deg.json "$RUN/status.ndjson" \
  "$CAPTURE/media/imports/75.json" "$RUN/hand-review.json"
```

This matches the pose timestamp and all 23 angles by joint name. The
recorded hold must finish before the cockpit's four-axis simulation
starts. The time to first projection is measured from the start of the
lift. It refers to the estimated hand center, with the simulated camera
mount. The report contains no motor frames or physical hold receipt.

For a recording with only measured position, speed and torque, use the
[offline load estimate](../../docs/qualification/E1_HOLD_LOAD_20261219.md).
It stops reading at the selected sequence. Both zero-inclusive and
conditional medians are available for comparison. Its output cannot
substitute for the outgoing command in the takeover review.

For the slow 90° reference, use at least 184 seconds of continuous
full-rate status with the original packet timestamps. Allow extra time
for the first accepted packet and final tick.

```sh
moon run --target native cmd/e1_elbow_shadow -- --review-hold90 \
  deploy/e1/supported-elbow-5deg.json "$RUN/status.ndjson" "$RUN/hold90.json"
```

This offline review takes one second to establish the natural baseline,
then evaluates the first three seconds of the supported profile with all
targets fixed. The independent slow fold uses that same baseline for
9,001 frames. Compare `slow_fold.recorded_feedback` with
`slow_fold.simulated_elbow_feedback`. Only the second substitutes the
previous target for the measured elbow. A stationary recording should
trigger the first branch's following check. A truncated recording can
also produce a report, so check both stop fields and frame counts.
No controller is started and no handback receipt is issued.

For a captured Ethernet session, independently verify every decoded
position, velocity and torque against the incoming packets. Use the
status writer GUID from that session's preflight.

```sh
moon run scripts/audit_e1_torque_capture.mbtx "$RUN/wire.pcap" \
  "$RUN/status.ndjson" "$STATUS_GUID" "$RUN/feedback-audit.json"
```

The audit also lists outbound DDS DATA and DATA_FRAG counts by writer
entity. Discovery generates traffic even during a receive-only run.

## Shadow and explicit powered stages

`$MOONROBO_E1_BIN preflight NEW_PREFLIGHT_JSON` is receive-only: it discovers the exact
January motor/mode subscriber types, rejects existing command publishers and
requires complete healthy status. A preflight is valid for 120 seconds.
Run `start_stage.mbtx` from this directory with all paths explicit.
On ELF, set `MOONROBO_E1_ROBOT_INTERFACE=eth0` for both the sender and
the packet capture. The [ELF DDS profile](dds-elf.example.xml) binds
the middleware to the same port. Existing callers default to `eno1`.

```text
moon run --target native --release start_stage.mbtx live|shadow STAGE PREFLIGHT NEW_RUN_DIR \
  HANDBACK_OR_DASH CONTROLLER_BINARY DECODER_LIBRARY MIRROR_DIR_OR_DASH
```

The January driver accepts the stages below. The independent `hold` stage, its shadow mode
and its finite position-feedback trial were removed on 24 December 2026.
Fixed targets and the settling interval within an elbow gesture remain.

| Stage | Shadow | Live execution |
| --- | --- | --- |
| `elbow` | No | 15-second 5° fold, requires prior handback |
| `elbow90` | No | 180-second fold and return |
| `drums` | Yes | Four 10° strokes |
| `raised-drums` | Yes | Alternating 90° and 60° |
| `typing-elbows` | Yes | 60-second approach, two-second pause and 60-second return, requires prior handback |
| `actor-elbows` | Yes | Default profile requires prior handback. The [supported profile](#supported-live-inference-elbows) has separate evidence requirements. |
| `supported-elbow` | Yes | [Supported elbow trial](#explicitly-supported-elbow-trial) with its own profile and matching audit |
| `look-left` | No | ELF whole-body opening, nearest-boundary return and left LookAtHand using current preflight and feedback. |
| `look-right` | No | ELF whole-body opening and a slow right LookAtHand with both shoulder rolls held at their measured opening angles. |

Stages requiring prior handback still need a fresh, completed physical
hold and operator confirmation through `HANDBACK_OR_DASH`. The current
deployment cannot produce that prerequisite. The retained
`confirm_handback.mbtx` checks historical receipt structure and freshness.
A position vector from ELF cannot satisfy it.

For `look-left` and `look-right`, pass `-` in the handback argument and use the
`e1_core` binary as the coordinator's controller. Set `MOONROBO_E1_DIR` to the ELF directory containing
`scene.xml` and `MOONROBO_E1_BIN` to its `bin/e1_sender`. The
`--with-sender` staging option builds both binaries. The coordinator
uses decoded live status and writes the same status and target logs as
the other stages. Use that coordinator capture during a powered run.
The independent `link record` stream is the receive-only path outside
that run.

Both stages hold the measured opening for 3 seconds. For `look-left`, if a joint needs
correction, the core interpolates to the nearest SDK boundary over 10
seconds. In-range joints keep their original references until the slow
left-arm rise begins. The sender checks the planned path and retains
its command freshness and stop behavior. A completed sender result
is still followed by a physical handback observation.

`look-right` raises the right hand over 15 seconds using SDK slots 11,
13, 14 and 15. Every other target holds its opening angle. The target
log includes `look_right.feedback_rad` from the same telemetry sample
as each reference.

Shadow uses a file sink. Drum and typing shadows simulate elbow tracking.
Actor shadows retain measured feedback.

The [elbow-transfer record](../../docs/E1_ELBOW_TRANSFER_20261120.md) separates
its isolated tests/live-shadow result from the partial powered trial. Only SDK
motors 3 and 14 can change. This step does not commission the other arm joints
or run the whole-body actor. `measure_elbow_transfer.mbtx RUN NEW_REPORT` checks
every reference frame and all 22 fixed motor records from the saved planner
targets; live runs additionally require the independent wire and telemetry audits.

The launcher requires existing capture privileges (`sudo -n`); it stores no
password. The output directory must be new. It archives status, targets,
transport/planner receipts and wire capture for that run. Select `live` only
for supervised powered commissioning. Nothing automatically starts from boot,
the website, an LLM response or a test command.

The deployed interface is action 11, zero axes, one mode-2 request, 24 motor
records and host-domain timestamps. The independent sender has a 2 ms publish
interval, 40 ms freshness checks and a 10 ms publication-lateness check. Mirror
I/O uses a bounded worker; planner heartbeats are separate from target ticks.
These are software checks, not hardware braking or real-time guarantees.
The coordinator is run as a native executable for commissioning. Its saved
`pipeline_timing_ms` reports capture archival latency, kernel-arrival-to-planner
latency, planner pipe writes and active coordinator polling gaps. This helps
distinguish delivery stalls from incoming telemetry gaps; it does not alter the
40 ms or 10 ms deadlines. File serialization after control stops is excluded
from the active polling measurement.

## Isolated regression tests

### Feedback-driven actor elbows

`actor-elbows` is a separate, experimental policy stage. It runs the frozen
LunaKine Ascend model on actual decoded status/IMU history, restricts model
authority to SDK elbows 3/14, holds all 22 other full records, and feeds the
inverse applied command back into the next observation. Its shadow mode keeps
**measured** joint feedback; it does not synthesize elbow tracking. It creates
only a file sink and exempts the physical following-error requirement while
retaining elbow bounds, freshness, motor errors and the stationary/glitch guard.
Nominal SDK leg ranges are reported as diagnostics for unqualified raw feedback
in shadow. Powered admission keeps the strict SDK range gate. See the
[right-knee investigation](../../docs/E1_KNEE_SHADOW_FIX_20261123.md); shadow does
not calibrate zeros or qualify a physical hold.
The default live profile requires the same hold and handback receipt
as the typing stage. Neither offline qualification nor a shadow result proves
handback or physical following.

See the [dated qualification and physical sequence](../../docs/E1_ACTOR_CONTROL_20261121.md).
The profile is generated with
`scripts/prepare_e1_actor_elbows.mbtx BUNDLE OM_SHA SHADOW_CONFIG REFERENCE NEW_CONFIG`.
It pins all model/reference hashes, 25% authority, a ten-second model-driven
approach and explicit filter/envelope/speed settings. The whole-body calibration
is diagnostic and must not be described as qualified hardware calibration.

Build `cmd/e1_actor_elbows` with native release warning denial. Precompile
`start_stage.mbtx` and `actor_stage.mbtx` as native release executables before
commissioning; no compilation should consume the fresh handback interval.
The `actor_stage` launcher accepts:

```
shadow|live actor-elbows|supported-elbow PREFLIGHT NEW_RUN HANDBACK_OR_DASH
```

Set absolute paths in `MOONROBO_E1_DEPLOY_DIR`, `MOONROBO_E1_COORDINATOR`
(compiled `start_stage`) and `MOONROBO_E1_DECODER_LIBRARY`. The mirror directory
`MOONROBO_E1_MIRROR_DIR` is optional. For `supported-elbow`, set
`MOONROBO_E1_CONTROLLER` to the compiled `e1_commission`. For `actor-elbows`,
set `MOONROBO_E1_ACTOR_CONTROLLER` to the actor executable. The actor also needs
`MOONROBO_E1_ACTOR_BUNDLE`, `MOONROBO_E1_ACTOR_MODEL`,
`MOONROBO_E1_ACTOR_CONFIG`, `MOONROBO_E1_ACTOR_REFERENCE` and
`MOONROBO_E1_CANN_LIBRARY`, with the installed CANN/driver loader paths.
Set `MOONROBO_E1_PYTHON`, the existing CycloneDDS Python environment and the
interface-bound `CYCLONEDDS_URI` as for the January owner. The launcher obtains
capture credentials through sudo's terminal and stores no password.

The archived `.191` launchers contain the old deployment paths.
Under `actor-elbows-20261121`, `e1-actor-stage.mbtx` and
`e1-current-pose-stage-20261123.mbtx` now select only `actor-elbows`.
Under `typing-transfer-20261120`, `e1-typing-stage.mbtx` and
`e1-typing-native-stage.mbtx` now select only `typing-elbows`.
All four require a fresh preflight. Nothing starts automatically.

`$MOONROBO_E1_BIN audit_actor_targets CONFIG TARGET_TRACE NEW_REPORT` checks every saved
proposal, model sequence, original model-input age, affine conversion, applied
previous action, authority/filter/slew, fixed records and exact return. It does
not open network sockets or assert that a proposal reached the physical wire.
The passive status decoder deduplicates exact RTPS writer sequences before
delivering samples. Multiple local DDS readers can receive identical copies.
Only matching raw CDR bytes and source timestamps are suppressed, and the first
kernel receipt remains authoritative. Conflicting duplicates and unknown old
samples fail; missing unique sequences still reach the continuity guard as gaps.
The bounded identity cache does not reorder, interpolate or refresh telemetry.
`native/driver/test_status_packets_wbtest.mbt` exercises those cases without SDK or network access.
`extract_e1_actor_inference.mbtx` preserves exact observed model inputs for
sampled CPU ONNX comparison; `compare_e1_live_shadow_onnx.mbtx prepare-phased`
selects baseline and advancing-reference frames without changing tolerances.

`test_actor_transport.mbtx TRACE CONFIG NEW_DIRECTORY` must run in a lo-only
network namespace. Precompile `replay_actor_targets.mbtx` and set its native
executable path in `MOONROBO_E1_ACTOR_REPLAY`. The test replays saved real model
proposals through actual DDS and injects a stale model input despite fresh
telemetry. It cannot reach `eno1`; it is transport qualification, not a fresh
closed-loop model run. `replay_actor_input.mbtx STATUS SKIP_MS` separately
rebases saved sensor clocks for recorded-input NPU tests and never sends commands.

### Reported leg-effort shadow hypothesis

The raw-packet [torque investigation](../../docs/E1_TORQUE_SOURCE_20261123.md)
locates intermittent zeros upstream of the host SDK. Set
`MOONROBO_E1_REPORTED_EFFORT_SHADOW=1` only with
`shadow actor-elbows` to test the nonzero preload counterfactual. It waits for
a complete nonzero leg report after stationary validation, freezes the leg
positions and damping-compensated feedforward, and records the full source
sample with `power_qualified:false`. This does not establish torque validity.
The launcher/owners/sender prohibit promoting this hypothesis to live control.
Default powered gains, zero feedforward and admission limits are unchanged.

`$MOONROBO_E1_BIN audit_shadow_hold_effort RUN NEW_REPORT` checks archived holds. For actor traces
with this marker, `$MOONROBO_E1_BIN audit_actor_targets CONFIG TARGETS NEW_REPORT --status STATUS`
requires a captured-status match in addition to the original model/target
checks.

### Existing commissioning regression suite

Build the controller first. From this directory on Linux, set absolute paths
for `MOONROBO_MOON`, `MOONROBO_E1_PYTHON` and `MOONROBO_E1_CONTROLLER`. Then:

```sh
sudo -E unshare --net "$MOONROBO_MOON" run isolated_tests.mbtx
sudo -E unshare --net "$MOONROBO_MOON" run isolated_tests.mbtx raised-only
```

The harness refuses any namespace containing an interface other than `lo`,
brings loopback up and forces `dds-loopback.xml`. It cannot reach the E1 link.
The default suite checks suspended settling during the gentle elbow sequence,
motor error, input stall and sender watchdog. Raised-only checks the full
two-elbow reference against decoded wire commands and simulated feedback.
Repeated runs use fresh ignored `runs/` subdirectories.

`measure_trial.mbtx`, `measure_strokes.mbtx` and the MoonBit transport auditors
analyze completed archives; they do not publish commands. Retain raw archives
outside Git and record their hashes alongside a sanitized report.

With `--wire-ns FIRST_MOTOR_NS LAST_MOTOR_NS`, `measure_trial.mbtx` separates
two baselines. `wire_window` uses the last status before the first motor
packet. `first_target_response` matches the first planner target to its
exact `telemetry_source_ns` and reports the signed target difference and
the largest signed measured change in the first second for each of the
23 joints. The second starts at the first outgoing packet and can include
motion after sending stops. Missing source evidence gives a null result.
Use the independent command capture to verify what left the host.

## Archived position-feedback holds

The [November shadow](../../docs/E1_POSITION_HOLD_SHADOW_20261123.md)
and [powered trial](../../docs/E1_POSITION_HOLD_TRIAL_20261123.md)
describe the retired implementation. The trial stopped during left-hip
drift. Keep the original configurations for archive audits.
`audit_shadow_hold_effort` and `e1_command_packets` can still read the
old records. The launcher and sender no longer run these trials.

## Explicitly supported elbow trial

The separate `supported-elbow` stage uses
[`supported-elbow.json`](supported-elbow.json) for the operator-accepted 3° leg
envelope, fixed leg targets and continuous leg compensation across an initial
hold and the deterministic 15-second 5° left-elbow reference. Non-target
non-leg joints retain 1°. Set `MOONROBO_E1_SUPPORTED_ELBOW_PROFILE` and, for a
real attempt, `MOONROBO_E1_SUPPORTED_ELBOW_SHADOW_AUDIT` to a matching completed
shadow report. The live sender verifies the profile-file digest and each
proposal independently. No actor qualification is implied.

The actual attempt stopped in the initial hold at the left shoulder's 1°
bound, before any elbow fold target. See
[test results and remaining scope confirmation](../../docs/E1_SUPPORTED_ELBOW_20261123.md).

The operator subsequently authorized a 5° envelope for all joints. The new
supported owner uses the explicit v2
[`supported-elbow-5deg.json`](supported-elbow-5deg.json), with a fresh matching
shadow audit. The default actor profile remains unchanged. The prior v1 JSON
is retained for historical Python audits and requires its corresponding older
owner for reproduction. See the
[completed v2 run and measured tracking limits](../../docs/E1_SUPPORTED_ELBOW_5DEG_20261123.md).

### Natural starting pose

For the supported elbow only, pair the v2 gesture with
[`supported-sdk-stance.json`](supported-sdk-stance.json) as
`MOONROBO_E1_CURRENT_POSE_PROFILE`. This selects ordinary SDK travel
for both knees and captures a fresh stationary baseline. The older
measured-pose profile still requires its exact negative right-knee
reading. Neither profile falls back to the other.

With the SDK stance profile, the live `supported-elbow` planner starts in
two steps.

1. Check all 23 measured angles. Include the sender's zero upper limit
   on left elbow pitch and reserve room below the start for the 5° fold.
   For an out-of-range opening the planner
   records the affected slots and nearest endpoints in `planner.log`
   (`await-range`). The existing controller retains ownership. MoonRobo
   sends no mode or motor commands during this wait. There is no powered
   recovery actuator in this step. Each new packet must show all joints
   in range together before the planner can advance.
2. Start the existing one-second stationary check from the first in-range
   packet. The final accepted packet supplies the whole-body hold reference.
   The fold and sender checks still apply. The wait and stationary check
   share the original ten-second startup window. A timeout stops the run.

The completed report's `range_recovery` contains the opening changes
and the first in-range sequence, or `null` when no wait occurred.
Read `stance.shoulder_roll` for the raw baseline and the signed changes
from that baseline. The active trial cannot re-enter the startup wait.

When shoulder roll alone is outside the SDK table at baseline, a shadow
can observe the reference internally.
On successful observation the process exits normally and reports
`observation_only = true`, zero target records and no moving slots. Its
terminal event says `observation complete, no targets emitted`. It cannot
serve as a completed command audit.
The native sender checks the seed, feedback and targets independently.
An ordinary-stance trial requires a completed matching shadow audit with
`sdk_stance = true`. A legacy audit cannot qualify this path.

## Supported live-inference elbows

`MOONROBO_E1_ACTOR_HOLD_PROFILE` opts `actor-elbows` into the explicitly
supported v2 position-feedback holding path. Live admission also requires
`MOONROBO_E1_ACTOR_HOLD_SHADOW_AUDIT`, a complete matching read-only actor audit,
and a successful actual supported-elbow transport receipt supplied through
`HANDBACK_OR_DASH`. This separate commissioning evidence is not an old default
hold/handback certificate. Set neither reported-effort nor hold-shadow flags.

Audit with `$MOONROBO_E1_BIN audit_actor_targets CONFIG TARGETS NEW_REPORT --status STATUS
--hold-profile supported-elbow-5deg.json`. The audit verifies both original
actor mathematics and the fixed-position leg integral against captured inputs.
`test_actor_transport.mbtx TRACE CONFIG NEW_DIRECTORY SUPPORTED_HOLD_PROFILE`
tests the combined sender in a loopback-only namespace, including stale model
input rejection. See [live inference findings](../../docs/E1_SUPPORTED_ACTOR_20261123.md).
