///|
priv struct T1 {
  body : @body.Body
  model : @urdf.UrdfModel
  start : Array[Double]
  limits : Map[String, (Double, Double)]
}

///|
fn T1::load(xml : String, pose : Json) -> T1 raise {
  let model = @urdf.parse(xml)
  let body = @body.t1()
  guard model.robot_name == "vectie_t1_upper_body_r01" &&
    model.issues.is_empty() &&
    pose
    is {
      "revision": "t1-upper-body-r01",
      "left_deg": left,
      "right_deg": right,
      ..
    } else {
    fail("expected MoonLink upper-body R01 and its pose")
  }
  let start = Array::make(body.joints.length(), 0.0)
  let limits : Map[String, (Double, Double)] = Map([])
  for (side, value) in [("left_", left), ("right_", right)] {
    let angles : Array[Double] = @json.from_json(value)
    guard angles.length() == 7 &&
      body.index(side + "shoulder_pitch") is Some(first) else {
      fail("expected seven T1 arm angles")
    }
    for i, angle in angles {
      let j = body.joints[first + i]
      guard @urdf.find_joint(model, j.model_name)
        is Some(
          {
            joint_type: "revolute",
            limit: Some({ lower: Some(lo), upper: Some(hi), .. }),
            ..
          },
        ) else {
        fail("missing T1 joint or limits for \{j.name}")
      }
      limits[j.name] = (lo, hi)
      start[first + i] = angle * @math.PI / 180
    }
  }
  { body, model, start, limits, }
}

///|
// Keep the full vector in T1 logical order. URDF joins by name, independent
// of the order of XML tags. Reuse the same FK as the wrist clearance study.
fn T1::frames(self : T1, row : Array[Double]) -> Map[String, @geo.Transform3]? {
  guard row.length() == self.body.joints.length() else { return None }
  let telemetry : @core.TelemetryFrame = {
    ..@core.empty_telemetry_frame(
      "look-at-hand",
      self.model.robot_name,
      "offline-urdf",
      0L,
    ),
    joints: self.body.joints.mapi((i, j) => {
      name: j.model_name,
      index: i,
      position: row[i],
      velocity: 0,
      torque: 0,
      error: None,
    }),
  }
  let poses = @viewport.simulate(Some(self.model), telemetry)
  let frames = Map([])
  for p in poses.links {
    guard p.status == "posed" || p.status == "root" else { return None }
    frames[p.name] = @geo.transform3(p.world_basis, @geo.vec3(p.x, p.y, p.z))
  }
  Some(frames)
}

///|
impl @body.Kinematics for T1 with fn cameras(self, row) {
  guard self.frames(row) is Some(frames) else { return None }
  let views = []
  for mount in self.body.cameras {
    guard frames.get(mount.parent) is Some(parent) else { return None }
    views.push(mount.at(parent))
  }
  Some(views)
}

///|
impl @body.Kinematics for T1 with fn preview(self, row, edits, left) {
  let pose = row.copy()
  guard pose.length() == self.body.joints.length() else { return None }
  for name, value in edits {
    guard self.body.index(name) is Some(i) &&
      self.limits.get(name) is Some((lo, hi)) else {
      return None
    }
    pose[i] = value.clamp(min=lo, max=hi)
  }
  let side = if left { "left_" } else { "right_" }
  guard self.frames(pose) is Some(frames) &&
    frames.get(side + "forearm_rotation_link") is Some(forearm) &&
    frames.get(side + "wrist_yaw_link") is Some(wrist) &&
    frames.get(side + "tool_center") is Some(tip) else {
    return None
  }
  Some({ row: pose, point: tip.translation, wrist: wrist.translation, forearm, })
}
