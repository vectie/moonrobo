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
  put,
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
  then_value,
  default_value,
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
let config : Ref[V] = Ref(undef())

///|
let csv : Ref[V] = Ref(undef())

///|
let opts : Ref[V] = Ref(undef())

///|
let close : Ref[V] = Ref(undef())

///|
let cli : Ref[V] = Ref(undef())

///|
let cli_args : Ref[V] = Ref(undef())

///|
let run : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  fixture.val = invoke(
    prop(prop(api_bindings, "dependency_2"), "readFileSync"),
    [
      make(global_value("URL"), [
        v("../examples/telemetry/delayed-response.csv"),
        prop(prop(api_bindings, "meta"), "url"),
      ]),
      v("utf8"),
    ],
  )
  config.val = obj([
    ("reference", v("command.n")),
    ("response", v("measured.n")),
    ("referenceUnit", v("N")),
    ("responseUnit", v("N")),
    ("maxLagSamples", v(4)),
    ("minPairs", v(6)),
  ])
  csv.val = v((x : V, y : V, arg_2 : V, arg_3 : V) => {
    let start : V = default_value(arg_2, () => v(0L))
    let interval : V = default_value(arg_3, () => v(100L))
    @host.add_sample(
      @host.add_sample(
        v("timestamp_ms,x,y\n"),
        call(
          call(x, "map", [
            v((v_value : V, i : V) => {
              v(
                string(
                  @host.add_sample(
                    start,
                    @host.multiply_sample(
                      invoke(global_value("BigInt"), [i]),
                      interval,
                    ),
                  ),
                ) +
                "," +
                string(v_value) +
                "," +
                string(lookup(y, i)),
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
  opts.val = obj([
    ("reference", v("x")),
    ("response", v("y")),
    ("referenceUnit", v("u")),
    ("responseUnit", v("v")),
    ("maxLagSamples", v(2)),
    ("minPairs", v(3)),
  ])
  close.val = v((a : V, b : V, arg_2 : V) => {
    let tolerance : V = default_value(arg_2, () => v(1.0e-12))
    call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
      v(
        @host.through(
          call(global_value("Math"), "abs", [@host.subtract_sample(a, b)]),
          tolerance,
        ),
      ),
      v(string(a) + " != " + string(b)),
    ])
  })
  cli.val = invoke(prop(prop(api_bindings, "dependency_5"), "fileURLToPath"), [
    make(global_value("URL"), [
      v("./telemetry-lag.mjs"),
      prop(prop(api_bindings, "meta"), "url"),
    ]),
  ])
  cli_args.val = sequence([
    v("--reference"),
    v("command.n"),
    v("--response"),
    v("measured.n"),
    v("--reference-unit"),
    v("N"),
    v("--response-unit"),
    v("N"),
    v("--max-lag-samples"),
    v("4"),
    v("--min-pairs"),
    v("6"),
  ])
  run.val = v((args : V) => {
    invoke(prop(prop(api_bindings, "dependency_6"), "spawnSync"), [
      prop(global_value("process"), "execPath"),
      sequence(
        spread([
          sequence([cli.val]),
          v(call(global_value("Array"), "from", [args])),
        ]).cast(),
      ),
      obj([("encoding", v("utf8"))]),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "known delayed response selects +2 samples and retains exactly ten real pairs",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "scanLag"),
        [fixture.val, config.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "sample_interval_ms"),
        v("100"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(prop(report, "highest_positive_association"), "lag_samples"),
        sequence([v(2)]),
      ])
      |> ignore
      invoke(close.val, [
        prop(prop(report, "highest_positive_association"), "correlation"),
        v(1),
      ])
      |> ignore
      let selected : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "selectLag"),
        [report, v(2)],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(selected, "recorded_offset_ms"),
        v("200"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(selected, "pair_count"),
        v(10),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(selected, "pairs"), "length"),
        v(10),
      ])
      |> ignore
      for pair in entries(prop(selected, "pairs")) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(pair, "response_value"),
          @host.add_sample(
            @host.multiply_sample(v(2), prop(pair, "reference_value")),
            v(1),
          ),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          @host.subtract_sample(
            invoke(global_value("BigInt"), [prop(pair, "response_timestamp_ms")]),
            invoke(global_value("BigInt"), [
              prop(pair, "reference_timestamp_ms"),
            ]),
          ),
          v(200L),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(selected, "pairs"), v(0)), "reference_timestamp_ms"),
        v("1000"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(selected, "pairs"), v(0)), "response_timestamp_ms"),
        v("1200"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          call(prop(selected, "pairs"), "at", [v(-number(v(1)))]),
          "reference_timestamp_ms",
        ),
        v("1900"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          call(prop(selected, "pairs"), "at", [v(-number(v(1)))]),
          "response_timestamp_ms",
        ),
        v("2100"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "swapping channel roles reverses lag sign and preserves the observed association",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "scanLag"),
        [
          fixture.val,
          merge([
            obj([]),
            config.val,
            obj([("reference", v("measured.n")), ("response", v("command.n"))]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(prop(report, "highest_positive_association"), "lag_samples"),
        sequence([v(-number(v(2)))]),
      ])
      |> ignore
      let selected : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "selectLag"),
        [report, v(-number(v(2)))],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(selected, "recorded_offset_ms"),
        v("-200"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(selected, "pairs"), v(0)), "reference_timestamp_ms"),
        v("1200"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(selected, "pairs"), v(0)), "response_timestamp_ms"),
        v("1000"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "hand-computed Pearson uses overlap-specific centering and signed association",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "scanLag"),
        [
          invoke(csv.val, [
            sequence([v(1), v(2), v(3), v(4)]),
            sequence([v(1), v(4), v(2), v(3)]),
          ]),
          merge([obj([]), opts.val, obj([("maxLagSamples", v(1))])]),
        ],
      )
      invoke(close.val, [
        prop(
          call(prop(report, "lags"), "find", [
            v((row : V) => v(same(prop(row, "lag_samples"), v(0)))),
          ]),
          "correlation",
        ),
        v(0.4),
      ])
      |> ignore
      let opposite : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "scanLag"),
        [
          invoke(csv.val, [
            sequence([v(0), v(2), v(-number(v(1))), v(4)]),
            sequence([v(0), v(-number(v(2))), v(1), v(-number(v(4)))]),
          ]),
          merge([obj([]), opts.val, obj([("maxLagSamples", v(0))])]),
        ],
      )
      invoke(close.val, [
        prop(lookup(prop(opposite, "lags"), v(0)), "correlation"),
        v(-number(v(1))),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(opposite, "highest_positive_association"),
        absent,
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "all lags retain varying overlap counts; insufficient pairs remain explicitly undefined",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "scanLag"),
        [
          fixture.val,
          merge([obj([]), config.val, obj([("maxLagSamples", v(8))])]),
        ],
      )
      for row in entries(prop(report, "lags")) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(row, "pair_count"),
          @host.subtract_sample(
            v(12),
            call(global_value("Math"), "abs", [prop(row, "lag_samples")]),
          ),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(report, "lags"), v(0)), "status"),
        v("insufficient-pairs"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(report, "lags"), v(0)), "correlation"),
        absent,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          call(prop(report, "lags"), "find", [
            v((row : V) => v(same(prop(row, "lag_samples"), v(6)))),
          ]),
          "status",
        ),
        v("calculated"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "selectLag"), [
            report,
            v(7),
          ])
        }),
        make(global_value("RegExp"), [v("minimum pairs"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "selectLag"), [
            report,
            v(9),
          ])
        }),
        make(global_value("RegExp"), [v("outside scanned range"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("constant channels are undefined rather than a zero or perfect score"),
    v(() => {
      let varying : V = sequence([v(0), v(1), v(-number(v(2))), v(3), v(1)])
      let flat : V = call(varying, "map", [v(() => v(7))])
      for
        element_4302 in entries(
          sequence([
            sequence([flat, varying, v("reference-constant")]),
            sequence([varying, flat, v("response-constant")]),
            sequence([flat, flat, v("both-constant")]),
          ]),
        ) {
        let group_4302 : V = element_4302
        let x : V = opt(group_4302, "0")
        let y : V = opt(group_4302, "1")
        let status : V = opt(group_4302, "2")
        let report : V = invoke(
          prop(prop(api_bindings, "dependency_8"), "scanLag"),
          [invoke(csv.val, [x, y]), opts.val],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(prop(report, "lags"), "every", [
            v((row : V) => {
              then_value(v(same(prop(row, "status"), status)), () => {
                v(same(prop(row, "correlation"), absent))
              })
            }),
          ]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(report, "highest_positive_association"),
          absent,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              invoke(prop(prop(api_bindings, "dependency_8"), "selectLag"), [
                report,
                v(0),
              ]),
              "pairs",
            ),
            "length",
          ),
          v(5),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "periodic repeated patterns retain numerically tied candidate lags instead of one arbitrary peak",
    ),
    v(() => {
      let xs : V = sequence([
        v(1),
        v(-number(v(1))),
        v(1),
        v(-number(v(1))),
        v(1),
        v(-number(v(1))),
        v(1),
        v(-number(v(1))),
      ])
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "scanLag"),
        [invoke(csv.val, [xs, xs]), opts.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(prop(report, "highest_positive_association"), "lag_samples"),
        sequence([v(-number(v(2))), v(0), v(2)]),
      ])
      |> ignore
      invoke(close.val, [
        prop(lookup(prop(report, "lags"), v(1)), "correlation"),
        v(-number(v(1))),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "exact Int64 window and paired timestamps survive above binary64 integer precision",
    ),
    v(() => {
      let start : V = v(9223372036854775797L)
      let text : V = invoke(csv.val, [
        sequence([v(0), v(1), v(4), v(2), v(-number(v(1))), v(3), v(2), v(0)]),
        sequence([v(7), v(0), v(1), v(4), v(2), v(-number(v(1))), v(3), v(2)]),
        start,
        v(1L),
      ])
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "scanLag"),
        [
          text,
          merge([
            obj([]),
            opts.val,
            obj([
              (
                "window",
                sequence([
                  call(@host.add_sample(start, v(1L)), "toString", []),
                  call(@host.add_sample(start, v(6L)), "toString", []),
                ]),
              ),
            ]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "sample_count"),
        v(6),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(report, "samples"), v(0)), "sample_index"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(report, "samples"), v(0)), "source_line"),
        v(3),
      ])
      |> ignore
      let selection : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "selectLag"),
        [report, v(1)],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(selection, "recorded_offset_ms"),
        v("1"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(selection, "pairs"), v(0)), "reference_timestamp_ms"),
        call(@host.add_sample(start, v(1L)), "toString", []),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(selection, "pairs"), v(0)), "response_timestamp_ms"),
        call(@host.add_sample(start, v(2L)), "toString", []),
      ])
      |> ignore
      let reopened : V = invoke(
        prop(prop(api_bindings, "dependency_9"), "parseRecording"),
        [
          invoke(prop(prop(api_bindings, "dependency_8"), "lagCsv"), [
            report,
            v(1),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          call(prop(reopened, "rows"), "at", [v(-number(v(1)))]),
          "timestamp_ms",
        ),
        call(@host.add_sample(start, v(5L)), "toString", []),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "irregular gaps are refused within selection but an uninterrupted explicit window is usable",
    ),
    v(() => {
      let text : V = v("timestamp_ms,x,y\n0,1,2\n100,2,4\n200,3,6\n1000,4,8\n")
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "scanLag"), [
            text,
            opts.val,
          ])
        }),
        make(global_value("RegExp"), [v("exact regular interval"), v("")]),
      ])
      |> ignore
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "scanLag"),
        [
          text,
          merge([
            obj([]),
            opts.val,
            obj([
              ("maxLagSamples", v(0)),
              ("window", sequence([v("0"), v("200")])),
            ]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "sample_count"),
        v(3),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "total_source_samples"),
        v(4),
      ])
      |> ignore
      invoke(close.val, [
        prop(lookup(prop(report, "lags"), v(0)), "correlation"),
        v(1),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "source digest, physical blank-line lineage, and unrelated source values are retained",
    ),
    v(() => {
      let text : V = @host.add_sample(
        v("\n"),
        call(
          call(fixture.val, "replace", [v("1100,"), v("\n1100,")]),
          "replaceAll",
          [v("\n"), v("\r\n")],
        ),
      )
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "scanLag"),
        [text, config.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "source_sha256"),
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_7"), "createHash"), [
              v("sha256"),
            ]),
            "update",
            [text],
          ),
          "digest",
          [v("hex")],
        ),
      ])
      |> ignore
      let selected : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "selectLag"),
        [report, v(2)],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(selected, "pairs"), v(0)), "reference_source_line"),
        v(3),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(selected, "pairs"), v(0)), "response_source_line"),
        v(6),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(report, "channels"),
        sequence([v("command.n"), v("measured.n"), v("temp.c")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(report, "samples"), v(2)), "values"),
        sequence([v(-number(v(1))), v(1), v(21)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "scanLag"), [
            @host.add_sample(fixture.val, v("2200,1,2,bad\n")),
            merge([
              obj([]),
              config.val,
              obj([("window", sequence([v("1000"), v("1900")]))]),
            ]),
          ])
        }),
        make(global_value("RegExp"), [v("finite decimal"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("large and tiny finite channel scales do not overflow covariance"),
    v(() => {
      for scale in entries(sequence([v(1.0e+300), v(1.0e-300)])) {
        let report : V = invoke(
          prop(prop(api_bindings, "dependency_8"), "scanLag"),
          [
            invoke(csv.val, [
              call(
                sequence([v(1), v(2), v(-number(v(1))), v(3), v(0)]),
                "map",
                [v((x : V) => @host.multiply_sample(x, scale))],
              ),
              call(
                sequence([v(2), v(4), v(-number(v(2))), v(6), v(0)]),
                "map",
                [v((x : V) => @host.multiply_sample(x, scale))],
              ),
            ]),
            merge([obj([]), opts.val, obj([("maxLagSamples", v(0))])]),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(lookup(prop(report, "lags"), v(0)), "status"),
          v("calculated"),
        ])
        |> ignore
        invoke(close.val, [
          prop(lookup(prop(report, "lags"), v(0)), "correlation"),
          v(1),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "ordinary invalid selections fail before producing misleading correlation",
    ),
    v(() => {
      for
        change in entries(
          sequence([
            obj([("reference", v("missing"))]),
            obj([("response", v("command.n"))]),
            obj([("referenceUnit", v(""))]),
            obj([("maxLagSamples", v(257))]),
            obj([("maxLagSamples", v(12))]),
            obj([("minPairs", v(2))]),
            obj([("minPairs", v(13))]),
            obj([("window", sequence([v("2100"), v("1000")]))]),
            obj([("window", sequence([v("-1"), v("1500")]))]),
            obj([("window", sequence([v("1000"), v("1100")]))]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_8"), "scanLag"), [
              fixture.val,
              merge([obj([]), config.val, obj([]), change, obj([])]),
            ])
          }),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "scanLag"), [
            invoke(csv.val, [
              call(invoke(global_value("Array"), [v(8193)]), "fill", [v(1)]),
              call(invoke(global_value("Array"), [v(8193)]), "fill", [v(2)]),
            ]),
            opts.val,
          ])
        }),
        make(global_value("RegExp"), [v("3 to 8192"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "SVG escapes channel text and exposes null lags without connecting across them",
    ),
    v(() => {
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "scanLag"),
        [
          fixture.val,
          merge([obj([]), config.val, obj([("maxLagSamples", v(8))])]),
        ],
      )
      put(report, "reference_channel", v("<command & \"x\">")) |> ignore
      let svg : V = invoke(prop(prop(api_bindings, "dependency_8"), "lagSvg"), [
        report,
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(svg, "includes", [v("&lt;command &amp; &quot;x&quot;&gt;")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        v(!truthy(call(svg, "includes", [v("<command")]))),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(svg, "includes", [v("insufficient-pairs; 4 pairs")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(svg, "includes", [v("positive = later response")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [v("NaN|Infinity"), v("")]),
              "test",
              [svg],
            ),
          ),
        ),
      ])
      |> ignore
      let flat : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "scanLag"),
        [
          invoke(csv.val, [
            sequence([v(1), v(1), v(1)]),
            sequence([v(2), v(2), v(2)]),
          ]),
          merge([obj([]), opts.val, obj([("maxLagSamples", v(0))])]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(
          invoke(prop(prop(api_bindings, "dependency_8"), "lagSvg"), [flat]),
          "includes",
          [v("both-constant")],
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "rotated capture reconstruction continues into lag selection and existing distribution analysis",
    ),
    v(() => {
      let lines : V = call(call(fixture.val, "trim", []), "split", [v("\n")])
      let text : V = invoke(
        prop(prop(api_bindings, "dependency_10"), "stitchCsv"),
        [
          invoke(prop(prop(api_bindings, "dependency_10"), "stitch"), [
            sequence([
              obj([
                ("name", v("part-1.csv")),
                (
                  "text",
                  call(call(lines, "slice", [v(0), v(8)]), "join", [v("\n")]),
                ),
              ]),
              obj([
                ("name", v("part-2.csv")),
                (
                  "text",
                  call(
                    sequence(
                      spread([
                        sequence([lookup(lines, v(0))]),
                        v(
                          call(global_value("Array"), "from", [
                            call(lines, "slice", [v(6)]),
                          ]),
                        ),
                      ]).cast(),
                    ),
                    "join",
                    [v("\n")],
                  ),
                ),
              ]),
            ]),
            obj([
              ("clock", v("same-recorded-clock")),
              ("overlap", v("require-equal")),
              ("maxGapMs", v("100")),
            ]),
          ]),
        ],
      )
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "scanLag"),
        [text, config.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(prop(report, "highest_positive_association"), "lag_samples"),
        sequence([v(2)]),
      ])
      |> ignore
      let paired : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "lagCsv"),
        [report, v(2)],
      )
      let result_value : V = invoke(
        prop(prop(api_bindings, "dependency_9"), "distribution"),
        [
          paired,
          obj([
            ("channel", v("lagged-response:measured.n")),
            ("unit", v("N")),
            ("edges", sequence([v(-number(v(5))), v(0), v(5), v(11)])),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(result_value, "sample_count"),
        v(10),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(result_value, "bins"), "map", [
          v((bin : V) => prop(bin, "count")),
        ]),
        sequence([v(3), v(2), v(5)]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "actual CLI writes/reopens JSON, SVG, paired CSV and invokes distribution without changing source",
    ),
    v(() => {
      let directory : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "mkdtempSync"),
        [
          invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
            invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
            v("moonrobo-lag-"),
          ]),
        ],
      )
      let attempted = wrap_exception(() => {
        let input : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "join"),
          [directory, v("capture.csv")],
        )
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          input,
          fixture.val,
        ])
        |> ignore
        let original : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "readFileSync"),
          [input],
        )
        let scan : V = invoke(run.val, [
          sequence(
            spread([
              sequence([input]),
              v(call(global_value("Array"), "from", [cli_args.val])),
            ]).cast(),
          ),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(scan, "status"),
          v(0),
          prop(scan, "stderr"),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
            directory,
            v("scan.json"),
          ]),
          prop(scan, "stdout"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            prop(
              call(global_value("JSON"), "parse", [
                invoke(
                  prop(prop(api_bindings, "dependency_2"), "readFileSync"),
                  [
                    invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
                      directory,
                      v("scan.json"),
                    ]),
                    v("utf8"),
                  ],
                ),
              ]),
              "highest_positive_association",
            ),
            "lag_samples",
          ),
          sequence([v(2)]),
        ])
        |> ignore
        let selected : V = invoke(run.val, [
          sequence(
            spread([
              sequence([input]),
              v(call(global_value("Array"), "from", [cli_args.val])),
              sequence([v("--lag-samples")]),
              sequence([v("2")]),
            ]).cast(),
          ),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(selected, "status"),
          v(0),
          prop(selected, "stderr"),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
            directory,
            v("selection.json"),
          ]),
          prop(selected, "stdout"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              prop(
                call(global_value("JSON"), "parse", [prop(selected, "stdout")]),
                "selection",
              ),
              "pairs",
            ),
            "length",
          ),
          v(10),
        ])
        |> ignore
        let plot : V = invoke(run.val, [
          sequence(
            spread([
              sequence([input]),
              v(call(global_value("Array"), "from", [cli_args.val])),
              sequence([v("--format")]),
              sequence([v("svg")]),
            ]).cast(),
          ),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(plot, "status"),
          v(0),
          prop(plot, "stderr"),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
            directory,
            v("scan.svg"),
          ]),
          prop(plot, "stdout"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
          invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
            invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
              directory,
              v("scan.svg"),
            ]),
            v("utf8"),
          ]),
          make(global_value("RegExp"), [v("<svg"), v("")]),
        ])
        |> ignore
        let paired : V = invoke(run.val, [
          sequence(
            spread([
              sequence([input]),
              v(call(global_value("Array"), "from", [cli_args.val])),
              sequence([v("--lag-samples")]),
              sequence([v("2")]),
              sequence([v("--format")]),
              sequence([v("csv")]),
            ]).cast(),
          ),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(paired, "status"),
          v(0),
          prop(paired, "stderr"),
        ])
        |> ignore
        let pair_file : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "join"),
          [directory, v("pairs.csv")],
        )
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          pair_file,
          prop(paired, "stdout"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_9"), "parseRecording"),
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "readFileSync"),
                    [pair_file, v("utf8")],
                  ),
                ],
              ),
              "rows",
            ),
            "length",
          ),
          v(10),
        ])
        |> ignore
        let distribution_cli : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "fileURLToPath"),
          [
            make(global_value("URL"), [
              v("./telemetry-distribution.mjs"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
          ],
        )
        let child : V = invoke(
          prop(prop(api_bindings, "dependency_6"), "spawnSync"),
          [
            prop(global_value("process"), "execPath"),
            sequence([
              distribution_cli,
              pair_file,
              v("--channel"),
              v("lagged-response:measured.n"),
              v("--unit"),
              v("N"),
              v("--edges"),
              v("-5,0,5,11"),
            ]),
            obj([("encoding", v("utf8"))]),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(child, "status"),
          v(0),
          prop(child, "stderr"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          call(
            prop(
              call(global_value("JSON"), "parse", [prop(child, "stdout")]),
              "bins",
            ),
            "map",
            [v((bin : V) => prop(bin, "count"))],
          ),
          sequence([v(3), v(2), v(5)]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
            input,
          ]),
          original,
        ])
        |> ignore
        for
          extra in entries(
            sequence([
              sequence([v("--format"), v("csv")]),
              sequence([v("--lag-samples"), v("9")]),
              sequence([v("--min-pairs"), v("3")]),
              sequence([v("--format"), v("svg"), v("--lag-samples"), v("2")]),
            ]),
          ) {
          let invalid : V = invoke(run.val, [
            sequence(
              spread([
                sequence([input]),
                v(call(global_value("Array"), "from", [cli_args.val])),
                v(call(global_value("Array"), "from", [extra])),
              ]).cast(),
            ),
          ])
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
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            v(
              type_name(
                prop(
                  call(global_value("JSON"), "parse", [prop(invalid, "stderr")]),
                  "error",
                ),
              ),
            ),
            v("string"),
          ])
          |> ignore
        }
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
          input,
          call(global_value("Buffer"), "from", [sequence([v(255), v(254)])]),
        ])
        |> ignore
        let invalid_utf8 : V = invoke(run.val, [
          sequence(
            spread([
              sequence([input]),
              v(call(global_value("Array"), "from", [cli_args.val])),
            ]).cast(),
          ),
        ])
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
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(invoke(run.val, [sequence([v("--help")])]), "status"),
          v(0),
        ])
        |> ignore
        fallthrough
      })
      invoke(prop(prop(api_bindings, "dependency_2"), "rmSync"), [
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
