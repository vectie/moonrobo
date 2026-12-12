///|
priv struct Dynamics {
  model : @tree.Scene
  identity : String
  inspection : Bool
  mut engine : @art.Tree
  mut motion : @art.Motion
  mut state : @art.State
  mut contacts : Array[@art.Contact]
  mut saved : Array[Double]
  mut ctrl : Array[Double]
  mut friction : Double
  mut ground : Double
  mut dt : Double
  mut powered : Bool
  mut self_collision : Bool
  mut elapsed : Double
  point : Array[Double]
  mut jacobian : Array[@geo.Vec3]
  mut velocity : Array[Double]
  mut bias : Array[Double]?
  mut forces : Array[Double]?
  mut com : Array[@geo.Vec3]?
}

///|
/// Load self-contained MJCF text, with local STL or packed collision meshes
/// resolved relative to the explicitly supplied scene file when needed.
pub fn Runtime::from_scene(
  xml : String,
  scene_path? : String,
) -> Runtime raise PhysicsError {
  let path = scene_path.unwrap_or("scene.xml")
  let name = path.split("/").last().unwrap()
  let root = path[:path.length() - name.length()].to_owned()
  let included : Array[Array[String]] = []
  let model = @tree.load(xml, resolver=file => {
    guard scene_path is Some(_) else {
      fail("model include requires a scene path")
    }
    let bytes = @io.read_file_to_bytes(root + file)
    included.push([file, @artifacts.sha256(bytes)])
    @utf8.decode(bytes)
  }) catch {
    err => raise Invalid("MoonPhys scene: " + err.to_string())
  }
  guard scene_path is Some(_) || model.collision_meshes.is_empty() else {
    raise Invalid("collision meshes require a local scene path")
  }
  let buffers = []
  let files : Array[Array[String]] = []
  for mesh in model.collision_meshes {
    let (actual, packed) = asset_path(root, model.meshdir, mesh.mesh)
    let bytes = @io.read_file_to_bytes(actual) catch {
      _ => raise Invalid("missing collision mesh " + actual)
    }
    buffers.push((bytes, packed))
    files.push([actual[root.length():].to_owned(), @artifacts.sha256(bytes)])
  }
  let complete = model.attach(buffers) catch {
    err => raise Invalid("MoonPhys mesh: " + err.to_string())
  }
  let identity : Json = {
    "format": "moonrobo.moonphys-inputs.v1",
    "physics_version": "moonphys.articulation.v1",
    "scene_sha256": @artifacts.sha256(@utf8.encode(xml)),
    "body_sha256": @artifacts.sha256(@utf8.encode(Json(files).stringify())),
    "collision_meshes": files,
    "includes": included,
  }
  from_model(complete, identity.stringify(), false)
}

///|
/// Read only body transforms, principal inertias and joint metadata from a
/// vendor URDF or MJCF. It cannot open mesh files or advance dynamics.
pub fn Runtime::inspect_description(xml : String) -> Runtime raise PhysicsError {
  let model = @tree.inspect_description(xml) catch {
    err => raise Invalid("kinematic model: " + err.to_string())
  }
  let identity : Json = {
    "format": "moonrobo.moonphys-kinematics.v1",
    "source_sha256": @artifacts.sha256(@utf8.encode(xml)),
  }
  from_model(model, identity.stringify(), true)
}

///|
/// New independent state sharing the immutable source tree and collision data.
pub fn Runtime::new_instance(self : Runtime) -> Runtime raise PhysicsError {
  let d = self.backend
  from_model(d.model, d.identity, d.inspection)
}

///|
fn from_model(
  model : @tree.Scene,
  identity : String,
  inspection : Bool,
) -> Runtime raise PhysicsError {
  let motion = model.tree.forward(model.initial) catch {
    err => raise Invalid(err.to_string())
  }
  let friction = model.geometries
    .filter(g => g.body == -1)
    .get(0)
    .map(g => g.friction.x)
    .unwrap_or(1.0)
  let d : Dynamics = {
    model,
    identity,
    inspection,
    engine: model.tree,
    motion,
    state: { q: model.initial.q.copy(), v: model.initial.v.copy(), },
    contacts: motion.contacts(self_collision=model.self_collision),
    saved: [],
    ctrl: Array::make(model.order.length(), 0.0),
    friction,
    ground: friction,
    dt: model.dt,
    powered: true,
    self_collision: model.self_collision,
    elapsed: 0,
    point: [0, 0, 0],
    jacobian: [],
    velocity: [],
    bias: None,
    forces: None,
    com: None,
  }
  d.saved = d.capture()
  { backend: d, }
}

///|
/// Report packed meshes separately because their coordinates are quantized.
pub fn Runtime::physics_profile(self : Runtime) -> Json {
  let d = self.backend
  if d.inspection {
    { "engine": "moonphys.kinematics.v1", "stepping": false, "geometry": false }
  } else {
    {
      "engine": self.version(),
      "fixed_root": d.engine.fixed_root,
      "contact_model": "capsule, convex mesh, sphere, box-corner and sampled cylinder supports",
      "contact_pairs": d.engine.pairs.length(),
      "floor_pairs": d.engine.pairs.filter(p => p.a is None).length(),
      "supports": d.engine.pads.length(),
      "mesh_colliders": d.engine.hulls.length(),
      "packed_meshes": d.model.packed_meshes,
      "self_contact": "nonadjacent spheres and convex meshes plus configured pairs",
    }
  }
}

///|
fn Dynamics::replace_state(
  self : Dynamics,
  state : @art.State,
) -> Unit raise PhysicsError {
  if self.engine.fixed_root {
    guard state.q.length() >= 7 &&
      state.v.length() >= 6 &&
      state.v[:6].iter().all(x => x == 0.0) else {
      raise Invalid("fixed base velocity must be zero")
    }
    for i in 0..<7 {
      guard (state.q[i] - self.model.initial.q[i]).abs() <= 1.0e-10 else {
        raise Invalid("state changes welded base pose")
      }
    }
  }
  let motion = self.engine.forward(state) catch {
    err => raise Invalid(err.to_string())
  }
  // Work on the candidate only after validation, keeping prior state intact
  // on a malformed checkpoint or zero quaternion.
  let q = state.q
  let norm = (q[3] * q[3] + q[4] * q[4] + q[5] * q[5] + q[6] * q[6]).sqrt()
  if (norm - 1).abs() > 1.0e-14 {
    for i in 3..<7 {
      q[i] = q[i] / norm
    }
  }
  self.motion = motion
  self.state = state
  self.contacts = motion.contacts(self_collision=self.self_collision)
  self.bias = None
  self.forces = None
  self.com = None
}

///|
fn Dynamics::reset(
  self : Dynamics,
  key : String,
  friction : Double,
  unpowered : Bool,
) -> Unit raise PhysicsError {
  let (state, control) = match self.model.keyframes.get(key) {
    Some(value) => value
    None if key == "" || key == "default" =>
      (self.model.initial, Array::make(self.ctrl.length(), 0.0))
    None => raise Invalid("missing keyframe: " + key)
  }
  self.replace_state({ q: state.q.copy(), v: state.v.copy(), })
  for i, j in self.model.order {
    self.ctrl[j] = control[i]
  }
  self.friction = friction
  self.ground = friction
  self.powered = !unpowered
  self.elapsed = 0
}

///|
fn Dynamics::advance(self : Dynamics, n : Int32) -> Unit raise PhysicsError {
  let mut next = self.state
  for _ in 0..<n {
    next = self.engine.step(
      next,
      self.ctrl,
      self.dt,
      friction=self.friction,
      powered=self.powered,
      ground_friction=self.ground.max(self.friction),
      self_collision=self.self_collision,
    ) catch {
      err => raise Invalid(err.to_string())
    }
  }
  self.replace_state(next)
  self.elapsed += self.dt * n.to_double()
}

///|
/// Separate from mjSTATE_INTEGRATION. A negative marker and the version
/// prevent trying to interpret a simulator's opaque buffer as another's.
fn Dynamics::capture(self : Dynamics) -> Array[Double] {
  let result = [
    self.elapsed,
    -737.0,
    1.0,
    self.dt,
    self.friction,
    if self.powered {
      1.0
    } else {
      0.0
    },
    if self.self_collision {
      1.0
    } else {
      0.0
    },
    self.ground,
  ]
  result.append(self.state.q)
  result.append(self.state.v)
  result.append(self.ctrl)
  result
}

///|
fn Dynamics::restore(
  self : Dynamics,
  data : Array[Double],
) -> Unit raise PhysicsError {
  let q_end = 8 + self.state.q.length()
  let v_end = q_end + self.state.v.length()
  guard data.length() == v_end + self.ctrl.length() &&
    data[1] == -737 &&
    data[2] == 1 &&
    data[0] >= 0 &&
    data[3] > 0 &&
    data[4] >= 0 &&
    data[7] >= 0 &&
    (data[5] == 0 || data[5] == 1) &&
    (data[6] == 0 || data[6] == 1) &&
    data.all(x => !x.is_nan() && !x.is_inf()) else {
    raise Invalid("invalid MoonPhys integration state")
  }
  self.replace_state({
    q: data[8:q_end].to_owned(),
    v: data[q_end:v_end].to_owned(),
  })
  self.elapsed = data[0]
  self.dt = data[3]
  self.friction = data[4]
  self.ground = data[7]
  self.powered = data[5] == 1
  self.self_collision = data[6] == 1
  self.contacts = self.motion.contacts(self_collision=self.self_collision)
  self.ctrl = data[v_end:].to_owned()
}

///|
fn Dynamics::floor_distance(self : Dynamics, body : Int32) -> Double {
  guard body > 0 && self.engine.floor is Some(z) else { return 0.0 / 0.0 }
  let pose = self.motion.frames[body - 1].pose
  let mut gap = 1.0 / 0.0
  for pad in self.engine.pads {
    if pad.link == body - 1 {
      let value = pose.transform_point(pad.center).z - pad.radius - z
      if value < gap {
        gap = value
      }
    }
  }
  for h in self.engine.hulls {
    if h.link == body - 1 {
      let value = h.support(pose, @geo.vec3(0, 0, -1)).z - z
      if value < gap {
        gap = value
      }
    }
  }
  for pair in self.engine.pairs {
    if pair.a is None && pair.b.owner() == body - 1 {
      gap = gap.min(pair.b.lowest(pose) - z)
    }
  }
  gap
}

///|
fn Dynamics::worst(self : Dynamics) -> (Int32, Int32, Double) {
  let mut result = (0, 0, 0.0)
  for c in self.contacts {
    if c.a >= 0 && -c.distance > result.2 {
      result = (c.a + 1, c.b + 1, -c.distance)
    }
  }
  result
}
