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
  priv opening : Array[Double]
  priv settle_ms : Int64
  priv band : Double
  priv mut last : Int64
  priv mut window : Window?
  priv mut path : (Int64, @pose.ShoulderReturn)?
  priv mut phase : Phase
  priv mut outcome : Outcome?
}

///|
fn valid(q : ArrayView[Double]) -> Bool {
  q.length() == @pose.JOINT_COUNT && q.all(x => x.is_finite())
}

///|
/// Snapshot a software board at acquisition. The caller defines the
/// settling window and angular band for its model.
///
///     let session = @core.Session::begin(0L, q, settle_ms=500L, band_rad=0.001)
pub fn Session::begin(
  now_ms : Int64,
  q : ArrayView[Double],
  settle_ms~ : Int64,
  band_rad~ : Double,
) -> Session raise {
  guard valid(q) && settle_ms > 0L && band_rad.is_finite() && band_rad > 0 else {
    fail("expected 23 positions and a positive settling window and band")
  }
  {
    opening: q.to_owned(),
    settle_ms,
    band: band_rad,
    last: now_ms,
    window: Some(Window::new(now_ms, q)),
    path: None,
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
/// is measured across all joints. Once settled, only roll IDs 1 and 12
/// take new origins. The other references stay at their opening values.
pub fn Session::tick(
  self : Session,
  now_ms : Int64,
  measured : ArrayView[Double],
) -> Output raise {
  if self.outcome is Some(reason) {
    return self.release(reason)
  }
  guard now_ms > self.last && valid(measured) else {
    return self.release(FeedbackLost)
  }
  self.last = now_ms
  if self.phase == Hold {
    if !self.settled(now_ms, measured) {
      return Reference(self.opening.copy())
    }
    let start = self.opening.copy()
    start[1] = measured[1]
    start[12] = measured[12]
    self.path = Some((now_ms, @pose.ShoulderReturn::new(start)))
    self.phase = ReturnRoll
    self.window = None
  }
  let (origin, path) = self.path.unwrap()
  if self.phase == ReturnRoll {
    let elapsed = now_ms - origin
    if elapsed < @pose.SHOULDER_RETURN_MS {
      return Reference(path.at_ms(elapsed))
    }
    self.phase = Confirm
  }
  let end = path.at_ms(@pose.SHOULDER_RETURN_MS)
  for i, v in measured {
    if (v - end[i]).abs() > self.band {
      self.window = None
      return Reference(end)
    }
  }
  if self.settled(now_ms, measured) {
    return self.release(Completed)
  }
  Reference(end)
}
