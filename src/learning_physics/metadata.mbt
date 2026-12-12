///|
fn item(v : @geo.Vec3, i : Int32) -> Double {
  match i % 3 {
    0 => v.x
    1 => v.y
    _ => v.z
  }
}

///|
fn matrix(r : @geo.Basis3, i : Int32) -> Double {
  match i % 9 {
    0 => r.xx
    1 => r.xy
    2 => r.xz
    3 => r.yx
    4 => r.yy
    5 => r.yz
    6 => r.zx
    7 => r.zy
    _ => r.zz
  }
}

///|
fn quat(r : @geo.Basis3, i : Int32) -> Double {
  let a = [
    1.0 + r.xx + r.yy + r.zz,
    1.0 + r.xx - r.yy - r.zz,
    1.0 - r.xx + r.yy - r.zz,
    1.0 - r.xx - r.yy + r.zz,
  ]
  let mut j = 0
  for k in 1..<4 {
    if a[k] > a[j] {
      j = k
    }
  }
  let d = 2.0 * a[j].sqrt()
  let q = match j {
    0 => [d / 4, (r.zy - r.yz) / d, (r.xz - r.zx) / d, (r.yx - r.xy) / d]
    1 => [(r.zy - r.yz) / d, d / 4, (r.xy + r.yx) / d, (r.xz + r.zx) / d]
    2 => [(r.xz - r.zx) / d, (r.xy + r.yx) / d, d / 4, (r.yz + r.zy) / d]
    _ => [(r.yx - r.xy) / d, (r.xz + r.zx) / d, (r.yz + r.zy) / d, d / 4]
  }
  q[i % 4]
}

///|
fn Dynamics::subtree(self : Dynamics) -> Array[@geo.Vec3] {
  if self.com is Some(cache) {
    return cache
  }
  let mass = [0.0]
  let out = [@geo.vec3(0, 0, 0)]
  for b, l in self.engine.links {
    mass.push(l.mass)
    out.push(self.motion.frames[b].pose.transform_point(l.center).scale(l.mass))
  }
  for k in 0..<self.engine.links.length() {
    let id = self.engine.links.length() - k
    let parent = self.engine.links[id - 1].parent + 1
    out[parent] = out[parent].add(out[id])
    mass[parent] += mass[id]
  }
  for i, m in mass {
    out[i] = if m > 0 {
      out[i].scale(1 / m)
    } else {
      self.motion.frames[i - 1].pose.translation
    }
  }
  self.com = Some(out)
  out
}

///|
fn Dynamics::read(d : Dynamics, f : Int32, i : Int32) -> Double {
  let root = d.motion.frames[0].pose
  let links = d.engine.links
  let order = d.model.order
  let hinges = d.engine.hinges
  let frames = d.motion.frames
  let n = order.length()
  match f {
    0 =>
      if i < d.state.q.length() {
        d.state.q[i]
      } else {
        d.state.v[i - d.state.q.length()]
      }
    1 =>
      if i < n {
        d.state.q[7 + order[i]]
      } else if i < 2 * n {
        d.state.v[6 + order[i - n]]
      } else if i < 2 * n + 3 {
        -matrix(root.basis, 6 + i - 2 * n)
      } else {
        d.state.v[i - 2 * n]
      }
    2 => d.model.limits[i].0
    3 => d.model.limits[i].1
    4 => root.translation.z
    5 => root.basis.zz
    6 => d.dt
    7 => (7 + order[i]).to_double()
    9 => (6 + order[i]).to_double()
    10 => if i == 0 { 0 } else { (links[i - 1].parent + 1).to_double() }
    11 => if i == 1 || (i > 1 && links[i - 1].hinge >= 0) { 1 } else { 0 }
    12 =>
      if i == 1 {
        0
      } else if i > 1 && links[i - 1].hinge >= 0 {
        (1 + links[i - 1].hinge).to_double()
      } else {
        -1
      }
    13 => if i < 3 { 0 } else { item(links[i / 3 - 1].offset.translation, i) }
    14 =>
      if i < 4 {
        if i == 0 {
          1
        } else {
          0
        }
      } else {
        quat(links[i / 4 - 1].offset.basis, i)
      }
    15 => if i == 0 { 0 } else { 3 }
    16 => if i == 0 { d.model.initial.q[0] } else { hinges[i - 1].reference }
    17 =>
      if i < 3 {
        if i == 2 {
          1
        } else {
          0
        }
      } else {
        item(hinges[i / 3 - 1].axis, i)
      }
    18 => if i < 3 { 0 } else { item(hinges[i / 3 - 1].anchor, i) }
    19 =>
      if i < 2 {
        if i == 0 {
          -1.0 / 0.0
        } else {
          1.0 / 0.0
        }
      } else if i % 2 == 0 {
        hinges[i / 2 - 1].lower
      } else {
        hinges[i / 2 - 1].upper
      }
    20 => if i == 0 { 0 } else { (6 + i).to_double() }
    21 => if i == 0 { 0 } else { (5 + i).to_double() }
    22 => if i < 3 { 0 } else { item(frames[i / 3 - 1].pose.translation, i) }
    23 =>
      if i < 4 {
        if i == 0 {
          1
        } else {
          0
        }
      } else {
        quat(frames[i / 4 - 1].pose.basis, i)
      }
    24 => if i == 0 { 0 } else { links[i - 1].mass }
    25 => if i < 3 { 0 } else { item(links[i / 3 - 1].center, i) }
    26 => -1
    27 => (d.model.sites[i].1 + 1).to_double()
    28 => item(d.model.sites[i / 3].2, i)
    29 => {
      let (_, b, v) = d.model.sites[i / 3]
      item(frames[b].pose.transform_point(v), i)
    }
    30 => item(d.subtree()[i / 3], i)
    31 => {
      if d.bias is None {
        d.bias = Some(d.motion.bias())
      }
      d.bias.unwrap()[i]
    }
    32 => hinges[order[i]].kp
    33 => 1
    34 => item(d.jacobian[i % d.state.v.length()], i / d.state.v.length())
    35 => item(d.engine.gravity, i)
    36 =>
      if i < 9 {
        matrix(@geo.identity_basis3(), i)
      } else {
        matrix(frames[i / 9 - 1].pose.basis, i)
      }
    37 => d.velocity[i]
    38 => {
      if !d.powered {
        return 0
      }
      if d.forces is None {
        d.forces = Some(try! d.engine.forces(d.state, d.ctrl))
      }
      d.forces.unwrap()[order[i]]
    }
    39 => hinges[order[i]].kd
    40 => hinges[order[i]].min_force
    41 => hinges[order[i]].max_force
    42 => hinges[order[i]].armature
    43 =>
      if i % 3 == 0 {
        if d.model.geometries[i / 3].body < 0 {
          d.ground
        } else {
          d.friction
        }
      } else {
        item(d.model.geometries[i / 3].friction, i)
      }
    44 => 0
    45 => if i == 0 { d.worst().0.to_double() } else { d.worst().1.to_double() }
    46 => {
      let c = d.contacts[i / 9]
      match i % 9 {
        0 => (c.a + 1).to_double()
        1 => (c.b + 1).to_double()
        2..<=4 => item(c.point, i % 9 - 2)
        5..<=7 => item(c.normal, i % 9 - 5)
        _ => c.distance
      }
    }
    _ => abort("unknown runtime field")
  }
}
