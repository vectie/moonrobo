# G1 SuperMimic with the LunaGrad learner

The native aligned command and `scripts/run_g1_aligned.mbtx` use MoonPhys
simulation and the single-GPU LunaGrad FP32 learner by default for the
standard G1 SMC training recipe. An empty config selects that recipe.
The collector, sampling, evaluation and checkpoint code use Float64 on CPU.
The former tensor and distributed launchers have been retired. Distributed
training, BF16 tensor archives and automatic checkpoint conversion are unsupported.

Use the existing `train` command with an `--output` path,
`--scene`, `--manifest` or `--motion-dir`, and `--config`. This example
requests one world-only iteration followed by one policy iteration.
It is a qualification case, separate from the usual 500-iteration warmup.

```json
{
  "wm_only_iters": 1,
  "checkpoint_every": 1,
  "iterations": 2
}
```

Use `--numeric-backend moonbit-scalar-f64` or set `numeric_backend` to
`moonbit-scalar-f64` for explicit CPU training. Scalar mode retains
the paper observation default, so set `observation_mode` to `smc` when
comparing the same task. Paper, observable and small CPU profiles use
the scalar learner by default. To require LunaGrad on a particular
config, select `lunagrad-supermimic-fp32-v1`. An incompatible explicit
selection fails. Neither the presence of a GPU nor a missing installation
changes the selected learner. `device=cpu` describes the collector.
The native learner rejects mixed precision and distributed training.

Keep the default G1 architecture and optimizer schedule. The learner
accepts a configured positive base learning rate. The 29-joint rig needs
14 tracked bodies and the motion set needs valid 32-step starts.
Use the same config with `--resume` and extend the target with
`--iterations`. A changed numeric backend fails the checkpoint identity
check. The schedule supports up to 320,000 iterations.

## Installation and operation

On an approved Linux CUDA host set `LUNAGRAD_SUPERMIMIC_HOME` to an
absolute, trusted installation directory containing the native
`lunagrad-supermimic` executable and matching AOT
`liblunagrad_banked.so` built for that GPU. CUDA and cuBLAS are still
required. The worker uses CUDA device 0 and a 1 GiB device reserve.
Follow the host admission policy, including its separate 16 GiB host
reserve. The training CLI does not provision a host or manage services.

Allow several GiB of temporary space next to the output, in addition to
checkpoint and reference storage. The collector creates a private
`<output>.lunagrad` directory exclusively, writes the sampled world
and policy batches and calls the worker with `train-iteration-fp32`
and this canonical directory. It expects a fresh result marker, all
requested optimizer banks, matching counters, loss traces and critic
statistics. Activation occurs after every validation passes. The
collector removes the scratch directory when leaving the iteration.
After a failed iteration discard the runner and use the last complete
checkpoint. Never reuse a scratch directory left by a hard process exit.

## Checkpoint layout

The aligned command writes one atomically replaced file. For LunaGrad
it starts with the eight bytes `MRLGF641` and an unsigned little-endian
32-bit length of the UTF-8 JSON header. The header contains `sizes`
for the four parameter vectors and `state` for the normal training
checkpoint with empty dense planes. RNG, physics, replay, history,
normalizers, optimizer settings and counters remain in the header.

Ten contiguous Float64 little-endian planes follow. The first four hold
world, encoder, decoder and critic parameters. The next six are pairs of
first and second Adam moments for world, policy and critic respectively.
The policy optimizer covers the encoder followed by the decoder. This
retains the original precision of weights that have yet to train.
The reader checks plane lengths, finite values and nonnegative second
moments. Existing aligned JSON files still load. A scalar run continues
to write the original JSON format.

## Evidence boundary

The MoonRobo tests cover deterministic draw serialization, exact
checkpoint continuation on small fixtures, invalid results and
all-or-nothing adoption. The [portable fixture](fixtures/lunagrad-cpu-v1/README.md)
comes directly from a one-lane LunaGrad CPU iteration. The native
aligned tests passed 67 of 67 on 2026-12-12.

The separate [G1 protocol](fixtures/lunagrad-g1-v1/README.md) ran on a
physical RTX 2080 with the MoonPhys G1 scene and one LAFAN1 motion.
The first two outer iterations finished in 156.578 seconds. Reopening
at the same iteration in a new process took 10.293 seconds and produced
a byte-identical 437,170,282-byte checkpoint. The collector verified
restoration of simulator, replay, RNG and optimizer state.

The extracted Linux x86-64 SM 7.5 package then cold-resumed from that
trained file in 150.801 seconds. It reached 30 world, two actor and
40 critic updates. The 23-step replay exported from the resulting
checkpoint. The [observed training rows](fixtures/lunagrad-g1-v1/observations.json)
contain loss traces, counters, source identities and resume flags.
The standard AOT build ran warmup and the first policy. The archive
loads the host's CUDA runtime dynamically and ran the second policy.
These measurements used the explicit [profile](fixtures/lunagrad-g1-v1/profile.json)
before default selection changed. Keep that profile when invoking the
earlier standalone Linux binary. The source command now selects the
same learner automatically.

This is a short integration check. Keep the existing parity, convergence
and performance gates before promotion. A CPU-only system cannot run
this learner. There is no automatic fallback.
