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
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  type_name,
  throw_value,
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let source : Ref[V] = Ref(undef())

///|
let options : Ref[V] = Ref(undef())

///|
let config : Ref[V] = Ref(undef())

///|
let csv : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let hash : Ref[V] = Ref(undef())

///|
let run : Ref[V] = Ref(undef())

///|
let arguments_for : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  fixture.val = v("examples/telemetry/tracking-error.csv")
  source.val = invoke(
    prop(prop(api_bindings, "dependency_3"), "readFileSync"),
    [fixture.val, v("utf8")],
  )
  options.val = obj([
    ("requested", v("requested.n")),
    ("measured", v("measured.n")),
    ("commonUnit", v("N")),
  ])
  config.val = obj([
    ("requested", v("r")),
    ("measured", v("m")),
    ("commonUnit", v("caller-declared")),
  ])
  csv.val = v((requested : V, measured : V) => {
    combine(
      combine(
        v("timestamp_ms,r,m\n"),
        call(
          call(requested, "map", [
            v((value : V, i : V) => {
              v(
                string(i) +
                "," +
                string(value) +
                "," +
                string(lookup(measured, i)),
              )
            }),
          ]),
          "join",
          [v("\n")],
        ),
      ),
      v("\n"),
    )
  })
  near.val = v((actual : V, expected : V) => {
    call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
      v(
        number(
          call(global_value("Math"), "abs", [
            v(number(actual) - number(expected)),
          ]),
        ) <=
        number(
          call(global_value("Math"), "max", [
            prop(global_value("Number"), "MIN_VALUE"),
            v(number(call(global_value("Math"), "abs", [expected])) * 1.0e-14),
          ]),
        ),
      ),
      v(string(actual) + " != " + string(expected)),
    ])
  })
  hash.val = v((text : V) => {
    call(
      call(
        invoke(prop(prop(api_bindings, "dependency_2"), "createHash"), [
          v("sha256"),
        ]),
        "update",
        [text],
      ),
      "digest",
      [v("hex")],
    )
  })
  run.val = v((args : V) => {
    invoke(prop(prop(api_bindings, "dependency_6"), "spawnSync"), [
      prop(global_value("process"), "execPath"),
      sequence(
        spread([
          sequence([v("scripts/telemetry-tracking-error.mjs")]),
          v(call(global_value("Array"), "from", [args])),
        ]).cast(),
      ),
      obj([("encoding", v("utf8"))]),
    ])
  })
  arguments_for.val = v((input : V) => {
    sequence([
      input,
      v("--requested"),
      prop(options.val, "requested"),
      v("--measured"),
      prop(options.val, "measured"),
      v("--common-unit"),
      prop(options.val, "commonUnit"),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "hand-calculated same-row differences include sign, bias, MAE, RMS and maximum",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingError"),
        [source.val, options.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "format"),
        v("moonrobo.telemetry-tracking-error.v1"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "samples"), "map", [
          v((row : V) => prop(row, "error")),
        ]),
        sequence([v(1), v(-2.0), v(0), v(3)]),
      ])
      |> ignore
      invoke(near.val, [prop(report, "bias"), v(0.5)]) |> ignore
      invoke(near.val, [prop(report, "mae"), v(1.5)]) |> ignore
      invoke(near.val, [
        prop(report, "rmse"),
        call(global_value("Math"), "sqrt", [v(3.5)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "max_abs_error"),
        v(3),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "sample_count"),
        v(4),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "source_sha256"),
        invoke(hash.val, [source.val]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "samples"), "map", [
          v((row : V) => prop(row, "requested_value")),
        ]),
        sequence([v(10), v(12), v(14), v(16)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "samples"), "map", [
          v((row : V) => prop(row, "measured_value")),
        ]),
        sequence([v(11), v(10), v(14), v(19)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(report, "channels"),
        sequence([v("requested.n"), v("measured.n"), v("temp.c")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(report, "samples"), v(3)), "values"),
        sequence([v(16), v(19), v(23)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        prop(report, "sign_convention"),
        make(global_value("RegExp"), [v("measured - requested"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        prop(report, "unit_declaration"),
        make(global_value("RegExp"), [v("no conversion or verification"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "swapping roles reverses every signed error and bias, retaining absolute metrics",
    ),
    v(() => {
      let a : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingError"),
        [source.val, options.val],
      )
      let b : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingError"),
        [
          source.val,
          merge([
            obj([]),
            options.val,
            obj([
              ("requested", prop(options.val, "measured")),
              ("measured", prop(options.val, "requested")),
            ]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(b, "samples"), "map", [v((row : V) => prop(row, "error"))]),
        sequence([v(-1.0), v(2), v(0), v(-3.0)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(b, "bias"),
        v(-number(prop(a, "bias"))),
      ])
      |> ignore
      for key in entries(sequence([v("mae"), v("rmse"), v("max_abs_error")])) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          lookup(b, key),
          lookup(a, key),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("constant offsets, exact zero and singleton selections are well defined"),
    v(() => {
      for offset in entries(sequence([v(-4.0), v(0), v(4)])) {
        let r : V = invoke(
          prop(prop(api_bindings, "dependency_7"), "trackingError"),
          [
            invoke(csv.val, [
              sequence([v(1), v(2), v(3)]),
              call(sequence([v(1), v(2), v(3)]), "map", [
                v((value : V) => combine(value, offset)),
              ]),
            ]),
            config.val,
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(r, "bias"),
          offset,
        ])
        |> ignore
        for key in entries(sequence([v("mae"), v("rmse"), v("max_abs_error")])) {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            lookup(r, key),
            call(global_value("Math"), "abs", [offset]),
          ])
          |> ignore
        }
      }
      let one : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingError"),
        [
          source.val,
          merge([
            obj([]),
            options.val,
            obj([("window", sequence([v("1100"), v("1100")]))]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(one, "bias"),
        v(-2.0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(one, "rmse"),
        v(2),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(one, "sample_count"),
        v(1),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "irregular cadence retains equal row weights and never inserts observations",
    ),
    v(() => {
      let regular : V = call(
        call(source.val, "replace", [v("1300"), v("1200")]),
        "replace",
        [v("9000"), v("1300")],
      )
      let a : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingError"),
        [source.val, options.val],
      )
      let b : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingError"),
        [regular, options.val],
      )
      for
        key in entries(
          sequence([
            v("bias"),
            v("mae"),
            v("rmse"),
            v("max_abs_error"),
            v("sample_count"),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          lookup(a, key),
          lookup(b, key),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        prop(a, "weighting"),
        make(global_value("RegExp"), [v("not elapsed time"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(a, "samples"), "map", [
          v((row : V) => prop(row, "timestamp_ms")),
        ]),
        sequence([v("1000"), v("1100"), v("1300"), v("9000")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "inclusive exact Int64 timestamps and physical source lines survive JSON and CSV reopening",
    ),
    v(() => {
      let input : V = v(
        "﻿timestamp_ms,r,m\r\n9007199254740992,1,2\r\n\r\n9007199254740993,2,4\r\n9223372036854775807,3,6",
      )
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingError"),
        [
          input,
          merge([
            obj([]),
            config.val,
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
        call(prop(report, "samples"), "map", [
          v((row : V) => prop(row, "timestamp_ms")),
        ]),
        sequence([v("9007199254740993"), v("9223372036854775807")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "samples"), "map", [
          v((row : V) => prop(row, "source_line")),
        ]),
        sequence([v(4), v(5)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "samples"), "map", [
          v((row : V) => prop(row, "sample_index")),
        ]),
        sequence([v(1), v(2)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "source_sha256"),
        invoke(hash.val, [input]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "total_source_samples"),
        v(3),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(global_value("JSON"), "parse", [
          call(global_value("JSON"), "stringify", [report]),
        ]),
        report,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(
          prop(
            invoke(prop(prop(api_bindings, "dependency_8"), "parseRecording"), [
              invoke(
                prop(prop(api_bindings, "dependency_7"), "trackingErrorCsv"),
                [report],
              ),
            ]),
            "rows",
          ),
          "map",
          [v((row : V) => prop(row, "timestamp_ms"))],
        ),
        call(prop(report, "samples"), "map", [
          v((row : V) => prop(row, "timestamp_ms")),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "empty windows expose null metrics and refuse a non-reopenable numeric CSV",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingError"),
        [
          source.val,
          merge([
            obj([]),
            options.val,
            obj([("window", sequence([v("2000"), v("3000")]))]),
          ]),
        ],
      )
      for
        key in entries(
          sequence([
            v("bias"),
            v("mae"),
            v("rmse"),
            v("max_abs_error"),
            v("selected_span"),
            v("error_csv_sha256"),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          lookup(r, key),
          absent,
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(r, "sample_count"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(r, "samples"),
        sequence([]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "trackingErrorCsv"), [
            r,
          ])
        }),
        make(global_value("RegExp"), [v("empty window"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "complete source validation includes unselected rows and unrelated columns",
    ),
    v(() => {
      for
        bad in entries(
          sequence([
            v("10000,2,3,NaN"),
            v("10000,2,,3"),
            v("10000,2,3"),
            v("9000,1,2,3"),
            v("9223372036854775808,1,2,3"),
            v("10000,2,\"3\",4"),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "trackingError"), [
              combine(source.val, bad),
              merge([
                obj([]),
                options.val,
                obj([("window", sequence([v("1000"), v("1100")]))]),
              ]),
            ])
          }),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "trackingError"), [
            v("timestamp_ms,r,r\n0,1,2"),
            config.val,
          ])
        }),
        make(global_value("RegExp"), [v("duplicate"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "trackingError"), [
            v("timestamp_ms,r,m"),
            config.val,
          ])
        }),
        make(global_value("RegExp"), [v("at least one sample"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "requires explicit different channel roles, common units and valid windows",
    ),
    v(() => {
      for
        change in entries(
          sequence([
            obj([("commonUnit", v(""))]),
            obj([("commonUnit", undef())]),
            obj([("commonUnit", v("N\n"))]),
            obj([("requested", v("missing"))]),
            obj([("measured", prop(options.val, "requested"))]),
            obj([("window", sequence([v("2"), v("1")]))]),
            obj([("window", sequence([v(0), v(1)]))]),
            obj([("window", sequence([v("0"), v("9223372036854775808")]))]),
            obj([("window", sequence([v("-1"), v("3")]))]),
            obj([("window", sequence([v("1")]))]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "trackingError"), [
              source.val,
              merge([obj([]), options.val, obj([]), change, obj([])]),
            ])
          }),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "trackingError"), [
            call(v(" "), "repeat", [combine(v(4.0 * 1024.0 * 1024.0), v(1))]),
            config.val,
          ])
        }),
        make(global_value("RegExp"), [v("4 MiB"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "scaled statistics avoid sum and square overflow for huge finite differences",
    ),
    v(() => {
      for
        magnitude in entries(
          sequence([
            v(1.0e+300),
            prop(global_value("Number"), "MAX_VALUE"),
            v(1.0e-300),
            prop(global_value("Number"), "MIN_VALUE"),
          ]),
        ) {
        let r : V = invoke(
          prop(prop(api_bindings, "dependency_7"), "trackingError"),
          [
            invoke(csv.val, [
              sequence([v(0), v(0)]),
              sequence([magnitude, magnitude]),
            ]),
            config.val,
          ],
        )
        for
          key in entries(
            sequence([v("bias"), v("mae"), v("rmse"), v("max_abs_error")]),
          ) {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            lookup(r, key),
            magnitude,
          ])
          |> ignore
        }
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(
            sequence([
              prop(r, "bias"),
              prop(r, "mae"),
              prop(r, "rmse"),
              prop(r, "max_abs_error"),
            ]),
            "every",
            [prop(global_value("Number"), "isFinite")],
          ),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "compensated signed cancellation and subtraction overflow have explicit behavior",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingError"),
        [
          invoke(csv.val, [
            sequence([v(0), v(0), v(0)]),
            sequence([v(10000000000000000.0), v(1), v(-10000000000000000.0)]),
          ]),
          config.val,
        ],
      )
      invoke(near.val, [prop(r, "bias"), v(1.0 / 3.0)]) |> ignore
      let opposite : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingError"),
        [
          invoke(csv.val, [
            sequence([v(0), v(0)]),
            sequence([
              prop(global_value("Number"), "MAX_VALUE"),
              v(-number(prop(global_value("Number"), "MAX_VALUE"))),
            ]),
          ]),
          config.val,
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(opposite, "bias"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(opposite, "rmse"),
        prop(global_value("Number"), "MAX_VALUE"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "trackingError"), [
            invoke(csv.val, [sequence([v(-1.0e+308)]), sequence([v(1.0e+308)])]),
            config.val,
          ])
        }),
        make(global_value("RegExp"), [v("overflows finite binary64"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "trackingError"), [
            invoke(csv.val, [sequence([v(1.0e+308)]), sequence([v(-1.0e+308)])]),
            config.val,
          ])
        }),
        make(global_value("RegExp"), [v("overflows finite binary64"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "hostile labels remain literal JSON data and never enter the fixed numeric CSV header",
    ),
    v(() => {
      let input : V = v("timestamp_ms,=HYPERLINK(<x>),@measured&\n0,1,2\n")
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingError"),
        [
          input,
          obj([
            ("requested", v("=HYPERLINK(<x>)")),
            ("measured", v("@measured&")),
            ("commonUnit", v("\"</script>,=unit")),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          call(global_value("JSON"), "parse", [
            call(global_value("JSON"), "stringify", [r]),
          ]),
          "requested_channel",
        ),
        v("=HYPERLINK(<x>)"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          call(global_value("JSON"), "parse", [
            call(global_value("JSON"), "stringify", [r]),
          ]),
          "common_unit",
        ),
        v("\"</script>,=unit"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_7"), "trackingErrorCsv"), [r]),
        v("timestamp_ms,tracking_error\n0,1\n"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_8"), "parseRecording"), [
            invoke(
              prop(prop(api_bindings, "dependency_7"), "trackingErrorCsv"),
              [r],
            ),
          ]),
          "channels",
        ),
        sequence([v("tracking_error")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "error numeric CSV reopens in the existing parser and distribution without source metadata loss claims",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingError"),
        [source.val, options.val],
      )
      let exported : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "trackingErrorCsv"),
        [report],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "error_csv_sha256"),
        invoke(hash.val, [exported]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(
          prop(
            invoke(prop(prop(api_bindings, "dependency_8"), "parseRecording"), [
              exported,
            ]),
            "rows",
          ),
          "map",
          [v((row : V) => prop(row, "values"))],
        ),
        sequence([
          sequence([v(1)]),
          sequence([v(-2.0)]),
          sequence([v(0)]),
          sequence([v(3)]),
        ]),
      ])
      |> ignore
      let result_value : V = invoke(
        prop(prop(api_bindings, "dependency_9"), "distribution"),
        [
          exported,
          obj([
            ("channel", v("tracking_error")),
            ("unit", v("N")),
            ("edges", sequence([v(-3.0), v(0), v(2), v(4)])),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(result_value, "bins"), "map", [
          v((bin : V) => prop(bin, "count")),
        ]),
        sequence([v(1), v(2), v(1)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        prop(report, "export_warning"),
        make(global_value("RegExp"), [v("keep this JSON and the source"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "actual CLI exports and reopens JSON and CSV, then invokes existing distribution CLI",
    ),
    v(() => {
      let directory : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "mkdtempSync"),
        [
          invoke(prop(prop(api_bindings, "dependency_5"), "join"), [
            invoke(prop(prop(api_bindings, "dependency_4"), "tmpdir"), []),
            v("robo-tracking-error-"),
          ]),
        ],
      )
      let attempted = wrap_exception(() => {
        let input : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "join"),
          [directory, v("capture.csv")],
        )
        invoke(prop(prop(api_bindings, "dependency_3"), "writeFileSync"), [
          input,
          source.val,
        ])
        |> ignore
        let before : V = invoke(
          prop(prop(api_bindings, "dependency_3"), "readFileSync"),
          [input],
        )
        let report : V = invoke(run.val, [invoke(arguments_for.val, [input])])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(report, "status"),
          v(0),
          prop(report, "stderr"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(report, "stderr"),
          v(""),
        ])
        |> ignore
        let json_path : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "join"),
          [directory, v("error.json")],
        )
        invoke(prop(prop(api_bindings, "dependency_3"), "writeFileSync"), [
          json_path,
          prop(report, "stdout"),
        ])
        |> ignore
        let reopened : V = call(global_value("JSON"), "parse", [
          invoke(prop(prop(api_bindings, "dependency_3"), "readFileSync"), [
            json_path,
            v("utf8"),
          ]),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(reopened, "bias"),
          v(0.5),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(reopened, "source_sha256"),
          invoke(hash.val, [before]),
        ])
        |> ignore
        let output : V = invoke(run.val, [
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  invoke(arguments_for.val, [input]),
                ]),
              ),
              sequence([v("--format")]),
              sequence([v("csv")]),
            ]).cast(),
          ),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(output, "status"),
          v(0),
          prop(output, "stderr"),
        ])
        |> ignore
        let csv_path : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "join"),
          [directory, v("error.csv")],
        )
        invoke(prop(prop(api_bindings, "dependency_3"), "writeFileSync"), [
          csv_path,
          prop(output, "stdout"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(hash.val, [
            invoke(prop(prop(api_bindings, "dependency_3"), "readFileSync"), [
              csv_path,
            ]),
          ]),
          prop(reopened, "error_csv_sha256"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_8"), "parseRecording"),
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "readFileSync"),
                    [csv_path, v("utf8")],
                  ),
                ],
              ),
              "rows",
            ),
            "length",
          ),
          v(4),
        ])
        |> ignore
        let analysis : V = invoke(
          prop(prop(api_bindings, "dependency_6"), "spawnSync"),
          [
            prop(global_value("process"), "execPath"),
            sequence([
              v("scripts/telemetry-distribution.mjs"),
              csv_path,
              v("--channel"),
              v("tracking_error"),
              v("--unit"),
              v("N"),
              v("--edges"),
              v("-3,0,2,4"),
            ]),
            obj([("encoding", v("utf8"))]),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(analysis, "status"),
          v(0),
          prop(analysis, "stderr"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          call(
            prop(
              call(global_value("JSON"), "parse", [prop(analysis, "stdout")]),
              "bins",
            ),
            "map",
            [v((bin : V) => prop(bin, "count"))],
          ),
          sequence([v(1), v(2), v(1)]),
        ])
        |> ignore
        let visual : V = invoke(
          prop(prop(api_bindings, "dependency_6"), "spawnSync"),
          [
            prop(global_value("process"), "execPath"),
            sequence([
              v("scripts/telemetry-distribution.mjs"),
              csv_path,
              v("--channel"),
              v("tracking_error"),
              v("--unit"),
              v("<N&>"),
              v("--edges"),
              v("-3,0,2,4"),
              v("--format"),
              v("svg"),
            ]),
            obj([("encoding", v("utf8"))]),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(visual, "status"),
          v(0),
          prop(visual, "stderr"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          prop(visual, "stdout"),
          make(global_value("RegExp"), [v("&lt;N&amp;&gt;"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          invoke(prop(prop(api_bindings, "dependency_3"), "readFileSync"), [
            input,
          ]),
          before,
        ])
        |> ignore
        for
          extra in entries(
            sequence([
              sequence([v("--common-unit"), v("N")]),
              sequence([v("--format"), v("svg")]),
              sequence([v("--unknown"), v("x")]),
              sequence([v("--window"), v("2")]),
              sequence([
                v("--window"),
                v("2000"),
                v("3000"),
                v("--format"),
                v("csv"),
              ]),
            ]),
          ) {
          let bad : V = invoke(run.val, [
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    invoke(arguments_for.val, [input]),
                  ]),
                ),
                v(call(global_value("Array"), "from", [extra])),
              ]).cast(),
            ),
          ])
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(bad, "status"),
            v(2),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(bad, "stdout"),
            v(""),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            v(
              type_name(
                prop(
                  call(global_value("JSON"), "parse", [prop(bad, "stderr")]),
                  "error",
                ),
              ),
            ),
            v("string"),
          ])
          |> ignore
        }
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(run.val, [
              sequence([
                input,
                v("--requested"),
                v("requested.n"),
                v("--measured"),
                v("measured.n"),
              ]),
            ]),
            "status",
          ),
          v(2),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_3"), "writeFileSync"), [
          input,
          call(global_value("Buffer"), "from", [sequence([v(255), v(254)])]),
        ])
        |> ignore
        let invalid : V = invoke(run.val, [invoke(arguments_for.val, [input])])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(invalid, "status"),
          v(2),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(invalid, "stdout"),
          v(""),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_3"), "writeFileSync"), [
          input,
          v("timestamp_ms,requested.n,measured.n\n0,-1e308,1e308\n"),
        ])
        |> ignore
        let overflow : V = invoke(run.val, [invoke(arguments_for.val, [input])])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(overflow, "status"),
          v(2),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(overflow, "stdout"),
          v(""),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          prop(
            call(global_value("JSON"), "parse", [prop(overflow, "stderr")]),
            "error",
          ),
          make(global_value("RegExp"), [v("overflows"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(invoke(run.val, [sequence([v("--help")])]), "status"),
          v(0),
        ])
        |> ignore
        fallthrough
      })
      invoke(prop(prop(api_bindings, "dependency_3"), "rmSync"), [
        directory,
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
  obj([])
}
