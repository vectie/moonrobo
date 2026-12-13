///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  make,
  lookup,
  number,
  combine,
  obj,
  merge,
  sequence,
  entries,
  wait,
  promise,
  scalar,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "the packaged E1 base OBJ loads as twelve triangles without external materials",
      ),
      v(() => {
        promise(() => {
          let bytes : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
              make(global_value("URL"), [
                v("../../examples/noetix-e1/model/meshes/base.obj"),
                prop(prop(api_bindings, "meta"), "url"),
              ]),
            ])
          })
          let result_value : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "parseMesh"), [
              v("base.obj"),
              bytes,
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(
                call(prop(result_value, "geometry"), "getAttribute", [
                  v("position"),
                ]),
                "count",
              ),
              v(36),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
              prop(result_value, "removedTriangles"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "ok", [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(
                      scalar(
                        prop(
                          prop(prop(result_value, "geometry"), "boundingBox"),
                          "max",
                        ),
                        "z",
                      ) -
                      0.04,
                    ),
                  ]),
                ) <
                0.000001,
              ),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "visual and collision primitives use the recorded size and URDF cylinder axis",
      ),
      v(() => {
        fn check_bounds(shape : V, half_size : V) -> V {
          let geometry : V = invoke(
            prop(prop(api_bindings, "dependency_3"), "primitiveGeometry"),
            [shape],
          )
          call(geometry, "computeBoundingBox", []) |> ignore
          let group_951 : V = prop(geometry, "boundingBox")
          let min : V = prop(group_951, "min")
          let max : V = prop(group_951, "max")
          for axis in entries(sequence([v("x"), v("y"), v("z")])) {
            call(prop(prop(api_bindings, "dependency_2"), "default"), "ok", [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    combine(lookup(min, axis), lookup(half_size, axis)),
                  ]),
                ) <
                0.000001,
              ),
              combine(combine(prop(shape, "geometry_kind"), v(" min ")), axis),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_2"), "default"), "ok", [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(
                      number(lookup(max, axis)) -
                      number(lookup(half_size, axis)),
                    ),
                  ]),
                ) <
                0.000001,
              ),
              combine(combine(prop(shape, "geometry_kind"), v(" max ")), axis),
            ])
            |> ignore
          }
          undef()
        }
        check_bounds(
          obj([
            ("geometry_kind", v("cylinder")),
            ("radius", v(0.035)),
            ("length", v(0.12)),
          ]),
          obj([("x", v(0.035)), ("y", v(0.035)), ("z", v(0.06))]),
        )
        |> ignore
        check_bounds(
          obj([("geometry_kind", v("box")), ("size", v(".22 .16 .18"))]),
          obj([("x", v(0.11)), ("y", v(0.08)), ("z", v(0.09))]),
        )
        |> ignore
        check_bounds(
          obj([("geometry_kind", v("sphere")), ("radius", v(0.02))]),
          obj([("x", v(0.02)), ("y", v(0.02)), ("z", v(0.02))]),
        )
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_3"), "primitiveGeometry"),
              [obj([("geometry_kind", v("box")), ("size", v(".22 0 .18"))])],
            )
          }),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "packaged assets use book-relative URLs even with spaces and non-ASCII host paths",
      ),
      v(() => {
        let root : V = v(
          "/Users/示例/Library/Application Support/app.vectie.moonrobo/robobook/",
        )
        let viewport : V = obj([
          ("resolved_path", combine(root, v("model/robot.urdf"))),
          ("source_path", v("model/robot.urdf")),
        ])
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          invoke(prop(prop(api_bindings, "dependency_3"), "meshAssetPath"), [
            viewport,
            obj([
              ("resolved_mesh_path", combine(root, v("model/meshes/base.obj"))),
            ]),
          ]),
          v("/api/robobook/assets/model/meshes/base.obj"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          invoke(prop(prop(api_bindings, "dependency_3"), "meshAssetPath"), [
            viewport,
            obj([("mesh_filename", v("meshes/other.STL"))]),
          ]),
          v("/api/robobook/assets/model/meshes/other.STL"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_2"), "default"), "equal", [
          invoke(prop(prop(api_bindings, "dependency_3"), "meshAssetPath"), [
            viewport,
            obj([("mesh_filename", v("https://example.org/a.obj"))]),
          ]),
          v(""),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    obj([])
  })
}
