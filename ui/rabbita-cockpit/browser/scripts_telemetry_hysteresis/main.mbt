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
fn hysteresis(text : V, arg_1 : V) -> V {
  let group_368 : V = default_value(arg_1, () => obj([]))
  let channel : V = prop(group_368, "channel")
  let unit : V = prop(group_368, "unit")
  let enter : V = prop(group_368, "enter")
  let exit : V = prop(group_368, "exit")
  let max_gap_ms : V = prop(group_368, "maxGapMs")
  invoke(prop(prop(api_bindings, "dependency_3"), "label"), [
    channel,
    v("channel"),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_3"), "label"), [unit, v("unit")])
  |> ignore
  if truthy(
      fallback(
        v(
          !truthy(
            call(sequence([enter, exit]), "every", [
              v((value : V) => {
                then_value(v(same(v(type_name(value)), v("number"))), () => {
                  call(global_value("Number"), "isFinite", [value])
                })
              }),
            ]),
          ),
        ),
        () => v(@host.through(enter, exit)),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [v("levels: expected finite exit < enter")]),
    )
  }
  if truthy(v(!same(v(type_name(max_gap_ms)), v("string")))) {
    return throw_value(
      make(global_value("Error"), [
        v("maxGapMs: expected decimal-string milliseconds"),
      ]),
    )
  }
  let gap : V = invoke(prop(prop(api_bindings, "dependency_3"), "time"), [
    max_gap_ms,
    v("maxGapMs"),
  ])
  if truthy(v(same(gap, v(0L)))) {
    return throw_value(
      make(global_value("Error"), [v("maxGapMs: must be positive")]),
    )
  }
  if truthy(
      fallback(v(!same(v(type_name(text)), v("string"))), () => {
        v(
          @host.before(
            k_max_bytes.val,
            call(global_value("Buffer"), "byteLength", [text]),
          ),
        )
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("recording: expected text of at most 4 MiB"),
      ]),
    )
  }
  let recording : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "parseRecording"),
    [text],
  )
  let column : V = call(prop(recording, "channels"), "indexOf", [channel])
  if truthy(v(@host.before(column, v(0)))) {
    return throw_value(
      make(global_value("Error"), [v("channel is absent from recording")]),
    )
  }
  let mut active : V = v(false)
  let mut episode : V = absent
  let mut segment : V = v(0)
  let samples : V = sequence([])
  let episodes : V = sequence([])
  fn close(reason : V, boundary : V) -> V {
    if truthy(episode) {
      put(
        episode,
        "observed_span_ms",
        call(
          @host.subtract_sample(
            invoke(global_value("BigInt"), [prop(episode, "last_timestamp_ms")]),
            invoke(global_value("BigInt"), [prop(episode, "first_timestamp_ms")]),
          ),
          "toString",
          [],
        ),
      )
      |> ignore
      put(episode, "end_reason", reason) |> ignore
      put(episode, "boundary_timestamp_ms", boundary) |> ignore
      call(episodes, "push", [episode]) |> ignore
    }
    ({
      episode = absent
      episode
    })
    |> ignore
    ({
      active = v(false)
      active
    })
    |> ignore
    undef()
  }
  for row in entries(prop(recording, "rows")) {
    let previous : V = call(samples, "at", [v(-number(v(1)))])
    let reset : V = then_value(v(!truthy(v(!truthy(previous)))), () => {
      v(
        @host.before(
          gap,
          @host.subtract_sample(
            invoke(global_value("BigInt"), [prop(row, "timestamp_ms")]),
            invoke(global_value("BigInt"), [prop(previous, "timestamp_ms")]),
          ),
        ),
      )
    })
    if truthy(reset) {
      close(v("gap"), prop(row, "timestamp_ms")) |> ignore
      ({
        let prior = segment
        ({
          segment = @host.add_sample(segment, v(1))
          segment
        })
        |> ignore
        prior
      })
      |> ignore
    }
    let value : V = lookup(prop(row, "values"), column)
    if truthy(then_value(active, () => v(@host.through(value, exit)))) {
      close(v("exit-level"), prop(row, "timestamp_ms")) |> ignore
    }
    if truthy(
        then_value(v(!truthy(active)), () => v(@host.through(enter, value))),
      ) {
      ({
        active = v(true)
        active
      })
      |> ignore
      ({
        episode = obj([
          ("episode_index", prop(episodes, "length")),
          ("segment", segment),
          ("first_sample_index", prop(row, "sample_index")),
          ("first_timestamp_ms", prop(row, "timestamp_ms")),
          ("last_timestamp_ms", prop(row, "timestamp_ms")),
          ("last_sample_index", prop(row, "sample_index")),
          ("sample_count", v(0)),
          ("min", value),
          ("max", value),
        ])
        episode
      })
      |> ignore
    }
    if truthy(episode) {
      put(episode, "last_timestamp_ms", prop(row, "timestamp_ms")) |> ignore
      put(episode, "last_sample_index", prop(row, "sample_index")) |> ignore
      ({
        let prior = prop(episode, "sample_count")
        put(
          episode,
          "sample_count",
          @host.add_sample(prop(episode, "sample_count"), v(1)),
        )
        |> ignore
        prior
      })
      |> ignore
      put(
        episode,
        "min",
        call(global_value("Math"), "min", [prop(episode, "min"), value]),
      )
      |> ignore
      put(
        episode,
        "max",
        call(global_value("Math"), "max", [prop(episode, "max"), value]),
      )
      |> ignore
    }
    call(samples, "push", [
      obj([
        ("sample_index", prop(row, "sample_index")),
        ("source_line", prop(row, "source_line")),
        ("timestamp_ms", prop(row, "timestamp_ms")),
        ("value", value),
        ("active", if truthy(active) { v(1) } else { v(0) }),
        ("segment", segment),
        ("gap_reset", reset),
      ]),
    ])
    |> ignore
  }
  close(v("recording-end"), absent) |> ignore
  return obj([
    ("format", v("moonrobo.telemetry-hysteresis.v1")),
    ("channel", channel),
    ("unit", unit),
    ("enter", enter),
    ("exit", exit),
    ("max_gap_ms", call(gap, "toString", [])),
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
    (
      "interpretation",
      v(
        "Recorded high-state classifier only; not physical state, safety, readiness, or incident qualification.",
      ),
    ),
    (
      "semantics",
      v(
        "Start inactive in every segment; enter at value >= enter; exit at value <= exit; retain state between levels. No interpolation or state propagation across gaps.",
      ),
    ),
    (
      "duration_semantics",
      v(
        "Observed span ends at the last active sample; boundary timestamp is the later exit or gap observation, never an inferred crossing.",
      ),
    ),
    (
      "unit_declaration",
      v("Caller-supplied source unit label; no conversion or calibration."),
    ),
    ("sample_count", prop(samples, "length")),
    ("segment_count", @host.add_sample(segment, v(1))),
    ("episode_count", prop(episodes, "length")),
    ("episodes", episodes),
    ("samples", samples),
  ])
}

///|
fn hysteresis_csv(report : V) -> V {
  return @host.add_sample(
    @host.add_sample(
      v("timestamp_ms,hysteresis_active,hysteresis_segment\n"),
      call(
        call(prop(report, "samples"), "map", [
          v((row : V) => {
            v(
              string(prop(row, "timestamp_ms")) +
              "," +
              string(prop(row, "active")) +
              "," +
              string(prop(row, "segment")),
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
  let group_4071 : V = args
  let input : V = opt(group_4071, "0")
  let rest : V = call(group_4071, "slice", [v(1)])
  if truthy(
      fallback(v(!truthy(input)), () => call(input, "startsWith", [v("--")])),
    ) {
    return throw_value(make(global_value("Error"), [usage.val]))
  }
  let options : V = obj([])
  let seen : V = make(global_value("Set"), [])
  let keys : V = make(global_value("Map"), [
    sequence([
      sequence([v("--channel"), v("channel")]),
      sequence([v("--unit"), v("unit")]),
      sequence([v("--enter"), v("enter")]),
      sequence([v("--exit"), v("exit")]),
      sequence([v("--max-gap-ms"), v("maxGapMs")]),
      sequence([v("--format"), v("format")]),
    ]),
  ])
  let mut i = v(0)
  while number(i) < @host.scalar(rest, "length") {
    let key : V = lookup(rest, i)
    i = @host.combine(i, v(1))
    let value : V = lookup(
      rest,
      {
        let old_index = i
        i = @host.combine(i, v(1))
        old_index
      },
    )
    if truthy(
        fallback(v(!truthy(call(keys, "has", [key]))), () => {
          call(seen, "has", [key])
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v("unknown or repeated option: " + string(key)),
        ]),
      )
    }
    call(seen, "add", [key]) |> ignore
    if truthy(
        fallback(v(same(value, undef())), () => {
          call(value, "startsWith", [v("--")])
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [v("missing value for " + string(key))]),
      )
    }
    put(
      options,
      string(call(keys, "get", [key])),
      if truthy(call(sequence([v("--enter"), v("--exit")]), "includes", [key])) {
        invoke(prop(prop(api_bindings, "dependency_3"), "numeric"), [value, key])
      } else {
        value
      },
    )
    |> ignore
  }
  let format : V = coalesce(prop(options, "format"), () => v("json"))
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
      make(global_value("Error"), [v("recording exceeds 4 MiB")]),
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
  let report : V = hysteresis(text, options)
  return if truthy(v(same(format, v("csv")))) {
    hysteresis_csv(report)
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
  usage.val = v(
    "node scripts/telemetry-hysteresis.mjs INPUT.csv --channel NAME --unit UNIT --enter NUMBER --exit NUMBER --max-gap-ms MS [--format json|csv]",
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
    ("hysteresis", v(hysteresis)),
    ("hysteresisCsv", v(hysteresis_csv)),
    ("main", v(main_value)),
  ])
}
