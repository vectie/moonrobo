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
  truthy,
  string,
  number,
  combine,
  obj,
  merge,
  sequence,
  entries,
  default_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let digest : Ref[V] = Ref(undef())

///|
let trial : Ref[V] = Ref(undef())

///|
fn evidence(arg_0 : V, arg_1 : V) -> V {
  let other : V = default_value(arg_0, () => trial.val)
  let candidate : V = default_value(arg_1, () => trial.val)
  return obj([
    (
      "report",
      obj([
        ("candidate", obj([("trials", sequence([candidate]))])),
        ("baseline", obj([("trials", sequence([other]))])),
        (
          "tracking_quality_target",
          obj([("maximum_per_trial", obj([("joint_rmse_rad", v(0.1))]))]),
        ),
      ]),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  digest.val = call(v("a"), "repeat", [v(64)])
  trial.val = obj([
    ("case_id", v("stoop")),
    ("seed", v(21)),
    ("reference_start_step", v(0)),
    ("requested_seconds", v(2)),
    ("simulated_seconds", v(2)),
    ("scoring", v("fixed-v1")),
    ("clock_hz", v(50)),
    ("end_reason", v("time_limit")),
    ("failed", v(false)),
    (
      "replay",
      sequence([
        obj([("time_s", v(1)), ("contacts", v(1))]),
        obj([("time_s", v(2)), ("contacts", v(0))]),
      ]),
    ),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "only compares shared samples under matching clip, seed, clock, score, origin and planned horizon",
    ),
    v(() => {
      for
        key in entries(
          sequence([
            v("case_id"),
            v("seed"),
            v("reference_start_step"),
            v("requested_seconds"),
            v("clock_hz"),
            v("scoring"),
            v("body_sha256"),
            v("reference_sha256"),
          ]),
        ) {
        let pair : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "pairLearningTrial"),
          [
            prop(
              evidence(
                merge([obj([]), trial.val, obj([(string(key), v("different"))])]),
                undef(),
              ),
              "report",
            ),
            v(0),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(pair, "baseline"),
          absent,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(prop(pair, "mismatch"), "includes", [key]),
        ])
        |> ignore
      }
      let prior : V = merge([
        obj([]),
        trial.val,
        obj([
          (
            "replay",
            sequence([
              obj([("time_s", v(0.5)), ("contacts", v(0))]),
              obj([("time_s", v(2)), ("contacts", v(1))]),
            ]),
          ),
        ]),
      ])
      let diff : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "firstDifference"),
        [
          invoke(
            prop(prop(api_bindings, "dependency_2"), "pairLearningTrial"),
            [prop(evidence(prior, undef()), "report"), v(0)],
          ),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(diff, "index"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(diff, "channel"),
        v("contacts"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "firstDifference"), [
          obj([
            ("candidate", trial.val),
            (
              "baseline",
              obj([("replay", sequence([obj([("time_s", v(0.5))])]))]),
            ),
          ]),
        ]),
        absent,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "trialHorizon"), [
          obj([
            ("evaluation_mode", v("fresh-ten-second")),
            ("original_duration_s", v(2)),
          ]),
          obj([]),
        ]),
        v(10),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "a shorter run, unbound actor, changed body or leaked case keeps training on hold",
    ),
    v(() => {
      let draft : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "reviewDraft"),
        [
          evidence(undef(), undef()),
          obj([("checksum", digest.val)]),
          v(0),
          obj([("passed", v(true))]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_2"), "trainingReview"), [
            draft,
            prop(draft, "plan"),
          ]),
          "reviewable",
        ),
        v(false),
      ])
      |> ignore
      let context : V = merge([
        obj([]),
        prop(prop(draft, "plan"), "baseline_context"),
        obj([
          ("task", v("stoop")),
          ("body_sha256", digest.val),
          ("scene_sha256", digest.val),
          ("joints_sha256", digest.val),
          ("reference_sha256", digest.val),
          ("simulator_version", v("fixture")),
        ]),
      ])
      let plan : V = merge([
        obj([]),
        prop(draft, "plan"),
        obj([]),
        context,
        obj([
          ("baseline_context", context),
          ("reference_samples", sequence([v("stoop")])),
          ("held_out", sequence([v("reach")])),
          ("stopping_rule", v("first fall")),
          ("baseline", v("v1")),
        ]),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_2"), "trainingReview"), [
            draft, plan,
          ]),
          "reviewable",
        ),
        v(true),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_2"), "trainingReview"), [
            draft,
            merge([
              obj([]),
              plan,
              obj([("body_sha256", call(v("b"), "repeat", [v(64)]))]),
            ]),
          ]),
          "changed",
        ),
        sequence([v("body_sha256")]),
      ])
      |> ignore
      for
        change in entries(
          sequence([
            obj([("held_out", sequence([v("stoop")]))]),
            obj([("frozen_actor_sha256", call(v("b"), "repeat", [v(64)]))]),
            obj([("stopping_rule", v(""))]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(prop(prop(api_bindings, "dependency_2"), "trainingReview"), [
              draft,
              merge([obj([]), plan, obj([]), change, obj([])]),
            ]),
            "reviewable",
          ),
          v(false),
        ])
        |> ignore
      }
      for
        change in entries(
          sequence([
            obj([("simulated_seconds", v(0.5))]),
            obj([("end_reason", v("fall"))]),
          ]),
        ) {
        let stopped : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "reviewDraft"),
          [
            evidence(
              trial.val,
              merge([obj([]), trial.val, obj([]), change, obj([])]),
            ),
            obj([("checksum", digest.val)]),
            v(0),
            obj([("passed", v(true))]),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(prop(prop(api_bindings, "dependency_2"), "trainingReview"), [
              stopped, plan,
            ]),
            "reviewable",
          ),
          v(false),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prop(stopped, "result"), "completed"),
          v(false),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "a failed candidate remains searchable inside an otherwise passing experiment",
    ),
    v(() => {
      let list : V = sequence([
        obj([
          ("experiment_id", v("stoop")),
          (
            "candidates",
            sequence([
              obj([("producer_qualified", v(true))]),
              obj([("producer_qualified", v(false))]),
            ]),
          ),
        ]),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(
            prop(prop(api_bindings, "dependency_3"), "filterExperiments"),
            [list, v("sto"), v("failed"), sequence([])],
          ),
          "length",
        ),
        v(1),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "empty metadata cannot prove a pair, and changes on either side are preserved",
    ),
    v(() => {
      let data : V = evidence(undef(), undef())
      let unknown : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "pairLearningTrial"),
        [prop(data, "report"), v(0)],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(unknown, "comparison"),
        v("provisional"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(prop(unknown, "unknown"), "includes", [v("scene_sha256")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        prop(unknown, "baseline"),
      ])
      |> ignore
      put(
        prop(prop(data, "report"), "candidate"),
        "scene_sha256",
        call(v("b"), "repeat", [v(64)]),
      )
      |> ignore
      let partial : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "reviewDraft"),
        [
          data,
          obj([("checksum", digest.val)]),
          v(0),
          obj([("passed", v(true))]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(partial, "comparison"),
        v("provisional"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(partial, "plan"), "scene_sha256"),
        call(v("b"), "repeat", [v(64)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(prop(partial, "plan"), "baseline_context"), "scene_sha256"),
        v(""),
      ])
      |> ignore
      put(prop(prop(data, "report"), "baseline"), "scene_sha256", digest.val)
      |> ignore
      let draft : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "reviewDraft"),
        [
          data,
          obj([("checksum", digest.val)]),
          v(0),
          obj([("passed", v(true))]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(draft, "plan"), "scene_sha256"),
        call(v("b"), "repeat", [v(64)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(prop(draft, "plan"), "baseline_context"), "scene_sha256"),
        digest.val,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(draft, "comparison"),
        v("unmatched"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(draft, "baseline"),
        absent,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(prop(draft, "mismatch"), "includes", [v("scene_sha256")]),
      ])
      |> ignore
      let changed : V = merge([
        obj([]),
        prop(draft, "plan"),
        obj([
          (
            "baseline_context",
            merge([
              obj([]),
              prop(prop(draft, "plan"), "baseline_context"),
              obj([("scene_sha256", call(v("b"), "repeat", [v(64)]))]),
            ]),
          ),
        ]),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(
          prop(
            invoke(prop(prop(api_bindings, "dependency_2"), "trainingReview"), [
              draft, changed,
            ]),
            "changed",
          ),
          "includes",
          [v("scene_sha256")],
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "bound parents supply recorded conditions and protect the full training set against leakage",
    ),
    v(() => {
      let candidate : V = merge([
        obj([]),
        trial.val,
        obj([("episode_id", v("candidate")), ("body_sha256", digest.val)]),
      ])
      let baseline : V = merge([
        obj([]),
        candidate,
        obj([("episode_id", v("baseline"))]),
      ])
      let data : V = evidence(baseline, candidate)
      put(
        prop(data, "report"),
        "evaluation_protocol",
        obj([("kind", v("reference-remainder"))]),
      )
      |> ignore
      call(global_value("Object"), "assign", [
        prop(prop(data, "report"), "tracking_quality_target"),
        obj([
          ("format", prop(trial.val, "scoring")),
          ("dt_s", v(0.02)),
          ("reference_ids", sequence([v("stoop"), v("crawl")])),
          ("reference_manifest_sha256", digest.val),
        ]),
      ])
      |> ignore
      put(
        prop(data, "report"),
        "training",
        obj([("source_study_sha256", call(v("b"), "repeat", [v(64)]))]),
      )
      |> ignore
      put(
        data,
        "reference_context",
        obj([
          ("status", v("bound")),
          (
            "study_sha256",
            combine(v("sha256:"), call(v("b"), "repeat", [v(64)])),
          ),
          ("reference_manifest_sha256", combine(v("sha256:"), digest.val)),
          ("simulator_version", v("MuJoCo 3.3.7")),
          ("scene_sha256", digest.val),
          ("clip_hashes", obj([("stoop", digest.val)])),
          ("dt_s", v(0.02)),
          ("joints_sha256", digest.val),
          ("training_ids", sequence([v("stoop"), v("other")])),
        ]),
      )
      |> ignore
      let draft : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "reviewDraft"),
        [
          data,
          obj([("checksum", digest.val)]),
          v(0),
          obj([("passed", v(true))]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(draft, "comparison"),
        v("matched"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(draft, "plan"), "baseline"),
        v("baseline"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(prop(draft, "plan"), "reference_samples"),
        sequence([v("stoop"), v("crawl")]),
      ])
      |> ignore
      let plan : V = merge([
        obj([]),
        prop(draft, "plan"),
        obj([
          ("stopping_rule", v("First fall")),
          ("held_out", sequence([v("walk")])),
        ]),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_2"), "trainingReview"), [
            draft, plan,
          ]),
          "reviewable",
        ),
        v(true),
      ])
      |> ignore
      for
        id in entries(
          sequence([v("stoop"), v("crawl"), v("other"), v(" other ")]),
        ) {
        let altered : V = merge([
          obj([]),
          plan,
          obj([
            ("reference_samples", sequence([v("stoop")])),
            ("held_out", sequence([id])),
          ]),
        ])
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_2"), "trainingReview"),
                [draft, altered],
              ),
              "missing",
            ),
            "includes",
            [v("held_out")],
          ),
        ])
        |> ignore
      }
      for
        wrong in entries(
          sequence([
            obj([("study_sha256", digest.val)]),
            obj([("reference_manifest_sha256", call(v("b"), "repeat", [v(64)]))]),
            obj([("dt_s", v(0.01))]),
          ]),
        ) {
        let changed : V = merge([
          obj([]),
          data,
          obj([
            (
              "reference_context",
              merge([
                obj([]),
                prop(data, "reference_context"),
                obj([]),
                wrong,
                obj([]),
              ]),
            ),
          ]),
        ])
        let conflict : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "reviewDraft"),
          [
            changed,
            obj([("checksum", digest.val)]),
            v(0),
            obj([("passed", v(true))]),
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(conflict, "comparison"),
          v("provisional"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prop(conflict, "plan"), "scene_sha256"),
          v(""),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_2"), "trainingReview"),
                [conflict, plan],
              ),
              "missing",
            ),
            "includes",
            [v("reference_context")],
          ),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "an earlier error requires five consecutive samples, a known clock and a failed run",
    ),
    v(() => {
      let replay : V = call(global_value("Array"), "from", [
        obj([("length", v(201))]),
        v((__value : V, i : V) => {
          obj([
            ("time_s", v(number(i) / 50.0)),
            (
              "body_position_error_m",
              if truthy(v(number(i) < 5.0)) {
                v(0.06)
              } else {
                v(0.05)
              },
            ),
          ])
        }),
      ])
      let failed : V = merge([
        obj([]),
        trial.val,
        obj([("failed", v(true)), ("replay", replay)]),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        invoke(prop(prop(api_bindings, "dependency_2"), "failureWindow"), [
          failed,
          v(5),
          v(50),
        ]),
        obj([("start", v(100)), ("earlier", v(4))]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_2"), "failureWindow"), [
            failed,
            v(5),
            undef(),
          ]),
          "earlier",
        ),
        absent,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_2"), "failureWindow"), [
          merge([
            obj([]),
            trial.val,
            obj([("replay", replay), ("simulated_seconds", v(4))]),
          ]),
          v(4),
          v(50),
        ]),
        absent,
      ])
      |> ignore
      call(replay, "splice", [v(2), v(1)]) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_2"), "failureWindow"), [
            failed,
            v(5),
            v(50),
          ]),
          "earlier",
        ),
        absent,
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("only the bound per-side model can supply missing body evidence"),
    v(() => {
      let data : V = evidence(undef(), undef())
      let model : V = obj([
        ("body_sha256", call(v("b"), "repeat", [v(64)])),
        ("scene_sha256", digest.val),
        ("simulator_version", v("MuJoCo 3.3.7")),
      ])
      put(
        prop(data, "report"),
        "evaluation_protocol",
        obj([("kind", v("reference-remainder"))]),
      )
      |> ignore
      put(prop(data, "report"), "body_sha256", prop(model, "body_sha256"))
      |> ignore
      call(global_value("Object"), "assign", [
        prop(prop(data, "report"), "tracking_quality_target"),
        obj([
          ("format", prop(trial.val, "scoring")),
          ("reference_manifest_sha256", digest.val),
          ("dt_s", v(0.02)),
        ]),
      ])
      |> ignore
      let source : V = put(
        data,
        "reference_context",
        obj([
          ("status", v("bound")),
          ("study_sha256", digest.val),
          ("reference_manifest_sha256", digest.val),
          ("training_ids", sequence([v("stoop")])),
          ("clip_hashes", obj([("stoop", digest.val)])),
          ("dt_s", v(0.02)),
          ("joints_sha256", digest.val),
          ("scene_sha256", digest.val),
          ("simulator_version", prop(model, "simulator_version")),
          ("models", obj([("candidate", model)])),
        ]),
      )
      let read : V = v(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "pairLearningTrial"), [
          prop(data, "report"),
          v(0),
          data,
        ])
      })
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(invoke(read, []), "comparison"),
        v("provisional"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(prop(invoke(read, []), "recorded"), "baseline"),
          "body_sha256",
        ),
        v(""),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(prop(invoke(read, []), "recorded"), "candidate"),
          "body_sha256",
        ),
        prop(model, "body_sha256"),
      ])
      |> ignore
      put(
        prop(source, "models"),
        "baseline",
        merge([
          obj([]),
          model,
          obj([
            ("body_sha256", combine(v("sha256:"), prop(model, "body_sha256"))),
          ]),
        ]),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(invoke(read, []), "comparison"),
        v("matched"),
      ])
      |> ignore
      put(
        prop(data, "report"),
        "source_study_sha256",
        call(v("c"), "repeat", [v(64)]),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(invoke(read, []), "comparison"),
        v("provisional"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(prop(invoke(read, []), "recorded"), "baseline"),
          "body_sha256",
        ),
        v(""),
      ])
      |> ignore
      put(prop(data, "report"), "source_study_sha256", digest.val) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(invoke(read, []), "comparison"),
        v("matched"),
      ])
      |> ignore
      for
        element_8398 in entries(
          call(global_value("Object"), "entries", [
            obj([
              ("body_sha256", digest.val),
              ("scene_sha256", call(v("c"), "repeat", [v(64)])),
              ("simulator_version", v("MuJoCo 4.0.1")),
            ]),
          ]),
        ) {
        let group_8398 : V = element_8398
        let key : V = opt(group_8398, "0")
        let value : V = opt(group_8398, "1")
        put(
          prop(source, "models"),
          "baseline",
          merge([obj([]), model, obj([(string(key), value)])]),
        )
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          call(prop(invoke(read, []), "mismatch"), "includes", [key]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(invoke(read, []), "baseline"),
          absent,
        ])
        |> ignore
      }
      put(source, "status", v("unbound")) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(prop(invoke(read, []), "recorded"), "candidate"),
          "body_sha256",
        ),
        v(""),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(invoke(read, []), "comparison"),
        v("provisional"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
