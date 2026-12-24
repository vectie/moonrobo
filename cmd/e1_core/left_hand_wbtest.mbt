///|
fn left_rig() -> @hand.SdkRig raise {
  @hand.SdkRig::load(
    @fs.read_file_to_string("ui/rabbita-cockpit/public/e1/assets/scene.xml"),
  )
}

///|
fn opening_arm() -> Array[Double] {
  let q = default_pose()
  q[3] = 0.00019073486328125
  q[8] = 0.167
  q[19] = 0.181
  q[22] = -0.014
  q
}

///|
test "one ownership interval returns all three outliers before the slow reach" {
  let q = opening_arm()
  let before = q.copy()
  let report = left_hand_bench(left_rig(), q)
  assert_eq(q, before)
  assert_true(
    report
    is {
      "physical_output": False,
      "lift_start_ms": 11020,
      "boundary": [{ "slot": 1, .. }, { "slot": 3, .. }, { "slot": 12, .. }],
      "returned_to_ready": True,
      "software_released": True,
      "projected_dwell_samples": 50,
      "elapsed_ms": 42520,
      ..
    },
  )
  let ready = @pose.left_arm_ready_rad(q)
  assert_true(
    left_hand_bench(left_rig(), ready)
    is { "boundary": [], "lift_start_ms": 1000, "elapsed_ms": 32500, .. },
  )
}

///|
test "in-range shoulders and elbow still return to zero before the lift" {
  let q = opening_arm()
  q[1] = 0.05
  q[3] = -0.18
  q[12] = -0.032
  let report = left_hand_bench(left_rig(), q)
  assert_true(
    report
    is {
      "boundary": [],
      "zero_return": [
        { "slot": 1, "to_deg": 0, .. },
        { "slot": 3, "to_deg": 0, .. },
        { "slot": 12, "to_deg": 0, .. },
      ],
      "lift_start_ms": 11020,
      "returned_to_ready": True,
      ..
    },
  )
}

///|
test "settled feedback starts the line and all other opening references stay fixed" {
  let q = opening_arm()
  let session = @control.left_hand_session(
    left_rig(),
    0L,
    q,
    settle_ms=100L,
    band_rad=0.0001,
  )
  let settled = q.copy()
  settled[1] -= 0.02
  settled[3] = -0.04
  settled[12] = -0.09
  settled[8] += 0.01
  guard session.tick(20L, settled) is Reference(hold) else { fail("hold") }
  assert_eq(hold, q)
  for i in 0..<=500 {
    guard session.tick(120L + 20L * i.to_int64(), settled) is Reference(target) else {
      fail("expected boundary reference")
    }
    for id, angle in target {
      if id is (1 | 3 | 12) {
        assert_true(
          (angle - settled[id] * (500 - i).to_double() / 500).abs() < 1.0e-12,
        )
      } else {
        assert_eq(angle, q[id])
      }
    }
  }
  assert_true(session.phase() is Confirm)
  let pending = @pose.left_arm_ready_rad(q)
  pending[3] = 0.00001
  for ms in [10140L, 10240L, 10340L] {
    assert_true(session.tick(ms, pending) is Reference(_))
    assert_true(session.phase() is Confirm)
  }
  assert_true(session.stop() is Release(Stopped))
  assert_true(session.tick(10500L, q) is Release(Stopped))
}

///|
test "stop or missing feedback during lift cannot continue the arm cycle" {
  let ready = @pose.left_arm_ready_rad(opening_arm())
  for stop in [true, false] {
    let session = @control.left_hand_session(
      left_rig(),
      0L,
      ready,
      settle_ms=100L,
      band_rad=0.0001,
    )
    for ms in [100L, 200L, 220L] {
      assert_true(session.tick(ms, ready) is Reference(_))
    }
    assert_true(session.phase() is Track)
    if stop {
      assert_true(session.stop() is Release(Stopped))
    } else {
      assert_true(session.tick(240L, ready[:22]) is Release(FeedbackLost))
    }
    assert_true(session.tick(260L, ready) is Release(_))
  }
}
