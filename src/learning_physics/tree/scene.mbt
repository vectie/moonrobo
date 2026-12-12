///|
/// Parsing is separate from attaching validated local mesh bytes.
pub struct Scene {
  tree : @art.Tree
  bodies : Array[String]
  joints : Array[String]
  root_name : String
  initial : @art.State
  dt : Double
  order : Array[Int32]
  limits : Array[(Double, Double)]
  visuals : Array[Visual]
  sites : Array[(String, Int32, @geo.Vec3)]
  geometries : Array[Geom]
  shapes : Array[Shape]
  meshdir : String
  self_collision : Bool
  keyframes : Map[String, (@art.State, Array[Double])]
  collision_meshes : Array[Visual]
  packed_meshes : Int32
}

///|
pub struct Visual {
  body : Int32
  placement : @geo.Transform3
  mesh : String
  color : Array[Double]
}

///|
pub struct Geom {
  body : Int32
  name : String
  friction : @geo.Vec3
  axis_box : (@geo.Vec3, @geo.Vec3)?
}

///|
pub struct Shape {
  kind : String
  body : Int32
  name : String
  group : Int32
  placement : @geo.Transform3
  color : Array[Double]
  mesh : String
  size : Array[Double]
  active : Bool
  friction : Double
}

///|
fn attr(node : @mjcf.Element, key : String, fallback : String) -> String {
  node.attributes.get(key).unwrap_or(fallback)
}

///|
fn items(node : @mjcf.Element, tag : String) -> Array[@mjcf.Element] {
  node.children.filter(c => c.name == tag)
}

///|
fn one(
  node : @mjcf.Element,
  tag : String,
  required~ : Bool = false,
) -> @mjcf.Element raise {
  let matches = items(node, tag)
  guard matches.length() <= 1 && (!required || matches.length() == 1) else {
    fail("expected a single " + tag)
  }
  if matches.length() == 1 {
    matches[0]
  } else {
    @mjcf.element(tag, {})
  }
}

///|
fn scalar(text : String) -> Double raise {
  let x = @string.parse_double(text)
  guard !x.is_nan() && !x.is_inf() else { fail("invalid numeric attribute") }
  x
}

///|
fn numbers(
  node : @mjcf.Element,
  key : String,
  n : Int32,
  fallback~ : String = "",
) -> Array[Double] raise {
  let value = attr(node, key, fallback)
  let fields = value
    .replace_all(old="\n", new=" ")
    .replace_all(old="\t", new=" ")
    .replace_all(old="\r", new=" ")
    .split(" ")
    .filter(s => !s.is_empty())
    .collect()
  guard fields.length() == n else { fail("invalid width for " + key) }
  fields.map(s => scalar(s.to_owned()))
}

///|
fn xyz(
  node : @mjcf.Element,
  key : String,
  fallback~ : String = "0 0 0",
) -> @geo.Vec3 raise {
  let v = numbers(node, key, 3, fallback~)
  @geo.vec3(v[0], v[1], v[2])
}

///|
fn pose(node : @mjcf.Element) -> @geo.Transform3 raise {
  guard !["euler", "axisangle", "zaxis", "xyaxes", "fromto"].any(key => {
    node.attributes.contains(key)
  }) else {
    fail("expected quaternion orientation")
  }
  let q = numbers(node, "quat", 4, fallback="1 0 0 0")
  @geo.transform3(@art.orientation(q[0], q[1], q[2], q[3]), xyz(node, "pos"))
}

///|
priv struct Builder {
  links : Array[@art.Link]
  hinges : Array[@art.Hinge]
  pads : Array[@art.Pad]
  bodies : Array[String]
  joints : Array[String]
  degrees : Bool
  actuators : Map[String, @mjcf.Element]
  visuals : Array[Visual]
  sites : Array[(String, Int32, @geo.Vec3)]
  geometries : Array[Geom]
  shapes : Array[Shape]
  mut self_collision : Bool
  meshes : Map[String, String]
  collision_meshes : Array[Visual]
}

///|
fn Builder::hinge(self : Builder, node : @mjcf.Element) -> Int32 raise {
  let name = attr(node, "name", "")
  guard !name.is_empty() &&
    !self.joints.contains(name) &&
    attr(node, "type", "hinge") == "hinge" &&
    !node.attributes.contains("class") else {
    fail("expected unique named hinge")
  }
  guard self.actuators.get(name) is Some(a) else {
    fail("missing position actuator for " + name)
  }
  let axis = xyz(node, "axis", fallback="0 0 1")
  guard axis.length() > 1.0e-12 else { fail("empty hinge axis") }
  let range = attribute_limits(node, "limited", "range")
  let scale = if self.degrees { @math.PI / 180 } else { 1.0 }
  let effort = attribute_limits(a, "forcelimited", "forcerange")
  let joint_effort = attribute_limits(
    node, "actuatorfrclimited", "actuatorfrcrange",
  )
  let parameter = (key : String) => attr(node, key, "0")
  let id = self.joints.length()
  self.joints.push(name)
  self.hinges.push({
    axis: @geo.normalized_axis(axis),
    anchor: xyz(node, "pos"),
    reference: scalar(attr(node, "ref", "0")) * scale,
    lower: range[0] * scale,
    upper: range[1] * scale,
    damping: scalar(parameter("damping")),
    armature: scalar(parameter("armature")),
    friction_loss: scalar(parameter("frictionloss")),
    kp: scalar(attr(a, "kp", "1")),
    kd: scalar(attr(a, "kv", "0")),
    min_force: if effort[0] > joint_effort[0] {
      effort[0]
    } else {
      joint_effort[0]
    },
    max_force: if effort[1] < joint_effort[1] {
      effort[1]
    } else {
      joint_effort[1]
    },
  })
  id
}

///|
fn Builder::body(
  self : Builder,
  node : @mjcf.Element,
  parent : Int32,
) -> Unit raise {
  let id = self.links.length()
  let name = attr(node, "name", "body_" + id.to_string())
  guard id < 512 &&
    name != "" &&
    !self.bodies.contains(name) &&
    !node.attributes.contains("childclass") &&
    !node.attributes.contains("mocap") else {
    fail("invalid body " + name)
  }
  let joints = items(node, "joint")
  guard (if id == 0 {
    items(node, "freejoint").length() == 1 && joints.is_empty()
  } else {
    joints.length() <= 1 && items(node, "freejoint").is_empty()
  }) else {
    fail("expected free root and scalar hinges")
  }
  let hinge = if joints.is_empty() { -1 } else { self.hinge(joints[0]) }
  let inertial = one(node, "inertial")
  let (principal, mass, inertia) = if !inertial.attributes.is_empty() {
    (
      pose(inertial),
      scalar(attr(inertial, "mass", "0")),
      xyz(inertial, "diaginertia"),
    )
  } else if id == 0 || hinge >= 0 {
    primitive_mass(one(node, "geom", required=true))
  } else {
    (pose(inertial), 0.0, @geo.vec3(0, 0, 0))
  }
  self.links.push({
    parent,
    hinge,
    offset: pose(node),
    center: principal.translation,
    mass,
    principal: principal.basis,
    inertia,
  })
  self.bodies.push(name)
  for child in node.children {
    match child.name {
      "body" => self.body(child, id)
      "site" =>
        self.sites.push((attr(child, "name", ""), id, xyz(child, "pos")))
      "geom" => self.geom(child, id)
      "joint" | "freejoint" | "inertial" | "camera" | "light" => ()
      _ => fail("unsupported body element " + child.name)
    }
  }
}
