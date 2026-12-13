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
let k_max_bytes : Ref[V] = Ref(undef())

///|
let k_error_channel : Ref[V] = Ref(undef())

///|
let digest : Ref[V] = Ref(undef())

///|
let zero : Ref[V] = Ref(undef())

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
fn statistics(errors : V) -> V {
  if truthy(v(!truthy(prop(errors, "length")))) {
    return obj([
      ("bias", absent),
      ("mae", absent),
      ("rmse", absent),
      ("max_abs_error", absent),
    ])
  }
  let scale : V = call(errors, "reduce", [
    v((maximum : V, value : V) => {
      call(global_value("Math"), "max", [
        maximum,
        call(global_value("Math"), "abs", [value]),
      ])
    }),
    v(0),
  ])
  if truthy(v(same(scale, v(0)))) {
    return obj([
      ("bias", v(0)),
      ("mae", v(0)),
      ("rmse", v(0)),
      ("max_abs_error", v(0)),
    ])
  }
  let values : V = call(errors, "map", [
    v((value : V) => v(number(value) / number(scale))),
  ])
  let bias : V = @host.multiply_sample(
    call(global_value("Math"), "max", [
      v(-number(v(1))),
      call(global_value("Math"), "min", [
        v(1),
        v(number(sum(values)) / number(prop(values, "length"))),
      ]),
    ]),
    scale,
  )
  let mae : V = @host.multiply_sample(
    call(global_value("Math"), "min", [
      v(1),
      v(
        number(sum(call(values, "map", [prop(global_value("Math"), "abs")]))) /
        number(prop(values, "length")),
      ),
    ]),
    scale,
  )
  let rmse : V = @host.multiply_sample(
    call(global_value("Math"), "sqrt", [
      call(global_value("Math"), "min", [
        v(1),
        v(
          number(
            sum(
              call(values, "map", [
                v((value : V) => @host.multiply_sample(value, value)),
              ]),
            ),
          ) /
          number(prop(values, "length")),
        ),
      ]),
    ]),
    scale,
  )
  if truthy(
      v(
        !truthy(
          call(sequence([bias, mae, rmse]), "every", [
            prop(global_value("Number"), "isFinite"),
          ]),
        ),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [v("statistics overflow: no report produced")]),
    )
  }
  return obj([
    ("bias", invoke(zero.val, [bias])),
    ("mae", mae),
    ("rmse", rmse),
    ("max_abs_error", scale),
  ])
}

///|
fn tracking_error(text : V, arg_1 : V) -> V {
  let group_1841 : V = default_value(arg_1, () => obj([]))
  let requested : V = prop(group_1841, "requested")
  let measured : V = prop(group_1841, "measured")
  let common_unit : V = prop(group_1841, "commonUnit")
  let window : V = default_value(prop(group_1841, "window"), () => absent)
  invoke(prop(prop(api_bindings, "dependency_3"), "label"), [
    requested,
    v("requested"),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_3"), "label"), [
    measured,
    v("measured"),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_3"), "label"), [
    common_unit,
    v("commonUnit"),
  ])
  |> ignore
  if truthy(v(same(requested, measured))) {
    return throw_value(
      make(global_value("Error"), [
        v("requested and measured must be distinct channels"),
      ]),
    )
  }
  if truthy(
      fallback(v(!same(v(type_name(text)), v("string"))), () => {
        v(
          @host.before(
            k_max_bytes.val,
            call(global_value("Buffer"), "byteLength", [text, v("utf8")]),
          ),
        )
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("recording: expected UTF-8 text of at most 4 MiB"),
      ]),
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
              v((value : V) => v(!same(v(type_name(value)), v("string")))),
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
        v((value : V) => {
          invoke(prop(prop(api_bindings, "dependency_3"), "time"), [
            value,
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
  let requested_column : V = call(prop(recording, "channels"), "indexOf", [
    requested,
  ])
  let measured_column : V = call(prop(recording, "channels"), "indexOf", [
    measured,
  ])
  if truthy(
      fallback(v(@host.before(requested_column, v(0))), () => {
        v(@host.before(measured_column, v(0)))
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("selected channel is absent from recording"),
      ]),
    )
  }
  let samples : V = call(
    call(prop(recording, "rows"), "filter", [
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
    ]),
    "map",
    [
      v((row : V) => {
        let requested_value : V = lookup(prop(row, "values"), requested_column)
        let measured_value : V = lookup(prop(row, "values"), measured_column)
        let error_value : V = @host.subtract_sample(
          measured_value, requested_value,
        )
        if truthy(
            v(!truthy(call(global_value("Number"), "isFinite", [error_value]))),
          ) {
          return throw_value(
            make(global_value("Error"), [
              v(
                "line " +
                string(prop(row, "source_line")) +
                ": measured minus requested overflows finite binary64",
              ),
            ]),
          )
        }
        return merge([
          obj([]),
          row,
          obj([
            ("requested_value", requested_value),
            ("measured_value", measured_value),
            ("error", invoke(zero.val, [error_value])),
          ]),
        ])
      }),
    ],
  )
  let report : V = merge([
    obj([
      ("format", v("moonrobo.telemetry-tracking-error.v1")),
      (
        "method",
        v("same-row-measured-minus-requested-scaled-sample-statistics.v1"),
      ),
      (
        "interpretation",
        v(
          "recorded numeric differences only; not physical tracking qualification, calibration, readiness, safety or successful execution",
        ),
      ),
      ("source_sha256", invoke(digest.val, [text])),
      ("timebase", v("milliseconds-as-recorded")),
      ("requested_channel", requested),
      ("measured_channel", measured),
      ("common_unit", common_unit),
      (
        "unit_declaration",
        v(
          "caller declares both channels already share compatible meaning and this unit; no conversion or verification",
        ),
      ),
      (
        "sign_convention",
        v("error = measured - requested; positive means measured is greater"),
      ),
      (
        "weighting",
        v(
          "equal weight per recorded row, not elapsed time; no alignment, interpolation, hold or gap filling",
        ),
      ),
      (
        "arithmetic",
        v(
          "finite binary64 differences; compensated scaled means and RMS; not exact decimal arithmetic",
        ),
      ),
      (
        "window",
        coalesce(
          optional_method(bounds, "map", [
            v((value : V) => call(value, "toString", [])),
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
      ("sample_count", prop(samples, "length")),
      (
        "selected_span",
        if truthy(prop(samples, "length")) {
          sequence([
            prop(lookup(samples, v(0)), "timestamp_ms"),
            prop(call(samples, "at", [v(-number(v(1)))]), "timestamp_ms"),
          ])
        } else {
          absent
        },
      ),
    ]),
    statistics(call(samples, "map", [v((row : V) => prop(row, "error"))])),
    obj([
      ("channels", prop(recording, "channels")),
      ("samples", samples),
      ("error_channel", k_error_channel.val),
      (
        "export_warning",
        v(
          "CSV retains timestamps and error only; keep this JSON and the source for channel, unit and source identity",
        ),
      ),
    ]),
  ])
  put(
    report,
    "error_csv_sha256",
    if truthy(prop(samples, "length")) {
      invoke(digest.val, [tracking_error_csv(report)])
    } else {
      absent
    },
  )
  |> ignore
  return report
}

///|
fn tracking_error_csv(report : V) -> V {
  if truthy(v(!truthy(prop(prop(report, "samples"), "length")))) {
    return throw_value(
      make(global_value("Error"), [
        v("empty window: no reusable error CSV samples; inspect JSON instead"),
      ]),
    )
  }
  return @host.add_sample(
    @host.add_sample(
      v("timestamp_ms," + string(k_error_channel.val) + "\n"),
      call(
        call(prop(report, "samples"), "map", [
          v((row : V) => {
            v(
              string(prop(row, "timestamp_ms")) +
              "," +
              string(prop(row, "error")),
            )
          }),
        ]),
        "join",
        [v("\n")],
      ),
    ),
    v("\n"),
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
  let group_5858 : V = args
  let input : V = opt(group_5858, "0")
  let rest : V = call(group_5858, "slice", [v(1)])
  if truthy(
      fallback(v(!truthy(input)), () => call(input, "startsWith", [v("--")])),
    ) {
    return throw_value(make(global_value("Error"), [usage.val]))
  }
  let options : V = obj([])
  let seen : V = make(global_value("Set"), [])
  let mut format : V = v("json")
  let keys : V = make(global_value("Map"), [
    sequence([
      sequence([v("--requested"), v("requested")]),
      sequence([v("--measured"), v("measured")]),
      sequence([v("--common-unit"), v("commonUnit")]),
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
                call(sequence([v("--window"), v("--format")]), "includes", [key]),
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
    } else {
      put(options, string(call(keys, "get", [key])), value) |> ignore
    }
  }
  if truthy(
      v(!truthy(call(sequence([v("json"), v("csv")]), "includes", [format]))),
    ) {
    return throw_value(
      make(global_value("Error"), [v("format: expected json or csv")]),
    )
  }
  let bytes : V = invoke(
    prop(prop(api_bindings, "dependency_0"), "readFileSync"),
    [input],
  )
  if truthy(v(@host.before(k_max_bytes.val, prop(bytes, "length")))) {
    return throw_value(
      make(global_value("Error"), [
        v("recording: expected UTF-8 text of at most 4 MiB"),
      ]),
    )
  }
  let text : V = call(
    make(global_value("TextDecoder"), [
      v("utf-8"),
      obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
    ]),
    "decode",
    [bytes],
  )
  let report : V = tracking_error(text, options)
  put(report, "input_file", input) |> ignore
  return if truthy(v(same(format, v("csv")))) {
    tracking_error_csv(report)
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
  k_max_bytes.val = @host.multiply_sample(
    @host.multiply_sample(v(4), v(1024)),
    v(1024),
  )
  k_error_channel.val = v("tracking_error")
  digest.val = v((text : V) => {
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
    )
  })
  zero.val = v((value : V) => {
    if truthy(v(same(value, v(0)))) {
      v(0)
    } else {
      value
    }
  })
  usage.val = v(
    "node scripts/telemetry-tracking-error.mjs INPUT.csv --requested CHANNEL --measured CHANNEL --common-unit UNIT [--window START_MS END_MS] [--format json|csv]",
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
    ("trackingError", v(tracking_error)),
    ("trackingErrorCsv", v(tracking_error_csv)),
    ("main", v(main_value)),
  ])
}
