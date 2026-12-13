///|
fn test_shadow_effort_validation_candidate() -> V raise {
  let mut v_result = obj_none()
  let mut v_i = obj_none()
  v_result = test_drum_transport_row()
  set(v_result, txt("shadow"), flag(true))
  set(v_result, txt("stage"), txt("hold"))
  set(
    v_result,
    txt("reported_leg_effort_shadow"),
    invoke(
      built("dict"),
      [],
      kw=fields([
        ("format", txt("moonrobo.e1-reported-leg-effort-shadow.v1")),
        ("power_qualified", flag(false)),
        ("seed_packet_sequence", int(1L)),
        (
          "seed_arrival_ns",
          invoke(built("str"), [
            op("mul", [
              invoke(built("int"), [get(v_result, txt("telemetry_receipt_ms"))]),
              int(1000000L),
            ]),
          ]),
        ),
        (
          "seed_position",
          {
            let collection_1 = sequence([])
            let cursor_3 = iterator(get(v_result, txt("motors")))
            while step(cursor_3) is Some(item_2) {
              let v_m = item_2
              ignore(call(collection_1, "append", [get(v_m, txt("pos"))]))
            }
            collection_1
          },
        ),
        ("seed_velocity", op("mul", [sequence([real(0.01)]), int(24L)])),
        ("reported_torque", op("mul", [sequence([real(2.0)]), int(24L)])),
      ]),
    ),
  )
  let cursor_4 = iterator(shadow_effort_validation_legs())
  while step(cursor_4) is Some(element_5) {
    v_i = element_5
    set(
      get(get(v_result, txt("motors")), v_i),
      txt("tau"),
      op("add", [
        real(2.0),
        op("mul", [
          get(get(get(v_result, txt("motors")), v_i), txt("kd")),
          real(0.01),
        ]),
      ]),
    )
  }
  return v_result
}

///|
fn test_shadow_effort_validation_position_candidates() -> V raise {
  let mut v_first = obj_none()
  let mut v_seed_q = obj_none()
  let mut v_settings = obj_none()
  let mut v_rows = obj_none()
  let mut v_tick = obj_none()
  let mut v_current = obj_none()
  let mut v_source = obj_none()
  let mut v_arrival = obj_none()
  let mut v_q = obj_none()
  v_first = test_drum_transport_row()
  ignore(
    call(
      v_first,
      "update",
      [],
      kw=fields([
        ("shadow", flag(true)),
        ("stage", txt("hold")),
        ("reported_leg_effort_shadow", obj_none()),
      ]),
    ),
  )
  v_seed_q = {
    let collection_1 = sequence([])
    let cursor_3 = iterator(get(v_first, txt("motors")))
    while step(cursor_3) is Some(item_2) {
      let v_m = item_2
      ignore(call(collection_1, "append", [get(v_m, txt("pos"))]))
    }
    collection_1
  }
  v_settings = invoke(
    built("dict"),
    [],
    kw=fields([
      ("format", txt("moonrobo.e1-position-hold-shadow.v1")),
      ("power_qualified", flag(false)),
      ("integral_gain_nm_per_rad_s", real(50.0)),
      ("maximum_error_rad", real(0.017453292519943295)),
      (
        "bias_limit_nm",
        {
          let collection_4 = sequence([])
          let cursor_6 = iterator(invoke(built("range"), [int(24L)]))
          while step(cursor_6) is Some(item_5) {
            let v_i = item_5
            ignore(
              call(collection_4, "append", [
                if truth(op("contains", [shadow_effort_validation_legs(), v_i])) {
                  real(7.5)
                } else {
                  real(0.0)
                },
              ]),
            )
          }
          collection_4
        },
      ),
      (
        "slew_limit_nm_per_s",
        {
          let collection_7 = sequence([])
          let cursor_9 = iterator(invoke(built("range"), [int(24L)]))
          while step(cursor_9) is Some(item_8) {
            let v_i = item_8
            ignore(
              call(collection_7, "append", [
                if truth(op("contains", [shadow_effort_validation_legs(), v_i])) {
                  real(7.5)
                } else {
                  real(0.0)
                },
              ]),
            )
          }
          collection_7
        },
      ),
    ]),
  )
  v_rows = sequence([])
  let cursor_10 = iterator(invoke(built("range"), [int(2L)]))
  while step(cursor_10) is Some(element_11) {
    v_tick = element_11
    v_current = call(dependency("copy"), "deepcopy", [v_first])
    v_source = op("add", [int(1000000000L), op("mul", [v_tick, int(20000000L)])])
    v_arrival = op("add", [
      int(1000000000L),
      op("mul", [v_tick, int(20000000L)]),
    ])
    ignore(
      call(
        v_current,
        "update",
        [],
        kw=fields([
          ("sequence", v_tick),
          (
            "receipt_ms",
            invoke(built("str"), [op("floordiv", [v_arrival, int(1000000L)])]),
          ),
          (
            "telemetry_receipt_ms",
            invoke(built("str"), [op("floordiv", [v_arrival, int(1000000L)])]),
          ),
          ("telemetry_source_ns", invoke(built("str"), [v_source])),
        ]),
      ),
    )
    v_q = call(v_seed_q, "copy", [])
    set(
      v_q,
      int(7L),
      op("isub", [get(v_q, int(7L)), op("mul", [real(0.001), v_tick])]),
    )
    set(
      get(get(v_current, txt("motors")), int(7L)),
      txt("tau"),
      if truth(v_tick) {
        op("mul", [
          op("mul", [
            real(50.0),
            op("sub", [get(v_seed_q, int(7L)), get(v_q, int(7L))]),
          ]),
          real(0.02),
        ])
      } else {
        real(0.0)
      },
    )
    set(
      v_current,
      txt("position_hold_shadow"),
      invoke(
        built("dict"),
        [],
        kw=fields([
          ("settings", call(dependency("copy"), "deepcopy", [v_settings])),
          ("power_qualified", flag(false)),
          ("seed_packet_sequence", int(10L)),
          ("seed_arrival_ns", txt("1000000000")),
          ("seed_source_ns", txt("1000000000")),
          ("seed_position", call(v_seed_q, "copy", [])),
          ("input_packet_sequence", op("add", [int(10L), v_tick])),
          ("input_arrival_ns", invoke(built("str"), [v_arrival])),
          ("input_source_ns", invoke(built("str"), [v_source])),
          ("input_position", v_q),
          ("input_velocity", op("mul", [sequence([real(0.0)]), int(24L)])),
        ]),
      ),
    )
    ignore(call(v_rows, "append", [v_current]))
  }
  return v_rows
}

///|
fn test_shadow_effort_validation_trial_candidates() -> V raise {
  let mut v_profile = obj_none()
  let mut v_rows = obj_none()
  let mut v_start = obj_none()
  let mut v_tick = obj_none()
  let mut v_current = obj_none()
  let mut v_meta = obj_none()
  let mut v_knee = obj_none()
  v_profile = call(dependency("json"), "loads", [
    call(
      call(
        call(dependency("pathlib"), "Path", [deployment_file()]),
        "with_name",
        [txt("position-hold-trial.json")],
      ),
      "read_text",
      [],
    ),
  ])
  v_rows = test_shadow_effort_validation_position_candidates()
  v_start = op("sub", [
    op("floordiv", [call(dependency("time"), "time_ns", []), int(1000000L)]),
    int(20L),
  ])
  let cursor_1 = iterator(invoke(built("enumerate"), [v_rows]))
  while step(cursor_1) is Some(element_2) {
    let unpacked_3 = unpack(element_2, 2)
    v_tick = get(unpacked_3, int(0L))
    v_current = get(unpacked_3, int(1L))
    v_meta = call(v_current, "pop", [txt("position_hold_shadow")])
    set(
      v_meta,
      txt("settings"),
      call(dependency("copy"), "deepcopy", [get(v_profile, txt("feedback"))]),
    )
    set(
      v_meta,
      txt("trial_profile"),
      call(dependency("copy"), "deepcopy", [v_profile]),
    )
    set(
      v_meta,
      txt("seed_arrival_ns"),
      invoke(built("str"), [op("mul", [v_start, int(1000000L)])]),
    )
    set(
      v_meta,
      txt("input_arrival_ns"),
      invoke(built("str"), [
        op("mul", [
          op("add", [v_start, op("mul", [v_tick, int(20L)])]),
          int(1000000L),
        ]),
      ]),
    )
    ignore(
      call(
        v_current,
        "update",
        [],
        kw=fields([
          ("shadow", flag(false)),
          ("position_hold_trial", v_meta),
          (
            "receipt_ms",
            invoke(built("str"), [
              op("add", [v_start, op("mul", [v_tick, int(20L)])]),
            ]),
          ),
          (
            "telemetry_receipt_ms",
            invoke(built("str"), [
              op("add", [v_start, op("mul", [v_tick, int(20L)])]),
            ]),
          ),
        ]),
      ),
    )
    v_knee = op("neg", [real(0.00476837158203125)])
    let value_4 = v_knee
    set(get(get(v_current, txt("motors")), int(19L)), txt("pos"), value_4)
    set(get(v_meta, txt("seed_position")), int(19L), value_4)
    set(get(v_meta, txt("input_position")), int(19L), value_4)
    set(
      v_current,
      txt("current_pose_commissioning"),
      invoke(
        built("dict"),
        [],
        kw=fields([
          ("format", txt("moonrobo.e1-current-pose-commissioning.v1")),
          ("scope", txt("unchanged-raw-hold-and-elbows-only")),
          ("expected_knee_raw_rad", v_knee),
          ("evidence_sha256", op("mul", [txt("a"), int(64L)])),
        ]),
      ),
    )
  }
  return tuple([v_profile, v_rows])
}

///|
fn test_shadow_effort_validation_shadow_effort_tests_test_seed_must_match_captured_values_and_complete_error_free_ids(
  v_self : V,
) -> V raise {
  let mut v_seed = obj_none()
  let mut v_record = obj_none()
  let mut v_directory = obj_none()
  let mut v_path = obj_none()
  let mut v_kind = obj_none()
  let mut v_changed = obj_none()
  v_seed = get(
    test_shadow_effort_validation_candidate(),
    txt("reported_leg_effort_shadow"),
  )
  v_record = invoke(
    built("dict"),
    [],
    kw=fields([
      ("motor_ids", invoke(built("list"), [invoke(built("range"), [int(24L)])])),
      (
        "packet",
        invoke(
          built("dict"),
          [],
          kw=fields([
            ("seq", get(v_seed, txt("seed_packet_sequence"))),
            ("arrival_ns", get(v_seed, txt("seed_arrival_ns"))),
            ("q", get(v_seed, txt("seed_position"))),
            ("qd", get(v_seed, txt("seed_velocity"))),
            ("tau", get(v_seed, txt("reported_torque"))),
            ("error", op("mul", [sequence([int(0L)]), int(24L)])),
          ]),
        ),
      ),
    ]),
  )
  under(call(dependency("tempfile"), "TemporaryDirectory", []), context_value => {
    v_directory = context_value
    v_path = op("truediv", [
      call(dependency("pathlib"), "Path", [v_directory]),
      txt("status.ndjson"),
    ])
    ignore(
      call(v_path, "write_text", [
        op("add", [call(dependency("json"), "dumps", [v_record]), txt("\n")]),
      ]),
    )
    ignore(shadow_effort_validation_verify_seed_capture(v_seed, v_path))
    let cursor_1 = iterator(
      tuple([txt("torque"), txt("missing"), txt("error"), txt("ids")]),
    )
    while step(cursor_1) is Some(element_2) {
      v_kind = element_2
      v_changed = call(dependency("copy"), "deepcopy", [v_record])
      if truth(op("eq", [v_kind, txt("torque")])) {
        set(
          get(get(v_changed, txt("packet")), txt("tau")),
          int(7L),
          op("iadd", [
            get(get(get(v_changed, txt("packet")), txt("tau")), int(7L)),
            real(0.01),
          ]),
        )
      }
      if truth(op("eq", [v_kind, txt("missing")])) {
        set(
          get(v_changed, txt("packet")),
          txt("seq"),
          op("iadd", [get(get(v_changed, txt("packet")), txt("seq")), int(1L)]),
        )
      }
      if truth(op("eq", [v_kind, txt("error")])) {
        set(get(get(v_changed, txt("packet")), txt("error")), int(7L), int(1L))
      }
      if truth(op("eq", [v_kind, txt("ids")])) {
        set(get(v_changed, txt("motor_ids")), int(7L), int(8L))
      }
      ignore(
        call(v_path, "write_text", [
          op("add", [call(dependency("json"), "dumps", [v_changed]), txt("\n")]),
        ]),
      )
      under(call(v_self, "subTest", [], kw=fields([("kind", v_kind)])), _ => {
        under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
          ignore(shadow_effort_validation_verify_seed_capture(v_seed, v_path))
        })
      })
    }
  })
  obj_none()
}

///|
test "ShadowEffortTests seed must match captured values and complete error free ids" {
  boot()
  ignore(
    test_shadow_effort_validation_shadow_effort_tests_test_seed_must_match_captured_values_and_complete_error_free_ids(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_shadow_effort_validation_shadow_effort_tests_test_constant_seed_preserves_all_hold_records(
  _v_self : V,
) -> V raise {
  let mut v_first = obj_none()
  v_first = test_shadow_effort_validation_candidate()
  ignore(shadow_effort_validation_validate_shadow_effort(v_first, obj_none()))
  ignore(
    shadow_effort_validation_validate_shadow_effort(
      call(dependency("copy"), "deepcopy", [v_first]),
      get(v_first, txt("motors")),
    ),
  )
  obj_none()
}

///|
test "ShadowEffortTests constant seed preserves all hold records" {
  boot()
  ignore(
    test_shadow_effort_validation_shadow_effort_tests_test_constant_seed_preserves_all_hold_records(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_shadow_effort_validation_shadow_effort_tests_test_zero_bad_effort_changed_target_and_power_claim_rejected(
  v_self : V,
) -> V raise {
  let mut v_kind = obj_none()
  let mut v_current = obj_none()
  let cursor_1 = iterator(
    tuple([
      txt("zero"),
      txt("effort"),
      txt("target"),
      txt("qualification"),
      txt("shadow"),
    ]),
  )
  while step(cursor_1) is Some(element_2) {
    v_kind = element_2
    v_current = test_shadow_effort_validation_candidate()
    if truth(op("eq", [v_kind, txt("zero")])) {
      set(
        get(
          get(v_current, txt("reported_leg_effort_shadow")),
          txt("reported_torque"),
        ),
        int(7L),
        real(0.0),
      )
    }
    if truth(op("eq", [v_kind, txt("effort")])) {
      set(
        get(get(v_current, txt("motors")), int(7L)),
        txt("tau"),
        op("iadd", [
          get(get(get(v_current, txt("motors")), int(7L)), txt("tau")),
          real(0.1),
        ]),
      )
    }
    if truth(op("eq", [v_kind, txt("target")])) {
      set(
        get(get(v_current, txt("motors")), int(7L)),
        txt("pos"),
        op("iadd", [
          get(get(get(v_current, txt("motors")), int(7L)), txt("pos")),
          real(0.1),
        ]),
      )
    }
    if truth(op("eq", [v_kind, txt("qualification")])) {
      set(
        get(v_current, txt("reported_leg_effort_shadow")),
        txt("power_qualified"),
        flag(true),
      )
    }
    if truth(op("eq", [v_kind, txt("shadow")])) {
      set(v_current, txt("shadow"), flag(false))
    }
    under(call(v_self, "subTest", [], kw=fields([("kind", v_kind)])), _ => {
      under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
        ignore(
          shadow_effort_validation_validate_shadow_effort(v_current, obj_none()),
        )
      })
    })
  }
  obj_none()
}

///|
test "ShadowEffortTests zero bad effort changed target and power claim rejected" {
  boot()
  ignore(
    test_shadow_effort_validation_shadow_effort_tests_test_zero_bad_effort_changed_target_and_power_claim_rejected(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_shadow_effort_validation_shadow_effort_tests_test_toggling_shadow_or_zeroing_torque_cannot_promote_hypothesis(
  v_self : V,
) -> V raise {
  let mut v_current = obj_none()
  let mut v_motor = obj_none()
  v_current = test_shadow_effort_validation_candidate()
  set(v_current, txt("shadow"), flag(false))
  let cursor_1 = iterator(get(v_current, txt("motors")))
  while step(cursor_1) is Some(element_2) {
    v_motor = element_2
    set(v_motor, txt("tau"), real(0.0))
  }
  under(
    call(v_self, "assertRaisesRegex", [
      built("AssertionError"),
      txt("unqualified reported effort"),
    ]),
    _ => {
      ignore(
        january_transport_validate_frame(
          v_current,
          obj_none(),
          obj_none(),
          txt("hold"),
          obj_none(),
          obj_none(),
          obj_none(),
          obj_none(),
        ),
      )
    },
  )
  obj_none()
}

///|
test "ShadowEffortTests toggling shadow or zeroing torque cannot promote hypothesis" {
  boot()
  ignore(
    test_shadow_effort_validation_shadow_effort_tests_test_toggling_shadow_or_zeroing_torque_cannot_promote_hypothesis(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_shadow_effort_validation_position_feedback_tests_test_position_math_and_raw_binding_do_not_depend_on_reported_torque(
  v_self : V,
) -> V raise {
  let mut v_rows = obj_none()
  let mut v_torque = obj_none()
  let mut v_audit = obj_none()
  let mut v_current = obj_none()
  let mut v_capture = obj_none()
  let mut v_meta = obj_none()
  let mut v_packet = obj_none()
  let mut v_directory = obj_none()
  let mut v_path = obj_none()
  v_rows = test_shadow_effort_validation_position_candidates()
  let cursor_1 = iterator(
    tuple([
      obj_none(),
      op("mul", [sequence([real(0.0)]), int(24L)]),
      op("mul", [sequence([real(90.0)]), int(24L)]),
    ]),
  )
  while step(cursor_1) is Some(element_2) {
    v_torque = element_2
    v_audit = shadow_effort_validation_position_hold_audit_new(obj_none())
    let cursor_3 = iterator(v_rows)
    while step(cursor_3) is Some(element_4) {
      v_current = element_4
      ignore(call(v_audit, "observe", [v_current]))
    }
    v_capture = sequence([])
    let cursor_5 = iterator(v_rows)
    while step(cursor_5) is Some(element_6) {
      v_current = element_6
      v_meta = get(v_current, txt("position_hold_shadow"))
      v_packet = invoke(
        built("dict"),
        [],
        kw=fields([
          ("seq", get(v_meta, txt("input_packet_sequence"))),
          ("arrival_ns", get(v_meta, txt("input_arrival_ns"))),
          ("source_ns", get(v_meta, txt("input_source_ns"))),
          ("q", get(v_meta, txt("input_position"))),
          ("qd", get(v_meta, txt("input_velocity"))),
          ("error", op("mul", [sequence([int(0L)]), int(24L)])),
        ]),
      )
      if !same(v_torque, obj_none()) {
        set(v_packet, txt("tau"), v_torque)
      }
      ignore(
        call(v_capture, "append", [
          invoke(
            built("dict"),
            [],
            kw=fields([
              (
                "motor_ids",
                invoke(built("list"), [invoke(built("range"), [int(24L)])]),
              ),
              ("packet", v_packet),
            ]),
          ),
        ]),
      )
    }
    under(call(dependency("tempfile"), "TemporaryDirectory", []), context_value => {
      v_directory = context_value
      v_path = op("truediv", [
        call(dependency("pathlib"), "Path", [v_directory]),
        txt("status.ndjson"),
      ])
      ignore(
        call(v_path, "write_text", [
          op("add", [
            call(txt("\n"), "join", [
              invoke(built("map"), [
                attr(dependency("json"), "dumps"),
                v_capture,
              ]),
            ]),
            txt("\n"),
          ]),
        ]),
      )
      ignore(call(v_audit, "verify_capture", [v_path]))
      set(
        get(get(v_capture, int(1L)), txt("packet")),
        txt("q"),
        call(
          get(get(get(v_capture, int(1L)), txt("packet")), txt("q")),
          "copy",
          [],
        ),
      )
      set(
        get(get(get(v_capture, int(1L)), txt("packet")), txt("q")),
        int(7L),
        op("iadd", [
          get(
            get(get(get(v_capture, int(1L)), txt("packet")), txt("q")),
            int(7L),
          ),
          real(0.0001),
        ]),
      )
      ignore(
        call(v_path, "write_text", [
          op("add", [
            call(txt("\n"), "join", [
              invoke(built("map"), [
                attr(dependency("json"), "dumps"),
                v_capture,
              ]),
            ]),
            txt("\n"),
          ]),
        ]),
      )
      under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
        ignore(call(v_audit, "verify_capture", [v_path]))
      })
    })
  }
  obj_none()
}

///|
test "PositionFeedbackTests position math and raw binding do not depend on reported torque" {
  boot()
  ignore(
    test_shadow_effort_validation_position_feedback_tests_test_position_math_and_raw_binding_do_not_depend_on_reported_torque(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_shadow_effort_validation_position_feedback_tests_test_forged_position_effort_gains_missing_mode_and_drift_are_rejected(
  v_self : V,
) -> V raise {
  let mut v_fault = obj_none()
  let mut v_first = obj_none()
  let mut v_second = obj_none()
  let mut v_audit = obj_none()
  let cursor_1 = iterator(
    tuple([
      txt("position"),
      txt("effort"),
      txt("gains"),
      txt("shadow"),
      txt("drift"),
      txt("settings"),
      txt("reserved"),
    ]),
  )
  while step(cursor_1) is Some(element_2) {
    v_fault = element_2
    let unpacked_3 = unpack(
      test_shadow_effort_validation_position_candidates(),
      2,
    )
    v_first = get(unpacked_3, int(0L))
    v_second = get(unpacked_3, int(1L))
    v_audit = shadow_effort_validation_position_hold_audit_new(obj_none())
    ignore(call(v_audit, "observe", [v_first]))
    if truth(op("eq", [v_fault, txt("position")])) {
      set(
        get(get(v_second, txt("motors")), int(7L)),
        txt("pos"),
        op("iadd", [
          get(get(get(v_second, txt("motors")), int(7L)), txt("pos")),
          real(0.001),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("effort")])) {
      set(
        get(get(v_second, txt("motors")), int(7L)),
        txt("tau"),
        op("iadd", [
          get(get(get(v_second, txt("motors")), int(7L)), txt("tau")),
          real(0.001),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("gains")])) {
      set(
        get(get(v_second, txt("motors")), int(7L)),
        txt("kp"),
        op("iadd", [
          get(get(get(v_second, txt("motors")), int(7L)), txt("kp")),
          real(1.0),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("shadow")])) {
      set(v_second, txt("shadow"), flag(false))
    }
    if truth(op("eq", [v_fault, txt("drift")])) {
      set(
        get(get(v_second, txt("position_hold_shadow")), txt("input_position")),
        int(7L),
        op("isub", [
          get(
            get(
              get(v_second, txt("position_hold_shadow")),
              txt("input_position"),
            ),
            int(7L),
          ),
          real(0.02),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("settings")])) {
      set(
        get(get(v_second, txt("position_hold_shadow")), txt("settings")),
        txt("integral_gain_nm_per_rad_s"),
        op("iadd", [
          get(
            get(get(v_second, txt("position_hold_shadow")), txt("settings")),
            txt("integral_gain_nm_per_rad_s"),
          ),
          real(1.0),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("reserved")])) {
      set(get(get(v_second, txt("motors")), int(23L)), txt("tau"), real(0.001))
    }
    under(call(v_self, "subTest", [], kw=fields([("fault", v_fault)])), _ => {
      under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
        ignore(call(v_audit, "observe", [v_second]))
      })
    })
  }
  obj_none()
}

///|
test "PositionFeedbackTests forged position effort gains missing mode and drift are rejected" {
  boot()
  ignore(
    test_shadow_effort_validation_position_feedback_tests_test_forged_position_effort_gains_missing_mode_and_drift_are_rejected(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_shadow_effort_validation_position_feedback_tests_test_position_shadow_cannot_be_promoted_even_after_zeroing_effort(
  v_self : V,
) -> V raise {
  let mut v_current = obj_none()
  v_current = get(test_shadow_effort_validation_position_candidates(), int(0L))
  set(v_current, txt("shadow"), flag(false))
  under(
    call(v_self, "assertRaisesRegex", [
      built("AssertionError"),
      txt("unqualified position feedback"),
    ]),
    _ => {
      ignore(
        january_transport_validate_frame(
          v_current,
          obj_none(),
          obj_none(),
          txt("hold"),
          obj_none(),
          obj_none(),
          obj_none(),
          obj_none(),
        ),
      )
    },
  )
  obj_none()
}

///|
test "PositionFeedbackTests position shadow cannot be promoted even after zeroing effort" {
  boot()
  ignore(
    test_shadow_effort_validation_position_feedback_tests_test_position_shadow_cannot_be_promoted_even_after_zeroing_effort(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_shadow_effort_validation_position_hold_trial_tests_test_live_trial_requires_explicit_profile_and_independent_math(
  v_self : V,
) -> V raise {
  let mut v_profile = obj_none()
  let mut v_first = obj_none()
  let mut v_second = obj_none()
  let mut v_validator = obj_none()
  let mut v_baseline = obj_none()
  let unpacked_1 = unpack(test_shadow_effort_validation_trial_candidates(), 2)
  v_profile = get(unpacked_1, int(0L))
  let unpacked_2 = unpack(get(unpacked_1, int(1L)), 2)
  v_first = get(unpacked_2, int(0L))
  v_second = get(unpacked_2, int(1L))
  under(
    call(v_self, "assertRaisesRegex", [
      built("AssertionError"),
      txt("explicit finite"),
    ]),
    _ => {
      ignore(
        january_transport_validate_frame(
          v_first,
          obj_none(),
          obj_none(),
          txt("hold"),
          obj_none(),
          obj_none(),
          obj_none(),
          obj_none(),
        ),
      )
    },
  )
  v_validator = shadow_effort_validation_position_hold_audit_new(v_profile)
  v_baseline = january_transport_validate_frame(
    v_first,
    obj_none(),
    obj_none(),
    txt("hold"),
    obj_none(),
    v_validator,
    obj_none(),
    obj_none(),
  )
  ignore(
    january_transport_validate_frame(
      v_second,
      v_baseline,
      v_first,
      txt("hold"),
      obj_none(),
      v_validator,
      obj_none(),
      obj_none(),
    ),
  )
  ignore(
    call(v_self, "assertGreater", [
      get(get(get(v_second, txt("motors")), int(7L)), txt("tau")),
      int(0L),
    ]),
  )
  ignore(
    call(v_self, "assertEqual", [
      {
        let collection_3 = sequence([])
        let cursor_5 = iterator(v_baseline)
        while step(cursor_5) is Some(item_4) {
          let v_m = item_4
          ignore(call(collection_3, "append", [get(v_m, txt("pos"))]))
        }
        collection_3
      },
      {
        let collection_6 = sequence([])
        let cursor_8 = iterator(get(v_second, txt("motors")))
        while step(cursor_8) is Some(item_7) {
          let v_m = item_7
          ignore(call(collection_6, "append", [get(v_m, txt("pos"))]))
        }
        collection_6
      },
    ]),
  )
  obj_none()
}

///|
test "PositionHoldTrialTests live trial requires explicit profile and independent math" {
  boot()
  ignore(
    test_shadow_effort_validation_position_hold_trial_tests_test_live_trial_requires_explicit_profile_and_independent_math(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_shadow_effort_validation_position_hold_trial_tests_test_trial_rejects_forged_effort_changed_positions_and_missing_metadata(
  v_self : V,
) -> V raise {
  let mut v_fault = obj_none()
  let mut v_profile = obj_none()
  let mut v_first = obj_none()
  let mut v_second = obj_none()
  let mut v_validator = obj_none()
  let mut v_baseline = obj_none()
  let cursor_1 = iterator(
    tuple([
      txt("effort"),
      txt("position"),
      txt("gain"),
      txt("metadata"),
      txt("nonleg"),
      txt("shadow"),
    ]),
  )
  while step(cursor_1) is Some(element_2) {
    v_fault = element_2
    let unpacked_3 = unpack(test_shadow_effort_validation_trial_candidates(), 2)
    v_profile = get(unpacked_3, int(0L))
    let unpacked_4 = unpack(get(unpacked_3, int(1L)), 2)
    v_first = get(unpacked_4, int(0L))
    v_second = get(unpacked_4, int(1L))
    v_validator = shadow_effort_validation_position_hold_audit_new(v_profile)
    v_baseline = january_transport_validate_frame(
      v_first,
      obj_none(),
      obj_none(),
      txt("hold"),
      obj_none(),
      v_validator,
      obj_none(),
      obj_none(),
    )
    if truth(op("eq", [v_fault, txt("effort")])) {
      set(
        get(get(v_second, txt("motors")), int(7L)),
        txt("tau"),
        op("iadd", [
          get(get(get(v_second, txt("motors")), int(7L)), txt("tau")),
          real(0.1),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("position")])) {
      set(
        get(get(v_second, txt("motors")), int(7L)),
        txt("pos"),
        op("iadd", [
          get(get(get(v_second, txt("motors")), int(7L)), txt("pos")),
          real(0.001),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("gain")])) {
      set(
        get(get(v_second, txt("motors")), int(7L)),
        txt("kp"),
        op("iadd", [
          get(get(get(v_second, txt("motors")), int(7L)), txt("kp")),
          int(1L),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("metadata")])) {
      ignore(call(v_second, "pop", [txt("position_hold_trial")]))
    }
    if truth(op("eq", [v_fault, txt("nonleg")])) {
      set(
        get(get(v_second, txt("motors")), int(3L)),
        txt("tau"),
        op("iadd", [
          get(get(get(v_second, txt("motors")), int(3L)), txt("tau")),
          real(0.1),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("shadow")])) {
      set(v_second, txt("shadow"), flag(true))
    }
    under(call(v_self, "subTest", [], kw=fields([("fault", v_fault)])), _ => {
      under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
        ignore(
          january_transport_validate_frame(
            v_second,
            v_baseline,
            v_first,
            txt("hold"),
            obj_none(),
            v_validator,
            obj_none(),
            obj_none(),
          ),
        )
      })
    })
  }
  obj_none()
}

///|
test "PositionHoldTrialTests trial rejects forged effort changed positions and missing metadata" {
  boot()
  ignore(
    test_shadow_effort_validation_position_hold_trial_tests_test_trial_rejects_forged_effort_changed_positions_and_missing_metadata(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_shadow_effort_validation_position_hold_trial_tests_test_profile_and_shadow_evidence_cannot_be_silently_changed(
  v_self : V,
) -> V raise {
  let mut v_profile = obj_none()
  let mut _discard = obj_none()
  let mut v_field = obj_none()
  let mut v_value = obj_none()
  let mut v_changed = obj_none()
  let mut v_directory = obj_none()
  let mut v_config = obj_none()
  let mut v_evidence = obj_none()
  let unpacked_1 = unpack(test_shadow_effort_validation_trial_candidates(), 2)
  v_profile = get(unpacked_1, int(0L))
  _discard = get(unpacked_1, int(1L))
  let cursor_2 = iterator(
    tuple([
      tuple([txt("maximum_active_ms"), int(15000L)]),
      tuple([txt("power_qualified"), flag(true)]),
    ]),
  )
  while step(cursor_2) is Some(element_3) {
    let unpacked_4 = unpack(element_3, 2)
    v_field = get(unpacked_4, int(0L))
    v_value = get(unpacked_4, int(1L))
    v_changed = call(dependency("copy"), "deepcopy", [v_profile])
    set(v_changed, v_field, v_value)
    under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
      ignore(
        shadow_effort_validation_validate_position_trial_profile(v_changed),
      )
    })
  }
  under(call(dependency("tempfile"), "TemporaryDirectory", []), context_value => {
    v_directory = context_value
    v_config = op("truediv", [
      call(dependency("pathlib"), "Path", [v_directory]),
      txt("trial.json"),
    ])
    v_evidence = op("truediv", [
      call(dependency("pathlib"), "Path", [v_directory]),
      txt("proof.json"),
    ])
    ignore(
      call(v_config, "write_text", [
        call(dependency("json"), "dumps", [v_profile]),
      ]),
    )
    ignore(call(v_evidence, "write_text", [txt("{}")]))
    under(
      call(v_self, "assertRaisesRegex", [
        built("AssertionError"),
        txt("digest mismatch"),
      ]),
      _ => {
        ignore(
          shadow_effort_validation_load_position_trial(v_config, v_evidence),
        )
      },
    )
  })
  obj_none()
}

///|
test "PositionHoldTrialTests profile and shadow evidence cannot be silently changed" {
  boot()
  ignore(
    test_shadow_effort_validation_position_hold_trial_tests_test_profile_and_shadow_evidence_cannot_be_silently_changed(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}
