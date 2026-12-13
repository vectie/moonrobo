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
  truthy,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  absent,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  invoke(prop(prop(api_bindings, "dependency_0"), "test"), [
    v("throughput uses timestamp groups and excludes world-only warm-up"),
    v(() => {
      let start : V = call(global_value("Date"), "parse", [
        v("2026-11-10T16:00:00Z"),
      ])
      let points : V = call(global_value("Array"), "from", [
        obj([("length", v(800))]),
        v((__value : V, i : V) => {
          obj([
            ("iteration", combine(i, v(1))),
            (
              "at",
              call(
                make(global_value("Date"), [
                  combine(
                    start,
                    if truthy(v(number(i) < 499.0)) {
                      v(
                        number(
                          call(global_value("Math"), "floor", [
                            v(number(i) / 10.0),
                          ]),
                        ) *
                        17000.0,
                      )
                    } else {
                      combine(
                        v(850000),
                        v(
                          number(
                            call(global_value("Math"), "floor", [
                              v((number(i) - 499.0) / 10.0),
                            ]),
                          ) *
                          30000.0,
                        ),
                      )
                    },
                  ),
                ]),
                "toISOString",
                [],
              ),
            ),
          ])
        }),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(
                number(
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "estimateRate"),
                    [points],
                  ),
                ) -
                3.0,
              ),
            ]),
          ) <
          0.05,
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "estimateRate"), [
          call(points, "slice", [v(0), v(10)]),
        ]),
        absent,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "estimateRate"), [
          sequence([]),
        ]),
        absent,
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "test"), [
    v("chart reduction preserves bucket means and the final iteration"),
    v(() => {
      let points : V = call(global_value("Array"), "from", [
        obj([("length", v(400))]),
        v((__value : V, i : V) => {
          obj([
            ("iteration", combine(i, v(1))),
            (
              "world_loss",
              if truthy(v(number(i).mod(2.0))) {
                v(2)
              } else {
                v(0)
              },
            ),
          ])
        }),
      ])
      let chart : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "chartPoints"),
        [points, v(20)],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(chart, "length"),
        v(20),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(call(chart, "at", [v(-1.0)]), "iteration"),
        v(400),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(chart, "every", [
          v((p : V) => v(same(prop(p, "world_loss"), v(1)))),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(prop(prop(api_bindings, "dependency_2"), "chartPoints"), [
          sequence([
            obj([("iteration", v(1)), ("world_loss", global_value("NaN"))]),
          ]),
        ]),
        sequence([]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "test"), [
    v("status rejects invalid progress and dates"),
    v(() => {
      let base : V = obj([
        ("format", v("moonrobo.e1-showcase-status.v1")),
        ("iteration", v(500)),
        ("target_iterations", v(14000)),
        ("observed_at", v("2026-11-10T16:00:00Z")),
        ("points", sequence([])),
        ("state", v("running")),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "validateStatus"), [
          base,
        ]),
        base,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "validateStatus"), [
            merge([obj([]), base, obj([("iteration", v(14001))])]),
          ])
        }),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "validateStatus"), [
            merge([obj([]), base, obj([("observed_at", v("unavailable"))])]),
          ])
        }),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "validateStatus"), [
            merge([obj([]), base, obj([("state", v("imagined"))])]),
          ])
        }),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
