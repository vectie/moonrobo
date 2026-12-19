///|
fn opening() -> Array[Double] {
  let q = Array::makei(23, i => i.to_double() / 1000.0)
  q[1] = -0.09
  q[12] = 0.03
  q
}

///|
test "hold uses a snapshot, roll starts after settling, completion needs feedback and release" {
  let q = opening()
  let owner = @core.Session::begin(0L, q, settle_ms=100L, band_rad=0.001)
  q[1] -= 0.02
  q[12] += 0.01
  q[20] += 0.0005
  guard owner.tick(60L, q) is Reference(hold) else { fail("missing hold") }
  assert_eq(hold, opening())
  hold[3] = 1.0
  ignore(owner.tick(120L, q))
  assert_true(owner.phase() is Hold)
  guard owner.tick(160L, q) is Reference(start) else { fail("missing start") }
  assert_true(owner.phase() is ReturnRoll)
  assert_eq(start[1], q[1])
  assert_eq(start[12], q[12])
  guard owner.tick(5160L, q) is Reference(mid) else { fail("missing middle") }
  for i, angle in opening() {
    assert_eq(mid[i], if i == 1 || i == 12 { q[i] * 0.5 } else { angle })
  }
  guard owner.tick(10160L, q) is Reference(end) else { fail("missing end") }
  assert_eq(end[1], 0.0)
  assert_eq(end[12], 0.0)
  assert_true(owner.phase() is Confirm)
  assert_true(owner.tick(10300L, q) is Reference(_))
  assert_true(owner.tick(10500L, end) is Reference(_))
  assert_true(owner.tick(10599L, end) is Reference(_))
  assert_true(owner.tick(10600L, end) is Release(Completed))
  assert_true(owner.phase() is Releasing)
  assert_true(owner.released() is Finished(Completed))
  assert_true(owner.phase() is Released)
  assert_true(owner.tick(10620L, q) is Finished(Completed))
}

///|
test "a moving leg postpones the return, stop ends references in either phase" {
  for during_hold in [true, false] {
    let q = opening()
    let owner = @core.Session::begin(0L, q, settle_ms=100L, band_rad=0.001)
    for i in 1..<=4 {
      q[9] += 0.003
      ignore(owner.tick(i.to_int64() * 50L, q))
      assert_true(owner.phase() is Hold)
    }
    if !during_hold {
      ignore(owner.tick(300L, q))
      assert_true(owner.phase() is ReturnRoll)
    }
    assert_true(owner.stop() is Release(Stopped))
    assert_true(owner.tick(320L, q) is Release(Stopped))
    assert_true(owner.released() is Finished(Stopped))
    assert_true(owner.stop() is Finished(Stopped))
  }
}

///|
test "old or incomplete feedback releases the bench instead of continuing the path" {
  for incomplete in [true, false] {
    let q = opening()
    let owner = @core.Session::begin(5L, q, settle_ms=100L, band_rad=0.001)
    let outcome = if incomplete {
      owner.tick(20L, q[:22])
    } else {
      owner.tick(5L, q)
    }
    assert_true(outcome is Release(FeedbackLost))
    assert_true(owner.released() is Finished(FeedbackLost))
  }
}
