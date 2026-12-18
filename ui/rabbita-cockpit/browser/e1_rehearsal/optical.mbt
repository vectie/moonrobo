///|
/// Only fetch the 600 KiB depth payload when the operator freezes a pair.
/// Its filename is the color PTS, including when frames were skipped.
async fn depth_at(api : String, stamp : String) -> V {
  let profile = read_observation(api + "profile.json")
  guard exists(profile) &&
    truthy(prop(profile, "rectified")) &&
    scalar(profile, "width") == 640 &&
    scalar(profile, "height") == 480 else {
    fail("D455 profile unavailable")
  }
  let response = @host.wait(() => {
    invoke(global_value("fetch"), [
      v(api + stamp + ".z16"),
      obj([("cache", v("no-store"))]),
    ])
  })
  guard truthy(prop(response, "ok")) else { fail("Depth unavailable") }
  let data = @host.wait(() => call(response, "arrayBuffer", []))
  guard scalar(data, "byteLength") == 640 * 480 * 2 else {
    fail("Incomplete depth")
  }
  obj([
    ("color", prop(profile, "color")),
    ("samples", @host.create("Uint16Array", [data])),
  ])
}

///|
fn Observation::inspect_depth(self : Observation) -> Unit {
  guard self.shadow is Some(shadow) else { return }
  let ticket = self.request
  self.measured(shadow)
  put(self.at("board"), "hidden", v(true)) |> ignore
  put(self.at("problem"), "hidden", v(true)) |> ignore
  write(self.at("source"), "Reading aligned depth…")
  @host.promise(() => {
    let result = @host.wrap_async(() => depth_at(self.api, self.stamp))
    guard self.active() && ticket == self.request else { return @host.undef() }
    guard result is Ok(data) else {
      write(
        self.at("source"),
        "Depth unavailable. Copy the depth folder from ELF and reopen.",
      )
      return @host.undef()
    }
    let lens = prop(data, "color")
    let samples = prop(data, "samples")
    shadow.plane = {
      fx: scalar(lens, "fx"),
      fy: scalar(lens, "fy"),
      cx: scalar(lens, "cx"),
      cy: scalar(lens, "cy"),
      optical_to_base: None,
      support_z_m: 0,
      depth: Some(
        Array::makei(640 * 480, i => {
          @host.number(@host.lookup(samples, v(i))).to_int()
        }),
      ),
    }
    put(self.at("board"), "className", v("")) |> ignore
    put(self.at("board"), "hidden", v(false)) |> ignore
    write(self.at("source"), "D455 · camera coordinates")
    self.pick(320, 240)
    @host.undef()
  })
  |> ignore
}
