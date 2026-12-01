///|
/// Bench-only pose after one four-axis handset sample.
#derive(Eq, Debug, ToJson)
pub(all) struct R2Observation {
  planar : Observation
  yaw_tenths : Int32
  pitch_tenths : Int32
}

///|
fn held(buttons : Int32, bit : Int32) -> Bool {
  (buttons & (1 << bit)) != 0
}

///|
fn direction(positive : Bool, negative : Bool) -> Int32 {
  (if positive { 1 } else { 0 }) - (if negative { 1 } else { 0 })
}

///|
/// Feed the R2 bench fixture. Buttons use the T1B2 wire order.
pub fn Console::sample_r2(
  self : Console,
  at_ms : Int32,
  sequence : Int32,
  left : (Int32, Int32),
  right : (Int32, Int32),
  buttons : Int32,
) -> R2Observation {
  let close = held(buttons, 5)
  let open = held(buttons, 6)
  let fine_step = if held(buttons, 12) { 160 } else { 320 }
  let divisor = if held(buttons, 12) { 2 } else { 1 }
  let (lx, ly) = left
  let (rx, ry) = right
  let ready_inputs = lx.abs() <= 80 &&
    ly.abs() <= 80 &&
    rx.abs() <= 80 &&
    ry.abs() <= 80 &&
    (buttons & 0x6f) == 0
  let dx = lx / divisor +
    direction(held(buttons, 3), held(buttons, 2)) * fine_step
  let dy = ly / divisor +
    direction(held(buttons, 1), held(buttons, 0)) * fine_step
  let stick_valid = [lx, ly, rx, ry].all(axis => axis >= -1000 && axis <= 1000)
  let was_enabled = self.status is Enabled
  let planar = self.apply_sample(
    at_ms,
    {
      sequence,
      x: if stick_valid {
        dx.clamp(min=-1000, max=1000)
      } else {
        1001
      },
      y: dy.clamp(min=-1000, max=1000),
      enable: held(buttons, 11),
      grip: false,
      pause: held(buttons, 8),
    },
    ready_inputs,
    if close == open {
      None
    } else {
      Some(close)
    },
  )
  if was_enabled && planar.status is Enabled {
    if rx.abs() > 80 {
      self.yaw_tenths = (self.yaw_tenths + rx / (80 * divisor)).clamp(
        min=-1800,
        max=1800,
      )
    }
    if ry.abs() > 80 {
      self.pitch_tenths = (self.pitch_tenths + ry / (80 * divisor)).clamp(
        min=-900,
        max=900,
      )
    }
  }
  { planar, yaw_tenths: self.yaw_tenths, pitch_tenths: self.pitch_tenths, }
}
