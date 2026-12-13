///|
using @host {
  type V,
  v,
  prop,
  global_value,
  opt,
  call,
  invoke,
  truthy,
  number,
  same,
  combine,
  obj,
  sequence,
  fallback,
  then_value,
  default_value,
  scalar,
  throw_value,
  absent,
}

///|
fn estimate_rate(points : V) -> V {
  let phase : V = v(
    number(opt(call(points, "at", [v(-1.0)]), "iteration")) >= 500.0,
  )
  let rows : V = call(points, "filter", [
    v((p : V) => {
      then_value(v(same(v(number(prop(p, "iteration")) >= 500.0), phase)), () => {
        call(global_value("Number"), "isFinite", [
          call(global_value("Date"), "parse", [prop(p, "at")]),
        ])
      })
    }),
  ])
  let end : V = call(rows, "at", [v(-1.0)])
  if truthy(v(!truthy(end))) {
    return absent
  }
  let start : V = call(rows, "find", [
    v((p : V) => {
      then_value(
        v(
          number(prop(end, "iteration")) - number(prop(p, "iteration")) >= 100.0,
        ),
        () => {
          v(
            number(call(global_value("Date"), "parse", [prop(end, "at")])) -
            number(call(global_value("Date"), "parse", [prop(p, "at")])) >=
            60000.0,
          )
        },
      )
    }),
  ])
  return if truthy(start) {
    v(
      (
        number(call(global_value("Date"), "parse", [prop(end, "at")])) -
        number(call(global_value("Date"), "parse", [prop(start, "at")]))
      ) /
      (number(prop(end, "iteration")) - number(prop(start, "iteration"))) /
      1000.0,
    )
  } else {
    absent
  }
}

///|
fn chart_points(points : V, arg_1 : V) -> V {
  let max : V = default_value(arg_1, () => v(160))
  let valid : V = call(points, "filter", [
    v((p : V) => {
      then_value(
        call(global_value("Number"), "isInteger", [prop(p, "iteration")]),
        () => call(global_value("Number"), "isFinite", [prop(p, "world_loss")]),
      )
    }),
  ])
  if truthy(v(scalar(valid, "length") <= number(max))) {
    return valid
  }
  let result_value : V = sequence([])
  for i = v(0); truthy(v(number(i) < number(max))); i = v(number(i) + 1.0) {
    let chunk : V = call(valid, "slice", [
      call(global_value("Math"), "floor", [
        v(number(i) * scalar(valid, "length") / number(max)),
      ]),
      call(global_value("Math"), "floor", [
        v(number(combine(i, v(1))) * scalar(valid, "length") / number(max)),
      ]),
    ])
    call(result_value, "push", [
      obj([
        ("iteration", prop(call(chunk, "at", [v(-1.0)]), "iteration")),
        (
          "world_loss",
          v(
            number(
              call(chunk, "reduce", [
                v((sum : V, p : V) => combine(sum, prop(p, "world_loss"))),
                v(0),
              ]),
            ) /
            scalar(chunk, "length"),
          ),
        ),
      ]),
    ])
    |> ignore
  }
  return result_value
}

///|
fn validate_status(data : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    v(
                      !same(
                        prop(data, "format"),
                        v("moonrobo.e1-showcase-status.v1"),
                      ),
                    ),
                    () => {
                      v(
                        !truthy(
                          call(global_value("Number"), "isInteger", [
                            prop(data, "iteration"),
                          ]),
                        ),
                      )
                    },
                  ),
                  () => v(number(prop(data, "iteration")) < 0.0),
                ),
                () => v(number(prop(data, "iteration")) > 14000.0),
              ),
              () => v(!same(prop(data, "target_iterations"), v(14000))),
            ),
            () => {
              v(
                !truthy(
                  call(global_value("Number"), "isFinite", [
                    call(global_value("Date"), "parse", [
                      prop(data, "observed_at"),
                    ]),
                  ]),
                ),
              )
            },
          ),
          () => {
            v(
              !truthy(
                call(global_value("Array"), "isArray", [prop(data, "points")]),
              ),
            )
          },
        ),
        () => {
          v(
            !truthy(
              call(
                sequence([
                  v("running"),
                  v("completed"),
                  v("stopped"),
                  v("failed"),
                ]),
                "includes",
                [prop(data, "state")],
              ),
            ),
          )
        },
      ),
    ) {
    return throw_value(invoke(global_value("Error"), [v("无效训练状态")]))
  }
  return data
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([
    ("estimateRate", v(estimate_rate)),
    ("chartPoints", v(chart_points)),
    ("validateStatus", v(validate_status)),
  ])
}
