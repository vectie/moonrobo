# LunaGrad CPU bank transfer

The six bank files were emitted on 2026-12-12 by the LunaGrad
`cmd/qualify_supermimic/native_cpu_wbtest.mbt` CPU test. This reduced
control uses synthetic inputs, a two-unit world model, a one-unit
policy latent and one lane of 32 imagined transitions. The 10 world,
1 actor and 20 critic updates are native CPU training results.

To reproduce the exchange on the approved validation host use an
empty absolute temporary directory. Set `LUNAGRAD_CAPTURE_CPU_FIXTURE=1`
and `TMPDIR` for the producer's `moon test --target native --deny-warn`.
The result is `$TMPDIR/lunagrad-cpu-v1`. Exchange the three directories
below through the versioned file interface.

| Network | Parameters | Step |
| --- | ---: | ---: |
| world | 502 | 10 |
| actor | 28,770 | 1 |
| critic | 309 | 20 |

Each `complete.json` describes the ordered tensors in `state.f32`
using `lunagrad.fp32-banks.v1`. Each binary contains the master values,
Adam first moments and Adam second moments in separate little-endian
planes. The consumer test loads them without modifying this fixture,
reconstructs each plane and verifies the Float64 continuation files.
These data are unsuitable for simulation deployment or robot execution.
