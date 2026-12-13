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
    invoke(prop(prop(api_bindings, "dependency_0"), "test"), [
      v("browser mesh decoder rejects a truncated or out-of-range triangle"),
      v(() => {
        let buffer : V = make(global_value("ArrayBuffer"), [v(56)])
        let data : V = make(global_value("DataView"), [buffer])
        call(data, "setUint32", [v(0), v(3), v(true)]) |> ignore
        call(data, "setUint32", [v(4), v(3), v(true)]) |> ignore
        call(make(global_value("Float32Array"), [buffer, v(8), v(9)]), "set", [
          sequence([v(0), v(0), v(0), v(1), v(0), v(0), v(0), v(1), v(0)]),
        ])
        |> ignore
        call(make(global_value("Uint32Array"), [buffer, v(44), v(3)]), "set", [
          sequence([v(0), v(1), v(2)]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            call(
              invoke(prop(prop(api_bindings, "dependency_4"), "decodeMesh"), [
                buffer,
              ]),
              "getAttribute",
              [v("position")],
            ),
            "count",
          ),
          v(3),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "decodeMesh"), [
              call(buffer, "slice", [v(0), v(-4.0)]),
            ])
          }),
        ])
        |> ignore
        call(data, "setUint32", [v(52), v(3), v(true)]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "decodeMesh"), [
              buffer,
            ])
          }),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "test"), [
      v(
        "every shipped mesh and motion agrees with its Spark export digest and layout",
      ),
      v(() => {
        promise(() => {
          let base : V = @host.checked(() => {
            make(global_value("URL"), [
              v("../public/e1/assets/"),
              prop(prop(api_bindings, "meta"), "url"),
            ])
          })
          let manifest : V = call(global_value("JSON"), "parse", [
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "readFile",
                [
                  make(global_value("URL"), [v("manifest.json"), base]),
                  v("utf8"),
                ],
              )
            }),
          ])
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(prop(manifest, "robot"), "joints"), "length"),
              v(23),
            ])
          })
          |> ignore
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
          let sha : V = v((bytes : V) => {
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
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(sha, [
              wait(() => {
                call(
                  prop(prop(api_bindings, "dependency_2"), "default"),
                  "readFile",
                  [make(global_value("URL"), [v("scene.xml"), base])],
                )
              }),
            ]),
            prop(manifest, "scene_sha256"),
          ])
          |> ignore
          for
            item in entries(
              call(global_value("Object"), "values", [prop(manifest, "meshes")]),
            ) {
            let bytes : V = wait(() => {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "readFile",
                [make(global_value("URL"), [prop(item, "file"), base])],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [invoke(sha, [bytes]), prop(item, "sha256")],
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
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  v(scalar(prop(geometry, "index"), "count") / 3.0),
                  prop(item, "triangles"),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(geometry, "dispose", [])) |> ignore
          }
          let panel : V = call(global_value("JSON"), "parse", [
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "readFile",
                [
                  make(global_value("URL"), [
                    v("panel-7000/manifest.json"),
                    base,
                  ]),
                  v("utf8"),
                ],
              )
            }),
          ])
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(panel, "actor_sha256"),
              v(
                "1fb12d353b0187efed1d9a2984c8a7790a5277b91e29f339f112571a44ff5a60",
              ),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                call(prop(panel, "clips"), "map", [
                  v((clip : V) => {
                    sequence([prop(clip, "id"), prop(clip, "frames")])
                  }),
                ]),
                sequence([
                  sequence([v("7k-turn"), v(576)]),
                  sequence([v("7k-stoop"), v(744)]),
                  sequence([v("7k-lift"), v(574)]),
                ]),
              ],
            )
          })
          |> ignore
          let corrected : V = call(global_value("JSON"), "parse", [
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "readFile",
                [
                  make(global_value("URL"), [
                    v("panel-7000-anatomical/manifest.json"),
                    base,
                  ]),
                  v("utf8"),
                ],
              )
            }),
          ])
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(corrected, "actor_sha256"),
              prop(panel, "actor_sha256"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(corrected, "source_checkpoint_sha256"),
              prop(panel, "source_checkpoint_sha256"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(corrected, "clips"), "length"),
              v(4),
            ])
          })
          |> ignore
          for clip in entries(prop(corrected, "clips")) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(clip, "reference_sha256"),
                  make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  v(
                    number(prop(clip, "frames")) <=
                    number(combine(prop(clip, "expected_steps"), v(1))),
                  ),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  v(
                    same(
                      prop(clip, "frames"),
                      combine(prop(clip, "expected_steps"), v(1)),
                    ),
                  ),
                  prop(clip, "completed"),
                ],
              )
            })
            |> ignore
          }
          let retrained : V = sequence([])
          for
            element_2540 in entries(
              sequence([
                sequence([v(7000), v("comparison")]),
                sequence([v(14000), v("final")]),
              ]),
            ) {
            let group_2540 : V = element_2540
            let iteration : V = opt(group_2540, "0")
            let report : V = opt(group_2540, "1")
            let index : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(
                  prop(prop(api_bindings, "dependency_2"), "default"),
                  "readFile",
                  [
                    make(global_value("URL"), [
                      v("retrained-" + string(iteration) + "/manifest.json"),
                      base,
                    ]),
                    v("utf8"),
                  ],
                )
              }),
            ])
            let evaluation : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(
                  prop(prop(api_bindings, "dependency_2"), "default"),
                  "readFile",
                  [
                    make(global_value("URL"), [
                      v("../retrain/" + string(report) + ".json"),
                      base,
                    ]),
                    v("utf8"),
                  ],
                )
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(index, "actor_sha256"),
                  prop(evaluation, "actor_archive_sha256"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(index, "source_checkpoint_sha256"),
                  prop(evaluation, "source_checkpoint_sha256"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(index, "clips"), "length"), v(40)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    make(global_value("Set"), [
                      call(prop(index, "clips"), "map", [
                        v((c : V) => prop(c, "clip_id")),
                      ]),
                    ]),
                    "size",
                  ),
                  v(40),
                ],
              )
            })
            |> ignore
            for
              element_3109 in entries(call(prop(index, "clips"), "entries", [])) {
              let group_3109 : V = element_3109
              let i : V = opt(group_3109, "0")
              let clip : V = opt(group_3109, "1")
              let measurement : V = lookup(prop(evaluation, "per_clip"), i)
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(clip, "panel_index"), i],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(clip, "checkpoint"), iteration],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(clip, "clip_id"), prop(measurement, "clip_id")],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(clip, "completed"),
                    prop(measurement, "completed_full_duration"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(clip, "frames"),
                    combine(prop(measurement, "executed_steps"), v(1)),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(clip, "expected_steps"),
                    prop(measurement, "expected_steps"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(clip, "normalized_return"),
                    prop(measurement, "normalized_return"),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              call(
                retrained,
                "push",
                spread([
                  v(call(global_value("Array"), "from", [prop(index, "clips")])),
                ]).cast(),
              )
            })
            |> ignore
          }
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                make(global_value("Set"), [
                  call(retrained, "map", [v((c : V) => prop(c, "id"))]),
                ]),
                "size",
              ),
              v(80),
            ])
          })
          |> ignore
          for
            clip in entries(
              sequence(
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      prop(manifest, "clips"),
                    ]),
                  ),
                  v(call(global_value("Array"), "from", [prop(panel, "clips")])),
                  v(
                    call(global_value("Array"), "from", [
                      prop(corrected, "clips"),
                    ]),
                  ),
                  v(call(global_value("Array"), "from", [retrained])),
                ]).cast(),
              ),
            ) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(clip, "width"),
                  combine(
                    v(7),
                    prop(prop(prop(manifest, "robot"), "joints"), "length"),
                  ),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(clip, "fps"), v(50)],
              )
            })
            |> ignore
            let bytes : V = wait(() => {
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "readFile",
                [make(global_value("URL"), [prop(clip, "file"), base])],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [invoke(sha, [bytes]), prop(clip, "sha256")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(bytes, "length"),
                  v(
                    number(prop(clip, "frames")) *
                    number(prop(clip, "width")) *
                    4.0,
                  ),
                ],
              )
            })
            |> ignore
            let values : V = @host.checked(() => {
              make(global_value("Float32Array"), [
                call(prop(bytes, "buffer"), "slice", [
                  prop(bytes, "byteOffset"),
                  combine(prop(bytes, "byteOffset"), prop(bytes, "byteLength")),
                ]),
              ])
            })
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(values, "every", [prop(global_value("Number"), "isFinite")]),
              ])
            })
            |> ignore
            for frame = v(0)
                truthy(v(number(frame) < number(prop(clip, "frames"))))
                frame = v(number(frame) + 1.0) {
              let i : V = v(number(frame) * number(prop(clip, "width")))
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "ok",
                  [
                    v(
                      number(
                        call(global_value("Math"), "abs", [
                          v(
                            number(
                              call(
                                global_value("Math"),
                                "hypot",
                                spread([
                                  v(
                                    call(global_value("Array"), "from", [
                                      call(values, "subarray", [
                                        combine(i, v(3)),
                                        combine(i, v(7)),
                                      ]),
                                    ]),
                                  ),
                                ]).cast(),
                              ),
                            ) -
                            1.0,
                          ),
                        ]),
                      ) <
                      0.00001,
                    ),
                  ],
                )
              })
              |> ignore
            }
          }
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                call(prop(manifest, "clips"), "map", [
                  v((clip : V) => prop(clip, "split")),
                ]),
                sequence([
                  v("train"),
                  v("train"),
                  v("validation"),
                  v("validation"),
                ]),
              ],
            )
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    obj([])
  })
}
