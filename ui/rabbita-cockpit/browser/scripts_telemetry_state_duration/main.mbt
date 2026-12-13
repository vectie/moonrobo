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
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  type_name,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let max : Ref[V] = Ref(undef())

///|
let min : Ref[V] = Ref(undef())

///|
let anchor : Ref[V] = Ref(undef())

///|
fn state_duration(text : V, arg_1 : V) -> V {
  let group_435 : V = arg_1
  let channel : V = prop(group_435, "channel")
  let states : V = prop(group_435, "states")
  let max_gap_ms : V = prop(group_435, "maxGapMs")
  let window : V = default_value(prop(group_435, "window"), () => absent)
  invoke(prop(prop(api_bindings, "dependency_1"), "label"), [
    channel,
    v("channel"),
  ])
  |> ignore
  if truthy(
      fallback(
        fallback(v(!truthy(call(global_value("Array"), "isArray", [states]))), () => {
          v(@host.before(prop(states, "length"), v(1)))
        }),
        () => v(@host.before(v(64), prop(states, "length"))),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("states: declare 1 to 64 numeric codes with labels"),
      ]),
    )
  }
  let by_value : V = make(global_value("Map"), [])
  let summaries : V = call(states, "map", [
    v((state : V) => {
      if truthy(
          fallback(
            fallback(v(!truthy(state)), () => {
              v(!same(v(type_name(prop(state, "value"))), v("number")))
            }),
            () => {
              v(
                !truthy(
                  call(global_value("Number"), "isFinite", [
                    prop(state, "value"),
                  ]),
                ),
              )
            },
          ),
        ) {
        return throw_value(
          make(global_value("Error"), [v("state code: expected finite number")]),
        )
      }
      invoke(prop(prop(api_bindings, "dependency_1"), "label"), [
        prop(state, "label"),
        v("state label"),
      ])
      |> ignore
      if truthy(call(by_value, "has", [prop(state, "value")])) {
        return throw_value(
          make(global_value("Error"), [v("states: duplicate numeric code")]),
        )
      }
      if truthy(
          call(
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(by_value, "values", []),
                  ]),
                ),
              ]).cast(),
            ),
            "some",
            [v((s : V) => v(same(prop(s, "label"), prop(state, "label"))))],
          ),
        ) {
        return throw_value(
          make(global_value("Error"), [v("states: duplicate label")]),
        )
      }
      let summary : V = obj([
        ("value", prop(state, "value")),
        ("label", prop(state, "label")),
        ("observation_count", v(0)),
        ("modeled_duration_ms", v("0")),
      ])
      call(by_value, "set", [prop(state, "value"), summary]) |> ignore
      return summary
    }),
  ])
  if truthy(v(!same(v(type_name(max_gap_ms)), v("string")))) {
    return throw_value(
      make(global_value("Error"), [
        v("max-gap-ms: required positive Int64 decimal string"),
      ]),
    )
  }
  let gap_limit : V = invoke(prop(prop(api_bindings, "dependency_1"), "time"), [
    max_gap_ms,
    v("max-gap-ms"),
  ])
  if truthy(v(same(gap_limit, v(0L)))) {
    return throw_value(
      make(global_value("Error"), [v("max-gap-ms: must be positive")]),
    )
  }
  let mut bounds : V = absent
  if truthy(v(!same(window, absent))) {
    if truthy(
        fallback(
          fallback(
            v(!truthy(call(global_value("Array"), "isArray", [window]))),
            () => v(!same(prop(window, "length"), v(2))),
          ),
          () => {
            call(window, "some", [
              v((v_value : V) => v(!same(v(type_name(v_value)), v("string")))),
            ])
          },
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v("window: expected two decimal-string millisecond bounds"),
        ]),
      )
    }
    ({
      bounds = call(window, "map", [
        v((v_value : V) => {
          invoke(prop(prop(api_bindings, "dependency_1"), "time"), [
            v_value,
            v("window"),
          ])
        }),
      ])
      bounds
    })
    |> ignore
    if truthy(v(@host.before(lookup(bounds, v(1)), lookup(bounds, v(0))))) {
      return throw_value(
        make(global_value("Error"), [v("window: start exceeds end")]),
      )
    }
  }
  let recording : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "parseRecording"),
    [text],
  )
  let column : V = call(prop(recording, "channels"), "indexOf", [channel])
  if truthy(v(@host.before(column, v(0)))) {
    return throw_value(
      make(global_value("Error"), [v("unknown channel: " + string(channel))]),
    )
  }
  let first : V = invoke(global_value("BigInt"), [
    prop(lookup(prop(recording, "rows"), v(0)), "timestamp_ms"),
  ])
  let last : V = invoke(global_value("BigInt"), [
    prop(
      call(prop(recording, "rows"), "at", [v(-number(v(1)))]),
      "timestamp_ms",
    ),
  ])
  let group_2130 : V = coalesce(bounds, () => sequence([first, last]))
  let start : V = opt(group_2130, "0")
  let end : V = opt(group_2130, "1")
  let selected : V = call(prop(recording, "rows"), "filter", [
    v((row : V) => {
      then_value(
        v(
          @host.through(
            start,
            invoke(global_value("BigInt"), [prop(row, "timestamp_ms")]),
          ),
        ),
        () => {
          v(
            @host.through(
              invoke(global_value("BigInt"), [prop(row, "timestamp_ms")]),
              end,
            ),
          )
        },
      )
    }),
  ])
  let mut unknown_observations : V = v(0)
  for row in entries(selected) {
    let state : V = call(by_value, "get", [lookup(prop(row, "values"), column)])
    if truthy(state) {
      ({
        let prior = prop(state, "observation_count")
        put(
          state,
          "observation_count",
          @host.add_sample(prop(state, "observation_count"), v(1)),
        )
        |> ignore
        prior
      })
      |> ignore
    } else {
      ({
        let prior = unknown_observations
        ({
          unknown_observations = @host.add_sample(unknown_observations, v(1))
          unknown_observations
        })
        |> ignore
        prior
      })
      |> ignore
    }
  }
  let intervals : V = sequence([])
  let runs : V = sequence([])
  let changes : V = sequence([])
  let mut modeled : V = v(0L)
  let mut unknown : V = v(0L)
  let mut excluded : V = v(0L)
  for i = v(0)
      truthy(
       v(
         @host.before(
           @host.add_sample(i, v(1)),
           prop(prop(recording, "rows"), "length"),
         ),
       ),
     )
      i = v(number(i) + 1.0) {
    let left : V = lookup(prop(recording, "rows"), i)
    let right : V = lookup(prop(recording, "rows"), @host.add_sample(i, v(1)))
    let t0 : V = invoke(global_value("BigInt"), [prop(left, "timestamp_ms")])
    let t1 : V = invoke(global_value("BigInt"), [prop(right, "timestamp_ms")])
    let gap : V = @host.subtract_sample(t1, t0)
    let value : V = lookup(prop(left, "values"), column)
    let next_value : V = lookup(prop(right, "values"), column)
    let state : V = call(by_value, "get", [value])
    let next_state : V = call(by_value, "get", [next_value])
    if truthy(
        then_value(
          then_value(v(!same(value, next_value)), () => {
            v(@host.through(start, t1))
          }),
          () => v(@host.through(t1, end)),
        ),
      ) {
      call(changes, "push", [
        obj([
          ("observed_at_ms", prop(right, "timestamp_ms")),
          (
            "previous",
            merge([
              obj([]),
              invoke(anchor.val, [left]),
              obj([
                ("value", value),
                ("state_label", coalesce(opt(state, "label"), () => absent)),
              ]),
            ]),
          ),
          (
            "current",
            merge([
              obj([]),
              invoke(anchor.val, [right]),
              obj([
                ("value", next_value),
                (
                  "state_label",
                  coalesce(opt(next_state, "label"), () => absent),
                ),
              ]),
            ]),
          ),
          (
            "kind",
            if truthy(then_value(state, () => next_state)) {
              v("declared-state-change")
            } else {
              v("unknown-code-boundary")
            },
          ),
          (
            "continuity",
            if truthy(v(@host.before(gap_limit, gap))) {
              v("gap-excluded")
            } else {
              v("within-gap-limit")
            },
          ),
          ("adjacent_sample_gap_ms", call(gap, "toString", [])),
        ]),
      ])
      |> ignore
    }
    let a : V = invoke(max.val, [t0, start])
    let b : V = invoke(min.val, [t1, end])
    if truthy(v(@host.through(b, a))) {
      continue
    }
    let duration : V = @host.subtract_sample(b, a)
    let kind : V = if truthy(v(@host.before(gap_limit, gap))) {
      v("excluded-recording-gap")
    } else if truthy(state) {
      v("modeled-state")
    } else {
      v("unknown-code")
    }
    let interval : V = obj([
      ("interval_index", prop(intervals, "length")),
      ("kind", kind),
      ("start_ms", call(a, "toString", [])),
      ("end_ms", call(b, "toString", [])),
      ("duration_ms", call(duration, "toString", [])),
      ("left", invoke(anchor.val, [left])),
      ("right", invoke(anchor.val, [right])),
      ("adjacent_sample_gap_ms", call(gap, "toString", [])),
      ("recorded_value", value),
      ("state_label", coalesce(opt(state, "label"), () => absent)),
    ])
    call(intervals, "push", [interval]) |> ignore
    if truthy(v(same(kind, v("excluded-recording-gap")))) {
      ({
        excluded = @host.add_sample(excluded, duration)
        excluded
      })
      |> ignore
    } else if truthy(v(same(kind, v("unknown-code")))) {
      ({
        unknown = @host.add_sample(unknown, duration)
        unknown
      })
      |> ignore
    } else {
      ({
        modeled = @host.add_sample(modeled, duration)
        modeled
      })
      |> ignore
      put(
        state,
        "modeled_duration_ms",
        call(
          @host.add_sample(
            invoke(global_value("BigInt"), [prop(state, "modeled_duration_ms")]),
            duration,
          ),
          "toString",
          [],
        ),
      )
      |> ignore
      let previous : V = call(runs, "at", [v(-number(v(1)))])
      if truthy(
          then_value(
            then_value(
              then_value(previous, () => {
                v(same(prop(previous, "state_value"), value))
              }),
              () => {
                v(same(prop(previous, "end_ms"), prop(interval, "start_ms")))
              },
            ),
            () => {
              v(
                same(
                  prop(previous, "last_interval_index"),
                  @host.subtract_sample(prop(interval, "interval_index"), v(1)),
                ),
              )
            },
          ),
        ) {
        put(previous, "end_ms", prop(interval, "end_ms")) |> ignore
        put(
          previous,
          "duration_ms",
          call(
            @host.add_sample(
              invoke(global_value("BigInt"), [prop(previous, "duration_ms")]),
              duration,
            ),
            "toString",
            [],
          ),
        )
        |> ignore
        put(previous, "last_interval_index", prop(interval, "interval_index"))
        |> ignore
        put(previous, "right", prop(interval, "right")) |> ignore
      } else {
        call(runs, "push", [
          obj([
            ("run_index", prop(runs, "length")),
            ("state_value", value),
            ("state_label", prop(state, "label")),
            ("start_ms", prop(interval, "start_ms")),
            ("end_ms", prop(interval, "end_ms")),
            ("duration_ms", prop(interval, "duration_ms")),
            ("first_interval_index", prop(interval, "interval_index")),
            ("last_interval_index", prop(interval, "interval_index")),
            ("left", prop(interval, "left")),
            ("right", prop(interval, "right")),
          ]),
        ])
        |> ignore
      }
    }
  }
  let covered : V = @host.add_sample(
    @host.add_sample(modeled, unknown),
    excluded,
  )
  return obj([
    ("format", v("moonrobo.telemetry-state-duration.v1")),
    (
      "interpretation",
      v(
        "recorded codes plus caller-declared bounded left-hold duration model; not physical state, readiness, or safety proof",
      ),
    ),
    (
      "source_sha256",
      call(
        call(
          invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [text],
        ),
        "digest",
        [v("hex")],
      ),
    ),
    ("timebase", v("milliseconds-as-recorded")),
    ("channel", channel),
    (
      "window",
      coalesce(
        optional_method(bounds, "map", [
          v((v_value : V) => call(v_value, "toString", [])),
        ]),
        () => absent,
      ),
    ),
    (
      "source_span_ms",
      sequence([call(first, "toString", []), call(last, "toString", [])]),
    ),
    ("max_gap_ms", call(gap_limit, "toString", [])),
    (
      "model",
      obj([
        ("version", v("bounded-left-hold-v1")),
        (
          "interval_rule",
          v(
            "[left timestamp,right timestamp); clip to window; never extend before first or beyond last sample",
          ),
        ),
        (
          "gap_rule",
          v(
            "exclude the entire adjacent interval when original gap > max_gap_ms, even if clipped shorter",
          ),
        ),
        (
          "unknown_rule",
          v(
            "undeclared left code excludes state duration; over-limit gap takes precedence",
          ),
        ),
        (
          "observation_window",
          v(
            "inclusive endpoints; predecessor outside window may appear in a change observation or interval anchor",
          ),
        ),
        (
          "change_rule",
          v(
            "different adjacent recorded codes, reported at right observation; physical change time is unknown",
          ),
        ),
      ]),
    ),
    ("total_source_samples", prop(prop(recording, "rows"), "length")),
    ("observation_count", prop(selected, "length")),
    ("unknown_observation_count", unknown_observations),
    (
      "coverage",
      obj([
        ("in_recording_span_ms", call(covered, "toString", [])),
        ("modeled_duration_ms", call(modeled, "toString", [])),
        ("unknown_code_duration_ms", call(unknown, "toString", [])),
        ("excluded_gap_duration_ms", call(excluded, "toString", [])),
        (
          "outside_recording_span_ms",
          call(
            @host.subtract_sample(@host.subtract_sample(end, start), covered),
            "toString",
            [],
          ),
        ),
      ]),
    ),
    (
      "states",
      call(summaries, "map", [
        v((s : V) => {
          merge([
            obj([]),
            s,
            obj([
              (
                "fraction_of_modeled_duration",
                if truthy(modeled) {
                  v(
                    number(
                      invoke(global_value("Number"), [
                        invoke(global_value("BigInt"), [
                          prop(s, "modeled_duration_ms"),
                        ]),
                      ]),
                    ) /
                    number(invoke(global_value("Number"), [modeled])),
                  )
                } else {
                  absent
                },
              ),
            ]),
          ])
        }),
      ]),
    ),
    ("changes", changes),
    ("intervals", intervals),
    ("state_runs", runs),
    ("channels", prop(recording, "channels")),
    ("samples", selected),
  ])
}

///|
let csv_cell : Ref[V] = Ref(undef())

///|
fn state_runs_csv(report : V) -> V {
  let header : V = sequence([
    v("run_index"),
    v("state_value"),
    v("state_label"),
    v("start_ms"),
    v("end_ms"),
    v("duration_ms"),
    v("first_interval_index"),
    v("last_interval_index"),
    v("left_sample_index"),
    v("left_source_line"),
    v("left_timestamp_ms"),
    v("right_sample_index"),
    v("right_source_line"),
    v("right_timestamp_ms"),
    v("source_sha256"),
    v("max_gap_ms"),
    v("duration_model"),
  ])
  let rows : V = call(prop(report, "state_runs"), "map", [
    v((run : V) => {
      sequence([
        prop(run, "run_index"),
        prop(run, "state_value"),
        prop(run, "state_label"),
        prop(run, "start_ms"),
        prop(run, "end_ms"),
        prop(run, "duration_ms"),
        prop(run, "first_interval_index"),
        prop(run, "last_interval_index"),
        prop(prop(run, "left"), "sample_index"),
        prop(prop(run, "left"), "source_line"),
        prop(prop(run, "left"), "timestamp_ms"),
        prop(prop(run, "right"), "sample_index"),
        prop(prop(run, "right"), "source_line"),
        prop(prop(run, "right"), "timestamp_ms"),
        prop(report, "source_sha256"),
        prop(report, "max_gap_ms"),
        prop(prop(report, "model"), "version"),
      ])
    }),
  ])
  return @host.add_sample(
    call(
      call(
        sequence(
          spread([
            sequence([header]),
            v(call(global_value("Array"), "from", [rows])),
          ]).cast(),
        ),
        "map",
        [
          v((row : V) => {
            call(call(row, "map", [csv_cell.val]), "join", [v(",")])
          }),
        ],
      ),
      "join",
      [v("\n")],
    ),
    v("\n"),
  )
}

///|
let xml : Ref[V] = Ref(undef())

///|
fn state_duration_svg(report : V) -> V {
  let bars : V = sequence(
    spread([
      v(
        call(global_value("Array"), "from", [
          call(prop(report, "states"), "map", [
            v((s : V) => {
              obj([
                (
                  "label",
                  v(
                    string(prop(s, "label")) +
                    " (" +
                    string(prop(s, "value")) +
                    ")",
                  ),
                ),
                ("duration", prop(s, "modeled_duration_ms")),
                ("color", v("#386bc0")),
              ])
            }),
          ]),
        ]),
      ),
      sequence([
        obj([
          ("label", v("Unknown recorded codes")),
          (
            "duration",
            prop(prop(report, "coverage"), "unknown_code_duration_ms"),
          ),
          ("color", v("#936900")),
        ]),
      ]),
      sequence([
        obj([
          ("label", v("Excluded recording gaps")),
          (
            "duration",
            prop(prop(report, "coverage"), "excluded_gap_duration_ms"),
          ),
          ("color", v("#777777")),
        ]),
      ]),
    ]).cast(),
  )
  let maximum : V = call(
    global_value("Math"),
    "max",
    spread([
      sequence([v(1)]),
      v(
        call(global_value("Array"), "from", [
          call(bars, "map", [
            v((b : V) => invoke(global_value("Number"), [prop(b, "duration")])),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let height : V = @host.add_sample(
    v(200),
    @host.multiply_sample(prop(bars, "length"), v(34)),
  )
  return v(
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 1200 " +
    string(height) +
    "\" role=\"img\" aria-labelledby=\"title desc\">\n<title id=\"title\">" +
    string(invoke(xml.val, [prop(report, "channel")])) +
    " modeled recorded-state duration</title>\n<desc id=\"desc\">Bounded left-hold model in recorded milliseconds. Unknown codes and entire over-limit gaps excluded from state durations. No duration beyond the last sample. No physical readiness inference.</desc>\n<rect width=\"1200\" height=\"" +
    string(height) +
    "\" fill=\"white\"/>\n<g font-family=\"sans-serif\" fill=\"#182b49\">\n<text x=\"20\" y=\"30\" font-size=\"20\">" +
    string(invoke(xml.val, [prop(report, "channel")])) +
    ": modeled duration, not observed physical dwell</text>\n<text x=\"20\" y=\"56\">" +
    string(prop(report, "observation_count")) +
    " observations; " +
    string(prop(prop(report, "changes"), "length")) +
    " recorded value changes; max adjacent gap " +
    string(prop(report, "max_gap_ms")) +
    " ms</text>\n" +
    string(
      call(
        call(bars, "map", [
          v((bar : V, i : V) => {
            v(
              "<text x=\"20\" y=\"" +
              string(@host.add_sample(v(92), @host.multiply_sample(i, v(34)))) +
              "\" font-size=\"13\">" +
              string(invoke(xml.val, [prop(bar, "label")])) +
              "</text><rect x=\"350\" y=\"" +
              string(@host.add_sample(v(76), @host.multiply_sample(i, v(34)))) +
              "\" width=\"" +
              string(
                @host.multiply_sample(
                  v(
                    number(
                      invoke(global_value("Number"), [prop(bar, "duration")]),
                    ) /
                    number(maximum),
                  ),
                  v(560),
                ),
              ) +
              "\" height=\"22\" fill=\"" +
              string(prop(bar, "color")) +
              "\"/><text x=\"930\" y=\"" +
              string(@host.add_sample(v(92), @host.multiply_sample(i, v(34)))) +
              "\">" +
              string(prop(bar, "duration")) +
              " ms</text>",
            )
          }),
        ]),
        "join",
        [v("\n")],
      ),
    ) +
    "\n<text x=\"20\" y=\"" +
    string(@host.subtract_sample(height, v(60))) +
    "\">Outside recorded span: " +
    string(prop(prop(report, "coverage"), "outside_recording_span_ms")) +
    " ms. Final observation adds no duration.</text>\n<text x=\"20\" y=\"" +
    string(@host.subtract_sample(height, v(36))) +
    "\">Blue: declared-state model. Amber: unknown codes. Gray: excluded gaps. No state is inferred across either exclusion.</text>\n<text x=\"20\" y=\"" +
    string(@host.subtract_sample(height, v(12))) +
    "\">Keep JSON for exact source anchors, changes and interval coverage; CSV exports modeled state runs.</text>\n</g></svg>\n",
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  max.val = v((a : V, b : V) => {
    if truthy(v(@host.before(b, a))) {
      a
    } else {
      b
    }
  })
  min.val = v((a : V, b : V) => {
    if truthy(v(@host.before(a, b))) {
      a
    } else {
      b
    }
  })
  anchor.val = v((row : V) => {
    obj([
      ("sample_index", prop(row, "sample_index")),
      ("source_line", prop(row, "source_line")),
      ("timestamp_ms", prop(row, "timestamp_ms")),
    ])
  })
  csv_cell.val = v((value : V) => {
    let text : V = invoke(global_value("String"), [value])
    return if truthy(
        call(make(global_value("RegExp"), [v("[\",\\r\\n]"), v("")]), "test", [
          text,
        ]),
      ) {
      v("\"" + string(call(text, "replaceAll", [v("\""), v("\"\"")])) + "\"")
    } else {
      text
    }
  })
  xml.val = v((value : V) => {
    call(invoke(global_value("String"), [value]), "replace", [
      make(global_value("RegExp"), [v("[&<>\"']"), v("g")]),
      v((c : V) => {
        lookup(
          obj([
            ("&", v("&amp;")),
            ("<", v("&lt;")),
            (">", v("&gt;")),
            ("\"", v("&quot;")),
            ("'", v("&apos;")),
          ]),
          c,
        )
      }),
    ])
  })
  obj([
    ("stateDuration", v(state_duration)),
    ("stateRunsCsv", v(state_runs_csv)),
    ("stateDurationSvg", v(state_duration_svg)),
  ])
}
