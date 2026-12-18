# Noetix E1 · D455 latency and measured pose

2026-12-18 · [Run a capture](../../cmd/neck_camera/README.md#paired-e1-observations)
· [ELF storage work](E1_ELF_STORAGE_20261218.md)
· [Earlier H.264 measurements](E1_OBSERVATION_20261218.md)

## Real E1 results

The D455 recorded 640 × 480 color at 30 fps while a single Atlas reader
subscribed to `Robot_Status_Topic`. The cockpit used the selected picture's
23 joint positions and XYZW orientation for the 3D model. We sent no
motor or mode requests. The camera faced the room.

| Path | Live pictures/s | Camera to Chrome p50 / p95 | Absolute pose skew p50 / p95 | Paired pictures |
| --- | ---: | ---: | ---: | ---: |
| Previous H.264 and Mac JPEG conversion | 29.08 | 135 / 183 ms | 22 / 42 ms | 1,626 / 1,650 |
| One JPEG encode, separate LunaNexa connections | 29.99 | 79 / 101 ms | 6 / 11 ms | 1,450 / 1,450 |
| One JPEG encode, LunaNexa to Atlas, LAN to ELF | 30.18 | **74 / 89 ms** | **5 / 10 ms** | **1,650 / 1,650** |

Each live measurement used a ten-second Chrome window. Its distinct
picture count can fluctuate around 30/s when frames arrive together.
The pairing and skew columns cover the full captures. The last two
runs used the same software. They are sequential measurements and only
estimate the route's contribution. Most of the gain was already present
on the independent connections.

The Mac was on a different subnet. Direct SSH without a proxy timed
out to both robot hosts. The measured LAN leg ran from Atlas to ELF.
Atlas routed that connection directly via `enp4s0` and ELF reported Atlas
as its SSH peer. The Mac still reached Atlas via LunaNexa. A brief test
with ELF Wi-Fi power saving disabled showed no consistent ping improvement.
We restored the original setting before measuring video.

## Where the time went

| Interval in the Chrome window | Separate connections p50 / p95 | Via Atlas p50 / p95 |
| --- | ---: | ---: |
| Projected camera time to complete JPEG at relay | 55 / 76 ms | 49 / 64 ms |
| JPEG receipt to pose decision | 4 / 18 ms | 5 / 23 ms |
| Decision through publication, fetch, decode and browser observation | 16 / 31 ms | 16 / 27 ms |
| Per-picture total | 79 / 101 ms | 74 / 89 ms |

Compute totals from each picture before taking percentiles. The timestamp
starts at the V4L2 PTS converted with `mono2abs` and ends at a Chrome
animation callback observing a newly decoded picture. This excludes
physical display scanout. The shortest of seven SSH midpoint probes gave
ELF and Atlas offsets to Mac time of −13 and −19 ms, with round trips of
28 and 26 ms respectively. Clock drift, path asymmetry and fixed latency
between DDS sampling and mirror commit remain unmeasured. Skew compares
the projected timestamps. There was no independent visible motion event
or optical latency measurement.

## What changed

- The commissioned color device delivers YUYV. ELF encodes once with
  FFmpeg MJPEG at `-q:v 13` and 4:2:0, carrying packet size and microsecond
  PTS on the same SSH stream. The Mac forwards and saves the JPEG bytes.
  This trades image detail and scene-dependent bandwidth for lower delay.
  JPEG payloads averaged about 12 KiB per picture in this scene, roughly
  3 Mbit/s before transport overhead.
- Atlas `receive DIR --camera` publishes fresh samples from the existing
  20 ms reader loop. Ordinary observation retains its 80 ms interval.
  A delayed write during the first trial triggered a spurious clock
  reset and hid two poses. The timeline now keeps its DDS anchor through
  the delayed write and recovery. A regression test covers this sequence.
- The desktop host holds `latest.json?after=N` until the next pair or a
  short timeout. The live cockpit updates the image, inspector and model
  together on decode, yielding to the next paint for bursts. Replay keeps
  the recorded cadence.

## Verification and reproduction

Capture `cap-e1-d455-1797588727008` registered 3,300 local MoonData
payloads. Across the full run the camera delivered 29.964 fps and the
relay 29.974 fps. All camera intervals rounded to 33 or 34 ms. There were
zero gaps, 1,648 distinct DDS stamps and two reused samples. Full-run
relay age was 49 / 65 ms p50 / p95. Signed pose minus camera time was
0 / 9 ms. Chrome replay presented 29.88 pictures/s.

For picture 265, the live multipart packet extracted with codec copy, the
MoonData file and the cockpit JPEG were byte-identical. The 12,667-byte
image had camera timestamp `1797588735832058` µs and pose skew +3 ms.
Its SHA-256 was `0a4eeb57b4dceb932f17b90deab78eb3e92d70d294f0722764dbad03c0bcb762`.

Follow the [capture instructions](../../cmd/neck_camera/README.md#paired-e1-observations)
and run the [operator probe](../../scripts/verify_operator.mjs) against the
desktop host while recording. Use a paired frame in the recording.
The final run used the following invocation with Chrome and the probe
dependencies available locally.

```sh
MOONROBO_VERIFY_FRAME=82 MOONROBO_VERIFY_LIVE=1 node scripts/verify_operator.mjs http://127.0.0.1:53605/
```

The production cockpit passed the 320, 390 and 1,360 px checks, joint
inspection, seek, replay and return to live. The probe recorded zero
writes, external requests or browser errors. Raw footage stayed local.

The Atlas September compiler predates `Int32` and `@env.exit`. For this
test only, the staged driver used `Int` in the unpack helper and
`abort("E1 driver exited with error")` in the two CLI error branches.
The staged follower used the cached async 0.20.2 import syntax. The
release driver passed `verify-codec` on Atlas with the deployed Python 3.10
binding. The installed driver was left in place. Use a current compiler for
the checked-in sources. We stopped the reader and removed both hosts'
temporary files after testing.
