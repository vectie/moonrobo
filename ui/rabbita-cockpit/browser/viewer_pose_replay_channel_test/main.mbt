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
  lookup,
  string,
  number,
  obj,
  merge,
  sequence,
  spread,
  default_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let identity : Ref[V] = Ref(undef())

///|
let frame : Ref[V] = Ref(undef())

///|
fn fixture() -> V {
  return obj([
    ("format", v("moonrobo.pose-replay.v1")),
    ("experiment_id", v("recorded-experiment")),
    (
      "model",
      obj([
        ("id", v("robot")),
        ("sha256", call(v("0"), "repeat", [v(64)])),
        ("coordinate_system", v("right-handed-z-up")),
        (
          "bodies",
          sequence([
            obj([("id", v("0")), ("name", v("world")), ("parent_id", absent)]),
            obj([("id", v("1")), ("name", v("base")), ("parent_id", v("0"))]),
          ]),
        ),
        (
          "visuals",
          sequence([
            obj([
              ("id", v("base-shape")),
              ("body_id", v("1")),
              ("geometry", obj([("kind", v("sphere")), ("radius", v(0.1))])),
              ("local_position", sequence([v(0), v(0), v(0)])),
              (
                "local_quaternion_wxyz",
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [identity.val])),
                  ]).cast(),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    ),
    (
      "clips",
      sequence([
        obj([
          ("id", v("walk")),
          ("label", v("Walk")),
          (
            "tracks",
            sequence([
              obj([
                ("id", v("physical")),
                ("kind", v("physics")),
                (
                  "frames",
                  sequence([
                    invoke(frame.val, [v(0), v(0)]),
                    invoke(frame.val, [v(1), v(2)]),
                  ]),
                ),
              ]),
              obj([
                ("id", v("target")),
                ("kind", v("reference")),
                (
                  "frames",
                  sequence([
                    invoke(frame.val, [v(0), v(0)]),
                    invoke(frame.val, [v(2), v(4)]),
                  ]),
                ),
              ]),
            ]),
          ),
        ]),
      ]),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  identity.val = sequence([v(1), v(0), v(0), v(0)])
  frame.val = v((time : V, x : V, arg_2 : V) => {
    let q : V = default_value(arg_2, () => identity.val)
    obj([
      ("time_s", time),
      (
        "bodies",
        sequence([
          obj([
            ("body_id", v("0")),
            ("position", sequence([v(0), v(0), v(0)])),
            (
              "quaternion_wxyz",
              sequence(
                spread([v(call(global_value("Array"), "from", [identity.val]))]).cast(),
              ),
            ),
          ]),
          obj([
            ("body_id", v("1")),
            ("position", sequence([x, v(0), v(1)])),
            (
              "quaternion_wxyz",
              sequence(
                spread([v(call(global_value("Array"), "from", [q]))]).cast(),
              ),
            ),
          ]),
        ]),
      ),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "interpolates floating world translation without adding parent transforms",
    ),
    v(() => {
      let replay : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "validatePoseReplay"),
        [fixture()],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(replay, "experiment_id"),
        v("recorded-experiment"),
      ])
      |> ignore
      let samples : V = call(
        invoke(
          prop(prop(api_bindings, "dependency_2"), "createReplaySampler"),
          [lookup(prop(replay, "clips"), v(0))],
        ),
        "sample",
        [v(0.5)],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(
          lookup(prop(prop(lookup(samples, v(0)), "frame"), "bodies"), v(1)),
          "position",
        ),
        sequence([v(1), v(0), v(1)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(
          lookup(prop(prop(lookup(samples, v(1)), "frame"), "bodies"), v(1)),
          "position",
        ),
        sequence([v(1), v(0), v(1)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(lookup(samples, v(0)), "state"),
        v("active"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "accepts the native omitted optional parent while still rejecting invalid parents",
    ),
    v(() => {
      let native : V = fixture()
      call(global_value("Reflect"), "deleteProperty", [
        lookup(prop(prop(native, "model"), "bodies"), v(0)),
        v("parent_id"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          lookup(
            prop(
              prop(
                invoke(
                  prop(prop(api_bindings, "dependency_2"), "validatePoseReplay"),
                  [native],
                ),
                "model",
              ),
              "bodies",
            ),
            v(0),
          ),
          "parent_id",
        ),
        absent,
      ])
      |> ignore
      put(
        lookup(prop(prop(native, "model"), "bodies"), v(0)),
        "parent_id",
        v(""),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "validatePoseReplay"),
            [native],
          )
        }),
        make(global_value("RegExp"), [v("parent_id"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("holds the final physical frame while the reference continues"),
    v(() => {
      let replay : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "validatePoseReplay"),
        [fixture()],
      )
      let sampler : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "createReplaySampler"),
        [lookup(prop(replay, "clips"), v(0))],
      )
      let group_2300 : V = call(sampler, "sample", [v(1.5)])
      let physical : V = opt(group_2300, "0")
      let reference : V = opt(group_2300, "1")
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(physical, "state"),
        v("ended"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(physical, "ended"),
        v(true),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(physical, "visible"),
        v(true),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(physical, "frame"), "time_s"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(prop(physical, "frame"), "bodies"), v(1)), "position"),
        sequence([v(2), v(0), v(1)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(reference, "frame"), "time_s"),
        v(1.5),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(prop(reference, "frame"), "bodies"), v(1)), "position"),
        sequence([v(3), v(0), v(1)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(reference, "ended"),
        v(false),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(sampler, "endTime"),
        v(2),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("does not invent an initial pose before a track begins"),
    v(() => {
      let input : V = fixture()
      put(
        lookup(prop(lookup(prop(input, "clips"), v(0)), "tracks"), v(0)),
        "frames",
        sequence([
          invoke(frame.val, [v(0.5), v(1)]),
          invoke(frame.val, [v(1), v(2)]),
        ]),
      )
      |> ignore
      let sampler : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "createReplaySampler"),
        [
          lookup(
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_2"), "validatePoseReplay"),
                [input],
              ),
              "clips",
            ),
            v(0),
          ),
        ],
      )
      let sample : V = lookup(call(sampler, "sample", [v(0.2)]), v(0))
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(sample, "state"),
        v("waiting"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(sample, "frame"),
        absent,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(sample, "visible"),
        v(false),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("shortest-path slerp handles opposite signs for the same quaternion"),
    v(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(
          prop(prop(api_bindings, "dependency_2"), "slerpQuaternionWxyz"),
          [identity.val, sequence([v(-1.0), v(0), v(0), v(0)]), v(0.5)],
        ),
        identity.val,
      ])
      |> ignore
      let half_turn : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "slerpQuaternionWxyz"),
        [identity.val, sequence([v(0), v(0), v(0), v(1)]), v(0.5)],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(
                number(lookup(half_turn, v(0))) -
                number(prop(global_value("Math"), "SQRT1_2")),
              ),
            ]),
          ) <
          1.0e-12,
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(
                number(lookup(half_turn, v(3))) -
                number(prop(global_value("Math"), "SQRT1_2")),
              ),
            ]),
          ) <
          1.0e-12,
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("canonical body ordering prevents interpolation across the wrong bodies"),
    v(() => {
      let input : V = fixture()
      call(
        prop(
          lookup(
            prop(
              lookup(prop(lookup(prop(input, "clips"), v(0)), "tracks"), v(0)),
              "frames",
            ),
            v(1),
          ),
          "bodies",
        ),
        "reverse",
        [],
      )
      |> ignore
      let sample : V = lookup(
        call(
          invoke(
            prop(prop(api_bindings, "dependency_2"), "createReplaySampler"),
            [
              lookup(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_2"),
                      "validatePoseReplay",
                    ),
                    [input],
                  ),
                  "clips",
                ),
                v(0),
              ),
            ],
          ),
          "sample",
          [v(0.5)],
        ),
        v(0),
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(prop(sample, "frame"), "bodies"), "map", [
          v((pose : V) => prop(pose, "body_id")),
        ]),
        sequence([v("0"), v("1")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(lookup(prop(prop(sample, "frame"), "bodies"), v(1)), "position"),
        sequence([v(1), v(0), v(1)]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "rejects duplicate times, missing bodies, nonunit quaternions, and nonfinite poses",
    ),
    v(() => {
      let duplicate_time : V = fixture()
      put(
        lookup(
          prop(
            lookup(
              prop(lookup(prop(duplicate_time, "clips"), v(0)), "tracks"),
              v(0),
            ),
            "frames",
          ),
          v(1),
        ),
        "time_s",
        v(0),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "validatePoseReplay"),
            [duplicate_time],
          )
        }),
        make(global_value("RegExp"), [v("strictly increase"), v("u")]),
      ])
      |> ignore
      let missing_body : V = fixture()
      call(
        prop(
          lookup(
            prop(
              lookup(
                prop(lookup(prop(missing_body, "clips"), v(0)), "tracks"),
                v(0),
              ),
              "frames",
            ),
            v(1),
          ),
          "bodies",
        ),
        "pop",
        [],
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "validatePoseReplay"),
            [missing_body],
          )
        }),
        make(global_value("RegExp"), [v("every model body"), v("u")]),
      ])
      |> ignore
      let invalid_quat : V = fixture()
      put(
        lookup(
          prop(
            lookup(
              prop(
                lookup(
                  prop(lookup(prop(invalid_quat, "clips"), v(0)), "tracks"),
                  v(0),
                ),
                "frames",
              ),
              v(0),
            ),
            "bodies",
          ),
          v(1),
        ),
        "quaternion_wxyz",
        sequence([v(2), v(0), v(0), v(0)]),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "validatePoseReplay"),
            [invalid_quat],
          )
        }),
        make(global_value("RegExp"), [v("unit quaternion"), v("u")]),
      ])
      |> ignore
      let nonfinite : V = fixture()
      put(
        prop(
          lookup(
            prop(
              lookup(
                prop(
                  lookup(
                    prop(lookup(prop(nonfinite, "clips"), v(0)), "tracks"),
                    v(0),
                  ),
                  "frames",
                ),
                v(0),
              ),
              "bodies",
            ),
            v(1),
          ),
          "position",
        ),
        string(v(0)),
        global_value("NaN"),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "validatePoseReplay"),
            [nonfinite],
          )
        }),
        make(global_value("RegExp"), [v("finite number"), v("u")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("rejects asset traversal and unknown v1 track kinds"),
    v(() => {
      let traversal : V = fixture()
      put(
        lookup(prop(prop(traversal, "model"), "visuals"), v(0)),
        "geometry",
        obj([
          ("kind", v("mesh")),
          ("sha256", call(v("a"), "repeat", [v(64)])),
          ("asset", v("../robot.obj")),
          ("scale", sequence([v(1), v(1), v(1)])),
        ]),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "validatePoseReplay"),
            [traversal],
          )
        }),
        make(global_value("RegExp"), [v("content-addressed"), v("u")]),
      ])
      |> ignore
      let unknown_kind : V = fixture()
      put(
        lookup(prop(lookup(prop(unknown_kind, "clips"), v(0)), "tracks"), v(0)),
        "kind",
        v("prediction"),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "validatePoseReplay"),
            [unknown_kind],
          )
        }),
        make(global_value("RegExp"), [v("physics or reference"), v("u")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "live frame channel checks identity, ordering, copying, and explicit clock reset",
    ),
    v(() => {
      let model : V = prop(
        invoke(prop(prop(api_bindings, "dependency_2"), "validatePoseReplay"), [
          fixture(),
        ]),
        "model",
      )
      let samples : V = sequence([])
      let channel : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "createPoseFrameChannel"),
        [
          model,
          obj([("onFrame", v((sample : V) => call(samples, "push", [sample])))]),
        ],
      )
      let initial : V = invoke(frame.val, [v(1), v(2)])
      call(channel, "push", [
        v("physical"),
        initial,
        obj([
          ("modelId", v("robot")),
          ("modelSha256", call(v("0"), "repeat", [v(64)])),
        ]),
      ])
      |> ignore
      put(
        prop(lookup(prop(initial, "bodies"), v(1)), "position"),
        string(v(0)),
        v(999),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        lookup(
          prop(
            lookup(prop(prop(lookup(samples, v(0)), "frame"), "bodies"), v(1)),
            "position",
          ),
          v(0),
        ),
        v(2),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          call(channel, "push", [v("physical"), invoke(frame.val, [v(1), v(2)])])
        }),
        make(global_value("RegExp"), [v("strictly increase"), v("u")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          call(channel, "push", [
            v("physical"),
            invoke(frame.val, [v(2), v(3)]),
            obj([("modelId", v("another-robot"))]),
          ])
        }),
        make(global_value("RegExp"), [v("identity"), v("u")]),
      ])
      |> ignore
      call(channel, "reset", []) |> ignore
      call(channel, "push", [v("physical"), invoke(frame.val, [v(0), v(0)])])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(call(samples, "at", [v(-1.0)]), "frame"), "time_s"),
        v(0),
      ])
      |> ignore
      call(channel, "dispose", []) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(() => {
          call(channel, "push", [v("physical"), invoke(frame.val, [v(1), v(1)])])
        }),
        make(global_value("RegExp"), [v("disposed"), v("u")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
