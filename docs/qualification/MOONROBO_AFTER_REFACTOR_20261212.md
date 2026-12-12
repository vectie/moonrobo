# What can MoonRobo decide with less work?

12 December 2026 · Software at `2f2917fc` · [Priorities](../project/MOONROBO_NEXT_DECISIONS.md#next-decisions)

The previous [five phases](../project/MOONROBO_NEXT_DECISIONS.md#verification)
passed 504 targeted tests and the production browser checks. This follow-up
asks what work an operator or experiment still repeats. It uses synthetic
execution records, synthetic workload observations and existing G1 simulation
reports. No hardware, training or new physics run was involved.

## Which attempt failed?

The [native report](../../src/host_api/task_execution_report.mbt) returns all
attempts. The [cockpit parser](../../ui/rabbita-cockpit/main/execution_history.mbt)
keeps the latest and the unresolved ones. That answers “what still needs
reconciliation?” An operator investigating yesterday's known failure needs
another answer.

In offline Chrome, inject the following response rows into the existing
[read-only browser check](../../scripts/verify_operator.mjs). Include a
different receipt per row. Inspect the text of `.execution-history` under
**Tasks → History**, including its closed disclosures.

| Task | Attempt | Captured ms | Result | Receipt present in execution cards |
|---|---|---:|---|---|
| A | 1 | 1000 | Verified | No |
| A | 2 | 2000 | Failed | No |
| A | 3 | 3000 | Outcome unconfirmed | Yes |
| B | 4 | 4000 | Verified | Yes |

Set `latest` to attempt 4 and `unresolved` only on attempt 3. Then return only
attempt 2 with time `"0"`, no latest and an empty `latest_snapshot_id`. The
second case produced an empty execution section. Both cases made zero writes.
This check concerns execution cards. Separate message and run ledgers exist.

### When a slow read never appears

I used the built cockpit in Chrome with a local `main.exe cockpit examples/noetix-e1`
snapshot and three synthetic rows. The first was unresolved, the second failed
and the latest was verified. I held each executions reply until the next
five-second poll requested it again. Other API reads returned fixture errors.
I answered the fifth request immediately and kept all data unchanged.

Through poll four the execution cards stayed empty and History kept checking.
After the fast response, the first and latest receipts appeared. The failed
receipt was absent. There were no writes or page errors. This isolates a
timing case in the UI. Each [report refresh](../../ui/rabbita-cockpit/main/evidence_refresh.mbt)
advances the revision and the [reply handler](../../ui/rabbita-cockpit/main/model.mbt)
drops older replies. An unchanged selection can discard every slow response.
A real workspace change still needs to invalidate previous requests.

### Cost of reopening a book

The [five-second timer](../../ui/rabbita-cockpit/main/model.mbt) requests
health, log, validation, session, loops and turns. A
[report refresh](../../ui/rabbita-cockpit/main/evidence_refresh.mbt)
adds supervisor, readiness, live readiness, executions, loop proof, proof
sessions, live closure and live exercises after a snapshot has loaded.

| Synthetic closed attempts | Execution response bytes | Sum of 14 response bodies |
|---:|---:|---:|
| 0 | 122 | 193,258 |
| 2 | 4,357 | 200,004 |
| 100 | 143,813 | 339,466 |
| 1,000 | 1,424,514 | 1,620,170 |

These are direct reads of each route once on a disposable E1 book with the
native debug host. Body sizes depend on path length and saved history. The
table measures payload, excluding HTTP overhead. It does not establish how
many polls a browser completes. On this busy machine the 1,000-row browser
run timed out waiting for the latest card after 100 seconds. A follow-up
30-second snapshot request also timed out. The cause remains unisolated.

To reproduce, use the [temporary E1 copy](READ_ONLY_COCKPIT_20261212.md#scope-and-reproduction)
and the [snapshot fields](../../src/core/evidence.mbt) from the
[earlier fixture](MOONROBO_EVIDENCE_20261212.md#two-host-reports-disagree-about-one-attempt).
In the copy only, create `runs/task-executions/<snapshot_id>.json` files.
Use row A's empty paths and false flags with receipt status `Failed` and
bridge status `Rejected`. Number tasks `job-0000` through `job-0999`, times
1000 through 1999 ms as decimal strings, snapshot IDs
`task-execution-<task>-<time>`, receipt IDs `receipt-<task>` and bridge
requests `fixture-<task>`. Check the execution count and zero unresolved
rows at each size before summing the GET response bodies.

## Can T1 save human time?

The [observation format](../../src/host_api/job_observations.mbt) contains
results. The [summary](../../ui/rabbita-cockpit/evidence-review.js) increments
`scheduled` once for each row it receives. A missing row has no representation.

In a synthetic comparison, plan three deliveries each for manual and physical
T1. Use the same cup, route and upright finish. Enter three manual successes
of two active minutes each and one T1 success of one minute. Then enter a T1
carry failure and a non-start, each taking two minutes and one intervention.

| Rows available | Displayed completed / scheduled | Active minutes | Interventions | Minutes per completion if the plan is complete |
|---|---:|---:|---:|---:|
| Manual | 3 / 3 | 6 | 0 | 2 |
| T1 before the last two reports | 1 / 1 | 1 | 0 | Unknown |
| T1 after both reports | 1 / 3 | 5 | 2 | 5 |

The final column is calculated here. MoonRobo does not claim savings.
These invented observations illustrate how lower total minutes can coincide
with greater effort per delivery. They say nothing about real T1 performance.

## How soon was a G1 decision possible?

For the [known-reference criterion](../../providers/motion_learning/full_body_reference.py)
every required trial must pass. A single failure settles that question
for one frozen candidate. A successful first trial leaves it open.

I checked the hashes of 18 candidate physics reports from six registered
studies and rescored all 486 recorded trials with the
[cockpit function](../../ui/rabbita-cockpit/learning-experiments.js).
All 15 candidates that missed the criterion fell in the first recorded
`stand` trial at origin zero. The three feedforward initialization candidates
passed all 27 trials each.

| Retrospective reading order | Trials through decision | Recorded simulated seconds included |
|---|---:|---:|
| Read every candidate trial | 486 | 5,260.92 |
| Stop at the first failure in recorded order | 96 | 1,746.20 |
| Try shortest requested remainders first, keeping ties stable | 108 | 1,830.70 |

The middle row uses 15 failures and 3 × 27 full checks. Shorter trials first
delayed two rejections. The figures exclude baseline work, training and
startup. They are neither wall-clock measurements nor predicted GPU savings.
The six studies share nine known motions. These observations cannot predict
performance on unseen motions.

Keep the [fixed-budget study](../G1_REFERENCE_REPLAY_ANCHOR.md) intact.
It prohibits early stopping. An optional diagnostic on a frozen checkpoint
could return a failure and its replay immediately. Mark remaining trials
unevaluated. Continue full collection for comparisons, training data, failure
distributions or any claim of passing. Reuse a completed trial only if the
inputs, scoring and independently recorded model identities match.

### Repeat the calculation

Run from the repository root with the [research RoboBook](../G1_REFERENCE_PLATFORM.md#reproduce).
The script reads the registered blobs directly. It never invokes a trainer.

```sh
node --input-type=module <<'JS'
import fs from 'node:fs'
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { learningTrialQuality } from './ui/rabbita-cockpit/learning-experiments.js'

const root = 'target/learning/experiment-book/moondata/'
const studies = ['anchor-replay', 'recent-replay', 'reset-origin', 'trajectory-origin',
  'joint-initialization', 'feedforward-initialization']
const policies = []
for (const study of studies) {
  const file = root + 'sources/learning-reference-' + study + '.json'
  const refs = JSON.parse(fs.readFileSync(file)).source_refs
  const traces = refs.filter(r => r.kind === 'learning-physics-trace')
  assert.equal(traces.length, 3)
  for (const ref of traces) {
    const bytes = fs.readFileSync(root + ref.uri.slice('moondata://'.length))
    assert.equal('sha256:' + createHash('sha256').update(bytes).digest('hex'), ref.checksum)
    const report = JSON.parse(bytes)
    const { trials, quality } = report.candidate
    assert.equal(quality.coverage_complete, true)
    assert.equal(trials.length, 27)
    const rows = trials.map(t => ({ ...t, pass: learningTrialQuality(report, t).passed }))
    assert.equal(rows.every(t => t.pass), quality.quality_passed)
    console.log(study, quality.quality_passed, rows[0].case_id, rows[0].reference_start_step, rows[0].failed)
    policies.push(rows)
  }
}
for (const mode of ['full', 'recorded', 'shortest']) {
  let n = 0, seconds = 0
  for (const policy of policies) {
    const rows = policy.slice()
    if (mode === 'shortest') rows.sort((a, b) => a.requested_seconds - b.requested_seconds)
    for (const t of rows) {
      n++
      seconds += t.simulated_seconds
      if (mode !== 'full' && !t.pass) break
    }
  }
  console.log(mode, n, seconds.toFixed(2))
}
JS
```

### What can be recovered from the model files?

The six entries share a reference manifest beginning `8b310f2a`. The
[reference producer](../../providers/motion_learning/full_body_reference_study.py)
records the scene digest and a declared revision. The pinned scene includes
`g1_mjx.xml` with 35 mesh references. The body XML at the declared revision
and the local file agreed. Changing just `mass="3.813"` to `mass="12.345"`
in memory changed the body digest prefix from `7bf99a48` to `fde7fd6f`.
The parent scene bytes and joint names stayed identical.

The [pairing code](../../ui/rabbita-cockpit/trial-review.js) already separated
equal, changed and absent body digests in a synthetic comparison. Record the
body and referenced assets at the simulator load boundary for each new run.
The source tree identifies the intended model. It cannot establish the bytes
loaded by an old process. All 486 archived pair comparisons remain provisional.
