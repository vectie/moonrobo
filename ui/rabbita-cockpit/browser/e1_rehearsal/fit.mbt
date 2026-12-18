///|
/// Locally fit one forearm proxy. Keep the last improving preview even if
/// the target is outside the available reach.
fn Rig::fit(
  self : Rig,
  row : Array[Double],
  edits : Map[String, Double],
  left : Bool,
  target : @geo.Vec3,
) -> Map[String, Double] {
  let result = edits.copy()
  guard self.preview(row, edits, left) is Some(start) else { return result }
  let link = if left { self.left_link } else { self.right_link }
  let prefix = if left { "l_arm_" } else { "r_arm_" }
  let joints = self.editable
    .keys()
    .filter(name => name.has_prefix(prefix))
    .collect()
  let columns = joints.map(name => self.editable[name].0)
  // MoonPhys orders Jacobian columns by velocity. The floating base has
  // seven pose components but only six velocity components.
  let indices = columns.map(col => self.columns.search(col).unwrap() - 1)
  let mut best = start
  for _ in 0..<16 {
    let error = target.sub(best.point)
    let cost = error.length_squared()
    if cost <= 1.0e-6 {
      break
    }
    let q = self.columns.map(col => best.row[col])
    let motion = self.tree.forward({ q, v: self.velocity, }) catch {
      _ => break
    }
    let jacobian = motion.jacobian(link, best.point) catch { _ => break }
    let axes = indices.map(i => jacobian[i])
    // Damped least squares remains well-defined at a straight elbow.
    let normal = axes.map(a => axes.map(b => a.dot(b)))
    for i in 0..<axes.length() {
      normal[i][i] += 0.04 * 0.04
    }
    let rhs = axes.map(a => [a.dot(error)])
    let step = @linalg.solve(normal, rhs) catch { _ => break }
    let largest = step.fold(init=0.0, (m, x) => m.max(x[0].abs()))
    let mut scale = 0.25 / largest.max(0.25)
    // Project each candidate onto the model limits through the same
    // preview as the sliders, then test the actual forward-kinematic error.
    let trial = result.copy()
    let mut improved = false
    for _ in 0..<5 {
      for i, name in joints {
        trial[name] = best.row[columns[i]] + scale * step[i][0]
      }
      guard self.preview(row, trial, left) is Some(next) else { break }
      if target.sub(next.point).length_squared() < cost {
        best = next
        for i, name in joints {
          result[name] = next.row[columns[i]]
        }
        improved = true
        break
      }
      scale *= 0.5
    }
    if !improved {
      break
    }
  }
  result
}
