///|
/// A kinematic sample with two endpoints of the visible hand segment.
pub(all) struct Preview {
  row : Array[Double]
  wrist : @geo.Vec3
  point : @geo.Vec3
  forearm : @geo.Transform3
}

///|
/// Aim between the projected wrist and tip, so a lone fingertip cannot
/// stand in for the entire segment.
pub fn Camera::hand(self : Camera, pose : Preview) -> (Double, Double)? {
  guard self.pixel(pose.wrist) is Some((x, y)) &&
    self.pixel(pose.point) is Some((u, v)) else {
    return None
  }
  Some(((x + u) / 2, (y + v) / 2))
}

///|
/// Lens center in the parent frame, in meters. Zero pitch looks along
/// parent +X, positive pitch tilts down about +Y. Pixels start at top left.
#derive(ToJson)
pub struct Mount {
  name : String
  parent : String
  origin_m : @geo.Vec3
  pitch_rad : Double
  width : Int32
  height : Int32
  fx : Double
  fy : Double
  cx : Double
  cy : Double
  source : String
}

///|
/// Optical X points right, Y down and Z forward, expressed in world axes.
#derive(ToJson)
pub struct Camera {
  eye : @geo.Vec3
  forward : @geo.Vec3
  right : @geo.Vec3
  down : @geo.Vec3
  fx : Double
  fy : Double
  cx : Double
  cy : Double
  width : Int32
  height : Int32
}

///|
/// Compose the lens with the parent's current FK pose on every frame.
pub fn Mount::at(self : Mount, parent : @geo.Transform3) -> Camera {
  let forward = parent.basis.mul_vec3(
    @geo.vec3(@math.cos(self.pitch_rad), 0, -@math.sin(self.pitch_rad)),
  )
  let right = parent.basis.mul_vec3(@geo.vec3(0, -1, 0))
  {
    eye: parent.transform_point(self.origin_m),
    forward,
    right,
    down: forward.cross(right),
    fx: self.fx,
    fy: self.fy,
    cx: self.cx,
    cy: self.cy,
    width: self.width,
    height: self.height,
  }
}

///|
/// Horizontal and vertical field of view, allowing an off-center principal point.
pub fn Camera::fov_deg(self : Camera) -> (Double, Double) {
  fn angle(size : Int32, center : Double, f : Double) -> Double {
    (@math.atan(center / f) + @math.atan((size.to_double() - center) / f)) *
    180 /
    @math.PI
  }
  (angle(self.width, self.cx, self.fx), angle(self.height, self.cy, self.fy))
}

///|
/// Retain coordinates outside the image so the controller can use the
/// signed error. Reject points behind the lens and inside the near plane.
pub fn Camera::pixel(self : Camera, point : @geo.Vec3) -> (Double, Double)? {
  let d = point.sub(self.eye)
  let z = d.dot(self.forward)
  guard z > 0.02 else { return None }
  Some(
    (
      self.cx + self.fx * d.dot(self.right) / z,
      self.cy + self.fy * d.dot(self.down) / z,
    ),
  )
}

///|
/// Test the image bounds only. This does not evaluate occlusion.
pub fn Camera::in_frame(self : Camera, point : @geo.Vec3) -> Bool {
  self.pixel(point) is Some((u, v)) &&
  u >= 0 &&
  v >= 0 &&
  u < self.width.to_double() &&
  v < self.height.to_double()
}

///|
/// Rectified E1 D455 color intrinsics. The mount remains an estimate.
pub fn e1_front() -> Mount {
  {
    name: "front_optical",
    parent: "waist_yaw_link",
    origin_m: @geo.vec3(0.110, 0, 0.549),
    pitch_rad: 20.9 * @math.PI / 180,
    width: 640,
    height: 480,
    fx: 382.87549,
    fy: 381.89377,
    cx: 317.75241,
    cy: 246.83856,
    source: "E1 rectified RGB, estimated mount",
  }
}

///|
// MoonLink R01 lens centers in MoonMold's millimeters. Wrist lens is
// 19 mm above the pitch axis, 90.3 mm below the forearm rotation joint.
fn t1_cameras() -> Array[Mount] {
  fn lens(name : String, parent : String, x : Double, z : Double) -> Mount {
    {
      name,
      parent,
      origin_m: @geo.vec3(x / 1000, 0, z / 1000),
      pitch_rad: 0,
      width: 640,
      height: 480,
      fx: 384,
      fy: 384,
      cx: 320,
      cy: 240,
      source: "MoonLink upper-body R01 lens center, assumed optics and orientation",
    }
  }
  [
    lens("front_optical", "torso_shoulder_frame", 61.5, 48),
    lens("left_wrist_optical", "left_forearm_rotation_link", 39, 19 - 90.3),
    lens("right_wrist_optical", "right_forearm_rotation_link", 39, 19 - 90.3),
  ]
}
