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
let input : Ref[V] = Ref(undef())

///|
let options : Ref[V] = Ref(undef())

///|
let durations : Ref[V] = Ref(undef())

///|
let csv : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  input.val = invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
    v("examples/telemetry/recorded-states.csv"),
    v("utf8"),
  ])
  options.val = obj([
    ("channel", v("mode")),
    (
      "states",
      sequence([
        obj([("value", v(0)), ("label", v("idle"))]),
        obj([("value", v(1)), ("label", v("working"))]),
        obj([("value", v(2)), ("label", v("held"))]),
      ]),
    ),
    ("maxGapMs", v("300")),
  ])
  durations.val = v((report : V) => {
    call(prop(report, "states"), "map", [
      v((s : V) => prop(s, "modeled_duration_ms")),
    ])
  })
  csv.val = v((rows : V) => {
    @host.add_sample(
      @host.add_sample(
        v("timestamp_ms,mode\n"),
        call(
          call(rows, "map", [v((r : V) => call(r, "join", [v(",")]))]),
          "join",
          [v("\n")],
        ),
      ),
      v("\n"),
    )
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "hand-calculated irregular model separates observations, durations, unknowns and whole gaps",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [input.val, options.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(durations.val, [r]),
        sequence([v("400"), v("400"), v("100")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "states"), "map", [
          v((s : V) => prop(s, "observation_count")),
        ]),
        sequence([v(3), v(3), v(2)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(r, "unknown_observation_count"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(r, "coverage"),
        obj([
          ("in_recording_span_ms", v("2200")),
          ("modeled_duration_ms", v("900")),
          ("unknown_code_duration_ms", v("100")),
          ("excluded_gap_duration_ms", v("1200")),
          ("outside_recording_span_ms", v("0")),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "states"), v(0)), "fraction_of_modeled_duration"),
        v(number(v(4)) / number(v(9))),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(r, "source_sha256"),
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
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
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "samples"), "map", [
          v((s : V) => lookup(prop(s, "values"), v(1))),
        ]),
        sequence([v(2), v(3), v(8), v(9), v(4), v(1), v(1), v(2), v(7)]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "merged state runs keep source anchors and split at unknowns, gaps and declared changes",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [input.val, options.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "state_runs"), "map", [
          v((run : V) => {
            sequence([
              prop(run, "state_value"),
              prop(run, "start_ms"),
              prop(run, "end_ms"),
              prop(run, "duration_ms"),
            ])
          }),
        ]),
        sequence([
          sequence([v(0), v("1000"), v("1300"), v("300")]),
          sequence([v(1), v("1300"), v("1700"), v("400")]),
          sequence([v(2), v("3000"), v("3100"), v("100")]),
          sequence([v(0), v("3100"), v("3200"), v("100")]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "state_runs"), v(0)), "first_interval_index"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "state_runs"), v(0)), "last_interval_index"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(r, "state_runs"), v(0)), "left"),
        obj([
          ("sample_index", v(0)),
          ("source_line", v(2)),
          ("timestamp_ms", v("1000")),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(r, "state_runs"), v(0)), "right"),
        obj([
          ("sample_index", v(2)),
          ("source_line", v(4)),
          ("timestamp_ms", v("1300")),
        ]),
      ])
      |> ignore
      let split : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          invoke(csv.val, [
            sequence([
              sequence([v(0), v(0)]),
              sequence([v(10), v(0)]),
              sequence([v(1000), v(0)]),
              sequence([v(1010), v(0)]),
              sequence([v(1020), v(9)]),
              sequence([v(1030), v(0)]),
              sequence([v(1040), v(0)]),
            ]),
          ]),
          merge([obj([]), options.val, obj([("maxGapMs", v("10"))])]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(split, "state_runs"), "map", [
          v((run : V) => prop(run, "duration_ms")),
        ]),
        sequence([v("10"), v("20"), v("10")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "changes report observed endpoints, unknown boundaries and gaps without asserting exact transition time",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [input.val, options.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "changes"), "map", [
          v((c : V) => sequence([prop(c, "observed_at_ms"), prop(c, "kind")])),
        ]),
        sequence([
          sequence([v("1300"), v("declared-state-change")]),
          sequence([v("1700"), v("unknown-code-boundary")]),
          sequence([v("1800"), v("unknown-code-boundary")]),
          sequence([v("3100"), v("declared-state-change")]),
          sequence([v("3200"), v("declared-state-change")]),
        ]),
      ])
      |> ignore
      let gap : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          invoke(csv.val, [
            sequence([sequence([v(0), v(0)]), sequence([v(1000), v(1)])]),
          ]),
          options.val,
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(gap, "changes"), v(0)), "continuity"),
        v("gap-excluded"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(lookup(prop(gap, "changes"), v(0)), "previous"),
          "timestamp_ms",
        ),
        v("0"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(lookup(prop(gap, "changes"), v(0)), "current"),
          "timestamp_ms",
        ),
        v("1000"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(durations.val, [gap]),
        sequence([v("0"), v("0"), v("0")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "window clips intervals using outside anchors and inclusive observations; does not invent samples",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          input.val,
          merge([
            obj([]),
            options.val,
            obj([("window", sequence([v("1150"), v("1350")]))]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(durations.val, [r]),
        sequence([v("150"), v("50"), v("0")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(r, "observation_count"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "samples"), "map", [v((s : V) => prop(s, "timestamp_ms"))]),
        sequence([v("1300")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(lookup(prop(r, "intervals"), v(0)), "left"), "timestamp_ms"),
        v("1100"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(lookup(prop(r, "intervals"), v(1)), "right"), "timestamp_ms"),
        v("1400"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(lookup(prop(r, "changes"), v(0)), "previous"), "timestamp_ms"),
        v("1100"),
      ])
      |> ignore
      let no_observation : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          input.val,
          merge([
            obj([]),
            options.val,
            obj([("window", sequence([v("1150"), v("1200")]))]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(no_observation, "observation_count"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(durations.val, [no_observation]),
        sequence([v("50"), v("0"), v("0")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "original gap threshold is inclusive and cannot be bypassed by clipping a gap",
    ),
    v(() => {
      let accepted : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          invoke(csv.val, [
            sequence([sequence([v(0), v(0)]), sequence([v(300), v(1)])]),
          ]),
          options.val,
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(durations.val, [accepted]),
        sequence([v("300"), v("0"), v("0")]),
      ])
      |> ignore
      let clipped : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          input.val,
          merge([
            obj([]),
            options.val,
            obj([("window", sequence([v("1900"), v("1950")]))]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(clipped, "coverage"), "excluded_gap_duration_ms"),
        v("50"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(clipped, "intervals"), v(0)), "adjacent_sample_gap_ms"),
        v("1200"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(clipped, "coverage"), "modeled_duration_ms"),
        v("0"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "singleton, point and outside windows never add duration before first or after final sample",
    ),
    v(() => {
      let single : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          invoke(csv.val, [sequence([sequence([v(10), v(1)])])]),
          merge([
            obj([]),
            options.val,
            obj([("window", sequence([v("0"), v("100")]))]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(single, "observation_count"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(single, "state_runs"),
        sequence([]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(single, "coverage"), "outside_recording_span_ms"),
        v("100"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(prop(single, "states"), "every", [
          v((s : V) => v(same(prop(s, "fraction_of_modeled_duration"), absent))),
        ]),
      ])
      |> ignore
      let point : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          input.val,
          merge([
            obj([]),
            options.val,
            obj([("window", sequence([v("3200"), v("3200")]))]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(point, "observation_count"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(point, "coverage"), "modeled_duration_ms"),
        v("0"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(point, "changes"), v(0)), "observed_at_ms"),
        v("3200"),
      ])
      |> ignore
      let beyond : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          input.val,
          merge([
            obj([]),
            options.val,
            obj([("window", sequence([v("3100"), v("9000")]))]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(durations.val, [beyond]),
        sequence([v("100"), v("0"), v("0")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(beyond, "coverage"), "outside_recording_span_ms"),
        v("5800"),
      ])
      |> ignore
      let before : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          input.val,
          merge([
            obj([]),
            options.val,
            obj([("window", sequence([v("0"), v("20")]))]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(before, "coverage"), "outside_recording_span_ms"),
        v("20"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(before, "observation_count"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(before, "intervals"),
        sequence([]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "exact Int64 timestamps and durations survive clipping, runs and CSV beyond Number precision",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          invoke(csv.val, [
            sequence([
              sequence([v("0"), v(0)]),
              sequence([v("9007199254740993"), v(1)]),
              sequence([v("9223372036854775807"), v(2)]),
            ]),
          ]),
          merge([
            obj([]),
            options.val,
            obj([
              ("maxGapMs", v("9223372036854775807")),
              ("window", sequence([v("1"), v("9223372036854775806")])),
            ]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(durations.val, [r]),
        sequence([v("9007199254740992"), v("9214364837600034813"), v("0")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(r, "coverage"), "in_recording_span_ms"),
        v("9223372036854775805"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        invoke(prop(prop(api_bindings, "dependency_8"), "stateRunsCsv"), [r]),
        make(global_value("RegExp"), [
          v("9007199254740993,9223372036854775806,9214364837600034813"),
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
      "unknown codes stay visible; over-limit unknown intervals count only as gaps",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          invoke(csv.val, [
            sequence([
              sequence([v(0), v(9)]),
              sequence([v(10), v(8)]),
              sequence([v(1000), v(0)]),
            ]),
          ]),
          merge([obj([]), options.val, obj([("maxGapMs", v("10"))])]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(r, "unknown_observation_count"),
        v(2),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(r, "coverage"), "unknown_code_duration_ms"),
        v("10"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(r, "coverage"), "excluded_gap_duration_ms"),
        v("990"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "intervals"), "map", [v((i : V) => prop(i, "kind"))]),
        sequence([v("unknown-code"), v("excluded-recording-gap")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "intervals"), v(0)), "recorded_value"),
        v(9),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(r, "state_runs"),
        sequence([]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          call(
            invoke(prop(prop(api_bindings, "dependency_8"), "stateRunsCsv"), [r]),
            "split",
            [v("\n")],
          ),
          "length",
        ),
        v(2),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "explicit declarations and bound are required; whole source remains validated",
    ),
    v(() => {
      for
        changes in entries(
          sequence([
            obj([("states", sequence([]))]),
            obj([
              ("states", sequence([obj([("value", v(0)), ("label", v(""))])])),
            ]),
            obj([
              (
                "states",
                sequence([
                  obj([("value", v(0)), ("label", v("x"))]),
                  obj([("value", v(-number(v(0)))), ("label", v("y"))]),
                ]),
              ),
            ]),
            obj([
              (
                "states",
                sequence([
                  obj([("value", v(0)), ("label", v("x"))]),
                  obj([("value", v(1)), ("label", v("x"))]),
                ]),
              ),
            ]),
            obj([("maxGapMs", undef())]),
            obj([("maxGapMs", v("0"))]),
            obj([("maxGapMs", v("1.5"))]),
            obj([("maxGapMs", v("9223372036854775808"))]),
            obj([("channel", v("absent"))]),
            obj([("window", sequence([v("20"), v("10")]))]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_8"), "stateDuration"), [
              input.val,
              merge([obj([]), options.val, obj([]), changes, obj([])]),
            ])
          }),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "stateDuration"), [
            @host.add_sample(input.val, v("9999,0,NaN\n")),
            merge([
              obj([]),
              options.val,
              obj([("window", sequence([v("1000"), v("1001")]))]),
            ]),
          ])
        }),
        make(global_value("RegExp"), [v("finite"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "stateDuration"), [
            @host.add_sample(input.val, v("3200,0,2\n")),
            options.val,
          ])
        }),
        make(global_value("RegExp"), [v("strictly increase"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("CSV run table and SVG carry model semantics and escaped caller labels"),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDuration"),
        [
          invoke(csv.val, [
            sequence([sequence([v(0), v(0)]), sequence([v(10), v(1)])]),
          ]),
          merge([
            obj([]),
            options.val,
            obj([
              (
                "states",
                sequence([
                  obj([("value", v(0)), ("label", v("idle,\"quoted\"<&>"))]),
                  obj([("value", v(1)), ("label", v("work"))]),
                ]),
              ),
            ]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        invoke(prop(prop(api_bindings, "dependency_8"), "stateRunsCsv"), [r]),
        make(global_value("RegExp"), [v("\"idle,\"\"quoted\"\"<&>\""), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        invoke(prop(prop(api_bindings, "dependency_8"), "stateRunsCsv"), [r]),
        make(global_value("RegExp"), [
          v("source_sha256,max_gap_ms,duration_model"),
          v(""),
        ]),
      ])
      |> ignore
      let svg : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "stateDurationSvg"),
        [r],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [v("&lt;&amp;&gt;"), v("")]),
      ])
      |> ignore
      call(
        prop(prop(api_bindings, "dependency_1"), "default"),
        "doesNotMatch",
        [svg, make(global_value("RegExp"), [v("<\\&>"), v("")])],
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [
          v("No duration beyond the last sample"),
          v(""),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [v("Excluded recording gaps"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [v("Unknown recorded codes"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "state workflow shares the existing numeric parser and leaves sample distribution unchanged",
    ),
    v(() => {
      let parsed : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "parseRecording"),
        [input.val],
      )
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "distribution"),
        [
          input.val,
          obj([
            ("channel", v("mode")),
            ("unit", v("code")),
            ("edges", sequence([v(0), v(1), v(2), v(10)])),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(r, "sample_count"),
        prop(prop(parsed, "rows"), "length"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "bins"), "map", [v((b : V) => prop(b, "count"))]),
        sequence([v(3), v(3), v(3)]),
      ])
      |> ignore
      let run_observations : V = invoke(
        prop(prop(api_bindings, "dependency_7"), "distribution"),
        [
          input.val,
          obj([
            ("channel", v("mode")),
            ("unit", v("recorded-code")),
            ("edges", sequence([v(0), v(1), v(2), v(10)])),
            ("window", sequence([v("1300"), v("1700")])),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(run_observations, "bins"), "map", [
          v((b : V) => prop(b, "count")),
        ]),
        sequence([v(0), v(2), v(1)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(
          prop(
            invoke(prop(prop(api_bindings, "dependency_7"), "parseRecording"), [
              invoke(prop(prop(api_bindings, "dependency_7"), "toCsv"), [
                run_observations,
              ]),
            ]),
            "rows",
          ),
          "map",
          [
            v((row : V) => {
              sequence([
                prop(row, "timestamp_ms"),
                lookup(prop(row, "values"), v(0)),
              ])
            }),
          ],
        ),
        sequence([
          sequence([v("1300"), v(1)]),
          sequence([v("1400"), v(1)]),
          sequence([v("1700"), v(9)]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          lookup(
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_8"), "stateDuration"),
                [
                  call(input.val, "replaceAll", [v("\n"), v("\r\n")]),
                  options.val,
                ],
              ),
              "samples",
            ),
            v(0),
          ),
          "source_line",
        ),
        v(2),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "existing distribution CLI produces/reopens all state artifacts without changing source",
    ),
    v(() => {
      let dir : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "mkdtempSync"),
        [
          invoke(prop(prop(api_bindings, "dependency_6"), "join"), [
            invoke(prop(prop(api_bindings, "dependency_5"), "tmpdir"), []),
            v("robo-state-duration-"),
          ]),
        ],
      )
      let attempted = wrap_exception(() => {
        let path : V = invoke(
          prop(prop(api_bindings, "dependency_6"), "join"),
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
          v("mode"),
          v("--states"),
          v("0=idle,1=working,2=held"),
          v("--max-gap-ms"),
          v("300"),
        ])
        for format in entries(sequence([v("json"), v("csv"), v("svg")])) {
          let process : V = invoke(
            prop(prop(api_bindings, "dependency_4"), "spawnSync"),
            [
              prop(prop(global_value("globalThis"), "process"), "execPath"),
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
            prop(process, "status"),
            v(0),
            prop(process, "stderr"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(process, "stderr"),
            v(""),
          ])
          |> ignore
          let file : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "join"),
            [dir, v("state-report." + string(format))],
          )
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFileSync"), [
            file,
            prop(process, "stdout"),
          ])
          |> ignore
          let reopened : V = invoke(
            prop(prop(api_bindings, "dependency_2"), "readFileSync"),
            [file, v("utf8")],
          )
          if truthy(v(same(format, v("json")))) {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                invoke(durations.val, [
                  call(global_value("JSON"), "parse", [reopened]),
                ]),
                sequence([v("400"), v("400"), v("100")]),
              ],
            )
            |> ignore
          }
          if truthy(v(same(format, v("svg")))) {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              reopened,
              make(global_value("RegExp"), [
                v("mode modeled recorded-state duration"),
                v(""),
              ]),
            ])
            |> ignore
          }
          if truthy(v(same(format, v("csv")))) {
            let rows : V = call(
              call(call(reopened, "trim", []), "split", [v("\n")]),
              "map",
              [v((line : V) => call(line, "split", [v(",")]))],
            )
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(rows, "length"),
              v(5),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              lookup(lookup(rows, v(0)), v(5)),
              v("duration_ms"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(call(rows, "slice", [v(1)]), "reduce", [
                v((sum : V, row : V) => {
                  @host.add_sample(
                    sum,
                    invoke(global_value("BigInt"), [lookup(row, v(5))]),
                  )
                }),
                v(0L),
              ]),
              v(900L),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              lookup(lookup(rows, v(1)), v(10)),
              v("1000"),
            ])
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
              sequence([v("--edges"), v("0,1")]),
              sequence([v("--unit"), v("s")]),
              sequence([v("--max-gap-ms"), v("10")]),
              sequence([v("--format"), v("bad")]),
              sequence([v("--window"), v("4")]),
            ]),
          ) {
          let r : V = invoke(
            prop(prop(api_bindings, "dependency_4"), "spawnSync"),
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
            prop(r, "status"),
            v(2),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(r, "stdout"),
            v(""),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            prop(
              call(global_value("JSON"), "parse", [prop(r, "stderr")]),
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
        let invalid : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "spawnSync"),
          [
            prop(global_value("process"), "execPath"),
            args,
            obj([("encoding", v("utf8"))]),
          ],
        )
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
  obj([])
}
