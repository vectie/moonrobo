# Returning to a robot in MoonRobo

13 December 2026 · Software checks at `47f1ea95`

On the four-attempt fixture, **Review attempt** opened `receipt-1` and
its unconfirmed feedback in one action on both screens. The newer success
belonged to a different task. The workspace was Noetix E1 Lab 01. The
interrupted receipt had no confirmed robot identity, so its detail showed
**Unknown**. No command, retry or approval was sent.

See the [design and five phases](../project/COCKPIT_REDESIGN.md) and
[operator guide](../OPERATOR_WORKFLOW.md).

## What changed on screen

The measurements use CSS pixels from the top of the viewport in Chrome.
The earlier flow needed an additional expansion of the evidence references.
The new flow shows the receipt and feedback together before scrolling.
The receipt rows use the same synthetic evidence in both builds.

| Check | Earlier build | New build |
|---|---|---|
| Laptop, 1280 × 720 | [Receipt at y=738](cockpit-ux/receipt-1280.png) | [Receipt and feedback at y=250](cockpit-ux/receipt-after-1280.png) |
| Phone, 390 × 844 | [Receipt at y=969](cockpit-ux/receipt-390.png) | [Receipt at y=258, feedback at y=283](cockpit-ux/receipt-after-390.png) |
| Chinese T1 entry, 390 × 844 | [Selector began at y=926](cockpit-ux/t1-390.png) | [Selector ended at y=614](cockpit-ux/t1-after-390.png), with two missing reports visible |

Compare the [old landing screen](cockpit-ux/operate-1280.png) with the
new [laptop overview](cockpit-ux/overview-after-1280.png) and
[phone overview](cockpit-ux/overview-after-390.png). The dates near 1970
come from deliberately small fixture timestamps. Missing times have their
own label.

## Verification by phase

| Phase | Evidence |
|---|---|
| 1 · Recover an attempt | Tested the exact receipt, repeated IDs, multiple open attempts, a later success and undated failures. Back restored focus. A failed refresh kept the open receipt visible and removed the old success. A different book cleared the selection. |
| 2 · Shell and editor | No mesh viewer or command editor mounted on first open. ArrowRight selected Command and retained focus. Decimal X and yaw values passed number-input validation. The long bilingual robot name wrapped at 320, 390 and 640 px. Emergency Stop remained visible and 44 px high on the workspace robot. |
| 3 · Tasks and diagnostics | Readiness linked to the affected connection and returned to the same section. Saved replies retained their original stage and time. From 1,000 synthetic closed attempts, History rendered ten, expanded to twenty and found the oldest receipt by search. |
| 4 · T1 and G1 | Reopened a six-job comparison with four reports. Only `t2` and `t3` were missing. Rechecked six saved reports and a removed plan. In the local G1 registry, opened experiment `first`, selected its first failure and moved to the end. After a reload and explicit reopen, seed 0, trial 0 and sample 61 (1.24 s) matched. Separate replay tests covered a paused 3D position, reordered trials and missing records. |
| 5 · Browser and desktop | Production browser and packaged host both reached Check console in two actions. Both runs reported zero writes, external requests and page errors. A sample idle run made only two runtime health reads in 10.8 seconds. |

At the 640 × 360 CSS viewport corresponding to 200% zoom on a 1280 × 720
window, the primary action ended at y=270 and the bottom navigation began
at y=296. The checks included light and dark themes, English and Simplified
Chinese. These are layout and interaction results. The [proposed operator
study](../project/COCKPIT_REDESIGN.md#delivery-plan-and-acceptance-criteria)
has no measured human times or decision rates yet.

## Test setup

- Verified the changed sources against an isolated checkout with the
  committed npm lockfile. Ran `moon info --target js main`, `moon fmt main`
  and `moon test --target js main` in `ui/rabbita-cockpit`. All 109 tests
  passed. There were no generated interface changes.
- Built with `npm run build`. All 187 tests from
  `node --test --test-concurrency=2 *.test.mjs` passed, with zero skips.
  The integration tests used the native host and digital trial executable,
  the build output, a temporary trial directory and the local G1 registry.
- Ran [the operator smoke test](../../scripts/verify_operator.mjs) against
  a disposable E1 book with 50 geometry instances and again with
  `MOONROBO_SEED=1` against the bundled seed with six. The script blocks
  writes and substitutes test responses for comparison and execution
  scenarios. The draft and explicit-save tests use a test store.
- Reused the native binaries and packaged the production UI using
  [the desktop descriptors](../DESKTOP_BUNDLE.md). Lepusa strict verification
  and macOS bundle verification passed. The bundled launcher used a
  temporary application data directory with no SDK. A separate 1280 × 720
  WKWebView check loaded that host, opened Data and T1, ran the offline
  example and returned to Overview. The full recovery script ran in Chrome.

The USB inventory check found no Feather or USB modem device. This work
does not establish USB enumeration, OLED/TFT behavior or operation on a
physical robot. Those require the [bench checks](../../examples/t1-console/README.md#save-a-bench-check-in-a-robobook).
