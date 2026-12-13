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
  put,
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  merge,
  fallback,
  default_value,
  wait,
  promise,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let out_value : Ref[V] = Ref(undef())

///|
let canvas : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    out_value.val = call(global_value("document"), "querySelector", [
      v("output"),
    ])
    canvas.val = call(global_value("document"), "querySelector", [v("canvas")])
    let attempted = wrap_async(() => {
      let read : V = v((path : V, arg_1 : V) => {
        promise(() => {
          let kind : V = default_value(arg_1, () => v("json"))
          call(
            wait(() => {
              invoke(global_value("fetch"), [
                combine(v("../public/e1/assets/"), path),
              ])
            }),
            string(kind),
            [],
          )
        })
      })
      let assets : V = {
        let pending_item = invoke(
          prop(prop(api_bindings, "dependency_0"), "loadReplayAssets"),
          [wait(() => invoke(read, [v("manifest.json")])), read],
        )
        wait(() => pending_item)
      }
      let viewer : V = @host.checked(() => {
        make(prop(prop(api_bindings, "dependency_0"), "E1Viewer"), [
          canvas.val,
          assets,
        ])
      })
      let gl : V = @host.checked(() => {
        call(prop(viewer, "renderer"), "getContext", [])
      })
      let pixels : V = v(() => {
        let data : V = make(global_value("Uint8Array"), [
          v(
            number(prop(canvas.val, "width")) *
            number(prop(canvas.val, "height")) *
            4.0,
          ),
        ])
        call(gl, "readPixels", [
          v(0),
          v(0),
          prop(canvas.val, "width"),
          prop(canvas.val, "height"),
          prop(gl, "RGBA"),
          prop(gl, "UNSIGNED_BYTE"),
          data,
        ])
        |> ignore
        return make(global_value("Uint32Array"), [prop(data, "buffer")])
      })
      @host.checked(() => call(viewer, "setView", [v("side")])) |> ignore
      let side : V = @host.checked(() => invoke(pixels, []))
      @host.checked(() => call(viewer, "setView", [v("front")])) |> ignore
      let front : V = @host.checked(() => invoke(pixels, []))
      let diff : V = @host.checked(() => {
        call(side, "reduce", [
          v((n : V, p : V, i : V) => combine(n, v(!same(p, lookup(front, i))))),
          v(0),
        ])
      })
      let colors : V = @host.checked(() => {
        prop(make(global_value("Set"), [front]), "size")
      })
      let group_785 : V = prop(prop(prop(viewer, "renderer"), "info"), "render")
      let calls : V = prop(group_785, "calls")
      let triangles : V = prop(group_785, "triangles")
      let err : V = @host.checked(() => call(gl, "getError", []))
      if truthy(
          fallback(
            fallback(fallback(err, () => v(number(colors) < 100.0)), () => {
              v(number(calls) < 25.0)
            }),
            () => v(number(diff) < 5000.0),
          ),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            call(global_value("JSON"), "stringify", [
              obj([
                ("err", err),
                ("colors", colors),
                ("calls", calls),
                ("triangles", triangles),
                ("diff", diff),
              ]),
            ]),
          ]),
        )
      }
      @host.checked(() => {
        put(
          out_value.val,
          "value",
          combine(
            v("Passed "),
            call(global_value("JSON"), "stringify", [
              obj([
                ("colors", colors),
                ("calls", calls),
                ("triangles", triangles),
                ("diff", diff),
              ]),
            ]),
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        put(global_value("document"), "title", prop(out_value.val, "value"))
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let e = thrown
        @host.checked(() => {
          put(out_value.val, "value", combine(v("Failed "), prop(e, "stack")))
        })
        |> ignore
      }
    }
    obj([])
  })
}
