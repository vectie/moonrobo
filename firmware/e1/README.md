# E1 control core on ELF

The MoonBit session runs locally on the ELF board at `192.168.2.192`.
The Mac builds the portable source package. Atlas can relay SSH traffic.
Neither host supplies the clock or advances the task on ELF.

This first build uses **software joints**. It accepts an optional initial
snapshot, never opens a hardware device or DDS publisher, and exits after
one task. The original controller and its firmware remain untouched.

## Ownership and feedback

| Component | Responsibility |
| --- | --- |
| [Control core](core/session.mbt) | Lock the 23 opening references, observe settling, run the shoulder task, confirm feedback and request release. |
| [Shoulder path](../../src/e1_pose/shoulder_return.mbt) | Evaluate the two roll references against elapsed time over ten seconds. |
| [Snapshot reader](../../src/sdk_e1/boundary_pose.mbt) | Decode one preflight or SDK frame by motor ID, excluding reserved slot 23. |
| [Software board](../../cmd/e1_core/bench.mbt) | Model an initial displacement and one tick of feedback delay, with an optional stuck shoulder. |
| [Native runner](../../cmd/e1_core/main.mbt) | Use a local monotonic clock, advance the model and emit newline-delimited JSON. |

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
moon test --target native firmware/e1/core src/e1_pose src/sdk_e1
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
the clock binding and the CMake project. It performs no network operations.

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
