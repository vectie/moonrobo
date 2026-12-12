# What MoonRobo should improve next

12 December 2026 · Product review after the [operator workflow](../OPERATOR_WORKFLOW.md)
shipped · [Reproductions and measurements](../qualification/MOONROBO_EVIDENCE_20261212.md)

**Start with one question. Did this robot achieve the intended result on this
attempt, and what evidence would change that answer?** An operator returning
tomorrow should be able to answer it from the same cockpit, even if the robot
is disconnected and another job ran overnight.

The [original review](OPERATOR_WORKFLOW_REVIEW.md) prioritized navigation.
The [shipped checks](../qualification/OPERATOR_WORKFLOW_20261212.md) brought
console inspection to two clicks and zero application switches. We still
depend on a person to notice when different reports refer to different
attempts. Fix that first. The sections below preserve the baseline and
the reasoning for each change.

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

## 1. Keep every unresolved command visible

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

## 2. Make a Feather check answer exactly what worked

The [bench path](../../examples/t1-console/README.md#save-a-bench-check-in-a-robobook)
already records immutable captures. Use them to answer three questions per
handset. Today a newer board B can cause a configuration warning on A.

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

## 3. Make the T1 job capable of surprising us

In the [current fixture](../../src/t1_console_sim/job.mbt), the missed-grasp
case omits the grip command. The success case checks a simulated latch and
cursor. One completion in three scripted paths describes regression coverage.
It cannot estimate how often a gripper picks up an object.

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

## 4. Spend less time finding useful G1 evidence

**For a fall**, try opening the last two seconds with the baseline, candidate
and reference synchronized. The exact numerical difference was on frame one
for 486 of 486 comparisons. A sustained body-error marker landed in the last
two seconds for 306 of 318 failures. Offer the earlier marker when relevant
and retain exact differences for debugging. **For a completed trial outside
limits**, lead with the failed metric. The marker missed 20 of 29 such trials
and appeared in one passing trial. Keep scoring unchanged.

**Before a longer run**, resolve baseline and candidate conditions independently
from their sealed reports and parent studies. The [current pairing code](../../ui/rabbita-cockpit/trial-review.js)
accepts equality when both rows omit a field. Label that pair provisional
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
