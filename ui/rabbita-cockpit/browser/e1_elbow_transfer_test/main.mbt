///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  lookup,
  truthy,
  number,
  combine,
  obj,
  merge,
  sequence,
  spread,
  then_value,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "elbow-only preview uses the commissioning endpoints and smooth exact return",
    ),
    v(() => {
      let args : V = sequence([
        v(-1.9),
        v(-2.4),
        v(
          -1.4477981791899937 * 180.0 / number(prop(global_value("Math"), "PI")),
        ),
        v(
          -0.5434064639344343 * 180.0 / number(prop(global_value("Math"), "PI")),
        ),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(
          prop(prop(api_bindings, "dependency_2"), "elbowTransferPair"),
          spread([
            sequence([v(0)]),
            v(call(global_value("Array"), "from", [args])),
          ]).cast(),
        ),
        call(args, "slice", [v(0), v(2)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(
          prop(prop(api_bindings, "dependency_2"), "elbowTransferPair"),
          spread([
            sequence([v(3000)]),
            v(call(global_value("Array"), "from", [args])),
          ]).cast(),
        ),
        call(args, "slice", [v(2)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(
          prop(prop(api_bindings, "dependency_2"), "elbowTransferPair"),
          spread([
            sequence([v(3100)]),
            v(call(global_value("Array"), "from", [args])),
          ]).cast(),
        ),
        call(args, "slice", [v(2)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(
          prop(prop(api_bindings, "dependency_2"), "elbowTransferPair"),
          spread([
            sequence([prop(prop(api_bindings, "dependency_2"), "TRANSFER_LAST")]),
            v(call(global_value("Array"), "from", [args])),
          ]).cast(),
        ),
        call(args, "slice", [v(0), v(2)]),
      ])
      |> ignore
      let mut previous : V = call(args, "slice", [v(0), v(2)])
      for i = v(1)
          truthy(
           v(
             number(i) <=
             number(prop(prop(api_bindings, "dependency_2"), "TRANSFER_LAST")),
           ),
         )
          i = v(number(i) + 1.0) {
        let actual : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "elbowTransferPair"),
          spread([sequence([i]), v(call(global_value("Array"), "from", [args]))]).cast(),
        )
        call(actual, "forEach", [
          v((value : V, j : V) => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              then_value(
                v(
                  number(value) >=
                  number(
                    call(global_value("Math"), "min", [
                      lookup(args, j),
                      lookup(args, combine(j, v(2))),
                    ]),
                  ) -
                  1.0e-9,
                ),
                () => {
                  v(
                    number(value) <=
                    number(
                      combine(
                        call(global_value("Math"), "max", [
                          lookup(args, j),
                          lookup(args, combine(j, v(2))),
                        ]),
                        v(1.0e-9),
                      ),
                    ),
                  )
                },
              ),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(number(value) - number(lookup(previous, j))),
                  ]),
                ) <=
                number(
                  combine(
                    v(
                      number(
                        call(global_value("Math"), "abs", [
                          v(
                            number(lookup(args, combine(j, v(2)))) -
                            number(lookup(args, j)),
                          ),
                        ]),
                      ) *
                      1.875 /
                      60.0 *
                      0.02,
                    ),
                    v(1.0e-9),
                  ),
                ),
              ),
            ])
            |> ignore
            undef()
          }),
        ])
        |> ignore
        ({
          previous = actual
          previous
        })
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  obj([])
}
