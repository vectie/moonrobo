///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  make,
  put,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  coalesce,
  default_value,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn dynamics(xml : V) -> V {
  let mut scene : V = invoke(prop(prop(api_bindings, "dependency_0"), "load"), [
    xml,
  ])
  if truthy(v(!truthy(scene))) {
    return throw_value(
      invoke(global_value("Error"), [v("Unsupported MoonPhys scene")]),
    )
  }
  let model : V = call(global_value("JSON"), "parse", [
    invoke(prop(prop(api_bindings, "dependency_0"), "description"), [scene]),
  ])
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              v(!same(prop(model, "engine"), v("moonphys.articulation.v1"))),
              () => v(!same(prop(model, "root"), v("pelvis"))),
            ),
            () => v(!same(prop(prop(model, "joints"), "length"), v(29))),
          ),
          () => v(!same(prop(model, "dt"), v(0.005))),
        ),
        () => v(number(prop(model, "supports")) < 8.0),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [
        v("G1 MoonPhys dynamics contract mismatch"),
      ]),
    )
  }
  put(
    model,
    "attach",
    v((files : V, arg_1 : V) => {
      let packed : V = default_value(arg_1, () => v(false))
      let buffers : V = call(prop(model, "colliders"), "map", [
        v((key : V) => {
          let buffer : V = call(files, "get", [key])
          if truthy(
              v(
                !truthy(
                  call(
                    prop(global_value("Uint8Array"), "prototype"),
                    "isPrototypeOf",
                    [buffer],
                  ),
                ),
              ),
            ) {
            return throw_value(
              invoke(global_value("Error"), [
                combine(v("Missing G1 collider "), key),
              ]),
            )
          }
          return buffer
        }),
      ])
      let complete : V = invoke(
        prop(prop(api_bindings, "dependency_0"), "attach"),
        [scene, buffers, packed],
      )
      if truthy(v(!truthy(complete))) {
        return throw_value(
          invoke(global_value("Error"), [v("Invalid G1 collision mesh")]),
        )
      }
      ({
        scene = complete
        scene
      })
      |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    model,
    "createState",
    v(() => {
      obj([
        ("qpos", make(global_value("Float64Array"), [v(36)])),
        ("qvel", make(global_value("Float64Array"), [v(35)])),
        ("ctrl", make(global_value("Float64Array"), [v(29)])),
        (
          "geom_xpos",
          make(global_value("Float64Array"), [
            v(3.0 * scalar(prop(model, "meshes"), "length")),
          ]),
        ),
        (
          "geom_xmat",
          make(global_value("Float64Array"), [
            v(9.0 * scalar(prop(model, "meshes"), "length")),
          ]),
        ),
      ])
    }),
  )
  |> ignore
  put(
    model,
    "evaluate",
    v((data : V, arg_1 : V, arg_2 : V, arg_3 : V) => {
      let steps : V = default_value(arg_1, () => v(0))
      let mu : V = default_value(arg_2, () => v(1))
      let force : V = default_value(arg_3, () => absent)
      if truthy(
          v(
            !truthy(
              invoke(prop(prop(api_bindings, "dependency_0"), "advance"), [
                scene,
                prop(data, "qpos"),
                prop(data, "qvel"),
                prop(data, "ctrl"),
                steps,
                mu,
                coalesce(opt(force, "x"), () => v(0)),
                coalesce(opt(force, "y"), () => v(0)),
                prop(data, "geom_xpos"),
                prop(data, "geom_xmat"),
              ]),
            ),
          ),
        ) {
        return throw_value(
          invoke(global_value("Error"), [
            v("Invalid MoonPhys dynamics input or state"),
          ]),
        )
      }
      undef()
    }),
  )
  |> ignore
  return model
}

///|
fn decode_s_t_l(bytes : V) -> V {
  let view : V = make(global_value("DataView"), [
    prop(bytes, "buffer"),
    prop(bytes, "byteOffset"),
    prop(bytes, "byteLength"),
  ])
  let faces : V = if truthy(v(scalar(bytes, "length") >= 84.0)) {
    call(view, "getUint32", [v(80), v(true)])
  } else {
    v(0)
  }
  if truthy(
      fallback(fallback(v(!truthy(faces)), () => v(number(faces) > 500000.0)), () => {
        v(!same(prop(bytes, "length"), combine(v(84), v(number(faces) * 50.0))))
      }),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("Invalid G1 binary STL layout")]),
    )
  }
  let vertices : V = sequence([])
  let keys : V = make(global_value("Map"), [])
  let indices : V = make(global_value("Uint32Array"), [v(number(faces) * 3.0)])
  for i = v(0); truthy(v(number(i) < number(faces))); i = v(number(i) + 1.0) {
    for j = v(0); truthy(v(number(j) < 3.0)); j = v(number(j) + 1.0) {
      let p : V = combine(
        combine(v(96), v(50.0 * number(i))),
        v(12.0 * number(j)),
      )
      let x : V = call(view, "getFloat32", [p, v(true)])
      let y : V = call(view, "getFloat32", [combine(p, v(4)), v(true)])
      let z : V = call(view, "getFloat32", [combine(p, v(8)), v(true)])
      if truthy(
          v(
            !truthy(
              call(sequence([x, y, z]), "every", [
                prop(global_value("Number"), "isFinite"),
              ]),
            ),
          ),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("Invalid G1 vertex")]),
        )
      }
      let k : V = combine(combine(combine(combine(x, v(",")), y), v(",")), z)
      if truthy(v(!truthy(call(keys, "has", [k])))) {
        call(keys, "set", [k, v(scalar(vertices, "length") / 3.0)]) |> ignore
        call(vertices, "push", [x, y, z]) |> ignore
      }
      put(
        indices,
        string(combine(v(3.0 * number(i)), j)),
        call(keys, "get", [k]),
      )
      |> ignore
    }
  }
  return obj([
    ("vertices", make(global_value("Float32Array"), [vertices])),
    ("indices", indices),
  ])
}

///|
fn visuals(model : V, files : V) -> V {
  let meshes : V = sequence([])
  let ids : V = make(global_value("Map"), [])
  for file in entries(make(global_value("Set"), [prop(model, "meshes")])) {
    let bytes : V = call(files, "get", [file])
    if truthy(v(!truthy(bytes))) {
      return throw_value(
        invoke(global_value("Error"), [combine(v("Missing G1 mesh "), file)]),
      )
    }
    call(ids, "set", [file, prop(meshes, "length")]) |> ignore
    call(meshes, "push", [decode_s_t_l(bytes)]) |> ignore
  }
  if truthy(v(!truthy(prop(meshes, "length")))) {
    return throw_value(
      invoke(global_value("Error"), [v("Expected group 1 G1 mesh visuals")]),
    )
  }
  let vertex_count : V = call(meshes, "reduce", [
    v((n : V, m : V) => combine(n, prop(prop(m, "vertices"), "length"))),
    v(0),
  ])
  let index_count : V = call(meshes, "reduce", [
    v((n : V, m : V) => combine(n, prop(prop(m, "indices"), "length"))),
    v(0),
  ])
  let vertices : V = make(global_value("Float32Array"), [vertex_count])
  let indices : V = make(global_value("Uint32Array"), [index_count])
  let vertex_start : V = sequence([])
  let face_start : V = sequence([])
  let mut v_value : V = v(0)
  let mut f : V = v(0)
  for mesh in entries(meshes) {
    call(vertex_start, "push", [v(number(v_value) / 3.0)]) |> ignore
    call(face_start, "push", [v(number(f) / 3.0)]) |> ignore
    call(vertices, "set", [prop(mesh, "vertices"), v_value]) |> ignore
    call(indices, "set", [prop(mesh, "indices"), f]) |> ignore
    ({
      v_value = combine(v_value, prop(prop(mesh, "vertices"), "length"))
      v_value
    })
    |> ignore
    ({
      f = combine(f, prop(prop(mesh, "indices"), "length"))
      f
    })
    |> ignore
  }
  return obj([
    ("ngeom", prop(prop(model, "meshes"), "length")),
    (
      "geom_dataid",
      call(prop(model, "meshes"), "map", [
        v((file : V) => call(ids, "get", [file])),
      ]),
    ),
    ("geom_type", call(prop(model, "meshes"), "map", [v(() => v(7))])),
    ("geom_group", call(prop(model, "meshes"), "map", [v(() => v(1))])),
    ("geom_rgba", call(prop(model, "colors"), "flat", [])),
    ("mesh_vertadr", vertex_start),
    ("mesh_faceadr", face_start),
    (
      "mesh_vertnum",
      call(meshes, "map", [
        v((m : V) => v(scalar(prop(m, "vertices"), "length") / 3.0)),
      ]),
    ),
    (
      "mesh_facenum",
      call(meshes, "map", [
        v((m : V) => v(scalar(prop(m, "indices"), "length") / 3.0)),
      ]),
    ),
    ("mesh_vert", vertices),
    ("mesh_face", indices),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("dynamics", v(dynamics)), ("visuals", v(visuals))])
}
