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
  sequence,
  entries,
  spread,
  then_value,
  default_value,
  scalar,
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
let input : Ref[V] = Ref(undef())

///|
let options : Ref[V] = Ref(undef())

///|
let run : Ref[V] = Ref(undef())

///|
let args : Ref[V] = Ref(undef())

///|
let cli : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  fixture.val = v("examples/telemetry/state-conditioned-load.csv")
  input.val = invoke(prop(prop(api_bindings, "dependency_3"), "readFileSync"), [
    fixture.val,
    v("utf8"),
  ])
  options.val = obj([
    ("channel", v("load.n")),
    ("unit", v("N")),
    ("edges", sequence([v(0), v(3), v(6), v(10)])),
    ("groupBy", v("mode")),
    (
      "groups",
      sequence([
        obj([("value", v(0)), ("label", v("idle"))]),
        obj([("value", v(1)), ("label", v("working"))]),
        obj([("value", v(2)), ("label", v("held"))]),
        obj([("value", v(3)), ("label", v("maintenance"))]),
      ]),
    ),
  ])
  run.val = v((arg_0 : V, arg_1 : V) => {
    let text : V = default_value(arg_0, () => input.val)
    let overrides : V = default_value(arg_1, () => obj([]))
    invoke(
      prop(prop(api_bindings, "dependency_7"), "conditionedDistribution"),
      [text, merge([obj([]), options.val, obj([]), overrides, obj([])])],
    )
  })
  args.val = sequence([
    v("scripts/telemetry-distribution.mjs"),
    fixture.val,
    v("--channel"),
    v("load.n"),
    v("--unit"),
    v("N"),
    v("--edges"),
    v("0,3,6,10"),
    v("--group-by"),
    v("mode"),
    v("--groups"),
    v("0=idle,1=working,2=held,3=maintenance"),
  ])
  cli.val = v((arg_0 : V, arg_1 : V) => {
    let extra : V = default_value(arg_0, () => sequence([]))
    let base : V = default_value(arg_1, () => args.val)
    invoke(prop(prop(api_bindings, "dependency_6"), "spawnSync"), [
      prop(global_value("process"), "execPath"),
      sequence(
        spread([
          v(call(global_value("Array"), "from", [base])),
          v(call(global_value("Array"), "from", [extra])),
        ]).cast(),
      ),
      obj([("encoding", v("utf8"))]),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "operator compares hand-calculated same-row load distributions across repeated modes",
    ),
    v(() => {
      let report : V = invoke(run.val, [])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "format"),
        v("moonrobo.telemetry-conditioned-distribution.v1"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "sample_count"),
        v(12),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "groups"), "map", [
          v((g : V) => prop(g, "sample_count")),
        ]),
        sequence([v(4), v(5), v(1), v(0)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "groups"), "map", [
          v((g : V) => {
            call(prop(g, "bins"), "map", [v((b : V) => prop(b, "count"))])
          }),
        ]),
        sequence([
          sequence([v(4), v(0), v(0)]),
          sequence([v(0), v(1), v(3)]),
          sequence([v(0), v(1), v(0)]),
          sequence([v(0), v(0), v(0)]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(lookup(prop(report, "groups"), v(1)), "quantiles"), "map", [
          v((q : V) => prop(q, "value")),
        ]),
        sequence([v(4), v(6), v(8), v(10), v(12), v(12), v(12)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(lookup(prop(report, "groups"), v(0)), "quantiles"), "map", [
          v((q : V) => prop(q, "value")),
        ]),
        sequence([v(0), v(0), v(1), v(2), v(2), v(2), v(2)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(report, "groups"), v(1)), "overflow"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          lookup(prop(lookup(prop(report, "groups"), v(1)), "bins"), v(2)),
          "fraction_of_selected_samples",
        ),
        v(3.0 / 5.0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(report, "groups"), v(1)), "fraction_of_window_samples"),
        v(5.0 / 12.0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          lookup(prop(lookup(prop(report, "groups"), v(0)), "bins"), v(0)),
          "fraction_of_selected_samples",
        ),
        v(1),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "undeclared codes remain visible with their own distributions and exact observations",
    ),
    v(() => {
      let report : V = invoke(run.val, [
        call(input.val, "replace", [v("9300,9,9"), v("9300,8,9")]),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(prop(report, "undeclared"), "codes"),
        sequence([
          obj([("value", v(9)), ("sample_count", v(1))]),
          obj([("value", v(8)), ("sample_count", v(1))]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(report, "undeclared"), "underflow"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(prop(report, "undeclared"), "bins"), "map", [
          v((b : V) => prop(b, "count")),
        ]),
        sequence([v(0), v(0), v(1)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(prop(report, "undeclared"), "samples"), "map", [
          v((s : V) => prop(s, "sample_index")),
        ]),
        sequence([v(6), v(9)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        call(prop(report, "groups"), "reduce", [
          v((n : V, group : V) => combine(n, prop(group, "sample_count"))),
          prop(prop(report, "undeclared"), "sample_count"),
        ]),
        prop(report, "sample_count"),
      ])
      |> ignore
      let all : V = call(
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                call(prop(report, "groups"), "flatMap", [
                  v((g : V) => prop(g, "samples")),
                ]),
              ]),
            ),
            v(
              call(global_value("Array"), "from", [
                prop(prop(report, "undeclared"), "samples"),
              ]),
            ),
          ]).cast(),
        ),
        "sort",
        [
          v((a : V, b : V) => {
            v(number(prop(a, "sample_index")) - number(prop(b, "sample_index")))
          }),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        all,
        prop(
          invoke(prop(prop(api_bindings, "dependency_8"), "parseRecording"), [
            call(input.val, "replace", [v("9300,9,9"), v("9300,8,9")]),
          ]),
          "rows",
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "shared edges partition every group including boundary observations and both tails",
    ),
    v(() => {
      let report : V = invoke(run.val, [])
      let whole : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "distribution"),
        [input.val, options.val],
      )
      for i = v(0)
          truthy(v(number(i) < scalar(prop(whole, "bins"), "length")))
          i = v(number(i) + 1.0) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          call(
            sequence(
              spread([
                v(call(global_value("Array"), "from", [prop(report, "groups")])),
                sequence([prop(report, "undeclared")]),
              ]).cast(),
            ),
            "reduce",
            [
              v((n : V, g : V) => {
                combine(n, prop(lookup(prop(g, "bins"), i), "count"))
              }),
              v(0),
            ],
          ),
          prop(lookup(prop(whole, "bins"), i), "count"),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        call(
          sequence(
            spread([
              v(call(global_value("Array"), "from", [prop(report, "groups")])),
              sequence([prop(report, "undeclared")]),
            ]).cast(),
          ),
          "reduce",
          [v((n : V, g : V) => combine(n, prop(g, "underflow"))), v(0)],
        ),
        prop(whole, "underflow"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        call(
          sequence(
            spread([
              v(call(global_value("Array"), "from", [prop(report, "groups")])),
              sequence([prop(report, "undeclared")]),
            ]).cast(),
          ),
          "reduce",
          [v((n : V, g : V) => combine(n, prop(g, "overflow"))), v(0)],
        ),
        prop(whole, "overflow"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "absent declared states and empty windows do not fabricate measurements or fractions",
    ),
    v(() => {
      let report : V = invoke(run.val, [])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(prop(lookup(prop(report, "groups"), v(3)), "quantiles"), "every", [
          v((q : V) => v(same(prop(q, "value"), absent))),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(prop(lookup(prop(report, "groups"), v(3)), "bins"), "every", [
          v((b : V) => v(same(prop(b, "fraction_of_selected_samples"), absent))),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(report, "groups"), v(3)), "fraction_of_window_samples"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(report, "groups"), v(3)), "source_blocks"),
        sequence([]),
      ])
      |> ignore
      let empty : V = invoke(run.val, [
        input.val,
        obj([("window", sequence([v("1500"), v("1600")]))]),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(empty, "sample_count"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(
          sequence(
            spread([
              v(call(global_value("Array"), "from", [prop(empty, "groups")])),
              sequence([prop(empty, "undeclared")]),
            ]).cast(),
          ),
          "every",
          [v((g : V) => v(same(prop(g, "fraction_of_window_samples"), absent)))],
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "selectedGroupCsv"), [
            report,
            v("3"),
          ])
        }),
        make(global_value("RegExp"), [v("empty"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "selectedGroupCsv"), [
            empty,
            v("undeclared"),
          ])
        }),
        make(global_value("RegExp"), [v("empty"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "window selection and source lineage preserve inclusive Int64 timestamps and physical lines",
    ),
    v(() => {
      let source : V = v(
        "﻿timestamp_ms,mode,load.n\r\n9007199254740992,0,1\r\n\r\n9007199254740993,1,2\r\n9223372036854775807,1,6",
      )
      let report : V = invoke(run.val, [
        source,
        obj([
          (
            "window",
            sequence([v("9007199254740993"), v("9223372036854775807")]),
          ),
        ]),
      ])
      let rows : V = prop(lookup(prop(report, "groups"), v(1)), "samples")
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(rows, "map", [v((s : V) => prop(s, "timestamp_ms"))]),
        sequence([v("9007199254740993"), v("9223372036854775807")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(rows, "map", [v((s : V) => prop(s, "source_line"))]),
        sequence([v(4), v(5)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(rows, "map", [v((s : V) => prop(s, "sample_index"))]),
        sequence([v(1), v(2)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(report, "source_sha256"),
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_2"), "createHash"), [
              v("sha256"),
            ]),
            "update",
            [source],
          ),
          "digest",
          [v("hex")],
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(
          prop(
            invoke(prop(prop(api_bindings, "dependency_8"), "parseRecording"), [
              invoke(
                prop(prop(api_bindings, "dependency_7"), "selectedGroupCsv"),
                [report, v("1")],
              ),
            ]),
            "rows",
          ),
          "map",
          [v((s : V) => prop(s, "timestamp_ms"))],
        ),
        call(rows, "map", [v((s : V) => prop(s, "timestamp_ms"))]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "sample-index blocks expose removed observations without claiming temporal continuity",
    ),
    v(() => {
      let report : V = invoke(run.val, [])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(
          prop(lookup(prop(report, "groups"), v(1)), "source_blocks"),
          "map",
          [
            v((b : V) => {
              sequence([
                prop(prop(b, "first"), "sample_index"),
                prop(prop(b, "last"), "sample_index"),
                prop(b, "sample_count"),
              ])
            }),
          ],
        ),
        sequence([
          sequence([v(2), v(3), v(2)]),
          sequence([v(5), v(5), v(1)]),
          sequence([v(7), v(7), v(1)]),
          sequence([v(11), v(11), v(1)]),
        ]),
      ])
      |> ignore
      let large_gap : V = invoke(run.val, [
        v("timestamp_ms,mode,load.n\n0,1,2\n9000,1,3"),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(lookup(prop(large_gap, "groups"), v(1)), "source_blocks"),
          "length",
        ),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        prop(large_gap, "source_block_rule"),
        make(global_value("RegExp"), [v("recording gaps may remain"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        prop(large_gap, "export_warning"),
        make(global_value("RegExp"), [
          v("do not treat neighboring exported rows as continuous"),
          v(""),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("irregular cadence changes neither group weights nor same-row membership"),
    v(() => {
      let regular : V = call(
        call(call(input.val, "split", [v("\n")]), "map", [
          v((line : V, index : V) => {
            if truthy(then_value(index, () => line)) {
              call(line, "replace", [
                make(global_value("RegExp"), [v("^\\d+"), v("")]),
                invoke(global_value("String"), [index]),
              ])
            } else {
              line
            }
          }),
        ]),
        "join",
        [v("\n")],
      )
      let before : V = invoke(run.val, [])
      let after : V = invoke(run.val, [regular])
      for i = v(0)
          truthy(v(number(i) < scalar(prop(before, "groups"), "length")))
          i = v(number(i) + 1.0) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(lookup(prop(before, "groups"), i), "bins"),
          prop(lookup(prop(after, "groups"), i), "bins"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(lookup(prop(before, "groups"), i), "quantiles"),
          prop(lookup(prop(after, "groups"), i), "quantiles"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(lookup(prop(before, "groups"), i), "sample_count"),
          prop(lookup(prop(after, "groups"), i), "sample_count"),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "selected working observations reopen with every original channel and reproduce that distribution",
    ),
    v(() => {
      let report : V = invoke(run.val, [])
      let csv : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "selectedGroupCsv"),
        [report, v("1")],
      )
      let parsed : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "parseRecording"),
        [csv],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(parsed, "channels"),
        prop(report, "channels"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(parsed, "rows"), "map", [
          v((row : V) => {
            sequence([prop(row, "timestamp_ms"), prop(row, "values")])
          }),
        ]),
        call(prop(lookup(prop(report, "groups"), v(1)), "samples"), "map", [
          v((row : V) => {
            sequence([prop(row, "timestamp_ms"), prop(row, "values")])
          }),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_8"), "distribution"), [
            csv,
            options.val,
          ]),
          "bins",
        ),
        prop(lookup(prop(report, "groups"), v(1)), "bins"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_8"), "distribution"), [
            csv,
            options.val,
          ]),
          "quantiles",
        ),
        prop(lookup(prop(report, "groups"), v(1)), "quantiles"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(
            invoke(prop(prop(api_bindings, "dependency_8"), "parseRecording"), [
              invoke(
                prop(prop(api_bindings, "dependency_7"), "selectedGroupCsv"),
                [report, v("undeclared")],
              ),
            ]),
            "rows",
          ),
          "length",
        ),
        v(2),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "selectedGroupCsv"), [
            report,
            v("9"),
          ])
        }),
        make(global_value("RegExp"), [v("not declared"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "selectedGroupCsv"), [
            report,
            v("working"),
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
    v("group declaration order is stable and numeric equality is explicit"),
    v(() => {
      let report : V = invoke(run.val, [
        v("timestamp_ms,mode,load.n\n0,-0,1\n1,1e0,2"),
        obj([
          (
            "groups",
            sequence([
              obj([("value", v(1)), ("label", v("working"))]),
              obj([("value", v(0)), ("label", v("idle"))]),
            ]),
          ),
        ]),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "groups"), "map", [v((g : V) => prop(g, "value"))]),
        sequence([v(1), v(0)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(report, "groups"), "map", [
          v((g : V) => prop(lookup(prop(g, "samples"), v(0)), "sample_index")),
        ]),
        sequence([v(1), v(0)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        prop(report, "grouping_rule"),
        make(global_value("RegExp"), [v("exact binary64"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(run.val, [
            input.val,
            obj([
              (
                "groups",
                sequence([
                  obj([("value", v(0)), ("label", v("a"))]),
                  obj([("value", v(-0.0)), ("label", v("b"))]),
                ]),
              ),
            ]),
          ])
        }),
        make(global_value("RegExp"), [v("duplicate numeric code"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "group comparison validates the complete source before filtering or grouping",
    ),
    v(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(run.val, [
            combine(input.val, v("9600,9,,1")),
            obj([("window", sequence([v("1000"), v("1100")]))]),
          ])
        }),
        make(global_value("RegExp"), [v("finite decimal"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(run.val, [
            call(input.val, "replace", [v("9500,1,10,53"), v("9500,1,10,NaN")]),
            obj([("window", sequence([v("1000"), v("1100")]))]),
          ])
        }),
        make(global_value("RegExp"), [v("finite decimal"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(run.val, [
            call(input.val, "replace", [v("9500,1"), v("9400,1")]),
          ])
        }),
        make(global_value("RegExp"), [v("strictly increase"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => invoke(run.val, [v("timestamp_ms,mode,load.n\n0,0,\"1\"")])),
        make(global_value("RegExp"), [v("quoted"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "measurement units, distinct grouping channel, bin edges and code declarations are required",
    ),
    v(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => invoke(run.val, [input.val, obj([("unit", undef())])])),
        make(global_value("RegExp"), [v("unit"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => invoke(run.val, [input.val, obj([("groupBy", v("load.n"))])])),
        make(global_value("RegExp"), [v("must differ"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => invoke(run.val, [input.val, obj([("groupBy", v("not-there"))])])),
        make(global_value("RegExp"), [v("unknown group-by"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(run.val, [input.val, obj([("edges", sequence([v(0), v(0)]))])])
        }),
        make(global_value("RegExp"), [v("strictly increasing"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => invoke(run.val, [input.val, obj([("groups", sequence([]))])])),
        make(global_value("RegExp"), [v("declare"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(run.val, [
            input.val,
            obj([
              (
                "groups",
                sequence([
                  obj([("value", global_value("NaN")), ("label", v("a"))]),
                ]),
              ),
            ]),
          ])
        }),
        make(global_value("RegExp"), [v("finite number"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(run.val, [
            input.val,
            obj([
              (
                "groups",
                sequence([
                  obj([("value", v(0)), ("label", v("a"))]),
                  obj([("value", v(1)), ("label", v("a"))]),
                ]),
              ),
            ]),
          ])
        }),
        make(global_value("RegExp"), [v("duplicate label"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(run.val, [
            input.val,
            obj([("window", sequence([v("1100"), v("1000")]))]),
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
      "comparison SVG exposes group denominators, empty states and escaped supplied labels",
    ),
    v(() => {
      let report : V = invoke(run.val, [
        input.val,
        obj([
          ("unit", v("<N&>")),
          (
            "groups",
            sequence([
              obj([("value", v(0)), ("label", v("<idle&>"))]),
              obj([("value", v(7)), ("label", v("absent"))]),
            ]),
          ),
        ]),
      ])
      let svg : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "conditionedSvg"),
        [report],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [v("&lt;idle&amp;&gt;: n=4"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [v("&lt;N&amp;&gt;"), v("")]),
      ])
      |> ignore
      call(
        prop(prop(api_bindings, "dependency_1"), "default"),
        "doesNotMatch",
        [svg, make(global_value("RegExp"), [v("<idle"), v("")])],
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [
          v("No observations; fractions and quantiles unavailable"),
          v(""),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [
          v("Undeclared recorded codes: n=8"),
          v(""),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [v("100\\.0%"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [v("Counts, not duration"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [
          v("zero to one hundred percent scale"),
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
      "actual existing CLI produces JSON/SVG and explicitly selected CSV for reanalysis",
    ),
    v(() => {
      let directory : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "mkdtempSync"),
        [
          invoke(prop(prop(api_bindings, "dependency_5"), "join"), [
            invoke(prop(prop(api_bindings, "dependency_4"), "tmpdir"), []),
            v("robo-conditioned-"),
          ]),
        ],
      )
      let attempted = wrap_exception(() => {
        let before : V = invoke(
          prop(prop(api_bindings, "dependency_3"), "readFileSync"),
          [fixture.val],
        )
        for format in entries(sequence([v("json"), v("svg"), v("csv")])) {
          let result_value : V = invoke(cli.val, [
            sequence(
              spread([
                sequence([v("--format")]),
                sequence([format]),
                v(
                  call(global_value("Array"), "from", [
                    if truthy(v(same(format, v("csv")))) {
                      sequence([v("--select-group"), v("1")])
                    } else {
                      sequence([])
                    },
                  ]),
                ),
              ]).cast(),
            ),
          ])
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
            prop(prop(api_bindings, "dependency_5"), "join"),
            [directory, v("working." + string(format))],
          )
          invoke(prop(prop(api_bindings, "dependency_3"), "writeFileSync"), [
            output,
            prop(result_value, "stdout"),
          ])
          |> ignore
          if truthy(v(same(format, v("json")))) {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(
                  prop(
                    call(global_value("JSON"), "parse", [
                      invoke(
                        prop(prop(api_bindings, "dependency_3"), "readFileSync"),
                        [output, v("utf8")],
                      ),
                    ]),
                    "groups",
                  ),
                  v(1),
                ),
                "sample_count",
              ),
              v(5),
            ])
            |> ignore
          }
          if truthy(v(same(format, v("svg")))) {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              invoke(prop(prop(api_bindings, "dependency_3"), "readFileSync"), [
                output,
                v("utf8"),
              ]),
              make(global_value("RegExp"), [v("working: n=5"), v("")]),
            ])
            |> ignore
          }
          if truthy(v(same(format, v("csv")))) {
            let reanalysis : V = invoke(cli.val, [
              sequence([]),
              sequence([
                v("scripts/telemetry-distribution.mjs"),
                output,
                v("--channel"),
                v("load.n"),
                v("--unit"),
                v("N"),
                v("--edges"),
                v("0,3,6,10"),
              ]),
            ])
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(reanalysis, "status"),
              v(0),
              prop(reanalysis, "stderr"),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                prop(
                  call(global_value("JSON"), "parse", [
                    prop(reanalysis, "stdout"),
                  ]),
                  "bins",
                ),
                prop(lookup(prop(invoke(run.val, []), "groups"), v(1)), "bins"),
              ],
            )
            |> ignore
          }
        }
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          invoke(prop(prop(api_bindings, "dependency_3"), "readFileSync"), [
            fixture.val,
          ]),
          before,
        ])
        |> ignore
        let undeclared : V = invoke(cli.val, [
          sequence([
            v("--format"),
            v("csv"),
            v("--select-group"),
            v("undeclared"),
          ]),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(undeclared, "status"),
          v(0),
          prop(undeclared, "stderr"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_8"), "parseRecording"),
                [prop(undeclared, "stdout")],
              ),
              "rows",
            ),
            "length",
          ),
          v(2),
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
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "CLI rejects ambiguous exports and mixed duration/comparison recipes with no partial stdout",
    ),
    v(() => {
      for
        extra in entries(
          sequence([
            sequence([v("--format"), v("csv")]),
            sequence([v("--select-group"), v("1")]),
            sequence([v("--format"), v("csv"), v("--select-group"), v("3")]),
            sequence([v("--max-gap-ms"), v("300")]),
            sequence([v("--states"), v("0=idle")]),
            sequence([v("--group-by"), v("mode")]),
          ]),
        ) {
        let result_value : V = invoke(cli.val, [extra])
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
      let help : V = invoke(cli.val, [
        sequence([]),
        sequence([v("scripts/telemetry-distribution.mjs"), v("--help")]),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(help, "status"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        prop(help, "stdout"),
        make(global_value("RegExp"), [v("--group-by"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("CLI hashes unchanged valid UTF-8 bytes and rejects malformed bytes"),
    v(() => {
      let directory : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "mkdtempSync"),
        [
          invoke(prop(prop(api_bindings, "dependency_5"), "join"), [
            invoke(prop(prop(api_bindings, "dependency_4"), "tmpdir"), []),
            v("robo-conditioned-bytes-"),
          ]),
        ],
      )
      let attempted = wrap_exception(() => {
        let path : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "join"),
          [directory, v("input.csv")],
        )
        let bytes : V = call(global_value("Buffer"), "from", [
          combine(v("﻿"), call(input.val, "replaceAll", [v("\n"), v("\r\n")])),
        ])
        invoke(prop(prop(api_bindings, "dependency_3"), "writeFileSync"), [
          path, bytes,
        ])
        |> ignore
        let command : V = sequence(
          spread([v(call(global_value("Array"), "from", [args.val]))]).cast(),
        )
        put(command, string(v(1)), path) |> ignore
        let valid : V = invoke(cli.val, [sequence([]), command])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(valid, "status"),
          v(0),
          prop(valid, "stderr"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            call(global_value("JSON"), "parse", [prop(valid, "stdout")]),
            "source_sha256",
          ),
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_2"), "createHash"), [
                v("sha256"),
              ]),
              "update",
              [bytes],
            ),
            "digest",
            [v("hex")],
          ),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_3"), "writeFileSync"), [
          path,
          call(global_value("Buffer"), "from", [sequence([v(255)])]),
        ])
        |> ignore
        let invalid : V = invoke(cli.val, [sequence([]), command])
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
