# T1 handheld console R2 firmware

MoonRobo's firmware for the standard Feather RP2040 is in `pico/`. It drives the HX8357D TFT over SPI and reads the MCP23017 at `0x20`, four ADC channels, normally-open L1 and normally-closed Fn. The earlier Arduino sketch is retained as the wired-prototype source.

Wire Y to GPB0 on the routed carrier or when updating a wired prototype. The firmware maps GPB0 back to USB bit 7 and leaves GPA7/GPB7 unused. The colour display starts at 8 MHz SPI while the first article's harness is evaluated.

From MoonRobo, build with Pico SDK 2.3.1 and its pinned TinyUSB submodule, Arm GNU `arm-none-eabi`, CMake and Python 3. `cc` is used for the host-side firmware test. Use absolute paths and separate empty staging and output directories.

```sh
git clone --branch 2.3.1 https://github.com/raspberrypi/pico-sdk.git "$PICO_SDK_CHECKOUT"
git -C "$PICO_SDK_CHECKOUT" submodule update --init lib/tinyusb
moon run --target native scripts/build-t1-console-r2-firmware.mbtx -- \
  "$PICO_SDK_CHECKOUT" "$ARM_GCC_BIN" "$T1_FIRMWARE_STAGING" "$T1_FIRMWARE_OUTPUT"
moon test --target native src/t1_console_usb src/t1_console_sim
moon run --target native cmd/t1_console_bench -- --r2 --port "$T1_CONSOLE_PORT" --board-id "$T1_CONSOLE_BOARD_ID" --seconds 45
moon run --target native cmd/t1_console_bench -- --r2-replay "$T1_FIRMWARE_OUTPUT/t1-console-r2-firmware-wire.json"
```

The build checks the RP2040 boot checksum and reset vector, packs the UF2 in
MoonBit, and replays frames emitted by the firmware core against the MoonRobo
simulator. The UF2 is for the Feather's physical BOOTSEL volume.

The TFT build includes the Adafruit HX8357 notice alongside the UF2 and
identifies itself over USB as Vectie T1 R2. On Linux, use the matching
`/dev/serial/by-id/usb-Vectie_T1_R2_…` path. Add `--input-only` to the build
command for the display-free variant. Its USB product is Robot Console R01
and its Linux path starts with `/dev/serial/by-id/usb-Vectie_Robot_Console_R01_`.
USB enumeration and the TFT still require physical bring-up.

The monitor opens only the named CDC path, verifies the selected board's 16-digit hex ID and emits JSON lines. Use the MoonLink R2 bench plan to identify the Feather, tune the four ADC calibration entries and test faults on an isolated bench.

The board announces `T1B2 HELLO <board-id>`. The host sends `P <nonce> <status>`, where status is `U`, `R` or `E` for unarmed, ready or enabled. The board replies with the line below. Each message ends with LF.

```text
T1B2 R <nonce> <sequence> <lx> <ly> <rx> <ry> <raw-lx> <raw-ly> <raw-rx> <raw-ry> <mask> <flags>
```

The four axes range from −1000 to 1000. Raw axes are 12-bit. The decimal mask carries 15 momentary inputs in the order in MoonLink's wiring table. Flag values 1, 2 and 4 mean valid raw axes, keypad online, and an Enable interruption sampled between reports. The host rejects unmatched nonces, expired replies and replay. After an Enable interruption, local fault or link loss, the TFT waits for a fresh Ready reply with Enable released. The reported `simulation` pose comes from the input-only MoonRobo fixture.
