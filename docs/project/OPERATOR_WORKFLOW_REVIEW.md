# MoonRobo from the operator's point of view

2026-12-12 · Product proposal · [Implementation and limits](../OPERATOR_WORKFLOW.md) · [Observed baseline](../qualification/READ_ONLY_COCKPIT_20261212.md)

For priorities after implementation, see [what MoonRobo should improve next](MOONROBO_NEXT_DECISIONS.md).

**What can this particular robot do, under which conditions, and what is
the cheapest safe way to find out more?** MoonRobo should make that question
easy to answer after a week away, on a different machine, or after a failed run.

The immediate product goal is to shorten the time from an operator's question
to a reproducible decision. Count setup, reading old notes, failed attempts,
interventions and handoff in that time. A justified decision to stop is useful.
Keep the [product contract](../PRODUCT_CONTRACT.md) and its authority boundaries.
The proposals below do not grant authority or describe shipped features.

## Start with one real job

An operator wants to know whether the handheld works with the intended robot.
Today that investigation crosses a firmware README, a native bench command, an
embedded simulator, the physical build record and a conversation about the
display. The steps test different things. The operator has to reconstruct the
answer by hand.

Add a **Check console** journey to the existing **Robot → Simulator** surface.
Use the existing simulator for offline work. Keep USB access in the native
bench tool and let the cockpit inspect its saved results. A browser should
never open a device or start a physical session as a side effect of viewing a result.

| Question | Evidence | Useful response if evidence is missing |
|---|---|---|
| Is the intended device present? | Named bench host, observed USB identity, board ID and expected revision | Show which host was checked and when. Distinguish absent, bootloader, wrong device and unknown revision. |
| Did input work? | Fresh bounded session from the [native monitor](../../src/t1_console_usb/monitor.mbt), identity, sequence, timing and terminal reason | Offer the [offline replay](../../examples/t1-console/README.md) under its own label. Keep the live check pending. |
| Did the display agree? | Expected state alongside an independent, time-linked observation of the panel | Request an observation only for a display-equipped revision. A status sent to the board cannot establish the rendered pixels. |
| What moved? | The named simulated fixture or a separately qualified physical result | Show the simulated endpoint and any faults. Never translate a simulated displacement into a claim about the robot. |

Distinguish [R1 OLED](../../firmware/t1_console_bench/README.md), [R2 TFT and
the R01 input-only build](../../firmware/t1_console_r2/README.md). R2 and R01
share T1B2. A protocol match alone cannot identify the display. For R01 only
the Feather status-panel check is inapplicable. A separate central video
display still needs its own test.

An honest result for the reviewed fixture would read as follows.

> **T1 console · offline replay passed.** Two simulated steps ended at 920 µm.
> The watchdog timed out as expected. USB and display remain unverified.
> Next, identify the assembled revision and the host connected to the board.

Save the observed run once in the selected RoboBook with references to the raw
capture in MoonData and the build revision in MoonLink. Reopening a result
should require no attached device. A change to board, firmware or display
configuration should identify affected checks without erasing the old record.
Never restore an enable state, approval or motion target from a recording.

## Changes in priority order

### 1. Resolve the next action in one place

Keep the existing five workspaces. In **Operate**, show the selected workspace,
actual target, evidence source and one useful next action. In **System**, keep
the individual checks and technical details. In **Tasks**, keep original
messages immutable and label prior decisions with their time and context.

The [host](../../src/host_api/host_api.mbt) currently produces a mock snapshot.
The [product view](../../src/product_status/status.mbt), gateway and readiness
plan have different purposes. Preserve their API fields. Have a shared
read-only view combine them, using current restrictions before suggesting any
action. Treat incomplete or conflicting evidence as unknown or blocked.
Keep the actual execution gate independent and recheck it on every request.

| Observed condition | Operator choice |
|---|---|
| E1 example, no bridge, historical approval | Inspect the missing dependency or open a simulation. Keep execution unavailable. |
| E1 workspace and T1 simulator | Label both scopes together. Changing simulation targets must leave the physical selection untouched. |
| Empty G1 registry | Explain how to open a research RoboBook or separately view the dated example. Offer filter reset only for a nonempty registry. |
| Unknown command outcome | Show the existing attempt, reconciliation state and owner. A refresh must never dispatch it again. |

**Acceptance.** On the [read-only fixture](../qualification/READ_ONLY_COCKPIT_20261212.md),
an unfamiliar operator can name the target, source, blocker and next possible
action without opening logs. Test cold start, reload, language switch, missing
and stale data, and recovery. Verify in the browser and packaged app. Count
outbound command requests during passive navigation. The required count is zero.

### 2. Turn each failure into a replayable comparison

Make one failing run the starting point in **Data**. Select a failure, open
the last valid sample and the first divergence from a comparable baseline,
inspect synchronized telemetry, then rerun only the relevant offline test.
Save the input, expected outcome and result with the original failure.
Preserve the recorded endpoint when a trajectory ends early.

Reuse [MoonData experiments](../LEARNING_EXPERIMENT_REGISTRY.md),
[3D replay](../EXPERIMENT_3D_REPLAY.md), [digital trial receipts](../DIGITAL_TRIAL_RECEIPTS.md)
and the [resilience qualifier](../RESILIENCE_QUALIFICATION.md). Preserve
specialist CLI tools for reproducibility. In the cockpit, group analysis by
questions such as “When did tracking diverge?” and “What changed after release?”
Use the relevant alignment, lag, tracking-error and event tools behind each question.

Start with two counterexamples. A terminal timeout is expected in the R2
fixture, while a repeated nonce must still fail validation. The E1
[receive-only shadow](../E1_POSITION_HOLD_SHADOW_20261123.md) passed before a
[separate physical attempt](../E1_POSITION_HOLD_TRIAL_20261123.md) stopped after
about 0.095 seconds. Keep both results visible at their original evidence level.
Use recordings for regression, with no automatic physical retry.

### 3. Decide whether to train before consuming a long GPU run

The [E1 workflow review](../E1_PAPER_WORKFLOW_REVIEW.md) found that smoke data
entered a long run before the motion contract was settled. The subsequent
[retargeting study](../E1_RETARGETING.md) changed the first-frame elbow bend
for one stoop from 3.86° to 85.30° through reference calibration. That is an
example of an inexpensive check that changes the interpretation of training.

Before a long run, record the task, body and scene hashes, joint mapping,
reference samples, simulator version, evaluation boundary, baseline, held-out
cases and a stopping rule. Compare a frozen actor on a small set first.
Keep plumbing checks, full-clip tracking, generalization, live shadow and
supervised hardware observations distinct. If the body, reference or clock
changes, flag affected comparisons and explain what must be measured again.
Keep failed candidates searchable.

**Acceptance.** Given an apparent improvement, show the same clip, seed,
starting frame, horizon and scoring convention on both sides. Mark unmatched
cases explicitly. Never reward a shorter evaluation for omitting a fall.

### 4. Measure completed jobs and human effort

Use the [T1 engineering objective](../engineering/README.md) as a longer-term
test. Begin with a single digital pick, carry and place task. Include a failed
grasp, an interruption and return to a defined safe state. Compare the result
with the current manual workflow and a simpler platform where practical.
Track completed jobs per scheduled attempt, active human minutes, interventions
and failures by stage. Keep simulations separate from observed physical jobs.

For the first release, use the console journey above. Record the time and
number of context switches required to diagnose the same cases before and
after the change. Require zero false claims of live readiness, zero unintended
requests to hardware, and a clear terminal result for every case. Expand to
another robot only after the workflow reduces operator effort on those cases.

## What to automate and what to leave alone

Automate evidence lookup, stale-result detection, offline replay, cross-run
comparison and the draft handoff. Let an agent propose a cause and the smallest
test that could disprove it. Retain one unresolved issue per cause with linked
attempts, the responsible role and the condition for reopening it. Let the
existing orchestration layer schedule work when authorized.

Do not add a second launcher, scheduler, experiment database or universal
readiness score. Preserve physical authorization, fresh feedback, terminal
faults, emergency stop and human takeover. An agent can prepare evidence for
a decision. Only the existing authority path can permit a physical effect.
