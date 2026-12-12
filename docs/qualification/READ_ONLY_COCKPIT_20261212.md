# Read-only cockpit review · 2026-12-12

**Question.** Can an operator tell which robot and evidence they are looking at,
what is blocked, and what they can safely do next without reading a log?

## Scope and reproduction

The checkout was at `2fe98010` with separate local learning work in progress.
The review used the existing native host and production UI files on macOS,
Chrome at 1360 × 890, Simplified Chinese, and a disposable copy of the example.
It did not establish a fresh build, packaged-app parity, or hardware behavior.
Browser requests were restricted to reads on the test origin. No bridge,
supervisor, training run, or hardware operation was started.

To repeat with local builds, use the repository root and an unused loopback
bridge endpoint. The example has saved messages and receipts. Preserve them.

```sh
review_dir="$(mktemp -d)"
cp -R examples/noetix-e1 "$review_dir/book"
npm --prefix ui/rabbita-cockpit run build
moon run cmd/main --target native -- serve \
  "$review_dir/book" "$PWD/ui/rabbita-cockpit/dist" 127.0.0.1 0 127.0.0.1 1
```

Open the printed cockpit URL. Use only navigation, including **Check connection**
to inspect diagnostics. Leave all runtime and command actions alone. Inspect the
following GET responses on that origin.

| Read | Observed in this example | What it establishes |
|---|---|---|
| `/__moonrobo_health` | `ok=true`, `read_only=true` | The local host answers. |
| `/api/cockpit/snapshot` | Bridge `ok`, age 0, stale false, frame capture time 0 | The [snapshot builder](../../src/host_api/host_api.mbt) constructs a mock bridge and a frame at zero. This carries no live freshness evidence. |
| `/api/moonrobo/readiness` | Blocked, 5 pass and 4 fail, runtime not running | Bridge contract, runtime health, calibration and task execution checks failed. The plan suggests starting a supervisor. |
| `/api/moonrobo/gateway-status` | Loop 66%, needs calibration, both gateway command submission and physical execution false | The gateway suggests inspecting calibration. |
| `/api/moonrobo/status` | Agent loop forming, 3 of 6 capabilities, 50% | The [first incomplete capability](../../src/product_status/status.mbt) points at the gateway command route. |

These percentages describe different sets of checks. Neither measures physical
readiness. The route suggestions are observations, not instructions to follow.
The review found conflicting guidance and did not demonstrate an execution bypass.

## Journeys and proposed regression checks

| Navigation | Observed | Passing behavior for a future change |
|---|---|---|
| Operate → Check connection → System | The opening text suggests checking the connection will enable control. Diagnostics reported the missing `moonrobo-sdk-e1-bridge` command. Readiness also showed a calibration URL. | Identify the example, missing bridge and absence of live telemetry. Offer an offline exercise and a read-only diagnostic. Never promote an unavailable action from a suggested route. |
| Tasks → Chat | The saved walk request included a reply saying dry-run and approval records were present and execution could proceed. The header still said read-only. | Preserve the original message and distinguish its historical assessment from the current execution decision. A reload must leave current controls blocked. |
| Robot → Simulator | The outer context was Noetix E1 Lab 01. The embedded R01 simulator opened on Vectie T1 with a simulated camera. | Always label both scopes when they differ. Opening a simulation must leave the workspace target and physical authority unchanged. |
| Data → View Unitree G1 → Experiments | With an empty query, all filters open and 0/0 records, the [list](../../ui/rabbita-cockpit/learning-workspace.js) suggested trying different keywords. Results correctly reported no experiments. Replay offered to select a recording from the empty set. | Distinguish no registry entries, no matches, missing replay, loading and read failure. Offer a reachable action for each. A packaged example must remain visibly separate from workspace records. |

The local UI's packaged `results/smoke.json` contained 48 experiment summaries.
That count belongs to an exported snapshot. It must never replace the empty
workspace count or imply that training ran on this machine during review.

## Independent console check

```sh
moon run --target native cmd/t1_console_bench -- --r2-replay examples/t1-console/r2-wire-replay.json
moon test --target native src/t1_console_usb src/t1_console_sim src/robot_console_sim src/product_status src/gateway
```

The existing bench executable returned `offline-replay`. Its planar states were
`Ready → Enabled → Enabled → Enabled → AwaitNeutral → TimedOut`, ending at
X = 920 µm. Timeout is the expected final sample of this fixture.

For a negative control, a temporary copy added a seventh sample at 220 ms
with sequence 6. It repeated the first poll nonce in the request and reply.
Even after timeout the CLI exited 1 with `RejectedSequence` on stderr and
empty stdout. All 20 focused native tests passed. The replay provides no
USB enumeration, observed display state, physical displacement or permission
to move a robot.
