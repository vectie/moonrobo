# Return to the selected robot

**MoonRobo cockpit · Designed 12 December 2026 · Implemented 13 December 2026**

See [the implemented screens and verification results](../qualification/COCKPIT_RETURN_20261213.md)
and the [operator guide](../OPERATOR_WORKFLOW.md). The sketches below
record the design intent. The proposed operator study remains open.

Open **Operate** on the work that needs attention. An operator returning
tomorrow should see the selected robot, the source of the evidence, what
happened and the next safe step together. Keep the same entry point for
desktop and browser. Give the phone the same decisions in a shorter layout.

**Build the interrupted attempt first.** This one case tests whether
navigation, status, history and recovery agree. It also works with the
robot disconnected.

## What the original flow made difficult

The review used the built cockpit in Chrome with the checkout at `bcb0c030`.
It used a disposable E1 book and the [four-attempt fixture](../../scripts/verify_operator.mjs)
with writes blocked.
The open attempt belongs to an earlier task. A different task succeeded
later. There were no writes or page errors. The measurements cover layout.
Operator performance still needs a usability test.

| Observed | Proposed change |
|---|---|
| [Operate at 1280 × 720](../qualification/cockpit-ux/operate-1280.png) truncates the robot name. “Review attempt” appears alongside a highlighted Connect step, a large model and an unavailable motion form. | Put the full identity and the unresolved outcome first. Show the command sequence only in the command editor. |
| “Review attempt” opens all four results. Even after expanding the references, the receipt starts at y=738 on [desktop](../qualification/cockpit-ux/receipt-1280.png) and y=969 on a [390 × 844 phone](../qualification/cockpit-ux/receipt-390.png). | Open the matching receipt with feedback status in view. Leave search available for wider investigation. |
| System → Readiness spans 4,209 px at 1360 × 890 on this example. Pass counts, tool counts and API paths compete with failed checks. | Show the blocking reason, supporting observation and reachable check together. Group passed checks and raw reports below. |
| In the [Chinese T1 view](../qualification/cockpit-ux/t1-390.png) the entry selector starts at y=926, after two simulation tables. | Lead with missing observations and the entry action. Give offline examples their own disclosure. |

## The first screen

The sketches show the intended hierarchy using the synthetic example.
The workspace identifies E1. The example receipt lacks a confirmed robot
identity, so the two facts stay separate.

### Laptop · 1280 × 720

```text
MoonRobo    Noetix E1 Lab 01 ▾     Sample · Read only    Refresh    Emergency Stop
────────────────────────────────────────────────────────────────────────────────
Operate  │  1 attempt needs review
Robot    │  The recorded command has no confirmed outcome.
Tasks    │
Data     │  Task       example-attempt                  Receipt     receipt-1
System   │  Snapshot   open-1                           Feedback    Unconfirmed
         │  Robot on record    Unknown
         │
         │  [ Review attempt ]     All attempts (4)
         │
         │  Recent work                                    View history
         │  independent          Verified                  receipt-latest
         │  example-attempt      Failed                    receipt-failed
         │
         │  Telemetry       Activity       Robot preview
```

Use a narrow, labelled left navigation on laptops. Give the work area the
remaining width. Keep the identity bar and the existing emergency action
in stable positions. **Review attempt** opens the same record in Tasks →
History, with the receipt, bridge request, feedback assessment and reason
visible together. Put raw paths under **Source files**. Back restores the
previous selection, scroll and keyboard focus.

When the operator selects **Prepare a command**, the model and editor
become the main content. Keep offline preview available where supported.
Show the actual command stage, duration in milliseconds and the existing
review steps here. X and yaw follow the selected bridge. The current
snapshot supplies no unit metadata for these axes. Keep any restriction
beside the action it affects.

### Phone · 390 × 844

```text
Noetix E1 Lab 01 ▾       Emergency Stop
Sample · Read only              Refresh
──────────────────────────────────────
1 attempt needs review
example-attempt
Receipt     receipt-1
Feedback    Unconfirmed
Robot on record    Unknown

[ Review attempt                    ]
  All attempts (4)

Recent work
independent · Verified

Operate   Robot   Tasks   Data   System
```

Use a single reading column. A detail replaces the list and has a visible
Back action. Keep the identity and stop action clear of the keyboard.
Allow long names to wrap. Keep a distinguishing identifier visible when
names share a prefix. Preserve the full, copyable value in details.

Use the existing MoonVis icons, themes and focus treatment. Replace nested
rounded panels with headings, aligned rows and fine dividers. Reserve one
filled button for the next step. Use amber with an explicit review label.
Keep emergency and consequential actions visually distinct. Use tabular
figures for durations and monospace for identifiers. Verify 44 px touch
targets, keyboard order, visible focus, 200% zoom and both interface languages.

## What opens when

**A normal return.** Yesterday an operator reviewed a T1 comparison with
two unreported jobs. Today they open the same book. If the plan still
exists, show **Continue comparison · 2 reports missing** with the current
count. Open the plan at its missing jobs. If a colleague finished it
overnight, show **View completed comparison**. If the operator has an
unresolved execution, lead with that review and keep the plan under
Recent work.

**A first visit.** With no saved view or unresolved attempt, show the
best available step for the current source. For the E1 sample, name the
target before the switch, for example **Open Vectie T1 simulator**.
Keep the workspace identity visible after the simulator opens.

The next step comes from [existing operator guidance](../../ui/rabbita-cockpit/main/operator_guidance.mbt).
Use one presentation of it across the header, Operate and System. Keep
the native authority checks and the [product contract](../PRODUCT_CONTRACT.md).
An interrupted read or unresolved outcome takes priority over resuming
a saved view. Otherwise a valid saved view can be the main action.

| Current evidence | Lead with | Next interaction |
|---|---|---|
| Loading, failed or incomplete read | What is being checked or could not be verified. Keep known unresolved records visible. | Wait during a read. Offer Refresh after failure. Never infer an empty history. |
| One unresolved attempt | Task, receipt and missing or conflicting feedback | Review that exact attempt. If its identity is ambiguous, show the matching candidates. |
| Several unresolved attempts | Count and compact rows with task, time, outcome and receipt | Choose one to inspect. A later success never hides another open case. |
| Sample workspace or missing bridge | Source, physical restriction and named simulation target | Open simulator. Keep Check connection secondary. |
| Recorded G1 work | Recorded source and selected experiment or trial | Reopen that result. If the registry is empty, explain how to load one and label the archived example separately. |
| Stale live data or a failed readiness check | The affected signal and its last known time, if available | Refresh evidence or inspect the specific failed check. |
| Current checks permit preparation | The selected task or a blank command editor | Continue to the existing review step. Approval and execution remain separate explicit actions. |
| Verified completion | Result and supporting receipt | Inspect the result or deliberately begin new work. |

**Resume means reopen.** Store only a view reference on this device, scoped
to the RoboBook and selected robot. Revalidate it on return. A missing
record gets
an explanation and a way back to the list. Never substitute the newest
record. Never restore authority, resubmit work or replay a target. An
explicit experiment link still opens the requested experiment. A pending
review stays discoverable without redirecting the operator mid-task.
The initial focus can land on a heading or a review link. Never place it on
Approve or Execute.

## Give each workspace one job

| Workspace | Primary job | Simplification |
|---|---|---|
| Operate | Decide what to do now | One current outcome and one next step. Move the five-stage strip into command preparation. Keep Activity and Telemetry as local views. |
| Robot | Inspect, edit or simulate | Keep Model, Edit, Design and Trials. In Simulator, name the offline target beside the workspace robot. Keep Check console within two actions from the sample entry. |
| Tasks | Follow work from request to outcome | Keep Chat, Review, History and Observe. Group by task with distinct attempts. Label saved replies by time. Separate messages from execution receipts. |
| Data | Compare results | T1 opens on plan coverage, missing jobs and explicit save. G1 keeps the selected experiment, trial and replay time through inspection. Separate recorded, simulated and physical results. |
| System | Explain a restriction | Open the relevant check directly. Keep Connection and Readiness. Rename the nested System section to Technical details. Retain raw reports for diagnosis. |

Keep the existing routes and deep links. Share one attempt detail between
Operate, Tasks and System. Avoid a new dashboard, additional polling or a
second history store. Load the 3D preview when the task needs it. Keep an
operator's draft intact during inspection and make unsaved changes visible
before a book switch.

## Delivery plan and acceptance criteria

The five phases use the same browser and desktop entry point. The shared
navigation landed in phase 2. The T1 and G1 view references landed with
their respective readers in phase 4 so each could be checked against its
own records. Phase 5 covered automated software checks. The operator study
below is the remaining measure of human performance.

| Phase | Deliverable | Exit check |
|---|---|---|
| 1 · Recover one attempt | Prototype the interrupted case in [Operate](../../ui/rabbita-cockpit/main/operator_flow.mbt) and [History](../../ui/rabbita-cockpit/main/execution_history.mbt). Reuse exact snapshot selection. | From the four-row fixture, one action shows `receipt-1` and feedback status with no scrolling at 1280 × 720 and 390 × 844. Multiple and ambiguous matches require selection. Zero writes. |
| 2 · Rework the shell | Adapt the [shared header](../../ui/rabbita-cockpit/main/shell.mbt), navigation and command editor. Bind the last view to the book and robot. | Switch books during a delayed response. No stale record, permission or command reappears. Verify long names, stop visibility, keyboard return and phone layout. |
| 3 · Simplify diagnostics and tasks | Connect restrictions to failed checks and group messages, attempts and source files. | Find an undated failure, distinguish saved approval from current permission and return to the same row. Keep all 1,000 records searchable. |
| 4 · Finish the specialist journeys | Separate offline targets, T1 observations and G1 replay from command preparation. | Reach Check console in two actions. Find two missing reports in the six-job fixture. Reopen the first failed G1 replay without losing trial context. |
| 5 · Verify before rollout | Repeat the [existing checks](../qualification/MOONROBO_AFTER_REFACTOR_20261212.md#follow-up-verification) in browser and packaged desktop, in both themes and languages. | Compare correct decisions, wrong-record openings and time to the receipt. Preserve idle request counts and explicit saves. Record hardware checks separately. |

**Proposed usability test.** Give five operators the original and proposed
flows in alternating order with different equivalent fixtures. Ask them to
name the robot and evidence source, find the unresolved receipt after a
later success, and explain whether they would retry. Record first action,
elapsed time and errors. Aim for all five to identify the correct receipt
without attempting a retry and a median under ten seconds. A wrong-robot
choice sends the design back for revision. These targets await observation.
