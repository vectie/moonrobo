# Checking what MoonRobo can prove

12 December 2026 · Source at `96e51ec6` · [Earlier operator checks](OPERATOR_WORKFLOW_20261212.md)

These checks used the existing local native debug host, the cockpit's JavaScript
functions and recorded simulations. The host received only GET requests.
There was no device session, physical execution, firmware change or training run.

This is the pre-refactor baseline. See [the follow-up checks](../project/MOONROBO_NEXT_DECISIONS.md#verification)
for current behavior. The two reporting discrepancies below are regression cases.

## Two host reports disagree about one attempt

Use the [disposable example and loopback host](READ_ONLY_COCKPIT_20261212.md#scope-and-reproduction).
Confirm `/__moonrobo_health` reports read-only. Start with an empty
`runs/task-executions` and no proof sessions. In the **temporary copy only**,
add the two synthetic [snapshot](../../src/core/evidence.mbt) files one at a
time, then remove the second. Query `/api/moonrobo/executions` and
`/api/moonrobo/loop-proof` after each change.

| Snapshots present | Latest returned | Status of latest | Executions verified | Loop check `physical-feedback-verified` |
|---|---|---|---:|---|
| None | Empty | — | 0 | false |
| a at 2000 ms | a | `bridge-accepted` | 0 | false |
| a at 2000 ms and z at 1000 ms | z | `outcome-unconfirmed` | 0 | **true** |
| a alone again | a | `bridge-accepted` | 0 | false |

The overall loop stayed unready. The test models a snapshot whose supporting
files are unavailable. It demonstrates a reporting inconsistency. It supplies
no evidence of a physical command or an authorization bypass.

<details>
<summary>Exact synthetic inputs</summary>

Use `snapshot_id` plus `.json` as the filename. For both records, use empty
strings for all path fields and `telemetry_frame_id`, `"0"` for
`telemetry_captured_at_ms`, `Executed` for `receipt_status`, `Accepted` for
`bridge_status` and `demo` for `command_capability`. No feedback or receipt
file exists. The three flags are `runtime_health_persisted`,
`physical_feedback_verified` and `command_outcome_verified`.

| Field | a | z |
|---|---|---|
| `snapshot_id` | `task-execution-a-2000` | `task-execution-z-1000` |
| `task_id` | `a` | `z` |
| `captured_at_ms` | `"2000"` | `"1000"` |
| `receipt_id` | `receipt-a` | `receipt-z` |
| `bridge_request_id` | `fixture-a` | `fixture-z` |
| `runtime_status` | `unknown` | `healthy` |
| `physical_feedback_status` | `unknown` | `matched` |
| `command_outcome_status` | `unconfirmed` | `verified` |
| All three flags | false | true |

</details>

Three separate decisions explain the result.

1. The [writer](../../src/host_api/task.mbt) puts the task ID before the
   timestamp. The [reader](../../src/runtime/robobook_runtime.mbt) sorts
   filenames. The [executions report](../../src/host_api/task_execution_report.mbt)
   takes the last one. The earlier z wins over a.
2. The [loop report](../../src/host_api/platform_loop_proof.mbt) counts saved
   verification flags. The executions report rechecks outcome evidence. For z
   it returns a positive snapshot message alongside a missing-feedback message.
3. The [cockpit parser](../../ui/rabbita-cockpit/main/commands.mbt) keeps the
   latest status and counts. The [guidance](../../ui/rabbita-cockpit/main/operator_guidance.mbt)
   recognizes `bridge-accepted` but omits `outcome-unconfirmed` from its
   reconciliation warning. This last observation comes from source inspection.

## Two handsets in the same book

I called [consoleEvidence](../../ui/rabbita-cockpit/console-checks.js) on
newest-first synthetic rows with the oldest selected. Each represented an R2
on the same host, declared present with one sample and terminal state
`closed`. No panel observations were supplied.

| Records, newest first | Reported changes for A on firmware 1 |
|---|---|
| A1 | None |
| B2, A1 | `board_id`, `firmware` |
| A2, B2, A1 | `firmware` |

The comparison uses the first record in the book. Only the last case supplies
evidence of a firmware difference on A. All cases reported samples recorded
and the panel unverified. A single sample gives no coverage of individual
controls. The [native recorder](../../src/console_check/records.mbt) keeps raw
events and ties each panel observation to its own check and poll.

## Where to start reviewing a G1 trial

I used six registered experiments, three training seeds each and 27 trials per
seed. Each group uses nine known clips with three reference origins. Baselines
vary by study and can be reused. These 486 candidate rows are correlated.
See the [initialization](../G1_REFERENCE_PLATFORM.md),
[origin](../G1_REFERENCE_LEARNING_PLATFORM.md) and
[replay](../G1_REFERENCE_REPLAY_PLATFORM.md) studies for their scope.

The cockpit's [First difference](../../ui/rabbita-cockpit/trial-review.js)
returned candidate index **0 on all 486 pairs**, including all 139 passing
trials. Root height is the first channel checked and differed by more than
`1e-9` on that frame every time. This is a valid numerical difference.
It gives the operator the same starting frame for every outcome.

I tried a different question on the recorded candidate alone. When does
`body_position_error_m` first stay above 0.05 m for five consecutive samples?
Mark the fifth sample. All candidate samples were spaced 20 ms apart.
Each cell gives **marked / total**. The two completed columns use the
[existing per-trial limits](../../ui/rabbita-cockpit/learning-experiments.js).

| Experiment after `reference-` | Failed early | Completed outside limits | Passed |
|---|---:|---:|---:|
| reset-origin | 81 / 81 | — | — |
| trajectory-origin | 78 / 78 | 1 / 1 | 1 / 2 |
| recent-replay | 67 / 67 | 1 / 9 | 0 / 5 |
| anchor-replay | 52 / 52 | 5 / 17 | 0 / 12 |
| joint-initialization | 40 / 40 | 2 / 2 | 0 / 39 |
| feedforward-initialization | — | — | 0 / 81 |
| **Total** | **318 / 318** | **9 / 29** | **1 / 139** |

For the 318 failures the median interval from marker to recorded end was
**1.01 s** (range 0.92–28.38 s). The final two seconds contained 306 markers.
The passing exception was `trajectory-origin`, seed 2, `pose-offset-low-friction`,
reference start step 1000, marked at 9.60 s of 10 s. A run of instantaneous
errors and a full-trial RMSE measure different things. The marker also missed
20 completed trials outside limits. Use it only to navigate. This analysis
establishes neither cause nor predictive accuracy on new motions.

The seven fields in the probe below were absent on **both rows** of every
pair. The comparator accepts two missing values as equal. The parent reports
can still carry study and reference digests, sampling intervals and scoring
limits. Row alignment alone cannot establish identical evaluation conditions.

<details>
<summary>Repeat with the existing research RoboBook</summary>

Use the [native host and built UI](OPERATOR_WORKFLOW_20261212.md#reproduce)
from the repository root. The book must already contain the six studies.
In another terminal run the second block with the printed loopback origin.

```sh
_build/native/debug/build/vectie/moonrobo/cmd/main/main.exe serve \
  "$PWD/target/learning/experiment-book" "$PWD/ui/rabbita-cockpit/dist" \
  127.0.0.1 5300 127.0.0.1 1
```

Each group prints the frame-zero count, missing-field count and pairs of
`[total, marked]`. The final lines summarize failed trials.

```sh
cd ui/rabbita-cockpit
MOONROBO_REFERENCE_HOST=http://127.0.0.1:5300 node --input-type=module <<'NODE'
import { pairLearningTrial, firstDifference } from './trial-review.js'
import { inspectLearningPhysics, learningTrialQuality } from './learning-experiments.js'

const fields = ['body_sha256', 'scene_sha256', 'joints_sha256', 'reference_sha256',
  'simulator_version', 'clock_hz', 'scoring']
const leads = []
for (const name of ['reset-origin', 'trajectory-origin', 'recent-replay', 'anchor-replay',
    'joint-initialization', 'feedforward-initialization']) {
  const id = 'reference-' + name
  const counts = { failed: [0, 0], miss: [0, 0], pass: [0, 0] }
  let first = 0, unknown = 0
  for (const seed of [0, 1, 2]) {
    const url = process.env.MOONROBO_REFERENCE_HOST +
      '/api/moondata/learning-experiments/' + id + '/physics/' + seed
    const response = await fetch(url)
    if (!response.ok) throw new Error(id + ' ' + response.status)
    const { report } = inspectLearningPhysics(await response.json(), id, seed)
    for (const [i, trial] of report.candidate.trials.entries()) {
      const pair = pairLearningTrial(report, i)
      const diff = firstDifference(pair)
      const quality = learningTrialQuality(report, trial)
      if (!pair.baseline || !quality) throw new Error('Missing pair or limits')
      if (diff?.index === 0 && diff.channel === 'root_height_m') first++
      if (fields.every(k => trial[k] == null && pair.baseline[k] == null)) unknown++
      const frames = trial.replay
      if (frames.some((f, j) => !Number.isFinite(f.body_position_error_m) ||
        (j && Math.abs(f.time_s - frames[j-1].time_s - 0.02) > 1e-9))) throw new Error('Check sampling')
      let streak = 0
      const marker = frames.find(f => {
        streak = f.body_position_error_m > 0.05 ? streak + 1 : 0
        return streak === 5
      })
      const group = trial.failed ? 'failed' : quality.passed ? 'pass' : 'miss'
      counts[group][0]++
      if (marker) {
        counts[group][1]++
        if (trial.failed) leads.push(frames.at(-1).time_s - marker.time_s)
        if (quality.passed) console.log('Passing example', id, seed, trial.case_id,
          trial.reference_start_step, marker.time_s, frames.at(-1).time_s)
      }
    }
  }
  console.log(id, first, unknown, counts)
}
leads.sort((a, b) => a - b)
const mid = Math.floor(leads.length / 2)
console.log(leads.length, leads[0], (leads[mid-1] + leads[mid])/2, leads.at(-1))
console.log('Failed marked in final second', leads.filter(x => x<=1+1e-9).length, 'in final two seconds', leads.filter(x=>x<=2+1e-9).length)
NODE
```

</details>
