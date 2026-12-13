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
  number,
  combine,
  obj,
  merge,
  sequence,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "exported smoke keeps complete failed motions, signed returns and provenance",
      ),
      v(() => {
        promise(() => {
          let report : V = {
            let arguments : FixedArray[V] = [
              call(global_value("JSON"), "parse", [
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    make(global_value("URL"), [
                      v("./public/results/smoke.json"),
                      prop(prop(api_bindings, "meta"), "url"),
                    ]),
                    v("utf8"),
                  ])
                }),
              ]),
            ]
            @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_3"), "inspectResults"),
                arguments,
              )
            })
          }
          let groups : V = @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "failureGroups"), [
              prop(prop(report, "evaluation"), "per_clip"),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(groups, "reduce", [
                v((n : V, g : V) => combine(n, prop(g, "count"))),
                v(0),
              ]),
              prop(prop(report, "evaluation"), "n_clips"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(groups, "reduce", [
                v((n : V, g : V) => combine(n, prop(g, "failed"))),
                v(0),
              ]),
              prop(prop(report, "evaluation"), "n_failed"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(report, "training_started"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              call(prop(report, "sources"), "every", [
                v((source : V) => {
                  call(
                    make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("")]),
                    "test",
                    [prop(source, "sha256")],
                  )
                }),
              ]),
            ])
          })
          |> ignore
          let changed : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [report])
          })
          @host.checked(() => {
            put(
              lookup(prop(prop(changed, "evaluation"), "per_clip"), v(0)),
              "normalized_return",
              v(-0.25),
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_3"),
                          "inspectResults",
                        ),
                        [changed],
                      ),
                      "evaluation",
                    ),
                    "per_clip",
                  ),
                  v(0),
                ),
                "normalized_return",
              ),
              v(-0.25),
            ])
          })
          |> ignore
          ({
            let prior = prop(prop(changed, "evaluation"), "n_failed")
            put(
              prop(changed, "evaluation"),
              "n_failed",
              v(
                number(prop(prop(changed, "evaluation"), "n_failed")) -
                number(v(1)),
              ),
            )
            |> ignore
            prior
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "throws",
              [
                v(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "inspectResults"),
                    [changed],
                  )
                }),
                make(global_value("RegExp"), [v("计数"), v("")]),
              ],
            )
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v(
        "experiment filters retain zero-candidate evaluations and do not infer qualification",
      ),
      v(() => {
        let experiments : V = sequence([
          obj([
            ("experiment_id", v("aligned-smoke")),
            ("candidates", sequence([])),
          ]),
          obj([
            ("experiment_id", v("recorded-failure")),
            ("candidates", sequence([obj([("producer_qualified", v(false))])])),
          ]),
          obj([
            ("experiment_id", v("recorded-pass")),
            ("candidates", sequence([obj([("producer_qualified", v(true))])])),
          ]),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          invoke(
            prop(prop(api_bindings, "dependency_3"), "filterExperiments"),
            [experiments, v(""), v("full"), sequence([])],
          ),
          sequence([lookup(experiments, v(0))]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          invoke(
            prop(prop(api_bindings, "dependency_3"), "filterExperiments"),
            [experiments, v("recorded"), v("pass"), sequence([])],
          ),
          sequence([lookup(experiments, v(2))]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          invoke(
            prop(prop(api_bindings, "dependency_3"), "filterExperiments"),
            [
              experiments,
              v("failure"),
              v("replay"),
              sequence([v("recorded-failure")]),
            ],
          ),
          sequence([lookup(experiments, v(1))]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_3"), "filterExperiments"),
              [experiments, v("<script>"), v(""), sequence([])],
            ),
            "length",
          ),
          v(0),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    obj([])
  })
}
