///|
/// Normalized input sampled at the simulator ingress. Axes range from -1000 to 1000.
#derive(Debug, FromJson)
pub(all) struct Report {
  sequence : Int32
  x : Int32
  y : Int32
  enable : Bool
  grip : Bool
  pause : Bool
}

///|
#derive(Debug, Eq, ToJson)
pub(all) enum Status {
  AwaitNeutral
  Ready
  Enabled
  Paused
  TimedOut
  InvalidReport
  Disconnected
}

///|
/// One simulated step and the resulting planar cursor. Position is in micrometres.
#derive(Debug, Eq, ToJson)
pub(all) struct Observation {
  status : Status
  dx_um : Int32
  dy_um : Int32
  x_um : Int32
  y_um : Int32
  gripped : Bool
}

///|
/// A replay-only input session. Its outputs are simulated and have no transport.
pub struct Console {
  priv mut status : Status
  priv mut last_event_ms : Int32
  priv mut last_report_ms : Int32
  priv mut last_sequence : Int32
  priv mut grip_held : Bool
  priv mut x_um : Int32
  priv mut y_um : Int32
  priv mut gripped : Bool
  priv mut yaw_tenths : Int32
  priv mut pitch_tenths : Int32
}

///|
/// Start a new input session with an optional simulated gripper position.
pub fn Console::new(gripped~ : Bool = false) -> Console {
  {
    status: AwaitNeutral,
    last_event_ms: -1,
    last_report_ms: -1,
    last_sequence: -1,
    grip_held: false,
    x_um: 0,
    y_um: 0,
    gripped,
    yaw_tenths: 0,
    pitch_tenths: 0,
  }
}

///|
fn Console::observe(
  self : Console,
  dx_um~ : Int32 = 0,
  dy_um~ : Int32 = 0,
) -> Observation {
  {
    status: self.status,
    dx_um,
    dy_um,
    x_um: self.x_um,
    y_um: self.y_um,
    gripped: self.gripped,
  }
}

///|
fn Console::advance(self : Console, now_ms : Int32) -> Bool {
  guard self.status is (AwaitNeutral | Ready | Enabled) else { return false }
  if now_ms < 0 || now_ms < self.last_event_ms {
    self.status = InvalidReport
    return false
  }
  self.last_event_ms = now_ms
  if self.last_report_ms >= 0 && now_ms - self.last_report_ms >= 100 {
    self.status = TimedOut
    return false
  }
  true
}

///|
/// Check the watchdog independently of incoming reports.
pub fn Console::tick(self : Console, now_ms : Int32) -> Observation {
  self.advance(now_ms) |> ignore
  self.observe()
}

///|
pub fn Console::disconnect(self : Console) -> Observation {
  self.status = Disconnected
  self.observe()
}

///|
/// Consume one report. All timings and the workspace are simulation settings.
pub fn Console::sample(
  self : Console,
  now_ms : Int32,
  report : Report,
) -> Observation {
  self.apply_sample(now_ms, report, true, None)
}

///|
fn Console::apply_sample(
  self : Console,
  now_ms : Int32,
  report : Report,
  extra_neutral : Bool,
  grip_target : Bool?,
) -> Observation {
  guard self.advance(now_ms) else { return self.observe() }
  if report.sequence <= self.last_sequence ||
    report.x < -1000 ||
    report.x > 1000 ||
    report.y < -1000 ||
    report.y > 1000 {
    self.status = InvalidReport
    return self.observe()
  }
  self.last_sequence = report.sequence
  self.last_report_ms = now_ms
  if report.pause {
    self.status = Paused
    return self.observe()
  }
  let x = if report.x.abs() <= 80 { 0 } else { report.x }
  let y = if report.y.abs() <= 80 { 0 } else { report.y }
  let neutral = x == 0 && y == 0 && !report.grip && extra_neutral
  if !report.enable {
    self.status = if neutral { Ready } else { AwaitNeutral }
    self.grip_held = false
    return self.observe()
  }
  match self.status {
    Ready => {
      self.status = if neutral { Enabled } else { AwaitNeutral }
      self.observe()
    }
    Enabled => {
      match grip_target {
        Some(target) => self.gripped = target
        None if report.grip && !self.grip_held => self.gripped = !self.gripped
        None => ()
      }
      self.grip_held = report.grip
      let next_x = (self.x_um + x).clamp(min=-100_000, max=100_000)
      let next_y = (self.y_um + y).clamp(min=-100_000, max=100_000)
      let dx_um = next_x - self.x_um
      let dy_um = next_y - self.y_um
      self.x_um = next_x
      self.y_um = next_y
      self.observe(dx_um~, dy_um~)
    }
    _ => self.observe()
  }
}
