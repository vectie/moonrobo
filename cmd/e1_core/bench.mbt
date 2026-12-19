///|
/// Software joints only. A fixed disturbance during the first 300 ms
/// models settling. The response then trails the reference by one tick.
priv struct Bench {
  mut feedback : Array[Double]
  mut owned : Bool
  blocked : Bool
}

///|
fn Bench::apply(
  self : Bench,
  phase : @control.Phase,
  at_ms : Int64,
  reference : Array[Double],
) -> Unit raise {
  guard self.owned else { fail("bench already released") }
  let q = reference.copy()
  if phase == Hold {
    let fraction = at_ms.min(300L).to_double() / 300.0
    q[1] -= 0.01 * fraction
    q[12] += 0.005 * fraction
  } else if self.blocked {
    q[12] = self.feedback[12]
  }
  self.feedback = q
}

///|
fn Bench::release(self : Bench) -> Unit {
  self.owned = false
}

///|
fn default_pose() -> Array[Double] {
  let q = Array::make(@pose.JOINT_COUNT, 0.0)
  q[1] = -5.0 * @pose.RAD_PER_DEG
  q[12] = 2.0 * @pose.RAD_PER_DEG
  q
}
