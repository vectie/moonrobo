///|
/// Raw SDK coordinates and changes relative to one accepted baseline.
/// The reserved status record never represents a physical joint.
pub struct SupportedStance {
  priv start : Array[Double]
  priv low : Array[Double]
  priv high : Array[Double]
  priv fold_rad : Double
}

///|
/// Capture the actual stationary sample, including signed shoulder roll.
/// The planned left elbow fold must fit in its entirety.
pub fn SupportedStance::new(
  baseline : Packet,
  settings : @elbow.SupportedElbowSettings,
) -> Self {
  SupportedStance::for_reference(baseline, -settings.amplitude_deg)
}

///|
/// Compare a recorded pose with a stationary hold (zero) or a fold relative
/// to that pose. This changes only the range assessment in the report.
pub fn SupportedStance::for_reference(
  baseline : Packet,
  minimum_offset_deg : Double,
) -> Self {
  let start = baseline.q[:23].to_owned()
  {
    start,
    low: start.copy(),
    high: start.copy(),
    fold_rad: minimum_offset_deg * RAD,
  }
}

///|
/// Only call after the ankle detector accepts the packet.
pub fn SupportedStance::observe(self : Self, p : Packet) -> Unit {
  for i in 0..<23 {
    self.low[i] = self.low[i].min(p.q[i])
    self.high[i] = self.high[i].max(p.q[i])
  }
}

///|
fn SupportedStance::reference_min(self : Self, slot : Int32) -> Double {
  self.start[slot] +
  (if slot == @elbow.ELBOW_SLOT { self.fold_rad } else { 0.0 })
}

///|
/// Compare absolute limits independently of the relative drift check.
pub fn SupportedStance::outside_sdk_slots(self : Self) -> Array[Int32] {
  let outside = []
  for i in 0..<23 {
    let (lo, hi) = @elbow.sdk_travel_deg(i).unwrap()
    if self.low[i] < lo * RAD ||
      self.high[i] > hi * RAD ||
      self.reference_min(i) < lo * RAD {
      outside.push(i)
    }
  }
  outside
}

///|
pub fn SupportedStance::report(self : Self) -> Json {
  let outside = self.outside_sdk_slots()
  let ranges : Array[Json] = outside.map(i => {
    let (lo, hi) = @elbow.sdk_travel_deg(i).unwrap()
    {
      "slot": Json(i),
      "sdk_deg": Json([lo, hi]),
      "observed_deg": Json([self.low[i] / RAD, self.high[i] / RAD]),
      "reference_deg": Json([self.reference_min(i) / RAD, self.start[i] / RAD]),
    }
  })
  let shoulders : Array[Json] = [1, 12].map(i => {
    "slot": Json(i),
    "baseline_deg": self.start[i] / RAD,
    "change_deg": Json([
      (self.low[i] - self.start[i]) / RAD,
      (self.high[i] - self.start[i]) / RAD,
    ]),
  })
  {
    "baseline_rad_sdk_order": Json(self.start),
    "shoulder_roll": Json(shoulders),
    "range_check": {
      "owner": "MoonRobo",
      "reference": "Noetix E1 joint table",
      "checks_firmware_acceptance": false,
    },
    "within_sdk_ranges": Json(outside.is_empty()),
    "outside_sdk_ranges": Json(ranges),
  }
}

///|
/// Apply ordinary leg travel to both knees. The separate November profile
/// owns its exact negative right-knee exception.
pub fn Packet::validate_sdk_legs(self : Self) -> Unit raise {
  for i in 0..<23 {
    if @elbow.leg_slot(i) && !@elbow.leg_position_in_range(i, self.q[i]) {
      fail("packet \{self.seq}, leg outside SDK range at slot \{i}")
    }
  }
}
