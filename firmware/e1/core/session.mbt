///|
/// One task on the software bench. Only the board adapter can report
/// that it released the session.
#derive(Debug, Eq)
pub(all) enum Phase {
  Hold
  ReturnRoll
  Confirm
  Releasing
  Released
}

///|
pub using @body {type Outcome, type Output}

///|
/// The E1 roll task keeps its historical interface. Session timing, feedback
/// and release are shared with the two-body LookAtHand simulator.
pub struct Session {
  priv inner : @body.Session
}

///|
pub fn Session::begin(
  now_ms : Int64,
  q : ArrayView[Double],
  settle_ms~ : Int64,
  band_rad~ : Double,
) -> Session raise {
  guard q.length() == @pose.JOINT_COUNT else {
    fail("expected 23 E1 positions")
  }
  let e1 = @body.e1()
  let left = e1.index("left_shoulder_roll").unwrap()
  let right = e1.index("right_shoulder_roll").unwrap()
  let inner = @body.Session::begin(now_ms, q, settle_ms~, band_rad~, prepare=(
    start,
    settled,
  ) => {
    start[left] = settled[left]
    start[right] = settled[right]
    let path = @pose.ShoulderReturn::new(start)
    { duration_ms: @pose.SHOULDER_RETURN_MS, at_ms: ms => path.at_ms(ms), }
  })
  { inner, }
}

///|
pub fn Session::phase(self : Session) -> Phase {
  match self.inner.phase() {
    Hold => Hold
    Track => ReturnRoll
    Confirm => Confirm
    Releasing => Releasing
    Released => Released
  }
}

///|
pub fn Session::stop(self : Session) -> Output {
  self.inner.stop()
}

///|
pub fn Session::released(self : Session) -> Output raise {
  self.inner.released()
}

///|
pub fn Session::tick(
  self : Session,
  now_ms : Int64,
  measured : ArrayView[Double],
) -> Output raise {
  self.inner.tick(now_ms, measured)
}
