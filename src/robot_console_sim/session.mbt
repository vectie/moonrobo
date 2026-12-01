///|
#derive(Debug, Eq)
pub(all) enum Target {
  T1
  E1
}

///|
#derive(Debug, Eq, ToJson)
pub(all) enum Status {
  ViewOnly
  Ready
  Enabled
  VideoLost
  InputLost
  Paused
}

///|
#derive(Debug, ToJson)
pub(all) struct Pose {
  x_mm : Double
  y_mm : Double
  yaw_deg : Double
  pan_deg : Double
  tilt_deg : Double
  grip : Bool
}

///|
#derive(Debug, ToJson)
pub(all) struct Observation {
  robot : String
  camera : String
  status : Status
  generation : Int32
  frame_sequence : Int32
  frame_age_ms : Int32
  t1 : Pose
  e1 : Pose
}

///|
pub struct Session {
  priv mut target : Target
  priv mut generation : Int32
  priv mut frame_sequence : Int32
  priv mut frame_ms : Int32
  priv mut last_step : Int32
  priv mut status : Status
  priv mut t1_fixture : @t1.Console
  priv mut t1_pose : Pose
  priv mut e1_pose : Pose
}

///|
fn home() -> Pose {
  { x_mm: 0, y_mm: 0, yaw_deg: 0, pan_deg: 0, tilt_deg: 0, grip: false, }
}

///|
fn axis(value : Int32) -> Double {
  if value.abs() <= 80 {
    0.0
  } else {
    value.to_double()
  }
}

///|
pub fn Session::new() -> Session {
  {
    target: T1,
    generation: 1,
    frame_sequence: -1,
    frame_ms: -1,
    last_step: -1,
    status: ViewOnly,
    t1_fixture: @t1.Console::new(),
    t1_pose: home(),
    e1_pose: home(),
  }
}

///|
pub fn Session::select(self : Session, target : Target) -> Unit {
  if self.target != target {
    self.target = target
    self.generation += 1
    self.frame_sequence = -1
    self.frame_ms = -1
    self.last_step = -1
    self.status = ViewOnly
    self.t1_fixture = @t1.Console::new(gripped=self.t1_pose.grip)
  }
}

///|
/// Frames carry their source target and session generation, including late frames.
pub fn Session::frame(
  self : Session,
  source : Target,
  generation : Int32,
  sequence : Int32,
  captured_ms : Int32,
  now_ms : Int32,
) -> Bool {
  if source != self.target ||
    generation != self.generation ||
    sequence <= self.frame_sequence ||
    captured_ms < 0 ||
    captured_ms > now_ms ||
    captured_ms < self.frame_ms ||
    now_ms - captured_ms >= 500 {
    return false
  }
  self.frame_sequence = sequence
  self.frame_ms = captured_ms
  true
}

///|
pub fn Session::observe(self : Session, now_ms : Int32) -> Observation {
  let (robot, camera) = match self.target {
    T1 => ("vectie-t1", "t1-front-sim")
    E1 => ("noetix-e1", "e1-neck-sim")
  }
  {
    robot,
    camera,
    status: self.status,
    generation: self.generation,
    frame_sequence: self.frame_sequence,
    frame_age_ms: if self.frame_ms < 0 {
      -1
    } else {
      now_ms - self.frame_ms
    },
    t1: self.t1_pose,
    e1: self.e1_pose,
  }
}

///|
/// Advances one bounded offline step. No transport or live controller is linked.
pub fn Session::step(
  self : Session,
  now_ms : Int32,
  connected : Bool,
  axes : (Int32, Int32, Int32, Int32),
  buttons : Int32,
) -> Observation {
  let (lx, ly, rx, ry) = axes
  let neutral = [lx, ly, rx, ry].all(axis => axis.abs() <= 80) &&
    (buttons & 0x6f) == 0
  let valid = [lx, ly, rx, ry].all(axis => axis >= -1000 && axis <= 1000) &&
    buttons >= 0 &&
    buttons <= 32767
  let enable = (buttons & (1 << 11)) != 0
  let pause = (buttons & (1 << 8)) != 0
  let dt = if self.last_step < 0 { 0 } else { now_ms - self.last_step }
  let fault = if self.frame_ms < 0 ||
    self.frame_ms > now_ms ||
    now_ms - self.frame_ms >= 500 {
    Some(VideoLost)
  } else if !connected ||
    !valid ||
    now_ms < 0 ||
    (
      self.last_step >= 0 &&
      (dt <= 0 || dt > 200 || (self.target is T1 && dt >= 100))
    ) {
    Some(InputLost)
  } else if pause {
    Some(Paused)
  } else {
    None
  }
  if fault is Some(reason) {
    self.status = reason
    self.last_step = if now_ms >= self.last_step {
      now_ms
    } else {
      self.last_step
    }
    self.t1_fixture = @t1.Console::new(gripped=self.t1_pose.grip)
    return self.observe(now_ms)
  }
  self.last_step = now_ms
  let before = self.status
  self.status = match before {
    Enabled => if enable { Enabled } else { ViewOnly }
    Ready =>
      if enable && neutral {
        Enabled
      } else if !enable && neutral {
        Ready
      } else {
        ViewOnly
      }
    _ => if neutral && !enable { Ready } else { ViewOnly }
  }
  match self.target {
    T1 => {
      let sample = self.t1_fixture.sample_r2(
        now_ms,
        now_ms,
        (lx, ly),
        (rx, ry),
        buttons,
      )
      if before is Enabled && self.status is Enabled {
        let p = self.t1_pose
        // This viewport scales the fixture's incremental movement to a room-size scene.
        self.t1_pose = {
          ..p,
          x_mm: (p.x_mm + sample.planar.dx_um.to_double() * 0.018).clamp(
            min=-1450,
            max=1450,
          ),
          y_mm: (p.y_mm + sample.planar.dy_um.to_double() * 0.018).clamp(
            min=-500,
            max=2600,
          ),
          pan_deg: (p.pan_deg + axis(rx) * 0.0015).clamp(min=-40, max=40),
          tilt_deg: (p.tilt_deg + axis(ry) * 0.0012).clamp(min=-25, max=25),
          grip: sample.planar.gripped,
        }
      }
    }
    E1 =>
      if before is Enabled && self.status is Enabled {
        let p = self.e1_pose
        // Kinematic shadow profile with the view mounted above the base.
        self.e1_pose = {
          ..p,
          x_mm: (p.x_mm + axis(lx) * 0.012).clamp(min=-1450, max=1450),
          y_mm: (p.y_mm + axis(ly) * 0.014).clamp(min=-500, max=2600),
          pan_deg: (p.pan_deg + axis(rx) * 0.001).clamp(min=-30, max=30),
          tilt_deg: (p.tilt_deg + axis(ry) * 0.001).clamp(min=-25, max=25),
        }
      }
  }
  self.observe(now_ms)
}
