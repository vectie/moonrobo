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
