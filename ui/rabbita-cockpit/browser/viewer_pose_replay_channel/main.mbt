///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  exists,
  opt,
  call,
  invoke,
  make,
  put,
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_lookup,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let k_pose_replay_format : Ref[V] = Ref(undef())

///|
let k_pose_replay_limits : Ref[V] = Ref(undef())

///|
let validated_clips : Ref[V] = Ref(undef())

///|
let validated_models : Ref[V] = Ref(undef())

///|
let k_track_kinds : Ref[V] = Ref(undef())

///|
fn fail(path : V, reason : V) -> V {
  return throw_value(
    make(global_value("Error"), [
      v("Invalid pose replay: " + string(path) + " " + string(reason)),
    ]),
  )
}

///|
fn record(value : V, path : V) -> V {
  if truthy(
      fallback(
        fallback(v(!truthy(value)), () => {
          v(!same(v(type_name(value)), v("object")))
        }),
        () => call(global_value("Array"), "isArray", [value]),
      ),
    ) {
    fail(path, v("must be an object")) |> ignore
  }
  return value
}

///|
fn text(value : V, path : V, arg_2 : V) -> V {
  let max_length : V = default_value(arg_2, () => v(256))
  if truthy(
      fallback(
        fallback(
          fallback(v(!same(v(type_name(value)), v("string"))), () => {
            v(!truthy(prop(value, "length")))
          }),
          () => v(scalar(value, "length") > number(max_length)),
        ),
        () => {
          call(
            make(global_value("RegExp"), [v("[\\u0000-\\u001f]"), v("u")]),
            "test",
            [value],
          )
        },
      ),
    ) {
    fail(
      path,
      v("must be a nonempty, bounded string without control characters"),
    )
    |> ignore
  }
  return value
}

///|
fn finite(value : V, path : V, arg_2 : V, arg_3 : V) -> V {
  let min : V = default_value(arg_2, () => v(-1000000000.0))
  let max : V = default_value(arg_3, () => v(1000000000.0))
  if truthy(
      fallback(
        fallback(
          fallback(v(!same(v(type_name(value)), v("number"))), () => {
            v(!truthy(call(global_value("Number"), "isFinite", [value])))
          }),
          () => v(number(value) < number(min)),
        ),
        () => v(number(value) > number(max)),
      ),
    ) {
    fail(
      path,
      v("must be a finite number in [" + string(min) + ", " + string(max) + "]"),
    )
    |> ignore
  }
  return value
}

///|
fn array(value : V, path : V, limit : V, arg_3 : V) -> V {
  let allow_empty : V = default_value(arg_3, () => v(false))
  if truthy(
      fallback(
        fallback(v(!truthy(call(global_value("Array"), "isArray", [value]))), () => {
          then_value(v(!truthy(allow_empty)), () => {
            v(!truthy(prop(value, "length")))
          })
        }),
        () => v(scalar(value, "length") > number(limit)),
      ),
    ) {
    fail(
      path,
      v(
        "must be an array with " +
        string(if truthy(allow_empty) { v("0") } else { v("1") }) +
        "–" +
        string(limit) +
        " entries",
      ),
    )
    |> ignore
  }
  return value
}

///|
fn vector(value : V, count : V, path : V, arg_3 : V, arg_4 : V) -> V {
  let min : V = default_value(arg_3, () => v(-1000000000.0))
  let max : V = default_value(arg_4, () => v(1000000000.0))
  if truthy(
      fallback(v(!truthy(call(global_value("Array"), "isArray", [value]))), () => {
        v(!same(prop(value, "length"), count))
      }),
    ) {
    fail(path, v("must have " + string(count) + " numbers")) |> ignore
  }
  return call(value, "map", [
    v((component : V, index : V) => {
      finite(component, v(string(path) + "[" + string(index) + "]"), min, max)
    }),
  ])
}

///|
fn quaternion(value : V, path : V) -> V {
  let q : V = vector(value, v(4), path, undef(), undef())
  let norm : V = call(
    global_value("Math"),
    "hypot",
    spread([v(call(global_value("Array"), "from", [q]))]).cast(),
  )
  if truthy(
      v(
        number(
          call(global_value("Math"), "abs", [
            v(number(norm) * number(norm) - 1.0),
          ]),
        ) >
        0.00001,
      ),
    ) {
    fail(path, v("must be a unit quaternion (squared norm tolerance 1e-5)"))
    |> ignore
  }
  return call(q, "map", [
    v((component : V) => v(number(component) / number(norm))),
  ])
}

///|
fn sha256(value : V, path : V) -> V {
  if truthy(
      fallback(v(!same(v(type_name(value)), v("string"))), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("u")]),
              "test",
              [value],
            ),
          ),
        )
      }),
    ) {
    fail(path, v("must be a lowercase SHA-256 hex digest")) |> ignore
  }
  return value
}

///|
fn unique_id(value : V, seen : V, path : V) -> V {
  let id : V = text(value, path, v(128))
  if truthy(call(seen, "has", [id])) {
    fail(path, v("duplicates " + string(id))) |> ignore
  }
  call(seen, "add", [id]) |> ignore
  return id
}

///|
fn geometry(value : V, path : V) -> V {
  record(value, path) |> ignore
  let variant_code = prop(value, "kind")
  if same(variant_code, v("mesh")) {
    let hash : V = sha256(prop(value, "sha256"), v(string(path) + ".sha256"))
    let asset : V = text(
      prop(value, "asset"),
      v(string(path) + ".asset"),
      v(80),
    )
    if truthy(
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [
                v("^" + string(hash) + "\\.(obj|stl)$"),
                v("u"),
              ]),
              "test",
              [asset],
            ),
          ),
        ),
      ) {
      fail(
        v(string(path) + ".asset"),
        v("must be a lowercase content-addressed OBJ or STL basename"),
      )
      |> ignore
    }
    let scale : V = vector(
      coalesce(prop(value, "scale"), () => sequence([v(1), v(1), v(1)])),
      v(3),
      v(string(path) + ".scale"),
      v(1.0e-9),
      v(1000000),
    )
    return merge([
      obj([]),
      value,
      obj([
        ("kind", v("mesh")),
        ("sha256", hash),
        ("asset", asset),
        ("scale", scale),
      ]),
    ])
  } else if same(variant_code, v("box")) {
    return merge([
      obj([]),
      value,
      obj([
        (
          "size",
          vector(
            prop(value, "size"),
            v(3),
            v(string(path) + ".size"),
            v(1.0e-9),
            v(1000000),
          ),
        ),
      ]),
    ])
  } else if same(variant_code, v("sphere")) {
    return merge([
      obj([]),
      value,
      obj([
        (
          "radius",
          finite(
            prop(value, "radius"),
            v(string(path) + ".radius"),
            v(1.0e-9),
            v(1000000),
          ),
        ),
      ]),
    ])
  } else if same(variant_code, v("ellipsoid")) {
    return merge([
      obj([]),
      value,
      obj([
        (
          "radii",
          vector(
            prop(value, "radii"),
            v(3),
            v(string(path) + ".radii"),
            v(1.0e-9),
            v(1000000),
          ),
        ),
      ]),
    ])
  } else if same(variant_code, v("cylinder")) {

  } else if same(variant_code, v("capsule")) {
    return merge([
      obj([]),
      value,
      obj([
        (
          "radius",
          finite(
            prop(value, "radius"),
            v(string(path) + ".radius"),
            v(1.0e-9),
            v(1000000),
          ),
        ),
        (
          "length",
          finite(
            prop(value, "length"),
            v(string(path) + ".length"),
            if truthy(v(same(prop(value, "kind"), v("capsule")))) {
              v(0)
            } else {
              v(1.0e-9)
            },
            v(1000000),
          ),
        ),
      ]),
    ])
  } else if same(variant_code, v("plane")) {
    return merge([
      obj([]),
      value,
      obj([
        (
          "size",
          vector(
            prop(value, "size"),
            v(2),
            v(string(path) + ".size"),
            v(0),
            v(1000000),
          ),
        ),
      ]),
    ])
  } else {
    fail(v(string(path) + ".kind"), v("is not a supported mesh or primitive"))
    |> ignore
  }
  undef()
}

///|
fn validate_pose_model(value : V) -> V {
  if truthy(call(validated_models.val, "has", [value])) {
    return value
  }
  let model : V = record(value, v("model"))
  let id : V = text(prop(model, "id"), v("model.id"), v(128))
  let hash : V = sha256(prop(model, "sha256"), v("model.sha256"))
  if truthy(v(!same(prop(model, "coordinate_system"), v("right-handed-z-up")))) {
    fail(v("model.coordinate_system"), v("must be right-handed-z-up")) |> ignore
  }
  let body_ids : V = make(global_value("Set"), [])
  let bodies : V = call(
    array(
      prop(model, "bodies"),
      v("model.bodies"),
      prop(k_pose_replay_limits.val, "bodies"),
      undef(),
    ),
    "map",
    [
      v((body : V, index : V) => {
        let path : V = v("model.bodies[" + string(index) + "]")
        record(body, path) |> ignore
        if truthy(
            then_value(v(exists(prop(body, "parent_id"))), () => {
              v(!truthy(call(body_ids, "has", [prop(body, "parent_id")])))
            }),
          ) {
          fail(
            v(string(path) + ".parent_id"),
            v("must reference an earlier body"),
          )
          |> ignore
        }
        return merge([
          obj([]),
          body,
          obj([
            (
              "id",
              unique_id(prop(body, "id"), body_ids, v(string(path) + ".id")),
            ),
            (
              "name",
              text(prop(body, "name"), v(string(path) + ".name"), undef()),
            ),
            (
              "parent_id",
              if truthy(v(!exists(prop(body, "parent_id")))) {
                absent
              } else {
                text(
                  prop(body, "parent_id"),
                  v(string(path) + ".parent_id"),
                  v(128),
                )
              },
            ),
          ]),
        ])
      }),
    ],
  )
  let parent_by_id : V = make(global_value("Map"), [
    call(bodies, "map", [
      v((body : V) => sequence([prop(body, "id"), prop(body, "parent_id")])),
    ]),
  ])
  for body in entries(bodies) {
    let visited : V = make(global_value("Set"), [sequence([prop(body, "id")])])
    let mut parent : V = prop(body, "parent_id")
    while truthy(v(!same(parent, absent))) {
      if truthy(v(!truthy(call(body_ids, "has", [parent])))) {
        fail(
          v("body " + string(prop(body, "id")) + ".parent_id"),
          v("references unknown body " + string(parent)),
        )
        |> ignore
      }
      if truthy(call(visited, "has", [parent])) {
        fail(
          v("body " + string(prop(body, "id")) + ".parent_id"),
          v("contains a cycle"),
        )
        |> ignore
      }
      call(visited, "add", [parent]) |> ignore
      ({
        parent = call(parent_by_id, "get", [parent])
        parent
      })
      |> ignore
    }
  }
  let visual_ids : V = make(global_value("Set"), [])
  let visuals : V = call(
    array(
      prop(model, "visuals"),
      v("model.visuals"),
      prop(k_pose_replay_limits.val, "visuals"),
      undef(),
    ),
    "map",
    [
      v((visual : V, index : V) => {
        let path : V = v("model.visuals[" + string(index) + "]")
        record(visual, path) |> ignore
        let body_id : V = text(
          prop(visual, "body_id"),
          v(string(path) + ".body_id"),
          v(128),
        )
        if truthy(v(!truthy(call(body_ids, "has", [body_id])))) {
          fail(v(string(path) + ".body_id"), v("references an unknown body"))
          |> ignore
        }
        return merge([
          obj([]),
          visual,
          obj([
            (
              "id",
              unique_id(prop(visual, "id"), visual_ids, v(string(path) + ".id")),
            ),
            ("body_id", body_id),
            (
              "geometry",
              geometry(prop(visual, "geometry"), v(string(path) + ".geometry")),
            ),
            (
              "local_position",
              vector(
                prop(visual, "local_position"),
                v(3),
                v(string(path) + ".local_position"),
                undef(),
                undef(),
              ),
            ),
            (
              "local_quaternion_wxyz",
              quaternion(
                prop(visual, "local_quaternion_wxyz"),
                v(string(path) + ".local_quaternion_wxyz"),
              ),
            ),
            (
              "rgba",
              vector(
                coalesce(prop(visual, "rgba"), () => {
                  sequence([v(0.7), v(0.75), v(0.82), v(1)])
                }),
                v(4),
                v(string(path) + ".rgba"),
                v(0),
                v(1),
              ),
            ),
          ]),
        ])
      }),
    ],
  )
  let result_value : V = merge([
    obj([]),
    model,
    obj([("id", id), ("sha256", hash), ("bodies", bodies), ("visuals", visuals)]),
  ])
  call(validated_models.val, "add", [result_value]) |> ignore
  return result_value
}

///|
fn normalize_frame(value : V, body_ids : V, path : V) -> V {
  record(value, path) |> ignore
  let time : V = finite(
    prop(value, "time_s"),
    v(string(path) + ".time_s"),
    v(0),
    v(1000000000.0),
  )
  let seen : V = make(global_value("Set"), [])
  let poses : V = call(
    array(
      prop(value, "bodies"),
      v(string(path) + ".bodies"),
      prop(k_pose_replay_limits.val, "bodies"),
      undef(),
    ),
    "map",
    [
      v((pose : V, index : V) => {
        let pose_path : V = v(string(path) + ".bodies[" + string(index) + "]")
        record(pose, pose_path) |> ignore
        let id : V = unique_id(
          prop(pose, "body_id"),
          seen,
          v(string(pose_path) + ".body_id"),
        )
        if truthy(v(!truthy(call(body_ids, "has", [id])))) {
          fail(
            v(string(pose_path) + ".body_id"),
            v("references an unknown model body"),
          )
          |> ignore
        }
        return obj([
          ("body_id", id),
          (
            "position",
            vector(
              prop(pose, "position"),
              v(3),
              v(string(pose_path) + ".position"),
              undef(),
              undef(),
            ),
          ),
          (
            "quaternion_wxyz",
            quaternion(
              prop(pose, "quaternion_wxyz"),
              v(string(pose_path) + ".quaternion_wxyz"),
            ),
          ),
        ])
      }),
    ],
  )
  if truthy(v(!same(prop(seen, "size"), prop(body_ids, "size")))) {
    fail(
      v(string(path) + ".bodies"),
      v("must include every model body exactly once"),
    )
    |> ignore
  }
  let by_id : V = make(global_value("Map"), [
    call(poses, "map", [
      v((pose : V) => sequence([prop(pose, "body_id"), pose])),
    ]),
  ])
  return merge([
    obj([]),
    value,
    obj([
      ("time_s", time),
      (
        "bodies",
        call(global_value("Array"), "from", [
          body_ids,
          v((id : V) => call(by_id, "get", [id])),
        ]),
      ),
    ]),
  ])
}

///|
fn validate_pose_frame(value : V, model : V) -> V {
  let normalized_model : V = validate_pose_model(model)
  return normalize_frame(
    value,
    make(global_value("Set"), [
      call(prop(normalized_model, "bodies"), "map", [
        v((body : V) => prop(body, "id")),
      ]),
    ]),
    v("frame"),
  )
}

///|
fn normalize_clip(value : V, body_ids : V, budget : V, path : V) -> V {
  record(value, path) |> ignore
  let track_ids : V = make(global_value("Set"), [])
  let tracks : V = call(
    array(
      prop(value, "tracks"),
      v(string(path) + ".tracks"),
      prop(k_pose_replay_limits.val, "tracksPerClip"),
      undef(),
    ),
    "map",
    [
      v((track : V, track_index : V) => {
        let track_path : V = v(
          string(path) + ".tracks[" + string(track_index) + "]",
        )
        record(track, track_path) |> ignore
        if truthy(
            v(!truthy(call(k_track_kinds.val, "has", [prop(track, "kind")]))),
          ) {
          fail(
            v(string(track_path) + ".kind"),
            v("must be physics or reference"),
          )
          |> ignore
        }
        let source_frames : V = array(
          prop(track, "frames"),
          v(string(track_path) + ".frames"),
          prop(k_pose_replay_limits.val, "framesPerTrack"),
          undef(),
        )
        put(
          budget,
          "frames",
          combine(prop(budget, "frames"), prop(source_frames, "length")),
        )
        |> ignore
        put(
          budget,
          "bodyPoses",
          combine(
            prop(budget, "bodyPoses"),
            v(scalar(source_frames, "length") * number(prop(body_ids, "size"))),
          ),
        )
        |> ignore
        if truthy(
            fallback(
              v(
                number(prop(budget, "frames")) >
                number(prop(k_pose_replay_limits.val, "frames")),
              ),
              () => {
                v(
                  number(prop(budget, "bodyPoses")) >
                  number(prop(k_pose_replay_limits.val, "bodyPoses")),
                )
              },
            ),
          ) {
          fail(path, v("exceeds the frame/body-pose memory budget")) |> ignore
        }
        let mut previous : V = v(-1.0)
        let frames : V = call(source_frames, "map", [
          v((frame : V, frame_index : V) => {
            let normalized : V = normalize_frame(
              frame,
              body_ids,
              v(string(track_path) + ".frames[" + string(frame_index) + "]"),
            )
            if truthy(v(number(prop(normalized, "time_s")) <= number(previous))) {
              fail(
                v(
                  string(track_path) +
                  ".frames[" +
                  string(frame_index) +
                  "].time_s",
                ),
                v("must strictly increase"),
              )
              |> ignore
            }
            ({
              previous = prop(normalized, "time_s")
              previous
            })
            |> ignore
            return normalized
          }),
        ])
        return merge([
          obj([]),
          track,
          obj([
            (
              "id",
              unique_id(
                prop(track, "id"),
                track_ids,
                v(string(track_path) + ".id"),
              ),
            ),
            (
              "label",
              text(
                coalesce(prop(track, "label"), () => prop(track, "id")),
                v(string(track_path) + ".label"),
                undef(),
              ),
            ),
            ("frames", frames),
          ]),
        ])
      }),
    ],
  )
  let clip : V = merge([
    obj([]),
    value,
    obj([
      ("id", text(prop(value, "id"), v(string(path) + ".id"), v(128))),
      (
        "label",
        text(
          coalesce(prop(value, "label"), () => prop(value, "id")),
          v(string(path) + ".label"),
          undef(),
        ),
      ),
      (
        "source_start_time_s",
        finite(
          coalesce(prop(value, "source_start_time_s"), () => v(0)),
          v(string(path) + ".source_start_time_s"),
          v(0),
          v(1000000000.0),
        ),
      ),
      ("tracks", tracks),
    ]),
  ])
  call(validated_clips.val, "add", [clip]) |> ignore
  return clip
}

///|
fn validate_pose_replay(value : V) -> V {
  let replay : V = record(value, v("replay"))
  if truthy(v(!same(prop(replay, "format"), k_pose_replay_format.val))) {
    fail(v("format"), v("must be " + string(k_pose_replay_format.val)))
    |> ignore
  }
  let model : V = validate_pose_model(prop(replay, "model"))
  let body_ids : V = make(global_value("Set"), [
    call(prop(model, "bodies"), "map", [v((body : V) => prop(body, "id"))]),
  ])
  let clip_ids : V = make(global_value("Set"), [])
  let budget : V = obj([("frames", v(0)), ("bodyPoses", v(0))])
  let clips : V = call(
    array(
      prop(replay, "clips"),
      v("clips"),
      prop(k_pose_replay_limits.val, "clips"),
      undef(),
    ),
    "map",
    [
      v((clip : V, index : V) => {
        let normalized : V = normalize_clip(
          clip,
          body_ids,
          budget,
          v("clips[" + string(index) + "]"),
        )
        unique_id(
          prop(normalized, "id"),
          clip_ids,
          v("clips[" + string(index) + "].id"),
        )
        |> ignore
        return normalized
      }),
    ],
  )
  return merge([obj([]), replay, obj([("model", model), ("clips", clips)])])
}

///|
fn slerp_quaternion_wxyz(a : V, b : V, fraction : V) -> V {
  let t : V = finite(fraction, v("interpolation fraction"), v(0), v(1))
  let mut dot : V = call(a, "reduce", [
    v((sum : V, component : V, index : V) => {
      combine(sum, v(number(component) * number(lookup(b, index))))
    }),
    v(0),
  ])
  let sign : V = if truthy(v(number(dot) < 0.0)) { v(-1.0) } else { v(1) }
  ({
    dot = call(global_value("Math"), "min", [
      v(1),
      call(global_value("Math"), "abs", [dot]),
    ])
    dot
  })
  |> ignore
  let mut wa : V = v(1.0 - number(t))
  let mut wb : V = t
  if truthy(v(number(dot) < 0.9995)) {
    let theta : V = call(global_value("Math"), "acos", [dot])
    let denominator : V = call(global_value("Math"), "sin", [theta])
    ({
      wa = v(
        number(
          call(global_value("Math"), "sin", [
            v((1.0 - number(t)) * number(theta)),
          ]),
        ) /
        number(denominator),
      )
      wa
    })
    |> ignore
    ({
      wb = v(
        number(
          call(global_value("Math"), "sin", [v(number(t) * number(theta))]),
        ) /
        number(denominator),
      )
      wb
    })
    |> ignore
  }
  let result_value : V = call(a, "map", [
    v((component : V, index : V) => {
      combine(
        v(number(wa) * number(component)),
        v(number(wb) * number(sign) * number(lookup(b, index))),
      )
    }),
  ])
  let norm : V = call(
    global_value("Math"),
    "hypot",
    spread([v(call(global_value("Array"), "from", [result_value]))]).cast(),
  )
  return call(result_value, "map", [
    v((component : V) => v(number(component) / number(norm))),
  ])
}

///|
fn interpolate_frame(left : V, right : V, time : V) -> V {
  if truthy(v(same(time, prop(left, "time_s")))) {
    return left
  }
  if truthy(v(same(time, prop(right, "time_s")))) {
    return right
  }
  let fraction : V = v(
    (number(time) - number(prop(left, "time_s"))) /
    (number(prop(right, "time_s")) - number(prop(left, "time_s"))),
  )
  return obj([
    ("time_s", time),
    (
      "bodies",
      call(prop(left, "bodies"), "map", [
        v((pose : V, index : V) => {
          let next : V = lookup(prop(right, "bodies"), index)
          return obj([
            ("body_id", prop(pose, "body_id")),
            (
              "position",
              call(prop(pose, "position"), "map", [
                v((component : V, axis : V) => {
                  combine(
                    component,
                    v(
                      (
                        number(lookup(prop(next, "position"), axis)) -
                        number(component)
                      ) *
                      number(fraction),
                    ),
                  )
                }),
              ]),
            ),
            (
              "quaternion_wxyz",
              slerp_quaternion_wxyz(
                prop(pose, "quaternion_wxyz"),
                prop(next, "quaternion_wxyz"),
                fraction,
              ),
            ),
          ])
        }),
      ]),
    ),
  ])
}

///|
fn create_replay_sampler(source_clip : V) -> V {
  let mut clip : V = source_clip
  if truthy(v(!truthy(call(validated_clips.val, "has", [clip])))) {
    let first_bodies : V = opt(
      optional_lookup(
        opt(optional_lookup(opt(source_clip, "tracks"), v(0)), "frames"),
        v(0),
      ),
      "bodies",
    )
    let ids : V = make(global_value("Set"), [])
    call(
      array(
        first_bodies,
        v("first frame bodies"),
        prop(k_pose_replay_limits.val, "bodies"),
        undef(),
      ),
      "forEach",
      [
        v((body : V, index : V) => {
          unique_id(
            opt(body, "body_id"),
            ids,
            v("first frame bodies[" + string(index) + "].body_id"),
          )
          |> ignore
          undef()
        }),
      ],
    )
    |> ignore
    ({
      clip = normalize_clip(
        source_clip,
        ids,
        obj([("frames", v(0)), ("bodyPoses", v(0))]),
        v("clip"),
      )
      clip
    })
    |> ignore
  }
  let start_time : V = call(
    global_value("Math"),
    "min",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(prop(clip, "tracks"), "map", [
            v((track : V) => prop(lookup(prop(track, "frames"), v(0)), "time_s")),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let end_time : V = call(
    global_value("Math"),
    "max",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(prop(clip, "tracks"), "map", [
            v((track : V) => {
              prop(call(prop(track, "frames"), "at", [v(-1.0)]), "time_s")
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  return call(global_value("Object"), "freeze", [
    obj([
      ("startTime", start_time),
      ("endTime", end_time),
      ("duration", v(number(end_time) - number(start_time))),
      (
        "sample",
        v((time : V) => {
          finite(time, v("sample time"), v(0), v(1000000000.0)) |> ignore
          return call(prop(clip, "tracks"), "map", [
            v((track : V) => {
              let frames : V = prop(track, "frames")
              let first : V = lookup(frames, v(0))
              let last : V = call(frames, "at", [v(-1.0)])
              let waiting : V = v(number(time) < number(prop(first, "time_s")))
              let ended : V = v(number(time) > number(prop(last, "time_s")))
              let mut frame : V = absent
              if truthy(v(!truthy(waiting))) {
                if truthy(v(number(time) >= number(prop(last, "time_s")))) {
                  ({
                    frame = last
                    frame
                  })
                  |> ignore
                } else {
                  let mut low : V = v(0)
                  let mut high : V = v(scalar(frames, "length") - 1.0)
                  while truthy(v(number(high) - number(low) > 1.0)) {
                    let middle : V = v(
                      (number(combine(low, high)).to_int().reinterpret_as_uint() >>
                      number(v(1)).to_int()).to_double(),
                    )
                    if truthy(
                        v(
                          number(prop(lookup(frames, middle), "time_s")) <=
                          number(time),
                        ),
                      ) {
                      ({
                        low = middle
                        low
                      })
                      |> ignore
                    } else {
                      ({
                        high = middle
                        high
                      })
                      |> ignore
                    }
                  }
                  ({
                    frame = interpolate_frame(
                      lookup(frames, low),
                      lookup(frames, high),
                      time,
                    )
                    frame
                  })
                  |> ignore
                }
              }
              return obj([
                ("trackId", prop(track, "id")),
                ("kind", prop(track, "kind")),
                ("label", prop(track, "label")),
                ("frame", frame),
                (
                  "state",
                  if truthy(waiting) {
                    v("waiting")
                  } else if truthy(ended) {
                    v("ended")
                  } else {
                    v("active")
                  },
                ),
                ("ended", ended),
                ("visible", v(!truthy(waiting))),
                ("startTime", prop(first, "time_s")),
                ("endTime", prop(last, "time_s")),
                (
                  "termination",
                  coalesce(prop(track, "termination"), () => absent),
                ),
              ])
            }),
          ])
        }),
      ),
    ]),
  ])
}

///|
fn create_pose_frame_channel(source_model : V, arg_1 : V) -> V {
  let group_13105 : V = default_value(arg_1, () => obj([]))
  let on_frame : V = prop(group_13105, "onFrame")
  let model : V = validate_pose_model(source_model)
  if truthy(
      then_value(v(!same(on_frame, undef())), () => {
        v(!same(v(type_name(on_frame)), v("function")))
      }),
    ) {
    return throw_value(
      make(global_value("TypeError"), [
        v("Pose frame listener must be a function"),
      ]),
    )
  }
  let body_ids : V = make(global_value("Set"), [
    call(prop(model, "bodies"), "map", [v((body : V) => prop(body, "id"))]),
  ])
  let listeners : V = make(global_value("Set"), [
    if truthy(on_frame) {
      sequence([on_frame])
    } else {
      sequence([])
    },
  ])
  let latest : V = make(global_value("Map"), [])
  let mut disposed : V = v(false)
  return call(global_value("Object"), "freeze", [
    obj([
      ("model", model),
      (
        "push",
        v((track_id : V, source_frame : V, arg_2 : V) => {
          let options : V = default_value(arg_2, () => obj([]))
          if truthy(disposed) {
            return throw_value(
              make(global_value("Error"), [v("Pose frame channel is disposed")]),
            )
          }
          text(track_id, v("trackId"), v(128)) |> ignore
          let kind : V = coalesce(prop(options, "kind"), () => v("physics"))
          if truthy(v(!truthy(call(k_track_kinds.val, "has", [kind])))) {
            fail(v("track kind"), v("is unsupported")) |> ignore
          }
          if truthy(
              fallback(
                then_value(v(!same(prop(options, "modelId"), undef())), () => {
                  v(!same(prop(options, "modelId"), prop(model, "id")))
                }),
                () => {
                  then_value(v(!same(prop(options, "modelSha256"), undef())), () => {
                    fallback(
                      v(
                        !same(
                          v(type_name(prop(options, "modelSha256"))),
                          v("string"),
                        ),
                      ),
                      () => {
                        v(
                          !same(
                            call(prop(options, "modelSha256"), "toLowerCase", []),
                            prop(model, "sha256"),
                          ),
                        )
                      },
                    )
                  })
                },
              ),
            ) {
            fail(
              v("live frame model identity"),
              v("does not match the loaded model"),
            )
            |> ignore
          }
          let frame : V = normalize_frame(
            source_frame,
            body_ids,
            v("live frame"),
          )
          let previous : V = call(latest, "get", [track_id])
          if truthy(
              then_value(previous, () => {
                v(
                  number(prop(frame, "time_s")) <=
                  number(prop(prop(previous, "frame"), "time_s")),
                )
              }),
            ) {
            fail(
              v("live frame time_s"),
              v("must strictly increase; call reset for a new session"),
            )
            |> ignore
          }
          if truthy(
              then_value(v(!truthy(previous)), () => {
                v(
                  number(prop(latest, "size")) >=
                  number(prop(k_pose_replay_limits.val, "tracksPerClip")),
                )
              }),
            ) {
            fail(v("live tracks"), v("exceeds the track budget")) |> ignore
          }
          let sample : V = obj([
            ("trackId", track_id),
            ("kind", kind),
            ("frame", frame),
            ("state", v("active")),
            ("ended", v(false)),
            ("visible", v(!same(prop(options, "visible"), v(false)))),
          ])
          call(latest, "set", [track_id, sample]) |> ignore
          for listener in entries(listeners) {
            invoke(listener, [sample]) |> ignore
          }
          return sample
        }),
      ),
      (
        "subscribe",
        v((listener : V) => {
          if truthy(disposed) {
            return throw_value(
              make(global_value("Error"), [v("Pose frame channel is disposed")]),
            )
          }
          if truthy(v(!same(v(type_name(listener)), v("function")))) {
            return throw_value(
              make(global_value("TypeError"), [
                v("Pose frame listener must be a function"),
              ]),
            )
          }
          call(listeners, "add", [listener]) |> ignore
          return v(() => call(listeners, "delete", [listener]))
        }),
      ),
      (
        "reset",
        v(() => {
          call(latest, "clear", []) |> ignore
          undef()
        }),
      ),
      (
        "dispose",
        v(() => {
          ({
            disposed = v(true)
            disposed
          })
          |> ignore
          call(latest, "clear", []) |> ignore
          call(listeners, "clear", []) |> ignore
          undef()
        }),
      ),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  k_pose_replay_format.val = v("moonrobo.pose-replay.v1")
  k_pose_replay_limits.val = call(global_value("Object"), "freeze", [
    obj([
      ("bodies", v(512)),
      ("visuals", v(2048)),
      ("clips", v(256)),
      ("tracksPerClip", v(8)),
      ("framesPerTrack", v(100000)),
      ("frames", v(200000)),
      ("bodyPoses", v(2000000)),
    ]),
  ])
  validated_clips.val = make(global_value("WeakSet"), [])
  validated_models.val = make(global_value("WeakSet"), [])
  k_track_kinds.val = make(global_value("Set"), [
    sequence([v("physics"), v("reference")]),
  ])
  obj([
    ("POSE_REPLAY_FORMAT", k_pose_replay_format.val),
    ("POSE_REPLAY_LIMITS", k_pose_replay_limits.val),
    ("validatePoseModel", v(validate_pose_model)),
    ("validatePoseFrame", v(validate_pose_frame)),
    ("validatePoseReplay", v(validate_pose_replay)),
    ("slerpQuaternionWxyz", v(slerp_quaternion_wxyz)),
    ("createReplaySampler", v(create_replay_sampler)),
    ("createPoseFrameChannel", v(create_pose_frame_channel)),
  ])
}
