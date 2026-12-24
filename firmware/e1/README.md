# E1 control core on ELF

The MoonBit session runs locally on the ELF board at `192.168.2.192`.
ELF supplies the task clock. The Mac builds the source package. The two
Linux hosts exchange feedback directly over their management LAN.

- `observe` reads the existing E1 feedback stream on ELF. It exits with
  the last complete measurement and disconnect reason. The optional
  `--left-hand` argument takes the contents of the staged E1 scene.
- `hold-reference` captures one opening measurement. The shared body core
  copies all 23 physical joint angles without changing their signs.
- `bench` runs a hold and shoulder return or the left-hand sequence on
  **software joints**. A snapshot can supply the opening angles.
  All subsequent feedback is synthetic.

These commands leave the original controller in charge. The installed core
has no motor or mode publisher. A physical hold and return remain untested.

## One measured reference

Run `~/moonrobo/e1-core/bin/e1_core hold-reference` on ELF. After
`hold-ready`, supply one JSON line with `kind` set to `hold-opening`,
`source_ns` as a decimal string and `measured_rad_sdk_order` as 23
angles in radians, IDs 0 through 22. The process returns a single
`hold-reference` with the same stamp and `positions_rad_sdk_order`,
then exits. Reserved slot 23 stays outside the reference.

The Atlas sender no longer has a standalone `hold` stage. This command
does not select a control mode, send the reference to motors or report
physical stability.

## Current wiring

```text
E1 192.168.55.102
  │  DDS status
  ▼
Atlas eno1 192.168.55.101 → existing receiver → latest.json + joint-map.json
  │  follow.mbtx --eno1
  │  SSH over the management LAN from 192.168.2.191
  ▼
ELF 192.168.2.192 → e1_core observe → 23 measured positions in SDK order
```

Use the [existing receiver](../../deploy/e1/README.md#receive-only-telemetry-and-website)
on Atlas with the [eno1 DDS profile](../../deploy/e1/dds-robot.example.xml).
Point the follower at that receiver's directory. If the packet observer
already owns the mirror, use its directory and leave the standalone
receiver stopped. The follower reads the mirror and Linux carrier state.
It makes no network configuration changes.

The installed Atlas copy in `~/moonrobo/e1-core` uses the
[September Moon toolchain syntax](../../cmd/neck_camera/README.md#paired-e1-observations).
The host key file there contains the public host key verified from ELF.
Run the following on Atlas with the actual mirror directory.

```sh
cd ~/moonrobo/e1-core
MIRROR=/tmp/e1-mirror
~/.moon/bin/moon run follow.mbtx -- --eno1 "$MIRROR" |
  ssh -o UserKnownHostsFile="$PWD/elf_known_hosts" -o StrictHostKeyChecking=yes \
    elf@192.168.2.192 '~/moonrobo/e1-core/bin/e1_core observe'
```

The first event on a fresh stream carries the name-to-motor map.
ELF joins each sample by name, keeps `source_ns` as a decimal string,
and reports `mirror_ms` separately. The terminal event includes
`samples`, `last_good` and `reason`. An absent interface, loss of carrier,
an expired mirror and EOF are distinct outcomes. `last_good` is historical.
The 800 ms mirror timeout belongs to observation only.

### Paired D455 observation

For a recording, start the existing receiver as `receive "$MIRROR" --camera`
on Atlas. Both the [camera recorder](../../cmd/neck_camera/README.md#paired-e1-observations)
and the ELF follower read that same directory. Use this pipeline in place
of the plain observer above, with the staged `scene.xml` on ELF.

```sh
~/.moon/bin/moon run follow.mbtx -- --eno1 "$MIRROR" |
  ssh -o UserKnownHostsFile="$PWD/elf_known_hosts" -o StrictHostKeyChecking=yes \
    elf@192.168.2.192 'cd ~/moonrobo/e1-core && bin/e1_core observe --left-hand "$(cat scene.xml)"'
```

The observer evaluates the current waist and arm angles with the shared
E1 model. The common root transform cancels in camera coordinates.
`sample.left_arm_boundary` lists differences between the measured row
and the nearest ready pose. The raw 23 angles travel unchanged. The
[sender's interval check](../../deploy/e1/README.md#elf-opening-intervals)
uses those angles directly.
`sample.left_hand_projection` contains the wrist and distal point in
pixels. A point behind the near plane has a null projection. `in_frame`
requires both points within the estimated 640 × 480 image. Occlusion,
the physical mount and the camera pixels need independent checks.

On December 20 Atlas reported `no-carrier` and the direct pipe carried
only a saved sample. On December 24 the [live measurement](../../docs/qualification/E1_LOOK_AT_HAND_20261219.md#atlas-to-elf-feedback-and-d455--24-december)
matched 300 distinct camera poses to ELF by `source_ns` and all 23 angles.
The receiver stopped at the end of the run. The observer reported
`no-fresh-feedback` and exited with the carrier still up.

## Moving to our own board and MoonOS

Keep the E1 task in [MoonRobo](core/session.mbt). It consumes elapsed
monotonic milliseconds and joint angles in radians. Ethernet interface
names, wire formats and Linux file handling stay in the adapters.

| Layer | Current deployment | Replacement boundary |
| --- | --- | --- |
| Board | Atlas Ethernet and the E1 controller | Use [MoonWatt's board definition](https://github.com/vectie/moonwatt/blob/86940e10260e28514c3c83853420bdaee4c18659/t1/interfaces.mbt) for revision-specific wiring. T1 Compute routes UART9_M2 to P4.21/23. |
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
| [ELF observer](../../cmd/e1_core/observe.mbt) | Convert named Atlas samples to SDK order and retain the latest complete observation. |
| [Software board](../../cmd/e1_core/bench.mbt) | Model an initial displacement and one tick of feedback delay, with an optional stuck shoulder. |
| [Native runner](../../cmd/e1_core/main.mbt) | Use a local monotonic clock, advance the model and emit newline-delimited JSON. |

The [LookAtHand simulator](../../docs/qualification/E1_T1_LOOK_AT_HAND.md)
exercises the same core with E1 and T1 body definitions through the main
MoonRobo CLI. It does not add a motion command to the ELF observer.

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
moon run scripts/stage_e1_core.mbtx -- output/e1-core-source
```

Copy that directory to ELF. In the copied directory run

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j2
ctest --test-dir build --output-on-failure
./build/e1_core bench normal
```

The `result` line separates observed return time from total session time.
`max_other_reference_change_rad` measures changes to the 21 fixed references.
All test runs report `physical_output=false`.
