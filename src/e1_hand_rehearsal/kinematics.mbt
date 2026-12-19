///|
pub struct Rig {
  tree : @art.Tree
  velocity : Array[Double]
  columns : Array[Int32]
  editable : Map[String, (Int32, (Double, Double))]
  left_link : Int32
  right_link : Int32
  camera_parent : Int32
}

///|
pub type Preview = @body.Preview

///|
/// Map the recording to MoonPhys once. Replay stores XYZW, MoonPhys WXYZ.
pub fn load_rig(xml : String, names : Array[String]) -> Rig? {
  let scene = @tree.load(xml) catch { _ => return None }
  guard names.length() == 23 && scene.joints.length() == names.length() else {
    return None
  }
  guard scene.bodies.search("l_arm_elbow_yaw_link") is Some(left_link) else {
    return None
  }
  guard scene.bodies.search("r_arm_elbow_yaw_link") is Some(right_link) else {
    return None
  }
  guard scene.bodies.search(@body.e1_front().parent) is Some(camera_parent) else {
    return None
  }
  let columns = [0, 1, 2, 6, 3, 4, 5]
  let editable = Map([])
  for index, name in scene.joints {
    guard names.search(name) is Some(j) else { return None }
    columns.push(7 + j)
    if name == "waist_yaw_joint" ||
      name.has_prefix("l_arm_") ||
      name.has_prefix("r_arm_") {
      // The E1 position servos have unbounded control ranges. The physical
      // joint stops are defined on each hinge.
      let hinge = scene.tree.hinges[index]
      editable[name] = (7 + j, (hinge.lower, hinge.upper))
    }
  }
  Some({
    tree: scene.tree,
    velocity: scene.initial.v,
    columns,
    editable,
    left_link,
    right_link,
    camera_parent,
  })
}

///|
pub fn Rig::limits(self : Rig, name : String) -> (Double, Double)? {
  self.editable.get(name).map(axis => axis.1)
}

///|
/// Return an independent pose, preserving every unedited recorded value.
pub fn Rig::preview(
  self : Rig,
  row : Array[Double],
  edits : Map[String, Double],
  left : Bool,
) -> Preview? {
  guard row.length() == self.columns.length() else { return None }
  let pose = row.copy()
  for name, angle in edits {
    guard self.editable.get(name) is Some((col, (lower, upper))) &&
      angle.is_finite() else {
      return None
    }
    // A whole-body sample may include unchanged signed shoulder readings
    // beyond the assembly hinge table. A no-op must preserve that sample.
    if angle != row[col] {
      pose[col] = angle.clamp(min=lower, max=upper)
    }
  }
  let q = self.columns.map(col => pose[col])
  let motion = self.tree.forward({ q, v: self.velocity, }) catch {
    _ => return None
  }
  let index = if left { self.left_link } else { self.right_link }
  let forearm = motion.frames[index].pose
  Some(@body.Preview::{
    row: pose,
    wrist: forearm.transform_point(@geo.vec3(0, 0, -0.165)),
    point: forearm.transform_point(forearm_tip(left)),
    forearm,
  })
}

///|
// Both packed meshes share the elbow yaw link's local frame. Use the
// rounded centroid of the distal 2 mm as a reach proxy, with mirrored Y.
pub fn forearm_tip(left : Bool) -> @geo.Vec3 {
  @geo.vec3(0.028, if left { -0.040 } else { 0.040 }, -0.269)
}

///|
/// The shadow planner emits keyframes 100 ms apart. Interpolate joint
/// angles, then recompute the forearm and tip for each 20 ms tick.
pub fn Rig::between(
  self : Rig,
  a : Preview,
  b : Preview,
  part : Int32,
  left : Bool,
) -> Preview? {
  if part == 0 {
    return Some(a)
  }
  if part == 5 {
    return Some(b)
  }
  let u = part.to_double() / 5
  let row = Array::makei(a.row.length(), i => {
    a.row[i] + (b.row[i] - a.row[i]) * u
  })
  self.preview(row, {}, left)
}
