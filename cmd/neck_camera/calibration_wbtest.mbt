///|
test "planar markers recover camera origin and rotation including half turns" {
  let points = [
    @geo.vec3(-0.2, -0.1, 0.7),
    @geo.vec3(0.2, -0.1, 0.7),
    @geo.vec3(0.2, 0.12, 0.7),
    @geo.vec3(-0.2, 0.12, 0.7),
  ]
  let t = @geo.vec3(0.04, 0.08, 0.52)
  for
    basis in [
      @art.orientation(0, 1, 0, 0),
      @art.orientation(0.5, -0.5, 0.5, -0.5),
      @geo.axis_angle_basis3(@geo.normalized_axis(@geo.vec3(1, 2, 3)), 1.75),
    ] {
    let reference = @geo.transform3(basis, t)
    let (xyzw, actual) = rigid_fit(
      points,
      points.map(p => reference.transform_point(p)),
    )
    let imported = @art.orientation(xyzw[3], xyzw[0], xyzw[1], xyzw[2])
    let check = @geo.vec3(0.45, 0.06, 1.37)
    assert_true(actual.translation.sub(t).length() < 1.0e-9)
    assert_true(
      imported.mul_vec3(check).sub(basis.mul_vec3(check)).length() < 1.0e-9,
    )
  }
  let line = [t, t.scale(2), t.scale(3)]
  assert_true(
    (Some(rigid_fit(line, points[:3].to_owned())) catch { _ => None }) is None,
  )
  assert_true(
    (Some(rigid_fit(points[:3].to_owned(), line)) catch { _ => None }) is None,
  )
}

///|
test "stationary survey lifts registered millimetres and preserves missing samples" {
  let frame : DepthFrame = {
    stamp: "111",
    lens: { fx: 400, fy: 400, cx: 320, cy: 240, },
    data: Bytes::makei(640 * 480 * 2, i => {
      if i < 2 {
        0
      } else if i % 2 == 0 {
        232
      } else {
        3
      }
    }),
  }
  let survey : Survey = {
    camera_us: frame.stamp,
    stationary: true,
    support_z_m: -0.25,
    marks: [
      { u: 280, v: 200, base_m: [1, 0.1, 0.6], },
      { u: 360, v: 200, base_m: [1, -0.1, 0.6], },
      { u: 280, v: 280, base_m: [1, 0.1, 0.4], },
      { u: 360, v: 280, base_m: [1, -0.1, 0.4], },
    ],
  }
  guard frame.register(survey)
    is {
      "camera_us": "111",
      "pose_us": "111",
      "stationary": True,
      "aligned_mm": Array(samples),
      "origin_m": origin,
      "fit_errors_mm": errors,
      ..
    } else {
    fail("Missing registered plane")
  }
  assert_eq(samples.length(), 640 * 480)
  assert_true(samples[0] is 0 && samples[1] is 1000)
  let t : Array[Double] = @json.from_json(origin)
  assert_true(t[0].abs() + t[1].abs() + (t[2] - 0.5).abs() < 1.0e-9)
  let residuals : Array[Double] = @json.from_json(errors)
  assert_true(residuals.all(x => x < 1.0e-8))
  assert_true(
    (Some(frame.register({ ..survey, camera_us: "112", })) catch { _ => None })
    is None,
  )
  assert_true(
    (Some(frame.register({ ..survey, stationary: false, })) catch { _ => None })
    is None,
  )
  let missing = { ..survey.marks[0], u: 0, v: 0, }
  assert_true(
    (Some(frame.register({ ..survey, marks: [missing, ..survey.marks], })) catch {
      _ => None
    })
    is None,
  )
}

///|
test "floor fit estimates perpendicular camera height independently from base" {
  let frame : DepthFrame = {
    stamp: "222",
    lens: { fx: 400, fy: 400, cx: 320, cy: 240, },
    data: Bytes::makei(640 * 480 * 2, i => {
      let v = i / 1280
      let z = 400000 / (v - 240).max(10)
      (if i % 2 == 0 { z % 256 } else { z >> 8 }).to_byte()
    }),
  }
  guard frame.floor_plane(120, 310, 530, 460)
    is {
      "height_m": Number(h, ..),
      "abs_residual_mm": { "p95": Number(p95, ..), .. },
      ..
    } else {
    fail("Missing plane")
  }
  assert_true((h - 1).abs() < 0.001 && p95 < 0.6)
}
