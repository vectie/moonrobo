///|
#derive(FromJson, ToJson)
pub(all) struct ClearancePair {
  first : String
  second : String
}

///|
#derive(FromJson, ToJson)
pub(all) struct ClearanceRequest {
  tool_link : String
  joint_names : Array[String]
  pose_waypoints_rad : Array[Array[Double]]
  subdivisions : Int32
  pairs : Array[ClearancePair]
}

///|
#derive(ToJson)
pub(all) struct ClearanceSample {
  segment : Int32
  fraction : Double
  tool : ViewportLinkPose
  gaps_m : Array[Double]
}

///|
#derive(ToJson)
pub(all) struct ClearanceReport {
  robot : String
  sampling_method : String
  pairs : Array[ClearancePair]
  samples : Array[ClearanceSample]
}

///|
priv enum ClearanceShape {
  Sphere(Double)
  Box(Vec3)
}

///|
priv struct LocalClearanceShape {
  link_index : Int32
  center : Vec3
  basis : ViewportBasis
  shape : ClearanceShape
}

///|
priv struct PlacedClearanceShape {
  center : Vec3
  basis : ViewportBasis
  shape : ClearanceShape
}

///|
fn clearance_vector(text : String) -> Vec3 raise {
  guard text.split(" ").filter(part => !part.is_empty()).to_array() is [x, y, z] else {
    fail("Expected three URDF vector components")
  }
  let value : Vec3 = {
    x: @string.parse_double(x),
    y: @string.parse_double(y),
    z: @string.parse_double(z),
  }
  guard value.length_squared().is_finite() else { fail("Invalid URDF vector") }
  value
}

///|
fn check_clearance_origin(
  origin : @urdf.UrdfOrigin,
  context : String,
) -> Unit raise {
  // The viewport parser substitutes zero when a component does not parse.
  // Clearance must reject those origins before using the viewport transform.
  ignore(clearance_vector(origin.xyz))
  ignore(clearance_vector(origin.rpy))
  guard [origin.x, origin.y, origin.z, origin.roll, origin.pitch, origin.yaw].all(value => {
      value.is_finite()
    },
  ) else {
    fail("Invalid origin on \{context}")
  }
}

///|
fn check_clearance_tree(model : @urdf.UrdfModel) -> Unit raise {
  let links = Set::from_array(model.links)
  let joint_names : Set[String] = Set([])
  let children : Set[String] = Set([])
  guard links.length() == model.links.length() else {
    fail("URDF contains duplicate links")
  }
  for joint in model.joints {
    guard links.contains(joint.parent_link) &&
      links.contains(joint.child_link) &&
      !joint_names.contains(joint.name) &&
      !children.contains(joint.child_link) else {
      fail("Invalid or ambiguous joint in the clearance tree: \{joint.name}")
    }
    check_clearance_origin(joint.origin, joint.name)
    joint_names.insert(joint.name)
    children.insert(joint.child_link)
  }
  guard links.length() - children.length() == 1 else {
    fail("Clearance requires a single rooted URDF tree")
  }
}

///|
fn load_clearance_shapes(
  model : @urdf.UrdfModel,
  link : String,
) -> Array[LocalClearanceShape] raise {
  let index = link_index(model, link)
  let collisions = model.collisions.filter(collision => {
    collision.link_name == link
  })
  guard index >= 0 && !collisions.is_empty() else {
    fail("No URDF collision geometry for \{link}")
  }
  collisions.map(collision => {
    let origin = collision.origin
    check_clearance_origin(origin, link)
    let shape = match collision.geometry_kind {
      "sphere" => {
        guard collision.radius is Some(radius) &&
          radius.is_finite() &&
          radius > 0.0 else {
          fail("Invalid sphere radius on \{link}")
        }
        Sphere(radius)
      }
      "box" => {
        let half = clearance_vector(collision.size).scale(0.5)
        guard half.x.is_finite() &&
          half.y.is_finite() &&
          half.z.is_finite() &&
          half.x > 0.0 &&
          half.y > 0.0 &&
          half.z > 0.0 else {
          fail("Invalid box size on \{link}")
        }
        Box(half)
      }
      other =>
        fail(
          "Clearance requires sphere or box proxies on \{link}, received \{other}",
        )
    }
    {
      link_index: index,
      center: { x: origin.x, y: origin.y, z: origin.z, },
      basis: rpy_rotation(origin.roll, origin.pitch, origin.yaw),
      shape,
    }
  })
}

///|
fn LocalClearanceShape::place(
  self : LocalClearanceShape,
  poses : Array[ViewportLinkPose],
) -> PlacedClearanceShape raise {
  let pose = poses[self.link_index]
  let position : Vec3 = { x: pose.x, y: pose.y, z: pose.z, }
  let center = position.add(pose.world_basis.mul_vec3(self.center))
  guard center.x.is_finite() && center.y.is_finite() && center.z.is_finite() else {
    fail("Nonfinite collision center on \{pose.name}")
  }
  { center, basis: pose.world_basis.mul_basis3(self.basis), shape: self.shape, }
}

///|
fn sphere_box_gap(
  sphere : Vec3,
  radius : Double,
  box : PlacedClearanceShape,
  half : Vec3,
) -> Double {
  let delta = sphere.sub(box.center)
  let basis = box.basis
  let x = (delta.x * basis.xx + delta.y * basis.yx + delta.z * basis.zx).abs() -
    half.x
  let y = (delta.x * basis.xy + delta.y * basis.yy + delta.z * basis.zy).abs() -
    half.y
  let z = (delta.x * basis.xz + delta.y * basis.yz + delta.z * basis.zz).abs() -
    half.z
  let exterior : Vec3 = { x: x.max(0.0), y: y.max(0.0), z: z.max(0.0), }
  exterior.length() + x.max(y).max(z).min(0.0) - radius
}

///|
fn placed_gap(
  first : PlacedClearanceShape,
  second : PlacedClearanceShape,
) -> Double raise {
  let gap = match (first.shape, second.shape) {
    (Sphere(a), Sphere(b)) => first.center.sub(second.center).length() - a - b
    (Sphere(radius), Box(half)) =>
      sphere_box_gap(first.center, radius, second, half)
    (Box(half), Sphere(radius)) =>
      sphere_box_gap(second.center, radius, first, half)
    (Box(_), Box(_)) => fail("Clearance pairs require at least one sphere")
  }
  guard gap.is_finite() else { fail("Nonfinite clearance gap") }
  gap
}

///|
fn minimum_proxy_gap(
  first : Array[LocalClearanceShape],
  second : Array[LocalClearanceShape],
  poses : Array[ViewportLinkPose],
) -> Double raise {
  let mut minimum = @double.infinity
  for a in first {
    let placed = a.place(poses)
    for b in second {
      minimum = minimum.min(placed_gap(placed, b.place(poses)))
    }
  }
  minimum
}

///|
/// Sample a joint-space path against explicitly named URDF collision pairs.
/// Supports sphere–sphere and sphere–box proxies, with signed gaps in meters.
/// Each waypoint supplies every movable joint in radians.
pub fn inspect_clearance(
  model : @urdf.UrdfModel,
  request : ClearanceRequest,
) -> ClearanceReport raise {
  inspect_clearance_samples(model, request, (_, _) => ())
}

///|
fn inspect_clearance_samples(
  model : @urdf.UrdfModel,
  request : ClearanceRequest,
  observe : (Array[ViewportLinkPose], @core.TelemetryFrame) -> Unit raise,
) -> ClearanceReport raise {
  let waypoint_count = request.pose_waypoints_rad.length()
  guard waypoint_count >= 2 &&
    request.subdivisions >= 1 &&
    request.subdivisions <= 1000 &&
    waypoint_count <= 33 &&
    (waypoint_count - 1) * request.subdivisions <= 4096 &&
    !request.pairs.is_empty() &&
    request.pairs.length() <= 32 else {
    fail("Invalid clearance waypoints, sample budget or pair count")
  }
  let tool_index = link_index(model, request.tool_link)
  guard tool_index >= 0 && model.issues.is_empty() else {
    fail("Clearance requires a clean URDF and a named tool link")
  }
  check_clearance_tree(model)
  let joint_names = request.joint_names
  let movable = model.joints.filter(joint => joint.joint_type != "fixed")
  guard movable.length() == joint_names.length() else {
    fail("Supply all movable joints once")
  }
  let limits = joint_names.map(name => {
    guard joint_names.filter(other => other == name).length() == 1 &&
      @urdf.find_joint(model, name) is Some(joint) &&
      joint.joint_type != "fixed" else {
      fail("Unknown or duplicate movable joint \{name}")
    }
    guard joint.joint_type == "revolute" || joint.joint_type == "continuous" else {
      fail("Unsupported clearance joint type \{joint.joint_type}")
    }
    guard clearance_vector(joint.axis).length_squared() > 0.0 else {
      fail("Invalid axis on \{name}")
    }
    let lower = model_limit_lower(Some(joint))
    let upper = model_limit_upper(Some(joint))
    guard lower.map(x => x.is_finite()).unwrap_or(true) &&
      upper.map(x => x.is_finite()).unwrap_or(true) else {
      fail("Nonfinite limit on \{name}")
    }
    guard !((lower, upper) is (Some(lo), Some(hi)) && lo > hi) else {
      fail("Inverted limits on \{name}")
    }
    (lower, upper)
  })
  for waypoint in request.pose_waypoints_rad {
    guard waypoint.length() == limits.length() else {
      fail("Incomplete waypoint")
    }
    for i, value in waypoint {
      let (lower, upper) = limits[i]
      let state = limit_state(true, true, value, lower, upper)
      guard value.is_finite() &&
        state != "below-limit" &&
        state != "above-limit" else {
        fail("Waypoint outside the limit for \{joint_names[i]}")
      }
    }
  }
  let pairs = request.pairs.map(pair => {
    guard pair.first != pair.second else {
      fail("A clearance pair needs distinct links")
    }
    (
      load_clearance_shapes(model, pair.first),
      load_clearance_shapes(model, pair.second),
    )
  })
  let samples : Array[ClearanceSample] = []
  for segment in 0..<(waypoint_count - 1) {
    let start = request.pose_waypoints_rad[segment]
    let end = request.pose_waypoints_rad[segment + 1]
    let first_step = if segment == 0 { 0 } else { 1 }
    for step in first_step..<=request.subdivisions {
      let fraction = step.to_double() / request.subdivisions.to_double()
      let telemetry : @core.TelemetryFrame = {
        ..@core.empty_telemetry_frame(
          "clearance",
          model.robot_name,
          "offline-urdf",
          0L,
        ),
        joints: Array::makei(joint_names.length(), i => {
          name: joint_names[i],
          index: i,
          position: (1.0 - fraction) * start[i] + fraction * end[i],
          velocity: 0.0,
          torque: 0.0,
          error: None,
        }),
      }
      let poses = simulate(Some(model), telemetry).links
      guard poses.all(pose => pose.status == "posed" || pose.status == "root") else {
        fail("URDF contains an unresolved link")
      }
      guard poses.all(pose => {
        pose.x.is_finite() && pose.y.is_finite() && pose.z.is_finite()
      }) else {
        fail("URDF contains a nonfinite link position")
      }
      let gaps = pairs.map(pair => minimum_proxy_gap(pair.0, pair.1, poses))
      observe(poses, telemetry)
      samples.push({ segment, fraction, tool: poses[tool_index], gaps_m: gaps, })
    }
  }
  {
    robot: model.robot_name,
    sampling_method: "joint-space-sampled-sphere-box-v1",
    pairs: request.pairs,
    samples,
  }
}
