///|
/// One position in the model's reference vector. The common name describes
/// the role, the model name resolves it in the actual URDF or MJCF.
#derive(ToJson)
pub struct Joint {
  name : String
  model_name : String
}

///|
/// Angles are in radians. Slots follow each robot's own logical order.
/// Auxiliary grippers and the floating root are separate from body axes.
#derive(ToJson)
pub struct Body {
  platform : String
  joints : Array[Joint]
  cameras : Array[Mount]
  grippers : Array[String]
  // Whether the model axes already reflect the right arm about Y.
  mirrored_right_axes : Bool
}

///|
/// Resolve a semantic axis, e.g. e1().index("left_shoulder_roll") == Some(1).
pub fn Body::index(self : Body, name : String) -> Int32? {
  self.joints.search_by(j => j.name == name)
}

///|
fn leg(left : Bool) -> Array[Joint] {
  let side = if left { "left_" } else { "right_" }
  let model = if left { "l_leg_" } else { "r_leg_" }
  [
    "hip_yaw", "hip_roll", "hip_pitch", "knee_pitch", "ankle_pitch", "ankle_roll",
  ].map(axis => {
    let hinge = if axis == "knee_pitch" { "knee" } else { axis }
    { name: side + axis, model_name: model + hinge + "_joint", }
  })
}

///|
fn arm(left : Bool) -> Array[Joint] {
  let side = if left { "left_" } else { "right_" }
  let model = if left { "l_arm_" } else { "r_arm_" }
  [
    "shoulder_pitch", "shoulder_roll", "shoulder_yaw", "elbow_pitch", "forearm_rotation",
  ].map(axis => {
    let hinge = if axis == "forearm_rotation" { "elbow_yaw" } else { axis }
    { name: side + axis, model_name: model + hinge + "_joint", }
  })
}

///|
/// E1 uses the 23 active SDK slots. Slot 23 is reserved.
pub fn e1() -> Body {
  {
    platform: "noetix-e1",
    mirrored_right_axes: false,
    joints: [
      ..arm(true),
      ..leg(true),
      ..arm(false),
      ..leg(false),
      { name: "waist_yaw", model_name: "waist_yaw_joint", },
    ],
    cameras: [e1_front()],
    grippers: [],
  }
}

///|
/// T1 logical slots from MoonLink's joint-wiring table. Only the arm
/// subtrees have kinematics in the upper-body R01 export.
pub fn t1() -> Body {
  let joints : Array[Joint] = []
  fn add(name : String) -> Unit {
    joints.push({ name, model_name: name, })
  }
  for left in [true, false] {
    for j in leg(left) {
      add(j.name)
    }
    add(if left { "waist_yaw" } else { "waist_roll" })
  }
  for left in [true, false] {
    for j in arm(left) {
      add(j.name)
    }
    let side = if left { "left_" } else { "right_" }
    add(side + "wrist_pitch")
    add(side + "wrist_yaw")
  }
  {
    platform: "vectie-t1",
    mirrored_right_axes: true,
    joints,
    cameras: t1_cameras(),
    grippers: ["left_gripper", "right_gripper"],
  }
}
