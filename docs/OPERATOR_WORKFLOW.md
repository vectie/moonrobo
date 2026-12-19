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
    Bookmark[Local view reference] -->|book and robot| View
    View -->|check saved plan or trial| Host
    View -->|inspect| Checks[System]
    View -->|past attempt| History[Tasks]
    View -->|offline| Sim[Robot / Simulator]
    Bench[Native bench] -->|capture| Data[MoonData]
    Bench -->|receipt and panel observation| Book
    Book -->|read only| Sim
    Data -->|recorded trials| Review[Data]
    Review -->|save plan, then observed work| Book
    Review -->|handoff and next test| Operator[Operator]
    History --> Operator
    Operator -->|explicit reviewed request| Gate[Existing authority and execution gates]
    Gate -->|bounded authorized effect| Bridge[Device bridge]
    Bridge -->|feedback| Health
```

**Operate** shows the current restriction and one primary next action.
The robot selector stays visible as you move between workspaces. On a
phone the five workspace buttons sit at the bottom. **Overview** keeps
the source and next decision together. **Command** opens the model,
parameters and review steps. Duration is in milliseconds. Check the
selected bridge for X and yaw units.

Choose **Review attempt** to see its receipt and feedback together.
For several possible matches, compare the task, time and receipt before
opening one. **Back** returns to the originating view and search. An
interrupted read keeps known open attempts visible until the same book
can be checked again. A later success on a different task cannot settle
those attempts.

When there is no more urgent review, **Continue comparison** or
**Reopen experiment** can return you to saved work. This browser stores
a reference for the current book and robot. On return the cockpit checks
the record again. Missing records link back to the appropriate list.
Opening a view cannot restore approval, send a command or submit a draft.
The reference is local to this browser profile and host address.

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

In **Tasks → History**, search by task, receipt or snapshot. Open attempts
stay prominent even after a later success. History initially shows ten
closed attempts. **Show more attempts** reveals the next ten. Search covers
the entire report. Check **Unknown capture time** for undated failures.
They cannot displace a known latest capture.

In **System → Readiness**, start with the first failed check. Choose
**Inspect connection** for a missing bridge, or follow the action for
the reported check. Select an open receipt to inspect its feedback and
bridge request. Expand **Source files** for paths. Missing or mismatched feedback
can change the assessment since execution. If a read fails, refresh and
inspect the records. Reading a receipt never replays the command.

Use **Refresh** to see records added by another session. In a sample or
recorded workspace the five-second timer checks runtime health only.
A live workspace also checks the supervisor, readiness and executions.
Each group finishes before the timer requests it again.

The producer labels sample, recorded and live telemetry explicitly. A legacy
snapshot with no source cannot establish live readiness. The cockpit ignores
late reports from earlier refreshes and checks the book, robot, bridge,
runtime endpoint and execution count before presenting live control.

## What did the E1 see at this pose?

In **Robot → Simulator → Noetix E1 · D455 and measured pose**, the D455
image, the selected joint and the MoonRend model share one frame number.
Use **Pause** or drag the time slider to inspect a frame. Pick a joint by
name to see its measured angle. **Play** uses the recorded timestamps.
**Go live** returns to the newest frame. When capture has stopped, use
**Latest frame** or **Replay**. Opening this view starts no hardware.

**Camera age at receipt** covers the trip from the camera timestamp to the
Mac. **Pose − camera** is positive when the selected sample follows the
picture. A gap label marks missing data. When no sample is close enough,
the picture stays visible and the pose and angle clear. The model uses
measured orientation and a fixed base position. The camera looks outward.
This view cannot establish a camera-to-robot transform or physical clearance.

For **Waiting for D455 frames**, point the desktop host at a
[recording directory](../cmd/neck_camera/README.md#paired-e1-observations)
and check that its first frame has been published. The same directory
supports observation and later replay.

For a [registered RGB-D capture](../cmd/neck_camera/README.md#record-registered-depth),
choose **Inspect depth** to freeze the pair. Click the image or use the
arrow keys. Shift moves one pixel at a time. XYZ is in millimetres from
the color camera, with X right, Y down and Z forward. Z measures depth
along the optical axis. A blank pixel has no range. Try another spot
inside the object. **Close depth** restores the measured view.

## How do I preview a reach from a measured frame?

In **D455 and measured pose**, choose **Preview motion** on a paired frame
and leave **Rehearsal** on **Reach**.
This pauses playback. The grid replaces the photo with a virtual target
plane 350 mm forward of the base. The 3D view shows a copy of the pose.
The measured joint readout stays on the original observation.

1. Pick the left or right arm. Click a point on the grid, or focus it
   and use the arrow keys. Hold Shift for single-pixel steps.
2. Scrub the path slider from the measured start through the reach and
   back. Blue follows the forearm tip. Orange marks the target. Check
   the distance at reach and the smallest forearm-to-plane gap along
   the sampled path. Other obstacles, the hand and contact are unmodelled.
3. **Discard preview**, seek, play or return to live to restore the
   recorded pose. An unpaired frame or a gap disables the preview.

**Use aligned depth for this frame** accepts a [local calibrated JSON file](qualification/E1_SHADOW_REACH_20261218.md#aligned-depth-input).
To preview a point on the photograph, import the [surveyed transform
and depth](../cmd/neck_camera/README.md#fit-a-stationary-camera) for the
frozen frame. XYZ then uses the E1 base frame. Missing depth clears
the proposal. All previews stay in the browser.

## How do I see the hand from the E1's point of view?

In **Robot → Simulator → Noetix E1 · D455 and measured pose**, choose a
paired frame. Select **Preview motion → Look at hand** and choose an arm.
The left pane switches from the photograph to **Simulated D455 view**.
The right pane shows the same simulated pose from outside. The blue dot
marks the modeled fingertip. The pixel readout estimates the hand center
between wrist and tip. A dash means the center is outside the virtual image.

**Time to raise hand** defaults to 15 seconds. Choose 2 seconds for a
short preview. Both use the selected frame as the starting pose, hold the
other 19 joint targets fixed and take the same time to lower the arm.
The preview opens midway through the one-second pause at the top.
Select **Play from start** to watch the full lift. **Discard preview** restores the
original D455 frame. The measured joint readout stays tied to that frame.
The simulation uses an estimated camera mount and has no motor output.
See [the E1 test and remaining physical steps](qualification/E1_LOOK_AT_HAND_20261219.md).

## How do I rehearse an elbow fold or a push?

Open **Robot → Simulator → Noetix E1 · D455 and measured pose**.
Choose a paired frame and select **Preview motion**. The camera and
measured angle stay on that frame while the 3D simulation runs.

- **Elbow flexion · 5°** uses the supported left-elbow reference. The
  right side mirrors that curve for simulation. If the measured baseline
  or the fold exceeds a joint limit, choose another frame or arm. In the
  December 18 room capture, choose the right arm.
- **Push a block** puts a virtual block on a level guide. Try a
  **Block start** of 350, 400 and 500 mm. Compare first touch, release,
  net movement and final X after the arm withdraws. The orange block
  belongs to the model. Its position is independent of the photograph.

**Play from start** runs the entire simulation. Drag its slider to pause
on a specific sample. **Stop simulation** resets the simulated arm and
object. **Discard preview** or a change of camera frame removes the
simulation. These controls have no connection to the physical stop.
See the [measured and simulated results](qualification/E1_MOTION_REHEARSAL.md).

## Can the E1 arm reach a point from a different pose?

Select a Noetix E1 workspace and expand **Robot → Simulator → Noetix E1 ·
Replay and reach rehearsal**. This loads the bundled 50 Hz simulated lift
on demand. The console below still has its own independent offline target.

1. Select **Left arm** and **Peak elbow bend**. The sample reaches frame
   433 at 8.66 s. Choose **Mark tip** to pin the displayed forearm point
   in recording coordinates. Drag the scene to inspect it from another angle.
2. Move the timeline back ten frames to 423. Use the arrow keys for one
   frame at a time. **Fit arm** adjusts only the five joints on the
   selected side. Check the remaining distance, including when the marked
   point is unreachable. Try adjusting **Waist yaw** or an arm joint with
   the slider. The blue point follows the preview. Orange marks the target.
3. **Discard edits** restores this sample. Play or seek also clears the
   pose edits. A mark stays fixed across frames until you clear it or
   switch arm or recording. Closing the panel discards the session.

For recorded observations choose a local
[`moonrobo.e1-actor-policy-replay.v1` JSON file](../scripts/prepare_e1_actor_policy_replay.mbtx).
The pose comes from the measured input, with a fixed display base. The
separate elbow values are the raw prediction and the constrained, unsent
candidate. **Use sample lift** returns to the simulated recording.

**Local video** accepts a browser-playable file. A positive offset delays
the first picture, so +500 ms at 9.52 s shows video time 9.02 s. Outside
the clip the picture disappears. Selecting another recording removes the
pairing. Files remain local. Check an identifiable event in both sources
before drawing conclusions about timing.

This is a [kinematic rehearsal](project/E1_OBSERVATION_AND_REACH.md).
The model has no gripper. Endpoint distance does not establish clearance,
balance, contact, payload capacity or safe physical motion.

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
experiments. A shared link opens its requested experiment directly.
Returning through Overview restores the recorded candidate, trial and
cursor after their identifiers and evidence have been checked. A 3D clip
has its own paused position. A bundled archive is a separate example. Filter for unqualified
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

For a saved actor, the [native frozen checkpoint diagnostic](G1_REFERENCE_PLATFORM.md#check-a-frozen-checkpoint)
can return the first failed replay. Run the full schedule when comparing
candidates or investigating multiple failures.

## How much work did the job take?

**Data → Library → T1** starts with saved coverage. Choose the missing
reference to fill in its conditions. Drafts survive inspection in other
workspaces. Save or discard them before switching robots. If another
operator has reported all jobs, Overview offers **View completed comparison**.

Expand **Offline tabletop simulation** to run three independent examples. The
same closing command lifts an object within reach and closes on empty space
for the offset object. Check the object position, lift and final support.
The interrupted case stops while the gripper still holds the load, so
recovery remains necessary. The model uses simple geometry. The three
scenarios test behavior and provide no physical success-rate estimate.

1. Before starting, choose **Entry → Plan a comparison**. Name the plan
   and enter the common object, route and finish condition. List unique
   references separated by commas for each source you intend to compare.
   Leave unused sources blank. Choose **Add plan**, then **Save plan to RoboBook**.
2. Select a planned reference under **Entry** to fill in its conditions
   and source. Enter the outcome, interventions and all active minutes,
   including setup and recovery. Use **Did not start** only when you know
   that happened. Unreported jobs remain under **Missing reports**.
3. Choose **Add attempt** for each result, then **Save attempts to RoboBook**.
   **Undo last entry** affects drafts only. After an interrupted save,
   use **Refresh attempts** to check the active book. Identical retries
   leave totals unchanged. Conflicts cannot overwrite saved records in
   `runs/job-observations/`.

The plan shows completions against scheduled jobs. Once every job has a
report, **Minutes per completion** divides each source's total active minutes
by its successful deliveries. A dash means the plan is incomplete or the
source has no completions. For example, one success, a failed carry and
a non-start taking five minutes in total cost five minutes per delivery.

Use **Unplanned observation** for work outside a plan. Existing observations
count toward recorded attempts only. Simulation remains separate. **Save
handoff** exports the comparison, observations and traces. Operator entries
never serve as execution receipts.

## Verification

See the [phase plan and verification](project/MOONROBO_NEXT_DECISIONS.md),
[original baseline](qualification/READ_ONLY_COCKPIT_20261212.md) and
[earlier results](qualification/OPERATOR_WORKFLOW_20261212.md).
