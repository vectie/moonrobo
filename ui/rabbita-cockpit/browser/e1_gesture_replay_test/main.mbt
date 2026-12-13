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
  put,
  lookup,
  string,
  number,
  obj,
  merge,
  sequence,
  spread,
}

///|
let api_bindings : V = obj([])

///|
let names : Ref[V] = Ref(undef())

///|
fn fixture() -> V {
  let pose : V = v((angle : V) => {
    sequence(
      spread([
        sequence([v(0)]),
        sequence([v(0)]),
        sequence([v(0.85)]),
        sequence([v(0)]),
        sequence([v(0)]),
        sequence([v(0)]),
        sequence([v(1)]),
        v(
          call(global_value("Array"), "from", [
            call(invoke(global_value("Array"), [v(23)]), "fill", [angle]),
          ]),
        ),
      ]).cast(),
    )
  })
  return obj([
    ("format", v("moonrobo.e1-gesture-replay.v1")),
    ("published", v(false)),
    ("step_ms", v(20)),
    ("reference_id", v("typing")),
    ("names", call(names.val, "slice", [])),
    (
      "frames",
      sequence([
        obj([
          ("at_ms", v(0)),
          ("reference", invoke(pose, [v(0.1)])),
          ("actor", invoke(pose, [v(0.5)])),
          ("measured", invoke(pose, [v(0.02)])),
        ]),
        obj([
          ("at_ms", v(40)),
          ("reference", invoke(pose, [v(0.2)])),
          ("actor", invoke(pose, [v(0.7)])),
          ("measured", invoke(pose, [v(0.03)])),
        ]),
      ]),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  names.val = call(global_value("Array"), "from", [
    obj([("length", v(23))]),
    v((__value : V, i : V) => v("joint-" + string(i))),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "replay retains separate reference, unsent actor target and measured channels",
    ),
    v(() => {
      let tape : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseGestureReplay"),
        [fixture(), names.val],
      )
      let group_789 : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "replayCurves"),
        [tape, v(5)],
      )
      let reference : V = opt(group_789, "0")
      let actor : V = opt(group_789, "1")
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(
                number(lookup(reference, v(0))) -
                0.1 * 180.0 / number(prop(global_value("Math"), "PI")),
              ),
            ]),
          ) <
          1.0e-10,
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(
                number(lookup(actor, v(1))) -
                0.7 * 180.0 / number(prop(global_value("Math"), "PI")),
              ),
            ]),
          ) <
          1.0e-10,
        ),
      ])
      |> ignore
      call(
        prop(prop(api_bindings, "dependency_1"), "default"),
        "notDeepEqual",
        [reference, actor],
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        lookup(prop(lookup(prop(tape, "frames"), v(0)), "measured"), v(12)),
        v(0.02),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("playback uses recorded sample times without inventing a missing frame"),
    v(() => {
      let tape : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parseGestureReplay"),
        [fixture(), names.val],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "replayFrameAt"), [
          tape,
          v(-1.0),
        ]),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "replayFrameAt"), [
          tape,
          v(20),
        ]),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "replayFrameAt"), [
          tape,
          v(40),
        ]),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "replayFrameAt"), [
          tape,
          v(1000),
        ]),
        v(1),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "replay rejects changed joint order, invalid data and contradictory sent metadata",
    ),
    v(() => {
      let changed : V = fixture()
      call(prop(changed, "names"), "reverse", []) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "parseGestureReplay"),
            [changed, names.val],
          )
        }),
      ])
      |> ignore
      let invalid : V = fixture()
      put(
        prop(lookup(prop(invalid, "frames"), v(0)), "actor"),
        string(v(8)),
        global_value("NaN"),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "parseGestureReplay"),
            [invalid, names.val],
          )
        }),
      ])
      |> ignore
      let repeated : V = fixture()
      put(lookup(prop(repeated, "frames"), v(1)), "at_ms", v(0)) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "parseGestureReplay"),
            [repeated, names.val],
          )
        }),
      ])
      |> ignore
      let sent : V = fixture()
      put(sent, "published", v(true)) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "parseGestureReplay"),
            [sent, names.val],
          )
        }),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
