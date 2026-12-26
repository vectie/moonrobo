///|
/// Every platform follows the same nominal loaded Cartesian path. The
/// empty return retraces it. The 45 mm lift clears the high console rim.
priv struct Sample {
  p : @geo.Vec3
  leg : Int32
}

///|
const INTERVALS : Int32 = 16

///|
fn interpolate(points : Array[@geo.Vec3]) -> Array[Sample] {
  let samples = [{ p: points[0], leg: 0, }]
  for i in 1..<points.length() {
    let delta = points[i].sub(points[i - 1])
    for step in 1..<=INTERVALS {
      let p = points[i - 1].add(
        delta.scale(step.to_double() / INTERVALS.to_double()),
      )
      samples.push({ p, leg: i - 1, })
    }
  }
  samples
}

///|
fn transfer(c : Scenario) -> Array[Sample] {
  let pick = metres(c.pick_mm)
  let place = metres(c.place_mm)
  let above = pick.z.max(place.z) + 0.045
  interpolate([pick, { ..pick, z: above, }, { ..place, z: above, }, place])
}

///|
priv struct Trial {
  gap : Clearance
  leg_s : Array[Double]
  joint_peaks : Array[Double]
  mut reached : Int32
  mut peak : Double
  mut ratio : Double
  mut joint_margin : Double
  mut limiting_joint : String
  mut error_mm : Double
  mut error_deg : Double
  mut reason : String
  corner_deg : Array[Array[Double]]
}

///|
fn trial(segments : Int32) -> Trial {
  {
    gap: { gap: 1.0e6, pair: "", },
    leg_s: Array::make(segments, 0.0),
    joint_peaks: [],
    reached: 0,
    peak: 0,
    ratio: 0,
    joint_margin: 360,
    limiting_joint: "",
    error_mm: 0,
    error_deg: 0,
    reason: "screen_pass",
    corner_deg: [],
  }
}

///|
fn Trial::margin(self : Trial, name : String, radians : Double) -> Unit {
  let room = deg(radians)
  if room < self.joint_margin {
    self.joint_margin = room
    self.limiting_joint = name
  }
}

///|
/// A rest-to-rest quintic per leg. Time from sampled maximum slope
/// respects both TCP and rotary peak speed assumptions on that grid.
fn Trial::time(
  self : Trial,
  leg : Int32,
  speed_s : Double,
  now : Array[Double],
  prev : Array[Double],
  rates : Array[Double],
) -> Bool {
  let mut seconds = speed_s
  for j, q in now {
    let delta = (q - prev[j]).abs()
    if delta > rad(15) {
      return false
    }
    seconds = seconds.max(delta / rates[j])
  }
  self.leg_s[leg] = self.leg_s[leg].max(1.875 * INTERVALS.to_double() * seconds)
  true
}

///|
fn Trial::finish(self : Trial) -> Unit {
  if self.reason == "screen_pass" {
    if self.gap.gap <= 0 {
      self.reason = "collision"
    } else if self.ratio > 1 {
      self.reason = "load_limit"
    }
  }
}

///|
fn Trial::cycle(self : Trial, platform : String) -> Double {
  if self.reason != "screen_pass" {
    return 0
  }
  let dwell = match platform {
    "manual" => 3.6
    "dedicated" => 0.9
    "fixed-arm" => 1.1
    _ => 1.6
  }
  dwell + 2.0 * self.leg_s.fold(init=0.0, (acc, s) => acc + s)
}

///|
fn Trial::output(self : Trial, c : Scenario) -> Json {
  let peak_applicable = self.reached > 0 && c.platform is ("t1" | "fixed-arm")
  {
    "id": c.id,
    "input": c,
    "feasible": self.reason == "screen_pass",
    "reason": self.reason,
    "cycle_s": self.cycle(c.platform),
    "clearance_mm": if self.gap.pair == "" {
      0.0
    } else {
      self.gap.gap * 1000
    },
    "limiting_pair": self.gap.pair,
    "peak_nm": self.peak,
    "peak_applicable": peak_applicable,
    "load_ratio": self.ratio,
    "min_joint_margin_deg": if self.limiting_joint == "" {
      0.0
    } else {
      self.joint_margin
    },
    "limiting_joint": self.limiting_joint,
    "samples_reached": self.reached,
    "corner_deg": self.corner_deg,
    "joint_peaks_nm": self.joint_peaks,
    "max_tcp_error_mm": self.error_mm,
    "max_angle_error_deg": self.error_deg,
  }
}

///|
/// Search multiple elbow and wrist configurations. After the initial
/// pose the previous sample is always the seed. A failed continuation
/// cannot silently jump to a different solution branch.
fn track(
  arm : Arm,
  path : Array[Sample],
  target : @geo.Basis3,
  kg : Double,
  seed : Array[Double],
  objects : Array[Solid],
  board : @geo.Vec3?,
) -> Trial raise {
  let result = trial(path.last().unwrap().leg + 1)
  let mut q = seed
  let rates = [1.2, 1.2, 1.5, 1.5, 1.8, 1.8, 1.8]
  let names = [
    "shoulder_pitch", "shoulder_roll", "shoulder_yaw", "elbow_pitch", "forearm_rotation",
    "wrist_pitch", "wrist_yaw",
  ]
  for i, sample in path {
    guard converge(arm, sample.p, target, q) is Some(now) else {
      result.reason = "ik_no_solution"
      break
    }
    if i > 0 &&
      !result.time(
        sample.leg,
        sample.p.sub(path[i - 1].p).length() / 0.30,
        now,
        q,
        rates,
      ) {
      result.reason = "path_discontinuity"
      break
    }
    q = now
    let pose = forward(arm, q)
    result.error_mm = result.error_mm.max(
      pose.tip.sub(sample.p).length() * 1000,
    )
    result.error_deg = result.error_deg.max(
      deg(angle_residual(pose.basis, target)),
    )
    let load = loaded_torque(arm, pose, kg)
    let empty = loaded_torque(arm, pose, 0)
    for j, axis in load {
      result.margin(names[j], (q[j] - arm.lower[j]).min(arm.upper[j] - q[j]))
      let peak = axis.abs().max(empty[j].abs())
      if i == 0 {
        result.joint_peaks.push(peak)
      }
      result.joint_peaks[j] = peak.max(result.joint_peaks[j])
      result.peak = result.peak.max(peak)
      result.ratio = result.ratio.max(peak * 1.30 / arm.ratings[j])
    }
    if board is Some(size) {
      result.gap.payload(pose.tip, size, objects)
      result.gap.arm(pose, objects)
    }
    result.reached += 1
    if i % INTERVALS == 0 {
      result.corner_deg.push(q.map(deg))
    }
  }
  result.finish()
  result
}

///|
fn evaluate_t1(
  wrist : Int32,
  path : Array[Sample],
  target : @geo.Basis3,
  kg : Double,
  objects : Array[Solid],
  board : @geo.Vec3?,
) -> Trial raise {
  let arm = left_arm(wrist)
  let mut best = trial(0)
  best.reason = "ik_no_solution"
  for index in 0..<28 {
    let seed = match index {
      0 => [0.45, 0.0, 0.0, -1.55, 0.2, 1.0, 0.0]
      1 => [0.35, 0.8, -0.65, -1.75, 1.0, 0.5, 0.8]
      2 => [-0.7, -0.7, 1.9, -1.2, -1.4, -1.0, 0.5]
      _ =>
        Array::makei(7, i => {
          let f = ((index * (37 + i * 19) + i * i * 71) % 193).to_double() /
            193.0
          arm.lower[i] + (arm.upper[i] - arm.lower[i]) * (0.08 + 0.84 * f)
        })
    }
    let candidate = track(arm, path, target, kg, seed, objects, board)
    if candidate.reason == "screen_pass" {
      let delta = candidate.cycle("t1") - best.cycle("t1")
      if best.reason != "screen_pass" ||
        delta < -1.0e-9 ||
        (delta.abs() <= 1.0e-9 && candidate.joint_margin > best.joint_margin) {
        best = candidate
      }
    } else if best.reason != "screen_pass" &&
      (
        candidate.reached > best.reached ||
        (candidate.reached == best.reached && candidate.gap.gap > best.gap.gap)
      ) {
      best = candidate
    }
  }
  best
}
