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
  same,
  obj,
  merge,
  sequence,
  spread,
  fallback,
  coalesce,
  then_value,
  default_value,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let asset_types : Ref[V] = Ref(undef())

///|
let headers : Ref[V] = Ref(undef())

///|
fn create_adapter(arg_0 : V) -> V {
  let group_839 : V = default_value(arg_0, () => obj([]))
  let camera : V = default_value(prop(group_839, "camera"), () => {
    v("http://127.0.0.1:4195")
  })
  let tls : V = prop(group_839, "tls")
  let password : V = prop(group_839, "password")
  let fetch_camera : V = default_value(prop(group_839, "fetchCamera"), () => {
    global_value("fetch")
  })
  let source : V = make(global_value("URL"), [camera])
  if truthy(
      fallback(
        fallback(v(!same(prop(source, "origin"), camera)), () => {
          v(!same(prop(source, "protocol"), v("http:")))
        }),
        () => v(!same(prop(source, "hostname"), v("127.0.0.1"))),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "Camera origin must be a loopback HTTP URL such as http://127.0.0.1:4195",
        ),
      ]),
    )
  }
  if truthy(
      then_value(tls, () => {
        fallback(v(!truthy(password)), () => {
          v(scalar(password, "length") < 16.0)
        })
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("HTTPS requires MOONROBO_VR_PASSWORD with at least 16 characters"),
      ]),
    )
  }
  let expected : V = then_value(password, () => {
    call(global_value("Buffer"), "from", [
      v(
        "Basic " +
        string(
          call(
            call(global_value("Buffer"), "from", [
              v("moonrobo:" + string(password)),
            ]),
            "toString",
            [v("base64")],
          ),
        ),
      ),
    ])
  })
  let assets : V = make(global_value("Map"), [
    call(
      sequence(
        spread([v(call(global_value("Array"), "from", [asset_types.val]))]).cast(),
      ),
      "map",
      [
        v((arg_0 : V) => {
          let group_1459 : V = arg_0
          let path : V = opt(group_1459, "0")
          let group_1466 : V = opt(group_1459, "1")
          let file : V = opt(group_1466, "0")
          let type_value : V = opt(group_1466, "1")
          sequence([
            path,
            sequence([
              invoke(prop(prop(api_bindings, "dependency_3"), "readFileSync"), [
                make(global_value("URL"), [
                  file,
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
              ]),
              type_value,
            ]),
          ])
        }),
      ],
    ),
  ])
  let handler : V = v((request : V, response : V) => {
    promise(() => {
      let send : V = v((status : V, type_value : V, data : V, arg_3 : V) => {
        let extra : V = default_value(arg_3, () => obj([]))
        if truthy(prop(response, "destroyed")) {
          return undef()
        }
        call(response, "writeHead", [
          status,
          merge([
            obj([]),
            headers.val,
            obj([("Content-Type", type_value)]),
            extra,
            obj([]),
          ]),
        ])
        |> ignore
        call(response, "end", [data]) |> ignore
        undef()
      })
      if truthy(expected) {
        let sent : V = @host.checked(() => {
          call(global_value("Buffer"), "from", [
            coalesce(prop(prop(request, "headers"), "authorization"), () => {
              v("")
            }),
          ])
        })
        if truthy(
            @host.checked(() => {
              fallback(
                v(!same(prop(sent, "length"), prop(expected, "length"))),
                () => {
                  v(
                    !truthy(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_2"),
                          "timingSafeEqual",
                        ),
                        [sent, expected],
                      ),
                    ),
                  )
                },
              )
            }),
          ) {
          @host.checked(() => {
            invoke(send, [
              v(401),
              v("text/plain"),
              v("Sign in to MoonRobo VR"),
              obj([
                (
                  "WWW-Authenticate",
                  v("Basic realm=\"MoonRobo VR\", charset=\"UTF-8\""),
                ),
              ]),
            ])
          })
          |> ignore
          return undef()
        }
      }
      if truthy(v(!same(prop(request, "method"), v("GET")))) {
        @host.checked(() => {
          invoke(send, [
            v(405),
            v("text/plain"),
            v("Method not allowed"),
            obj([("Allow", v("GET"))]),
          ])
        })
        |> ignore
        return undef()
      }
      let path : V = @host.checked(() => {
        lookup(call(prop(request, "url"), "split", [v("?"), v(1)]), v(0))
      })
      if truthy(@host.checked(() => call(assets, "has", [path]))) {
        let group_2364 : V = @host.checked(() => call(assets, "get", [path]))
        let data : V = opt(group_2364, "0")
        let type_value : V = opt(group_2364, "1")
        @host.checked(() => invoke(send, [v(200), type_value, data])) |> ignore
        return undef()
      }
      if truthy(
          then_value(v(!same(path, v("/status"))), () => {
            v(!same(path, v("/snapshot.jpg")))
          }),
        ) {
        @host.checked(() => {
          invoke(send, [v(404), v("text/plain"), v("Not found")])
        })
        |> ignore
        return undef()
      }
      let attempted = wrap_async(() => {
        let upstream : V = wait(() => {
          invoke(fetch_camera, [
            make(global_value("URL"), [path, source]),
            obj([
              (
                "signal",
                call(global_value("AbortSignal"), "timeout", [v(1200)]),
              ),
              ("redirect", v("error")),
            ]),
          ])
        })
        if truthy(v(!truthy(prop(upstream, "ok")))) {
          return @host.reject(
            make(global_value("Error"), [v("Camera unavailable")]),
          )
        }
        let data : V = call(global_value("Buffer"), "from", [
          wait(() => call(upstream, "arrayBuffer", [])),
        ])
        @host.checked(() => {
          invoke(send, [
            v(200),
            if truthy(v(same(path, v("/status")))) {
              v("application/json")
            } else {
              v("image/jpeg")
            },
            data,
          ])
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          ignore(thrown)
          @host.checked(() => {
            invoke(send, [v(503), v("text/plain"), v("Camera unavailable")])
          })
          |> ignore
        }
      }
      undef()
    })
  })
  return if truthy(tls) {
    invoke(prop(prop(api_bindings, "dependency_1"), "createServer"), [
      tls, handler,
    ])
  } else {
    invoke(prop(prop(api_bindings, "dependency_0"), "createServer"), [handler])
  }
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  asset_types.val = make(global_value("Map"), [
    sequence(
      spread([
        sequence([
          sequence([
            v("/"),
            sequence([v("index.html"), v("text/html; charset=utf-8")]),
          ]),
        ]),
        sequence([
          sequence([
            v("/style.css"),
            sequence([v("style.css"), v("text/css; charset=utf-8")]),
          ]),
        ]),
        v(
          call(global_value("Array"), "from", [
            call(sequence([v("app"), v("pose"), v("xr-view")]), "map", [
              v((name : V) => {
                sequence([
                  v("/" + string(name) + ".mjs"),
                  sequence([
                    v(string(name) + ".mjs"),
                    v("text/javascript; charset=utf-8"),
                  ]),
                ])
              }),
            ]),
          ]),
        ),
      ]).cast(),
    ),
  ])
  headers.val = obj([
    ("Cache-Control", v("no-store")),
    (
      "Content-Security-Policy",
      v(
        "default-src 'self'; object-src 'none'; frame-ancestors 'none'; base-uri 'none'",
      ),
    ),
    ("Permissions-Policy", v("xr-spatial-tracking=(self)")),
    ("X-Content-Type-Options", v("nosniff")),
    ("Referrer-Policy", v("no-referrer")),
  ])
  if truthy(
      then_value(lookup(prop(global_value("process"), "argv"), v(1)), () => {
        v(
          same(
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_4"), "pathToFileURL"),
                [lookup(prop(global_value("process"), "argv"), v(1))],
              ),
              "href",
            ),
            prop(prop(api_bindings, "meta"), "url"),
          ),
        )
      }),
    ) {
    let group_3154 : V = prop(global_value("process"), "env")
    let host : V = default_value(prop(group_3154, "MOONROBO_VR_HOST"), () => {
      v("127.0.0.1")
    })
    let port : V = default_value(prop(group_3154, "MOONROBO_VR_PORT"), () => {
      v("4196")
    })
    let cert_file : V = prop(group_3154, "MOONROBO_VR_CERT")
    let key_file : V = prop(group_3154, "MOONROBO_VR_KEY")
    let password : V = prop(group_3154, "MOONROBO_VR_PASSWORD")
    let camera : V = prop(group_3154, "MOONROBO_VR_CAMERA")
    if truthy(
        fallback(
          fallback(
            v(
              !same(
                invoke(global_value("Boolean"), [cert_file]),
                invoke(global_value("Boolean"), [key_file]),
              ),
            ),
            () => {
              then_value(v(!same(host, v("127.0.0.1"))), () => {
                v(!truthy(cert_file))
              })
            },
          ),
          () => then_value(password, () => v(!truthy(cert_file))),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v(
            "LAN access and password authentication require a TLS certificate and key",
          ),
        ]),
      )
    }
    let tls : V = then_value(cert_file, () => {
      obj([
        (
          "cert",
          invoke(prop(prop(api_bindings, "dependency_3"), "readFileSync"), [
            cert_file,
          ]),
        ),
        (
          "key",
          invoke(prop(prop(api_bindings, "dependency_3"), "readFileSync"), [
            key_file,
          ]),
        ),
      ])
    })
    let server : V = create_adapter(
      obj([("camera", camera), ("tls", tls), ("password", password)]),
    )
    call(server, "listen", [
      invoke(global_value("Number"), [port]),
      host,
      v(() => {
        call(global_value("console"), "log", [
          v(
            "MoonRobo PICO 4 · " +
            string(if truthy(tls) { v("https") } else { v("http") }) +
            "://" +
            string(host) +
            ":" +
            string(prop(call(server, "address", []), "port")) +
            "/",
          ),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  obj([("createAdapter", v(create_adapter))])
}
