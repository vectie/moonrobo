///|
fn Builder::geom(
  self : Builder,
  node : @mjcf.Element,
  body : Int32,
) -> Unit raise {
  let (placement, size) = primitive_pose(node)
  let shape = attr(node, "type", "sphere")
  let contype = attr(node, "contype", "1")
  let affinity = attr(node, "conaffinity", "1")
  let active = contype != "0" || affinity != "0"
  if body >= 0 && active && (contype != "2" || affinity != "1") {
    self.self_collision = true
  }
  let mut axis_box = None
  if shape == "mesh" {
    guard self.meshes.get(attr(node, "mesh", "")) is Some(mesh) else {
      fail("undefined mesh")
    }
    let v : Visual = {
      body,
      placement,
      mesh,
      color: numbers(node, "rgba", 4, fallback="0.5 0.5 0.5 1"),
    }
    if attr(node, "group", "0") == "1" {
      self.visuals.push(v)
    }
    if active {
      self.collision_meshes.push(v)
    }
  } else if active {
    match shape {
      "capsule" => ()
      "plane" if body == -1 => ()
      "sphere" => {
        let radius = scalar(attr(node, "size", "0"))
        guard radius > 0 else { fail("invalid sphere radius") }
        self.pads.push({ link: body, center: placement.translation, radius, })
      }
      "box" => {
        let s = xyz(node, "size")
        guard s.x > 0 && s.y > 0 && s.z > 0 else {
          fail("invalid box half-size")
        }
        for i in 0..<8 {
          let corner = @geo.vec3(
            if i % 2 == 0 {
              -s.x
            } else {
              s.x
            },
            if i / 2 % 2 == 0 {
              -s.y
            } else {
              s.y
            },
            if i < 4 {
              -s.z
            } else {
              s.z
            },
          )
          self.pads.push({
            link: body,
            center: placement.transform_point(corner),
            radius: 0,
          })
        }
        if placement.basis == @geo.identity_basis3() {
          axis_box = Some((placement.translation, s))
        }
      }
      "cylinder" => {
        let dims = size
        guard dims[0] > 0 && dims[1] > 0 else { fail("invalid cylinder size") }
        for i in 0..<16 {
          let angle = i.to_double() * @math.PI * 0.25
          let p = @geo.vec3(
            dims[0] * @math.cos(angle),
            dims[0] * @math.sin(angle),
            if i < 8 {
              -dims[1]
            } else {
              dims[1]
            },
          )
          self.pads.push({
            link: body,
            center: placement.transform_point(p),
            radius: 0,
          })
        }
      }
      _ => fail("unsupported contact shape " + shape)
    }
  }
  let friction = match
    attr(node, "friction", "1 0.005 0.0001")
    .split(" ")
    .filter(s => !s.is_empty())
    .collect()
    .map(s => scalar(s.to_owned())) {
    [x] => @geo.vec3(x, 0.005, 0.0001)
    [x, y] => @geo.vec3(x, y, 0.0001)
    [x, y, z] => @geo.vec3(x, y, z)
    _ => fail("bad friction vector")
  }
  guard friction.x >= 0 else { fail("negative friction") }
  if active {
    self.geometries.push({
      body,
      name: attr(node, "name", ""),
      friction,
      axis_box,
    })
  }
  self.shapes.push({
    kind: shape,
    body,
    name: attr(node, "name", ""),
    group: @string.parse_int(attr(node, "group", "0")),
    placement,
    color: numbers(node, "rgba", 4, fallback="0.5 0.5 0.5 1"),
    mesh: self.meshes.get(attr(node, "mesh", "")).unwrap_or(""),
    size,
    active,
    friction: friction.x,
  })
}

///|
fn attribute_limits(
  node : @mjcf.Element,
  flag : String,
  key : String,
) -> Array[Double] raise {
  match attr(node, flag, "auto") {
    "false" => [-1.0e100, 1.0e100]
    "true" => numbers(node, key, 2)
    "auto" => numbers(node, key, 2, fallback="-1e100 1e100")
    _ => fail("invalid limit flag")
  }
}

///|
/// Read one self-contained radian model with explicit link inertias and
/// position servos. MJCF is only an input format. No plugins or includes run.
pub fn load(xml : String, resolver? : (String) -> String raise) -> Scene raise {
  guard xml.length() <= 4 * 1024 * 1024 else { fail("oversize dynamics model") }
  let root = @mjcf.parse_xml(xml)
  expand(root, resolver)
  guard root.name == "mujoco" &&
    !root.children.any(c => {
      ![
        "compiler", "asset", "worldbody", "option", "actuator", "default", "keyframe",
        "visual", "statistic", "sensor", "contact", "equality",
      ].contains(c.name)
    }) &&
    ["radian", "degree"].contains(
      attr(one(root, "compiler"), "angle", "degree"),
    ) else {
    fail("expected a supported MJCF model in degrees or radians")
  }
  let option = one(root, "option")
  let dir = attr(one(root, "compiler"), "meshdir", "")
  let meshdir = match dir {
    "" | "." | "./" => ""
    _ if !dir.contains(":") &&
      !dir.contains("\\") &&
      !dir.contains("\u0000") &&
      dir.split("/").all(p => p != "" && p != "." && p != "..") => dir + "/"
    _ => fail("invalid local mesh directory")
  }
  let dt = scalar(attr(option, "timestep", "0.002"))
  guard dt > 0 && dt <= 0.05 else { fail("invalid integration interval") }
  let b : Builder = {
    links: [],
    hinges: [],
    pads: [],
    bodies: [],
    joints: [],
    degrees: attr(one(root, "compiler"), "angle", "degree") == "degree",
    actuators: {},
    visuals: [],
    sites: [],
    geometries: [],
    meshes: {},
    collision_meshes: [],
    shapes: [],
    self_collision: false,
  }
  for mesh in items(one(root, "asset"), "mesh") {
    let file = attr(mesh, "file", "")
    let leaf = file.split("/").last().unwrap_or("")
    let id = attr(
      mesh,
      "name",
      if leaf.length() > 4 {
        leaf[:leaf.length() - 4].to_owned()
      } else {
        ""
      },
    )
    guard !id.is_empty() &&
      !file.is_empty() &&
      !b.meshes.contains(id) &&
      !mesh.attributes.contains("scale") &&
      !file.contains(":") &&
      !file.contains("\\") &&
      (file.has_suffix(".STL") || file.has_suffix(".stl")) &&
      !file.contains("\u0000") &&
      file
      .split("/")
      .all(piece => !piece.is_empty() && piece != ".." && piece != ".") else {
      fail("invalid mesh asset")
    }
    b.meshes[id] = file
  }
  let actuators = one(root, "actuator", required=true).children
  let limits : Array[(Double, Double)] = []
  for a in actuators {
    let name = attr(a, "joint", "")
    guard a.name == "position" &&
      name != "" &&
      !b.actuators.contains(name) &&
      !["gear", "timeconst", "class"].any(k => a.attributes.contains(k)) else {
      fail("expected direct position servos")
    }
    b.actuators[name] = a
    let bounds = attribute_limits(a, "ctrllimited", "ctrlrange")
    guard bounds[0] < bounds[1] else { fail("invalid servo limits") }
    limits.push((bounds[0], bounds[1]))
  }
  let world = one(root, "worldbody", required=true)
  let base = one(world, "body", required=true)
  let equalities = one(root, "equality")
  let fixed_root = match equalities.children {
    [] => false
    [weld] => {
      let name = attr(base, "name", "")
      let a = attr(weld, "body1", "world")
      let b = attr(weld, "body2", "world")
      guard weld.name == "weld" &&
        !name.is_empty() &&
        ((a == name && b == "world") || (b == name && a == "world")) &&
        weld.attributes.keys().all(k => ["body1", "body2", "name"].contains(k)) &&
        weld.children.is_empty() else {
        fail("only a rigid root-to-world weld at the initial pose is supported")
      }
      true
    }
    _ => fail("only a single root-to-world weld is supported")
  }
  let mut floor = None
  for ground in items(world, "geom") {
    let p = pose(ground)
    guard floor is None &&
      attr(ground, "type", "") == "plane" &&
      p.basis == @geo.identity_basis3() else {
      fail("expected horizontal plane")
    }
    if attr(ground, "contype", "1") != "0" ||
      attr(ground, "conaffinity", "1") != "0" {
      floor = Some(p.translation.z)
    }
    b.geom(ground, -1)
  }
  b.body(base, -1)
  let pairs = b.pair_contacts(one(root, "contact"), floor)
  let mut tree = @art.Tree::new(
    b.links,
    b.hinges,
    b.pads,
    pairs~,
    fixed_root~,
    gravity=xyz(option, "gravity", fallback="0 0 -9.81"),
    floor~,
  )
  guard b.joints.length() == actuators.length() && !actuators.is_empty() else {
    fail("actuator count mismatch")
  }
  let order : Array[Int32] = []
  for i, a in actuators {
    let name = attr(a, "joint", "")
    guard b.joints.search(name) is Some(index) else {
      fail("unknown actuator hinge")
    }
    if a.attributes.get("inheritrange") is Some(value) {
      let scale = scalar(value)
      let h = b.hinges[index]
      let center = (h.lower + h.upper) / 2
      let half = scale * (h.upper - h.lower) / 2
      guard scale > 0 && half < 1.0e90 && !a.attributes.contains("ctrlrange") else {
        fail("invalid inherited range")
      }
      limits[i] = (center - half, center + half)
    }
    order.push(index)
  }
  let p = tree.links[0].offset.translation
  let q = [p.x, p.y, p.z]
  q.append(numbers(base, "quat", 4, fallback="1 0 0 0"))
  q.append(tree.hinges.map(h => h.reference))
  let v = Array::make(q.length() - 1, 0.0)
  if actuators.any(a => a.attributes.contains("dampratio")) {
    let diagonal = tree.forward({ q, v, }).hinge_inertia()
    for i, a in actuators {
      if a.attributes.get("dampratio") is Some(text) {
        let ratio = scalar(text)
        guard ratio >= 0 && !a.attributes.contains("kv") else {
          fail("invalid damping ratio")
        }
        let j = order[i]
        let h = b.hinges[j]
        b.hinges[j] = { ..h, kd: 2.0 * ratio * (h.kp * diagonal[j]).sqrt(), }
      }
    }
    tree = @art.Tree::new(
      b.links,
      b.hinges,
      b.pads,
      pairs~,
      fixed_root~,
      gravity=tree.gravity,
      floor~,
    )
  }
  let keyframes : Map[String, (@art.State, Array[Double])] = Map([])
  for key in items(one(root, "keyframe"), "key") {
    let name = attr(key, "name", "")
    guard !keyframes.contains(name) else { fail("duplicate keyframe") }
    let q = if key.attributes.contains("qpos") {
      numbers(key, "qpos", q.length())
    } else {
      q.copy()
    }
    let v = if key.attributes.contains("qvel") {
      numbers(key, "qvel", v.length())
    } else {
      v.copy()
    }
    let ctrl = if key.attributes.contains("ctrl") {
      numbers(key, "ctrl", order.length())
    } else {
      Array::make(order.length(), 0.0)
    }
    ignore(tree.forward({ q, v, }))
    keyframes[name] = ({ q, v, }, ctrl)
  }
  {
    tree,
    bodies: b.bodies,
    joints: b.joints,
    root_name: attr(one(base, "freejoint"), "name", ""),
    initial: { q, v, },
    dt,
    order,
    limits,
    visuals: b.visuals,
    sites: b.sites,
    geometries: b.geometries,
    keyframes,
    collision_meshes: b.collision_meshes,
    packed_meshes: 0,
    shapes: b.shapes,
    meshdir,
    self_collision: b.self_collision,
  }
}
