///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  put,
  lookup,
  truthy,
  string,
  number,
  obj,
  merge,
  sequence,
  entries,
  spread,
}

///|
let api_bindings : V = obj([])

///|
let names : Ref[V] = Ref(undef())

///|
let pose : Ref[V] = Ref(undef())

///|
fn fixture() -> V {
  let frames : V = call(sequence([v(0), v(20)]), "map", [
    v((at_ms : V) => {
      obj([
        ("at_ms", at_ms),
        ("phase", if truthy(at_ms) { v("policy") } else { v("baseline") }),
        ("authority", if truthy(at_ms) { v(0.25) } else { v(0) }),
        ("raw", invoke(pose.val, [])),
        ("applied", invoke(pose.val, [])),
        ("measured", invoke(pose.val, [])),
      ])
    }),
  ])
  put(prop(lookup(frames, v(1)), "raw"), string(v(23)), v(-0.8)) |> ignore
  put(prop(lookup(frames, v(1)), "applied"), string(v(23)), v(-0.1)) |> ignore
  put(prop(lookup(frames, v(1)), "raw"), string(v(7)), v(0.5)) |> ignore
  return obj([
    ("format", v("moonrobo.e1-actor-policy-replay.v1")),
    ("published", v(false)),
    ("source_kind", v("recorded-input")),
    ("model_id", call(v("a"), "repeat", [v(64)])),
    (
      "names",
      sequence(
        spread([v(call(global_value("Array"), "from", [names.val]))]).cast(),
      ),
    ),
    ("step_ms", v(20)),
    ("fixed_motor_records", v(22)),
    ("maximum_authority", v(0.25)),
    ("frames", frames),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  names.val = call(global_value("Array"), "from", [
    obj([("length", v(23))]),
    v((__value : V, i : V) => v("joint_" + string(i))),
  ])
  put(names.val, string(v(16)), v("l_arm_elbow_pitch_joint")) |> ignore
  put(names.val, string(v(21)), v("r_arm_elbow_pitch_joint")) |> ignore
  pose.val = v(() => {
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
            call(invoke(global_value("Array"), [v(23)]), "fill", [v(0)]),
          ]),
        ),
      ]).cast(),
    )
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "inference replay distinguishes raw targets applied candidates and historical measurements",
    ),
    v(() => {
      let tape : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "parsePolicyReplay"),
        [fixture(), names.val],
      )
      let curves : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "policyCurves"),
        [tape, v(16)],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(curves, "length"),
        v(3),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        v(
          number(lookup(lookup(curves, v(0)), v(1))) <
          number(lookup(lookup(curves, v(1)), v(1))),
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        lookup(lookup(curves, v(2)), v(1)),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        lookup(
          lookup(
            invoke(prop(prop(api_bindings, "dependency_2"), "policyCurves"), [
              tape,
              v(0),
            ]),
            v(1),
          ),
          v(1),
        ),
        v(0),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "inference replay rejects false publication provenance changed legs and missing model ticks",
    ),
    v(() => {
      for
        corrupt in entries(
          sequence([
            v((t : V) => put(t, "published", v(true))),
            v((t : V) => put(t, "source_kind", v("live"))),
            v((t : V) => put(t, "model_id", v("unknown"))),
            v((t : V) => {
              put(
                prop(lookup(prop(t, "frames"), v(1)), "applied"),
                string(v(7)),
                v(0.001),
              )
            }),
            v((t : V) => put(lookup(prop(t, "frames"), v(1)), "at_ms", v(40))),
            v((t : V) => {
              put(lookup(prop(t, "frames"), v(1)), "authority", v(0.5))
            }),
            v((t : V) => {
              put(lookup(prop(t, "frames"), v(0)), "authority", v(0.1))
            }),
          ]),
        ) {
        let tape : V = fixture()
        invoke(corrupt, [tape]) |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
          v(() => {
            invoke(
              prop(prop(api_bindings, "dependency_2"), "parsePolicyReplay"),
              [tape, names.val],
            )
          }),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  obj([])
}
