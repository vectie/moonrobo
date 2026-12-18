Run from the repository root after opening an SSH control connection to ELF:

```sh
moon run cmd/neck_camera --target native
```

In MoonRobo, select **Operate → Telemetry → Open live camera**. The viewer runs
at <http://127.0.0.1:4195/> on the computer running the relay. The server binds
only to this Mac's loopback interface and forwards the D455 RGB feed through
the existing SSH connection.
It does not provide motor controls or publish camera footage to a hosted site.

Optional positional arguments are the SSH control socket and the literal
`/dev/` camera path. Defaults are recorded in `main.mbt`; the camera uses its
stable V4L2 USB ID, not a changing `/dev/videoN` number. The existing board-side
FFmpeg installation requests 640 × 480 RGB at 30 fps. Capture reconnects after
failure and shares one source between viewers; slow viewers receive the latest
frame without an unbounded queue. `/status` reports source frame freshness,
not measured camera-to-screen latency. `/snapshot.jpg` returns a fresh frame or
HTTP 503. UI snapshots save the currently displayed canvas, including when paused.

The camera-only path carries timestamped JPEG over SSH. The multipart viewer
publishes `X-Frame-Id` and `X-Camera-Us` and keeps the last four frames for
short bursts. The camera looks outward and cannot establish neck clearance.

The [PICO 4 adapter](../../adapters/pico4/README.md) reuses this relay's
snapshot and status routes for an immersive camera view and neck preview.

## Paired E1 observations

On Atlas, use the [receive-only setup](../../deploy/e1/README.md#receive-only-telemetry-and-website)
with a driver built from this checkout. Set `MIRROR` to an absolute Atlas
directory. Use one receiver and leave the robot in its current mode.

```sh
"$MOONROBO_E1_BIN" receive "$MIRROR" --camera
```

The camera option exposes each fresh sample from the 20 ms status loop.
ELF needs V4L2, FFmpeg with MJPEG and GNU date. The Mac relays JPEG packets
without invoking FFmpeg. Atlas runs Moon and the timed follower.

On the Mac, set `ATLAS_SOCKET` and `ELF_SOCKET` to two unused local socket
paths. If the Mac can reach both hosts directly, open a direct SSH control
connection to each. For the measured route from outside the robot subnet,
use the existing LunaNexa Atlas profile and let Atlas reach ELF over LAN.

```sh
ssh -MNf -S "$ATLAS_SOCKET" pblaze3-host
ssh -MNf -S "$ELF_SOCKET" -o "ProxyCommand=ssh -S $ATLAS_SOCKET -o BatchMode=yes -W %h:%p pblaze3-host" elf@192.168.2.192
```

For example, from the repository root on the Mac, with `ELF_SOCKET`,
`ATLAS_SOCKET` and the absolute remote `MIRROR` directory set, stage
the follower next to the receiver's `latest.json`. On a current Moon toolchain
use the first command. The commissioned September toolchain needs the
second form instead, using the cached async package and older import syntax.

```sh
ssh -S "$ATLAS_SOCKET" pblaze3-host "cat > '$MIRROR/follow.mbtx'" < deploy/e1/follow.mbtx
```

```sh
sed -e '/^----$/d' -e 's/@0\.22\.11/@0.20.2/g' deploy/e1/follow.mbtx |
  ssh -S "$ATLAS_SOCKET" pblaze3-host "cat > '$MIRROR/follow.mbtx'"
```

Set `CAPTURE` to a new absolute Mac directory in both terminals. The recorder
owns port 4195 and also serves the ordinary camera viewer. A run ends at
the requested frame count, so 1,500 frames takes about 50 seconds.

```sh
moon run cmd/neck_camera --target native -- --observe "$CAPTURE" 1500 "$ELF_SOCKET" "$ATLAS_SOCKET" "$MIRROR"
```

In the other terminal start the desktop host with a built cockpit. Use the
same command after recording to review the session with the robot offline.

```sh
MOONROBO_E1_OBSERVATIONS="$CAPTURE" moon run cmd/main --target native -- serve examples/noetix-e1 ui/rabbita-cockpit 127.0.0.1 5290 127.0.0.1 5291
```

Open [Robot → Simulator → D455 and measured pose](../../docs/OPERATOR_WORKFLOW.md#what-did-the-e1-see-at-this-pose).
At completion, check `summary.json` and the MoonData `indexes/catalog.json`.
Stop the separately started mirror after use. A capture contains private
camera images and telemetry. Keep it outside version control.

ELF encodes each 640 × 480 YUYV frame once as 4:2:0 JPEG at `-q:v 13`.
The SSH stream carries a microsecond PTS and byte count alongside the
encoded packet. The viewer, MoonData and the cockpit share those bytes.
Each pair in `media/imports` has matching numeric JSON and JPEG names.
The host exposes `/api/e1-observation/latest.json` and those numbered
payloads. It advertises a frame only after both files are complete.
Read the [timing results](../../docs/qualification/E1_LOW_LATENCY_20261218.md)
before interpreting pose skew or frame age.
