///|
/// World is body zero and the six-DoF root is joint zero.
fn count_native(rt : Runtime, field : Int32) -> Int32 {
  let d = rt.backend
  match field {
    0 => d.state.q.length()
    1 => d.state.v.length()
    2 => 0
    3 => d.ctrl.length()
    4 => d.saved.length()
    5 => d.contacts.length()
    6 => 1 + d.model.bodies.length()
    7 => 1 + d.model.joints.length()
    8 => d.model.sites.length()
    9 => d.model.geometries.length()
    _ => abort("invalid dimension selector")
  }
}

///|
fn name_native(rt : Runtime, index : Int32) -> Bytes {
  let d = rt.backend

  @utf8.encode(
    match index {
      -1 => "moonphys.articulation.v1"
      0..<=999999 => d.model.joints[d.model.order[index]]
      1000000 => "world"
      1000001..<=1999999 => d.model.bodies[index - 1000001]
      2000000 => d.model.root_name
      2000001..<=2999999 => d.model.joints[index - 2000001]
      3000000..<=3999999 => d.model.sites[index - 3000000].0
      _ => d.model.geometries[index - 4000000].name
    },
  )
}

///|
fn Dynamics::configure(
  self : Dynamics,
  links : Array[@art.Link],
  hinges : Array[@art.Hinge],
) -> Unit raise PhysicsError {
  let tree = @art.Tree::new(
    links,
    hinges,
    self.engine.pads,
    hulls=self.engine.hulls,
    pairs=self.engine.pairs,
    gravity=self.engine.gravity,
    floor=self.engine.floor,
    fixed_root=self.engine.fixed_root,
  ) catch {
    err => raise Invalid(err.to_string())
  }
  self.engine = tree
  self.replace_state(self.state)
}

///|
fn set_native(rt : Runtime, field : Int32, i : Int32, value : Double) -> Unit {
  let d = rt.backend

  match field {
    0 => {
      d.ctrl[d.model.order[i]] = value
      d.forces = None
    }
    1 => d.state.v[6 + d.model.order[i]] = value
    2 => {
      d.state.q[i] = value
      try! d.replace_state(d.state)
    }
    4 => {
      d.friction = value
      d.ground = value
    }
    12 => d.ground = value
    10 => d.dt = value
    11 => {
      d.self_collision = value != 0
      d.contacts = d.motion.contacts(self_collision=d.self_collision)
    }
    14 => d.point[i] = value
    15 =>
      d.jacobian = if i == 0 {
        Array::make(d.state.v.length(), @geo.vec3(0, 0, 0))
      } else {
        try! d.motion.jacobian(
          i - 1,
          @geo.vec3(d.point[0], d.point[1], d.point[2]),
        )
      }
    16 =>
      if i == 0 {
        d.velocity = Array::make(6, 0.0)
      } else {
        let frame = d.motion.frames[i - 1]
        let w = frame.angular
        let v = frame.velocity.add(
          w.cross(frame.pose.basis.mul_vec3(d.engine.links[i - 1].center)),
        )
        d.velocity = [w.x, w.y, w.z, v.x, v.y, v.z]
      }
    17 => {
      d.powered = true
      d.forces = None
    }
    _ => abort("invalid native physics mutation")
  }
}

///|
fn value_native(rt : Runtime, field : Int32, index : Int32) -> Double {
  let d = rt.backend
  d.read(field, index)
}
