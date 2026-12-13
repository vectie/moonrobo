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
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  throw_value,
  absent,
}

///|
let robots : Ref[V] = Ref(undef())

///|
fn fine_tuned_panel(panel : V, scores : V, poses : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              v(!same(prop(poses, "control_hz"), prop(panel, "control_hz"))),
              () => {
                v(
                  !same(
                    call(global_value("JSON"), "stringify", [
                      prop(poses, "joints"),
                    ]),
                    call(global_value("JSON"), "stringify", [
                      prop(prop(prop(panel, "robots"), "e1"), "joints"),
                    ]),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  prop(prop(poses, "clips"), "length"),
                  prop(prop(panel, "clips"), "length"),
                ),
              )
            },
          ),
          () => {
            v(
              !same(
                prop(prop(scores, "development_motions"), "length"),
                prop(prop(panel, "clips"), "length"),
              ),
            )
          },
        ),
        () => {
          v(
            !same(
              prop(prop(scores, "actor_sha256"), "baseline"),
              prop(prop(prop(panel, "robots"), "e1"), "actor_sha256"),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("Fine-tuned E1 catalog mismatch.")]),
    )
  }
  let clips : V = call(prop(panel, "clips"), "map", [
    v((clip : V, i : V) => {
      let motion : V = lookup(prop(scores, "development_motions"), i)
      let pose : V = lookup(prop(poses, "clips"), i)
      if truthy(
          fallback(
            fallback(
              fallback(
                fallback(v(!same(prop(motion, "motion"), prop(clip, "id"))), () => {
                  v(!same(prop(pose, "id"), prop(clip, "id")))
                }),
                () => v(!same(prop(pose, "file"), combine(i, v(".f32")))),
              ),
              () => {
                v(
                  !same(
                    prop(motion, "expected_steps"),
                    prop(clip, "expected_steps"),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  prop(pose, "frames"),
                  combine(prop(motion, "candidate_steps"), v(1)),
                ),
              )
            },
          ),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("Fine-tuned E1 recording mismatch.")]),
        )
      }
      return merge([
        obj([]),
        clip,
        obj([
          (
            "e1",
            merge([
              obj([]),
              prop(clip, "e1"),
              obj([
                ("sha256", prop(pose, "sha256")),
                ("steps", prop(motion, "candidate_steps")),
                ("completed", prop(motion, "candidate_completed")),
                (
                  "termination_frame",
                  if truthy(prop(motion, "candidate_completed")) {
                    absent
                  } else {
                    prop(motion, "candidate_steps")
                  },
                ),
                ("score", prop(motion, "candidate_return")),
              ]),
            ]),
          ),
        ]),
      ])
    }),
  ])
  return validate_panel(
    merge([
      obj([]),
      panel,
      obj([
        ("clips", clips),
        (
          "robots",
          merge([
            obj([]),
            prop(panel, "robots"),
            obj([
              (
                "e1",
                merge([
                  obj([]),
                  prop(prop(panel, "robots"), "e1"),
                  obj([
                    (
                      "actor_sha256",
                      prop(prop(scores, "actor_sha256"), "candidate"),
                    ),
                  ]),
                ]),
              ),
            ]),
          ]),
        ),
      ]),
    ]),
  )
}

///|
fn guarded_panel(panel : V, study : V) -> V {
  if truthy(
      fallback(
        v(!same(prop(study, "panel_sha256"), prop(panel, "panel_sha256"))),
        () => {
          v(
            !same(
              prop(prop(study, "clips"), "length"),
              prop(prop(panel, "clips"), "length"),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [
        v("Geometry-checked replay panel mismatch."),
      ]),
    )
  }
  let clips : V = call(prop(panel, "clips"), "map", [
    v((clip : V, i : V) => {
      let entry : V = lookup(prop(study, "clips"), i)
      let original : V = call(prop(entry, "variants"), "find", [
        v((v_value : V) => v(same(prop(v_value, "mode"), v("original")))),
      ])
      let result_value : V = call(prop(entry, "variants"), "find", [
        v((v_value : V) => v(same(prop(v_value, "mode"), v("arms-guarded")))),
      ])
      if truthy(
          fallback(
            fallback(
              fallback(v(!same(prop(entry, "id"), prop(clip, "id"))), () => {
                v(
                  !same(
                    prop(entry, "expected_steps"),
                    prop(clip, "expected_steps"),
                  ),
                )
              }),
              () => {
                v(
                  !same(
                    opt(original, "physical_sha256"),
                    prop(prop(clip, "e1"), "sha256"),
                  ),
                )
              },
            ),
            () => v(!truthy(result_value)),
          ),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("Replay evidence mismatch.")]),
        )
      }
      return merge([
        obj([]),
        clip,
        obj([
          (
            "e1",
            merge([
              obj([]),
              prop(clip, "e1"),
              obj([
                ("sha256", prop(result_value, "physical_sha256")),
                ("steps", prop(result_value, "steps")),
                ("completed", prop(result_value, "completed")),
                (
                  "termination_frame",
                  if truthy(prop(result_value, "completed")) {
                    absent
                  } else {
                    prop(result_value, "steps")
                  },
                ),
                ("score", prop(result_value, "normalized_return")),
              ]),
            ]),
          ),
        ]),
      ])
    }),
  ])
  return validate_panel(merge([obj([]), panel, obj([("clips", clips)])]))
}

///|
fn frame_at(step : V, track : V) -> V {
  return call(global_value("Math"), "min", [
    call(global_value("Math"), "max", [
      v(0),
      call(global_value("Math"), "floor", [step]),
    ]),
    prop(track, "steps"),
  ])
}

///|
fn decode_track(buffer : V, track : V, joint_count : V) -> V {
  let width : V = combine(v(7), joint_count)
  if truthy(
      v(
        !same(
          prop(buffer, "byteLength"),
          v(number(combine(prop(track, "steps"), v(1))) * number(width) * 4.0),
        ),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [
        v("The recording length does not match the benchmark."),
      ]),
    )
  }
  let values : V = make(global_value("Float32Array"), [buffer])
  if truthy(
      v(
        !truthy(
          call(values, "every", [prop(global_value("Number"), "isFinite")]),
        ),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("Invalid recorded pose.")]),
    )
  }
  return v((step : V) => {
    let offset : V = v(number(frame_at(step, track)) * number(width))
    return call(values, "subarray", [offset, combine(offset, width)])
  })
}

///|
fn validate_panel(panel : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(
            v(!same(prop(panel, "format"), v("moonrobo.heldout-pair.v1"))),
            () => v(!same(prop(panel, "control_hz"), v(50))),
          ),
          () => v(!same(prop(prop(panel, "clips"), "length"), v(40))),
        ),
        () => {
          v(
            !same(
              prop(
                make(global_value("Set"), [
                  call(prop(panel, "clips"), "map", [
                    v((c : V) => prop(c, "id")),
                  ]),
                ]),
                "size",
              ),
              v(40),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("Unexpected motion catalog.")]),
    )
  }
  for element_2959 in entries(call(prop(panel, "clips"), "entries", [])) {
    let group_2959 : V = element_2959
    let i : V = opt(group_2959, "0")
    let clip : V = opt(group_2959, "1")
    if truthy(
        fallback(
          fallback(
            v(
              !truthy(
                call(
                  make(global_value("RegExp"), [
                    v("^(dance|karate)\\/[a-zA-Z0-9_]+$"),
                    v(""),
                  ]),
                  "test",
                  [prop(clip, "id")],
                ),
              ),
            ),
            () => {
              v(
                !truthy(
                  call(global_value("Number"), "isSafeInteger", [
                    prop(clip, "expected_steps"),
                  ]),
                ),
              )
            },
          ),
          () => v(number(prop(clip, "expected_steps")) <= 0.0),
        ),
      ) {
      return throw_value(invoke(global_value("Error"), [v("Invalid motion.")]))
    }
    for robot in entries(robots.val) {
      let r : V = lookup(clip, robot)
      if truthy(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      v(
                        !truthy(
                          call(global_value("Number"), "isInteger", [
                            prop(r, "steps"),
                          ]),
                        ),
                      ),
                      () => v(number(prop(r, "steps")) <= 0.0),
                    ),
                    () => {
                      v(
                        number(prop(r, "steps")) >
                        number(prop(clip, "expected_steps")),
                      )
                    },
                  ),
                  () => {
                    v(
                      !truthy(
                        call(global_value("Number"), "isFinite", [
                          prop(r, "score"),
                        ]),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !same(
                      prop(r, "file"),
                      combine(combine(combine(robot, v("/")), i), v(".f32")),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !truthy(
                    call(
                      make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("")]),
                      "test",
                      [prop(r, "sha256")],
                    ),
                  ),
                )
              },
            ),
            () => {
              if truthy(prop(r, "completed")) {
                fallback(
                  v(!same(prop(r, "steps"), prop(clip, "expected_steps"))),
                  () => v(!same(prop(r, "termination_frame"), absent)),
                )
              } else {
                v(!same(prop(r, "termination_frame"), prop(r, "steps")))
              }
            },
          ),
        ) {
        return throw_value(
          invoke(global_value("Error"), [
            combine(v("Invalid rollout outcome for "), prop(clip, "id")),
          ]),
        )
      }
    }
  }
  return panel
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  robots.val = sequence([v("g1"), v("e1")])
  obj([
    ("robots", robots.val),
    ("fineTunedPanel", v(fine_tuned_panel)),
    ("guardedPanel", v(guarded_panel)),
    ("frameAt", v(frame_at)),
    ("decodeTrack", v(decode_track)),
    ("validatePanel", v(validate_panel)),
  ])
}
