# MoonRobo and LunaGrad G1 qualification

These are historical reproduction instructions for the pre-cutover Linux
collector. It hashes source files retired from the current tree. Build the
current collector using [the active guide](../../LUNAGRAD.md) for new runs.

This local Linux x86-64 build targets CUDA SM 7.5. Provide an NVIDIA
driver compatible with CUDA 13.1, `libcudart.so.13`, `libcublas.so.13`,
glibc 2.34 or later, libstdc++ and libgcc. The tested device is an
RTX 2080 with 8 GiB of memory. Use an idle device 0 with at least
1 GiB of reserve after allocations. Preserve 16 GiB of available host
memory in addition to the 8 GiB no-swap training budget. Allow several
GiB of scratch storage next to each output. This exercises a simulation.
It does not control a robot or qualify a policy for physical use.

Extract the archive on the target. Set `PACKAGE` to its absolute extracted
directory. Run from the matching MoonRobo workspace containing `moon.mod`
and the source trees used for training provenance. The preserved Python
files are read as source data. No Python interpreter, LibTorch or MuJoCo
is needed. Provide the G1 scene with meshes and a motion directory
containing the 30 Hz LAFAN1 G1 clip `dance1_subject1.csv`. Use a fresh
absolute `RUN` directory. The archive contains no training data.

```sh
export LUNAGRAD_SUPERMIMIC_HOME="$PACKAGE"
SCENE=target/learning/g1-aligned-data/g1_description/scene.xml
MOTION=target/learning/g1-aligned-data/lafan1_g1
mkdir "$RUN"
"$PACKAGE/moonrobo-aligned" train --config "$PACKAGE/profile.json" \
  --scene "$SCENE" --motion-dir "$MOTION" --iterations 2 \
  --output "$RUN/trained"
"$PACKAGE/moonrobo-aligned" train --config "$PACKAGE/profile.json" \
  --scene "$SCENE" --motion-dir "$MOTION" --iterations 3 \
  --resume "$RUN/trained" --output "$RUN/resumed"
```

Expect `trained.report.json` with 20 world, one actor and 20 critic
updates. A cold resume should show `resume_kind` equal to `exact` and
reach 30 world, two actor and 40 critic updates. Keep the identical
profile and paths across invocations. To check a same-step restore,
resume the trained file with `--iterations 2` and a fresh output path,
then compare the two checkpoint files with `cmp`. This short qualification
uses one world-only outer. It does not establish long-run convergence,
training speed or Torch parity.

The archive includes MoonRobo's license in `LICENSE-MoonRobo`.
