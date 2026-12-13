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
  truthy,
  number,
  same,
  combine,
  obj,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  type_name,
  scalar,
  throw_value,
}

///|
fn inspect_results(data : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(
            v(!same(opt(data, "format"), v("moonrobo.results-site-smoke.v1"))),
            () => v(!same(prop(data, "training_started"), v(false))),
          ),
          () => v(!same(prop(data, "physical_execution_allowed"), v(false))),
        ),
        () => {
          v(
            !truthy(
              call(global_value("Array"), "isArray", [prop(data, "experiments")]),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("结果包格式不匹配，请重新运行只读 smoke。"),
      ]),
    )
  }
  let evaluation : V = prop(data, "evaluation")
  if truthy(
      fallback(
        fallback(
          v(
            !truthy(
              call(global_value("Array"), "isArray", [
                opt(evaluation, "per_clip"),
              ]),
            ),
          ),
          () => {
            v(
              !same(
                prop(evaluation, "n_clips"),
                prop(prop(evaluation, "per_clip"), "length"),
              ),
            )
          },
        ),
        () => v(!same(prop(evaluation, "benchmark_complete"), v(true))),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [v("动作评测不完整。")]),
    )
  }
  let ids : V = make(global_value("Set"), [])
  for row in entries(prop(evaluation, "per_clip")) {
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(call(ids, "has", [prop(row, "clip_id")]), () => {
                      v(
                        !truthy(
                          call(global_value("Number"), "isFinite", [
                            prop(row, "normalized_return"),
                          ]),
                        ),
                      )
                    }),
                    () => {
                      v(
                        !truthy(
                          call(global_value("Number"), "isInteger", [
                            prop(row, "expected_steps"),
                          ]),
                        ),
                      )
                    },
                  ),
                  () => v(number(prop(row, "expected_steps")) <= 0.0),
                ),
                () => {
                  v(
                    !truthy(
                      call(global_value("Number"), "isInteger", [
                        prop(row, "executed_steps"),
                      ]),
                    ),
                  )
                },
              ),
              () => v(number(prop(row, "executed_steps")) < 0.0),
            ),
            () => {
              v(
                number(prop(row, "executed_steps")) >
                number(prop(row, "expected_steps")),
              )
            },
          ),
          () => v(!same(v(type_name(prop(row, "failed"))), v("boolean"))),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [v("逐动作记录无效。")]),
      )
    }
    call(ids, "add", [prop(row, "clip_id")]) |> ignore
  }
  if truthy(
      v(
        !same(
          prop(evaluation, "n_failed"),
          prop(
            call(prop(evaluation, "per_clip"), "filter", [
              v((row : V) => prop(row, "failed")),
            ]),
            "length",
          ),
        ),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("失败计数与逐动作记录不一致。"),
      ]),
    )
  }
  return data
}

///|
let motion_group : Ref[V] = Ref(undef())

///|
fn failure_groups(clips : V) -> V {
  let groups : V = make(global_value("Map"), [])
  for clip in entries(clips) {
    let name : V = invoke(motion_group.val, [prop(clip, "clip_id")])
    let group : V = fallback(call(groups, "get", [name]), () => {
      obj([("name", name), ("count", v(0)), ("failed", v(0))])
    })
    ({
      let prior = prop(group, "count")
      put(group, "count", combine(prop(group, "count"), v(1))) |> ignore
      prior
    })
    |> ignore
    put(
      group,
      "failed",
      combine(
        prop(group, "failed"),
        invoke(global_value("Number"), [prop(clip, "failed")]),
      ),
    )
    |> ignore
    call(groups, "set", [name, group]) |> ignore
  }
  return call(
    sequence(
      spread([
        v(call(global_value("Array"), "from", [call(groups, "values", [])])),
      ]).cast(),
    ),
    "sort",
    [v((a : V, b : V) => v(scalar(b, "count") - scalar(a, "count")))],
  )
}

///|
fn filter_experiments(
  experiments : V,
  query : V,
  mode : V,
  replay_ids : V,
) -> V {
  let search : V = call(call(query, "toLowerCase", []), "trim", [])
  return call(experiments, "filter", [
    v((e : V) => {
      then_value(
        call(call(prop(e, "experiment_id"), "toLowerCase", []), "includes", [
          search,
        ]),
        () => {
          fallback(
            fallback(
              fallback(
                fallback(v(!truthy(mode)), () => {
                  then_value(v(same(mode, v("replay"))), () => {
                    call(replay_ids, "includes", [prop(e, "experiment_id")])
                  })
                }),
                () => {
                  then_value(v(same(mode, v("failed"))), () => {
                    call(prop(e, "candidates"), "some", [
                      v((c : V) => {
                        v(same(prop(c, "producer_qualified"), v(false)))
                      }),
                    ])
                  })
                },
              ),
              () => {
                then_value(v(same(mode, v("pass"))), () => {
                  call(prop(e, "candidates"), "some", [
                    v((c : V) => v(same(prop(c, "producer_qualified"), v(true)))),
                  ])
                })
              },
            ),
            () => {
              then_value(v(same(mode, v("full"))), () => {
                v(same(prop(prop(e, "candidates"), "length"), v(0)))
              })
            },
          )
        },
      )
    }),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  motion_group.val = v((id : V) => {
    call(invoke(global_value("String"), [id]), "replace", [
      make(global_value("RegExp"), [v("[0-9].*$"), v("")]),
      v(""),
    ])
  })
  obj([
    ("inspectResults", v(inspect_results)),
    ("motionGroup", motion_group.val),
    ("failureGroups", v(failure_groups)),
    ("filterExperiments", v(filter_experiments)),
  ])
}
