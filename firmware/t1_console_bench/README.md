# T1 console R1 firmware and USB input

Build for the standard Feather RP2040 with Arduino-Pico 6.4.0.

~~~sh
arduino-cli compile --fqbn rp2040:rp2040:adafruit_feather --output-dir /tmp/t1-console-fw firmware/t1_console_bench
moon test --target native src/t1_console_usb src/t1_console_sim
~~~

The module's USB CDC beacon is `T1B1 HELLO <board-id>` with a 16-digit
lowercase hexadecimal ID. After matching the operator-selected ID, the host
sends `P <nonce> <status>`. Status `U`, `R` or `E` signals unarmed,
ready or enabled for the OLED. The firmware replies with
`T1B1 R <nonce> <sequence> <x> <y> <adc-x> <adc-y> <flags>`. Each message
ends with LF. X and Y are normalized signed integers. ADC fields are 12-bit
integers. Flags 1, 2, 4, 8 and 16 mean Enable held, Grip held, Pause,
valid axes and sampled Enable interruption, respectively.

The host generates a fresh nonce for each poll, checks the 60 ms deadline,
rejects sequence replay and uses the R0 simulator's neutral arming rules.
The OLED is a status indicator. Local Pause and stick faults take precedence.
Displayed Enabled requires a fresh host reply and held Enable. After an Enable
interruption, local fault or link loss, the OLED waits for a fresh Ready reply
with Enable released.
The screen uses bounded I²C transfers and input polling continues when the
display is unavailable.

Use the MoonLink bench plan for the wiring, first power, and test matrix. The
monitor logs USB inputs and simulated gate state. Its only serial write is the
console poll, and it has no actuator transport.
