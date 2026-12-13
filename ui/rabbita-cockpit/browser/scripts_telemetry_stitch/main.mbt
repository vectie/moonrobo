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
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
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
let max_time : Ref[V] = Ref(undef())

///|
let clock_policy : Ref[V] = Ref(undef())

///|
fn gap_limit(text : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(v(!same(v(type_name(text)), v("string"))), () => {
            v(
              !truthy(
                call(
                  make(global_value("RegExp"), [v("^\\d+$"), v("")]),
                  "test",
                  [text],
                ),
              ),
            )
          }),
          () => v(@host.before(invoke(global_value("BigInt"), [text]), v(1L))),
        ),
        () => {
          v(@host.exceeds(max_time.val, invoke(global_value("BigInt"), [text])))
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("maxGapMs: expected positive Int64 milliseconds as decimal text"),
      ]),
    )
  }
  return invoke(global_value("BigInt"), [text])
}

///|
fn stitch(sources : V, arg_1 : V) -> V {
  let group_746 : V = default_value(arg_1, () => obj([]))
  let clock : V = prop(group_746, "clock")
  let overlap : V = prop(group_746, "overlap")
  let max_gap_ms : V = prop(group_746, "maxGapMs")
  if truthy(v(!same(clock, clock_policy.val))) {
    return throw_value(
      make(global_value("Error"), [
        v("clock: explicitly declare same-recorded-clock"),
      ]),
    )
  }
  if truthy(
      v(
        !truthy(
          call(sequence([v("reject"), v("require-equal")]), "includes", [
            overlap,
          ]),
        ),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("overlap: explicitly choose reject or require-equal"),
      ]),
    )
  }
  let cutoff : V = gap_limit(max_gap_ms)
  if truthy(
      fallback(
        fallback(
          v(!truthy(call(global_value("Array"), "isArray", [sources]))),
          () => v(@host.before(prop(sources, "length"), v(2))),
        ),
        () => v(@host.before(v(64), prop(sources, "length"))),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [v("provide 2 to 64 source fragments")]),
    )
  }
  let names : V = make(global_value("Set"), [])
  let inputs : V = call(sources, "map", [
    v((source : V, index : V) => {
      if truthy(
          fallback(
            fallback(
              fallback(v(!truthy(source)), () => {
                v(!same(v(type_name(prop(source, "name"))), v("string")))
              }),
              () => v(!truthy(call(prop(source, "name"), "trim", []))),
            ),
            () => {
              call(
                make(global_value("RegExp"), [v("[\\x00-\\x1f\\x7f]"), v("")]),
                "test",
                [prop(source, "name")],
              )
            },
          ),
        ) {
        return throw_value(
          make(global_value("Error"), [
            v("source " + string(index) + ": expected printable nonblank name"),
          ]),
        )
      }
      if truthy(call(names, "has", [prop(source, "name")])) {
        return throw_value(
          make(global_value("Error"), [
            v("repeated source name: " + string(prop(source, "name"))),
          ]),
        )
      }
      call(names, "add", [prop(source, "name")]) |> ignore
      if truthy(v(!same(v(type_name(prop(source, "text"))), v("string")))) {
        return throw_value(
          make(global_value("Error"), [
            v("source " + string(prop(source, "name")) + ": expected CSV text"),
          ]),
        )
      }
      let attempted = wrap_exception(() => {
        return merge([
          obj([]),
          source,
          obj([
            (
              "recording",
              invoke(
                prop(prop(api_bindings, "dependency_3"), "parseRecording"),
                [prop(source, "text")],
              ),
            ),
          ]),
        ])
      })
      match attempted {
        Ok(value) => return value
        Err(thrown) => {
          let error_value = thrown
          return throw_value(
            make(global_value("Error"), [
              v(
                "source " +
                string(prop(source, "name")) +
                ": " +
                string(prop(error_value, "message")),
              ),
            ]),
          )
        }
      }
    }),
  ])
  let channels : V = prop(prop(lookup(inputs, v(0)), "recording"), "channels")
  let rows_by_time : V = make(global_value("Map"), [])
  let manifests : V = sequence([])
  let mut input_sample_count : V = v(0)
  for index = v(0)
      truthy(v(@host.before(index, prop(inputs, "length"))))
      index = v(number(index) + 1.0) {
    let group_2085 : V = lookup(inputs, index)
    let name : V = prop(group_2085, "name")
    let text : V = prop(group_2085, "text")
    let recording : V = prop(group_2085, "recording")
    if truthy(
        fallback(
          v(
            !same(
              prop(prop(recording, "channels"), "length"),
              prop(channels, "length"),
            ),
          ),
          () => {
            call(channels, "some", [
              v((channel : V) => {
                v(
                  !truthy(
                    call(prop(recording, "channels"), "includes", [channel]),
                  ),
                )
              }),
            ])
          },
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v(
            "source " +
            string(name) +
            ": channel set differs from first fragment",
          ),
        ]),
      )
    }
    let order : V = call(channels, "map", [
      v((channel : V) => call(prop(recording, "channels"), "indexOf", [channel])),
    ])
    call(manifests, "push", [
      obj([
        ("source_index", index),
        ("name", name),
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
        ("source_channels", prop(recording, "channels")),
        ("sample_count", prop(prop(recording, "rows"), "length")),
        (
          "first_timestamp_ms",
          prop(lookup(prop(recording, "rows"), v(0)), "timestamp_ms"),
        ),
        (
          "last_timestamp_ms",
          prop(
            call(prop(recording, "rows"), "at", [v(-number(v(1)))]),
            "timestamp_ms",
          ),
        ),
      ]),
    ])
    |> ignore
    ({
      input_sample_count = @host.add_sample(
        input_sample_count,
        prop(prop(recording, "rows"), "length"),
      )
      input_sample_count
    })
    |> ignore
    for row in entries(prop(recording, "rows")) {
      let values : V = call(order, "map", [
        v((column : V) => lookup(prop(row, "values"), column)),
      ])
      let ref_value : V = obj([
        ("source_index", index),
        ("source_sample_index", prop(row, "sample_index")),
        ("source_line", prop(row, "source_line")),
      ])
      let prior : V = call(rows_by_time, "get", [prop(row, "timestamp_ms")])
      if truthy(prior) {
        if truthy(v(same(overlap, v("reject")))) {
          return throw_value(
            make(global_value("Error"), [
              v(
                "overlap at " +
                string(prop(row, "timestamp_ms")) +
                " ms: " +
                string(name) +
                "; policy rejects repeated timestamps",
              ),
            ]),
          )
        }
        let difference : V = call(values, "findIndex", [
          v((value : V, column : V) => {
            v(!same(value, lookup(prop(prior, "values"), column)))
          }),
        ])
        if truthy(v(@host.through(v(0), difference))) {
          return throw_value(
            make(global_value("Error"), [
              v(
                "conflicting overlap at " +
                string(prop(row, "timestamp_ms")) +
                " ms, channel " +
                string(lookup(channels, difference)) +
                ": " +
                string(name),
              ),
            ]),
          )
        }
        call(prop(prior, "sources"), "push", [ref_value]) |> ignore
      } else {
        call(rows_by_time, "set", [
          prop(row, "timestamp_ms"),
          obj([
            ("timestamp_ms", prop(row, "timestamp_ms")),
            ("values", values),
            ("sources", sequence([ref_value])),
          ]),
        ])
        |> ignore
      }
    }
  }
  let samples : V = call(
    sequence(
      spread([
        v(
          call(global_value("Array"), "from", [call(rows_by_time, "values", [])]),
        ),
      ]).cast(),
    ),
    "sort",
    [
      v((a : V, b : V) => {
        if truthy(
            v(
              @host.before(
                invoke(global_value("BigInt"), [prop(a, "timestamp_ms")]),
                invoke(global_value("BigInt"), [prop(b, "timestamp_ms")]),
              ),
            ),
          ) {
          v(-number(v(1)))
        } else {
          v(1)
        }
      }),
    ],
  )
  let segments : V = sequence([])
  let gaps : V = sequence([])
  for index = v(0)
      truthy(v(@host.before(index, prop(samples, "length"))))
      index = v(number(index) + 1.0) {
    let row : V = lookup(samples, index)
    let duration : V = if truthy(index) {
      @host.subtract_sample(
        invoke(global_value("BigInt"), [prop(row, "timestamp_ms")]),
        invoke(global_value("BigInt"), [
          prop(
            lookup(samples, @host.subtract_sample(index, v(1))),
            "timestamp_ms",
          ),
        ]),
      )
    } else {
      v(0L)
    }
    if truthy(
        fallback(v(same(index, v(0))), () => v(@host.before(cutoff, duration))),
      ) {
      if truthy(index) {
        call(gaps, "push", [
          obj([
            ("left_sample_index", @host.subtract_sample(index, v(1))),
            ("right_sample_index", index),
            (
              "left_timestamp_ms",
              prop(
                lookup(samples, @host.subtract_sample(index, v(1))),
                "timestamp_ms",
              ),
            ),
            ("right_timestamp_ms", prop(row, "timestamp_ms")),
            ("observed_interval_ms", call(duration, "toString", [])),
          ]),
        ])
        |> ignore
      }
      call(segments, "push", [
        obj([
          ("segment_index", prop(segments, "length")),
          ("first_sample_index", index),
          ("last_sample_index", index),
          ("first_timestamp_ms", prop(row, "timestamp_ms")),
          ("last_timestamp_ms", prop(row, "timestamp_ms")),
          ("sample_count", v(0)),
        ]),
      ])
      |> ignore
    }
    let segment : V = call(segments, "at", [v(-number(v(1)))])
    put(segment, "last_sample_index", index) |> ignore
    put(segment, "last_timestamp_ms", prop(row, "timestamp_ms")) |> ignore
    ({
      let prior = prop(segment, "sample_count")
      put(
        segment,
        "sample_count",
        @host.add_sample(prop(segment, "sample_count"), v(1)),
      )
      |> ignore
      prior
    })
    |> ignore
    put(row, "sample_index", index) |> ignore
    put(row, "segment_index", prop(segment, "segment_index")) |> ignore
  }
  return obj([
    ("format", v("moonrobo.telemetry-stitch.v1")),
    (
      "interpretation",
      v(
        "recorded fragments only; shared clock, robot, units and calibration are caller assertions, not verified identity",
      ),
    ),
    ("clock_policy", clock),
    ("overlap_policy", overlap),
    (
      "overlap_equality",
      v(
        "exact numeric equality after finite binary64 CSV parsing; positive and negative zero compare equal",
      ),
    ),
    ("max_gap_ms", call(cutoff, "toString", [])),
    (
      "gap_rule",
      v("adjacent observed interval strictly greater than max_gap_ms"),
    ),
    ("sources", manifests),
    ("input_sample_count", input_sample_count),
    ("sample_count", prop(samples, "length")),
    (
      "collapsed_overlap_samples",
      @host.subtract_sample(input_sample_count, prop(samples, "length")),
    ),
    (
      "overlap_timestamp_count",
      prop(
        call(samples, "filter", [
          v((row : V) => {
            v(@host.before(v(1), prop(prop(row, "sources"), "length")))
          }),
        ]),
        "length",
      ),
    ),
    ("channels", channels),
    ("samples", samples),
    ("segments", segments),
    ("gaps", gaps),
  ])
}

///|
fn stitch_csv(report : V, arg_1 : V) -> V {
  let segment_index : V = default_value(arg_1, () => absent)
  if truthy(
      then_value(v(!same(segment_index, absent)), () => {
        fallback(
          fallback(
            v(
              !truthy(
                call(global_value("Number"), "isSafeInteger", [segment_index]),
              ),
            ),
            () => v(@host.before(segment_index, v(0))),
          ),
          () => {
            v(
              @host.through(
                prop(prop(report, "segments"), "length"),
                segment_index,
              ),
            )
          },
        )
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("segment: index does not exist in this report"),
      ]),
    )
  }
  let samples : V = if truthy(v(same(segment_index, absent))) {
    prop(report, "samples")
  } else {
    call(prop(report, "samples"), "filter", [
      v((row : V) => v(same(prop(row, "segment_index"), segment_index))),
    ])
  }
  return invoke(prop(prop(api_bindings, "dependency_3"), "toCsv"), [
    obj([("channels", prop(report, "channels")), ("samples", samples)]),
  ])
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
  let paths : V = sequence([])
  let options : V = obj([])
  let seen : V = make(global_value("Set"), [])
  let mut format : V = v("json")
  let mut segment_index : V = absent
  let mut index = v(0)
  while number(index) < @host.scalar(args, "length") {
    let key : V = lookup(args, index)
    index = @host.combine(index, v(1))
    if truthy(
        fallback(
          v(
            !truthy(
              call(
                sequence([
                  v("--input"),
                  v("--clock"),
                  v("--overlap"),
                  v("--max-gap-ms"),
                  v("--format"),
                  v("--segment"),
                ]),
                "includes",
                [key],
              ),
            ),
          ),
          () => {
            then_value(v(!same(key, v("--input"))), () => {
              call(seen, "has", [key])
            })
          },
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
      args,
      {
        let old_index = index
        index = @host.combine(index, v(1))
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
    if truthy(v(same(key, v("--input")))) {
      call(paths, "push", [value]) |> ignore
    } else if truthy(v(same(key, v("--format")))) {
      ({
        format = value
        format
      })
      |> ignore
    } else if truthy(v(same(key, v("--segment")))) {
      if truthy(
          fallback(
            v(
              !truthy(
                call(
                  make(global_value("RegExp"), [v("^\\d+$"), v("")]),
                  "test",
                  [value],
                ),
              ),
            ),
            () => {
              v(
                !truthy(
                  call(global_value("Number"), "isSafeInteger", [
                    invoke(global_value("Number"), [value]),
                  ]),
                ),
              )
            },
          ),
        ) {
        return throw_value(
          make(global_value("Error"), [
            v("segment: expected nonnegative integer index"),
          ]),
        )
      }
      ({
        segment_index = invoke(global_value("Number"), [value])
        segment_index
      })
      |> ignore
    } else {
      put(
        options,
        string(
          if truthy(v(same(key, v("--max-gap-ms")))) {
            v("maxGapMs")
          } else {
            call(key, "slice", [v(2)])
          },
        ),
        value,
      )
      |> ignore
    }
  }
  if truthy(
      v(!truthy(call(sequence([v("json"), v("csv")]), "includes", [format]))),
    ) {
    return throw_value(
      make(global_value("Error"), [v("format must be json or csv")]),
    )
  }
  if truthy(
      then_value(v(!same(segment_index, absent)), () => {
        v(!same(format, v("csv")))
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "segment selection requires --format csv; JSON always describes the complete stitch",
        ),
      ]),
    )
  }
  if truthy(
      fallback(v(@host.before(prop(paths, "length"), v(2))), () => {
        v(@host.before(v(64), prop(paths, "length")))
      }),
    ) {
    return throw_value(make(global_value("Error"), [usage.val]))
  }
  let sources : V = call(paths, "map", [
    v((name : V) => {
      obj([
        ("name", name),
        (
          "text",
          call(
            make(global_value("TextDecoder"), [
              v("utf-8"),
              obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
            ]),
            "decode",
            [
              invoke(prop(prop(api_bindings, "dependency_0"), "readFileSync"), [
                name,
              ]),
            ],
          ),
        ),
      ])
    }),
  ])
  let report : V = stitch(sources, options)
  return if truthy(v(same(format, v("csv")))) {
    stitch_csv(report, segment_index)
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
  max_time.val = v(9223372036854775807L)
  clock_policy.val = v("same-recorded-clock")
  usage.val = v(
    "node scripts/telemetry-stitch.mjs --input PART.csv --input PART.csv [--input PART.csv ...] --clock same-recorded-clock --overlap reject|require-equal --max-gap-ms MS [--format json|csv] [--segment INDEX]",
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
    ("stitch", v(stitch)),
    ("stitchCsv", v(stitch_csv)),
    ("main", v(main_value)),
  ])
}
