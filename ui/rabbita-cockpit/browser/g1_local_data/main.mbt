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
  scalar,
  throw_value,
  wrap_exception,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let k_max_clip_bytes : Ref[V] = Ref(undef())

///|
fn local_model_data(root : V) -> V {
  fn attach(server : V) -> V {
    let files : V = make(global_value("Map"), [])
    let mut manifest : V = undef()
    fn index() -> V {
      let read : V = v((p : V) => {
        call(global_value("JSON"), "parse", [
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "readFileSync",
            [
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "join",
                [root, p],
              ),
              v("utf8"),
            ],
          ),
        ])
      })
      let mapping : V = invoke(read, [v("source/panel-sources.json")])
      let panel : V = call(global_value("JSON"), "parse", [
        call(
          prop(prop(api_bindings, "dependency_0"), "default"),
          "readFileSync",
          [
            make(global_value("URL"), [
              v("../public/g1/panel.json"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ],
        ),
      ])
      let scene : V = call(
        prop(prop(api_bindings, "dependency_0"), "default"),
        "readFileSync",
        [
          call(prop(prop(api_bindings, "dependency_1"), "default"), "join", [
            root,
            v("source/g1/scene.xml"),
          ]),
          v("utf8"),
        ],
      )
      let hash : V = v((x : V) => {
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_2"), "createHash"), [
              v("sha256"),
            ]),
            "update",
            [x],
          ),
          "digest",
          [v("hex")],
        )
      })
      let pins : V = call(global_value("JSON"), "parse", [
        call(
          prop(prop(api_bindings, "dependency_0"), "default"),
          "readFileSync",
          [
            make(global_value("URL"), [
              v("../public/g1/checkpoints.json"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ],
        ),
      ])
      if truthy(v(!same(invoke(hash, [scene]), prop(pins, "scene_sha256")))) {
        return throw_value(
          invoke(global_value("Error"), [v("Scene digest mismatch")]),
        )
      }
      let inventory : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "createHash"),
        [v("sha256")],
      )
      fn visit(rel : V) -> V {
        let f : V = call(
          prop(prop(api_bindings, "dependency_1"), "default"),
          "join",
          [root, v("source/g1"), rel],
        )
        let s : V = call(
          prop(prop(api_bindings, "dependency_0"), "default"),
          "lstatSync",
          [f],
        )
        if truthy(call(s, "isDirectory", [])) {
          for
            name in entries(
              call(
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "readdirSync",
                  [f],
                ),
                "sort",
                [
                  v((a : V, b : V) => {
                    fallback(v(scalar(a, "length") - scalar(b, "length")), () => {
                      if truthy(v(number(a) < number(b))) {
                        v(-1.0)
                      } else if truthy(v(number(a) > number(b))) {
                        v(1)
                      } else {
                        v(0)
                      }
                    })
                  }),
                ],
              ),
            ) {
            visit(
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "join",
                [rel, name],
              ),
            )
            |> ignore
          }
        } else if truthy(call(s, "isFile", [])) {
          call(inventory, "update", [
            combine(
              combine(
                combine(
                  combine(combine(prop(rel, "length"), v(":")), rel),
                  v(":"),
                ),
                invoke(hash, [
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "readFileSync",
                    [f],
                  ),
                ]),
              ),
              v("\n"),
            ),
          ])
          |> ignore
        } else {
          return throw_value(
            invoke(global_value("Error"), [v("Unexpected scene asset")]),
          )
        }
        undef()
      }
      visit(v("")) |> ignore
      if truthy(
          v(
            !same(
              call(inventory, "digest", [v("hex")]),
              prop(pins, "scene_assets_sha256"),
            ),
          ),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("Scene asset inventory mismatch")]),
        )
      }
      for tag in entries(sequence([v("early"), v("final")])) {
        let m : V = invoke(read, [
          combine(combine(v("private/"), tag), v("/model.json")),
        ])
        let pin : V = lookup(pins, tag)
        if truthy(
            fallback(
              fallback(
                fallback(
                  fallback(
                    v(!same(prop(m, "iteration"), prop(pin, "iteration"))),
                    () => {
                      v(
                        !same(
                          prop(m, "sceneSha256"),
                          prop(pins, "scene_sha256"),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !same(
                        lookup(prop(m, "sourceFiles"), v("policy.pt")),
                        prop(pin, "policy"),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !same(
                      lookup(prop(m, "sourceFiles"), v("state.json")),
                      prop(pin, "state"),
                    ),
                  )
                },
              ),
              () => {
                then_value(v(same(tag, v("final"))), () => {
                  v(
                    !same(
                      lookup(prop(m, "sourceFiles"), v("world.pt")),
                      prop(pin, "world"),
                    ),
                  )
                })
              },
            ),
          ) {
          return throw_value(
            invoke(global_value("Error"), [
              combine(v("Wrong checkpoint for "), tag),
            ]),
          )
        }
      }
      let meshes : V = sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              make(global_value("Set"), [
                call(
                  sequence(
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          call(scene, "matchAll", [
                            make(global_value("RegExp"), [
                              v("file=\"(meshes\\/[A-Za-z0-9_]+\\.STL)\""),
                              v("g"),
                            ]),
                          ]),
                        ]),
                      ),
                    ]).cast(),
                  ),
                  "map",
                  [v((m : V) => lookup(m, v(1)))],
                ),
              ]),
            ]),
          ),
        ]).cast(),
      )
      if truthy(
          fallback(v(!truthy(prop(meshes, "length"))), () => {
            v(
              !same(
                prop(mapping, "length"),
                prop(prop(panel, "per_clip"), "length"),
              ),
            )
          }),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("Incomplete browser bundle")]),
        )
      }
      for key in entries(sequence([v("early"), v("final")])) {
        for f in entries(sequence([v("model.json"), v("weights.f32")])) {
          call(files, "set", [
            combine(combine(key, v("/")), f),
            combine(combine(combine(v("private/"), key), v("/")), f),
          ])
          |> ignore
        }
      }
      call(files, "set", [v("scene.xml"), v("source/g1/scene.xml")]) |> ignore
      for f in entries(meshes) {
        call(files, "set", [f, combine(v("source/g1/"), f)]) |> ignore
      }
      let clips : V = call(prop(panel, "per_clip"), "map", [
        v((row : V, i : V) => {
          let group_3138 : V = lookup(mapping, i)
          let idx : V = prop(group_3138, "i")
          let s : V = prop(group_3138, "s")
          if truthy(
              fallback(v(!same(idx, prop(row, "index"))), () => {
                v(
                  !truthy(
                    call(
                      make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("")]),
                      "test",
                      [s],
                    ),
                  ),
                )
              }),
            ) {
            return throw_value(
              invoke(global_value("Error"), [v("Panel identity mismatch")]),
            )
          }
          let key : V = invoke(hash, [
            combine(combine(v("moonrobo.motion-shard.f64le.v1:"), s), v(":120")),
          ])
          let rel : V = combine(
            combine(
              combine(
                combine(v("source/clips/"), call(key, "slice", [v(0), v(2)])),
                v("/"),
              ),
              key,
            ),
            v(".f64"),
          )
          let meta : V = invoke(read, [combine(rel, v(".json"))])
          if truthy(
              fallback(v(!same(prop(meta, "source_sha256"), s)), () => {
                v(
                  !same(
                    prop(meta, "frames"),
                    combine(prop(row, "expected_steps"), v(1)),
                  ),
                )
              }),
            ) {
            return throw_value(
              invoke(global_value("Error"), [v("Unmatched motion shard")]),
            )
          }
          let url : V = combine(combine(v("clips/"), idx), v(".f64"))
          call(files, "set", [url, rel]) |> ignore
          return obj([
            ("index", idx),
            ("name", prop(row, "clip")),
            ("group", v("Evaluation panel")),
            (
              "label",
              call(
                call(
                  call(call(prop(row, "clip"), "split", [v("/")]), "at", [
                    v(-1.0),
                  ]),
                  "replace",
                  [make(global_value("RegExp"), [v("__.*$"), v("")]), v("")],
                ),
                "replaceAll",
                [v("_"), v(" ")],
              ),
            ),
            ("frames", prop(meta, "frames")),
            ("sha256", prop(meta, "state_sha256")),
            ("url", url),
          ])
        }),
      ])
      if truthy(
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "existsSync",
            [
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "join",
                [root, v("source/showcase-clips")],
              ),
            ],
          ),
        ) {
        let menu : V = call(global_value("JSON"), "parse", [
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "readFileSync",
            [
              make(global_value("URL"), [
                v("./showcase-motions.json"),
                prop(prop(api_bindings, "meta"), "url"),
              ]),
              v("utf8"),
            ],
          ),
        ])
        let bytes : V = call(
          prop(prop(api_bindings, "dependency_0"), "default"),
          "readFileSync",
          [
            call(prop(prop(api_bindings, "dependency_1"), "default"), "join", [
              root,
              v("source/catalog.json"),
            ]),
          ],
        )
        if truthy(
            fallback(
              v(!same(invoke(hash, [bytes]), prop(menu, "catalogSha256"))),
              () => {
                v(
                  !same(
                    lookup(
                      prop(invoke(read, [v("source/receipt.json")]), "files"),
                      v("catalog.json"),
                    ),
                    prop(menu, "catalogSha256"),
                  ),
                )
              },
            ),
          ) {
          return throw_value(
            invoke(global_value("Error"), [v("Showcase catalog mismatch")]),
          )
        }
        let trained : V = call(global_value("JSON"), "parse", [bytes])
        let ids : V = make(global_value("Set"), [
          call(clips, "map", [v((c : V) => prop(c, "index"))]),
        ])
        for c in entries(prop(menu, "clips")) {
          if truthy(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(call(ids, "has", [prop(c, "index")]), () => {
                            v(
                              !truthy(
                                call(global_value("Number"), "isSafeInteger", [
                                  prop(c, "index"),
                                ]),
                              ),
                            )
                          }),
                          () => {
                            v(
                              !truthy(
                                call(global_value("Number"), "isSafeInteger", [
                                  prop(c, "frames"),
                                ]),
                              ),
                            )
                          },
                        ),
                        () => v(number(prop(c, "frames")) < 2.0),
                      ),
                      () => {
                        v(
                          number(prop(c, "frames")) * 608.0 >
                          number(k_max_clip_bytes.val),
                        )
                      },
                    ),
                    () => {
                      v(
                        !truthy(
                          call(
                            make(global_value("RegExp"), [
                              v("^[0-9a-f]{64}$"),
                              v(""),
                            ]),
                            "test",
                            [prop(c, "source")],
                          ),
                        ),
                      )
                    },
                  ),
                  () => {
                    then_value(v(number(prop(c, "index")) >= 0.0), () => {
                      fallback(
                        fallback(
                          v(
                            !same(
                              lookup(
                                prop(trained, "motion_names"),
                                prop(c, "index"),
                              ),
                              prop(c, "name"),
                            ),
                          ),
                          () => {
                            v(
                              !same(
                                lookup(
                                  prop(trained, "motion_sha256"),
                                  prop(c, "index"),
                                ),
                                prop(c, "source"),
                              ),
                            )
                          },
                        ),
                        () => v(!same(prop(c, "fps"), v(120))),
                      )
                    })
                  },
                ),
                () => {
                  then_value(v(number(prop(c, "index")) < 0.0), () => {
                    v(!same(prop(c, "fps"), v(30)))
                  })
                },
              ),
            ) {
            return throw_value(
              invoke(global_value("Error"), [v("Invalid showcase identity")]),
            )
          }
          let key : V = invoke(hash, [
            combine(
              combine(
                combine(v("moonrobo.motion-shard.f64le.v1:"), prop(c, "source")),
                v(":"),
              ),
              prop(c, "fps"),
            ),
          ])
          let rel : V = combine(
            combine(
              combine(
                combine(
                  v("source/showcase-clips/"),
                  call(key, "slice", [v(0), v(2)]),
                ),
                v("/"),
              ),
              key,
            ),
            v(".f64"),
          )
          let meta : V = invoke(read, [combine(rel, v(".json"))])
          if truthy(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        v(
                          !same(
                            prop(meta, "format"),
                            v("moonrobo.motion-shard.f64le.v1"),
                          ),
                        ),
                        () => {
                          v(
                            !same(
                              prop(meta, "source_sha256"),
                              prop(c, "source"),
                            ),
                          )
                        },
                      ),
                      () => v(!same(prop(meta, "source_fps"), prop(c, "fps"))),
                    ),
                    () => v(!same(prop(meta, "frames"), prop(c, "frames"))),
                  ),
                  () => v(!same(prop(meta, "state_sha256"), prop(c, "sha256"))),
                ),
                () => {
                  v(
                    !same(
                      prop(
                        call(
                          prop(prop(api_bindings, "dependency_0"), "default"),
                          "statSync",
                          [
                            call(
                              prop(
                                prop(api_bindings, "dependency_1"),
                                "default",
                              ),
                              "join",
                              [root, rel],
                            ),
                          ],
                        ),
                        "size",
                      ),
                      v(number(prop(c, "frames")) * 608.0),
                    ),
                  )
                },
              ),
            ) {
            return throw_value(
              invoke(global_value("Error"), [v("Unmatched showcase reference")]),
            )
          }
          let url : V = combine(
            combine(v("clips/"), prop(c, "index")),
            v(".f64"),
          )
          call(files, "set", [url, rel]) |> ignore
          call(ids, "add", [prop(c, "index")]) |> ignore
          call(clips, "push", [
            obj([
              ("index", prop(c, "index")),
              ("name", prop(c, "name")),
              ("label", prop(c, "label")),
              ("group", prop(c, "group")),
              ("frames", prop(c, "frames")),
              ("sha256", prop(c, "sha256")),
              ("url", url),
            ]),
          ])
          |> ignore
        }
      }
      return obj([
        ("meshes", meshes),
        ("clips", clips),
        ("sceneSha256", invoke(hash, [scene])),
      ])
    }
    call(prop(server, "middlewares"), "use", [
      v("/g1-data"),
      v((req : V, res : V) => {
        call(res, "setHeader", [v("Cache-Control"), v("no-store")]) |> ignore
        call(res, "setHeader", [v("X-Content-Type-Options"), v("nosniff")])
        |> ignore
        let stop : V = v((n : V, msg : V) => {
          put(res, "statusCode", n) |> ignore
          call(res, "end", [msg]) |> ignore
          undef()
        })
        if truthy(
            fallback(v(!truthy(root)), () => {
              v(
                !truthy(
                  call(
                    sequence([v("127.0.0.1"), v("::1"), v("::ffff:127.0.0.1")]),
                    "includes",
                    [prop(prop(req, "socket"), "remoteAddress")],
                  ),
                ),
              )
            }),
          ) {
          return invoke(stop, [v(404), v("Local G1 bundle is unavailable")])
        }
        if truthy(
            then_value(v(!same(prop(req, "method"), v("GET"))), () => {
              v(!same(prop(req, "method"), v("HEAD")))
            }),
          ) {
          return invoke(stop, [v(405), v("Read only")])
        }
        let attempted = wrap_exception(() => {
          ({
            manifest = fallback(manifest, () => index())
            manifest
          })
          |> ignore
          let key : V = call(
            prop(
              make(global_value("URL"), [
                prop(req, "url"),
                v("http://localhost"),
              ]),
              "pathname",
            ),
            "slice",
            [v(1)],
          )
          if truthy(v(same(key, v("manifest.json")))) {
            call(res, "setHeader", [v("Content-Type"), v("application/json")])
            |> ignore
            return call(res, "end", [
              if truthy(v(same(prop(req, "method"), v("HEAD")))) {
                undef()
              } else {
                call(global_value("JSON"), "stringify", [manifest])
              },
            ])
          }
          if truthy(v(!truthy(call(files, "has", [key])))) {
            return invoke(stop, [v(404), v("Asset unavailable")])
          }
          let file : V = call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "join",
            [root, call(files, "get", [key])],
          )
          let stat : V = call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "statSync",
            [file],
          )
          call(res, "setHeader", [
            v("Content-Type"),
            if truthy(call(key, "endsWith", [v(".json")])) {
              v("application/json")
            } else if truthy(call(key, "endsWith", [v(".xml")])) {
              v("application/xml")
            } else {
              v("application/octet-stream")
            },
          ])
          |> ignore
          call(res, "setHeader", [v("Content-Length"), prop(stat, "size")])
          |> ignore
          if truthy(v(same(prop(req, "method"), v("HEAD")))) {
            return call(res, "end", [])
          }
          let stream : V = call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "createReadStream",
            [file],
          )
          call(stream, "on", [v("error"), v(() => call(res, "destroy", []))])
          |> ignore
          call(res, "on", [v("close"), v(() => call(stream, "destroy", []))])
          |> ignore
          call(stream, "pipe", [res]) |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            ignore(thrown)
            return invoke(stop, [
              v(503),
              v("The local checkpoint or motion bundle is incomplete."),
            ])
          }
        }
        undef()
      }),
    ])
    |> ignore
    undef()
  }
  return obj([
    ("name", v("moonrobo-local-g1")),
    ("configureServer", v(attach)),
    ("configurePreviewServer", v(attach)),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  k_max_clip_bytes.val = v(16.0 * 1024.0 * 1024.0)
  obj([("localModelData", v(local_model_data))])
}
