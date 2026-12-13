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
  lookup,
  truthy,
  number,
  combine,
  obj,
  merge,
  sequence,
  entries,
  then_value,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("preview matches the raised, alternating drop, and exact return poses"),
    v(() => {
      for
        element_244 in entries(
          sequence([
            sequence([v(0), sequence([v(-10.0), v(-12.0)])]),
            sequence([v(3000), sequence([v(-90.0), v(-90.0)])]),
            sequence([v(3500), sequence([v(-60.0), v(-90.0)])]),
            sequence([v(4300), sequence([v(-90.0), v(-60.0)])]),
            sequence([v(5100), sequence([v(-60.0), v(-90.0)])]),
            sequence([v(5900), sequence([v(-90.0), v(-60.0)])]),
            sequence([v(6300), sequence([v(-90.0), v(-90.0)])]),
            sequence([
              prop(prop(api_bindings, "dependency_2"), "RAISED_LAST"),
              sequence([v(-10.0), v(-12.0)]),
            ]),
          ]),
        ) {
        let group_244 : V = element_244
        let frame : V = opt(group_244, "0")
        let pair : V = opt(group_244, "1")
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          invoke(prop(prop(api_bindings, "dependency_2"), "raisedPair"), [
            frame,
            v(-10.0),
            v(-12.0),
          ]),
          pair,
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        invoke(prop(prop(api_bindings, "dependency_2"), "raisedPhase"), [
          v(3500),
        ]),
        make(global_value("RegExp"), [v("左肘"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
        invoke(prop(prop(api_bindings, "dependency_2"), "raisedPhase"), [
          v(4300),
        ]),
        make(global_value("RegExp"), [v("右肘"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("all preview samples stay in travel and change smoothly between phases"),
    v(() => {
      let mut prior : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "raisedPair"),
        [v(0), v(-10.0), v(-12.0)],
      )
      for i = v(1)
          truthy(
           v(
             number(i) <=
             number(prop(prop(api_bindings, "dependency_2"), "RAISED_LAST")),
           ),
         )
          i = v(number(i) + 1.0) {
        let pair : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "raisedPair"),
          [i, v(-10.0), v(-12.0)],
        )
        call(pair, "forEach", [
          v((angle : V, side : V) => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              then_value(v(number(angle) >= -90.0), () => {
                v(number(angle) <= -10.0)
              }),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(number(angle) - number(lookup(prior, side))),
                  ]),
                ) <=
                number(
                  combine(
                    v(
                      30.0 *
                      number(prop(global_value("Math"), "PI")) /
                      16.0 *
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
          prior = pair
          prior
        })
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  obj([])
}
