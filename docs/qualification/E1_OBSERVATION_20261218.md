# E1 D455 observation measurements

This is the H.264 baseline. See the [single-encode follow-up](E1_LOW_LATENCY_20261218.md)
for the current path and the two-route comparison.

2026-12-18 · Noetix E1, D455 RGB, Atlas status mirror, Mac desktop host

[Run a capture](../../cmd/neck_camera/README.md#paired-e1-observations) ·
[Inspect a frame](../OPERATOR_WORKFLOW.md#what-did-the-e1-see-at-this-pose)

## Live results

The operator selected walking mode before the run. We subscribed only to
`Robot_Status_Topic` with the deployed January receive-only mirror and
opened the D455 color device by USB ID. The session issued no motor or
mode requests. The mode itself was not independently confirmed.

| Run | Camera and transport | Observation |
| --- | --- | --- |
| Initial, 75 pictures | 640 × 480 at 15 fps, JPEG | 75 paired. Absolute skew p50 20 ms and p95 41 ms. |
| Bandwidth check, 300 pictures | Same resolution at 30 fps, JPEG quality 5 over the existing SSH route | Camera 29.96 fps, relay 20.12 fps. Median age reached 2,500 ms. Only 180 poses were still available for matching. |
| H.264, 1,500 pictures | Low-delay H.264 with microsecond PTS, local JPEG decode | 29.50 fps, 602 distinct pose stamps, 1,500 paired. Median age at relay 65 ms. Median and p95 absolute skew 22 and 41 ms. |
| Final, 1,650 pictures | Same H.264 path, no fixed playback delay | Camera 29.96 fps, relay 29.98 fps. No picture interval exceeded 50 ms. 618 distinct pose stamps paired with 1,626 pictures. 24 pictures have no pose. |

The final capture ID was `cap-e1-d455-1797587114031`. MoonData registered
3,300 payloads. Across that whole run, age at the relay was 67 ms p50 and
170 ms p95. Signed pose minus camera time had median 0 ms. Absolute
skew was 22 ms p50 and 42 ms p95. The largest interval between represented
mirror commits was 648 ms. A 30 fps camera does not produce 30 independent
joint readings per second.

## Where the time went

The production UI ran in local Chrome through the native host. A browser
probe counted distinct decoded 640-pixel-wide images at animation frame
callbacks for ten seconds. It measured **29.08 live presentations/s**.
The replay probe measured 29.89/s. The estimates include the browser
callback and exclude panel scanout. They do not measure photon-to-photon
latency. The following distribution covers that live window only.

| Interval | p50 | p95 |
| --- | ---: | ---: |
| Projected camera time to full JPEG at the Mac | 72 ms | 139 ms |
| JPEG receipt to pose decision | 6 ms | 61 ms |
| Pose decision through file publication, fetch, decode and browser observation | 45 ms | 64 ms |
| Camera time to browser observation, measured per picture | **135 ms** | **183 ms** |

Compute each percentile from the corresponding per-picture interval.
Adding component percentiles cannot recover the total. The earlier viewer
skipped ordinary bursts and showed 17.29 fps. A four-picture buffer brought
the rate to 29.58 fps but put the median age at 282 ms in a three-second
sample. Four pictures alone cost about 133 ms. The final viewer starts
at the latest pair, presents short bursts once per paint and skips a
backlog over four pictures. Replaying a recording still follows its PTS.

## Frame identity and clock assumptions

- ELF converts the D455 monotonic V4L2 timestamp to wall time with
  `mono2abs`. Keep `camera_us` and the DDS `source_ns` as decimal strings.
  Camera PTS does not establish the instant of optical exposure.
- Estimate the ELF and Atlas wall-clock offsets separately using the
  shortest of seven request/response probes over each existing control
  connection. In the final run the offsets were −5 and −32 ms, with
  round trips of 26 and 28 ms. Network asymmetry and drift remain unknown.
- DDS time was about 1,565 seconds ahead of Atlas. Anchor it to the
  minimum recent difference between the mirror's atomic file timestamp
  and the source stamp. This removes variable commit delay while retaining
  unknown fixed delay. The angles come from the named E1 status slots.
- Compare the nearest available pose on either side of the camera time.
  Stop waiting at 135 ms camera age or 100 ms after JPEG receipt, whichever
  comes first. Mask the pose at absolute skew of 80 ms or more and on a
  clock discontinuity. A missing picture interval is flagged independently.
- In the final run, pictures 103–104 showed a gap and hid the pose.
  Picture 105 at 3.471 s displayed the matching JPEG and right ankle roll
  of −8.3°, with skew +78 ms. In the fully paired run the right ankle
  reading changed at picture 157. This checks sample identity. The camera
  faced the room, so there was no independently visible joint event to
  validate physical simultaneity or extrinsic calibration.

## Repeat the checks

Run the [operator probe](../../scripts/verify_operator.mjs) against the
local desktop host with `MOONROBO_VERIFY_FRAME` set to a paired ID.
Set `MOONROBO_VERIFY_GAP` to a known missing pose for the gap check.
Use `MOONROBO_VERIFY_LIVE=1` while recording for the ten-second live
measurement. Pick a recording long enough for the operator journey.
The final saved recording passed with IDs 105 and 103, respectively.
The browser exercised 320, 390 and 1,360 px layouts, joint selection,
seeking, replay and return to the latest frame. Its request guard recorded
zero writes, external requests or browser errors.

Native checks covered the real FFmpeg round trip, simulated dropped frames,
clock changes, the MoonData catalog, the desktop host and replay. The UI
tests verified mapping with reversed joint order, paused and live cursors,
binding a single picture to a model row and clearing unmatched poses.
The raw camera data remains local.
