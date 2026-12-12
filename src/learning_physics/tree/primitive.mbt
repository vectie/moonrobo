///|
/// MJCF capsules may name the two sphere centres instead of a midpoint,
/// rotation and half-length. Store the same local transform for replay.
fn primitive_pose(
  node : @mjcf.Element,
) -> (@geo.Transform3, Array[Double]) raise {
  let kind = attr(node, "type", "sphere")
  if node.attributes.contains("fromto") {
    guard kind == "capsule" || kind == "cylinder" else {
      fail("unsupported fromto shape")
    }
    let v = numbers(node, "fromto", 6)
    let a = @geo.vec3(v[0], v[1], v[2])
    let b = @geo.vec3(v[3], v[4], v[5])
    let d = b.sub(a)
    guard d.length() > 1.0e-12 else { fail("coincident capsule endpoints") }
    let z = @geo.vec3(0, 0, 1)
    let axis = z.cross(d)
    let rotation = if axis.length() > 1.0e-14 {
      @geo.axis_angle_basis3(
        @geo.normalized_axis(axis),
        @math.atan2(axis.length(), d.z),
      )
    } else if d.z < 0 {
      @geo.axis_angle_basis3(@geo.vec3(1, 0, 0), @math.PI)
    } else {
      @geo.identity_basis3()
    }
    let radius = scalar(attr(node, "size", "0"))
    guard radius > 0 else { fail("invalid radius") }
    return (
      @geo.transform3(rotation, a.add(b).scale(0.5)),
      [radius, d.length() / 2],
    )
  }
  let size = match kind {
    "sphere" => numbers(node, "size", 1)
    "box" | "plane" => numbers(node, "size", 3, fallback="0 0 0")
    "cylinder" | "capsule" => numbers(node, "size", 2)
    "mesh" => []
    _ => fail("unsupported shape " + kind)
  }
  guard kind == "plane" || size.all(x => x > 0) else {
    fail("invalid shape size")
  }
  (pose(node), size)
}

///|
/// Infer a single primitive's principal moments from explicit mass or density.
fn primitive_mass(
  node : @mjcf.Element,
) -> (@geo.Transform3, Double, @geo.Vec3) raise {
  let (placement, s) = primitive_pose(node)
  let kind = attr(node, "type", "sphere")
  guard kind != "mesh" && kind != "plane" else {
    fail("mesh and plane require explicit inertia")
  }
  let r = s[0]
  let h = s.get(1).unwrap_or(0)
  let ball = 4.0 / 3.0 * @math.PI * r * r * r
  let cylinder = 2.0 * @math.PI * r * r * h
  let volume = match kind {
    "sphere" => ball
    "box" => 8.0 * r * h * s[2]
    "cylinder" => cylinder
    _ => ball + cylinder
  }
  let mass = if node.attributes.get("mass") is Some(text) {
    scalar(text)
  } else {
    volume * scalar(attr(node, "density", "1000"))
  }
  guard mass > 0 else { fail("invalid inferred mass") }
  let inertia = if kind == "box" {
    let z = s[2]
    @geo.vec3(h * h + z * z, r * r + z * z, r * r + h * h).scale(mass / 3)
  } else {
    let caps = if kind == "cylinder" { 0.0 } else { mass * ball / volume }
    let shaft = mass - caps
    let xy = shaft * (3 * r * r + 4 * h * h) / 12 +
      caps * (0.4 * r * r + h * h + 0.75 * h * r)
    let z = shaft * 0.5 * r * r + caps * 0.4 * r * r
    @geo.vec3(xy, xy, z)
  }
  (placement, mass, inertia)
}

///|
fn Shape::paired(self : Shape) -> @art.PairShape raise {
  let p = self.placement
  let s = self.size
  match self.kind {
    "sphere" => Capsule(self.body, p.translation, p.translation, s[0])
    "capsule" => {
      let half = p.basis.mul_vec3(@geo.vec3(0, 0, s[1]))
      Capsule(self.body, p.translation.sub(half), p.translation.add(half), s[0])
    }
    "box" => {
      let points = Array::makei(8, i => {
        p.transform_point(
          @geo.vec3(
            if i % 2 == 0 {
              -s[0]
            } else {
              s[0]
            },
            if i / 2 % 2 == 0 {
              -s[1]
            } else {
              s[1]
            },
            if i < 4 {
              -s[2]
            } else {
              s[2]
            },
          ),
        )
      })
      Solid(@art.Hull::new(self.body, points))
    }
    _ => fail("unsupported contact pair shape " + self.kind)
  }
}

///|
fn Builder::pair_contacts(
  self : Builder,
  contact : @mjcf.Element,
  floor : Double?,
) -> Array[@art.Pair] raise {
  let pairs : Array[@art.Pair] = []
  let by_name : Map[String, Shape] = Map([])
  for g in self.shapes {
    if g.name != "" {
      guard !by_name.contains(g.name) else {
        fail("duplicate contact shape name")
      }
      by_name[g.name] = g
    }
  }
  for pair in contact.children {
    guard pair.name == "pair" &&
      by_name.get(attr(pair, "geom1", "")) is Some(x) &&
      by_name.get(attr(pair, "geom2", "")) is Some(y) else {
      fail("expected a named contact pair")
    }
    let (a, b) = if y.body < 0 { (y, x) } else { (x, y) }
    let dim = attr(pair, "condim", "3")
    guard b.body >= 0 && ["1", "3"].contains(dim) else {
      fail("unsupported contact dimension")
    }
    if a.body >= 0 {
      self.self_collision = true
    }
    pairs.push({
      a: if a.body < 0 {
        None
      } else {
        Some(a.paired())
      },
      b: b.paired(),
      sliding: dim == "3",
    })
  }
  for i, x in self.shapes {
    if x.kind != "capsule" || !x.active {
      continue
    }
    let b = x.paired()
    if floor is Some(_) {
      pairs.push({ a: None, b, sliding: true, })
    }
    for j, y in self.shapes {
      if !y.active ||
        y.body < 0 ||
        y.body == x.body ||
        self.links[y.body].parent == x.body ||
        self.links[x.body].parent == y.body ||
        (y.kind == "capsule" && j >= i) ||
        !["sphere", "capsule", "box"].contains(y.kind) {
        continue
      }
      pairs.push({ a: Some(y.paired()), b, sliding: true, })
    }
  }
  pairs
}
