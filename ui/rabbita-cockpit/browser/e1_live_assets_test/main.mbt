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
  combine,
  obj,
  merge,
  entries,
  wait,
  promise,
  scalar,
}

///|
let api_bindings : V = obj([])

///|
let root : Ref[V] = Ref(undef())

///|
let digest : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    root.val = make(global_value("URL"), [
      v("../public/e1/assets/"),
      prop(prop(api_bindings, "meta"), "url"),
    ])
    digest.val = v((bytes : V) => {
      call(
        call(
          invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [bytes],
        ),
        "digest",
        [v("hex")],
      )
    })
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("live model has all 23 joints and verifies every shipped geometry hash"),
      v(() => {
        promise(() => {
          let manifest : V = call(global_value("JSON"), "parse", [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                make(global_value("URL"), [v("manifest.json"), root.val]),
              ])
            }),
          ])
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                make(global_value("Set"), [
                  prop(prop(manifest, "robot"), "joints"),
                ]),
                "size",
              ),
              v(23),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(prop(manifest, "robot"), "default_q"), "length"),
              v(23),
            ])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(digest.val, [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  make(global_value("URL"), [v("scene.xml"), root.val]),
                ])
              }),
            ]),
            prop(manifest, "scene_sha256"),
          ])
          |> ignore
          for
            mesh in entries(
              call(global_value("Object"), "values", [prop(manifest, "meshes")]),
            ) {
            let bytes : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                make(global_value("URL"), [prop(mesh, "file"), root.val]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [invoke(digest.val, [bytes]), prop(mesh, "sha256")],
              )
            })
            |> ignore
            let buffer : V = @host.checked(() => {
              call(prop(bytes, "buffer"), "slice", [
                prop(bytes, "byteOffset"),
                combine(prop(bytes, "byteOffset"), prop(bytes, "byteLength")),
              ])
            })
            let geometry : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "decodeMesh"), [
                buffer,
              ])
            })
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                v(
                  scalar(
                    call(geometry, "getAttribute", [v("position")]),
                    "count",
                  ) >=
                  3.0,
                ),
              ])
            })
            |> ignore
            @host.checked(() => call(geometry, "dispose", [])) |> ignore
          }
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(global_value("Array"), "isArray", [prop(manifest, "clips")]),
            ])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                make(global_value("URL"), [v("NOETIX-LICENSE.txt"), root.val]),
                v("utf8"),
              ])
            }),
            make(global_value("RegExp"), [v("Redistribution"), v("")]),
          ])
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    obj([])
  })
}
