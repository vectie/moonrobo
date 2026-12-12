# MoonRobo evidence and operator refactor

12 December 2026 · [Operator guide](../OPERATOR_WORKFLOW.md) ·
[Original measurements](../qualification/MOONROBO_EVIDENCE_20261212.md) ·
[Verification](#verification) · [Next decisions](#next-decisions)

**Start with one question. Did this robot achieve the intended result on this
attempt, and what evidence would change that answer?** An operator returning
tomorrow should be able to answer it from the same cockpit, even if the robot
is disconnected and another job ran overnight.

The [original review](OPERATOR_WORKFLOW_REVIEW.md) prioritized navigation.
The [shipped checks](../qualification/OPERATOR_WORKFLOW_20261212.md) brought
console inspection to two clicks and zero application switches. Operators
still had to notice when different reports referred to different attempts.
That was the first problem addressed. The five phases below are complete
for software. The following proposals draw on the [post-refactor checks](../qualification/MOONROBO_AFTER_REFACTOR_20261212.md).

## Next decisions

### Implementation sequence

Keep the existing cockpit, RoboBook paths, device authority and study rules.
Use the [December baseline](../qualification/MOONROBO_AFTER_REFACTOR_20261212.md)
to judge progress. Each phase has a check that can fail independently.

| Phase | Work | Check before shipping |
|---|---|---|
| 1 · History | Retain closed and undated attempts. Find them by task or receipt in Tasks and System. | Reopen all four receipts and the undated failure with zero writes. |
| 2 · Refresh | Remove redundant polling, let slow reads finish and limit repeated host work. | Delay reads across timer ticks, invalidate obsolete selections and measure 0, 100 and 1,000 attempts. |
| 3 · Workload | Save comparison plans once. Match observations to the intended jobs. | Reload the six-job example. Keep missing and non-start distinct and count recovery time. |
| 4 · Simulation | Bind model inputs at load time and add an optional frozen-candidate diagnostic. | Exercise matched, conflicting and absent identities and first, later and no failures without changing fixed studies. |
| 5 · Integration | Exercise the built cockpit, localization and existing studies. Update the operator guide. | Check cold start, reload, small screens, failure recovery, legacy data and explicit saves. Record the limits of software-only checks. |

**Start by making any attempt easy to reopen.** A second operator should be
able to find yesterday's failed job, see the receipt, explain what happened
and choose a next check without repeating the job. Keep the five workspaces
and the existing authority path. Use the saved attempt as the common link
between Tasks, System and Data.

### 1. Make History reliable under load

In a four-attempt example, History exposed two receipts. A single undated
failure looked empty. In a separate timing test, a slow response could be
superseded on every poll. The host already has the records.

- Keep open attempts prominent. Let operators find any earlier outcome by
  task or receipt, including failures without a known capture time. Link to
  the same attempt from System. Keep inspection read-only.
- Avoid overlapping periodic reads of the same report. A changed book,
  robot or explicit refresh must still invalidate outdated replies. Never
  infer fresh control authority from the presence of history.
- Measure the first useful result and idle reads at 0, 100 and 1,000 records.
  The large fixture returned 1.42 MB for executions alone. Fetch older
  closed details on demand if needed. A partial response must preserve the
  complete unresolved count and identify any missing evidence.

**Exit check.** Reopen each of the four receipts exactly once after reload.
Find the undated failure. Delay a response beyond a poll interval, then
switch books. The first history must eventually load when left alone and
must never replace the second book's records. Expect zero writes.

### 2. Count work that was planned but never recorded

The T1 table can show 1/1 when only one of three planned jobs was entered.
An operator cannot distinguish two missing reports from two jobs that
never existed. For existing records, label the denominator **recorded**.
For a prospective comparison, save the intended references and common
object, route and finish once in the RoboBook. Reuse them when entering
results. Keep a missing result separate from an observed non-start.

**Exit check.** Run the [six-attempt example](../qualification/MOONROBO_AFTER_REFACTOR_20261212.md#can-t1-save-human-time).
Show two missing reports initially. Once complete, include setup, failures
and recovery in active minutes per successful delivery. Show 5 minutes
for T1 and 2 for manual alongside completion counts and interventions.
Withhold the ratio for incomplete batches or zero completions. Retrying a
save must leave every total unchanged.

### 3. Spend simulation time according to the question

For a new frozen G1 checkpoint, ask first whether one required case already
rules it out. In the archive, all 15 failing candidates fell on the first
stand trial. A diagnostic could return that replay immediately. Passing one
case never establishes overall success. Keep the full suite for research,
comparison and every positive conclusion. Verify each new model at load
time so the next operator can reuse its evidence.

**Exit check.** Run the diagnostic alongside a complete evaluation on the
next independently selected checkpoints. Include a case that passes the
first trial and fails later. Compare decisions, actual elapsed time and
lost diagnostic information. Keep the full evaluation if it is already
cheap or if the missing traces would trigger a rerun.

### What to defer

Use the existing [Feather procedure](../../examples/t1-console/README.md#save-a-bench-check-in-a-robobook)
on a named board before adding more simulated controls. Preserve the
[failed E1 hold](../E1_POSITION_HOLD_TRIAL_20261123.md) as a case for an
operator handoff. Ask a second operator to distinguish the successful
shadow from the failed physical attempt and identify the missing handback
receipt. Measure correct decisions and time to the supporting record.
Neither investigation requires a new dashboard or an automatic physical retry.

## Delivery plan

| Phase | Change | Exit check |
|---|---|---|
| 1 · Execution | Share one evidence interpretation across reports and expose open attempts in the existing cockpit. | Missing feedback cannot be hidden by a newer task. Reload and reads cause no execution. |
| 2 · Feather | Compare the same board and separate device identity, control coverage and panel observations. | Check two boards, neutral-only input, partial coverage and missing or conflicting panel evidence. |
| 3 · T1 | Evaluate object state independently and save observed work in the current RoboBook on request. | Identical grip inputs can succeed or miss. Interruptions retain recovery work. Reopen observations without duplicating rows. |
| 4 · G1 | Navigate to useful replay intervals and resolve comparison conditions independently. | Cover failed, completed and passing trials, incomplete metadata and held-out overlap. Preserve recorded scores. |
| 5 · Integration | Check the production cockpit, desktop host and documentation. | Exercise reload, language and target changes, small screens and empty or partial evidence. Record test scope and remaining physical checks. |

Keep each change independently reviewable. Reuse the current platform,
authority and evidence paths. Limit hardening to inputs or failures that
could change the displayed conclusion, lose observations or cause an
unintended action.

## Verification

All five software phases were implemented and checked on 12 December 2026.
The selected packages passed 243 native MoonBit tests and 91 MoonBit tests
on the JS target. All 170 JavaScript tests passed with the native and G1
integrations enabled. The remaining bench and operator studies are listed below.

| Phase | Evidence | Remaining limit |
|---|---|---|
| 1 | [Native report regressions](../../src/host_api/task_execution_report_test.mbt) remove or replace evidence, reverse ID ordering, check tied and unknown times, and reopen earlier attempts after success. [Cockpit tests](../../ui/rabbita-cockpit/main/operator_evidence_wbtest.mbt) check source, refresh order, runtime identity and attempt count. | A malformed snapshot produces an explicit report error. Missing evidence cannot be reconstructed by the reader. |
| 2 | [Native checks](../../src/console_check/coverage_wbtest.mbt) and [cockpit tests](../../ui/rabbita-cockpit/console-checks.test.mjs) cover control travel, release, two boards and panel discrepancies. The missing-port CLI run exited 1 with zero samples. | No connected Feather was available. A real VID/PID, handshake, input sweep and timed OLED or TFT observation still need the board. |
| 3 | [Object checks](../../src/t1_console_sim/job_wbtest.mbt) use the same closing input with the object at 0 and 250 µm. The interrupted case keeps its recovery flag. [Saved attempts](../../src/host_api/job_observations_test.mbt) survive duplicate submissions and reject conflicts. | The tabletop fixture uses a ±100 µm capture window and 200 µm lift. Payload dynamics and physical job success remain unmeasured. |
| 4 | [Recorded G1 integration](../../ui/rabbita-cockpit/reference-registry.integration.test.mjs) checked all 486 pairs, including 318 early failures. The six studies resolve the scene, joint map, clips, simulator, clock, scoring and nine training IDs. | Every pair lacks an independent body digest and remains provisional. No policy was trained or qualified. |
| 5 | The [read-only browser journey](../../scripts/verify_operator.mjs) checked the production E1 example and the macOS package's seeded book. It saw 50 and 6 geometry instances respectively, zero writes, zero off-origin requests and zero page errors. | Chrome exercised the bundled host and UI. Operator diagnosis speed and error rate require human observation. |

In a separate disposable book at 390 px, adding a manual non-start created a
draft. Explicit save sent one POST to `/api/moonrobo/job-observations`. A
reload and language switch preserved the entry. In the G1 registry the
trajectory-origin trial inspector opened on the final interval, jumped to
the exact first difference and returned to the interval. The completed
`pose-offset` case at the 20 s origin showed four exceeded limits.

For the browser and JS integrations use the [existing fixture setup](../qualification/OPERATOR_WORKFLOW_20261212.md#reproduce)
with the six archived studies. The native checks for this phase were run
with the following package selection.

```sh
moon test --target native src/core src/bridge_execution src/resident \
  src/moondata_learning src/host_api src/desktop_host src/t1_console_sim \
  src/console_check src/t1_console_usb cmd/t1_console_bench src/desktop_bundle \
  src/robot_console_sim src/product_status src/gateway src/cockpit src/runtime
(cd ui/rabbita-cockpit && moon test --target js main)
```

## Original design decisions

### 1. Keep every unresolved command visible

**Why first.** In a disposable E1 book the loop check reported verified
physical feedback while the executions API counted zero verified attempts.
A task captured at 1000 ms also displaced one at 2000 ms because the older
task's name sorted last. The overall loop stayed blocked.

Use one read-only interpretation of each attempt across Operate, History and
System. Start with the [execution report](../../src/host_api/task_execution_report.mbt).
Show the recorded decision, whether its evidence can be checked now and which
receipt or observation is missing. Link each positive claim to the exact
record that supports it. Preserve separate proof sessions under their own IDs.

| Operator question | Rule for the proposed view |
|---|---|
| What happened most recently? | Order known capture times numerically within a comparable clock. Use a stable ID for ties and label unknown times separately. |
| What still needs review? | List every open attempt for the selected robot. Match the receipt, bridge request and feedback. Keep records with unresolved identity visible for inspection. |
| Can I act now? | Identify the source explicitly as sample, recording or live. Combine reports only for a matching robot, bridge and observation period. Surface stale or conflicting evidence. The native gate checks every request. |

Reuse [feedback identity checks](../../src/host_api/task_execution_feedback.mbt)
and [adapter reconciliation](../../src/adapter_runtime/runtime.mbt) where the
attempt is linked. Reading a page must never invoke reconciliation, resend a
command, restore approval or resume motion.

**First regression.** Remove the supporting feedback from a previously verified
fixture. Reopen it after a later, independently verified task. The earlier
attempt must remain unconfirmed, with a direct link to the missing evidence.
Reverse the task names, test tied and unknown times, then reload. Expect zero
unintended requests and no positive claim based only on cached flags.

### 2. Make a Feather check answer exactly what worked

The [bench path](../../examples/t1-console/README.md#save-a-bench-check-in-a-robobook)
already records immutable captures. Use them to answer three questions per
handset. In the original build, a newer board B could cause a configuration
warning on A.

- **Was this the intended device?** Compare the native host's observed USB
  identity and handshake with the declared assembly. Compare older captures
  only against the same board. Keep missing identity explicit.
- **Which controls worked?** Derive a checklist from recorded events for that
  revision. Show neutral, travel in each direction and return for each axis,
  plus press and release for applicable buttons. A neutral-only stream
  demonstrates a link. Leave unexercised controls open.
- **What did the operator actually see?** Pair the indication sent at a poll
  with an independent observation at that poll. R1 has OLED, R2 has TFT and
  R01 has no Feather panel. T1B2 alone cannot distinguish R2 from R01.

**First regression.** Save A1, then B2, then A2. Only A2 should prompt a
firmware recheck on A1. Replay neutral-only input and a blank-panel observation.
Preserve both findings after reload. Real USB enumeration and visible pixels
still require the named physical board.

### 3. Make the T1 job capable of surprising us

In the original [tabletop fixture](../../src/t1_console_sim/job.mbt), the
missed-grasp case omitted the grip command. The success case checked a
simulated latch and cursor. One completion in three scripted paths describes
regression coverage. It cannot estimate how often a gripper picks up an object.

**Next product experiment.** Use the same recorded grip command twice in a
stationary simulation. Change only the object's starting pose. Observe object
pose, contact and support independently of the latch. One case should lift the
object and the other should close on empty space. Require evidence that the
object rests at the destination after release. Interrupt a third run while
holding the object and record the remaining recovery work. A missing object
observation leaves the result unknown. Keep the fast input tests.

This isolates one weak link in the [T1 engineering goal](../engineering/README.md)
before combining walking, stabilization and manipulation. For observed jobs,
allow an explicit save to the RoboBook so a reload preserves the
[workload entries](../../ui/rabbita-cockpit/evidence-review.js). Compare the
same object, route and finish condition with a manual baseline. Count every
scheduled attempt, including non-starts, active minutes through recovery and
interventions. Report each platform separately.

### 4. Spend less time finding useful G1 evidence

**For a fall**, try opening the last two seconds with the baseline, candidate
and reference synchronized. The exact numerical difference was on frame one
for 486 of 486 comparisons. A sustained body-error marker landed in the last
two seconds for 306 of 318 failures. Offer the earlier marker when relevant
and retain exact differences for debugging. **For a completed trial outside
limits**, lead with the failed metric. The marker missed 20 of 29 such trials
and appeared in one passing trial. Keep scoring unchanged.

**Before a longer run**, resolve baseline and candidate conditions independently
from their sealed reports and parent studies. The original [pairing code](../../ui/rabbita-cockpit/trial-review.js)
accepted equality when both rows omitted a field. Label that pair provisional
until the body, scene, joint map, reference, simulator, clock and scoring are
accounted for. Ask the operator only for missing information. Check held-out
IDs against the full training set. Reuse unchanged evidence by digest.

**First comparison.** On separate recordings, alternate the existing replay
and the proposed view. Measure time to identify the failed condition and
wrong diagnoses, including a passing run with a marker. Keep the simpler
view if the extra marker gives no benefit. A changed scene or unknown
baseline must remain visible without launching a training job.

## What to keep and what to remove

Keep one cockpit, the [existing authority path](../PRODUCT_CONTRACT.md),
RoboBook identities, MoonData artifacts and specialist tools. Remove repeated
metadata entry, filename ordering as a clock, and manual cross-checks between
pages. An agent can collect linked evidence, point out contradictions and
draft the smallest offline test. The operator owns the decision to proceed.

Judge the next release by whether a second operator can reopen a failed
attempt, identify what remains unknown and choose the correct next check.
Measure time, incorrect claims and unintended requests separately. The last
two must stay at zero. Click counts alone cannot show that the diagnosis
improved.
