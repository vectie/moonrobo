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
    Review -->|explicit save of observed work| Book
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

**History** and **System → Readiness** show unresolved attempts separately
from the latest known capture. Expand **Evidence references** for the receipt,
bridge request and file paths. An older unresolved attempt remains visible
when a later one succeeds. With missing or mismatched feedback, the current
assessment can differ from what was recorded at execution. Unknown times
do not compete for latest. A failed read calls for a refresh and inspection
of the underlying records. It never triggers an automatic retry.

The producer labels sample, recorded and live telemetry explicitly. A legacy
snapshot with no source cannot establish live readiness. The cockpit ignores
late reports from earlier refreshes and checks the book, robot, bridge,
runtime endpoint and execution count before presenting live control.

## Does the handheld work?

In **Robot → Simulator**, check both the selected workspace and offline
target. Changing a simulation target leaves the workspace untouched. Expand
**Check console** to run the bundled T1B2 replay and load saved records.
The two simulated steps finish at 920 µm. The expected watchdog timeout and
rejection of a repeated nonce are independent assertions. **Save comparison**
exports the frames, negative input, expected result and actual observations.

Use the [bench procedure](../examples/t1-console/README.md#save-a-bench-check-in-a-robobook)
for real inventory, input and panel checks. Configuration changes compare
captures of the same board. Review the declared build, host USB descriptors
and board handshake separately. Expand **Control coverage** for travel and
return on each axis and press and release on each button. A neutral stream
can leave every control untested. Pause ends the session and has its own
check. Only an independent observation can confirm the panel at a given
poll. R1 uses OLED, R2 uses TFT and R01 has no Feather panel. The browser
never opens USB.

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
use **Inspect first failure**. A failed trial opens at the start of its
last two recorded seconds. **Earlier tracking error** appears when five
consecutive samples exceed 5 cm of body error before that window. Use the
fifth sample as a bookmark only. A completed trial outside limits displays
the failed metrics and thresholds. **First difference** jumps
to the earliest shared timestamp where a measured channel differs by more
than 1e-9. This identifies a sample to inspect, without establishing the
cause. Missing samples stay missing and the planned reference can outlast
the physics run. A mismatched baseline is excluded. The [registry](LEARNING_EXPERIMENT_REGISTRY.md)
and [3D replay](EXPERIMENT_3D_REPLAY.md) remain the source for recorded work.

Before a long run, expand the evaluation plan. Use a real short evaluation
of the frozen checkpoint. Inspect **Saved conditions** for the independently
resolved baseline and candidate. The worksheet asks for missing values.
A provisional comparison can still be replayed. A verified reference
manifest and scene do not establish a body digest. Fill the missing values
from the respective sources. Supply held-out IDs disjoint from recorded
training, evaluated and declared reference samples and give a stopping rule.
Edits are scoped to the selected trial and its evidence for this session.
Recheck the plan and export the comparison with its checkpoint, physics references, paired
samples, limits, discrepancies and decision. The check uses the reviewed
trial and operator declarations. It never trains, schedules, certifies
generalization or reclassifies a provider's earlier result. Missing evidence
keeps the decision open. A changed body, reference or clock requires new
measurements. Retain the failed trial and original requested horizon.

## How much work did the job take?

**Data → Library → T1** runs three independent tabletop simulations. The
same closing command lifts an object within reach and closes on empty space
for the offset object. Check the object position, lift and final support.
The interrupted case stops while the gripper still holds the load, so
recovery remains necessary. The model uses simple geometry. The three
scenarios test behavior and provide no physical success-rate estimate.

Record observed comparison attempts individually, including jobs that never
started. Count setup and recovery in active minutes. Give each a unique
reference. Use identical object, route and finish descriptions to compare
manual, simpler-platform and physical T1 attempts under the same conditions.
Simulation stays separate. A dash means unmeasured.

**Add attempt** stages a local draft. **Undo last entry** affects drafts
only. **Save attempts to RoboBook** writes observed rows to
`runs/job-observations/` in the active book. **Refresh attempts** reopens
them. A matching retry is idempotent. Conflicting references are rejected
without replacing prior observations. After an interrupted save, refresh
to check for a matching record. **Save handoff** exports observations,
simulation traces and the workload comparison. Operator entries never
serve as execution receipts.

## Verification

See the [phase plan and verification](project/MOONROBO_NEXT_DECISIONS.md),
[original baseline](qualification/READ_ONLY_COCKPIT_20261212.md) and
[earlier results](qualification/OPERATOR_WORKFLOW_20261212.md).
