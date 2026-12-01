///|
#derive(FromJson)
pub(all) struct StudyPoint {
  link : String
  local_m : Vec3
}

///|
#derive(FromJson)
pub(all) struct StudyMass {
  point : StudyPoint
  mass_kg : Double
}

///|
#derive(FromJson)
pub(all) struct WristStudyInput {
  cable_points : Array[StudyPoint]
  cable_radius_m : Double
  cable_bend_m : Double
  cable_obstacles : Array[String]
  masses : Array[StudyMass]
  payload : StudyMass
  torque_joints : Array[String]
}

///|
#derive(ToJson)
pub(all) struct WristStudySample {
  cable_length_m : Double?
  cable_gaps_m : Array[Double]
  torque_unloaded_nm : Array[Double]
  torque_loaded_nm : Array[Double]
}

///|
#derive(ToJson)
pub(all) struct WristStudyReport {
  clearance : ClearanceReport
  cable_obstacles : Array[String]
  cable_radius_m : Double
  cable_bend_m : Double
  torque_joints : Array[String]
  payload_kg : Double
  study_samples : Array[WristStudySample]
  final_cable_centerline_m : Array[Vec3]
  final_link_poses : Array[ViewportLinkPose]
}

///|
priv struct CableChord {
  start : Vec3
  end : Vec3
  sagitta : Double
}

///|
priv struct CableRoute {
  length : Double
  chords : Array[CableChord]
}

///|
fn unit_vec3(value : Vec3) -> Vec3 {
  value.scale(1.0 / value.length())
}

///|
// Construct tangent planar fillets on a guide polyline. Return None if the
// declared bend radius cannot fit between consecutive guide points.
fn rounded_cable_path(points : Array[Vec3], radius : Double) -> CableRoute? {
  let chords : Array[CableChord] = []
  let mut previous = points[0]
  let mut length = 0.0
  for i in 1..<(points.length() - 1) {
    let corner = points[i]
    let incoming = corner.sub(points[i - 1])
    let outgoing = points[i + 1].sub(corner)
    if incoming.length() < 1.0e-7 || outgoing.length() < 1.0e-7 {
      return None
    }
    let u = unit_vec3(incoming)
    let v = unit_vec3(outgoing)
    let cosine = u.dot(v).max(-1.0).min(1.0)
    let angle = @math.acos(cosine)
    if angle < 1.0e-6 {
      continue
    }
    if angle >= @math.PI - 1.0e-6 {
      return None
    }
    let trim = radius * @math.tan(angle / 2.0)
    let arc_start = corner.sub(u.scale(trim))
    let arc_end = corner.add(v.scale(trim))
    let straight = arc_start.sub(previous).dot(u)
    if straight < -1.0e-8 || trim > outgoing.length() {
      return None
    }
    chords.push({ start: previous, end: arc_start, sagitta: 0.0, })
    let center = arc_start.add(unit_vec3(v.sub(u.scale(cosine))).scale(radius))
    let radial = unit_vec3(arc_start.sub(center))
    let slices = 12
    let slice = angle / slices.to_double()
    let sagitta = radius * (1.0 - @math.cos(slice / 2.0))
    let mut from = arc_start
    for step in 1..<=slices {
      let theta = step.to_double() * slice
      let to = center
        .add(radial.scale(radius * @math.cos(theta)))
        .add(u.scale(radius * @math.sin(theta)))
      chords.push({ start: from, end: to, sagitta, })
      from = to
    }
    length += straight.max(0.0) + angle * radius
    previous = arc_end
  }
  let last = points[points.length() - 1]
  chords.push({ start: previous, end: last, sagitta: 0.0, })
  Some({ length: length + last.sub(previous).length(), chords, })
}

///|
fn min_cable_gap(
  chord : CableChord,
  radius : Double,
  shapes : Array[PlacedClearanceShape],
) -> Double raise {
  let offset = chord.end.sub(chord.start)
  let length = offset.length()
  guard length.is_finite() else { fail("Nonfinite cable chord length") }
  // The larger sphere still covers its full chord interval for long segments.
  let count = (length / 0.003).ceil().clamp(min=1.0, max=256.0).to_int()
  let half = length / (2.0 * count.to_double())
  let expanded_radius = radius + chord.sagitta + half
  let mut minimum = @double.infinity
  for i in 0..<count {
    let t = (i.to_double() + 0.5) / count.to_double()
    let sphere = {
      center: chord.start.add(offset.scale(t)),
      basis: identity_basis(),
      shape: Sphere(expanded_radius),
    }
    for shape in shapes {
      minimum = minimum.min(placed_gap(sphere, shape))
    }
  }
  minimum
}

///|
fn link_world_point(
  poses : Array[ViewportLinkPose],
  index : Int32,
  local_point : Vec3,
) -> Vec3 {
  let pose = poses[index]
  let origin : Vec3 = { x: pose.x, y: pose.y, z: pose.z, }
  origin.add(pose.world_basis.mul_vec3(local_point))
}

///|
fn below_joint(model : @urdf.UrdfModel, link : String, root : String) -> Bool {
  let mut current = link
  for _ in 0..<model.links.length() {
    if current == root {
      return true
    }
    guard parent_joint_for_link(model, current) is Some(joint) else {
      return false
    }
    current = joint.parent_link
  }
  false
}

///|
/// Apply point-mass gravity to the inspected path and independently screen a
/// rounded cable envelope against named URDF collision proxies.
pub fn inspect_wrist_study(
  model : @urdf.UrdfModel,
  request : ClearanceRequest,
  study : WristStudyInput,
) -> WristStudyReport raise {
  guard study.cable_points.length() >= 2 &&
    study.cable_points.length() <= 16 &&
    study.cable_radius_m > 0.0 &&
    study.cable_radius_m.is_finite() &&
    study.cable_bend_m > study.cable_radius_m &&
    study.cable_bend_m.is_finite() &&
    !study.cable_obstacles.is_empty() &&
    study.cable_obstacles.length() <= 16 else {
    fail("Invalid cable route")
  }
  let index_of = fn(point : StudyPoint) raise {
    let index = link_index(model, point.link)
    guard index >= 0 && point.local_m.length_squared().is_finite() else {
      fail("Invalid study point on \{point.link}")
    }
    index
  }
  let cable_points = study.cable_points.map(point => {
    (index_of(point), point.local_m)
  })
  let obstacles = study.cable_obstacles.map(link => {
    load_clearance_shapes(model, link)
  })
  let masses = study.masses.copy()
  masses.push(study.payload)
  let mass_indices = masses.map(mass => {
    guard mass.mass_kg > 0.0 && mass.mass_kg.is_finite() else {
      fail("Invalid study mass")
    }
    index_of(mass.point)
  })
  let joints = study.torque_joints.map(name => {
    guard @urdf.find_joint(model, name) is Some(joint) &&
      request.joint_names.contains(name) else {
      fail("Invalid study joint \{name}")
    }
    let direction = clearance_vector(joint.axis)
    guard direction.length() > 0.0 && direction.length().is_finite() else {
      fail("Invalid axis on \{name}")
    }
    (
      link_index(model, joint.child_link),
      unit_vec3(direction),
      masses.map(mass => below_joint(model, mass.point.link, joint.child_link)),
    )
  })
  let samples : Array[WristStudySample] = []
  let mut final_cable_centerline : Array[Vec3] = []
  let mut final_link_poses : Array[ViewportLinkPose] = []
  let last_sample = (request.pose_waypoints_rad.length() - 1) *
    request.subdivisions
  let gravity : Vec3 = { x: 0.0, y: 0.0, z: -9.80665, }
  let clearance = inspect_clearance_samples(model, request, (poses, _) => {
    let route = rounded_cable_path(
      cable_points.map(point => link_world_point(poses, point.0, point.1)),
      study.cable_bend_m,
    )
    if samples.length() == last_sample {
      final_link_poses = poses
      if route is Some(cable) {
        final_cable_centerline = [
          cable.chords[0].start,
          ..cable.chords.map(chord => chord.end),
        ]
      }
    }
    let gaps = match route {
      None => []
      Some(cable) => {
        guard cable.length.is_finite() else { fail("Nonfinite cable length") }
        obstacles.map(group => {
          let shapes = group.map(shape => shape.place(poses))
          let mut minimum = @double.infinity
          for chord in cable.chords {
            minimum = minimum.min(
              min_cable_gap(chord, study.cable_radius_m, shapes),
            )
          }
          minimum
        })
      }
    }
    let centers = Array::makei(masses.length(), i => {
      link_world_point(poses, mass_indices[i], masses[i].point.local_m)
    })
    let loaded : Array[Double] = []
    let unloaded : Array[Double] = []
    for (index, local_axis, relevant) in joints {
      let pose = poses[index]
      let origin : Vec3 = { x: pose.x, y: pose.y, z: pose.z, }
      let axis = pose.world_basis.mul_vec3(local_axis)
      let mut self_weight = 0.0
      let mut payload = 0.0
      for i, mass in masses {
        if relevant[i] {
          let moment = axis.dot(
            centers[i].sub(origin).cross(gravity.scale(mass.mass_kg)),
          )
          if i == masses.length() - 1 {
            payload = moment
          } else {
            self_weight += moment
          }
        }
      }
      let total = self_weight + payload
      guard self_weight.is_finite() && total.is_finite() else {
        fail("Nonfinite gravity moment on \{pose.name}")
      }
      unloaded.push(self_weight)
      loaded.push(total)
    }
    samples.push({
      cable_length_m: route.map(cable => cable.length),
      cable_gaps_m: gaps,
      torque_unloaded_nm: unloaded,
      torque_loaded_nm: loaded,
    })
  })
  {
    clearance,
    cable_obstacles: study.cable_obstacles,
    cable_radius_m: study.cable_radius_m,
    cable_bend_m: study.cable_bend_m,
    torque_joints: study.torque_joints,
    payload_kg: study.payload.mass_kg,
    study_samples: samples,
    final_cable_centerline_m: final_cable_centerline,
    final_link_poses,
  }
}
