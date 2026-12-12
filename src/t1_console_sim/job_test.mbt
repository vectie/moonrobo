///|
test "the same closed hand lifts a reachable load and misses an offset load" {
  let jobs = @t1_console_sim.pick_carry_place()
  let placed = jobs[0]
  let missed = jobs[1]
  for step in 0..<3 {
    assert_eq(placed.inputs[step], missed.inputs[step])
    assert_eq(placed.observations[step], missed.observations[step])
  }
  assert_true(missed.observations[2].gripped)
  assert_true(
    missed.object_trace.all(o => {
      o.supported && !o.contact && o.x_um == 250 && o.z_um == 0
    }),
  )
  assert_true(placed.object_trace[2].contact)
  assert_false(placed.object_trace[2].supported)
  assert_true(placed.object_trace[2].z_um > 0)
  let end = placed.object_trace.last().unwrap()
  assert_true(
    end.supported && !end.contact && end.x_um == 1000 && end.z_um == 0,
  )
  assert_false(placed.recovery_required)
  let interrupted = jobs[2]
  assert_true(interrupted.stopped)
  assert_true(interrupted.recovery_required)
  let held = interrupted.object_trace.last().unwrap()
  assert_true(
    held.contact && !held.supported && held.x_um == 500 && held.z_um > 0,
  )
  assert_eq(held, interrupted.object_trace[3])
}
