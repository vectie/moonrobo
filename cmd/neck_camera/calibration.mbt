///|
#derive(FromJson)
priv struct Lens {
  fx : Double
  fy : Double
  cx : Double
  cy : Double
}

///|
priv struct DepthFrame {
  stamp : String
  lens : Lens
  data : Bytes
}

///|
async fn load_depth(root : String, frame : Int32) -> DepthFrame {
  let meta = @fs.read_file("\{root}/media/imports/\{frame}.json").json()
  guard meta
    is {
      "camera_us": String(stamp),
      "depth_us": String(_),
      "gap": False,
      "pose": Object(_),
      ..
    } else {
    fail("Choose a paired RGB-D frame with measured joints")
  }
  let profile = @fs.read_file("\{root}/depth/profile.json").json()
  guard profile
    is { "rectified": True, "width": 640, "height": 480, "color": color, .. } else {
    fail("Expected rectified D455 color")
  }
  let lens : Lens = @json.from_json(color)
  let data = @fs.read_file("\{root}/depth/\{stamp}.z16").binary()
  guard data.length() == 640 * 480 * 2 && lens.fx > 0 && lens.fy > 0 else {
    fail("Invalid registered depth or focal length")
  }
  { stamp, lens, data, }
}

///|
fn DepthFrame::mm(self : DepthFrame, i : Int32) -> Int32 {
  self.data[2 * i].to_int() + (self.data[2 * i + 1].to_int() << 8)
}

///|
fn DepthFrame::point(self : DepthFrame, u : Int32, v : Int32) -> @geo.Vec3? {
  guard u >= 0 && v >= 0 && u < 640 && v < 480 else { return None }
  let z = self.mm(v * 640 + u).to_double() / 1000
  guard z > 0 else { return None }
  let k = self.lens
  Some(
    @geo.vec3(
      (u.to_double() - k.cx) * z / k.fx,
      (v.to_double() - k.cy) * z / k.fy,
      z,
    ),
  )
}

///|
/// Fit y = ax + bz + c over a manually selected clear patch of floor.
/// The camera's +Y points down. This alone cannot locate the base.
fn DepthFrame::floor_plane(
  self : DepthFrame,
  x0 : Int32,
  y0 : Int32,
  x1 : Int32,
  y1 : Int32,
) -> Json raise {
  guard x0 >= 0 && y0 >= 0 && x0 < x1 && y0 < y1 && x1 < 640 && y1 < 480 else {
    fail("Select a clear floor rectangle inside 640 x 480")
  }
  let points = []
  for v = y0; v <= y1; v = v + 6 {
    for u = x0; u <= x1; u = u + 6 {
      if self.point(u, v) is Some(p) {
        points.push(p)
      }
    }
  }
  let fit = @linalg.least_squares(
    points.map(p => [p.x, p.z, 1.0]),
    points.map(p => [p.y]),
  )
  guard fit.rank == 3 else { fail("Insufficient floor points") }
  let normal = @geo.vec3(fit.solution[0][0], -1, fit.solution[1][0])
  let up = normal.scale(1 / normal.length())
  let height = fit.solution[2][0] / normal.length()
  {
    "camera_us": Json(self.stamp),
    "samples": Json(points.length()),
    "optical_up": Json([up.x, up.y, up.z]),
    "height_m": Json(height),
    "abs_residual_mm": timing_percentiles(
      points.map(p => (up.dot(p) + height).abs() * 1000),
    ),
  }
}

///|
#derive(FromJson)
priv struct SurveyMark {
  u : Int32
  v : Int32
  base_m : Array[Double]
}

///|
#derive(FromJson)
priv struct Survey {
  camera_us : String
  stationary : Bool
  support_z_m : Double
  marks : Array[SurveyMark]
}

///|
fn DepthFrame::register(self : DepthFrame, survey : Survey) -> Json raise {
  guard survey.stationary && survey.camera_us == self.stamp else {
    fail("Survey must describe this exact stationary frame")
  }
  let camera = []
  let base = []
  for mark in survey.marks {
    guard mark.base_m is [x, y, z] && self.point(mark.u, mark.v) is Some(point) else {
      fail("Missing depth or base XYZ at (\{mark.u}, \{mark.v})")
    }
    camera.push(point)
    base.push(@geo.vec3(x, y, z))
  }
  let (xyzw, transform) = rigid_fit(camera, base)
  let t = transform.translation
  let errors = Array::makei(camera.length(), i => {
    transform.transform_point(camera[i]).sub(base[i]).length() * 1000
  })
  let k = self.lens
  {
    "camera_us": Json(self.stamp),
    "pose_us": Json(self.stamp),
    "stationary": true,
    "fx": Json(k.fx),
    "fy": Json(k.fy),
    "cx": Json(k.cx),
    "cy": Json(k.cy),
    "optical_to_base_xyzw": Json(xyzw),
    "origin_m": Json([t.x, t.y, t.z]),
    "support_z_m": Json(survey.support_z_m),
    "fit_errors_mm": Json(errors),
    "aligned_mm": Json(Array::makei(640 * 480, i => self.mm(i))),
  }
}

///|
async fn calibrate(args : ArrayView[String]) -> Unit {
  match args {
    ["--fit-floor", root, id, x0, y0, x1, y1] => {
      let frame = load_depth(root, @string.parse_int(id))
      println(
        frame
        .floor_plane(
          @string.parse_int(x0),
          @string.parse_int(y0),
          @string.parse_int(x1),
          @string.parse_int(y1),
        )
        .stringify(),
      )
    }
    ["--fit-base", root, id, path, output] => {
      let frame = load_depth(root, @string.parse_int(id))
      let survey : Survey = @json.from_json(@fs.read_file(path).json())
      let result = frame.register(survey)
      @fs.write_file(output, result.stringify(), create_mode=CreateNew)
      if result is { "fit_errors_mm": errors, .. } {
        println("Fit residuals in survey order (mm) \{errors.stringify()}")
      }
    }
    _ =>
      fail(
        "Use --fit-floor CAPTURE FRAME X0 Y0 X1 Y1 or --fit-base CAPTURE FRAME SURVEY.json NEW.json",
      )
  }
}
