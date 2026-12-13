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
  sequence,
  fallback,
  type_name,
  throw_value,
}

///|
let k_max_time : Ref[V] = Ref(undef())

///|
let decimal : Ref[V] = Ref(undef())

///|
fn numeric(text : V, label : V) -> V {
  if truthy(
      fallback(v(!truthy(call(decimal.val, "test", [text]))), () => {
        v(
          !truthy(
            call(global_value("Number"), "isFinite", [
              invoke(global_value("Number"), [text]),
            ]),
          ),
        )
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(string(label) + ": expected finite decimal number"),
      ]),
    )
  }
  return invoke(global_value("Number"), [text])
}

///|
fn time(text : V, label : V) -> V {
  if truthy(
      fallback(
        v(
          !truthy(
            call(make(global_value("RegExp"), [v("^\\d+$"), v("")]), "test", [
              text,
            ]),
          ),
        ),
        () => {
          v(
            @host.exceeds(
              k_max_time.val,
              invoke(global_value("BigInt"), [text]),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(string(label) + ": expected nonnegative Int64 milliseconds"),
      ]),
    )
  }
  return invoke(global_value("BigInt"), [text])
}

///|
fn label(text : V, name : V) -> V {
  if truthy(
      fallback(
        fallback(v(!same(v(type_name(text)), v("string"))), () => {
          v(!truthy(call(text, "trim", [])))
        }),
        () => {
          call(
            make(global_value("RegExp"), [v("[\\x00-\\x1f\\x7f]"), v("")]),
            "test",
            [text],
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(string(name) + ": expected nonblank printable label"),
      ]),
    )
  }
  return text
}

///|
fn parse_recording(text : V) -> V {
  let lines : V = call(text, "split", [v("\n")])
  let mut channels : V = undef()
  let mut previous : V = v(-1L)
  let rows : V = sequence([])
  for index = v(0)
      truthy(v(@host.before(index, prop(lines, "length"))))
      index = v(number(index) + 1.0) {
    let line : V = call(lookup(lines, index), "trim", [])
    if truthy(v(!truthy(line))) {
      continue
    }
    let where_value : V = v("line " + string(@host.add_sample(index, v(1))))
    if truthy(call(line, "includes", [v("\"")])) {
      return throw_value(
        make(global_value("Error"), [
          v(string(where_value) + ": quoted CSV is unsupported"),
        ]),
      )
    }
    let fields : V = call(call(line, "split", [v(",")]), "map", [
      v((value : V) => call(value, "trim", [])),
    ])
    if truthy(v(!truthy(channels))) {
      if truthy(
          fallback(v(!same(lookup(fields, v(0)), v("timestamp_ms"))), () => {
            v(@host.before(prop(fields, "length"), v(2)))
          }),
        ) {
        return throw_value(
          make(global_value("Error"), [
            v(string(where_value) + ": expected timestamp_ms and channels"),
          ]),
        )
      }
      ({
        channels = call(fields, "slice", [v(1)])
        channels
      })
      |> ignore
      call(channels, "forEach", [v((value : V) => label(value, where_value))])
      |> ignore
      if truthy(
          fallback(call(channels, "includes", [v("timestamp_ms")]), () => {
            v(
              !same(
                prop(make(global_value("Set"), [channels]), "size"),
                prop(channels, "length"),
              ),
            )
          }),
        ) {
        return throw_value(
          make(global_value("Error"), [
            v(string(where_value) + ": duplicate or reserved channel"),
          ]),
        )
      }
      continue
    }
    if truthy(
        v(
          !same(
            prop(fields, "length"),
            @host.add_sample(prop(channels, "length"), v(1)),
          ),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v(string(where_value) + ": wrong column count"),
        ]),
      )
    }
    let timestamp : V = time(lookup(fields, v(0)), where_value)
    if truthy(v(@host.through(timestamp, previous))) {
      return throw_value(
        make(global_value("Error"), [
          v(string(where_value) + ": timestamps must strictly increase"),
        ]),
      )
    }
    ({
      previous = timestamp
      previous
    })
    |> ignore
    call(rows, "push", [
      obj([
        ("sample_index", prop(rows, "length")),
        ("source_line", @host.add_sample(index, v(1))),
        ("timestamp_ms", call(timestamp, "toString", [])),
        (
          "values",
          call(call(fields, "slice", [v(1)]), "map", [
            v((value : V) => numeric(value, where_value)),
          ]),
        ),
      ]),
    ])
    |> ignore
  }
  if truthy(v(!truthy(prop(rows, "length")))) {
    return throw_value(
      make(global_value("Error"), [
        v("recording must contain at least one sample"),
      ]),
    )
  }
  return obj([("channels", channels), ("rows", rows)])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  k_max_time.val = v(9223372036854775807L)
  decimal.val = make(global_value("RegExp"), [
    v("^[+-]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)(?:[eE][+-]?\\d+)?$"),
    v(""),
  ])
  obj([
    ("numeric", v(numeric)),
    ("time", v(time)),
    ("label", v(label)),
    ("parseRecording", v(parse_recording)),
  ])
}
