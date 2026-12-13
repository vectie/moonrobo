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
let anchor : Ref[V] = Ref(undef())

///|
fn source_blocks(rows : V) -> V {
  let blocks : V = sequence([])
  for row in entries(rows) {
    let last : V = call(blocks, "at", [v(-number(v(1)))])
    if truthy(
        then_value(last, () => {
          v(
            same(
              prop(row, "sample_index"),
              @host.add_sample(prop(prop(last, "last"), "sample_index"), v(1)),
            ),
          )
        }),
      ) {
      put(last, "last", invoke(anchor.val, [row])) |> ignore
      ({
        let prior = prop(last, "sample_count")
        put(
          last,
          "sample_count",
          @host.add_sample(prop(last, "sample_count"), v(1)),
        )
        |> ignore
        prior
      })
      |> ignore
    } else {
      call(blocks, "push", [
        obj([
          ("first", invoke(anchor.val, [row])),
          ("last", invoke(anchor.val, [row])),
          ("sample_count", v(1)),
        ]),
      ])
      |> ignore
    }
  }
  return blocks
}

///|
fn conditioned_distribution(text : V, arg_1 : V) -> V {
  let group_874 : V = arg_1
  let channel : V = prop(group_874, "channel")
  let unit : V = prop(group_874, "unit")
  let edges : V = prop(group_874, "edges")
  let group_by : V = prop(group_874, "groupBy")
  let groups : V = prop(group_874, "groups")
  let window : V = default_value(prop(group_874, "window"), () => absent)
  invoke(prop(prop(api_bindings, "dependency_1"), "label"), [
    channel,
    v("channel"),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "label"), [unit, v("unit")])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "label"), [
    group_by,
    v("group-by"),
  ])
  |> ignore
  if truthy(v(same(channel, group_by))) {
    return throw_value(
      make(global_value("Error"), [
        v("group-by must differ from measured channel"),
      ]),
    )
  }
  invoke(prop(prop(api_bindings, "dependency_2"), "validateEdges"), [edges])
  |> ignore
  if truthy(
      fallback(
        fallback(v(!truthy(call(global_value("Array"), "isArray", [groups]))), () => {
          v(@host.before(prop(groups, "length"), v(1)))
        }),
        () => v(@host.before(v(64), prop(groups, "length"))),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("groups: declare 1 to 64 numeric codes with labels"),
      ]),
    )
  }
  let by_value : V = make(global_value("Map"), [])
  let labels : V = make(global_value("Set"), [])
  let buckets : V = call(groups, "map", [
    v((group : V) => {
      if truthy(
          fallback(
            fallback(v(!truthy(group)), () => {
              v(!same(v(type_name(prop(group, "value"))), v("number")))
            }),
            () => {
              v(
                !truthy(
                  call(global_value("Number"), "isFinite", [
                    prop(group, "value"),
                  ]),
                ),
              )
            },
          ),
        ) {
        return throw_value(
          make(global_value("Error"), [v("group code: expected finite number")]),
        )
      }
      invoke(prop(prop(api_bindings, "dependency_1"), "label"), [
        prop(group, "label"),
        v("group label"),
      ])
      |> ignore
      if truthy(call(by_value, "has", [prop(group, "value")])) {
        return throw_value(
          make(global_value("Error"), [v("groups: duplicate numeric code")]),
        )
      }
      if truthy(call(labels, "has", [prop(group, "label")])) {
        return throw_value(
          make(global_value("Error"), [v("groups: duplicate label")]),
        )
      }
      let bucket : V = obj([
        ("value", prop(group, "value")),
        ("label", prop(group, "label")),
        ("samples", sequence([])),
      ])
      call(by_value, "set", [prop(group, "value"), bucket]) |> ignore
      call(labels, "add", [prop(group, "label")]) |> ignore
      return bucket
    }),
  ])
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
  let code_column : V = call(prop(recording, "channels"), "indexOf", [group_by])
  if truthy(v(@host.before(column, v(0)))) {
    return throw_value(
      make(global_value("Error"), [v("unknown channel: " + string(channel))]),
    )
  }
  if truthy(v(@host.before(code_column, v(0)))) {
    return throw_value(
      make(global_value("Error"), [
        v("unknown group-by channel: " + string(group_by)),
      ]),
    )
  }
  let unknown : V = sequence([])
  let unknown_values : V = make(global_value("Map"), [])
  let mut selected_count : V = v(0)
  for row in entries(prop(recording, "rows")) {
    let timestamp : V = invoke(global_value("BigInt"), [
      prop(row, "timestamp_ms"),
    ])
    if truthy(
        then_value(bounds, () => {
          fallback(v(@host.before(timestamp, lookup(bounds, v(0)))), () => {
            v(@host.before(lookup(bounds, v(1)), timestamp))
          })
        }),
      ) {
      continue
    }
    ({
      let prior = selected_count
      ({
        selected_count = @host.add_sample(selected_count, v(1))
        selected_count
      })
      |> ignore
      prior
    })
    |> ignore
    let code : V = lookup(prop(row, "values"), code_column)
    let bucket : V = call(by_value, "get", [code])
    if truthy(bucket) {
      call(prop(bucket, "samples"), "push", [row]) |> ignore
    } else {
      call(unknown, "push", [row]) |> ignore
      call(unknown_values, "set", [
        code,
        @host.add_sample(
          coalesce(call(unknown_values, "get", [code]), () => v(0)),
          v(1),
        ),
      ])
      |> ignore
    }
  }
  let summarize : V = v((samples : V) => {
    merge([
      obj([
        ("sample_count", prop(samples, "length")),
        (
          "fraction_of_window_samples",
          if truthy(selected_count) {
            v(number(prop(samples, "length")) / number(selected_count))
          } else {
            absent
          },
        ),
      ]),
      invoke(prop(prop(api_bindings, "dependency_2"), "histogram"), [
        call(samples, "map", [
          v((row : V) => lookup(prop(row, "values"), column)),
        ]),
        edges,
      ]),
      obj([("source_blocks", source_blocks(samples)), ("samples", samples)]),
    ])
  })
  return obj([
    ("format", v("moonrobo.telemetry-conditioned-distribution.v1")),
    (
      "interpretation",
      v(
        "same-row recorded-code association; observation counts, not duration, causality, readiness or physical proof",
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
    ("unit", unit),
    ("group_by", group_by),
    (
      "grouping_rule",
      v(
        "exact binary64 code equality in the same original row; no hold, interpolation or alignment",
      ),
    ),
    ("bin_rule", v("[lower,upper), final bin includes upper")),
    (
      "quantile_method",
      v(
        "nearest-rank: max(1, ceil(percentile/100 * n)); within group, includes out-of-bin samples",
      ),
    ),
    (
      "fraction_rule",
      v(
        "bin fractions divide by all observations in that group, including tails; empty group fractions are null",
      ),
    ),
    (
      "source_block_rule",
      v(
        "consecutive original sample indices only; recording gaps may remain inside a block; no continuity claim",
      ),
    ),
    (
      "export_warning",
      v(
        "group filtering removes other observations; do not treat neighboring exported rows as continuous recording intervals",
      ),
    ),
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
      "source_span",
      sequence([
        prop(lookup(prop(recording, "rows"), v(0)), "timestamp_ms"),
        prop(
          call(prop(recording, "rows"), "at", [v(-number(v(1)))]),
          "timestamp_ms",
        ),
      ]),
    ),
    ("total_source_samples", prop(prop(recording, "rows"), "length")),
    ("sample_count", selected_count),
    ("channels", prop(recording, "channels")),
    (
      "groups",
      call(buckets, "map", [
        v((arg_0 : V) => {
          let group_4551 : V = arg_0
          let value : V = prop(group_4551, "value")
          let label : V = prop(group_4551, "label")
          let samples : V = prop(group_4551, "samples")
          merge([
            obj([("value", value), ("label", label)]),
            invoke(summarize, [samples]),
            obj([]),
          ])
        }),
      ]),
    ),
    (
      "undeclared",
      merge([
        obj([
          (
            "codes",
            call(
              sequence(
                spread([
                  v(call(global_value("Array"), "from", [unknown_values])),
                ]).cast(),
              ),
              "map",
              [
                v((arg_0 : V) => {
                  let group_4674 : V = arg_0
                  let value : V = opt(group_4674, "0")
                  let sample_count : V = opt(group_4674, "1")
                  obj([("value", value), ("sample_count", sample_count)])
                }),
              ],
            ),
          ),
        ]),
        invoke(summarize, [unknown]),
        obj([]),
      ]),
    ),
  ])
}

///|
fn selected_group_csv(report : V, selector : V) -> V {
  if truthy(v(!same(v(type_name(selector)), v("string")))) {
    return throw_value(
      make(global_value("Error"), [
        v("select-group: expected a declared numeric code or undeclared"),
      ]),
    )
  }
  let code : V = if truthy(v(same(selector, v("undeclared")))) {
    absent
  } else {
    invoke(prop(prop(api_bindings, "dependency_1"), "numeric"), [
      call(selector, "trim", []),
      v("select-group"),
    ])
  }
  let group : V = if truthy(v(same(code, absent))) {
    prop(report, "undeclared")
  } else {
    call(prop(report, "groups"), "find", [
      v((group : V) => v(same(prop(group, "value"), code))),
    ])
  }
  if truthy(v(!truthy(group))) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "select-group: code is not declared; use undeclared to inspect unassigned observations",
        ),
      ]),
    )
  }
  if truthy(v(!truthy(prop(group, "sample_count")))) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "selected group is empty: no reusable CSV samples; inspect JSON or SVG instead",
        ),
      ]),
    )
  }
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
              call(prop(group, "samples"), "map", [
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
fn conditioned_svg(report : V) -> V {
  let groups : V = sequence(
    spread([
      v(
        call(global_value("Array"), "from", [
          call(prop(report, "groups"), "map", [
            v((group : V) => {
              merge([
                obj([]),
                group,
                obj([
                  (
                    "name",
                    v(
                      string(prop(group, "value")) +
                      ": " +
                      string(prop(group, "label")),
                    ),
                  ),
                ]),
              ])
            }),
          ]),
        ]),
      ),
      sequence([
        merge([
          obj([]),
          prop(report, "undeclared"),
          obj([("name", v("Undeclared recorded codes"))]),
        ]),
      ]),
    ]).cast(),
  )
  let panel_height : V = @host.add_sample(
    v(86),
    @host.multiply_sample(
      @host.add_sample(
        prop(prop(lookup(prop(report, "groups"), v(0)), "bins"), "length"),
        v(2),
      ),
      v(27),
    ),
  )
  let height : V = @host.add_sample(
    v(140),
    @host.multiply_sample(prop(groups, "length"), panel_height),
  )
  return v(
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 1100 " +
    string(height) +
    "\" role=\"img\" aria-labelledby=\"title desc\">\n<title id=\"title\">" +
    string(invoke(escape_xml.val, [prop(report, "channel")])) +
    " observations grouped by " +
    string(invoke(escape_xml.val, [prop(report, "group_by")])) +
    "</title>\n<desc id=\"desc\">Each group uses the same bins and a zero to one hundred percent scale. Percentages divide by that group's observations, including tails. Recorded association is not duration or causality. No physical safety inference.</desc>\n<rect width=\"1100\" height=\"" +
    string(height) +
    "\" fill=\"white\"/>\n<g font-family=\"sans-serif\" fill=\"#182b49\">\n<text x=\"20\" y=\"30\" font-size=\"20\">" +
    string(invoke(escape_xml.val, [prop(report, "channel")])) +
    " (" +
    string(invoke(escape_xml.val, [prop(report, "unit")])) +
    ") by " +
    string(invoke(escape_xml.val, [prop(report, "group_by")])) +
    "</text>\n<text x=\"20\" y=\"55\">" +
    string(prop(report, "sample_count")) +
    " window observations; " +
    string(prop(report, "total_source_samples")) +
    " source observations. Counts, not duration.</text>\n" +
    string(
      call(
        call(groups, "map", [
          v((group : V, index : V) => {
            let top : V = @host.add_sample(
              v(90),
              @host.multiply_sample(index, panel_height),
            )
            let bars : V = sequence(
              spread([
                sequence([
                  obj([
                    (
                      "name",
                      v(
                        "< " +
                        string(prop(lookup(prop(group, "bins"), v(0)), "lower")),
                      ),
                    ),
                    ("count", prop(group, "underflow")),
                  ]),
                ]),
                v(
                  call(global_value("Array"), "from", [
                    call(prop(group, "bins"), "map", [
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
                            call(prop(group, "bins"), "at", [v(-number(v(1)))]),
                            "upper",
                          ),
                        ),
                      ),
                    ),
                    ("count", prop(group, "overflow")),
                  ]),
                ]),
              ]).cast(),
            )
            return v(
              "<text x=\"20\" y=\"" +
              string(top) +
              "\" font-size=\"17\">" +
              string(invoke(escape_xml.val, [prop(group, "name")])) +
              ": n=" +
              string(prop(group, "sample_count")) +
              "</text>\n<text x=\"20\" y=\"" +
              string(@host.add_sample(top, v(22))) +
              "\" font-size=\"12\">" +
              string(
                if truthy(prop(group, "sample_count")) {
                  v("Each bar: fraction of this group, 0–100% scale")
                } else {
                  v("No observations; fractions and quantiles unavailable")
                },
              ) +
              "</text>\n" +
              string(
                call(
                  call(bars, "map", [
                    v((bar : V, i : V) => {
                      v(
                        "<text x=\"20\" y=\"" +
                        string(
                          @host.add_sample(
                            @host.add_sample(top, v(48)),
                            @host.multiply_sample(i, v(27)),
                          ),
                        ) +
                        "\" font-size=\"13\">" +
                        string(invoke(escape_xml.val, [prop(bar, "name")])) +
                        "</text><rect x=\"390\" y=\"" +
                        string(
                          @host.add_sample(
                            @host.add_sample(top, v(32)),
                            @host.multiply_sample(i, v(27)),
                          ),
                        ) +
                        "\" width=\"" +
                        string(
                          if truthy(prop(group, "sample_count")) {
                            @host.multiply_sample(
                              v(
                                number(prop(bar, "count")) /
                                number(prop(group, "sample_count")),
                              ),
                              v(500),
                            )
                          } else {
                            v(0)
                          },
                        ) +
                        "\" height=\"19\" fill=\"" +
                        string(
                          if truthy(
                              v(
                                same(
                                  index,
                                  @host.subtract_sample(
                                    prop(groups, "length"),
                                    v(1),
                                  ),
                                ),
                              ),
                            ) {
                            v("#866632")
                          } else {
                            v("#386bc0")
                          },
                        ) +
                        "\"/><text x=\"910\" y=\"" +
                        string(
                          @host.add_sample(
                            @host.add_sample(top, v(48)),
                            @host.multiply_sample(i, v(27)),
                          ),
                        ) +
                        "\" font-size=\"13\">" +
                        string(prop(bar, "count")) +
                        " (" +
                        string(
                          if truthy(prop(group, "sample_count")) {
                            @host.add_sample(
                              call(
                                v(
                                  number(
                                    @host.multiply_sample(
                                      v(100),
                                      prop(bar, "count"),
                                    ),
                                  ) /
                                  number(prop(group, "sample_count")),
                                ),
                                "toFixed",
                                [v(1)],
                              ),
                              v("%"),
                            )
                          } else {
                            v("n/a")
                          },
                        ) +
                        ")</text>",
                      )
                    }),
                  ]),
                  "join",
                  [v("\n")],
                ),
              ),
            )
          }),
        ]),
        "join",
        [v("\n")],
      ),
    ) +
    "\n<text x=\"20\" y=\"" +
    string(@host.subtract_sample(height, v(18))) +
    "\" font-size=\"12\">Same-row association only. Original source anchors and full processing choices are in JSON.</text>\n</g></svg>\n",
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  anchor.val = v((row : V) => {
    obj([
      ("sample_index", prop(row, "sample_index")),
      ("source_line", prop(row, "source_line")),
      ("timestamp_ms", prop(row, "timestamp_ms")),
    ])
  })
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
  obj([
    ("conditionedDistribution", v(conditioned_distribution)),
    ("selectedGroupCsv", v(selected_group_csv)),
    ("conditionedSvg", v(conditioned_svg)),
  ])
}
