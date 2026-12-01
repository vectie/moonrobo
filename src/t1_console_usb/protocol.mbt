///|
#derive(Debug, Eq)
pub suberror BenchError {
  InvalidPort
  InvalidBoardId
  InvalidDuration
  DeviceMismatch
  MalformedFrame
  ResponseTimeout
  KeypadUnavailable
  LinkLost
  BadAxes
  EnableInterrupted
  HardwarePause
  RejectedSequence
  ClockUnavailable
  EntropyUnavailable
}

///|
priv struct Sample {
  report : @t1_console_sim.Report
  adc_x : Int32
  adc_y : Int32
}

///|
fn valid_id(value : StringView) -> Bool {
  value.length() == 16 &&
  value.to_owned().iter().all(c => c is ('0'..<='9' | 'a'..<='f'))
}

///|
fn check_hello(
  line : String,
  expected : String,
  prefix~ : String = "T1B1 HELLO ",
) -> Unit raise BenchError {
  guard line.strip_prefix(prefix) is Some(id) && valid_id(id) else {
    raise MalformedFrame
  }
  if id != expected[:] {
    raise DeviceMismatch
  }
}

///|
priv struct R2Report {
  sequence : Int32
  x : Int32
  y : Int32
  wrist_x : Int32
  wrist_y : Int32
  raw_axes : Array[Int32]
  buttons : Int32
}

///|
fn read_r2(line : String, nonce : String) -> R2Report raise BenchError {
  if line.has_prefix("T1B2 HELLO ") {
    raise LinkLost
  }
  guard line.split(" ").to_array()
    is [
      "T1B2",
      "R",
      echo,
      sequence,
      x,
      y,
      wx,
      wy,
      rx,
      ry,
      rwx,
      rwy,
      buttons,
      flags,
    ] &&
    echo == nonce[:] else {
    raise MalformedFrame
  }
  let sequence = number(sequence, 0, 2_147_483_647)
  let x = number(x, -1000, 1000)
  let y = number(y, -1000, 1000)
  let wrist_x = number(wx, -1000, 1000)
  let wrist_y = number(wy, -1000, 1000)
  let axes = [
    number(rx, 0, 4095),
    number(ry, 0, 4095),
    number(rwx, 0, 4095),
    number(rwy, 0, 4095),
  ]
  let buttons = number(buttons, 0, 32767)
  let flags = number(flags, 0, 7)
  if (buttons & (1 << 8)) != 0 {
    raise HardwarePause
  }
  if (flags & 4) != 0 {
    raise EnableInterrupted
  }
  if (flags & 2) == 0 {
    raise KeypadUnavailable
  }
  if (flags & 1) == 0 || axes.any(a => a < 128 || a > 3967) {
    raise BadAxes
  }
  { sequence, x, y, wrist_x, wrist_y, raw_axes: axes, buttons, }
}

///|
fn R2Report::simulate(
  self : R2Report,
  console : @t1_console_sim.Console,
  at_ms : Int32,
) -> @t1_console_sim.R2Observation {
  console.sample_r2(
    at_ms,
    self.sequence,
    (self.x, self.y),
    (self.wrist_x, self.wrist_y),
    self.buttons,
  )
}

///|
fn number(
  raw : StringView,
  minimum : Int32,
  maximum : Int32,
) -> Int32 raise BenchError {
  let value = @string.parse_int(raw) catch { _ => raise MalformedFrame }
  guard value >= minimum && value <= maximum && value.to_string()[:] == raw else {
    raise MalformedFrame
  }
  value
}

///|
fn decode_sample(line : String, nonce : String) -> Sample raise BenchError {
  if line.has_prefix("T1B1 HELLO ") {
    raise LinkLost
  }
  guard line.split(" ").to_array()
    is ["T1B1", "R", echo, sequence, x, y, raw_x, raw_y, bits] else {
    raise MalformedFrame
  }
  guard echo == nonce[:] else { raise MalformedFrame }
  let sequence = number(sequence, 0, 2_147_483_647)
  let x = number(x, -1000, 1000)
  let y = number(y, -1000, 1000)
  let adc_x = number(raw_x, 0, 4095)
  let adc_y = number(raw_y, 0, 4095)
  let flags = number(bits, 0, 31)
  if (flags & 4) != 0 {
    raise HardwarePause
  }
  if (flags & 16) != 0 {
    raise EnableInterrupted
  }
  if (flags & 8) == 0 ||
    adc_x < 128 ||
    adc_x > 3967 ||
    adc_y < 128 ||
    adc_y > 3967 {
    raise BadAxes
  }
  {
    report: {
      sequence,
      x,
      y,
      enable: (flags & 1) != 0,
      grip: (flags & 2) != 0,
      pause: false,
    },
    adc_x,
    adc_y,
  }
}
