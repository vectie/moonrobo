///|
/// One task on the software bench. Only the board adapter can report
/// that it released the session.
#derive(Debug, Eq)
pub(all) enum Phase {
  Hold
  Track
  Confirm
  Releasing
  Released
}

///|
#derive(Debug, Eq)
pub(all) enum Outcome {
  Completed
  Stopped
  FeedbackLost
}

///|
/// Positions here are model references in radians, with no transport,
/// mode, motor gains or torque fields.
pub(all) enum Output {
  Reference(Array[Double])
  Release(Outcome)
  Finished(Outcome)
}

///|
/// A finite joint reference in radians, sampled by elapsed time.
pub(all) struct Motion {
  duration_ms : Int64
  at_ms : (Int64) -> Array[Double]
}

///|
priv struct Window {
  since : Int64
  low : Array[Double]
  high : Array[Double]
}

///|
fn Window::new(now : Int64, q : ArrayView[Double]) -> Window {
  { since: now, low: q.to_owned(), high: q.to_owned(), }
}

///|
fn Window::accept(self : Window, q : ArrayView[Double], band : Double) -> Bool {
  for i, v in q {
    self.low[i] = self.low[i].min(v)
    self.high[i] = self.high[i].max(v)
    if self.high[i] - self.low[i] > band {
      return false
    }
  }
  true
}

///|
/// The host supplies a monotonic clock and one observation per tick.
/// No vendor SDK, device access or elapsed wall time is implicit here.
pub struct Session {
  priv opening : Hold
  priv settle_ms : Int64
  priv band : Double
  priv mut last : Int64
  priv mut window : Window?
  priv prepare : (Array[Double], Array[Double]) -> Motion raise
  priv mut after_confirm : ((Array[Double], Array[Double]) -> Motion? raise)?
  priv mut path : (Int64, Motion)?
  priv mut phase : Phase
  priv mut outcome : Outcome?
}

///|
fn valid(q : ArrayView[Double]) -> Bool {
  !q.is_empty() && q.all(x => x.is_finite())
}

///|
/// Freeze a measurement without starting a motion or choosing a controller.
/// A hold-only owner uses the same opening as a timed body session.
pub struct Hold {
  priv angles : Array[Double]
}

///|
/// Capture once, for example `let hold = @body_control.Hold::capture(q)`.
pub fn Hold::capture(q : ArrayView[Double]) -> Hold raise {
  guard valid(q) else { fail("expected finite opening positions") }
  { angles: q.to_owned(), }
}

///|
/// Each call to `hold.reference()` returns an independent copy.
pub fn Hold::reference(self : Hold) -> Array[Double] {
  self.angles.copy()
}

///|
/// Snapshot a software board at acquisition. The caller defines the
/// settling window and angular band for its model.
///
/// Prepare the path once, with copies of the opening and settled positions.
/// An optional second motion starts on the same clock after confirmation.
/// It receives the preceding endpoint and the actual settled positions.
/// Returning None keeps the endpoint held for another confirmation window.
pub fn Session::begin(
  now_ms : Int64,
  q : ArrayView[Double],
  prepare~ : (Array[Double], Array[Double]) -> Motion raise,
  after_confirm? : (Array[Double], Array[Double]) -> Motion? raise,
  settle_ms~ : Int64,
  band_rad~ : Double,
) -> Session raise {
  guard settle_ms > 0L && band_rad.is_finite() && band_rad > 0 else {
    fail("expected finite positions and a positive settling window and band")
  }
  {
    opening: Hold::capture(q),
    settle_ms,
    band: band_rad,
    last: now_ms,
    window: Some(Window::new(now_ms, q)),
    path: None,
    prepare,
    after_confirm,
    phase: Hold,
    outcome: None,
  }
}

///|
/// Read the phase without advancing the session, e.g. session.phase().
pub fn Session::phase(self : Session) -> Phase {
  self.phase
}

///|
fn Session::settled(
  self : Session,
  now_ms : Int64,
  measured : ArrayView[Double],
) -> Bool {
  if self.window is Some(w) && w.accept(measured, self.band) {
    return now_ms - w.since >= self.settle_ms
  }
  self.window = Some(Window::new(now_ms, measured))
  false
}

///|
fn Session::release(self : Session, cause : Outcome) -> Output {
  if self.outcome is None {
    self.phase = Releasing
    self.outcome = Some(cause)
  }
  let outcome = self.outcome.unwrap()
  if self.phase == Released {
    Finished(outcome)
  } else {
    Release(outcome)
  }
}

///|
/// Cancel immediately, even when feedback has stopped. No further
/// reference is produced by this session after session.stop().
pub fn Session::stop(self : Session) -> Output {
  self.release(Stopped)
}

///|
/// Call session.released() only after the adapter confirms release.
pub fn Session::released(self : Session) -> Output raise {
  guard self.outcome is Some(outcome) else { fail("no release requested") }
  self.phase = Released
  Finished(outcome)
}

///|
/// Advance once, for example session.tick(20L, measured). Initial settling
/// is measured across the complete opening vector.
pub fn Session::tick(
  self : Session,
  now_ms : Int64,
  measured : ArrayView[Double],
) -> Output raise {
  if self.outcome is Some(reason) {
    return self.release(reason)
  }
  guard now_ms > self.last &&
    measured.length() == self.opening.angles.length() &&
    valid(measured) else {
    return self.release(FeedbackLost)
  }
  self.last = now_ms
  if self.phase == Hold {
    if !self.settled(now_ms, measured) {
      return Reference(self.opening.reference())
    }
    let motion = (self.prepare)(self.opening.reference(), measured.to_owned())
    self.path = Some((now_ms, motion))
    self.phase = Track
    self.window = None
  }
  let (origin, path) = self.path.unwrap()
  if self.phase == Track {
    let elapsed = now_ms - origin
    if elapsed < path.duration_ms {
      return Reference((path.at_ms)(elapsed))
    }
    self.phase = Confirm
  }
  let end = (path.at_ms)(path.duration_ms)
  for i, v in measured {
    if (v - end[i]).abs() > self.band {
      self.window = None
      return Reference(end)
    }
  }
  if self.settled(now_ms, measured) {
    if self.after_confirm is Some(next) {
      self.window = None
      guard next(end.copy(), measured.to_owned()) is Some(motion) else {
        return Reference(end)
      }
      self.after_confirm = None
      self.phase = Track
      self.path = Some((now_ms, motion))
      return Reference((motion.at_ms)(0L))
    }
    return self.release(Completed)
  }
  Reference(end)
}
