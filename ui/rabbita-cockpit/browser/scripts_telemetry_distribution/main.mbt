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
  spread,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  type_name,
  throw_value,
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn distribution(text : V, arg_1 : V) -> V {
  let group_668 : V = arg_1
  let channel : V = prop(group_668, "channel")
  let unit : V = prop(group_668, "unit")
  let edges : V = prop(group_668, "edges")
  let window : V = default_value(prop(group_668, "window"), () => absent)
  invoke(prop(prop(api_bindings, "dependency_3"), "label"), [
    channel,
    v("channel"),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_3"), "label"), [unit, v("unit")])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "validateEdges"), [edges])
  |> ignore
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
          invoke(prop(prop(api_bindings, "dependency_3"), "time"), [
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
    prop(prop(api_bindings, "dependency_3"), "parseRecording"),
    [text],
  )
  let selected_channel : V = call(prop(recording, "channels"), "indexOf", [
    channel,
  ])
  if truthy(v(@host.before(selected_channel, v(0)))) {
    return throw_value(
      make(global_value("Error"), [v("unknown channel: " + string(channel))]),
    )
  }
  let rows : V = call(prop(recording, "rows"), "filter", [
    v((row : V) => {
      fallback(v(!truthy(bounds)), () => {
        then_value(
          v(
            @host.through(
              lookup(bounds, v(0)),
              invoke(global_value("BigInt"), [prop(row, "timestamp_ms")]),
            ),
          ),
          () => {
            v(
              @host.through(
                invoke(global_value("BigInt"), [prop(row, "timestamp_ms")]),
                lookup(bounds, v(1)),
              ),
            )
          },
        )
      })
    }),
  ])
  let summary : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "histogram"),
    [
      call(rows, "map", [
        v((row : V) => lookup(prop(row, "values"), selected_channel)),
      ]),
      edges,
    ],
  )
  return merge([
    obj([
      ("format", v("moonrobo.telemetry-distribution.v1")),
      (
        "interpretation",
        v(
          "sample-count distribution; not duration, probability of safety, or physical proof",
        ),
      ),
      (
        "source_sha256",
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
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
      ("unit", unit),
      (
        "window",
        coalesce(
          optional_method(bounds, "map", [
            v((v_value : V) => call(v_value, "toString", [])),
          ]),
          () => absent,
        ),
      ),
      ("total_source_samples", prop(prop(recording, "rows"), "length")),
      ("sample_count", prop(rows, "length")),
      ("bin_rule", v("[lower,upper), final bin includes upper")),
      (
        "quantile_method",
        v(
          "nearest-rank: max(1, ceil(percentile/100 * n)); includes out-of-bin samples",
        ),
      ),
    ]),
    summary,
    obj([("channels", prop(recording, "channels")), ("samples", rows)]),
  ])
}

///|
fn to_csv(report : V) -> V {
  return @host.add_sample(
    call(
      sequence(
        spread([
          sequence([
            call(
              sequence(
                spread([
                  sequence([v("timestamp_ms")]),
                  v(
                    call(global_value("Array"), "from", [
                      prop(report, "channels"),
                    ]),
                  ),
                ]).cast(),
              ),
              "join",
              [v(",")],
            ),
          ]),
          v(
            call(global_value("Array"), "from", [
              call(prop(report, "samples"), "map", [
                v((row : V) => {
                  call(
                    sequence(
                      spread([
                        sequence([prop(row, "timestamp_ms")]),
                        v(
                          call(global_value("Array"), "from", [
                            prop(row, "values"),
                          ]),
                        ),
                      ]).cast(),
                    ),
                    "join",
                    [v(",")],
                  )
                }),
              ]),
            ]),
          ),
        ]).cast(),
      ),
      "join",
      [v("\n")],
    ),
    v("\n"),
  )
}

///|
let escape_xml : Ref[V] = Ref(undef())

///|
fn to_svg(report : V) -> V {
  let bars : V = sequence(
    spread([
      sequence([
        obj([
          (
            "name",
            v("< " + string(prop(lookup(prop(report, "bins"), v(0)), "lower"))),
          ),
          ("count", prop(report, "underflow")),
        ]),
      ]),
      v(
        call(global_value("Array"), "from", [
          call(prop(report, "bins"), "map", [
            v((bin : V) => {
              obj([
                (
                  "name",
                  v(
                    "[" +
                    string(prop(bin, "lower")) +
                    ", " +
                    string(prop(bin, "upper")) +
                    string(
                      if truthy(prop(bin, "upper_inclusive")) {
                        v("]")
                      } else {
                        v(")")
                      },
                    ),
                  ),
                ),
                ("count", prop(bin, "count")),
              ])
            }),
          ]),
        ]),
      ),
      sequence([
        obj([
          (
            "name",
            v(
              "> " +
              string(
                prop(
                  call(prop(report, "bins"), "at", [v(-number(v(1)))]),
                  "upper",
                ),
              ),
            ),
          ),
          ("count", prop(report, "overflow")),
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
          call(bars, "map", [v((bin : V) => prop(bin, "count"))]),
        ]),
      ),
    ]).cast(),
  )
  let height : V = @host.add_sample(
    v(150),
    @host.multiply_sample(prop(bars, "length"), v(32)),
  )
  return v(
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 1100 " +
    string(height) +
    "\" role=\"img\" aria-labelledby=\"title desc\">\n<title id=\"title\">" +
    string(invoke(escape_xml.val, [prop(report, "channel")])) +
    " recorded sample distribution</title>\n<desc id=\"desc\">Explicit value bins. Bar width represents sample count, not elapsed time. Underflow and overflow included. No physical safety inference.</desc>\n<rect width=\"1100\" height=\"" +
    string(height) +
    "\" fill=\"white\"/>\n<g font-family=\"sans-serif\" fill=\"#182b49\">\n<text x=\"20\" y=\"30\" font-size=\"20\">" +
    string(invoke(escape_xml.val, [prop(report, "channel")])) +
    " (" +
    string(invoke(escape_xml.val, [prop(report, "unit")])) +
    ")</text>\n<text x=\"20\" y=\"57\">" +
    string(prop(report, "sample_count")) +
    " selected samples; " +
    string(prop(report, "total_source_samples")) +
    " source samples. Counts, not duration.</text>\n" +
    string(
      call(
        call(bars, "map", [
          v((bar : V, i : V) => {
            v(
              "<text x=\"20\" y=\"" +
              string(@host.add_sample(v(92), @host.multiply_sample(i, v(32)))) +
              "\" font-size=\"13\">" +
              string(invoke(escape_xml.val, [prop(bar, "name")])) +
              "</text><rect x=\"400\" y=\"" +
              string(@host.add_sample(v(76), @host.multiply_sample(i, v(32)))) +
              "\" width=\"" +
              string(
                @host.multiply_sample(
                  v(number(prop(bar, "count")) / number(maximum)),
                  v(600),
                ),
              ) +
              "\" height=\"22\" fill=\"#386bc0\"/><text x=\"1020\" y=\"" +
              string(@host.add_sample(v(92), @host.multiply_sample(i, v(32)))) +
              "\">" +
              string(prop(bar, "count")) +
              "</text>",
            )
          }),
        ]),
        "join",
        [v("\n")],
      ),
    ) +
    "\n<text x=\"20\" y=\"" +
    string(@host.subtract_sample(height, v(18))) +
    "\" font-size=\"12\">Offline observations only. Quantiles and exact source mapping are in the JSON report.</text>\n</g></svg>\n",
  )
}

///|
let usage : Ref[V] = Ref(undef())

///|
fn main_value(args : V) -> V {
  if truthy(
      then_value(v(same(prop(args, "length"), v(1))), () => {
        v(same(lookup(args, v(0)), v("--help")))
      }),
    ) {
    return @host.add_sample(usage.val, v("\n"))
  }
  if truthy(
      fallback(v(!truthy(prop(args, "length"))), () => {
        call(lookup(args, v(0)), "startsWith", [v("--")])
      }),
    ) {
    return throw_value(make(global_value("Error"), [usage.val]))
  }
  let group_4729 : V = args
  let input : V = opt(group_4729, "0")
  let rest : V = call(group_4729, "slice", [v(1)])
  let options : V = obj([])
  let seen : V = make(global_value("Set"), [])
  let mut format : V = v("json")
  let mut i = v(0)
  while number(i) < @host.scalar(rest, "length") {
    let key : V = lookup(rest, i)
    i = @host.combine(i, v(1))
    if truthy(
        fallback(
          v(
            !truthy(
              call(
                sequence([
                  v("--channel"),
                  v("--unit"),
                  v("--edges"),
                  v("--states"),
                  v("--max-gap-ms"),
                  v("--window"),
                  v("--format"),
                  v("--group-by"),
                  v("--groups"),
                  v("--select-group"),
                ]),
                "includes",
                [key],
              ),
            ),
          ),
          () => call(seen, "has", [key]),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v("unknown or repeated option: " + string(key)),
        ]),
      )
    }
    call(seen, "add", [key]) |> ignore
    let value : V = lookup(
      rest,
      {
        let old_index = i
        i = @host.combine(i, v(1))
        old_index
      },
    )
    if truthy(v(same(value, undef()))) {
      return throw_value(
        make(global_value("Error"), [v("missing value for " + string(key))]),
      )
    }
    if truthy(v(same(key, v("--format")))) {
      ({
        format = value
        format
      })
      |> ignore
    } else if truthy(v(same(key, v("--edges")))) {
      put(
        options,
        "edges",
        call(call(value, "split", [v(",")]), "map", [
          v((v_value : V) => {
            invoke(prop(prop(api_bindings, "dependency_3"), "numeric"), [
              call(v_value, "trim", []),
              v("edges"),
            ])
          }),
        ]),
      )
      |> ignore
    } else if truthy(
        fallback(v(same(key, v("--states"))), () => v(same(key, v("--groups")))),
      ) {
      put(
        options,
        string(
          if truthy(v(same(key, v("--states")))) {
            v("states")
          } else {
            v("groups")
          },
        ),
        call(call(value, "split", [v(",")]), "map", [
          v((entry : V) => {
            let equals : V = call(entry, "indexOf", [v("=")])
            if truthy(v(@host.before(equals, v(1)))) {
              return throw_value(
                make(global_value("Error"), [
                  v(
                    string(call(key, "slice", [v(2)])) +
                    ": expected CODE=LABEL,...",
                  ),
                ]),
              )
            }
            return obj([
              (
                "value",
                invoke(prop(prop(api_bindings, "dependency_3"), "numeric"), [
                  call(call(entry, "slice", [v(0), equals]), "trim", []),
                  v(string(call(key, "slice", [v(2)])) + " code"),
                ]),
              ),
              (
                "label",
                call(
                  call(entry, "slice", [@host.add_sample(equals, v(1))]),
                  "trim",
                  [],
                ),
              ),
            ])
          }),
        ]),
      )
      |> ignore
    } else if truthy(v(same(key, v("--max-gap-ms")))) {
      put(options, "maxGapMs", value) |> ignore
    } else if truthy(v(same(key, v("--group-by")))) {
      put(options, "groupBy", value) |> ignore
    } else if truthy(v(same(key, v("--select-group")))) {
      put(options, "selectGroup", value) |> ignore
    } else if truthy(v(same(key, v("--window")))) {
      put(
        options,
        "window",
        sequence([
          value,
          lookup(
            rest,
            {
              let old_index = i
              i = @host.combine(i, v(1))
              old_index
            },
          ),
        ]),
      )
      |> ignore
    } else {
      put(options, string(call(key, "slice", [v(2)])), value) |> ignore
    }
  }
  if truthy(
      v(
        !truthy(
          call(sequence([v("json"), v("svg"), v("csv")]), "includes", [format]),
        ),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [v("format must be json, svg or csv")]),
    )
  }
  let text : V = call(
    make(global_value("TextDecoder"), [
      v("utf-8"),
      obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
    ]),
    "decode",
    [invoke(prop(prop(api_bindings, "dependency_0"), "readFileSync"), [input])],
  )
  if truthy(
      fallback(
        fallback(call(seen, "has", [v("--group-by")]), () => {
          call(seen, "has", [v("--groups")])
        }),
        () => call(seen, "has", [v("--select-group")]),
      ),
    ) {
    if truthy(
        fallback(call(seen, "has", [v("--states")]), () => {
          call(seen, "has", [v("--max-gap-ms")])
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v("group comparison does not accept state-duration options"),
        ]),
      )
    }
    if truthy(
        then_value(v(!same(format, v("csv"))), () => {
          call(seen, "has", [v("--select-group")])
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v("select-group requires format csv; JSON and SVG compare all groups"),
        ]),
      )
    }
    if truthy(
        then_value(v(same(format, v("csv"))), () => {
          v(!truthy(call(seen, "has", [v("--select-group")])))
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v("group CSV requires explicit select-group code or undeclared"),
        ]),
      )
    }
    let report : V = invoke(
      prop(prop(api_bindings, "dependency_6"), "conditionedDistribution"),
      [text, options],
    )
    return if truthy(v(same(format, v("svg")))) {
      invoke(prop(prop(api_bindings, "dependency_6"), "conditionedSvg"), [
        report,
      ])
    } else if truthy(v(same(format, v("csv")))) {
      invoke(prop(prop(api_bindings, "dependency_6"), "selectedGroupCsv"), [
        report,
        prop(options, "selectGroup"),
      ])
    } else {
      @host.add_sample(
        call(global_value("JSON"), "stringify", [report, absent, v(2)]),
        v("\n"),
      )
    }
  }
  if truthy(
      fallback(call(seen, "has", [v("--states")]), () => {
        call(seen, "has", [v("--max-gap-ms")])
      }),
    ) {
    if truthy(
        fallback(call(seen, "has", [v("--edges")]), () => {
          call(seen, "has", [v("--unit")])
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v(
            "states mode does not accept edges or unit; labels are caller-declared states",
          ),
        ]),
      )
    }
    let report : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "stateDuration"),
      [text, options],
    )
    return if truthy(v(same(format, v("svg")))) {
      invoke(prop(prop(api_bindings, "dependency_4"), "stateDurationSvg"), [
        report,
      ])
    } else if truthy(v(same(format, v("csv")))) {
      invoke(prop(prop(api_bindings, "dependency_4"), "stateRunsCsv"), [report])
    } else {
      @host.add_sample(
        call(global_value("JSON"), "stringify", [report, absent, v(2)]),
        v("\n"),
      )
    }
  }
  let report : V = distribution(text, options)
  if truthy(
      then_value(v(same(format, v("csv"))), () => {
        v(!truthy(prop(report, "sample_count")))
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("empty window: no reusable CSV samples; inspect JSON or SVG instead"),
      ]),
    )
  }
  return if truthy(v(same(format, v("svg")))) {
    to_svg(report)
  } else if truthy(v(same(format, v("csv")))) {
    to_csv(report)
  } else {
    @host.add_sample(
      call(global_value("JSON"), "stringify", [report, absent, v(2)]),
      v("\n"),
    )
  }
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  escape_xml.val = v((value : V) => {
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
  usage.val = call(
    sequence([
      v(
        "node scripts/telemetry-distribution.mjs INPUT.csv --channel NAME --unit UNIT --edges E0,E1,... [--window START_MS END_MS] [--format json|svg|csv]",
      ),
      v(
        "  Add --group-by CHANNEL --groups CODE=LABEL,... to compare a measured channel by recorded code; group CSV also requires --select-group CODE|undeclared.",
      ),
      v(
        "  Or replace --unit/--edges with --states CODE=LABEL,... --max-gap-ms MS for recorded-state duration modeling (cannot combine with group comparison).",
      ),
    ]),
    "join",
    [v("\n")],
  )
  if truthy(
      then_value(lookup(prop(global_value("process"), "argv"), v(1)), () => {
        v(
          same(
            prop(prop(api_bindings, "meta"), "url"),
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_2"), "pathToFileURL"),
                [lookup(prop(global_value("process"), "argv"), v(1))],
              ),
              "href",
            ),
          ),
        )
      }),
    ) {
    let attempted = wrap_exception(() => {
      call(prop(global_value("process"), "stdout"), "write", [
        main_value(call(prop(global_value("process"), "argv"), "slice", [v(2)])),
      ])
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        call(prop(global_value("process"), "stderr"), "write", [
          @host.add_sample(
            call(global_value("JSON"), "stringify", [
              obj([("error", prop(error_value, "message"))]),
            ]),
            v("\n"),
          ),
        ])
        |> ignore
        put(global_value("process"), "exitCode", v(2)) |> ignore
      }
    }
  }
  obj([
    (
      "parseRecording",
      prop(prop(api_bindings, "dependency_7"), "parseRecording"),
    ),
    ("distribution", v(distribution)),
    ("toCsv", v(to_csv)),
    ("toSvg", v(to_svg)),
    ("main", v(main_value)),
  ])
}
