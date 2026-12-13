///|
fn test_actor_hold_validation_initial() -> V raise {
  let mut v_profile = obj_none()
  let mut v_q = obj_none()
  let mut v_meta = obj_none()
  let mut v_row = obj_none()
  v_profile = call(dependency("json"), "loads", [
    call(
      call(
        call(dependency("pathlib"), "Path", [deployment_file()]),
        "with_name",
        [txt("supported-elbow-5deg.json")],
      ),
      "read_text",
      [],
    ),
  ])
  v_q = op("mul", [sequence([op("neg", [real(0.1)])]), int(24L)])
  v_meta = invoke(
    built("dict"),
    [],
    kw=fields([
      ("format", txt("moonrobo.e1-actor-position-hold.v1")),
      ("power_qualified", flag(false)),
      ("profile", v_profile),
      ("settings", get(v_profile, txt("feedback"))),
      ("seed_packet_sequence", int(1L)),
      ("seed_arrival_ns", txt("1000000000")),
      ("seed_source_ns", txt("1000000000")),
      ("seed_position", v_q),
      ("input_packet_sequence", int(1L)),
      ("input_arrival_ns", txt("1000000000")),
      ("input_source_ns", txt("1000000000")),
      ("input_position", call(v_q, "copy", [])),
      ("input_velocity", op("mul", [sequence([real(0.0)]), int(24L)])),
      ("update_ms", txt("1000")),
    ]),
  )
  v_row = invoke(
    built("dict"),
    [],
    kw=fields([
      ("stage", txt("actor-elbows")),
      ("shadow", flag(false)),
      ("actor_position_hold", v_meta),
      ("action", int(11L)),
      ("axes", sequence([int(0L), int(0L)])),
      (
        "inference",
        invoke(
          built("dict"),
          [],
          kw=fields([
            ("inference_sequence", int(0L)),
            ("input_packet_sequence", int(1L)),
            ("input_receipt_ms", txt("1000")),
            ("adapter_tick_ms", txt("1000")),
          ]),
        ),
      ),
      (
        "motors",
        {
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
                        get(v_q, v_i)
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
        },
      ),
    ]),
  )
  return tuple([v_profile, v_row])
}

///|
fn test_actor_hold_validation_actor_hold_tests_test_large_unsent_replay_is_not_physical_tracking_but_live_still_enforces_it(
  v_self : V,
) -> V raise {
  let mut v_profile = obj_none()
  let mut v_row = obj_none()
  let unpacked_1 = unpack(test_actor_hold_validation_initial(), 2)
  v_profile = get(unpacked_1, int(0L))
  v_row = get(unpacked_1, int(1L))
  set(
    get(get(v_row, txt("motors")), int(3L)),
    txt("pos"),
    op("neg", [real(0.3)]),
  )
  ignore(
    call(
      actor_hold_validation_actor_hold_validator_new(v_profile, flag(false)),
      "validate",
      [v_row],
    ),
  )
  under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
    ignore(
      call(
        actor_hold_validation_actor_hold_validator_new(v_profile, flag(true)),
        "validate",
        [v_row],
      ),
    )
  })
  set(get(get(v_row, txt("motors")), int(7L)), txt("tau"), real(0.01))
  under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
    ignore(
      call(
        actor_hold_validation_actor_hold_validator_new(v_profile, flag(false)),
        "validate",
        [v_row],
      ),
    )
  })
  obj_none()
}

///|
test "ActorHoldTests large unsent replay is not physical tracking but live still enforces it" {
  boot()
  ignore(
    test_actor_hold_validation_actor_hold_tests_test_large_unsent_replay_is_not_physical_tracking_but_live_still_enforces_it(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_actor_hold_validation_actor_hold_tests_test_powered_transport_requires_both_explicit_feedback_and_model_validation(
  v_self : V,
) -> V raise {
  let mut v_profile = obj_none()
  let mut v_row = obj_none()
  let mut v_nn = obj_none()
  let mut v_key = obj_none()
  let mut v_prior = obj_none()
  let mut v_broken = obj_none()
  let unpacked_1 = unpack(test_actor_hold_validation_initial(), 2)
  v_profile = get(unpacked_1, int(0L))
  v_row = get(unpacked_1, int(1L))
  v_nn = test_actor_validation_initial()
  ignore(
    call(
      v_row,
      "update",
      [],
      kw=fields([
        ("kind", txt("target")),
        ("profile", txt("suspended")),
        ("sequence", int(0L)),
        ("receipt_ms", txt("1000")),
        ("telemetry_receipt_ms", txt("1000")),
        ("telemetry_source_ns", txt("1000000000")),
      ]),
    ),
  )
  set(v_row, txt("inference"), get(v_nn, txt("inference")))
  set(get(v_row, txt("inference")), txt("input_packet_sequence"), int(1L))
  let cursor_2 = iterator(
    tuple([
      txt("inferred_at_ms"),
      txt("adapter_tick_ms"),
      txt("scheduled_tick_ms"),
      txt("input_receipt_ms"),
    ]),
  )
  while step(cursor_2) is Some(element_3) {
    v_key = element_3
    set(get(v_row, txt("inference")), v_key, txt("1000"))
  }
  v_prior = call(
    actor_validation_actor_validator_new(test_actor_validation_profile()),
    "actions",
    [get(v_row, txt("motors"))],
  )
  ignore(
    call(
      get(v_row, txt("inference")),
      "update",
      [],
      kw=fields([
        ("previous_applied_actions", v_prior),
        ("applied_actions", v_prior),
        (
          "requested_elbow_rad",
          sequence([op("neg", [real(0.1)]), op("neg", [real(0.1)])]),
        ),
        (
          "bounded_elbow_rad",
          sequence([op("neg", [real(0.1)]), op("neg", [real(0.1)])]),
        ),
      ]),
    ),
  )
  set(
    get(get(v_row, txt("inference")), txt("observation")),
    slice(int(64L), int(93L), obj_none()),
    v_prior,
  )
  under(
    invoke(
      attr(dependency("unittest.mock"), "patch"),
      [txt("time.time_ns")],
      kw=fields([("return_value", int(1000000000L))]),
    ),
    _ => {
      under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
        ignore(
          january_transport_validate_frame(
            v_row,
            obj_none(),
            obj_none(),
            txt("actor-elbows"),
            actor_validation_actor_validator_new(
              test_actor_validation_profile(),
            ),
            obj_none(),
            obj_none(),
            obj_none(),
          ),
        )
      })
      ignore(
        january_transport_validate_frame(
          v_row,
          obj_none(),
          obj_none(),
          txt("actor-elbows"),
          actor_validation_actor_validator_new(test_actor_validation_profile()),
          obj_none(),
          obj_none(),
          actor_hold_validation_actor_hold_validator_new(v_profile, flag(true)),
        ),
      )
      v_broken = call(dependency("copy"), "deepcopy", [v_row])
      set(
        get(get(v_broken, txt("inference")), txt("raw_actions")),
        int(23L),
        real(1.0),
      )
      under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
        ignore(
          january_transport_validate_frame(
            v_broken,
            obj_none(),
            obj_none(),
            txt("actor-elbows"),
            actor_validation_actor_validator_new(
              test_actor_validation_profile(),
            ),
            obj_none(),
            obj_none(),
            actor_hold_validation_actor_hold_validator_new(
              v_profile,
              flag(true),
            ),
          ),
        )
      })
    },
  )
  obj_none()
}

///|
test "ActorHoldTests powered transport requires both explicit feedback and model validation" {
  boot()
  ignore(
    test_actor_hold_validation_actor_hold_tests_test_powered_transport_requires_both_explicit_feedback_and_model_validation(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_actor_hold_validation_actor_hold_tests_test_numeric_feedback_updates_only_with_new_inference(
  v_self : V,
) -> V raise {
  let mut v_profile = obj_none()
  let mut v_row = obj_none()
  let mut v_owner = obj_none()
  let mut v_update = obj_none()
  let mut v_meta = obj_none()
  let unpacked_1 = unpack(test_actor_hold_validation_initial(), 2)
  v_profile = get(unpacked_1, int(0L))
  v_row = get(unpacked_1, int(1L))
  v_owner = actor_hold_validation_actor_hold_validator_new(
    v_profile,
    flag(true),
  )
  ignore(call(v_owner, "validate", [v_row]))
  ignore(
    call(v_owner, "validate", [call(dependency("copy"), "deepcopy", [v_row])]),
  )
  v_update = call(dependency("copy"), "deepcopy", [v_row])
  v_meta = get(v_update, txt("actor_position_hold"))
  ignore(
    call(
      v_meta,
      "update",
      [],
      kw=fields([
        ("input_packet_sequence", int(11L)),
        ("input_arrival_ns", txt("1020000000")),
        ("input_source_ns", txt("1020000000")),
        ("update_ms", txt("1020")),
      ]),
    ),
  )
  set(
    get(v_meta, txt("input_position")),
    int(7L),
    op("isub", [get(get(v_meta, txt("input_position")), int(7L)), real(0.001)]),
  )
  ignore(
    call(
      get(v_update, txt("inference")),
      "update",
      [],
      kw=fields([
        ("inference_sequence", int(1L)),
        ("input_packet_sequence", int(11L)),
        ("input_receipt_ms", txt("1020")),
        ("adapter_tick_ms", txt("1020")),
      ]),
    ),
  )
  set(get(get(v_update, txt("motors")), int(7L)), txt("tau"), real(0.001))
  set(
    get(get(v_update, txt("motors")), int(3L)),
    txt("pos"),
    op("neg", [real(0.11)]),
  )
  ignore(call(v_owner, "validate", [v_update]))
  ignore(
    call(v_self, "assertAlmostEqual", [
      get(attr(attr(v_owner, "feedback"), "bias"), int(7L)),
      real(0.001),
    ]),
  )
  obj_none()
}

///|
test "ActorHoldTests numeric feedback updates only with new inference" {
  boot()
  ignore(
    test_actor_hold_validation_actor_hold_tests_test_numeric_feedback_updates_only_with_new_inference(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_actor_hold_validation_actor_hold_tests_test_tampering_stale_clocks_and_nonleg_effort_rejected(
  v_self : V,
) -> V raise {
  let mut v_kind = obj_none()
  let mut v_profile = obj_none()
  let mut v_row = obj_none()
  let mut v_owner = obj_none()
  let cursor_1 = iterator(
    tuple([
      txt("clock"),
      txt("nonleg"),
      txt("leg"),
      txt("position"),
      txt("profile"),
      txt("heartbeat"),
    ]),
  )
  while step(cursor_1) is Some(element_2) {
    v_kind = element_2
    let unpacked_3 = unpack(test_actor_hold_validation_initial(), 2)
    v_profile = get(unpacked_3, int(0L))
    v_row = get(unpacked_3, int(1L))
    v_owner = actor_hold_validation_actor_hold_validator_new(
      v_profile,
      flag(true),
    )
    if truth(op("eq", [v_kind, txt("heartbeat")])) {
      ignore(
        call(v_owner, "validate", [
          call(dependency("copy"), "deepcopy", [v_row]),
        ]),
      )
    }
    if truth(op("eq", [v_kind, txt("clock")])) {
      set(
        get(v_row, txt("actor_position_hold")),
        txt("input_packet_sequence"),
        int(2L),
      )
    }
    if truth(op("eq", [v_kind, txt("nonleg")])) {
      set(get(get(v_row, txt("motors")), int(4L)), txt("tau"), real(0.01))
    }
    if truth(op("eq", [v_kind, txt("leg")])) {
      set(get(get(v_row, txt("motors")), int(7L)), txt("tau"), real(0.01))
    }
    if truth(op("eq", [v_kind, txt("position")])) {
      set(
        get(get(v_row, txt("motors")), int(7L)),
        txt("pos"),
        op("iadd", [
          get(get(get(v_row, txt("motors")), int(7L)), txt("pos")),
          real(0.001),
        ]),
      )
    }
    if truth(op("eq", [v_kind, txt("profile")])) {
      set(
        get(get(v_row, txt("actor_position_hold")), txt("settings")),
        txt("integral_gain_nm_per_rad_s"),
        real(60.0),
      )
    }
    if truth(op("eq", [v_kind, txt("heartbeat")])) {
      set(get(get(v_row, txt("motors")), int(7L)), txt("tau"), real(0.001))
    }
    under(call(v_self, "subTest", [], kw=fields([("kind", v_kind)])), _ => {
      under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
        ignore(call(v_owner, "validate", [v_row]))
      })
    })
  }
  obj_none()
}

///|
test "ActorHoldTests tampering stale clocks and nonleg effort rejected" {
  boot()
  ignore(
    test_actor_hold_validation_actor_hold_tests_test_tampering_stale_clocks_and_nonleg_effort_rejected(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}
