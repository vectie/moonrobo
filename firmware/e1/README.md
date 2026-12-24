# E1 control core on ELF

The MoonBit session runs locally on the ELF board at `192.168.2.192`.
ELF supplies the task clock and reads joint feedback over its own
Ethernet port. Atlas (`192.168.2.191`) is reserved for compute.
The Mac can stage a release over SSH. Neither machine carries live
joint data between the E1 and the task.

- `arm-return` runs the [three-axis reference task](#three-axis-return).
  The installed [opening command](../../deploy/e1/README.md#direct-elf-opening)
  captures the first reference and stops there.
- `observe` reads the existing E1 feedback stream on ELF. It exits with
  the last complete measurement and disconnect reason. The optional
  `--left-hand` argument takes the contents of the staged E1 scene.
- `hold-reference` captures one opening measurement. The shared body core
  copies all 23 physical joint angles without changing their signs.
- `bench` uses **software joints**. A snapshot can supply the opening
  angles. [Nearest-boundary LookAtHand](#nearest-boundary-lookathand)
  samples a timed reference. Other bench modes model joint feedback.

These commands leave the original controller in charge. The installed core
has no motor or mode publisher. A physical hold and return remain untested.

## One measured reference

Run `~/moonrobo/e1-core/bin/e1_core hold-reference` on ELF. After
`hold-ready`, supply one JSON line with `kind` set to `hold-opening`,
`source_ns` as a decimal string and `measured_rad_sdk_order` as 23
angles in radians, IDs 0 through 22. The process returns a single
`hold-reference` with the same stamp and `positions_rad_sdk_order`,
then exits. Reserved slot 23 stays outside the reference.

## Three-axis return

The [board task](../../cmd/e1_core/arm_return.mbt) starts with `arm-ready`.
After an optional `prepare` / `prepared` exchange, each `arm-feedback`
carries an advancing source timestamp and 23 SDK angles. The initial
`arm-reference` has phase `hold` and copies the measured row exactly.
The [motor feedback log](../../deploy/e1/README.md#direct-elf-opening)
is generated separately after receipt capture. It has no role in
choosing tasks or advancing phases.

With continuing feedback, the [shared session](core/arm_return.mbt)
waits for settling. It takes the settled positions of IDs 1, 3 and 12
as the starts of three linear paths to zero over ten seconds. The other
20 references keep their initial values. It waits for measured
confirmation, then releases without starting a lift. A `stop` event or
loss of the feedback stream ends reference generation. The installed
link asks for `stop` after the first reference. Software release provides
no evidence of physical handback.

## Current wiring

```text
E1 192.168.55.102
  │  DDS status over the direct Ethernet cable
  ▼
ELF eth0 192.168.55.101/24                ELF Wi-Fi 192.168.2.192
  │  bin/link                             management and deployment
  ├─ arm-opening  ↔  bin/e1_core arm-return     local pipes, one reference
  └─ receive      →  bin/e1_core observe        local observation stream
                  →  joint-map.json + latest.json
```

The [ELF profile](../../deploy/e1/dds-elf.example.xml) binds DDS to
`eth0`. See [deployment](../../deploy/e1/README.md#direct-elf-opening)
for the runtime environment. With those variables set, use a single
reader for the local mirror and the core.

```sh
bin/link receive /tmp/e1-mirror --stream eth0 | bin/e1_core observe
```

The map travels once. ELF joins samples by name and preserves
`source_ns` as a decimal string. `mirror_ms` is the local file timestamp.
The clocks have different offsets. Use the E1 stamp for matching and
ELF monotonic time for elapsed intervals. The terminal event includes
the interface, reason, sample count and last complete observation.

### Paired D455 observation

For [camera pairing](../../cmd/neck_camera/README.md#paired-e1-observations),
use the same mirror for the recorder and observer. Run this pipeline
in place of the plain observer.

```sh
bin/link receive /tmp/e1-mirror --camera --stream eth0 |
  bin/e1_core observe --left-hand "$(cat scene.xml)"
```

`--camera` selects the faster mirror cadence. The recorder starts
separately. The [observer](../../cmd/e1_core/observe.mbt) uses measured
waist and arm angles to project the wrist and tip into the estimated
640 × 480 image. `in_frame` requires both projections inside the image.
Only a camera frame can establish actual visibility.

The [direct run](../../docs/qualification/E1_LOOK_AT_HAND_20261219.md#direct-elf-feedback--24-december)
tested telemetry and projection. The earlier
[paired recording](../../docs/qualification/E1_LOOK_AT_HAND_20261219.md#atlas-to-elf-feedback-and-d455--24-december)
used the former Atlas cable.

## Moving to our own board and MoonOS

Keep the E1 task in [MoonRobo](core/session.mbt). It consumes elapsed
monotonic milliseconds and joint angles in radians. Ethernet interface
names, wire formats and Linux file handling stay in the adapters.

| Layer | Current deployment | Replacement boundary |
| --- | --- | --- |
| Board | ELF Ethernet and the E1 controller | Use [MoonWatt's board definition](https://github.com/vectie/moonwatt/blob/86940e10260e28514c3c83853420bdaee4c18659/t1/interfaces.mbt) for revision-specific wiring. T1 Compute routes UART9_M2 to P4.21/23. |
| OS | Linux carrier, stdin and a monotonic clock | [MoonOS](https://github.com/vectie/moonos/blob/173bc848df4884f11f434972983578f43a7a563c/docs/board-and-robot.md) supplies scheduling, time and separate receive and transmit grants. Service readiness and controller connectivity stay independent. |
| Robot | E1 mirror and SDK motor IDs 0–22 | Replace the transport and map at the adapter. Keep one owner of the controller link. Preserve the measured sample and disconnect reason across the boundary. |

The [experimental T1 transport](https://github.com/vectie/moonwatt/blob/86940e10260e28514c3c83853420bdaee4c18659/t1/rt/core.mbt)
has 28 joint slots in a 240-byte host frame and 14 in a 128-byte
inter-controller frame. It needs its own mapping and partial-write tests
on MoonOS, whose current link write buffer holds 160 bytes. The E1
deployment uses its existing DDS schema. It still runs Linux on ELF.

## Ownership and feedback

| Component | Responsibility |
| --- | --- |
| [Shared control core](../../src/body_control/session.mbt) | Lock opening references, observe settling, run a timed task, confirm feedback and request release. |
| [E1 task](core/session.mbt) | Preserve 23 opening references and use the settled roll measurements for the shoulder return. |
| [Shoulder path](../../src/e1_pose/shoulder_return.mbt) | Evaluate the two roll references against elapsed time over ten seconds. |
| [Snapshot reader](../../src/sdk_e1/boundary_pose.mbt) | Decode one preflight or SDK frame by motor ID, excluding reserved slot 23. |
| [ELF observer](../../cmd/e1_core/observe.mbt) | Convert named E1 samples to SDK order and retain the latest complete observation. |
| [Software board](../../cmd/e1_core/bench.mbt) | Model an initial displacement and one tick of feedback delay, with an optional stuck shoulder. |
| [Native runner](../../cmd/e1_core/main.mbt) | Use a local monotonic clock, advance the model and emit newline-delimited JSON. |

The [LookAtHand simulator](../../docs/qualification/E1_T1_LOOK_AT_HAND.md)
exercises the same core with E1 and T1 body definitions through the main
MoonRobo CLI. It does not add a motion command to the ELF observer.

### Nearest-boundary LookAtHand

On ELF, pass the saved [opening receipt](../../deploy/e1/README.md#direct-elf-opening)
and the scene to the installed core.

```sh
bin/e1_core bench look-left --nearest "$(cat scene.xml)" "$(cat reading.json)"
```

The [shared task](core/left_hand.mbt) preserves the exact 23 measured
angles for three seconds. Each outlying joint then travels linearly
to its nearest SDK bound over ten seconds. Every in-range position
stays fixed during that segment, including a positive elbow angle
within its interval. When all joints start inside their intervals,
the lift starts after the initial hold. The separate motor feedback
log supplies no inputs to this calculation.

The slow left LookAtHand rise starts from that endpoint and ends at
the raised pose after 15 seconds. The report keeps the source timestamp
and gives times in simulated milliseconds. The wrist and tip are
projections through the estimated D455 mount. The command has no
motor output and captures no images.

### Motor frame encoding on ELF

Stage the board with `--with-motor-codec` to include the existing
[January motor frame codec](../../deploy/e1/native/wire/idl.mbt).
With the [ELF DDS environment](../../deploy/e1/README.md#direct-elf-opening)
loaded, capture one current reading to a new path and run the local pipe.

```sh
bin/link arm-opening reading.json
bin/e1_core look-left-references "$(cat scene.xml)" "$(cat reading.json)" |
  bin/motor_codec encode
```

The core emits one reference every 20 ms, including the opening and raised
endpoint. The encoder converts all 23 positions, appends the reserved
24th slot, and uses the same packet constructor as the live January
sender. Its receipt reports the source timestamp, frame count and
encoded size. This path creates frames in memory with zero gains and
does not open a command writer. The live sender still needs a controller that supports this gesture.

### Left-hand bench

Use the staged scene and an E1 preflight snapshot on the same host.

```sh
bin/e1_core bench look-left "$(cat scene.xml)" \
  "$(jq -c '{last_motors:[.last_motors[]|{motor_id,pos}]}' readings.json)"
```

The [two-step task](core/left_hand.mbt) holds all 23 opening references.
After settling, both shoulder rolls and left elbow pitch move linearly
from their settled readings to zero over ten seconds. The other 20
references stay fixed. Only three exact zeros skip the return.
`boundary` reports the interval differences. `zero_return` lists the
axes that move, including any in-range, nonzero starting angles.
The session confirms the endpoint before solving LookAtHand.
The simulation keeps both rolls
fixed for a 15 s lift, 1 s dwell and 15 s return to the ready pose.
The clock advances in 20 ms steps with one tick of software feedback lag.
The reported pixels are projections through the estimated mount.

### Shoulder-only bench

The bench ticks every 20 ms. Its model adds a synthetic shoulder displacement
over the first 300 ms. The initial hold ends after the span of **every**
measured joint stays within 0.0001 rad for 500 ms. At that point only ID 1
and ID 12 take the latest observed angles as the starting values for their
respective straight lines to zero. The other 21 references remain fixed.

After the last trajectory sample the core waits for a full settled window
at the final reference. A release request ends reference generation.
The software adapter acknowledges release separately. These timings and
thresholds describe the test model. A software acknowledgement cannot
establish physical handback.

## Run from the repository root

```sh
moon test --target native cmd/e1_core firmware/e1/core src/e1_pose src/sdk_e1
moon run --target native cmd/e1_core -- bench normal
moon run --target native cmd/e1_core -- bench stop
moon run --target native cmd/e1_core -- bench blocked
```

`stop` cancels at 1.6 s. `blocked` freezes the right shoulder during the
return. The bench deadline stops it at 13 s without reporting completion.
The normal run also accepts a snapshot as the final argument. Pass only
the motor fields needed for the initial pose.

```sh
moon run --target native cmd/e1_core -- bench normal \
  "$(jq -c '{last_motors:[.last_motors[]|{motor_id,pos}]}' readings.json)"
```

## Build on ELF without installing MoonBit

From the repository root run the following command with a new directory.
The script generates C and includes the matching MoonBit runtime sources,
the clock and stdin bindings, the CMake project and the E1 cockpit's
`scene.xml`. It performs no network operations.

```sh
moon run scripts/stage_e1_core.mbtx -- output/e1-core-source --with-link
```

The `--with-link` option adds the telemetry binary sources, the joint map
and the ELF DDS profile. `--with-motor-codec` also includes the shared
January packet encoder. Omit both flags for the standalone core. Copy the
directory to ELF and build it there.

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j2
ctest --test-dir build --output-on-failure
cmake --install build --prefix "$HOME/moonrobo/e1-core"
./build/e1_core bench normal
```

The `result` line separates observed return time from total session time.
`max_other_reference_change_rad` measures changes to the 21 fixed references.
All test runs report `physical_output=false`.
