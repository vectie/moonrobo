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
  truthy,
  string,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  throw_value,
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let input : Ref[V] = Ref(undef())

///|
let recipe : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  input.val = v(
    "timestamp_ms,load,other\n1000,-1,10\n1001,0,20\n1002,1,30\n\n1003,2,40\n9000,3,50\n9001,4,60\n9002,5,70\n",
  )
  recipe.val = obj([
    ("channel", v("load")),
    ("unit", v("N")),
    ("edges", sequence([v(0), v(2), v(4)])),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "explicit bins include internal boundary on right, final endpoint, underflow and overflow",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "distribution"),
        [input.val, recipe.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "bins"), "map", [v((b : V) => prop(b, "count"))]),
        sequence([v(2), v(3)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(r, "underflow"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(r, "overflow"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(r, "sample_count"),
        v(7),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "bins"), v(0)), "fraction_of_selected_samples"),
        v(2.0 / 7.0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "quantiles"), "map", [v((q : V) => prop(q, "value"))]),
        sequence([v(-1.0), v(0), v(2), v(4), v(5), v(5), v(5)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(r, "source_sha256"),
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_6"), "createHash"), [
              v("sha256"),
            ]),
            "update",
            [input.val],
          ),
          "digest",
          [v("hex")],
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "samples"), v(3)), "source_line"),
        v(6),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "samples"), v(3)), "sample_index"),
        v(3),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "irregular gaps do not give samples extra weight or create inferred observations",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "distribution"),
        [input.val, recipe.val],
      )
      let regular : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "distribution"),
        [
          call(
            call(
              call(input.val, "replace", [v("9000"), v("1004")]),
              "replace",
              [v("9001"), v("1005")],
            ),
            "replace",
            [v("9002"), v("1006")],
          ),
          recipe.val,
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(r, "bins"),
        prop(regular, "bins"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(r, "quantiles"),
        prop(regular, "quantiles"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "inclusive Int64 window beyond Number safe range preserves timestamps and source positions",
    ),
    v(() => {
      let large : V = v(
        "timestamp_ms,load\n9007199254740992,1\n9007199254740993,2\n9223372036854775807,3\n",
      )
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "distribution"),
        [
          large,
          merge([
            obj([]),
            recipe.val,
            obj([
              (
                "window",
                sequence([v("9007199254740993"), v("9223372036854775807")]),
              ),
            ]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "samples"), "map", [v((s : V) => prop(s, "timestamp_ms"))]),
        sequence([v("9007199254740993"), v("9223372036854775807")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "samples"), "map", [v((s : V) => prop(s, "sample_index"))]),
        sequence([v(1), v(2)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          lookup(
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_7"), "parseRecording"),
                [invoke(prop(prop(api_bindings, "dependency_7"), "toCsv"), [r])],
              ),
              "rows",
            ),
            v(1),
          ),
          "timestamp_ms",
        ),
        v("9223372036854775807"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("empty and singleton windows have explicit distribution semantics"),
    v(() => {
      let empty : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "distribution"),
        [
          input.val,
          merge([
            obj([]),
            recipe.val,
            obj([("window", sequence([v("20"), v("30")]))]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(empty, "sample_count"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(empty, "bins"), v(0)), "fraction_of_selected_samples"),
        absent,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(prop(empty, "quantiles"), "every", [
          v((q : V) => v(same(prop(q, "value"), absent))),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        invoke(prop(prop(api_bindings, "dependency_7"), "toSvg"), [empty]),
        make(global_value("RegExp"), [v("0 selected samples"), v("")]),
      ])
      |> ignore
      let one : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "distribution"),
        [
          input.val,
          merge([
            obj([]),
            recipe.val,
            obj([("window", sequence([v("1002"), v("1002")]))]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(prop(one, "quantiles"), "every", [
          v((q : V) => v(same(prop(q, "value"), v(1)))),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("reusable window CSV retains every channel and numeric sample"),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "distribution"),
        [
          input.val,
          merge([
            obj([]),
            recipe.val,
            obj([("window", sequence([v("1002"), v("9000")]))]),
          ]),
        ],
      )
      let parsed : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "parseRecording"),
        [invoke(prop(prop(api_bindings, "dependency_7"), "toCsv"), [r])],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(parsed, "channels"),
        sequence([v("load"), v("other")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(parsed, "rows"), "map", [
          v((s : V) => sequence([prop(s, "timestamp_ms"), prop(s, "values")])),
        ]),
        sequence([
          sequence([v("1002"), sequence([v(1), v(30)])]),
          sequence([v("1003"), sequence([v(2), v(40)])]),
          sequence([v("9000"), sequence([v(3), v(50)])]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_7"), "distribution"), [
            invoke(prop(prop(api_bindings, "dependency_7"), "toCsv"), [r]),
            recipe.val,
          ]),
          "bins",
        ),
        prop(r, "bins"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "whole recording validation never conceals missing values outside a window",
    ),
    v(() => {
      for
        bad in entries(
          sequence([
            v("10000,,1"),
            v("10000,2,NaN"),
            v("10000,2"),
            v("1000,2,1"),
            v("9223372036854775808,2,1"),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "distribution"), [
              combine(input.val, bad),
              merge([
                obj([]),
                recipe.val,
                obj([("window", sequence([v("1001"), v("1002")]))]),
              ]),
            ])
          }),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "distribution"), [
            v("timestamp_ms,load,load\n0,1,2"),
            recipe.val,
          ])
        }),
        make(global_value("RegExp"), [v("duplicate"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "distribution"), [
            v("timestamp_ms,load\n0,\"1\""),
            recipe.val,
          ])
        }),
        make(global_value("RegExp"), [v("quoted"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("edges, units, channels and windows must be explicit and valid"),
    v(() => {
      for
        edges in entries(
          sequence([
            sequence([]),
            sequence([v(1)]),
            sequence([v(0), v(0)]),
            sequence([v(2), v(1)]),
            sequence([v(0), global_value("Infinity")]),
            sequence([v("0"), v(1)]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "distribution"), [
              input.val,
              merge([obj([]), recipe.val, obj([("edges", edges)])]),
            ])
          }),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "distribution"), [
            input.val,
            merge([obj([]), recipe.val, obj([("channel", v("missing"))])]),
          ])
        }),
        make(global_value("RegExp"), [v("unknown channel"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "distribution"), [
            input.val,
            merge([obj([]), recipe.val, obj([("unit", v(""))])]),
          ])
        }),
        make(global_value("RegExp"), [v("unit"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "distribution"), [
            input.val,
            merge([
              obj([]),
              recipe.val,
              obj([("window", sequence([v("2"), v("1")]))]),
            ]),
          ])
        }),
        make(global_value("RegExp"), [v("start exceeds"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "CRLF, scientific values, blank lines and no final newline import without filling",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "distribution"),
        [
          v("\r\n timestamp_ms , load \r\n0,-1e-2\r\n\r\n1,+.5"),
          merge([
            obj([]),
            recipe.val,
            obj([("edges", sequence([v(-1.0), v(0), v(1)]))]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "bins"), "map", [v((b : V) => prop(b, "count"))]),
        sequence([v(1), v(1)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "samples"), "map", [v((s : V) => prop(s, "source_line"))]),
        sequence([v(3), v(5)]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "portable SVG escapes source-controlled labels and states count semantics",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "distribution"),
        [
          v("timestamp_ms,<sensor&>\n0,1\n"),
          obj([
            ("channel", v("<sensor&>")),
            ("unit", v("<N&>")),
            ("edges", sequence([v(0), v(2)])),
          ]),
        ],
      )
      let svg : V = invoke(prop(prop(api_bindings, "dependency_7"), "toSvg"), [
        r,
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(svg, "startsWith", [v("<svg ")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [v("&lt;sensor&amp;&gt;"), v("")]),
      ])
      |> ignore
      call(
        prop(prop(api_bindings, "dependency_1"), "default"),
        "doesNotMatch",
        [svg, make(global_value("RegExp"), [v("<sensor"), v("")])],
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [v("Counts, not duration"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [
          v("Underflow and overflow included"),
          v(""),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "actual CLI writes/reopens JSON, SVG and reusable CSV without touching source",
    ),
    v(() => {
      let dir : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "mkdtempSync"),
        [
          invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
            invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
            v("robo-distribution-"),
          ]),
        ],
      )
      let attempted = wrap_exception(() => {
        let path : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "join"),
          [dir, v("recorded.csv")],
        )
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          path,
          input.val,
        ])
        |> ignore
        let args : V = sequence([
          v("scripts/telemetry-distribution.mjs"),
          path,
          v("--channel"),
          v("load"),
          v("--unit"),
          v("N"),
          v("--edges"),
          v("0,2,4"),
        ])
        for format in entries(sequence([v("json"), v("svg"), v("csv")])) {
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_5"), "spawnSync"),
            [
              prop(global_value("process"), "execPath"),
              sequence(
                spread([
                  v(call(global_value("Array"), "from", [args])),
                  sequence([v("--format")]),
                  sequence([format]),
                ]).cast(),
              ),
              obj([("encoding", v("utf8"))]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(result_value, "status"),
            v(0),
            prop(result_value, "stderr"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(result_value, "stderr"),
            v(""),
          ])
          |> ignore
          let output : V = invoke(
            prop(prop(api_bindings, "dependency_4"), "join"),
            [dir, v("report." + string(format))],
          )
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
            output,
            prop(result_value, "stdout"),
          ])
          |> ignore
          let reopened : V = invoke(
            prop(prop(api_bindings, "dependency_2"), "readFileSync"),
            [output, v("utf8")],
          )
          if truthy(v(same(format, v("json")))) {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(call(global_value("JSON"), "parse", [reopened]), "samples"),
                "length",
              ),
              v(7),
            ])
            |> ignore
          }
          if truthy(v(same(format, v("svg")))) {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              reopened,
              make(global_value("RegExp"), [
                v("<title id=\"title\">load"),
                v(""),
              ]),
            ])
            |> ignore
          }
          if truthy(v(same(format, v("csv")))) {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                call(
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_7"), "parseRecording"),
                      [reopened],
                    ),
                    "rows",
                  ),
                  "map",
                  [v((r : V) => prop(r, "values"))],
                ),
                call(
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_7"), "parseRecording"),
                      [input.val],
                    ),
                    "rows",
                  ),
                  "map",
                  [v((r : V) => prop(r, "values"))],
                ),
              ],
            )
            |> ignore
          }
        }
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
            path,
            v("utf8"),
          ]),
          input.val,
        ])
        |> ignore
        for
          extra in entries(
            sequence([
              sequence([v("--window"), v("2"), v("1")]),
              sequence([v("--unit"), v("N")]),
              sequence([v("--format"), v("bad")]),
              sequence([v("--window"), v("2"), v("3"), v("--format"), v("csv")]),
            ]),
          ) {
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_5"), "spawnSync"),
            [
              prop(global_value("process"), "execPath"),
              sequence(
                spread([
                  v(call(global_value("Array"), "from", [args])),
                  v(call(global_value("Array"), "from", [extra])),
                ]).cast(),
              ),
              obj([("encoding", v("utf8"))]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(result_value, "status"),
            v(2),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(result_value, "stdout"),
            v(""),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            prop(
              call(global_value("JSON"), "parse", [prop(result_value, "stderr")]),
              "error",
            ),
          ])
          |> ignore
        }
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          path,
          call(global_value("Buffer"), "from", [sequence([v(255)])]),
        ])
        |> ignore
        let invalid_utf8 : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "spawnSync"),
          [
            prop(global_value("process"), "execPath"),
            args,
            obj([("encoding", v("utf8"))]),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(invalid_utf8, "status"),
          v(2),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(invalid_utf8, "stdout"),
          v(""),
        ])
        |> ignore
        fallthrough
      })
      invoke(prop(prop(api_bindings, "dependency_2"), "rmSync"), [
        dir,
        obj([("recursive", v(true)), ("force", v(true))]),
      ])
      |> ignore
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => return throw_value(thrown)
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("existing product synthetic telemetry recording is directly consumable"),
    v(() => {
      let text : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "readFileSync"),
        [v("examples/telemetry/joints.csv"), v("utf8")],
      )
      let parsed : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "parseRecording"),
        [text],
      )
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "distribution"),
        [
          text,
          obj([
            ("channel", lookup(prop(parsed, "channels"), v(0))),
            ("unit", v("caller-declared")),
            ("edges", sequence([v(-10.0), v(0), v(10)])),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(r, "sample_count"),
        prop(prop(parsed, "rows"), "length"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_7"), "parseRecording"), [
            invoke(prop(prop(api_bindings, "dependency_7"), "toCsv"), [r]),
          ]),
          "channels",
        ),
        prop(parsed, "channels"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
