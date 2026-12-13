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
  truthy,
  same,
  obj,
  sequence,
  entries,
  optional_method,
  wait,
  promise,
  throw_value,
  wrap_async,
}

///|
fn create_xr_view(session : V) -> V {
  promise(() => {
    let gl : V = @host.checked(() => {
      call(
        call(global_value("document"), "createElement", [v("canvas")]),
        "getContext",
        [v("webgl"), obj([("alpha", v(false))])],
      )
    })
    if truthy(v(!truthy(gl))) {
      return @host.reject(
        make(global_value("Error"), [v("WebGL could not start")]),
      )
    }
    let attempted = wrap_async(() => {
      wait(() => call(gl, "makeXRCompatible", [])) |> ignore
      let layer : V = @host.checked(() => {
        make(global_value("XRWebGLLayer"), [session, gl])
      })
      @host.checked(() => {
        call(session, "updateRenderState", [obj([("baseLayer", layer)])])
      })
      |> ignore
      let compile : V = v((kind : V, source : V) => {
        let shader : V = call(gl, "createShader", [kind])
        call(gl, "shaderSource", [shader, source]) |> ignore
        call(gl, "compileShader", [shader]) |> ignore
        if truthy(
            v(
              !truthy(
                call(gl, "getShaderParameter", [
                  shader,
                  prop(gl, "COMPILE_STATUS"),
                ]),
              ),
            ),
          ) {
          return throw_value(
            make(global_value("Error"), [call(gl, "getShaderInfoLog", [shader])]),
          )
        }
        return shader
      })
      let program : V = @host.checked(() => call(gl, "createProgram", []))
      @host.checked(() => {
        call(gl, "attachShader", [
          program,
          invoke(compile, [
            prop(gl, "VERTEX_SHADER"),
            v(
              "\n      attribute vec2 point;\n      uniform mat4 projection, eye, head;\n      varying vec2 uv;\n      void main() {\n        uv = vec2(.5 + point.x, .5 - point.y);\n        gl_Position = projection * eye * head * vec4(point.x * 1.44, point.y * 1.12, -1.8, 1.);\n      }",
            ),
          ]),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(gl, "attachShader", [
          program,
          invoke(compile, [
            prop(gl, "FRAGMENT_SHADER"),
            v(
              "\n      precision mediump float;\n      uniform sampler2D camera;\n      varying vec2 uv;\n      void main() { gl_FragColor = texture2D(camera, uv); }",
            ),
          ]),
        ])
      })
      |> ignore
      @host.checked(() => call(gl, "linkProgram", [program])) |> ignore
      if truthy(
          @host.checked(() => {
            v(
              !truthy(
                call(gl, "getProgramParameter", [
                  program,
                  prop(gl, "LINK_STATUS"),
                ]),
              ),
            )
          }),
        ) {
        return @host.reject(
          make(global_value("Error"), [call(gl, "getProgramInfoLog", [program])]),
        )
      }
      @host.checked(() => call(gl, "useProgram", [program])) |> ignore
      @host.checked(() => {
        call(gl, "bindBuffer", [
          prop(gl, "ARRAY_BUFFER"),
          call(gl, "createBuffer", []),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(gl, "bufferData", [
          prop(gl, "ARRAY_BUFFER"),
          make(global_value("Float32Array"), [
            sequence([
              v(-0.5),
              v(-0.5),
              v(0.5),
              v(-0.5),
              v(-0.5),
              v(0.5),
              v(0.5),
              v(0.5),
            ]),
          ]),
          prop(gl, "STATIC_DRAW"),
        ])
      })
      |> ignore
      let point : V = @host.checked(() => {
        call(gl, "getAttribLocation", [program, v("point")])
      })
      @host.checked(() => call(gl, "enableVertexAttribArray", [point]))
      |> ignore
      @host.checked(() => {
        call(gl, "vertexAttribPointer", [
          point,
          v(2),
          prop(gl, "FLOAT"),
          v(false),
          v(0),
          v(0),
        ])
      })
      |> ignore
      let projection : V = @host.checked(() => {
        call(gl, "getUniformLocation", [program, v("projection")])
      })
      let eye : V = @host.checked(() => {
        call(gl, "getUniformLocation", [program, v("eye")])
      })
      let head : V = @host.checked(() => {
        call(gl, "getUniformLocation", [program, v("head")])
      })
      @host.checked(() => {
        call(gl, "bindTexture", [
          prop(gl, "TEXTURE_2D"),
          call(gl, "createTexture", []),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(gl, "texParameteri", [
          prop(gl, "TEXTURE_2D"),
          prop(gl, "TEXTURE_MIN_FILTER"),
          prop(gl, "LINEAR"),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(gl, "texParameteri", [
          prop(gl, "TEXTURE_2D"),
          prop(gl, "TEXTURE_MAG_FILTER"),
          prop(gl, "LINEAR"),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(gl, "texParameteri", [
          prop(gl, "TEXTURE_2D"),
          prop(gl, "TEXTURE_WRAP_S"),
          prop(gl, "CLAMP_TO_EDGE"),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(gl, "texParameteri", [
          prop(gl, "TEXTURE_2D"),
          prop(gl, "TEXTURE_WRAP_T"),
          prop(gl, "CLAMP_TO_EDGE"),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(gl, "clearColor", [v(0.025), v(0.035), v(0.045), v(1)])
      })
      |> ignore
      let mut previous : V = v(-1.0)
      return @host.checked(() => {
        obj([
          (
            "dispose",
            v(() => {
              optional_method(
                call(gl, "getExtension", [v("WEBGL_lose_context")]),
                "loseContext",
                [],
              )
              |> ignore
              undef()
            }),
          ),
          (
            "draw",
            v((pose : V, canvas : V, revision : V) => {
              if truthy(call(gl, "isContextLost", [])) {
                return throw_value(
                  make(global_value("Error"), [v("VR display disconnected")]),
                )
              }
              call(gl, "bindFramebuffer", [
                prop(gl, "FRAMEBUFFER"),
                prop(layer, "framebuffer"),
              ])
              |> ignore
              call(gl, "clear", [prop(gl, "COLOR_BUFFER_BIT")]) |> ignore
              if truthy(v(!truthy(pose))) {
                return undef()
              }
              if truthy(v(!same(revision, previous))) {
                call(gl, "texImage2D", [
                  prop(gl, "TEXTURE_2D"),
                  v(0),
                  prop(gl, "RGBA"),
                  prop(gl, "RGBA"),
                  prop(gl, "UNSIGNED_BYTE"),
                  canvas,
                ])
                |> ignore
                ({
                  previous = revision
                  previous
                })
                |> ignore
              }
              call(gl, "uniformMatrix4fv", [
                head,
                v(false),
                prop(prop(pose, "transform"), "matrix"),
              ])
              |> ignore
              for view in entries(prop(pose, "views")) {
                let viewport : V = call(layer, "getViewport", [view])
                call(gl, "viewport", [
                  prop(viewport, "x"),
                  prop(viewport, "y"),
                  prop(viewport, "width"),
                  prop(viewport, "height"),
                ])
                |> ignore
                call(gl, "uniformMatrix4fv", [
                  projection,
                  v(false),
                  prop(view, "projectionMatrix"),
                ])
                |> ignore
                call(gl, "uniformMatrix4fv", [
                  eye,
                  v(false),
                  prop(prop(prop(view, "transform"), "inverse"), "matrix"),
                ])
                |> ignore
                call(gl, "drawArrays", [prop(gl, "TRIANGLE_STRIP"), v(0), v(4)])
                |> ignore
              }
              undef()
            }),
          ),
        ])
      })
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          optional_method(
            call(gl, "getExtension", [v("WEBGL_lose_context")]),
            "loseContext",
            [],
          )
        })
        |> ignore
        return @host.reject(error_value)
      }
    }
  })
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([("createXrView", v(create_xr_view))])
}
