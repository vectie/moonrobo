# E1 control core on ELF

The MoonBit session runs locally on the ELF board at `192.168.2.192`.
ELF supplies the task clock. The Mac builds the source package. The two
Linux hosts exchange feedback directly over their management LAN.

- `observe` reads the existing E1 feedback stream on ELF. It exits with
  the last complete measurement and disconnect reason.
- `bench` runs one hold and shoulder return on **software joints**.
  It accepts an optional snapshot. All subsequent feedback is synthetic.

Both modes leave the original controller in charge. The installed core
has no motor or mode publisher. A physical hold and return remain untested.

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

On December 20 the direct Atlas-to-ELF pipe transported a saved November
19 sample. All 23 positions and the source timestamp matched on ELF and
Mac. The actual Atlas interface reported `no-carrier` with zero samples.
ELF was reachable over Wi-Fi. Physical feedback remains unverified on
this path.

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
the clock and stdin bindings and the CMake project. It performs no network operations.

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
