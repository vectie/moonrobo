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
  then_value,
  optional_method,
  wait,
  promise,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let loader : Ref[V] = Ref(undef())

///|
let geometry_cache : Ref[V] = Ref(undef())

///|
let pending_loads : Ref[V] = Ref(undef())

///|
fn finite_attribute_array(attribute : V, item_size : V) -> V {
  if truthy(v(!truthy(opt(attribute, "array")))) {
    return absent
  }
  let source : V = prop(attribute, "array")
  let clean : V = sequence([])
  let stride : V = v(number(item_size) * 3.0)
  let mut removed : V = v(0)
  for index = v(0)
      truthy(v(number(combine(index, stride)) - 1.0 < scalar(source, "length")))
      index = combine(index, stride) {
    let mut valid : V = v(true)
    for offset = v(0)
        truthy(v(number(offset) < number(stride)))
        offset = combine(offset, v(1)) {
      let value : V = lookup(source, combine(index, offset))
      if truthy(v(!truthy(call(global_value("Number"), "isFinite", [value])))) {
        ({
          valid = v(false)
          valid
        })
        |> ignore
        break
      }
    }
    if truthy(valid) {
      for offset = v(0)
          truthy(v(number(offset) < number(stride)))
          offset = combine(offset, v(1)) {
        call(clean, "push", [lookup(source, combine(index, offset))]) |> ignore
      }
    } else {
      ({
        removed = combine(removed, v(1))
        removed
      })
      |> ignore
    }
  }
  return obj([
    ("array", make(global_value("Float32Array"), [clean])),
    ("removed", removed),
  ])
}

///|
fn sanitize_geometry(geometry : V) -> V {
  let position : V = finite_attribute_array(
    call(geometry, "getAttribute", [v("position")]),
    v(3),
  )
  if truthy(
      fallback(v(!truthy(position)), () => {
        v(same(prop(prop(position, "array"), "length"), v(0)))
      }),
    ) {
    call(geometry, "dispose", []) |> ignore
    return throw_value(
      make(global_value("Error"), [v("Mesh contains no finite triangles")]),
    )
  }
  let normal : V = finite_attribute_array(
    call(geometry, "getAttribute", [v("normal")]),
    v(3),
  )
  let sanitized : V = make(
    prop(prop(api_bindings, "dependency_0"), "BufferGeometry"),
    [],
  )
  call(sanitized, "setAttribute", [
    v("position"),
    make(prop(prop(api_bindings, "dependency_0"), "Float32BufferAttribute"), [
      prop(position, "array"),
      v(3),
    ]),
  ])
  |> ignore
  if truthy(
      then_value(normal, () => {
        v(
          same(
            prop(prop(normal, "array"), "length"),
            prop(prop(position, "array"), "length"),
          ),
        )
      }),
    ) {
    call(sanitized, "setAttribute", [
      v("normal"),
      make(prop(prop(api_bindings, "dependency_0"), "Float32BufferAttribute"), [
        prop(normal, "array"),
        v(3),
      ]),
    ])
    |> ignore
  } else {
    call(sanitized, "computeVertexNormals", []) |> ignore
  }
  call(sanitized, "computeBoundingBox", []) |> ignore
  call(sanitized, "computeBoundingSphere", []) |> ignore
  call(geometry, "dispose", []) |> ignore
  return obj([
    ("geometry", sanitized),
    ("removedTriangles", prop(position, "removed")),
  ])
}

///|
fn fetch_mesh(url : V) -> V {
  promise(() => {
    let prefix : V = @host.checked(() => {
      call(
        prop(prop(prop(api_bindings, "meta"), "env"), "BASE_URL"),
        "replace",
        [make(global_value("RegExp"), [v("\\/$"), v("")]), v("")],
      )
    })
    let routed_url : V = @host.checked(() => {
      if truthy(then_value(prefix, () => call(url, "startsWith", [v("/api/")]))) {
        v(string(prefix) + string(url))
      } else {
        url
      }
    })
    let response : V = wait(() => {
      invoke(global_value("fetch"), [
        routed_url,
        obj([("cache", v("no-store"))]),
      ])
    })
    if truthy(v(!truthy(prop(response, "ok")))) {
      return @host.reject(
        make(global_value("Error"), [
          v("Mesh fetch failed " + string(prop(response, "status"))),
        ]),
      )
    }
    return wait(() => call(response, "arrayBuffer", []))
  })
}

///|
fn load_mesh_geometry_data(url : V) -> V {
  promise(() => {
    if truthy(@host.checked(() => call(geometry_cache.val, "has", [url]))) {
      return @host.checked(() => call(geometry_cache.val, "get", [url]))
    }
    if truthy(@host.checked(() => call(pending_loads.val, "has", [url]))) {
      return wait(() => call(pending_loads.val, "get", [url]))
    }
    let pending : V = @host.checked(() => {
      call(
        call(
          call(fetch_mesh(url), "then", [
            v((bytes : V) => parse_mesh(url, bytes)),
          ]),
          "then",
          [
            v((data : V) => {
              call(geometry_cache.val, "set", [url, data]) |> ignore
              return data
            }),
          ],
        ),
        "finally",
        [
          v(() => {
            call(pending_loads.val, "delete", [url]) |> ignore
            undef()
          }),
        ],
      )
    })
    @host.checked(() => call(pending_loads.val, "set", [url, pending]))
    |> ignore
    return wait(() => pending)
  })
}

///|
fn load_mesh_geometry(url : V) -> V {
  promise(() => {
    let data : V = wait(() => load_mesh_geometry_data(url))
    let geometry : V = @host.checked(() => {
      call(prop(data, "geometry"), "clone", [])
    })
    @host.checked(() => call(geometry, "computeBoundingBox", [])) |> ignore
    @host.checked(() => call(geometry, "computeBoundingSphere", [])) |> ignore
    return obj([
      ("geometry", geometry),
      ("removedTriangles", prop(data, "removedTriangles")),
    ])
  })
}

///|
fn parse_mesh(url : V, bytes : V) -> V {
  promise(() => {
    if truthy(
        @host.checked(() => {
          v(
            !truthy(
              call(
                make(global_value("RegExp"), [v("\\.obj$"), v("i")]),
                "test",
                [url],
              ),
            ),
          )
        }),
      ) {
      return @host.checked(() => {
        sanitize_geometry(call(loader.val, "parse", [bytes]))
      })
    }
    let objects : V = @host.checked(() => {
      call(
        make(prop(prop(api_bindings, "dependency_0"), "OBJLoader"), []),
        "parse",
        [call(make(global_value("TextDecoder"), []), "decode", [bytes])],
      )
    })
    let parts : V = sequence([])
    @host.checked(() => {
      call(objects, "traverse", [
        v((object_value : V) => {
          if truthy(prop(object_value, "isMesh")) {
            call(parts, "push", [
              prop(
                call(prop(object_value, "geometry"), "getAttribute", [
                  v("position"),
                ]),
                "array",
              ),
            ])
            |> ignore
          }
          optional_method(prop(object_value, "geometry"), "dispose", [])
          |> ignore
          for
            material in entries(
              call(sequence([prop(object_value, "material")]), "flat", []),
            ) {
            optional_method(material, "dispose", []) |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    let positions : V = @host.checked(() => {
      make(global_value("Float32Array"), [
        call(parts, "reduce", [
          v((count : V, part : V) => combine(count, prop(part, "length"))),
          v(0),
        ]),
      ])
    })
    let mut offset : V = v(0)
    for part in entries(parts) {
      @host.checked(() => call(positions, "set", [part, offset])) |> ignore
      @host.checked(() => {
        offset = combine(offset, prop(part, "length"))
        offset
      })
      |> ignore
    }
    let geometry : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_0"), "BufferGeometry"), [])
    })
    @host.checked(() => {
      call(geometry, "setAttribute", [
        v("position"),
        make(prop(prop(api_bindings, "dependency_0"), "BufferAttribute"), [
          positions,
          v(3),
        ]),
      ])
    })
    |> ignore
    return @host.checked(() => sanitize_geometry(geometry))
  })
}

///|
fn primitive_geometry(item : V) -> V {
  let positive : V = v((value : V) => {
    then_value(call(global_value("Number"), "isFinite", [value]), () => {
      v(number(value) > 0.0)
    })
  })
  if truthy(v(same(prop(item, "geometry_kind"), v("box")))) {
    let size : V = call(
      call(call(prop(item, "size"), "trim", []), "split", [
        make(global_value("RegExp"), [v("\\s+"), v("")]),
      ]),
      "map",
      [global_value("Number")],
    )
    if truthy(
        then_value(v(same(prop(size, "length"), v(3))), () => {
          call(size, "every", [positive])
        }),
      ) {
      return make(
        prop(prop(api_bindings, "dependency_0"), "BoxGeometry"),
        spread([v(call(global_value("Array"), "from", [size]))]).cast(),
      )
    }
  }
  if truthy(
      then_value(v(same(prop(item, "geometry_kind"), v("sphere"))), () => {
        invoke(positive, [prop(item, "radius")])
      }),
    ) {
    return make(prop(prop(api_bindings, "dependency_0"), "SphereGeometry"), [
      prop(item, "radius"),
      v(20),
      v(12),
    ])
  }
  if truthy(
      then_value(
        then_value(v(same(prop(item, "geometry_kind"), v("cylinder"))), () => {
          invoke(positive, [prop(item, "radius")])
        }),
        () => invoke(positive, [prop(item, "length")]),
      ),
    ) {
    return call(
      make(prop(prop(api_bindings, "dependency_0"), "CylinderGeometry"), [
        prop(item, "radius"),
        prop(item, "radius"),
        prop(item, "length"),
        v(24),
      ]),
      "rotateX",
      [v(number(prop(global_value("Math"), "PI")) / 2.0)],
    )
  }
  return throw_value(
    make(global_value("Error"), [v("Missing or unsupported URDF dimensions")]),
  )
}

///|
fn encode_path(path : V) -> V {
  return call(
    call(
      call(call(path, "split", [v("/")]), "filter", [
        v((segment : V) => then_value(segment, () => v(!same(segment, v("."))))),
      ]),
      "map",
      [
        v((segment : V) => invoke(global_value("encodeURIComponent"), [segment])),
      ],
    ),
    "join",
    [v("/")],
  )
}

///|
fn normalize_path(path : V) -> V {
  let parts : V = sequence([])
  for
    raw_value in entries(
      call(
        invoke(global_value("String"), [fallback(path, () => v(""))]),
        "split",
        [v("/")],
      ),
    ) {
    if truthy(fallback(v(!truthy(raw_value)), () => v(same(raw_value, v("."))))) {
      continue
    }
    if truthy(v(same(raw_value, v("..")))) {
      call(parts, "pop", []) |> ignore
      continue
    }
    call(parts, "push", [raw_value]) |> ignore
  }
  return call(parts, "join", [v("/")])
}

///|
fn dirname(path : V) -> V {
  let index : V = call(path, "lastIndexOf", [v("/")])
  return if truthy(v(number(index) < 0.0)) {
    v("")
  } else {
    call(path, "slice", [v(0), index])
  }
}

///|
fn mesh_asset_path(viewport : V, item : V) -> V {
  let resolved : V = normalize_path(
    invoke(global_value("String"), [
      fallback(prop(item, "resolved_mesh_path"), () => v("")),
    ]),
  )
  let source : V = normalize_path(prop(viewport, "source_path"))
  let document_path : V = normalize_path(prop(viewport, "resolved_path"))
  let root : V = if truthy(
      then_value(source, () => {
        call(document_path, "endsWith", [combine(v("/"), source)])
      }),
    ) {
    call(document_path, "slice", [v(0), v(-scalar(source, "length"))])
  } else {
    v("")
  }
  if truthy(
      then_value(resolved, () => {
        fallback(v(!truthy(root)), () => call(resolved, "startsWith", [root]))
      }),
    ) {
    return combine(
      v("/api/robobook/assets/"),
      encode_path(call(resolved, "slice", [prop(root, "length")])),
    )
  }
  let filename : V = invoke(global_value("String"), [
    fallback(prop(item, "mesh_filename"), () => v("")),
  ])
  if truthy(
      fallback(v(!truthy(filename)), () => {
        call(
          make(global_value("RegExp"), [v("^(https?:|file:|package:)"), v("i")]),
          "test",
          [filename],
        )
      }),
    ) {
    return v("")
  }
  return v(
    "/api/robobook/assets/" +
    string(
      encode_path(
        normalize_path(
          v(
            string(
              dirname(
                invoke(global_value("String"), [
                  fallback(prop(viewport, "source_path"), () => v("")),
                ]),
              ),
            ) +
            "/" +
            string(filename),
          ),
        ),
      ),
    ),
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  loader.val = make(prop(prop(api_bindings, "dependency_1"), "STLLoader"), [])
  geometry_cache.val = make(global_value("Map"), [])
  pending_loads.val = make(global_value("Map"), [])
  obj([
    ("loadMeshGeometry", v(load_mesh_geometry)),
    ("parseMesh", v(parse_mesh)),
    ("primitiveGeometry", v(primitive_geometry)),
    ("meshAssetPath", v(mesh_asset_path)),
  ])
}
