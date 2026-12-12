///|
/// Opaque per-model handle. No global mutable simulator or implicit fallback.
#export_name("load")
pub fn load(xml : String) -> @tree.Scene? {
  try @tree.load(xml) catch {
    _ => None
  } noraise {
    model => Some(model)
  }
}

///|
#export_name("description")
pub fn description(scene : @tree.Scene) -> String {
  let info : Json = {
    "engine": "moonphys.articulation.v1",
    "dt": scene.dt,
    "root": scene.bodies[0],
    "joints": scene.joints,
    "limits": scene.tree.hinges.map(h => [h.lower, h.upper]),
    "meshes": scene.visuals.map(v => v.mesh),
    "colors": scene.visuals.map(v => v.color),
    "colliders": scene.collision_meshes.map(v => v.mesh),
    "supports": scene.tree.pads.length(),
  }
  info.stringify()
}

///|
#export_name("attach")
pub fn attach(
  scene : @tree.Scene,
  buffers : FixedArray[Bytes],
  packed : Bool,
) -> @tree.Scene? {
  let assets = Array::makei(buffers.length(), i => (buffers[i], packed))
  try scene.attach(assets) catch {
    _ => None
  } noraise {
    model => Some(model)
  }
}

///|
/// Zero substeps is the forward kinematics path for goal and learned overlays.
/// All writable buffers are validated before any state is committed.
#export_name("advance")
pub fn advance(
  scene : @tree.Scene,
  q : FixedArray[Double],
  v : FixedArray[Double],
  command : FixedArray[Double],
  steps : Int32,
  mu : Double,
  fx : Double,
  fy : Double,
  xyz : FixedArray[Double],
  rotation : FixedArray[Double],
) -> Bool {
  let n = scene.joints.length()
  let count = scene.visuals.length()
  guard scene.tree.hulls.length() == scene.collision_meshes.length() &&
    q.length() == 7 + n &&
    v.length() == 6 + n &&
    command.length() == n &&
    xyz.length() == count * 3 &&
    rotation.length() == count * 9 &&
    steps >= 0 &&
    steps <= 4 else {
    return false
  }
  let mut state : @art.State = {
    q: Array::makei(q.length(), i => q[i]),
    v: Array::makei(v.length(), i => v[i]),
  }
  let target = Array::makei(n, i => command[i])
  for _ in 0..<steps {
    state = scene.tree.step(
      state,
      target,
      scene.dt,
      friction=mu,
      root_force=@geo.vec3(fx, fy, 0),
    ) catch {
      _ => return false
    }
  }
  let motion = scene.tree.forward(state) catch { _ => return false }
  for i, x in state.q {
    q[i] = x
  }
  for i, x in state.v {
    v[i] = x
  }
  for i, visual in scene.visuals {
    let pose = motion.frames[visual.body].pose.compose(visual.placement)
    let p = pose.translation
    xyz[3 * i] = p.x
    xyz[3 * i + 1] = p.y
    xyz[3 * i + 2] = p.z
    let r = pose.basis
    for j, value in [r.xx, r.xy, r.xz, r.yx, r.yy, r.yz, r.zx, r.zy, r.zz] {
      rotation[9 * i + j] = value
    }
  }
  true
}
