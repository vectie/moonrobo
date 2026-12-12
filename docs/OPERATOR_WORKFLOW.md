# From an operator question to a recorded decision

Start in the [MoonRobo cockpit](../README.mbt.md#open-moonrobo). The browser and
desktop window use the same five workspaces. A useful session can end with
a reason to stop. The [product contract](PRODUCT_CONTRACT.md) still governs
every physical request.

## What can this robot do now?

```mermaid
flowchart LR
    Book[RoboBook and selected robot] --> Host[Native host]
    Health[Bridge and runtime reports] --> Host
    Host -->|snapshot, readiness, proofs| View[Operate]
    View -->|inspect| Checks[System]
    View -->|past attempt| History[Tasks]
    View -->|offline| Sim[Robot / Simulator]
    Bench[Native bench] -->|capture| Data[MoonData]
    Bench -->|receipt and panel observation| Book
    Book -->|read only| Sim
    Data -->|recorded trials| Review[Data]
    Review -->|handoff and next test| Operator[Operator]
    History --> Operator
    Operator -->|explicit reviewed request| Gate[Existing authority and execution gates]
    Gate -->|bounded authorized effect| Bridge[Device bridge]
    Bridge -->|feedback| Health
```

**Operate** shows the current restriction and one primary next action.
The example host supplies a mock frame. Even a zero telemetry age and a
working bridge executable cannot establish live control. A missing bridge
makes offline simulation useful. Verify the installation in **System**.
Partial capability and gateway percentages measure different work. Neither
one grants authority.

**Tasks** preserves the original conversation. A saved reply belongs to its
recorded stage and time. A zero timestamp is unknown. For unconfirmed
execution, use **History** to find the existing task and snapshot. The
operator must reconcile the receipt with feedback before any retry. A
refresh only reads status. A changed stage requires another explicit
decision. Editing a motion invalidates preceding command evidence.

**Known reporting issue.** Check the exact task ID, receipt and feedback
before relying on a result. The latest label can select an older task and
the loop summary can count saved flags when feedback is unavailable.
Treat conflicting results as unresolved. See the [two-task reproduction](qualification/MOONROBO_EVIDENCE_20261212.md#two-host-reports-disagree-about-one-attempt).

## Does the handheld work?

In **Robot → Simulator**, check both the selected workspace and offline
target. Changing a simulation target leaves the workspace untouched. Expand
**Check console** to run the bundled T1B2 replay and load saved records.
The two simulated steps finish at 920 µm. The expected watchdog timeout and
rejection of a repeated nonce are independent assertions. **Save comparison**
exports the frames, negative input, expected result and actual observations.

Use the [bench procedure](../examples/t1-console/README.md#save-a-bench-check-in-a-robobook)
for real inventory, input and panel checks. Older records show differences
against the newest inventory in the book. Check that the board IDs match
before interpreting a firmware change. Firmware and MoonLink references
are declared by the operator. Recheck after any change. A closed input
session does not establish that every control was exercised, a pixel was
rendered, or the robot moved. The browser never opens USB.

## What failed and what should we retest?

For the workspace robot, open **Data → Library**. The archived E1 comparison
uses the [receive-only record](evidence/e1-position-hold-shadow-20261123.json)
and [physical trial](evidence/e1-position-hold-trial-20261123.json). The
15-second shadow passed. The separate one-second physical attempt stopped
after 94.853 ms of transmission. The handoff groups these under the open
leg-drift issue, with input hashes, owner and condition for reconsideration.
It rechecks the recorded summaries, without recreating the physical trial.

For **Unitree G1**, choose a research RoboBook containing registered
experiments. A bundled archive is a separate example. Filter for unqualified
candidates and open an experiment in **Results**. Select a candidate, then
use **Inspect first failure** to see its endpoint. **First difference** jumps
to the earliest shared timestamp where a measured channel differs by more
than 1e-9. This identifies a sample to inspect, without establishing the
cause. Missing samples stay missing and the planned reference can outlast
the physics run. A mismatched baseline is excluded. The [registry](LEARNING_EXPERIMENT_REGISTRY.md)
and [3D replay](EXPERIMENT_3D_REPLAY.md) remain the source for recorded work.

Before a long run, expand the evaluation plan. Use a real short evaluation
of the frozen checkpoint. Record the task, simulator version, clock rate,
scoring rule, baseline identifier, body, scene, joint-map and reference
SHA-256 digests. Supply reference sample IDs, disjoint held-out cases and
a stopping rule. Fill the baseline context independently. Recheck the plan
and export the comparison with its checkpoint, physics references, paired
samples, limits, discrepancies and decision. The check uses the reviewed
trial and operator declarations. It never trains, schedules, certifies
generalization or reclassifies a provider's earlier result. Missing evidence
keeps the decision open. A changed body, reference or clock requires new
measurements. Retain the failed trial and original requested horizon.

## How much work did the job take?

**Data → Library → T1** runs three independent logical pick, carry and place
attempts in the existing input simulator. One completes. A missed grasp
stops before carrying. Interruption freezes the simulated grip midway.
All three must disconnect without further displacement or grip change.
The fixture tests sequencing, with no contact dynamics or physical payload.

Record observed comparison attempts individually, including jobs that never
started. Count setup and recovery in active minutes. Give each a unique
reference. Separate rows keep manual, simpler-platform, physical T1 and
simulation totals distinct. A dash means unmeasured. Export the handoff
before reloading. The file includes the input events, observed endpoints,
expected cases and workload. The cockpit does not upload these observations.

## Verification

See the [original baseline](qualification/READ_ONLY_COCKPIT_20261212.md) and
[follow-up results](qualification/OPERATOR_WORKFLOW_20261212.md). The
[proposal](project/OPERATOR_WORKFLOW_REVIEW.md) describes longer-term goals,
including cross-session issue management and measured human time savings.
