///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  make,
  put,
  lookup,
  truthy,
  number,
  same,
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  type_name,
  throw_value,
  absent,
}

///|
fn validate_edges(edges : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(
            v(!truthy(call(global_value("Array"), "isArray", [edges]))),
            () => v(@host.before(prop(edges, "length"), v(2))),
          ),
          () => v(@host.before(v(65), prop(edges, "length"))),
        ),
        () => {
          call(edges, "some", [
            v((v_value : V, i : V) => {
              fallback(
                fallback(v(!same(v(type_name(v_value)), v("number"))), () => {
                  v(
                    !truthy(call(global_value("Number"), "isFinite", [v_value])),
                  )
                }),
                () => {
                  then_value(v(@host.before(v(0), i)), () => {
                    v(
                      @host.through(
                        v_value,
                        lookup(edges, @host.subtract_sample(i, v(1))),
                      ),
                    )
                  })
                },
              )
            }),
          ])
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("edges: supply 2 to 65 strictly increasing finite numbers"),
      ]),
    )
  }
  undef()
}

///|
fn histogram(values : V, edges : V) -> V {
  let bins : V = call(call(edges, "slice", [v(0), v(-number(v(1)))]), "map", [
    v((lower : V, i : V) => {
      obj([
        ("lower", lower),
        ("upper", lookup(edges, @host.add_sample(i, v(1)))),
        (
          "upper_inclusive",
          v(same(i, @host.subtract_sample(prop(edges, "length"), v(2)))),
        ),
        ("count", v(0)),
      ])
    }),
  ])
  let mut underflow : V = v(0)
  let mut overflow : V = v(0)
  for value in entries(values) {
    if truthy(v(@host.before(value, lookup(edges, v(0))))) {
      ({
        let prior = underflow
        ({
          underflow = @host.add_sample(underflow, v(1))
          underflow
        })
        |> ignore
        prior
      })
      |> ignore
    } else if truthy(
        v(@host.before(call(edges, "at", [v(-number(v(1)))]), value)),
      ) {
      ({
        let prior = overflow
        ({
          overflow = @host.add_sample(overflow, v(1))
          overflow
        })
        |> ignore
        prior
      })
      |> ignore
    } else {
      ({
        let prior = prop(
          call(bins, "find", [
            v((bin : V) => {
              then_value(v(@host.through(prop(bin, "lower"), value)), () => {
                fallback(v(@host.before(value, prop(bin, "upper"))), () => {
                  then_value(prop(bin, "upper_inclusive"), () => {
                    v(same(value, prop(bin, "upper")))
                  })
                })
              })
            }),
          ]),
          "count",
        )
        put(
          call(bins, "find", [
            v((bin : V) => {
              then_value(v(@host.through(prop(bin, "lower"), value)), () => {
                fallback(v(@host.before(value, prop(bin, "upper"))), () => {
                  then_value(prop(bin, "upper_inclusive"), () => {
                    v(same(value, prop(bin, "upper")))
                  })
                })
              })
            }),
          ]),
          "count",
          @host.add_sample(
            prop(
              call(bins, "find", [
                v((bin : V) => {
                  then_value(v(@host.through(prop(bin, "lower"), value)), () => {
                    fallback(v(@host.before(value, prop(bin, "upper"))), () => {
                      then_value(prop(bin, "upper_inclusive"), () => {
                        v(same(value, prop(bin, "upper")))
                      })
                    })
                  })
                }),
              ]),
              "count",
            ),
            v(1),
          ),
        )
        |> ignore
        prior
      })
      |> ignore
    }
  }
  let sorted : V = call(
    sequence(spread([v(call(global_value("Array"), "from", [values]))]).cast()),
    "sort",
    [v((a : V, b : V) => @host.subtract_sample(a, b))],
  )
  return obj([
    ("underflow", underflow),
    ("overflow", overflow),
    (
      "bins",
      call(bins, "map", [
        v((bin : V) => {
          merge([
            obj([]),
            bin,
            obj([
              (
                "fraction_of_selected_samples",
                if truthy(prop(values, "length")) {
                  v(number(prop(bin, "count")) / number(prop(values, "length")))
                } else {
                  absent
                },
              ),
            ]),
          ])
        }),
      ]),
    ),
    (
      "quantiles",
      call(sequence([v(0), v(25), v(50), v(75), v(90), v(95), v(100)]), "map", [
        v((percentile : V) => {
          obj([
            ("percentile", percentile),
            (
              "value",
              if truthy(prop(sorted, "length")) {
                lookup(
                  sorted,
                  call(global_value("Math"), "max", [
                    v(0),
                    @host.subtract_sample(
                      call(global_value("Math"), "ceil", [
                        @host.multiply_sample(
                          v(number(percentile) / number(v(100))),
                          prop(sorted, "length"),
                        ),
                      ]),
                      v(1),
                    ),
                  ]),
                )
              } else {
                absent
              },
            ),
          ])
        }),
      ]),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([("validateEdges", v(validate_edges)), ("histogram", v(histogram))])
}
