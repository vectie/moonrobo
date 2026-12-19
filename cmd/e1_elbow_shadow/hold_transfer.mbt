///|
/// A numerical handover between two known PD laws. This lives in the
/// offline reviewer. Status torque cannot supply the outgoing control law.
priv struct HoldTransfer {
  start : Array[@low.MotorCommand]
  finish : Array[@low.MotorCommand]
  duration_ns : Int64
}

///|
fn HoldTransfer::new(
  seed : @elbow.Sample,
  active : ArrayView[@low.MotorCommand],
  duration_ms : Int32,
) -> HoldTransfer raise {
  guard duration_ms > 0 else { fail("missing hold interval") }
  let finish = seed.effort_matched_candidate(active)
  let start = finish.copy()
  for i in 0..<23 {
    let old = active[i]
    let measured = seed.motors[i]
    // Express the outgoing law around the measured position and zero
    // target speed. Its response to deviations must also match at t=0.
    let bias = old.torque +
      old.kp * (old.position - measured.position) +
      old.kd * old.velocity
    guard bias.is_finite() else { fail("nonfinite initial bias") }
    start[i] = { ..finish[i], kp: old.kp, kd: old.kd, torque: bias, }
  }
  { start, finish, duration_ns: duration_ms.to_int64() * 1000000L, }
}

///|
/// Both ends exert the same effort at the captured position and velocity.
/// Vary stiffness, damping and bias together, with zero endpoint slopes.
/// Never restart the bias at zero, including at the end of the transition.
fn HoldTransfer::at(
  self : HoldTransfer,
  elapsed_ns : Int64,
) -> Array[@low.MotorCommand] {
  if elapsed_ns <= 0L {
    return self.start
  }
  if elapsed_ns >= self.duration_ns {
    return self.finish
  }
  let t = elapsed_ns.to_double() / self.duration_ns.to_double()
  let w = t * t * t * (10 + t * (6 * t - 15))
  self.start.mapi((i, a) => {
    let b = self.finish[i]
    {
      ..a,
      kp: (1 - w) * a.kp + w * b.kp,
      kd: (1 - w) * a.kd + w * b.kd,
      torque: (1 - w) * a.torque + w * b.torque,
    }
  })
}

///|
fn modeled_effort(m : @low.MotorCommand, q : Double, v : Double) -> Double {
  m.kp * (m.position - q) + m.kd * (m.velocity - v) + m.torque
}
