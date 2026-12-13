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
  number,
  same,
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
let options : Ref[V] = Ref(undef())

///|
let source : Ref[V] = Ref(undef())

///|
let fragment : Ref[V] = Ref(undef())

///|
let a : Ref[V] = Ref(undef())

///|
let b : Ref[V] = Ref(undef())

///|
let c : Ref[V] = Ref(undef())

///|
fn run(args : V) -> V {
  return invoke(prop(prop(api_bindings, "dependency_5"), "spawnSync"), [
    prop(global_value("process"), "execPath"),
    sequence(
      spread([
        sequence([v("scripts/telemetry-stitch.mjs")]),
        v(call(global_value("Array"), "from", [args])),
      ]).cast(),
    ),
    obj([("encoding", v("utf8"))]),
  ])
}

///|
let policy_args : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  options.val = obj([
    ("clock", v("same-recorded-clock")),
    ("overlap", v("require-equal")),
    ("maxGapMs", v("100")),
  ])
  source.val = v((name : V, text : V) => obj([("name", name), ("text", text)]))
  fragment.val = v((name : V, rows : V) => {
    invoke(source.val, [
      name,
      v("timestamp_ms,load.n,temperature.c\n" + string(rows) + "\n"),
    ])
  })
  a.val = invoke(fragment.val, [v("a"), v("1000,1,20\n1100,2,21\n1200,3,22")])
  b.val = invoke(source.val, [
    v("b"),
    v(
      "timestamp_ms,temperature.c,load.n\n1200,22,3\n1300,23,4\n5000,24,5\n5100,25,6\n",
    ),
  ])
  c.val = invoke(fragment.val, [v("c"), v("5100,6,25\n5200,7,26")])
  policy_args.val = sequence([
    v("--clock"),
    v("same-recorded-clock"),
    v("--overlap"),
    v("require-equal"),
    v("--max-gap-ms"),
    v("100"),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "rotated files reopen as one chronological recording with every original channel",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "stitch"),
        [sequence([a.val, b.val, c.val]), options.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(report, "channels"),
        sequence([v("load.n"), v("temperature.c")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "samples"), "map", [
          v((row : V) => {
            sequence(
              spread([
                sequence([prop(row, "timestamp_ms")]),
                v(call(global_value("Array"), "from", [prop(row, "values")])),
              ]).cast(),
            )
          }),
        ]),
        sequence([
          sequence([v("1000"), v(1), v(20)]),
          sequence([v("1100"), v(2), v(21)]),
          sequence([v("1200"), v(3), v(22)]),
          sequence([v("1300"), v(4), v(23)]),
          sequence([v("5000"), v(5), v(24)]),
          sequence([v("5100"), v(6), v(25)]),
          sequence([v("5200"), v(7), v(26)]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "input_sample_count"),
        v(9),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "sample_count"),
        v(7),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "collapsed_overlap_samples"),
        v(2),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "overlap_timestamp_count"),
        v(2),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(
          prop(
            invoke(prop(prop(api_bindings, "dependency_8"), "parseRecording"), [
              invoke(prop(prop(api_bindings, "dependency_7"), "stitchCsv"), [
                report,
              ]),
            ]),
            "rows",
          ),
          "map",
          [v((row : V) => prop(row, "values"))],
        ),
        call(prop(report, "samples"), "map", [
          v((row : V) => prop(row, "values")),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "input order does not set the time origin and first input sets column order",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "stitch"),
        [sequence([b.val, c.val, a.val]), options.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(report, "channels"),
        sequence([v("temperature.c"), v("load.n")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "samples"), "map", [
          v((row : V) => prop(row, "timestamp_ms")),
        ]),
        sequence([
          v("1000"),
          v("1100"),
          v("1200"),
          v("1300"),
          v("5000"),
          v("5100"),
          v("5200"),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(report, "samples"), v(0)), "values"),
        sequence([v(20), v(1)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(report, "samples"), v(0)), "sources"),
        sequence([
          obj([
            ("source_index", v(2)),
            ("source_sample_index", v(0)),
            ("source_line", v(2)),
          ]),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "all contributing source rows survive as source references, including three-way overlap",
    ),
    v(() => {
      let duplicate : V = invoke(source.val, [
        v("copy"),
        v("\r\n timestamp_ms , load.n , temperature.c\r\n\r\n1200,3e0,2.2e1"),
      ])
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "stitch"),
        [sequence([a.val, b.val, duplicate]), options.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(report, "sources"), v(2)), "source_sha256"),
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_6"), "createHash"), [
              v("sha256"),
            ]),
            "update",
            [prop(duplicate, "text")],
          ),
          "digest",
          [v("hex")],
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(report, "sources"), v(1)), "source_channels"),
        sequence([v("temperature.c"), v("load.n")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(report, "samples"), v(2)), "sources"),
        sequence([
          obj([
            ("source_index", v(0)),
            ("source_sample_index", v(2)),
            ("source_line", v(4)),
          ]),
          obj([
            ("source_index", v(1)),
            ("source_sample_index", v(0)),
            ("source_line", v(2)),
          ]),
          obj([
            ("source_index", v(2)),
            ("source_sample_index", v(0)),
            ("source_line", v(4)),
          ]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        call(prop(report, "samples"), "reduce", [
          v((sum : V, row : V) => {
            @host.add_sample(sum, prop(prop(row, "sources"), "length"))
          }),
          v(0),
        ]),
        prop(report, "input_sample_count"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "collapsed_overlap_samples"),
        v(2),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "overlap_timestamp_count"),
        v(1),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "exact timestamps above 2^53 and at Int64 max sort, deduplicate and compute gaps exactly",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "stitch"),
        [
          sequence([
            invoke(fragment.val, [
              v("later"),
              v("9007199254740993,2,21\n9223372036854775807,3,22"),
            ]),
            invoke(fragment.val, [
              v("earlier"),
              v("9007199254740992,1,20\n9007199254740993,2,21"),
            ]),
          ]),
          merge([obj([]), options.val, obj([("maxGapMs", v("1"))])]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "samples"), "map", [
          v((row : V) => prop(row, "timestamp_ms")),
        ]),
        sequence([
          v("9007199254740992"),
          v("9007199254740993"),
          v("9223372036854775807"),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(report, "gaps"), v(0)), "observed_interval_ms"),
        call(
          @host.subtract_sample(v(9223372036854775807L), v(9007199254740993L)),
          "toString",
          [],
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          call(
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_8"), "parseRecording"),
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_7"), "stitchCsv"),
                    [report],
                  ),
                ],
              ),
              "rows",
            ),
            "at",
            [v(-number(v(1)))],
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
    v(
      "gap inspection uses the combined observed timeline without inventing absent samples",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "stitch"),
        [sequence([a.val, b.val, c.val]), options.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(report, "gaps"),
        sequence([
          obj([
            ("left_sample_index", v(3)),
            ("right_sample_index", v(4)),
            ("left_timestamp_ms", v("1300")),
            ("right_timestamp_ms", v("5000")),
            ("observed_interval_ms", v("3700")),
          ]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "segments"), "map", [
          v((s : V) => {
            sequence([
              prop(s, "first_timestamp_ms"),
              prop(s, "last_timestamp_ms"),
              prop(s, "sample_count"),
            ])
          }),
        ]),
        sequence([
          sequence([v("1000"), v("1300"), v(4)]),
          sequence([v("5000"), v("5200"), v(3)]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "samples"), "map", [
          v((row : V) => prop(row, "segment_index")),
        ]),
        sequence([v(0), v(0), v(0), v(0), v(1), v(1), v(1)]),
      ])
      |> ignore
      let filled : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "stitch"),
        [
          sequence([
            invoke(fragment.val, [v("outer"), v("0,1,20\n200,3,22")]),
            invoke(fragment.val, [v("inside"), v("100,2,21")]),
          ]),
          options.val,
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(filled, "gaps"), "length"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(filled, "sample_count"),
        v(3),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "gap-separated segment exports reopen and reanalyze through the existing explorer",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "stitch"),
        [sequence([a.val, b.val, c.val]), options.val],
      )
      let csv : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "stitchCsv"),
        [report, v(1)],
      )
      let parsed : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "parseRecording"),
        [csv],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(parsed, "rows"), "map", [
          v((row : V) => prop(row, "timestamp_ms")),
        ]),
        sequence([v("5000"), v("5100"), v("5200")]),
      ])
      |> ignore
      let explored : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "distribution"),
        [
          csv,
          obj([
            ("channel", v("load.n")),
            ("unit", v("N")),
            ("edges", sequence([v(0), v(4), v(8)])),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(explored, "bins"), "map", [v((bin : V) => prop(bin, "count"))]),
        sequence([v(0), v(3)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          call(prop(explored, "quantiles"), "find", [
            v((q : V) => v(same(prop(q, "percentile"), v(50)))),
          ]),
          "value",
        ),
        v(6),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "stitchCsv"), [
            report,
            v(2),
          ])
        }),
        make(global_value("RegExp"), [v("index does not exist"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "disjoint fragments with reject policy preserve all observations and singleton segments",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "stitch"),
        [
          sequence([
            invoke(fragment.val, [v("end"), v("1000,3,22")]),
            invoke(fragment.val, [v("start"), v("0,1,20")]),
          ]),
          merge([obj([]), options.val, obj([("overlap", v("reject"))])]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "collapsed_overlap_samples"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "segments"), "map", [
          v((s : V) => prop(s, "sample_count")),
        ]),
        sequence([v(1), v(1)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          lookup(
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_8"), "parseRecording"),
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_7"), "stitchCsv"),
                    [report, v(0)],
                  ),
                ],
              ),
              "rows",
            ),
            v(0),
          ),
          "timestamp_ms",
        ),
        v("0"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "overlap choices never prefer one conflicting value or silently shift a reset clock",
    ),
    v(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "stitch"), [
            sequence([a.val, b.val]),
            merge([obj([]), options.val, obj([("overlap", v("reject"))])]),
          ])
        }),
        make(global_value("RegExp"), [v("overlap at 1200"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "stitch"), [
            sequence([
              a.val,
              invoke(fragment.val, [v("different"), v("1200,99,22")]),
            ]),
            options.val,
          ])
        }),
        make(global_value("RegExp"), [
          v("conflicting overlap at 1200 ms, channel load.n"),
          v(""),
        ]),
      ])
      |> ignore
      let zero : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "stitch"),
        [
          sequence([
            invoke(fragment.val, [v("zero"), v("0,0,20")]),
            invoke(fragment.val, [v("minus-zero"), v("0,-0,2e1")]),
          ]),
          options.val,
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(zero, "sample_count"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "stitch"), [
            sequence([a.val, b.val]),
            obj([("overlap", v("require-equal")), ("maxGapMs", v("100"))]),
          ])
        }),
        make(global_value("RegExp"), [v("explicitly declare"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("schema differences and incomplete source rows stop the whole import"),
    v(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "stitch"), [
            sequence([
              a.val,
              invoke(source.val, [
                v("changed"),
                v("timestamp_ms,load.n,other\n2000,1,2"),
              ]),
            ]),
            options.val,
          ])
        }),
        make(global_value("RegExp"), [v("channel set differs"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "stitch"), [
            sequence([
              a.val,
              invoke(source.val, [
                v("broken"),
                v("timestamp_ms,load.n,temperature.c\n1300,4,23\n5000,5,"),
              ]),
            ]),
            options.val,
          ])
        }),
        make(global_value("RegExp"), [v("source broken: line 3"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "stitch"), [
            sequence([
              a.val,
              invoke(source.val, [
                v("reset"),
                v("timestamp_ms,load.n,temperature.c\n100,1,20\n0,2,21"),
              ]),
            ]),
            options.val,
          ])
        }),
        make(global_value("RegExp"), [v("strictly increase"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "stitch"), [
            sequence([a.val, a.val]),
            options.val,
          ])
        }),
        make(global_value("RegExp"), [v("repeated source name"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "real CLI generates traceability JSON, whole-session CSV and selected-segment CSV for the product explorer",
    ),
    v(() => {
      let dir : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "mkdtempSync"),
        [
          invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
            invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
            v("robo-stitch-"),
          ]),
        ],
      )
      let attempted = wrap_exception(() => {
        let paths : V = call(sequence([a.val, b.val, c.val]), "map", [
          v((part : V, i : V) => {
            let path : V = invoke(
              prop(prop(api_bindings, "dependency_4"), "join"),
              [dir, v("part-" + string(i) + ".csv")],
            )
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
              path,
              prop(part, "text"),
            ])
            |> ignore
            return path
          }),
        ])
        let args : V = sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                call(paths, "flatMap", [
                  v((path : V) => sequence([v("--input"), path])),
                ]),
              ]),
            ),
            v(call(global_value("Array"), "from", [policy_args.val])),
          ]).cast(),
        )
        let json : V = run(args)
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(json, "status"),
          v(0),
          prop(json, "stderr"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(json, "stderr"),
          v(""),
        ])
        |> ignore
        let json_path : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "join"),
          [dir, v("session.json")],
        )
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          json_path,
          prop(json, "stdout"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            call(global_value("JSON"), "parse", [
              invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
                json_path,
                v("utf8"),
              ]),
            ]),
            "collapsed_overlap_samples",
          ),
          v(2),
        ])
        |> ignore
        for segment in entries(sequence([absent, v(1)])) {
          let stitched : V = run(
            sequence(
              spread([
                v(call(global_value("Array"), "from", [args])),
                sequence([v("--format")]),
                sequence([v("csv")]),
                v(
                  call(global_value("Array"), "from", [
                    if truthy(v(same(segment, absent))) {
                      sequence([])
                    } else {
                      sequence([
                        v("--segment"),
                        invoke(global_value("String"), [segment]),
                      ])
                    },
                  ]),
                ),
              ]).cast(),
            ),
          )
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(stitched, "status"),
            v(0),
            prop(stitched, "stderr"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(stitched, "stderr"),
            v(""),
          ])
          |> ignore
          let output : V = invoke(
            prop(prop(api_bindings, "dependency_4"), "join"),
            [dir, v("stitched-" + string(segment) + ".csv")],
          )
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
            output,
            prop(stitched, "stdout"),
          ])
          |> ignore
          let explored : V = invoke(
            prop(prop(api_bindings, "dependency_5"), "spawnSync"),
            [
              prop(global_value("process"), "execPath"),
              sequence([
                v("scripts/telemetry-distribution.mjs"),
                output,
                v("--channel"),
                v("load.n"),
                v("--unit"),
                v("N"),
                v("--edges"),
                v("0,4,8"),
              ]),
              obj([("encoding", v("utf8"))]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(explored, "status"),
            v(0),
            prop(explored, "stderr"),
          ])
          |> ignore
          let report : V = call(global_value("JSON"), "parse", [
            prop(explored, "stdout"),
          ])
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(report, "sample_count"),
            if truthy(v(same(segment, absent))) {
              v(7)
            } else {
              v(3)
            },
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(report, "bins"), "map", [
                v((bin : V) => prop(bin, "count")),
              ]),
              if truthy(v(same(segment, absent))) {
                sequence([v(3), v(4)])
              } else {
                sequence([v(0), v(3)])
              },
            ],
          )
          |> ignore
        }
        call(paths, "forEach", [
          v((path : V, i : V) => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
                path,
                v("utf8"),
              ]),
              prop(lookup(sequence([a.val, b.val, c.val]), i), "text"),
            ])
          }),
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
    v(
      "CLI reports an overlap conflict atomically and requires an explicit output segment",
    ),
    v(() => {
      let dir : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "mkdtempSync"),
        [
          invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
            invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
            v("robo-stitch-error-"),
          ]),
        ],
      )
      let attempted = wrap_exception(() => {
        let first : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "join"),
          [dir, v("first.csv")],
        )
        let second : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "join"),
          [dir, v("second.csv")],
        )
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          first,
          prop(a.val, "text"),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          second,
          prop(invoke(fragment.val, [v("different"), v("1200,9,22")]), "text"),
        ])
        |> ignore
        let args : V = sequence(
          spread([
            sequence([v("--input")]),
            sequence([first]),
            sequence([v("--input")]),
            sequence([second]),
            v(call(global_value("Array"), "from", [policy_args.val])),
          ]).cast(),
        )
        let conflict : V = run(
          sequence(
            spread([
              v(call(global_value("Array"), "from", [args])),
              sequence([v("--format")]),
              sequence([v("csv")]),
            ]).cast(),
          ),
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(conflict, "status"),
          v(2),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(conflict, "stdout"),
          v(""),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          prop(
            call(global_value("JSON"), "parse", [prop(conflict, "stderr")]),
            "error",
          ),
          make(global_value("RegExp"), [v("conflicting overlap"), v("")]),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          second,
          prop(b.val, "text"),
        ])
        |> ignore
        let wrong_format : V = run(
          sequence(
            spread([
              v(call(global_value("Array"), "from", [args])),
              sequence([v("--segment")]),
              sequence([v("0")]),
            ]).cast(),
          ),
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(wrong_format, "status"),
          v(2),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(wrong_format, "stdout"),
          v(""),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          prop(
            call(global_value("JSON"), "parse", [prop(wrong_format, "stderr")]),
            "error",
          ),
          make(global_value("RegExp"), [v("requires --format csv"), v("")]),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          second,
          call(global_value("Buffer"), "from", [sequence([v(255)])]),
        ])
        |> ignore
        let invalid_utf8 : V = run(args)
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
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          prop(
            call(global_value("JSON"), "parse", [prop(invalid_utf8, "stderr")]),
            "error",
          ),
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
    v(
      "checked-in rotated captures compose directly with the checked-in distribution workflow",
    ),
    v(() => {
      let parts : V = call(sequence([v("a"), v("b"), v("c")]), "map", [
        v((part : V) => {
          invoke(source.val, [
            part,
            invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
              v("examples/telemetry/rotated-part-" + string(part) + ".csv"),
              v("utf8"),
            ]),
          ])
        }),
      ])
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "stitch"),
        [parts, options.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "sample_count"),
        v(7),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(report, "gaps"), v(0)), "observed_interval_ms"),
        v("3700"),
      ])
      |> ignore
      let explored : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "distribution"),
        [
          invoke(prop(prop(api_bindings, "dependency_7"), "stitchCsv"), [report]),
          obj([
            ("channel", v("load.n")),
            ("unit", v("N")),
            ("edges", sequence([v(0), v(4), v(8)])),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          call(prop(explored, "quantiles"), "find", [
            v((q : V) => v(same(prop(q, "percentile"), v(50)))),
          ]),
          "value",
        ),
        v(4),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
