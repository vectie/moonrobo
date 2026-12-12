///|
fn words(v : Array[Double]) -> String {
  v.map(x => x.to_string()).join(" ")
}

///|
fn multiply(a : Array[Double], b : Array[Double]) -> Array[Double] {
  [
    a[0] * b[0] - a[1] * b[1] - a[2] * b[2] - a[3] * b[3],
    a[0] * b[1] + a[1] * b[0] + a[2] * b[3] - a[3] * b[2],
    a[0] * b[2] + a[2] * b[0] + a[3] * b[1] - a[1] * b[3],
    a[0] * b[3] + a[3] * b[0] + a[1] * b[2] - a[2] * b[1],
  ]
}

///|
fn axis_quaternion(axis : Int32, angle : Double) -> Array[Double] {
  let q = [@math.cos(angle / 2), 0.0, 0.0, 0.0]
  q[axis + 1] = @math.sin(angle / 2)
  q
}

///|
fn origin(node : @mjcf.Element) -> (String, Array[Double]) raise {
  let pose = one(node, "origin")
  let angles = xyz(pose, "rpy")
  let q = multiply(
    axis_quaternion(2, angles.z),
    multiply(axis_quaternion(1, angles.y), axis_quaternion(0, angles.x)),
  )
  (words(numbers(pose, "xyz", 3, fallback="0 0 0")), q)
}

///|
/// Jacobi rotations diagonalize the full symmetric inertia tensor. Rotate
/// the inertial frame with the same right-handed basis changes so products
/// of inertia are preserved in the original body frame.
fn inertia(node : @mjcf.Element) -> @mjcf.Element raise {
  let mass = scalar(attr(one(node, "mass"), "value", ""))
  let tensor = one(node, "inertia")
  let a = ["ixx", "ixy", "ixz", "ixy", "iyy", "iyz", "ixz", "iyz", "izz"].map(k => {
    scalar(attr(tensor, k, ""))
  })
  let (pos, rotation) = origin(node)
  let mut q = rotation
  for _ in 0..<12 {
    for (i, j, k) in [(0, 1, 2), (1, 2, 0), (2, 0, 1)] {
      let ij = a[3 * i + j]
      if ij.abs() <= 1.0e-16 {
        continue
      }
      // Keep the Jacobi rotation in [-pi/4, pi/4]. Taking the larger
      // solution can repeatedly permute nearly equal principal axes.
      let phi = 0.5 * @math.atan2(2 * ij, a[3 * i + i] - a[3 * j + j])
      let angle = if phi > @math.PI / 4 {
        phi - @math.PI / 2
      } else if phi < -@math.PI / 4 {
        phi + @math.PI / 2
      } else {
        phi
      }
      let c = @math.cos(angle)
      let s = @math.sin(angle)
      for row in 0..<3 {
        let x = a[row * 3 + i]
        let y = a[row * 3 + j]
        a[row * 3 + i] = c * x + s * y
        a[row * 3 + j] = c * y - s * x
      }
      for col in 0..<3 {
        let x = a[3 * i + col]
        let y = a[3 * j + col]
        a[3 * i + col] = c * x + s * y
        a[3 * j + col] = c * y - s * x
      }
      q = multiply(q, axis_quaternion(k, angle))
    }
  }
  let diag = [a[0], a[4], a[8]]
  guard mass > 0 &&
    diag.all(x => x > 0) &&
    [a[1], a[2], a[5]].all(x => x.abs() < 1.0e-12) else {
    fail(
      "invalid URDF inertia for mass " +
      mass.to_string() +
      ", principal moments " +
      words(diag),
    )
  }
  @mjcf.element("inertial", {
    "pos": pos,
    "quat": words(q),
    "mass": mass.to_string(),
    "diaginertia": words(diag),
  })
}

///|
fn urdf_geom(
  node : @mjcf.Element,
  assets : @mjcf.Element,
  files : Map[String, String],
) -> @mjcf.Element raise {
  let (pos, q) = origin(node)
  let geom = @mjcf.element("geom", { "pos": pos, "quat": words(q) })
  let attrs = geom.attributes
  if node.name == "visual" {
    attrs["group"] = "1"
    attrs["contype"] = "0"
    attrs["conaffinity"] = "0"
    attrs["density"] = "0"
    let color = one(one(node, "material"), "color")
    attrs["rgba"] = words(numbers(color, "rgba", 4, fallback="0.5 0.5 0.5 1"))
  }
  guard one(node, "geometry").children is [shape] else {
    fail("expected single URDF shape")
  }
  attrs["type"] = shape.name
  match shape.name {
    "mesh" => {
      let path = attr(shape, "filename", "")
      guard (path.has_suffix(".STL") || path.has_suffix(".stl")) &&
        !path.contains(":") &&
        !path.contains("\\") &&
        !path.contains("\u0000") &&
        path.split("/").all(part => part != "" && part != "." && part != "..") &&
        numbers(shape, "scale", 3, fallback="1 1 1") == [1, 1, 1] else {
        fail("expected local unit scale STL")
      }
      let file = path.split("/").last().unwrap()
      let id = file[:file.length() - 4].to_owned()
      guard id != "" && files.get(id).unwrap_or(path) == path else {
        fail("ambiguous mesh name")
      }
      if !files.contains(id) {
        files[id] = path
        assets.children.push(
          @mjcf.element("mesh", {
            "name": id,
            "file": path,
            "content_type": "model/stl",
          }),
        )
      }
      attrs["mesh"] = id
    }
    "sphere" => attrs["size"] = scalar(attr(shape, "radius", "")).to_string()
    "cylinder" =>
      attrs["size"] = words([
        scalar(attr(shape, "radius", "")),
        scalar(attr(shape, "length", "")) / 2,
      ])
    "box" => attrs["size"] = words(numbers(shape, "size", 3).map(x => x / 2))
    _ => fail("unsupported URDF geometry " + shape.name)
  }
  geom
}

///|
/// Compile a single-root URDF with fixed and revolute joints. Preserve fixed
/// bodies, visual and collision origins, joint order and full inertial frames.
/// The caller attaches its own free joint, servos and scene environment.
pub fn urdf(source : String, inspection~ : Bool = false) -> String raise {
  guard source.length() <= 4 * 1024 * 1024 else { fail("oversize URDF") }
  let root = @mjcf.parse_xml(source)
  guard root.name == "robot" &&
    root.children.all(n => {
      ["link", "joint", "mujoco", "material"].contains(n.name)
    }) else {
    fail("unsupported URDF root")
  }
  let model = @mjcf.element("mujoco", { "model": attr(root, "name", "robot") })
  let assets = @mjcf.element("asset", {})
  let world = @mjcf.element("worldbody", {})
  model.children.append([
    @mjcf.element("compiler", {
      "angle": "radian",
      "meshdir": "./",
      "fusestatic": "false",
    }),
    assets,
    world,
  ])
  let files : Map[String, String] = Map([])
  let bodies : Map[String, @mjcf.Element] = Map([])
  let parents : Map[String, String] = Map([])
  let joints : Map[String, Bool] = Map([])
  for link in items(root, "link") {
    let name = attr(link, "name", "")
    guard name != "" &&
      !bodies.contains(name) &&
      bodies.length() < 512 &&
      items(link, "inertial").length() <= 1 else {
      fail("invalid URDF link")
    }
    let body = @mjcf.element("body", { "name": name })
    bodies[name] = body
    for child in link.children {
      match child.name {
        "inertial" => body.children.push(inertia(child))
        "visual" | "collision" =>
          body.children.push(urdf_geom(child, assets, files))
        _ => fail("unsupported URDF link element")
      }
    }
  }
  for joint in items(root, "joint") {
    let name = attr(joint, "name", "")
    let kind = attr(joint, "type", "")
    let parent = attr(one(joint, "parent"), "link", "")
    let child = attr(one(joint, "child"), "link", "")
    guard bodies.contains(parent) &&
      bodies.get(child) is Some(body) &&
      !parents.contains(child) &&
      name != "" &&
      !joints.contains(name) &&
      ["revolute", "fixed"].contains(kind) &&
      joint.children.all(n => {
        ["origin", "parent", "child", "limit", "axis", "dynamics"].contains(
          n.name,
        )
      }) else {
      fail("unsupported URDF joint " + name)
    }
    let mut ancestor = parent
    while parents.get(ancestor) is Some(next) {
      ancestor = next
    }
    guard ancestor != child else { fail("cycle in URDF") }
    parents[child] = parent
    joints[name] = true
    let (pos, q) = origin(joint)
    body.attributes["pos"] = pos
    body.attributes["quat"] = words(q)
    if kind == "revolute" {
      let limits = one(joint, "limit")
      let dynamics = one(joint, "dynamics")
      let effort = scalar(attr(limits, "effort", ""))
      guard effort > 0 || (inspection && effort == 0) else {
        fail("invalid URDF effort")
      }
      body.children.push(
        @mjcf.element("joint", {
          "name": name,
          "type": "hinge",
          "range": words([
            scalar(attr(limits, "lower", "")),
            scalar(attr(limits, "upper", "")),
          ]),
          "axis": words(numbers(one(joint, "axis"), "xyz", 3, fallback="1 0 0")),
          "actuatorfrcrange": words([-effort, effort]),
          "damping": scalar(attr(dynamics, "damping", "0")).to_string(),
          "frictionloss": scalar(attr(dynamics, "friction", "0")).to_string(),
        }),
      )
    }
    bodies[parent].children.push(body)
  }
  for name, body in bodies {
    if !parents.contains(name) {
      world.children.push(body)
    }
  }
  guard world.children.length() == 1 else {
    fail("expected a single connected URDF tree")
  }
  model.xml()
}
