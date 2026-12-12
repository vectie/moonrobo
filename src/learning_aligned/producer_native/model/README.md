# Offline model preparation

Use `moon run --target native cmd/reference_apic_export -- prepare-model request.json`
from MoonRobo. The request needs `source_mjcf` and a fresh `output` directory.
MoonPhys writes `source-model.json` and `receipt.json`. The descriptor includes
joint order, body names, initial state, control limits, model dimensions and
the identity of the scene, included XML and collision assets. Keep the
source assets when reloading. No simulator binary model is produced.

`validate_usd(adapter, usd, variants)` opens the actual composed OpenUSD stage,
requires an active defined default prim, applies existing named variants to that
prim in an anonymous session layer, and checks composition errors, units, axis
and dependency resolution. Nested variants are selected incrementally and the
final selections are checked together. The adapter reports dependency layers,
resolved asset paths, rigid bodies and revolute joints. It does not save a
layer, convert USD to MJCF or construct a Newton model. The receipt hashes the
adapter and root USD; dependency paths are metadata, not hashes of their bytes.
Its `articulation_ir` additionally exposes native USD physics schema data for the
adjacent scene package. That IR explicitly retains unsupported importer semantics;
it is not a Newton-ready cooked model.

The optional OpenUSD adapter uses a C++ build with
`PXR_ENABLE_PYTHON_SUPPORT=OFF` and an installed `pxrConfig.cmake`:

```sh
cmake -S src/learning_aligned/producer_native/model/native -B target/apic-usd-native -DMOONROBO_PREPARE_OPENUSD=ON -Dpxr_DIR=/absolute/openusd/lib/cmake/pxr
cmake --build target/apic-usd-native --target moonrobo_prepared_usd
```
