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
  obj,
  merge,
  sequence,
  entries,
  spread,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let input : Ref[V] = Ref(undef())

///|
let text : Ref[V] = Ref(undef())

///|
let options : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  input.val = make(global_value("URL"), [
    v("../examples/telemetry/hysteresis-noisy.csv"),
    prop(prop(api_bindings, "meta"), "url"),
  ])
  text.val = invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
    input.val,
    v("utf8"),
  ])
  options.val = obj([
    ("channel", v("load")),
    ("unit", v("N")),
    ("enter", v(10)),
    ("exit", v(5)),
    ("maxGapMs", v("1000")),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "noise between levels stays in one episode; equality triggers transitions",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "hysteresis"),
        [text.val, options.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "samples"), "map", [v((s : V) => prop(s, "active"))]),
        sequence([
          v(0),
          v(1),
          v(1),
          v(1),
          v(1),
          v(0),
          v(0),
          v(1),
          v(0),
          v(1),
          v(1),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(r, "episodes"), "map", [
          v((e : V) => {
            sequence([
              prop(e, "first_timestamp_ms"),
              prop(e, "last_timestamp_ms"),
              prop(e, "observed_span_ms"),
              prop(e, "end_reason"),
              prop(e, "boundary_timestamp_ms"),
            ])
          }),
        ]),
        sequence([
          sequence([v("100"), v("400"), v("300"), v("exit-level"), v("500")]),
          sequence([v("700"), v("700"), v("0"), v("gap"), v("2000")]),
          sequence([v("2100"), v("2200"), v("100"), v("recording-end"), absent]),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "episodes"), v(0)), "sample_count"),
        v(4),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "episodes"), v(0)), "min"),
        v(7),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "episodes"), v(0)), "max"),
        v(10),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(r, "segment_count"),
        v(2),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "generated state CSV feeds existing numeric recording parser without losing timestamps",
    ),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "hysteresis"),
        [text.val, options.val],
      )
      let parsed : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "parseRecording"),
        [invoke(prop(prop(api_bindings, "dependency_4"), "hysteresisCsv"), [r])],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(parsed, "channels"),
        sequence([v("hysteresis_active"), v("hysteresis_segment")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(parsed, "rows"), "length"),
        v(11),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(parsed, "rows"), v(8)), "values"),
        sequence([v(0), v(1)]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("exact Int64 time and cutoff boundary; starts in dead band inactive"),
    v(() => {
      let r : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "hysteresis"),
        [
          v(
            "timestamp_ms,load\n9007199254740993,7\n9007199254740994,10\n9007199254741994,8\n9007199254742995,11\n",
          ),
          options.val,
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "episodes"), v(0)), "observed_span_ms"),
        v("1000"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "samples"), v(0)), "active"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "samples"), v(2)), "segment"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "samples"), v(3)), "segment"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(prop(r, "episodes"), v(1)), "first_timestamp_ms"),
        v("9007199254742995"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("no episodes and negative levels are supported"),
    v(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_4"), "hysteresis"), [
            v("timestamp_ms,load\n0,0\n"),
            options.val,
          ]),
          "episode_count",
        ),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(
          prop(
            invoke(prop(prop(api_bindings, "dependency_4"), "hysteresis"), [
              v("timestamp_ms,load\n0,-1\n1,-3\n2,-4\n"),
              merge([
                obj([]),
                options.val,
                obj([("enter", v(-2.0)), ("exit", v(-4.0))]),
              ]),
            ]),
            "samples",
          ),
          "map",
          [v((s : V) => prop(s, "active"))],
        ),
        sequence([v(1), v(1), v(0)]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("invalid settings and malformed unrelated source cells fail"),
    v(() => {
      for
        change in entries(
          sequence([
            obj([("enter", v(5))]),
            obj([("exit", global_value("NaN"))]),
            obj([("maxGapMs", v("0"))]),
            obj([("maxGapMs", v("1.5"))]),
            obj([("channel", v("absent"))]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "hysteresis"), [
              text.val,
              merge([obj([]), options.val, obj([]), change, obj([])]),
            ])
          }),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "hysteresis"), [
            v("timestamp_ms,load,other\n0,10,nope\n"),
            options.val,
          ])
        }),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "hysteresis"), [
            v("timestamp_ms,load\n1,10\n1,10\n"),
            options.val,
          ])
        }),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("actual CLI emits reusable CSV and errors without partial stdout"),
    v(() => {
      let cli : V = make(global_value("URL"), [
        v("./telemetry-hysteresis.mjs"),
        prop(prop(api_bindings, "meta"), "url"),
      ])
      let args : V = sequence([
        prop(cli, "pathname"),
        prop(input.val, "pathname"),
        v("--channel"),
        v("load"),
        v("--unit"),
        v("N"),
        v("--enter"),
        v("10"),
        v("--exit"),
        v("5"),
        v("--max-gap-ms"),
        v("1000"),
      ])
      let ok : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "spawnSync"),
        [
          prop(global_value("process"), "execPath"),
          sequence(
            spread([
              v(call(global_value("Array"), "from", [args])),
              sequence([v("--format")]),
              sequence([v("csv")]),
            ]).cast(),
          ),
          obj([("encoding", v("utf8"))]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(ok, "status"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(ok, "stderr"),
        v(""),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(ok, "stdout"),
        invoke(prop(prop(api_bindings, "dependency_4"), "hysteresisCsv"), [
          invoke(prop(prop(api_bindings, "dependency_4"), "hysteresis"), [
            text.val,
            options.val,
          ]),
        ]),
      ])
      |> ignore
      let bad : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "spawnSync"),
        [
          prop(global_value("process"), "execPath"),
          sequence(
            spread([
              v(call(global_value("Array"), "from", [args])),
              sequence([v("--enter")]),
              sequence([v("12")]),
            ]).cast(),
          ),
          obj([("encoding", v("utf8"))]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(bad, "status"),
        v(2),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(bad, "stdout"),
        v(""),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        prop(
          call(global_value("JSON"), "parse", [prop(bad, "stderr")]),
          "error",
        ),
        make(global_value("RegExp"), [v("repeated"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
