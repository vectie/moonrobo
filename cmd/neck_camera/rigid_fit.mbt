///|
/// Horn's rigid alignment of corresponding measured points (metres).
/// Use the largest algebraic eigenvalue, including for planar targets
/// whose extreme eigenvalues have the same magnitude and opposite signs.
fn rigid_fit(
  optical : Array[@geo.Vec3],
  base : Array[@geo.Vec3],
) -> (Array[Double], @geo.Transform3) raise {
  guard optical.length() == base.length() && optical.length() >= 3 else {
    fail("Provide at least three corresponding surveyed marks")
  }
  fn centroid(points : Array[@geo.Vec3]) -> @geo.Vec3 raise {
    let mean = points
      .fold(init=@geo.vec3(0, 0, 0), (a, b) => a.add(b))
      .scale(1 / points.length().to_double())
    let axis = points.fold(init=@geo.vec3(0, 0, 0), (axis, p) => {
      let d = p.sub(mean)
      if d.length_squared() > axis.length_squared() {
        d
      } else {
        axis
      }
    })
    guard points.any(p => axis.cross(p.sub(mean)).length_squared() > 1.0e-12) else {
      fail("Survey points must span at least two directions")
    }
    mean
  }
  let a = centroid(optical)
  let b = centroid(base)
  let h = Array::makei(3, _ => Array::make(3, 0.0))
  for i, p in optical {
    let d = p.sub(a)
    let e = base[i].sub(b)
    for j, x in [d.x, d.y, d.z] {
      for k, y in [e.x, e.y, e.z] {
        h[j][k] += x * y
      }
    }
  }
  let trace = h[0][0] + h[1][1] + h[2][2]
  let delta = [h[1][2] - h[2][1], h[2][0] - h[0][2], h[0][1] - h[1][0]]
  let matrix = Array::makei(4, _ => Array::make(4, 0.0))
  matrix[0][0] = trace
  for i in 0..<3 {
    matrix[i + 1][0] = delta[i]
    matrix[0][i + 1] = delta[i]
    for j in 0..<3 {
      matrix[i + 1][j + 1] = h[i][j] + h[j][i]
    }
    matrix[i + 1][i + 1] -= trace
  }
  let (w, x, y, z) = principal_quaternion(matrix)
  let rotation = @art.orientation(w, x, y, z)
  ([x, y, z, w], @geo.transform3(rotation, b.sub(rotation.mul_vec3(a))))
}

///|
/// Diagonalize the symmetric 4x4 Horn matrix with Jacobi rotations.
fn principal_quaternion(
  a : Array[Array[Double]],
) -> (Double, Double, Double, Double) {
  let v = Array::makei(4, i => {
    Array::makei(4, j => if i == j { 1.0 } else { 0.0 })
  })
  for _ in 0..<12 {
    for p in 0..<3 {
      for q in (p + 1)..<4 {
        let off = a[p][q]
        if off.abs() < 1.0e-16 {
          continue
        }
        let tau = (a[q][q] - a[p][p]) / (2 * off)
        let t = (if tau < 0 { -1.0 } else { 1.0 }) /
          (tau.abs() + (1.0 + tau * tau).sqrt())
        let c = 1.0 / (1.0 + t * t).sqrt()
        let s = t * c
        a[p][p] -= t * off
        a[q][q] += t * off
        a[p][q] = 0
        a[q][p] = 0
        for i in 0..<4 {
          if i != p && i != q {
            let x = a[i][p]
            let y = a[i][q]
            a[i][p] = c * x - s * y
            a[i][q] = s * x + c * y
            a[p][i] = a[i][p]
            a[q][i] = a[i][q]
          }
          let x = v[i][p]
          let y = v[i][q]
          v[i][p] = c * x - s * y
          v[i][q] = s * x + c * y
        }
      }
    }
  }
  let mut best = 0
  for i in 1..<4 {
    if a[i][i] > a[best][best] {
      best = i
    }
  }
  (v[0][best], v[1][best], v[2][best], v[3][best])
}
