# PICO 4 adapter

The adapter serves the Noetix E1 D455 camera as a flat panel in both eyes and
shows simulated pan and tilt from the headset's orientation. It uses the PICO
Browser's WebXR support. The page checks for an immersive session at runtime.

## Start on the Mac

Run the existing D455 camera relay from the MoonRobo root with the SSH control
socket for ELF. If it is already serving port 4195, reuse it.

```sh
moon run cmd/neck_camera --target native -- /path/to/elf-control.sock
```

With Node.js 20 or later, run the adapter in another terminal.

```sh
node adapters/pico4/server.mjs
```

In MoonRobo, select **Operate → Telemetry → Open headset preview** or open
[the local preview](http://127.0.0.1:4196/). Expand **Test without a headset**,
enable preview input, and move the sliders to check direction and rate. The
sliders also work when the D455 is offline.

## Open it on PICO 4

Use a LAN interface reachable from PICO Browser. The adapter requires HTTPS
for LAN access. Use a certificate whose subject alternative name matches the
host in the headset URL and whose chain the headset trusts. An existing
trusted certificate can be used on a private DNS name pointing to the Mac.
The server prompts for username `moonrobo` and the configured password.

```sh
export MOONROBO_VR_HOST=192.168.0.3
export MOONROBO_VR_CERT=/absolute/path/to/fullchain.pem
export MOONROBO_VR_KEY=/absolute/path/to/key.pem
# Set MOONROBO_VR_PASSWORD in your environment to a unique password of 16+ characters.
node adapters/pico4/server.mjs
```

Replace the example bind address with your Mac's address. Open
`https://<certificate-hostname>:4196/` in PICO Browser and select **Enter VR**.
Face forward and hold the right controller trigger. Looking left/right
changes pan and looking up/down changes tilt. Release to hold the preview
pose. The next press uses your current head direction as the reference.
Leaving VR, tracking loss, and controller changes disarm the preview.

The D455 feed uses the existing JPEG relay with one snapshot request in flight
at a time. This is a monoscopic preview. The source frame age shown on the
page is measured by the Mac relay. The browser reports camera loss separately.
The preview uses ±30° limits and one tick per 50 ms. Its motion runs in the
browser. Physical head-to-neck control remains to be integrated with the
MoonRobo execution gate and qualified on the headset and robot. The adapter
exposes only static assets and read-only camera routes.

Optional settings are `MOONROBO_VR_PORT` and `MOONROBO_VR_CAMERA`. The camera
origin must be a loopback HTTP address. Keep the relay on loopback so PICO
traffic goes through the adapter's HTTPS listener.

```sh
node --test adapters/pico4/adapter.test.mjs
```

- [PICO 4 hardware and SDK support](https://developer.picoxr.com/document/discover/xr-devices/)
- [WebXR session and viewer-pose specification](https://immersive-web.github.io/webxr/)
