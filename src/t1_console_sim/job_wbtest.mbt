///|
test "all scheduled jobs stay in the denominator and disconnect without motion or grip change" {
  let jobs = pick_carry_place()
  assert_eq(jobs.length(), 3)
  assert_eq(jobs.filter(j => j.completed).length(), 1)
  assert_true(jobs.all(j => j.stopped))
  assert_eq(jobs[0].observations.last().unwrap().x_um, 1000)
  assert_false(jobs[0].observations.last().unwrap().gripped)
  assert_eq(jobs[1].failure_stage, "pick")
  assert_eq(jobs[1].observations.last().unwrap().x_um, 0)
  assert_eq(jobs[2].failure_stage, "carry")
  assert_true(jobs[2].observations[4].status is Paused)
  assert_true(jobs[2].observations.last().unwrap().gripped)
  assert_eq(jobs[2].observations.last().unwrap().x_um, 500)
  for job in jobs {
    assert_eq(replay(ToJson::to_json(job.inputs).stringify()), job.observations)
  }
}

///|
test "contact depends on initial object pose and closure edge only" {
  let inside = simulate_job("same command", 100)
  let outside = simulate_job("same command", 101)
  assert_true(inside.completed)
  assert_eq(inside.object_trace.last().unwrap().x_um, 1100)
  assert_eq(outside.failure_stage, "pick")
  let closed = outside.observations[2]
  let on_table = outside.object_trace[2]
  // A closed hand crossing the object later must not capture it.
  assert_eq(on_table.step({ ..closed, x_um: 101, dx_um: 101, }, true), on_table)
}

///|
test "an intact hand trace cannot conceal missing, displaced or unsupported object evidence" {
  let job = simulate_job("complete", 0)
  let score = fn() {
    assess_job(job.scenario, job.inputs, job.observations, job.object_trace)
  }
  let last = job.object_trace.length() - 1
  let placed = job.object_trace[last]
  job.object_trace[last] = { ..placed, x_um: 1500, }
  assert_eq(score().failure_stage, "place")
  job.object_trace[last] = { ..placed, supported: false, }
  assert_eq(score().failure_stage, "place")
  assert_true(score().recovery_required)
  job.object_trace[last] = placed
  job.object_trace[last - 1] = { ..placed, x_um: 950, }
  assert_eq(score().failure_stage, "stop")
  job.object_trace.pop() |> ignore
  let missing = score()
  assert_eq(missing.failure_stage, "unknown")
  assert_false(missing.completed)
  assert_false(missing.stopped)
  assert_true(missing.recovery_required)
}
