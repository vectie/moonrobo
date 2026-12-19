# From recorded E1 motion to a supervised reach

2026-12-18 · Design and implementation plan

The first operator question is “Where was the left arm when the lift
changed direction, and how would a different shoulder angle change the
reach?” Keep one cursor for the recording, its video and the starting pose
of a disposable experiment. A useful first result is a distance in mm and
an exact frame another operator can inspect.

## What the Skydive investigation changes

[OpenAI's launch measurements](https://openai.com/index/meet-skydive/)
distinguish response to new information (17× or 26×) from whole tasks
(about 11 minutes down to 2). Those are vendor desktop results. They
provide no robot timing budget. Continuous visual and audio input lets
work overlap. The [system card, §10.4.2](https://deploymentsafety.openai.com/gpt-6-1-terra/skydive)
describes checks that can intervene before actions, even while observation
continues.

Inspection of the signed macOS Skydive 26.1214.1002552 client found
WebRTC media, session revision checks, stale-display handling, input
rejection and overlapping timing intervals. Native and browser packages
share tree-processing symbols. Static inspection cannot establish the
frame rate seen by the model, actual handshake savings or media retention.
The [Mac guide](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)
also distinguishes interruption from stopping.

For E1, use joint telemetry as the structured observation. Use pixels to
understand the object and surrounding scene. Track which sample supports a
suggestion. Let a person scrub or take over at any time. Keep robot timing
in the local owner. A network model can mark a frame or propose a goal,
never stream motor writes. Physical control cannot resume on idle.

| Desktop finding | E1 design choice |
| --- | --- |
| Host, hotkey helper and native capture have different lifetimes. | The cockpit owns the view. The existing camera relay and robot owner keep their own clocks and lifetimes. Opening a panel starts neither service. |
| Connection reservation can reduce startup latency. Real-time media and command acknowledgements have different delivery needs. | Load a local replay on demand. Measure live D455 delay before selecting another transport. A late video frame may be skipped, a missing execution receipt still requires reconciliation. |
| A high-detail screen, thumbnails and structured accessibility data serve different questions. | Keep the selected camera and model visible together. Query joints by name, present angles and highlight one target. Do not infer a motor angle from a video pixel. |
| Display changes can invalidate pending input. Physical intervention can interrupt a batch. | A seek discards pose edits. Only the operator's explicit spatial mark travels across frames of the same arm and recording. Changing either clears the mark. |
| Local history can supply selected earlier context. | Keep the existing RoboBook and MoonData split. Share only an explicitly selected time window with a later review service. No new recording store is needed for local practice. |

```mermaid
flowchart LR
  R[MoonData or local recording] --> T[Replay time and named joints]
  V[Local clip] -->|manual offset| T
  T --> M[MoonRend pose]
  T -->|copy one pose| S[MoonPhys rehearsal]
  S -->|tip and residual| M
  M --> H[Operator]
  H -->|seek or discard| T
  H -->|adjust a joint| S
  D[D455 and E1 telemetry] -->|measured clock offsets| P[Pair at camera time]
  P -->|publish complete pictures and poses| T
  P -->|register local payloads| R
  D -->|color PTS| Z[Registered depth on ELF]
  Z -->|copy after capture| C[Inspect camera XYZ]
  C -->|exact frame and measured base transform| S
  S -->|20 ms joint poses| F[Forearm tip]
  F -->|sphere and box contact| B[Virtual block on a guide]
  B -->|touch, travel and release| M
  H -. separate reviewed request .-> G[Existing MoonRobo gate]
  G -. device owner .-> E[E1]
  E -. measured feedback .-> D
```

## Delivery order

Phases 1–2 passed the [offline checks](../qualification/E1_REHEARSAL_20261218.md).
Phase 3 passed [live pairing, timing and replay](../qualification/E1_LOW_LATENCY_20261218.md).
Its independent visible motion check remains open. The recorded arms stayed
still and the camera faced the room.

Phase 4 has a [working simulated reach](../OPERATOR_WORKFLOW.md#how-do-i-preview-a-reach-from-a-measured-frame)
from a measured pose. The [test record](../qualification/E1_SHADOW_REACH_20261218.md)
separates sensor throughput, synthetic depth, archival feedback and remaining
physical calibration. The [E1 RGB-D run](../qualification/E1_RGBD_20261218.md)
adds synchronized registered depth and inspection of real pixels at 30 Hz.
The floor fit and simulated mount do not locate the E1 base. Phase 4
remains open for the surveyed transform and a held-out real target.

The [offline parts of Phases 5 and 6](../qualification/E1_MOTION_REHEARSAL.md)
now share **Preview motion** on the measured timeline. The supported elbow
reference, free reach and guided push all run in the browser. Both hardware
phases remain open. Replaying a profile cannot supply a fresh live baseline,
physical handback or measured object contact.

The [19 December E1 check](../qualification/E1_SUPPORTED_ELBOW_20261219.md)
found a different right-knee position from the commissioned hold and one
positive left-elbow reading. Phase 5 stopped before takeover. Powered
tracking, physical stop and factory handback still need a supervised trial.
The subsequent full-rate recording completed a 5° offline replay using
ordinary SDK leg ranges. The independent Ethernet capture confirmed
the raw feedback. The physical planner stopped on its historical knee
exception, and the full SDK check found two stationary shoulder offsets
outside the guide. The natural standing pose is saved as a measured baseline.

| Phase | Operator workflow and reuse | Evidence to advance |
| --- | --- | --- |
| 1 · Replay | Open **Robot → Simulator**. Scrub the bundled 50 Hz E1 lift or a local actor trace. Jump to a named elbow event. Pair an optional local camera recording using an explicit offset. | Check both arms against the original sample numbers. Show out-of-range video explicitly. Changing recording clears the pairing. |
| 2 · Rehearse | Branch from that sample in the same MoonRend view. Adjust waist and shoulder/elbow joints. Use MoonPhys forward kinematics and MoonNum transforms to measure a reach to a marked point. | The original row survives every edit. A seek or discard returns to recorded data. Check the residual against known poses and repeat on both sides. |
| 3 · Observe live | Reuse the [D455 viewer](../E1_NECK_CONTROL.md), E1 mirror and MoonData capture. Record camera frame ID, source time, relay receipt, telemetry time and clock relation. Show closest paired observation and skew. | Replay a paired recording with a dropped frame and a clock gap. Verify a visible reference event against both timelines. Report camera age and skew distributions separately. |
| 4 · Shadow a reach | Calibrate camera intrinsics and camera-to-base transform. Include timestamped head pose for a moving camera. Lift a selected pixel with valid depth into base coordinates. Evaluate reachable approach, retreat and clearance in MoonPhys with the commissioned support geometry. Use the existing LunaKine actor and E1 shadow adapter for compatible profiles. | Compare predicted and measured tip paths and timing on held-out motion. A lost target, moving camera or operator override cancels the proposal. Keep the shadow unpublished. |
| 5 · Supervised upper body | Use the [existing authority and bridge](../PRODUCT_CONTRACT.md). Start with a commissioned supported single-axis trial, then a free-space multi-joint reach. Obtain a fresh baseline on every attempt. | A separately authorized hardware trial supplies actual feedback, stop and handback evidence in RoboBook. Resolve any unknown result before another attempt. |
| 6 · Manipulate | Identify the fitted tool, geometry, contact sensing and payload. Test approach, touch, move, release and retreat in a contact scene before a reviewed physical task. | Report contact, object displacement, final pose and release independently. A small endpoint residual alone proves none of these. |

## Reuse and measurement

- The [23-axis model](../../ui/rabbita-cockpit/public/e1/assets/manifest.json)
  has waist yaw and five joints per arm. Preserve the other twelve joints.
  The vendor 24-axis profile and T1 gripper have different capabilities.
  Mesh-derived forearm tips are geometric proxies. No hand or grip actuator
  exists in this scene.
- Reuse MoonVis styles and bilingual labels, the existing E1 viewer, the
  [actor replay converter](../../scripts/prepare_e1_actor_policy_replay.mbtx)
  and the on-device [LunaKine integration](../LUNAKINE_DEPLOYMENT_PLAN.md).
  Preserve the distinction between measured inputs, raw predictions and
  constrained but unsent candidates.
- Follow MoonCast's millisecond offset convention for manual pairing.
  The external D455 MJPEG relay's receipt time alone cannot recover exposure
  time. A user's side-by-side comparison does not establish calibration.
- For a later hosted review, use LunaNexa's existing workspace range reads
  for seekable recordings. Its MoonGate → LunaNexa → LunaFlux text route
  can summarize selected structured observations. Video inference needs
  separate qualification. Keep the first two phases local and independent
  of a cloud account, new inference service or transport.
- The sibling implementation references are `mooncast/editor/captions/timing.mbt`
  for time offsets, `lunanexa/workspace/webide/video_stream_wbtest.mbt`
  for seek and interruption tests, and `lunanexa/docs/LUNAFLUX_NODE_ROUTE.md`
  for the approved text protocols. No hosted inference was required to
  compute either the elbow events or the fitted pose.
- Measure seek to visible pose, proposal to visible preview, and manual
  interruption to last automatic update at p50 and p95. Also record wrong
  sample counts and missed events. Do not add nested latency intervals.
  Preserve the [operator workflow](../OPERATOR_WORKFLOW.md) and the
  existing device-owned stop path throughout.
