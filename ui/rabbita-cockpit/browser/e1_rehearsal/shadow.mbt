///|
/// A rectified colour image with depth already registered to its pixels.
/// Raw D455 Z16 and YUYV are in different optical frames.
#derive(FromJson)
priv struct RegisteredDepth {
  camera_us : String
  pose_us : String
  stationary : Bool
  fx : Double
  fy : Double
  cx : Double
  cy : Double
  optical_to_base_xyzw : Array[Double]
  origin_m : Array[Double]
  support_z_m : Double
  aligned_mm : Array[Int32]
}

///|
priv struct TargetPlane {
  fx : Double
  fy : Double
  cx : Double
  cy : Double
  optical_to_base : @geo.Transform3?
  support_z_m : Double
  depth : Array[Int32]?
}

///|
/// A separate virtual camera looking along +X. Pixel right is -Y and
/// pixel down is -Z. No parameter here describes the physical camera.
fn practice_plane() -> TargetPlane {
  {
    fx: 250,
    fy: 250,
    cx: 319.5,
    cy: 239.5,
    optical_to_base: Some(
      @geo.transform3(
        { xx: 0, xy: 0, xz: 1, yx: -1, yy: 0, yz: 0, zx: 0, zy: -1, zz: 0, },
        @geo.vec3(0, 0, 0.15),
      ),
    ),
    support_z_m: -0.35,
    depth: None,
  }
}

///|
fn registered_plane(input : RegisteredDepth, stamp : String) -> TargetPlane? {
  guard stamp != "" &&
    input.camera_us == stamp &&
    input.pose_us == stamp &&
    input.stationary &&
    input.aligned_mm.length() == 640 * 480 &&
    input.fx > 0 &&
    input.fy > 0 &&
    input.optical_to_base_xyzw is [x, y, z, w] &&
    input.origin_m is [tx, ty, tz] else {
    return None
  }
  let rotation = @art.orientation(w, x, y, z) catch { _ => return None }
  Some({
    fx: input.fx,
    fy: input.fy,
    cx: input.cx,
    cy: input.cy,
    optical_to_base: Some(@geo.transform3(rotation, @geo.vec3(tx, ty, tz))),
    support_z_m: input.support_z_m,
    depth: Some(input.aligned_mm),
  })
}

///|
fn TargetPlane::lift(self : TargetPlane, u : Int32, v : Int32) -> @geo.Vec3? {
  guard u >= 0 && v >= 0 && u < 640 && v < 480 else { return None }
  let mm = match self.depth {
    None => 350
    Some(samples) => samples[v * 640 + u]
  }
  guard mm > 0 else { return None }
  let z = mm.to_double() / 1000
  let ray = @geo.vec3(
    (u.to_double() - self.cx) * z / self.fx,
    (v.to_double() - self.cy) * z / self.fy,
    z,
  )
  let p = match self.optical_to_base {
    Some(transform) => transform.transform_point(ray)
    None => ray
  }
  if p.length_squared().is_finite() {
    Some(p)
  } else {
    None
  }
}

///|
priv struct ShadowPath {
  target : @geo.Vec3
  samples : Array[Preview]
  miss : Double
  clearance : Double
}

///|
/// Scrub the return over the identical poses, including the untouched start.
fn ShadowPath::sample(self : ShadowPath, step : Int32) -> Preview {
  self.samples[20 - (20 - step).abs()]
}

///|
/// Fit a point 50 mm short of the goal then the goal. The support plane
/// is level, with its height measured from the base origin. A capsule
/// approximates the distal forearm. This is a sampled geometric preview.
fn Rig::shadow(
  self : Rig,
  row : Array[Double],
  left : Bool,
  base_goal : @geo.Vec3,
  support_z : Double,
) -> ShadowPath? {
  guard row.length() == 30 &&
    base_goal.length_squared().is_finite() &&
    support_z.is_finite() else {
    return None
  }
  let orientation = @art.orientation(row[6], row[3], row[4], row[5]) catch {
    _ => return None
  }
  let root = @geo.transform3(orientation, @geo.vec3(row[0], row[1], row[2]))
  let target = root.transform_point(base_goal)
  guard self.preview(row, {}, left) is Some(start) else { return None }
  let delta = target.sub(start.point)
  let distance = delta.length()
  let approach = start.point.add(delta.scale(1 - 0.05 / distance.max(0.05)))
  let mut near = self.fit(row, {}, left, approach)
  // At a straight elbow the first linear step can point through the
  // extension stop. Compare a bent seed in the same arm's joint space.
  if self.preview(row, near, left) is Some(first) &&
    first.point.sub(approach).length() > 0.002 {
    let elbow = if left {
      "l_arm_elbow_pitch_joint"
    } else {
      "r_arm_elbow_pitch_joint"
    }
    let bent = self.fit(row, Map([(elbow, -1.0)]), left, approach)
    if self.preview(row, bent, left) is Some(other) &&
      other.point.sub(approach).length() < first.point.sub(approach).length() {
      near = bent
    }
  }
  let end = self.fit(row, near, left, target)
  let samples = [start]
  for (a, b, count) in [(Map([]), near, 15), (near, end, 5)] {
    for i in 1..<=count {
      let edits = Map([])
      for name, to in b {
        let from = a.get(name).unwrap_or(row[self.editable[name].0])
        edits[name] = from + (to - from) * i.to_double() / count.to_double()
      }
      guard self.preview(row, edits, left) is Some(next) else { return None }
      samples.push(next)
    }
  }
  let shape : @art.PairShape = Capsule(
    if left {
      self.left_link
    } else {
      self.right_link
    },
    @geo.vec3(0, 0, 0.111),
    forearm_tip(left),
    0.040,
  )
  let lowest = samples.fold(init=shape.lowest(start.forearm), (lo, p) => {
    lo.min(shape.lowest(p.forearm))
  })
  Some({
    target,
    samples,
    miss: target.sub(samples[20].point).length(),
    clearance: lowest - (row[2] + support_z),
  })
}
