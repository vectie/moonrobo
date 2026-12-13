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
let k_max_time : Ref[V] = Ref(undef())

///|
let k_max_samples : Ref[V] = Ref(undef())

///|
let k_max_lag : Ref[V] = Ref(undef())

///|
fn label(value : V, field : V) -> V {
  if truthy(
      fallback(
        fallback(v(!same(v(type_name(value)), v("string"))), () => {
          v(!truthy(call(value, "trim", [])))
        }),
        () => {
          call(
            make(global_value("RegExp"), [v("[\\x00-\\x1f\\x7f]"), v("")]),
            "test",
            [value],
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(string(field) + ": expected printable nonblank label"),
      ]),
    )
  }
  undef()
}

///|
fn timestamp(value : V) -> V {
  if truthy(
      fallback(
        fallback(v(!same(v(type_name(value)), v("string"))), () => {
          v(
            !truthy(
              call(make(global_value("RegExp"), [v("^\\d+$"), v("")]), "test", [
                value,
              ]),
            ),
          )
        }),
        () => {
          v(
            @host.exceeds(
              k_max_time.val,
              invoke(global_value("BigInt"), [value]),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("window: expected nonnegative Int64 decimal strings"),
      ]),
    )
  }
  return invoke(global_value("BigInt"), [value])
}

///|
fn sum(values : V) -> V {
  let mut total : V = v(0)
  let mut correction : V = v(0)
  for value in entries(values) {
    let next : V = @host.add_sample(total, value)
    ({
      correction = @host.add_sample(
        correction,
        if truthy(
            v(
              @host.through(
                call(global_value("Math"), "abs", [value]),
                call(global_value("Math"), "abs", [total]),
              ),
            ),
          ) {
          @host.add_sample(@host.subtract_sample(total, next), value)
        } else {
          @host.add_sample(@host.subtract_sample(value, next), total)
        },
      )
      correction
    })
    |> ignore
    ({
      total = next
      total
    })
    |> ignore
  }
  return @host.add_sample(total, correction)
}

///|
fn pearson(xs : V, ys : V) -> V {
  let flat_x : V = call(xs, "every", [
    v((x : V) => v(same(x, lookup(xs, v(0))))),
  ])
  let flat_y : V = call(ys, "every", [
    v((y : V) => v(same(y, lookup(ys, v(0))))),
  ])
  if truthy(fallback(flat_x, () => flat_y)) {
    return obj([
      (
        "status",
        if truthy(then_value(flat_x, () => flat_y)) {
          v("both-constant")
        } else if truthy(flat_x) {
          v("reference-constant")
        } else {
          v("response-constant")
        },
      ),
      ("correlation", absent),
    ])
  }
  let center : V = v((values : V) => {
    let scale : V = call(values, "reduce", [
      v((m : V, x : V) => {
        call(global_value("Math"), "max", [
          m,
          call(global_value("Math"), "abs", [x]),
        ])
      }),
      v(0),
    ])
    let scaled : V = call(values, "map", [
      v((x : V) => v(number(x) / number(scale))),
    ])
    let mean : V = v(number(sum(scaled)) / number(prop(values, "length")))
    return call(scaled, "map", [v((x : V) => @host.subtract_sample(x, mean))])
  })
  let x : V = invoke(center, [xs])
  let y : V = invoke(center, [ys])
  let xx : V = sum(
    call(x, "map", [v((v_value : V) => @host.multiply_sample(v_value, v_value))]),
  )
  let yy : V = sum(
    call(y, "map", [v((v_value : V) => @host.multiply_sample(v_value, v_value))]),
  )
  let xy : V = sum(
    call(x, "map", [
      v((v_value : V, i : V) => @host.multiply_sample(v_value, lookup(y, i))),
    ]),
  )
  let raw_value : V = v(
    number(v(number(xy) / number(call(global_value("Math"), "sqrt", [xx])))) /
    number(call(global_value("Math"), "sqrt", [yy])),
  )
  if truthy(v(!truthy(call(global_value("Number"), "isFinite", [raw_value])))) {
    return obj([
      ("status", v("numerically-unresolved")),
      ("correlation", absent),
    ])
  }
  return obj([
    ("status", v("calculated")),
    (
      "correlation",
      call(global_value("Math"), "max", [
        v(-number(v(1))),
        call(global_value("Math"), "min", [v(1), raw_value]),
      ]),
    ),
  ])
}

///|
fn bounds(count : V, lag : V) -> V {
  return sequence([
    call(global_value("Math"), "max", [v(0), v(-number(lag))]),
    call(global_value("Math"), "min", [count, @host.subtract_sample(count, lag)]),
  ])
}

///|
fn scan_lag(text : V, arg_1 : V) -> V {
  let group_2211 : V = default_value(arg_1, () => obj([]))
  let reference : V = prop(group_2211, "reference")
  let response : V = prop(group_2211, "response")
  let reference_unit : V = prop(group_2211, "referenceUnit")
  let response_unit : V = prop(group_2211, "responseUnit")
  let max_lag_samples : V = prop(group_2211, "maxLagSamples")
  let min_pairs : V = prop(group_2211, "minPairs")
  let window : V = default_value(prop(group_2211, "window"), () => absent)
  for
    element_2325 in entries(
      call(global_value("Object"), "entries", [
        obj([
          ("reference", reference),
          ("response", response),
          ("referenceUnit", reference_unit),
          ("responseUnit", response_unit),
        ]),
      ]),
    ) {
    let group_2325 : V = element_2325
    let field : V = opt(group_2325, "0")
    let value : V = opt(group_2325, "1")
    label(value, field) |> ignore
  }
  if truthy(v(same(reference, response))) {
    return throw_value(
      make(global_value("Error"), [
        v("reference and response must be distinct channels"),
      ]),
    )
  }
  if truthy(
      fallback(
        fallback(
          v(
            !truthy(
              call(global_value("Number"), "isSafeInteger", [max_lag_samples]),
            ),
          ),
          () => v(@host.before(max_lag_samples, v(0))),
        ),
        () => v(@host.before(k_max_lag.val, max_lag_samples)),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("maxLagSamples: expected integer from 0 to " + string(k_max_lag.val)),
      ]),
    )
  }
  if truthy(
      fallback(
        v(!truthy(call(global_value("Number"), "isSafeInteger", [min_pairs]))),
        () => v(@host.before(min_pairs, v(3))),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("minPairs: expected integer of at least 3"),
      ]),
    )
  }
  let mut requested_window : V = absent
  if truthy(v(!same(window, absent))) {
    if truthy(
        fallback(v(!truthy(call(global_value("Array"), "isArray", [window]))), () => {
          v(!same(prop(window, "length"), v(2)))
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v("window: expected two inclusive timestamps"),
        ]),
      )
    }
    ({
      requested_window = call(window, "map", [v(timestamp)])
      requested_window
    })
    |> ignore
    if truthy(
        v(
          @host.before(
            lookup(requested_window, v(1)),
            lookup(requested_window, v(0)),
          ),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [v("window: start exceeds end")]),
      )
    }
  }
  let recording : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "parseRecording"),
    [text],
  )
  let x_column : V = call(prop(recording, "channels"), "indexOf", [reference])
  let y_column : V = call(prop(recording, "channels"), "indexOf", [response])
  if truthy(
      fallback(v(@host.before(x_column, v(0))), () => {
        v(@host.before(y_column, v(0)))
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("selected channel is absent from recording"),
      ]),
    )
  }
  let samples : V = call(prop(recording, "rows"), "filter", [
    v((row : V) => {
      fallback(v(!truthy(requested_window)), () => {
        then_value(
          v(
            @host.through(
              lookup(requested_window, v(0)),
              invoke(global_value("BigInt"), [prop(row, "timestamp_ms")]),
            ),
          ),
          () => {
            v(
              @host.through(
                invoke(global_value("BigInt"), [prop(row, "timestamp_ms")]),
                lookup(requested_window, v(1)),
              ),
            )
          },
        )
      })
    }),
  ])
  if truthy(
      fallback(v(@host.before(prop(samples, "length"), v(3))), () => {
        v(@host.before(k_max_samples.val, prop(samples, "length")))
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "selected window must contain 3 to " +
          string(k_max_samples.val) +
          " samples",
        ),
      ]),
    )
  }
  if truthy(v(@host.before(prop(samples, "length"), min_pairs))) {
    return throw_value(
      make(global_value("Error"), [v("minPairs exceeds selected sample count")]),
    )
  }
  if truthy(v(@host.through(prop(samples, "length"), max_lag_samples))) {
    return throw_value(
      make(global_value("Error"), [
        v("maxLagSamples must be less than selected sample count"),
      ]),
    )
  }
  let interval : V = @host.subtract_sample(
    invoke(global_value("BigInt"), [prop(lookup(samples, v(1)), "timestamp_ms")]),
    invoke(global_value("BigInt"), [prop(lookup(samples, v(0)), "timestamp_ms")]),
  )
  for i = v(2)
      truthy(v(@host.before(i, prop(samples, "length"))))
      i = v(number(i) + 1.0) {
    if truthy(
        v(
          !same(
            @host.subtract_sample(
              invoke(global_value("BigInt"), [
                prop(lookup(samples, i), "timestamp_ms"),
              ]),
              invoke(global_value("BigInt"), [
                prop(
                  lookup(samples, @host.subtract_sample(i, v(1))),
                  "timestamp_ms",
                ),
              ]),
            ),
            interval,
          ),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v(
            "selected timestamps must have one exact regular interval; select one uninterrupted window; no gap filling or interpolation is performed",
          ),
        ]),
      )
    }
  }
  let lags : V = sequence([])
  for lag = v(-number(max_lag_samples))
      truthy(v(@host.through(lag, max_lag_samples)))
      lag = v(number(lag) + 1.0) {
    let group_4428 : V = bounds(prop(samples, "length"), lag)
    let first : V = opt(group_4428, "0")
    let end : V = opt(group_4428, "1")
    let count : V = @host.subtract_sample(end, first)
    let score : V = if truthy(v(@host.before(count, min_pairs))) {
      obj([("status", v("insufficient-pairs")), ("correlation", absent)])
    } else {
      pearson(
        call(call(samples, "slice", [first, end]), "map", [
          v((row : V) => lookup(prop(row, "values"), x_column)),
        ]),
        call(
          call(samples, "slice", [
            @host.add_sample(first, lag),
            @host.add_sample(end, lag),
          ]),
          "map",
          [v((row : V) => lookup(prop(row, "values"), y_column))],
        ),
      )
    }
    call(lags, "push", [
      merge([
        obj([
          ("lag_samples", lag),
          (
            "recorded_offset_ms",
            call(
              @host.multiply_sample(
                invoke(global_value("BigInt"), [lag]),
                interval,
              ),
              "toString",
              [],
            ),
          ),
          ("pair_count", count),
          (
            "reference_first_sample_index",
            prop(lookup(samples, first), "sample_index"),
          ),
          (
            "reference_last_sample_index",
            prop(
              lookup(samples, @host.subtract_sample(end, v(1))),
              "sample_index",
            ),
          ),
          (
            "response_first_sample_index",
            prop(lookup(samples, @host.add_sample(first, lag)), "sample_index"),
          ),
          (
            "response_last_sample_index",
            prop(
              lookup(
                samples,
                @host.add_sample(@host.subtract_sample(end, v(1)), lag),
              ),
              "sample_index",
            ),
          ),
        ]),
        score,
        obj([]),
      ]),
    ])
    |> ignore
  }
  let positive : V = call(lags, "filter", [
    v((row : V) => {
      then_value(v(!same(prop(row, "correlation"), absent)), () => {
        v(@host.before(v(0), prop(row, "correlation")))
      })
    }),
  ])
  let highest : V = call(positive, "reduce", [
    v((max : V, row : V) => {
      call(global_value("Math"), "max", [max, prop(row, "correlation")])
    }),
    v(0),
  ])
  return obj([
    ("format", v("moonrobo.telemetry-lag.v1")),
    ("method", v("overlap-centered-scaled-pearson.v1")),
    (
      "interpretation",
      v(
        "recorded association, not physical latency, causality, clock calibration, safety or successful execution",
      ),
    ),
    (
      "lag_convention",
      v(
        "reference[i] pairs with response[i + lag]; positive lag compares later response observations",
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
    ("reference_channel", reference),
    ("response_channel", response),
    ("reference_unit", reference_unit),
    ("response_unit", response_unit),
    (
      "window",
      coalesce(
        optional_method(requested_window, "map", [
          v((v_value : V) => call(v_value, "toString", [])),
        ]),
        () => absent,
      ),
    ),
    ("total_source_samples", prop(prop(recording, "rows"), "length")),
    ("sample_count", prop(samples, "length")),
    ("first_timestamp_ms", prop(lookup(samples, v(0)), "timestamp_ms")),
    (
      "last_timestamp_ms",
      prop(call(samples, "at", [v(-number(v(1)))]), "timestamp_ms"),
    ),
    ("sample_interval_ms", call(interval, "toString", [])),
    ("max_lag_samples", max_lag_samples),
    ("min_pairs", min_pairs),
    (
      "pairing",
      v(
        "overlap-only, equal weight per pair, separately centered for each lag; no padding, interpolation or extrapolation",
      ),
    ),
    (
      "highest_positive_association",
      if truthy(prop(positive, "length")) {
        obj([
          ("correlation", highest),
          (
            "lag_samples",
            call(
              call(positive, "filter", [
                v((row : V) => {
                  v(
                    @host.through(
                      @host.subtract_sample(highest, prop(row, "correlation")),
                      v(1.0e-12),
                    ),
                  )
                }),
              ]),
              "map",
              [v((row : V) => prop(row, "lag_samples"))],
            ),
          ),
          ("candidate_tolerance", v(1.0e-12)),
          (
            "tie_rule",
            v(
              "positive correlations within 1e-12 of the computed maximum; numerical grouping, not statistical uncertainty",
            ),
          ),
        ])
      } else {
        absent
      },
    ),
    ("channels", prop(recording, "channels")),
    ("samples", samples),
    ("lags", lags),
  ])
}

///|
fn select_lag(report : V, lag : V) -> V {
  if truthy(v(!truthy(call(global_value("Number"), "isSafeInteger", [lag])))) {
    return throw_value(
      make(global_value("Error"), [v("lagSamples: expected signed integer")]),
    )
  }
  let summary : V = call(prop(report, "lags"), "find", [
    v((row : V) => v(same(prop(row, "lag_samples"), lag))),
  ])
  if truthy(v(!truthy(summary))) {
    return throw_value(
      make(global_value("Error"), [v("lagSamples: outside scanned range")]),
    )
  }
  if truthy(
      v(@host.before(prop(summary, "pair_count"), prop(report, "min_pairs"))),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("lagSamples: fewer than the declared minimum pairs"),
      ]),
    )
  }
  let group_7200 : V = bounds(prop(prop(report, "samples"), "length"), lag)
  let first : V = opt(group_7200, "0")
  let end : V = opt(group_7200, "1")
  let x_column : V = call(prop(report, "channels"), "indexOf", [
    prop(report, "reference_channel"),
  ])
  let y_column : V = call(prop(report, "channels"), "indexOf", [
    prop(report, "response_channel"),
  ])
  let pairs : V = sequence([])
  for i = first; truthy(v(@host.before(i, end))); i = v(number(i) + 1.0) {
    let reference : V = lookup(prop(report, "samples"), i)
    let response : V = lookup(prop(report, "samples"), @host.add_sample(i, lag))
    call(pairs, "push", [
      obj([
        ("pair_index", prop(pairs, "length")),
        ("reference_sample_index", prop(reference, "sample_index")),
        ("reference_source_line", prop(reference, "source_line")),
        ("reference_timestamp_ms", prop(reference, "timestamp_ms")),
        ("reference_value", lookup(prop(reference, "values"), x_column)),
        ("response_sample_index", prop(response, "sample_index")),
        ("response_source_line", prop(response, "source_line")),
        ("response_timestamp_ms", prop(response, "timestamp_ms")),
        ("response_value", lookup(prop(response, "values"), y_column)),
      ]),
    ])
    |> ignore
  }
  return merge([
    obj([]),
    summary,
    obj([
      (
        "export_timebase",
        v(
          "reference observation timestamps; response values are lag-paired, not simultaneous",
        ),
      ),
      ("pairs", pairs),
    ]),
  ])
}

///|
fn lag_csv(report : V, lag : V) -> V {
  let selection : V = select_lag(report, lag)
  return invoke(prop(prop(api_bindings, "dependency_3"), "toCsv"), [
    obj([
      (
        "channels",
        sequence([
          v("reference:" + string(prop(report, "reference_channel"))),
          v("lagged-response:" + string(prop(report, "response_channel"))),
        ]),
      ),
      (
        "samples",
        call(prop(selection, "pairs"), "map", [
          v((pair : V) => {
            obj([
              ("timestamp_ms", prop(pair, "reference_timestamp_ms")),
              (
                "values",
                sequence([
                  prop(pair, "reference_value"),
                  prop(pair, "response_value"),
                ]),
              ),
            ])
          }),
        ]),
      ),
    ]),
  ])
}

///|
let escape_xml : Ref[V] = Ref(undef())

///|
fn lag_svg(report : V) -> V {
  let width : V = v(900)
  let left : V = v(70)
  let right : V = v(865)
  let top : V = v(85)
  let bottom : V = v(325)
  let limit : V = fallback(prop(report, "max_lag_samples"), () => v(1))
  let x : V = v((lag : V) => {
    @host.add_sample(
      left,
      @host.multiply_sample(
        v(
          number(@host.add_sample(lag, limit)) /
          number(@host.multiply_sample(v(2), limit)),
        ),
        @host.subtract_sample(right, left),
      ),
    )
  })
  let y : V = v((score : V) => {
    @host.add_sample(
      top,
      @host.multiply_sample(
        v(number(@host.subtract_sample(v(1), score)) / number(v(2))),
        @host.subtract_sample(bottom, top),
      ),
    )
  })
  let lines : V = call(
    call(sequence([v(-number(v(1))), v(0), v(1)]), "map", [
      v((score : V) => {
        v(
          "<line x1=\"" +
          string(left) +
          "\" y1=\"" +
          string(invoke(y, [score])) +
          "\" x2=\"" +
          string(right) +
          "\" y2=\"" +
          string(invoke(y, [score])) +
          "\" stroke=\"#cbd5e1\"/><text x=\"" +
          string(@host.subtract_sample(left, v(10))) +
          "\" y=\"" +
          string(@host.add_sample(invoke(y, [score]), v(5))) +
          "\" text-anchor=\"end\">" +
          string(score) +
          "</text>",
        )
      }),
    ]),
    "join",
    [v("")],
  )
  let mut path : V = v("")
  let mut connected : V = v(false)
  let markers : V = call(
    call(prop(report, "lags"), "map", [
      v((row : V) => {
        if truthy(v(same(prop(row, "correlation"), absent))) {
          ({
            connected = v(false)
            connected
          })
          |> ignore
          return v(
            "<text x=\"" +
            string(invoke(x, [prop(row, "lag_samples")])) +
            "\" y=\"" +
            string(@host.add_sample(bottom, v(22))) +
            "\" text-anchor=\"middle\">×<title>" +
            string(
              invoke(escape_xml.val, [
                v(
                  string(prop(row, "lag_samples")) +
                  " samples: " +
                  string(prop(row, "status")) +
                  "; " +
                  string(prop(row, "pair_count")) +
                  " pairs",
                ),
              ]),
            ) +
            "</title></text>",
          )
        }
        ({
          path = @host.add_sample(
            path,
            v(
              string(if truthy(connected) { v("L") } else { v("M") }) +
              string(invoke(x, [prop(row, "lag_samples")])) +
              "," +
              string(invoke(y, [prop(row, "correlation")])) +
              " ",
            ),
          )
          path
        })
        |> ignore
        ({
          connected = v(true)
          connected
        })
        |> ignore
        return v(
          "<circle cx=\"" +
          string(invoke(x, [prop(row, "lag_samples")])) +
          "\" cy=\"" +
          string(invoke(y, [prop(row, "correlation")])) +
          "\" r=\"3\" fill=\"#1d4ed8\"><title>" +
          string(
            invoke(escape_xml.val, [
              v(
                string(prop(row, "lag_samples")) +
                " samples / " +
                string(prop(row, "recorded_offset_ms")) +
                " recorded ms: r=" +
                string(prop(row, "correlation")) +
                "; " +
                string(prop(row, "pair_count")) +
                " pairs",
              ),
            ]),
          ) +
          "</title></circle>",
        )
      }),
    ]),
    "join",
    [v("")],
  )
  return v(
    "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" +
    string(width) +
    "\" height=\"430\" viewBox=\"0 0 " +
    string(width) +
    " 430\" role=\"img\" aria-labelledby=\"title description\"><title id=\"title\">Recorded channel-lag association</title><desc id=\"description\">Positive lag compares later response observations. Undefined correlations are marked below the plot. This is not physical latency or causality. Exact values and source lineage are in JSON.</desc><rect width=\"900\" height=\"430\" fill=\"white\"/><g font-family=\"sans-serif\" font-size=\"13\" fill=\"#172554\"><text x=\"30\" y=\"28\">Recorded lag exploration: " +
    string(invoke(escape_xml.val, [prop(report, "reference_channel")])) +
    " → " +
    string(invoke(escape_xml.val, [prop(report, "response_channel")])) +
    "</text><text x=\"30\" y=\"53\">Pearson correlation; interval " +
    string(invoke(escape_xml.val, [prop(report, "sample_interval_ms")])) +
    " recorded ms; minimum " +
    string(prop(report, "min_pairs")) +
    " pairs</text>" +
    string(lines) +
    "<path d=\"" +
    string(call(path, "trim", [])) +
    "\" fill=\"none\" stroke=\"#2563eb\" stroke-width=\"1.5\"/>" +
    string(markers) +
    "<text x=\"" +
    string(invoke(x, [v(-number(prop(report, "max_lag_samples")))])) +
    "\" y=\"370\" text-anchor=\"middle\">" +
    string(v(-number(prop(report, "max_lag_samples")))) +
    "</text>" +
    string(
      if truthy(prop(report, "max_lag_samples")) {
        v(
          "<text x=\"" +
          string(invoke(x, [v(0)])) +
          "\" y=\"370\" text-anchor=\"middle\">0</text><text x=\"" +
          string(invoke(x, [prop(report, "max_lag_samples")])) +
          "\" y=\"370\" text-anchor=\"middle\">" +
          string(prop(report, "max_lag_samples")) +
          "</text>",
        )
      } else {
        v("")
      },
    ) +
    "<text x=\"450\" y=\"392\" text-anchor=\"middle\">Lag in samples: positive = later response; overlap and pair counts change with lag</text><text x=\"450\" y=\"414\" text-anchor=\"middle\">Recorded association only; no physical latency, causality or readiness conclusion</text></g></svg>\n",
  )
}

///|
let usage : Ref[V] = Ref(undef())

///|
fn integer(text : V, name : V) -> V {
  if truthy(
      fallback(
        fallback(v(!same(v(type_name(text)), v("string"))), () => {
          v(
            !truthy(
              call(
                make(global_value("RegExp"), [v("^-?\\d+$"), v("")]),
                "test",
                [text],
              ),
            ),
          )
        }),
        () => {
          v(
            !truthy(
              call(global_value("Number"), "isSafeInteger", [
                invoke(global_value("Number"), [text]),
              ]),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [v(string(name) + ": expected integer")]),
    )
  }
  return invoke(global_value("Number"), [text])
}

///|
fn main_value(args : V) -> V {
  if truthy(
      then_value(v(same(prop(args, "length"), v(1))), () => {
        v(same(lookup(args, v(0)), v("--help")))
      }),
    ) {
    return @host.add_sample(usage.val, v("\n"))
  }
  let group_11872 : V = args
  let input : V = opt(group_11872, "0")
  let rest : V = call(group_11872, "slice", [v(1)])
  if truthy(
      fallback(v(!truthy(input)), () => call(input, "startsWith", [v("--")])),
    ) {
    return throw_value(make(global_value("Error"), [usage.val]))
  }
  let options : V = obj([])
  let seen : V = make(global_value("Set"), [])
  let mut format : V = v("json")
  let mut selected : V = absent
  let keys : V = make(global_value("Map"), [
    sequence([
      sequence([v("--reference"), v("reference")]),
      sequence([v("--response"), v("response")]),
      sequence([v("--reference-unit"), v("referenceUnit")]),
      sequence([v("--response-unit"), v("responseUnit")]),
      sequence([v("--max-lag-samples"), v("maxLagSamples")]),
      sequence([v("--min-pairs"), v("minPairs")]),
    ]),
  ])
  let mut i = v(0)
  while number(i) < @host.scalar(rest, "length") {
    let key : V = lookup(rest, i)
    i = @host.combine(i, v(1))
    if truthy(
        fallback(
          then_value(v(!truthy(call(keys, "has", [key]))), () => {
            v(
              !truthy(
                call(
                  sequence([v("--window"), v("--format"), v("--lag-samples")]),
                  "includes",
                  [key],
                ),
              ),
            )
          }),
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
    if truthy(
        fallback(v(same(value, undef())), () => {
          call(value, "startsWith", [v("--")])
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [v("missing value for " + string(key))]),
      )
    }
    if truthy(v(same(key, v("--window")))) {
      let end : V = lookup(
        rest,
        {
          let old_index = i
          i = @host.combine(i, v(1))
          old_index
        },
      )
      if truthy(
          fallback(v(same(end, undef())), () => {
            call(end, "startsWith", [v("--")])
          }),
        ) {
        return throw_value(
          make(global_value("Error"), [v("window: missing end timestamp")]),
        )
      }
      put(options, "window", sequence([value, end])) |> ignore
    } else if truthy(v(same(key, v("--format")))) {
      ({
        format = value
        format
      })
      |> ignore
    } else if truthy(v(same(key, v("--lag-samples")))) {
      ({
        selected = integer(value, key)
        selected
      })
      |> ignore
    } else {
      put(
        options,
        string(call(keys, "get", [key])),
        if truthy(
            call(
              sequence([v("--max-lag-samples"), v("--min-pairs")]),
              "includes",
              [key],
            ),
          ) {
          integer(value, key)
        } else {
          value
        },
      )
      |> ignore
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
      make(global_value("Error"), [v("format: expected json, svg or csv")]),
    )
  }
  if truthy(
      then_value(v(same(format, v("csv"))), () => v(same(selected, absent))),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("CSV requires an explicit --lag-samples selection"),
      ]),
    )
  }
  if truthy(
      then_value(v(same(format, v("svg"))), () => v(!same(selected, absent))),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("SVG shows the full scan; use JSON or CSV for a lag selection"),
      ]),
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
  let report : V = scan_lag(text, options)
  put(report, "input_file", input) |> ignore
  if truthy(v(same(format, v("csv")))) {
    return lag_csv(report, selected)
  }
  if truthy(v(!same(selected, absent))) {
    put(report, "selection", select_lag(report, selected)) |> ignore
  }
  return if truthy(v(same(format, v("svg")))) {
    lag_svg(report)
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
  k_max_time.val = v(9223372036854775807L)
  k_max_samples.val = v(8192)
  k_max_lag.val = v(256)
  escape_xml.val = v((text : V) => {
    call(invoke(global_value("String"), [text]), "replace", [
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
  usage.val = v(
    "node scripts/telemetry-lag.mjs INPUT.csv --reference CHANNEL --response CHANNEL --reference-unit UNIT --response-unit UNIT --max-lag-samples N --min-pairs N [--window START_MS END_MS] [--lag-samples SIGNED_N] [--format json|svg|csv]",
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
    ("scanLag", v(scan_lag)),
    ("selectLag", v(select_lag)),
    ("lagCsv", v(lag_csv)),
    ("lagSvg", v(lag_svg)),
    ("main", v(main_value)),
  ])
}
