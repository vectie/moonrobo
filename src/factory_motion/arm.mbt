///|
/// The two wrists share the R04 shoulder, arm, drive and partial-mass
/// model to isolate a change to the interface. The shorter one is a
/// counterfactual, not the shoulder or mass allocation of Wrist65 R03.
priv struct Arm {
  offsets : Array[@geo.Vec3]
  axes : Array[@geo.Vec3]
  tool : @geo.Vec3
  lower : Array[Double]
  upper : Array[Double]
  ratings : Array[Double]
  drive_kg : Array[Double]
  structure_kg : Array[Double]
}

///|
fn left_arm(wrist : Int32) -> Arm {
  let x = @geo.vec3(1, 0, 0)
  let y = @geo.vec3(0, 1, 0)
  let z = @geo.vec3(0, 0, 1)
  let short = wrist == 66
  let pitch = if short { 95.0 } else { 65.0 }
  let yaw = if short { 85.0 } else { 65.0 }
  let wrist_kg = 0.349 + 0.1847676237 + 0.0068457719 + 0.022
  {
    offsets: [
      @geo.vec3(0, 0.235, 1.280),
      @geo.vec3(-0.060, 0.085, 0),
      @geo.vec3(0.120, 0, -0.090),
      @geo.vec3(0, 0, -0.245),
      @geo.vec3(0, 0, -0.125),
      @geo.vec3(0, 0, -0.090),
      if short {
        @geo.vec3(0, 0, -0.066)
      } else {
        @geo.vec3(0, -0.054, -0.110)
      },
    ],
    axes: [y, x, z, y, z, y, x],
    tool: if short {
      @geo.vec3(0, 0, -0.120)
    } else {
      @geo.vec3(0.065, 0, -0.178)
    },
    lower: [-145.0, -75, -135, -145, -165, -pitch, -yaw].map(rad),
    upper: [95.0, 120, 135, 0, 165, pitch, yaw].map(rad),
    ratings: [24, 24, 8, 24, 8, 8, 8],
    drive_kg: [0.75, 0.75, 0.349, 0.75, 0.349, wrist_kg, wrist_kg],
    // Last group = gripper, camera, W-TOOL and the two-stage adapter.
    structure_kg: [
      0.2032362555,
      0.2068964045,
      0.2502243261,
      0.1851104061,
      0.0831076202,
      0.0846357528,
      0.500 + 0.0638 + 0.1100915092 + 0.1085582306,
    ],
  }
}

///|
priv struct Pose {
  joints : Array[@geo.Vec3]
  axes : Array[@geo.Vec3]
  tip : @geo.Vec3
  basis : @geo.Basis3
}

///|
fn forward(arm : Arm, q : Array[Double]) -> Pose {
  let joints = []
  let axes = []
  let mut p = @geo.vec3(0, 0, 0)
  let mut basis = @geo.identity_basis3()
  for i, angle in q {
    p = p.add(basis.mul_vec3(arm.offsets[i]))
    joints.push(p)
    axes.push(basis.mul_vec3(arm.axes[i]))
    basis = basis.mul_basis3(@geo.axis_angle_basis3(arm.axes[i], angle))
  }
  { joints, axes, tip: p.add(basis.mul_vec3(arm.tool)), basis, }
}

///|
/// Static moment of all distal masses for each moving axis. Gravity is
/// applied at each pivot and each intervening link's approximate midpoint.
fn loaded_torque(arm : Arm, pose : Pose, kg : Double) -> Array[Double] {
  let g = @geo.vec3(0, 0, -9.80665)
  let torque = Array::make(7, 0.0)
  let mut next = pose.tip
  let mut total = kg
  let mut moment = @geo.vec3(0, 0, 0)
  for i = 6; i >= 0; i = i - 1 {
    let p = pose.joints[i]
    moment = moment.add(
      @phys.contact_torque(p, next, g.scale(total + arm.structure_kg[i] * 0.5)),
    )
    torque[i] = moment.dot(pose.axes[i])
    total += arm.drive_kg[i] + arm.structure_kg[i]
    next = p
  }
  torque
}

///|
fn angle_residual(a : @geo.Basis3, b : @geo.Basis3) -> Double {
  let trace = a.xx * b.xx +
    a.xy * b.xy +
    a.xz * b.xz +
    a.yx * b.yx +
    a.yy * b.yy +
    a.yz * b.yz +
    a.zx * b.zx +
    a.zy * b.zy +
    a.zz * b.zz
  @math.acos(((trace - 1.0) / 2.0).clamp(min=-1, max=1))
}

///|
/// Damped least squares with an active set for saturated joints. Both
/// displacement and orientation are checked after the clamped update.
fn converge(
  arm : Arm,
  goal : @geo.Vec3,
  target : @geo.Basis3,
  seed : Array[Double],
) -> Array[Double]? raise {
  let q = seed.copy()
  for _ in 0..<80 {
    let pose = forward(arm, q)
    let offset = goal.sub(pose.tip)
    let a = pose.basis
    let b = target
    if offset.length_squared() <= 0.00025 * 0.00025 &&
      angle_residual(a, b) <= rad(0.15) {
      return Some(q)
    }
    let weight = 0.18
    let spin = @geo.vec3(a.xx, a.yx, a.zx)
      .cross(@geo.vec3(b.xx, b.yx, b.zx))
      .add(@geo.vec3(a.xy, a.yy, a.zy).cross(@geo.vec3(b.xy, b.yy, b.zy)))
      .add(@geo.vec3(a.xz, a.yz, a.zz).cross(@geo.vec3(b.xz, b.yz, b.zz)))
      .scale(0.5 * weight)
    let d = [[offset.x], [offset.y], [offset.z], [spin.x], [spin.y], [spin.z]]
    let columns = Array::makei(7, i => {
      let axis = pose.axes[i]
      let j = axis.cross(pose.tip.sub(pose.joints[i]))
      [j.x, j.y, j.z, weight * axis.x, weight * axis.y, weight * axis.z]
    })
    let delta = Array::make(7, 0.0)
    for _ in 0..<7 {
      let jjt = Array::makei(6, r => {
        Array::makei(6, c => {
          let mut sum = if c == r { 0.00012 } else { 0.0 }
          for col in columns {
            sum += col[r] * col[c]
          }
          sum
        })
      })
      let dual = @linalg.solve(jjt, d)
      let mut saturated = false
      for i, col in columns {
        let mut value = 0.0
        for j in 0..<6 {
          value += col[j] * dual[j][0]
        }
        if (value < 0 && q[i] <= arm.lower[i] + 1.0e-8) ||
          (value > 0 && q[i] >= arm.upper[i] - 1.0e-8) {
          columns[i] = Array::make(6, 0.0)
          value = 0.0
          saturated = true
        }
        delta[i] = value
      }
      if !saturated {
        break
      }
    }
    let mut change = 0.0
    for i in 0..<7 {
      let new_value = (q[i] + delta[i].clamp(min=-0.23, max=0.23)).clamp(
        min=arm.lower[i],
        max=arm.upper[i],
      )
      change += (q[i] - new_value).abs()
      q[i] = new_value
    }
    if change < 1.0e-7 {
      break
    }
  }
  None
}
