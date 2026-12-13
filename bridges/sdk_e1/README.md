# SDK E1 bridge

The collector and high-control writer use the native MoonBit executable in
`cmd/sdk_e1_native`. Configure its path through `MOONROBO_SDK_E1_NATIVE`
and the matching C++ vendor adapter through `MOONROBO_SDK_E1_LIBRARY`.
See the [adapter build and qualification notes](../../src/sdk_e1_native/MIGRATION.md)
for the supported SDK versions and status decoder.

Run these checks without opening a controller or publishing to DDS.

```sh
moon test src/sdk_e1_native src/bridge_sidecar --target native
moon run cmd/main --target native -- runtime-sdk-spec examples/noetix-e1 native
```

The process specification keeps the collector, writer and control-gated
bridge separate. The writer ignores an existing startup command and waits
for a later change. A missing executable or library blocks startup.

Opening a live SDK collector may publish a mode-selection message during
initialization. Use the fixture and dry-run paths for offline validation.
The independent January commissioning protocol has a separate
[deployment guide](../../deploy/e1/README.md).
