///|
fn test_actor_validation_profile() -> V raise {
  return invoke(
    built("dict"),
    [],
    kw=fields([
      ("format", txt("moonrobo.e1-actor-elbows.v1")),
      ("model_id", op("mul", [txt("a"), int(64L)])),
      ("model_om_sha256", op("mul", [txt("a"), int(64L)])),
      (
        "actor_robot",
        invoke(
          built("dict"),
          [],
          kw=fields([
            (
              "joints",
              {
                let collection_1 = sequence([])
                let cursor_3 = iterator(invoke(built("range"), [int(23L)]))
                while step(cursor_3) is Some(item_2) {
                  let v_i = item_2
                  ignore(
                    call(collection_1, "append", [invoke(built("str"), [v_i])]),
                  )
                }
                collection_1
              },
            ),
            ("default_q", op("mul", [sequence([real(0.0)]), int(23L)])),
            ("scales", op("mul", [sequence([real(1.0)]), int(23L)])),
          ]),
        ),
      ),
      (
        "joint_calibration",
        invoke(
          built("dict"),
          [],
          kw=fields([
            (
              "axes",
              {
                let collection_4 = sequence([])
                let cursor_6 = iterator(invoke(built("range"), [int(23L)]))
                while step(cursor_6) is Some(item_5) {
                  let v_i = item_5
                  ignore(
                    call(collection_4, "append", [
                      invoke(
                        built("dict"),
                        [],
                        kw=fields([
                          ("actor_joint", invoke(built("str"), [v_i])),
                          ("motor_id", v_i),
                          ("direction", int(1L)),
                          ("zero", real(0.0)),
                        ]),
                      ),
                    ]),
                  )
                }
                collection_4
              },
            ),
          ]),
        ),
      ),
      (
        "adapter",
        invoke(
          built("dict"),
          [],
          kw=fields([
            (
              "lower_rad",
              sequence([op("neg", [real(1.5)]), op("neg", [real(1.5)])]),
            ),
            ("upper_rad", sequence([real(0.0), real(0.0)])),
            ("maximum_speed_rad_s", sequence([real(0.04), real(0.04)])),
            ("response_ms", int(500L)),
            ("engage_ms", int(2000L)),
            ("policy_authority", real(1.0)),
          ]),
        ),
      ),
      ("maximum_policy_ms", int(1000L)),
      ("reference_duration_ms", int(1000L)),
      ("reference_id", txt("synthetic")),
      ("approach_ms", int(0L)),
    ]),
  )
}

///|
fn test_actor_validation_initial() -> V raise {
  let mut v_motors = obj_none()
  let mut v_prior = obj_none()
  let mut v_inference = obj_none()
  v_motors = {
    let collection_1 = sequence([])
    let cursor_3 = iterator(invoke(built("range"), [int(24L)]))
    while step(cursor_3) is Some(item_2) {
      let v_i = item_2
      ignore(
        call(collection_1, "append", [
          invoke(
            built("dict"),
            [],
            kw=fields([
              ("motor_id", v_i),
              (
                "pos",
                if truth(op("lt", [v_i, int(23L)])) {
                  op("neg", [real(0.2)])
                } else {
                  real(0.0)
                },
              ),
              ("vel", real(0.0)),
              ("tau", real(0.0)),
              (
                "kp",
                if truth(op("lt", [v_i, int(23L)])) {
                  real(50.0)
                } else {
                  real(0.0)
                },
              ),
              (
                "kd",
                if truth(
                    op("contains", [
                      tuple([int(9L), int(10L), int(20L), int(21L)]),
                      v_i,
                    ]),
                  ) {
                  real(1.0)
                } else {
                  real(5.0)
                },
              ),
            ]),
          ),
        ]),
      )
    }
    collection_1
  }
  v_prior = op("add", [
    {
      let collection_4 = sequence([])
      let cursor_6 = iterator(
        get(v_motors, slice(obj_none(), int(23L), obj_none())),
      )
      while step(cursor_6) is Some(item_5) {
        let v_m = item_5
        ignore(call(collection_4, "append", [get(v_m, txt("pos"))]))
      }
      collection_4
    },
    op("mul", [sequence([real(0.0)]), int(6L)]),
  ])
  v_inference = invoke(
    built("dict"),
    [],
    kw=fields([
      ("model_id", op("mul", [txt("a"), int(64L)])),
      ("inference_sequence", int(0L)),
      ("inferred_at_ms", txt("10000")),
      ("adapter_tick_ms", txt("10000")),
      ("input_receipt_ms", txt("10000")),
      ("scheduled_tick_ms", txt("10000")),
      ("phase", txt("baseline")),
      ("policy_elapsed_ms", txt("0")),
      ("reference_step", int(0L)),
      ("reference", txt("synthetic")),
      (
        "observation",
        op("add", [
          op("add", [op("mul", [sequence([real(0.0)]), int(64L)]), v_prior]),
          op("mul", [sequence([real(0.0)]), int(6L)]),
        ]),
      ),
      ("goals", op("mul", [sequence([real(0.0)]), int(730L)])),
      ("raw_actions", op("mul", [sequence([real(0.0)]), int(29L)])),
      ("previous_applied_actions", v_prior),
      ("applied_actions", v_prior),
      ("raw_elbow_rad", sequence([real(0.0), real(0.0)])),
      (
        "requested_elbow_rad",
        sequence([op("neg", [real(0.2)]), op("neg", [real(0.2)])]),
      ),
      (
        "bounded_elbow_rad",
        sequence([op("neg", [real(0.2)]), op("neg", [real(0.2)])]),
      ),
      ("rate_limited", sequence([flag(false), flag(false)])),
      ("authority", real(0.0)),
    ]),
  )
  return invoke(
    built("dict"),
    [],
    kw=fields([
      ("receipt_ms", txt("10000")),
      ("inference", v_inference),
      ("motors", v_motors),
    ]),
  )
}

///|
fn test_actor_validation_admission_tests_test_valid_baseline_and_identical_heartbeat(
  _v_self : V,
) -> V raise {
  let mut v_admission = obj_none()
  let mut v_row = obj_none()
  let mut v_heartbeat = obj_none()
  v_admission = actor_validation_actor_validator_new(
    test_actor_validation_profile(),
  )
  v_row = test_actor_validation_initial()
  ignore(
    call(v_admission, "validate", [v_row, get(v_row, txt("motors")), obj_none()]),
  )
  v_heartbeat = call(dependency("copy"), "deepcopy", [v_row])
  set(v_heartbeat, txt("receipt_ms"), txt("10010"))
  ignore(
    call(v_admission, "validate", [
      v_heartbeat,
      get(v_row, txt("motors")),
      v_row,
    ]),
  )
  obj_none()
}

///|
test "AdmissionTests valid baseline and identical heartbeat" {
  boot()
  ignore(
    test_actor_validation_admission_tests_test_valid_baseline_and_identical_heartbeat(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_actor_validation_admission_tests_test_changed_predictions_require_new_inference_sequence(
  v_self : V,
) -> V raise {
  let mut v_row = obj_none()
  let mut v_admission = obj_none()
  let mut v_broken = obj_none()
  v_row = test_actor_validation_initial()
  v_admission = actor_validation_actor_validator_new(
    test_actor_validation_profile(),
  )
  ignore(
    call(v_admission, "validate", [v_row, get(v_row, txt("motors")), obj_none()]),
  )
  v_broken = call(dependency("copy"), "deepcopy", [v_row])
  set(
    get(get(v_broken, txt("inference")), txt("raw_actions")),
    int(3L),
    op("neg", [real(1.0)]),
  )
  under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
    ignore(
      call(v_admission, "validate", [v_broken, get(v_row, txt("motors")), v_row]),
    )
  })
  obj_none()
}

///|
test "AdmissionTests changed predictions require new inference sequence" {
  boot()
  ignore(
    test_actor_validation_admission_tests_test_changed_predictions_require_new_inference_sequence(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_actor_validation_admission_tests_test_bad_model_clock_action_feedback_and_inactive_channels_rejected(
  v_self : V,
) -> V raise {
  let mut v_name = obj_none()
  let mut v_row = obj_none()
  let cursor_1 = iterator(
    tuple([
      txt("model"),
      txt("clock"),
      txt("feedback"),
      txt("mask"),
      txt("target"),
      txt("step"),
      txt("phase"),
    ]),
  )
  while step(cursor_1) is Some(element_2) {
    v_name = element_2
    v_row = test_actor_validation_initial()
    if truth(op("eq", [v_name, txt("model")])) {
      set(
        get(v_row, txt("inference")),
        txt("model_id"),
        op("mul", [txt("b"), int(64L)]),
      )
    }
    if truth(op("eq", [v_name, txt("clock")])) {
      set(get(v_row, txt("inference")), txt("inferred_at_ms"), txt("9959"))
    }
    if truth(op("eq", [v_name, txt("feedback")])) {
      set(
        get(get(v_row, txt("inference")), txt("observation")),
        int(64L),
        real(1.0),
      )
    }
    if truth(op("eq", [v_name, txt("mask")])) {
      set(
        get(get(v_row, txt("inference")), txt("raw_actions")),
        int(23L),
        real(1.0),
      )
    }
    if truth(op("eq", [v_name, txt("target")])) {
      set(
        get(get(v_row, txt("motors")), int(3L)),
        txt("pos"),
        op("neg", [real(0.5)]),
      )
    }
    if truth(op("eq", [v_name, txt("step")])) {
      set(get(v_row, txt("inference")), txt("reference_step"), int(1L))
    }
    if truth(op("eq", [v_name, txt("phase")])) {
      set(get(v_row, txt("inference")), txt("phase"), txt("policy"))
    }
    under(call(v_self, "subTest", [], kw=fields([("name", v_name)])), _ => {
      under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
        ignore(
          call(
            actor_validation_actor_validator_new(
              test_actor_validation_profile(),
            ),
            "validate",
            [
              v_row,
              get(test_actor_validation_initial(), txt("motors")),
              obj_none(),
            ],
          ),
        )
      })
    })
  }
  obj_none()
}

///|
test "AdmissionTests bad model clock action feedback and inactive channels rejected" {
  boot()
  ignore(
    test_actor_validation_admission_tests_test_bad_model_clock_action_feedback_and_inactive_channels_rejected(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_actor_validation_admission_tests_test_stale_new_tick_is_not_accepted_as_heartbeat(
  v_self : V,
) -> V raise {
  let mut v_row = obj_none()
  let mut v_admission = obj_none()
  let mut v_late = obj_none()
  v_row = test_actor_validation_initial()
  v_admission = actor_validation_actor_validator_new(
    test_actor_validation_profile(),
  )
  ignore(
    call(v_admission, "validate", [v_row, get(v_row, txt("motors")), obj_none()]),
  )
  v_late = call(dependency("copy"), "deepcopy", [v_row])
  set(get(v_late, txt("inference")), txt("inference_sequence"), int(1L))
  set(get(v_late, txt("inference")), txt("adapter_tick_ms"), txt("10041"))
  set(get(v_late, txt("inference")), txt("inferred_at_ms"), txt("10041"))
  set(v_late, txt("receipt_ms"), txt("10041"))
  under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
    ignore(
      call(v_admission, "validate", [v_late, get(v_row, txt("motors")), v_row]),
    )
  })
  obj_none()
}

///|
test "AdmissionTests stale new tick is not accepted as heartbeat" {
  boot()
  ignore(
    test_actor_validation_admission_tests_test_stale_new_tick_is_not_accepted_as_heartbeat(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}
