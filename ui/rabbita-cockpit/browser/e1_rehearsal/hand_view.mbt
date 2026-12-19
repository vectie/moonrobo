///|
/// A second view of the same MoonRend scene. Match the rectified sensor's
/// principal point and unequal focal lengths, independent of panel size.
fn HandCamera::view(self : HandCamera, rend : V) -> V {
  let fov = 2.0 * @math.atan(240.0 / self.fy) * 180 / @math.PI
  let camera = make(prop(rend, "PerspectiveCamera"), [
    v(fov),
    v(640.0 / 480),
    v(0.02),
    v(40),
  ])
  call_void(camera, "setViewOffset", [
    v(640),
    v(480),
    v(320.0 - self.cx),
    v(240.0 - self.cy),
    v(640),
    v(480),
  ])
  put(camera, "aspect", v(640.0 / 480 * self.fy / self.fx)) |> ignore
  call_void(camera, "updateProjectionMatrix", [])
  place(prop(camera, "position"), self.eye)
  place(prop(camera, "up"), self.down.scale(-1))
  let p = self.eye.add(self.forward)
  call_void(camera, "lookAt", [v(p.x), v(p.y), v(p.z)])
  camera
}

///|
/// Copy the eye pass before the normal orbit pass presents the same pose.
/// Leave the measured JPEG untouched and exclude the blue reach marker.
fn Observation::draw_hand(self : Observation, camera : V) -> Unit {
  let renderer = prop(self.viewer, "renderer")
  call_void(renderer, "render", [prop(self.viewer, "scene"), camera])
  let context = call(self.at("eye"), "getContext", [v("2d")])
  call_void(context, "drawImage", [
    prop(self.viewer, "canvas"),
    v(0),
    v(0),
    v(640),
    v(480),
  ])
}

///|
fn Observation::show_eye(self : Observation, enabled : Bool) -> Unit {
  put(self.at("eye-panel"), "hidden", v(!enabled)) |> ignore
  put(self.at("image"), "hidden", v(enabled)) |> ignore
}
