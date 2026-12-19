///|
/// Both the preflight recorder and the SDK snapshot report radians.
/// Use the declared motor ID even when a capture was sorted for display.
/// For example, measured_pose_rad(frame)[1] is the left shoulder roll.
pub fn measured_pose_rad(frame : Json) -> Array[Double] raise {
  let (rows, field) = match frame {
    { "last_motors": Array(rows), .. } => (rows, "pos")
    { "joints": Array(rows), .. } => (rows, "position")
    _ => fail("expected last_motors or joints in the E1 reading")
  }
  let angles : Map[Int32, Double] = Map([])
  for row in rows {
    guard row is Object(motor) && motor.get("motor_id") is Some(key) else {
      fail("missing E1 motor_id")
    }
    let id : Int32 = @json.from_json(key)
    if id == @e1_pose.JOINT_COUNT {
      continue
    }
    guard id >= 0 && id < @e1_pose.JOINT_COUNT && !angles.contains(id) else {
      fail("duplicate or unknown E1 motor \{id}")
    }
    guard motor.get(field) is Some(value) else {
      fail("missing \{field} for E1 motor \{id}")
    }
    angles[id] = @json.from_json(value)
  }
  Array::makei(@e1_pose.JOINT_COUNT, id => {
    guard angles.get(id) is Some(angle) else { fail("missing E1 motor \{id}") }
    angle
  })
}

///|
/// Calculate the nearest in-range pose from a saved E1 reading.
/// Optional limits use RoboBook joint names, for example
/// `{"limits_deg":{"arm_l2_joint":[-5,100]}}`. They apply only to this calculation.
pub fn boundary_pose_report(
  profile : @core.RobotProfile,
  frame : Json,
  limits? : Json,
) -> Json raise {
  guard profile.platform == "noetix-e1" else { fail("expected an E1 RoboBook") }
  let measured = measured_pose_rad(frame)
  let names : Map[Int32, String] = Map([])
  let ids : Map[String, Int32] = Map([])
  for joint in profile.joints {
    if joint.index >= 0 && joint.index < @e1_pose.JOINT_COUNT {
      names[joint.index] = joint.name
      ids[joint.name] = joint.index
    }
  }
  guard names.length() == @e1_pose.JOINT_COUNT && ids.length() == names.length() else {
    fail("expected all 23 E1 joints in the RoboBook")
  }
  let custom : Map[String, (Double, Double)] = match limits {
    None => {}
    Some({ "limits_deg": ranges, .. }) => @json.from_json(ranges)
    Some(_) => fail("expected limits_deg keyed by E1 joint name")
  }
  let limits_deg : Map[Int32, (Double, Double)] = Map([])
  for name, bounds in custom {
    guard ids.get(name) is Some(id) else {
      fail("unknown or reserved E1 joint \{name}")
    }
    limits_deg[id] = bounds
  }
  let bounded = @e1_pose.nearest_pose_rad(measured, limits_deg~)
  let changed : Array[Json] = []
  for id, angle in measured {
    if bounded[id] == angle {
      continue
    }
    let bounds = limits_deg
      .get(id)
      .unwrap_or(@e1_pose.sdk_travel_deg(id).unwrap())
    changed.push({
      "motor_id": Json(id),
      "name": Json(names[id]),
      "from_deg": Json(angle / @e1_pose.RAD_PER_DEG),
      "to_deg": Json(if bounded[id] > angle { bounds.0 } else { bounds.1 }),
      "delta_deg": Json((bounded[id] - angle) / @e1_pose.RAD_PER_DEG),
      "range_deg": Json(bounds),
      "source": if limits_deg.contains(id) {
        "custom"
      } else {
        "sdk"
      },
    })
  }
  {
    "robot_id": Json(profile.id),
    "published": false,
    "custom_limits_deg": Json(custom),
    "changed": Json(changed),
    "measured_rad_sdk_order": Json(measured),
    "bounded_rad_sdk_order": Json(bounded),
  }
}
