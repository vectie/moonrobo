# Offline learning checks

The aligned memory planner and boundary comparator use native MoonBit.
The original SuperMimic adaptation is attributed to ETH Zurich and Chong
Zhang under the [SMC license](aligned/SMC_LICENSE).

From the repository root, run `moon test providers/motion_learning/{aligned,boundaries} --target native`.
Use `@aligned.check_training_memory` with measured device free bytes and a
motion directory before allocation. The check counts actual CSV rows and
retains the 65% budget, 512 scale limit and mapped gather bound. It produces
a planning estimate only.

```sh
moon run providers/motion_learning/boundaries --target native -- NATIVE SMC NEW_OUTPUT
```

The comparator streams local Float64 snapshots and verifies their SHA-256
digests before reporting comparisons. The output path must be new.

## Read-only FX analyses

Run from `providers/motion_learning/fx` with `MOONROBO_FX_LIBPYTHON` set
to the CPython shared library and `MOONROBO_FX_PYTHON` to its corresponding
interpreter path. MoonBit uses the standard AST parser, unparser and dump
format to preserve compatibility with archived compiler exports. It never
executes their code. Use the same CPython version as the original compiler
for comparisons across runs. No numerical runtime or device is needed.

```sh
moon run --target native -- compiled_fx_detail NATIVE SMC
moon run --target native -- actor_fx_diff ORIGINAL NATIVE
moon run --target native -- actor_reward_contract_audit OUTPUT RUNS
```

The reward audit reads the original compiler export, backward choices and
launched kernel inventory from RUNS. It compares named kernels by normalized
function body, signature and size hints. The matching rules come from
`compiler_reference_contract` and `frozen_training_kernels` in the archived
repository history. All metadata must be literal values.
