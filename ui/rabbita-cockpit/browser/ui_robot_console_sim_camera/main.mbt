///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  put,
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  sequence,
  entries,
  spread,
  scalar,
}

///|
fn camera_scene(canvas : V, pose : V, profile : V) -> V {
  let ctx : V = call(canvas, "getContext", [v("2d")])
  let t1 : V = v(same(profile, v("vectie-t1")))
  let x : V = v(number(prop(pose, "x_mm")) / 1000.0)
  let z : V = v(number(prop(pose, "y_mm")) / 1000.0)
  let eye : V = if truthy(t1) { v(1.29) } else { v(1.51) }
  let yaw : V = v(
    number(combine(prop(pose, "yaw_deg"), prop(pose, "pan_deg"))) *
    number(prop(global_value("Math"), "PI")) /
    180.0,
  )
  let pitch : V = v(
    number(prop(pose, "tilt_deg")) *
    number(prop(global_value("Math"), "PI")) /
    180.0,
  )
  let sy : V = call(global_value("Math"), "sin", [yaw])
  let cy : V = call(global_value("Math"), "cos", [yaw])
  let sp : V = call(global_value("Math"), "sin", [pitch])
  let cp : V = call(global_value("Math"), "cos", [pitch])
  let w : V = prop(canvas, "width")
  let h : V = prop(canvas, "height")
  let focal : V = v(number(w) * 0.77)
  let sky : V = call(ctx, "createLinearGradient", [v(0), v(0), v(0), h])
  call(sky, "addColorStop", [v(0), v("#1d303c")]) |> ignore
  call(sky, "addColorStop", [v(1), v("#687b78")]) |> ignore
  put(ctx, "fillStyle", sky) |> ignore
  call(ctx, "fillRect", [v(0), v(0), w, h]) |> ignore
  let faces : V = sequence([])
  fn camera(arg_0 : V) -> V {
    let group_757 : V = arg_0
    let a : V = opt(group_757, "0")
    let b : V = opt(group_757, "1")
    let c : V = opt(group_757, "2")
    let u : V = v(number(a) - number(x))
    let v_value : V = v(number(b) - number(eye))
    let d : V = v(number(c) - number(z))
    let back : V = combine(v(number(cy) * number(d)), v(number(sy) * number(u)))
    return sequence([
      v(number(cy) * number(u) - number(sy) * number(d)),
      v(number(cp) * number(v_value) - number(sp) * number(back)),
      combine(v(number(sp) * number(v_value)), v(number(cp) * number(back))),
    ])
  }
  fn face(points : V, color : V) -> V {
    let pts : V = call(points, "map", [v(camera)])
    let clip : V = sequence([])
    let near : V = v(0.1)
    for i = v(0)
        truthy(v(number(i) < scalar(pts, "length")))
        i = v(number(i) + 1.0) {
      let a : V = lookup(pts, i)
      let b : V = lookup(
        pts,
        v(number(combine(i, v(1))).mod(scalar(pts, "length"))),
      )
      if truthy(v(number(lookup(a, v(2))) >= number(near))) {
        call(clip, "push", [a]) |> ignore
      }
      if truthy(
          v(
            !same(
              v(number(lookup(a, v(2))) >= number(near)),
              v(number(lookup(b, v(2))) >= number(near)),
            ),
          ),
        ) {
        let t : V = v(
          (number(near) - number(lookup(a, v(2)))) /
          (number(lookup(b, v(2))) - number(lookup(a, v(2)))),
        )
        call(clip, "push", [
          sequence([
            combine(
              lookup(a, v(0)),
              v((number(lookup(b, v(0))) - number(lookup(a, v(0)))) * number(t)),
            ),
            combine(
              lookup(a, v(1)),
              v((number(lookup(b, v(1))) - number(lookup(a, v(1)))) * number(t)),
            ),
            near,
          ]),
        ])
        |> ignore
      }
    }
    if truthy(v(scalar(clip, "length") < 3.0)) {
      return undef()
    }
    call(faces, "push", [
      obj([
        (
          "depth",
          v(
            number(
              call(clip, "reduce", [
                v((sum : V, p : V) => combine(sum, lookup(p, v(2)))),
                v(0),
              ]),
            ) /
            scalar(clip, "length"),
          ),
        ),
        ("color", color),
        (
          "points",
          call(clip, "map", [
            v((arg_0 : V) => {
              let group_1403 : V = arg_0
              let u : V = opt(group_1403, "0")
              let v_value : V = opt(group_1403, "1")
              let d : V = opt(group_1403, "2")
              sequence([
                combine(
                  v(number(w) / 2.0),
                  v(number(focal) * number(u) / number(d)),
                ),
                v(number(h) / 2.0 - number(focal) * number(v_value) / number(d)),
              ])
            }),
          ]),
        ),
      ]),
    ])
    |> ignore
    undef()
  }
  fn rect(x0 : V, z0 : V, x1 : V, z1 : V, y : V, color : V) -> V {
    face(
      sequence([
        sequence([x0, y, z0]),
        sequence([x1, y, z0]),
        sequence([x1, y, z1]),
        sequence([x0, y, z1]),
      ]),
      color,
    )
    |> ignore
    undef()
  }
  fn box(x0 : V, y0 : V, z0 : V, x1 : V, y1 : V, z1 : V, palette : V) -> V {
    face(
      sequence([
        sequence([x0, y0, z0]),
        sequence([x1, y0, z0]),
        sequence([x1, y1, z0]),
        sequence([x0, y1, z0]),
      ]),
      lookup(palette, v(0)),
    )
    |> ignore
    face(
      sequence([
        sequence([x0, y0, z0]),
        sequence([x0, y0, z1]),
        sequence([x0, y1, z1]),
        sequence([x0, y1, z0]),
      ]),
      lookup(palette, v(1)),
    )
    |> ignore
    face(
      sequence([
        sequence([x1, y0, z0]),
        sequence([x1, y0, z1]),
        sequence([x1, y1, z1]),
        sequence([x1, y1, z0]),
      ]),
      lookup(palette, v(2)),
    )
    |> ignore
    rect(x0, z0, x1, z1, y1, lookup(palette, v(3))) |> ignore
    undef()
  }
  let steel : V = sequence([
    v("#405760"),
    v("#344750"),
    v("#536675"),
    v("#78908d"),
  ])
  let box_color : V = if truthy(t1) {
    sequence([v("#b37841"), v("#785635"), v("#936843"), v("#c19556")])
  } else {
    sequence([v("#598788"), v("#426b70"), v("#36636a"), v("#72a09b")])
  }
  for j = v(-2.0); truthy(v(number(j) < 12.0)); j = v(number(j) + 1.0) {
    for i = v(-5.0); truthy(v(number(i) < 5.0)); i = v(number(i) + 1.0) {
      rect(
        i,
        j,
        combine(i, v(1)),
        combine(j, v(1)),
        v(0),
        if truthy(v(same(v(number(combine(i, j)).mod(2.0)), v(0)))) {
          v("#707879")
        } else {
          v("#666f71")
        },
      )
      |> ignore
    }
  }
  for j = v(-1.0); truthy(v(number(j) < 11.0)); j = v(number(j) + 1.0) {
    rect(v(-1.35), j, v(-1.29), combine(j, v(0.57)), v(0.008), v("#d6b276"))
    |> ignore
    rect(v(1.29), j, v(1.35), combine(j, v(0.57)), v(0.008), v("#d6b276"))
    |> ignore
  }
  face(
    sequence([
      sequence([v(-5.0), v(0), v(11)]),
      sequence([v(5), v(0), v(11)]),
      sequence([v(5), v(4), v(11)]),
      sequence([v(-5.0), v(4), v(11)]),
    ]),
    v("#53696b"),
  )
  |> ignore
  face(
    sequence([
      sequence([v(-5.0), v(0), v(-2.0)]),
      sequence([v(-5.0), v(0), v(11)]),
      sequence([v(-5.0), v(4), v(11)]),
      sequence([v(-5.0), v(4), v(-2.0)]),
    ]),
    v("#475c62"),
  )
  |> ignore
  face(
    sequence([
      sequence([v(5), v(0), v(-2.0)]),
      sequence([v(5), v(0), v(11)]),
      sequence([v(5), v(4), v(11)]),
      sequence([v(5), v(4), v(-2.0)]),
    ]),
    v("#628083"),
  )
  |> ignore
  box(
    v(-1.0),
    v(0),
    v(9.1),
    v(1),
    v(2.8),
    v(9.25),
    sequence([v("#283e47"), v("#32474e"), v("#354f55"), v("#638283")]),
  )
  |> ignore
  for j = v(3.3); truthy(v(number(j) < 9.0)); j = combine(j, v(2.15)) {
    box(v(-3.8), v(0), j, v(-2.2), v(0.72), combine(j, v(1.15)), steel)
    |> ignore
    box(
      v(2.12),
      v(0),
      combine(j, v(0.4)),
      v(3.55),
      v(0.88),
      combine(j, v(1.56)),
      steel,
    )
    |> ignore
    box(
      v(-3.45),
      v(0.72),
      combine(j, v(0.14)),
      v(-2.63),
      v(1.46),
      combine(j, v(0.89)),
      box_color,
    )
    |> ignore
    box(
      v(2.45),
      v(0.88),
      combine(j, v(0.55)),
      v(3.27),
      v(1.49),
      combine(j, v(1.32)),
      box_color,
    )
    |> ignore
  }
  box(
    if truthy(t1) {
      v(-0.78)
    } else {
      v(0.65)
    },
    v(0),
    v(3.8),
    if truthy(t1) {
      v(-0.3)
    } else {
      v(1.07)
    },
    v(0.44),
    v(4.21),
    box_color,
  )
  |> ignore
  call(faces, "sort", [
    v((a : V, b : V) => v(number(prop(b, "depth")) - number(prop(a, "depth")))),
  ])
  |> ignore
  for f in entries(faces) {
    call(ctx, "beginPath", []) |> ignore
    call(
      ctx,
      "moveTo",
      spread([
        v(
          call(global_value("Array"), "from", [lookup(prop(f, "points"), v(0))]),
        ),
      ]).cast(),
    )
    |> ignore
    for p in entries(call(prop(f, "points"), "slice", [v(1)])) {
      call(
        ctx,
        "lineTo",
        spread([v(call(global_value("Array"), "from", [p]))]).cast(),
      )
      |> ignore
    }
    call(ctx, "closePath", []) |> ignore
    put(ctx, "fillStyle", prop(f, "color")) |> ignore
    call(ctx, "fill", []) |> ignore
    put(ctx, "strokeStyle", v("#1b2b2f45")) |> ignore
    put(ctx, "lineWidth", v(1)) |> ignore
    call(ctx, "stroke", []) |> ignore
  }
  put(ctx, "strokeStyle", v("#f6f4d5b3")) |> ignore
  put(ctx, "lineWidth", v(1)) |> ignore
  call(ctx, "beginPath", []) |> ignore
  call(ctx, "moveTo", [v(number(w) / 2.0 - 13.0), v(number(h) / 2.0)]) |> ignore
  call(ctx, "lineTo", [v(number(w) / 2.0 - 4.0), v(number(h) / 2.0)]) |> ignore
  call(ctx, "moveTo", [combine(v(number(w) / 2.0), v(4)), v(number(h) / 2.0)])
  |> ignore
  call(ctx, "lineTo", [combine(v(number(w) / 2.0), v(13)), v(number(h) / 2.0)])
  |> ignore
  call(ctx, "moveTo", [v(number(w) / 2.0), v(number(h) / 2.0 - 13.0)]) |> ignore
  call(ctx, "lineTo", [v(number(w) / 2.0), v(number(h) / 2.0 - 4.0)]) |> ignore
  call(ctx, "moveTo", [v(number(w) / 2.0), combine(v(number(h) / 2.0), v(4))])
  |> ignore
  call(ctx, "lineTo", [v(number(w) / 2.0), combine(v(number(h) / 2.0), v(13))])
  |> ignore
  call(ctx, "stroke", []) |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([("cameraScene", v(camera_scene))])
}
