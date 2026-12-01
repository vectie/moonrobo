///|
test "both targets move in their own scene after fresh video and a neutral enable" {
  let sim = Session::new()
  assert_true(sim.frame(T1, 1, 1, 10, 10))
  assert_eq(sim.step(10, true, (0, 0, 0, 0), 0).status, Ready)
  assert_eq(sim.step(40, true, (0, 0, 0, 0), 2048).status, Enabled)
  let first = sim.step(70, true, (500, 700, 400, 300), 2048 | 32)
  assert_true(first.t1.y_mm > 0 && first.t1.pan_deg > 0 && first.t1.grip)
  assert_eq(first.e1.y_mm, 0)
  sim.select(E1)
  assert_false(sim.frame(T1, 1, 2, 71, 71))
  assert_false(sim.frame(E1, 1, 2, 71, 71))
  assert_true(sim.frame(E1, 2, 1, 72, 72))
  assert_eq(sim.step(80, true, (0, 750, 0, 0), 2048).status, ViewOnly)
  assert_eq(sim.step(100, true, (0, 0, 0, 0), 0).status, Ready)
  assert_eq(sim.step(120, true, (0, 0, 0, 0), 2048).status, Enabled)
  let second = sim.step(150, true, (500, 700, 400, -300), 2048)
  assert_true(
    second.e1.y_mm > 0 && second.e1.pan_deg > 0 && second.e1.tilt_deg < 0,
  )
  assert_eq(second.t1.y_mm, first.t1.y_mm)
  assert_eq(second.t1.pan_deg, first.t1.pan_deg)
  sim.select(T1)
  assert_true(sim.frame(T1, 3, 1, 160, 160))
  assert_eq(sim.step(160, true, (0, 0, 0, 0), 0).status, Ready)
  assert_eq(sim.step(180, true, (0, 0, 0, 0), 2048).status, Enabled)
  assert_true(sim.step(210, true, (500, 0, 0, 0), 2048).t1.grip)
}

///|
test "T1 reports its fixture watchdog and preserves its gripper through recovery" {
  let sim = Session::new()
  assert_true(sim.frame(T1, 1, 1, 10, 10))
  assert_eq(sim.step(10, true, (0, 0, 0, 0), 0).status, Ready)
  assert_eq(sim.step(40, true, (0, 0, 0, 0), 2048).status, Enabled)
  assert_true(sim.step(70, true, (0, 0, 0, 0), 2048 | 32).t1.grip)
  let timed_out = sim.step(170, true, (500, 0, 0, 0), 2048)
  assert_eq(timed_out.status, InputLost)
  assert_eq(timed_out.t1.x_mm, 0)
  assert_eq(sim.step(185, true, (0, 0, 0, 0), 2048).status, ViewOnly)
  assert_eq(sim.step(200, true, (0, 0, 0, 0), 0).status, Ready)
  assert_eq(sim.step(230, true, (0, 0, 0, 0), 2048).status, Enabled)
  let recovered = sim.step(260, true, (500, 0, 0, 0), 2048)
  assert_true(recovered.t1.x_mm > 0 && recovered.t1.grip)
  assert_false(sim.step(290, true, (0, 0, 0, 0), 2048 | 64).t1.grip)
}

///|
test "duplicate and stale video cannot extend a session or move a robot" {
  let sim = Session::new()
  sim.select(E1)
  assert_true(sim.frame(E1, 2, 1, 1, 2))
  assert_eq(sim.step(2, true, (0, 0, 0, 0), 0).status, Ready)
  assert_eq(sim.step(30, true, (0, 0, 0, 0), 2048).status, Enabled)
  assert_false(sim.frame(E1, 2, 1, 90, 90))
  assert_false(sim.frame(E1, 2, 2, 4, 505))
  assert_false(sim.frame(E1, 2, 2, 510, 505))
  let held = sim.step(505, true, (999, 999, 999, 999), 2048)
  assert_eq(held.status, VideoLost)
  assert_eq(held.e1.y_mm, 0)
  assert_true(sim.frame(E1, 2, 2, 510, 510))
  assert_eq(sim.step(515, true, (0, 0, 0, 0), 2048).status, ViewOnly)
  assert_eq(sim.step(530, true, (0, 0, 0, 0), 0).status, Ready)
}

///|
test "input dropout and disconnection inhibit both routes" {
  let sim = Session::new()
  assert_true(sim.frame(T1, 1, 1, 50, 50))
  assert_eq(sim.step(50, true, (0, 0, 0, 0), 0).status, Ready)
  assert_eq(sim.step(80, true, (0, 0, 0, 0), 2048).status, Enabled)
  assert_eq(sim.step(100, false, (1000, 1000, 0, 0), 2048).status, InputLost)
  assert_eq(sim.step(120, true, (0, 0, 0, 0), 2048).status, ViewOnly)
  assert_eq(sim.step(140, true, (0, 0, 0, 0), 0).status, Ready)
  assert_eq(sim.step(500, true, (0, 0, 0, 0), 0).status, InputLost)
  assert_eq(sim.observe(500).t1.y_mm, 0)
}
