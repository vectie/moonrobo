///|
/// Place the assumed SCARA base on the mounting pad at (70,21) mm.
/// Resolve both planar joints and the wrist in closed form.
fn scara(
  p : @geo.Vec3,
  yaw : Double,
  elbow_sign : Double,
  result : Trial,
  kg : Double,
  objects : Array[Solid],
) -> Array[Double]? {
  let base = @geo.vec3(0.070, 0.021, 1.115)
  let wrist = @geo.vec3(p.x, p.y, base.z)
  let xy = wrist.sub(base)
  let length = 0.250
  let cos_elbow = xy.length_squared() / (2 * length * length) - 1
  guard cos_elbow.abs() <= 1 && p.z >= 0.745 && p.z <= 0.970 else {
    return None
  }
  let elbow = elbow_sign * @math.acos(cos_elbow)
  let shoulder = @math.atan2(xy.y, xy.x) - elbow / 2
  let tool = yaw - shoulder - elbow
  result.margin("shoulder", rad(165) - shoulder.abs())
  result.margin("elbow", rad(150) - elbow.abs())
  result.margin("wrist", rad(270) - tool.abs())
  guard shoulder.abs() <= rad(165) &&
    elbow.abs() <= rad(150) &&
    tool.abs() <= rad(270) else {
    result.reason = "joint_limit"
    return None
  }
  let mid = base.add(
    @geo.vec3(@math.cos(shoulder), @math.sin(shoulder), 0).scale(length),
  )
  result.gap.sweep_link("link-1", base, mid, 0.028, objects)
  result.gap.sweep_link("link-2", mid, wrist, 0.028, objects)
  result.gap.sweep_link(
    "quill",
    wrist,
    p.add(@geo.vec3(0, 0, 0.050)),
    0.025,
    objects,
  )
  let gravity = @geo.vec3(0, 0, -9.80665)
  // Overturning moment at base, not torque about the vertical rotary shafts.
  let moment = @phys.contact_torque(
      base,
      base.add(mid).scale(0.5),
      gravity.scale(2),
    )
    .add(
      @phys.contact_torque(base, mid.add(wrist).scale(0.5), gravity.scale(1.1)),
    )
    .add(@phys.contact_torque(base, wrist, gravity.scale(0.35 + kg)))
  result.peak = result.peak.max(moment.length())
  result.ratio = result.ratio.max(result.peak / 18)
  Some([shoulder, elbow, tool])
}

///|
fn baseline(
  job : Job,
  c : Scenario,
  path : Array[Sample],
  objects : Array[Solid],
  elbow_sign : Double,
) -> Trial {
  let result = trial(3)
  let board = metres(job.board_mm)
  let (speed, limit) = match c.platform {
    "manual" => (0.55, 3.0)
    "dedicated" => (0.80, 2.0)
    _ => (0.60, 1.5)
  }
  result.ratio = job.payload_kg / limit
  let mut previous = []
  for i, sample in path {
    let p = sample.p
    let q = match c.platform {
      "manual" => {
        let reach = p.sub(@geo.vec3(0, 0.24, 1.2)).length()
        guard reach <= 0.73 else {
          result.reason = "reach"
          break
        }
        []
      }
      "dedicated" => {
        guard p.x >= 0.10 &&
          p.x <= 0.55 &&
          p.y >= 0.06 &&
          p.y <= 0.390 &&
          p.z >= 0.790 &&
          p.z <= 0.935 else {
          result.reason = "travel"
          break
        }
        result.gap.sweep_link(
          "quill",
          p.add(@geo.vec3(0, 0, 0.050)),
          p.add(@geo.vec3(0, 0, 0.31)),
          0.025,
          objects,
        )
        []
      }
      _ => {
        guard scara(
            p,
            rad(c.yaw_deg),
            elbow_sign,
            result,
            job.payload_kg,
            objects,
          )
          is Some(q) else {
          if result.reason == "screen_pass" {
            result.reason = "reach"
          }
          break
        }
        q
      }
    }
    if i > 0 &&
      !result.time(
        sample.leg,
        p.sub(path[i - 1].p).length() / speed,
        q,
        previous,
        [2.2, 2.2, 2.8],
      ) {
      result.reason = "path_discontinuity"
      break
    }
    previous = q
    result.gap.payload(p, board, objects)
    result.reached += 1
    if q.length() > 0 && i % INTERVALS == 0 {
      result.corner_deg.push(q.map(deg))
    }
  }
  result.finish()
  result
}

///|
fn evaluate_case(job : Job, c : Scenario) -> Json raise {
  let installed = trial(0)
  let obstacles = station(job, c, installed.gap)
  if installed.gap.gap <= 1.0e-9 {
    installed.reason = "station_interference"
    return installed.output(c)
  }
  let path = transfer(c)
  let result = if c.platform == "t1" {
    evaluate_t1(
      c.wrist_mm,
      path,
      @geo.yaw_basis3(rad(c.yaw_deg)),
      job.payload_kg,
      obstacles,
      Some(metres(job.board_mm)),
    )
  } else {
    let a = baseline(job, c, path, obstacles, 1)
    if c.platform == "fixed-arm" {
      let b = baseline(job, c, path, obstacles, -1)
      if b.reason == "screen_pass" &&
        (a.reason != "screen_pass" || b.cycle(c.platform) < a.cycle(c.platform)) {
        b
      } else {
        a
      }
    } else {
      a
    }
  }
  if result.reached > 0 && installed.gap.gap < result.gap.gap {
    result.gap.gap = installed.gap.gap
    result.gap.pair = installed.gap.pair
  }
  result.output(c)
}
