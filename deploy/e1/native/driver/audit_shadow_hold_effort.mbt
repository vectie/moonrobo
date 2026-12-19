///|
fn audit_shadow_hold_effort_audit_position_trial(
  v_directory : V,
  v_profile_path : V,
  v_evidence_path : V,
  v_output : V,
) -> V raise {
  let mut v_profile = obj_none()
  let mut v_session = obj_none()
  let mut v_live = obj_none()
  let mut v_audit = obj_none()
  let mut v_reason = obj_none()
  let mut v_line = obj_none()
  let mut v_row = obj_none()
  let mut v_complete = obj_none()
  let mut v_planner = obj_none()
  let mut v_result = obj_none()
  ensure(
    !truth(call(v_output, "exists", [])),
    "audit_shadow_hold_effort_audit_position_trial guard 1",
  )
  v_profile = shadow_effort_validation_load_position_trial(
    v_profile_path, v_evidence_path,
  )
  v_session = call(dependency("json"), "loads", [
    call(op("truediv", [v_directory, txt("session.json")]), "read_text", []),
  ])
  v_live = flag(truth(op("eq", [get(v_session, txt("kind")), txt("live")])))
  ensure(
    truth(
      op("contains", [
        tuple([txt("live"), txt("shadow")]),
        get(v_session, txt("kind")),
      ]),
    ) &&
    truth(op("eq", [get(v_session, txt("stage")), txt("hold")])),
    "audit_shadow_hold_effort_audit_position_trial guard 2",
  )
  ensure(
    same(get(v_session, txt("command_writers_created")), v_live),
    "audit_shadow_hold_effort_audit_position_trial guard 3",
  )
  v_audit = shadow_effort_validation_position_hold_audit_new(v_profile)
  v_reason = obj_none()
  let cursor_1 = iterator(
    call(op("truediv", [v_directory, txt("targets.ndjson")]), "open", []),
  )
  while step(cursor_1) is Some(element_2) {
    v_line = element_2
    if !truth(call(v_line, "startswith", [txt("{")])) {
      ensure(
        !same(v_reason, obj_none()) &&
        truth(op("eq", [call(v_line, "strip", []), v_reason])),
        "audit_shadow_hold_effort_audit_position_trial guard 4",
      )
      continue
    }
    v_row = call(dependency("json"), "loads", [v_line])
    if truth(op("eq", [get(v_row, txt("kind")), txt("stop")])) {
      ensure(
        same(v_reason, obj_none()),
        "audit_shadow_hold_effort_audit_position_trial guard 5",
      )
      v_reason = get(v_row, txt("reason"))
      continue
    }
    ensure(
      same(v_reason, obj_none()) &&
      same(get(v_row, txt("shadow")), flag(!truth(v_live))),
      "audit_shadow_hold_effort_audit_position_trial guard 6",
    )
    ignore(call(v_audit, "observe", [v_row]))
  }
  ensure(
    truth(op("gt", [attr(v_audit, "count"), int(0L)])) &&
    !same(v_reason, obj_none()),
    "audit_shadow_hold_effort_audit_position_trial guard 7",
  )
  ignore(
    call(v_audit, "verify_capture", [
      op("truediv", [v_directory, txt("status.ndjson")]),
    ]),
  )
  v_complete = {
    let candidate_3 = flag(truth(op("eq", [v_reason, txt("stage complete")])))
    if truth(candidate_3) {
      flag(
        {
          let lower_4 = get(v_session, txt("planner_status"))
          let middle_5 = get(v_session, txt("sender_status"))
          truth(op("eq", [lower_4, middle_5])) &&
          truth(op("eq", [middle_5, int(0L)]))
        },
      )
    } else {
      candidate_3
    }
  }
  if truth(v_complete) {
    v_planner = call(dependency("json"), "loads", [
      call(op("truediv", [v_directory, txt("planner.json")]), "read_text", []),
    ])
    ensure(
      same(get(v_planner, txt("software_stage_completed")), flag(true)) &&
      ({
        let lower_6 = int(1000L)
        let middle_7 = get(v_planner, txt("active_ms"))
        truth(op("le", [lower_6, middle_7])) &&
        truth(op("le", [middle_7, int(1040L)]))
      }),
      "audit_shadow_hold_effort_audit_position_trial guard 8",
    )
    ensure(
      truth(op("eq", [get(v_planner, txt("fixed_position_records")), int(24L)])) &&
      truth(op("eq", [get(v_planner, txt("fixed_motor_records")), int(12L)])),
      "audit_shadow_hold_effort_audit_position_trial guard 9",
    )
  }
  v_result = invoke(
    built("dict"),
    [],
    kw=fields([
      ("calculation_audit_passed", flag(true)),
      ("hold_completed", v_complete),
      ("live", v_live),
      ("stop_reason", v_reason),
      ("target_heartbeats", attr(v_audit, "count")),
      ("fixed_position_records", int(24L)),
      ("maximum_bias_nm", attr(v_audit, "maximum_bias_nm")),
      ("physical_handback_verified", flag(false)),
      ("powered_takeover_qualified", flag(false)),
    ]),
  )
  ignore(
    call(v_output, "write_text", [
      op("add", [
        call(
          dependency("json"),
          "dumps",
          [v_result],
          kw=fields([("indent", int(2L))]),
        ),
        txt("\n"),
      ]),
    ]),
  )
  ignore(
    invoke(built("print"), [
      call(
        dependency("json"),
        "dumps",
        [v_result],
        kw=fields([("indent", int(2L))]),
      ),
    ]),
  )
  obj_none()
}

///|
fn audit_shadow_hold_effort_main() -> V raise {
  let mut v_directory = obj_none()
  let mut v_profile_path = obj_none()
  let mut v_output = obj_none()
  let mut v_session = obj_none()
  let mut v_live = obj_none()
  let mut v_validator = obj_none()
  let mut v_reason = obj_none()
  let mut v_line = obj_none()
  let mut v_row = obj_none()
  let mut v_complete = obj_none()
  let mut v_planner = obj_none()
  let mut v_report = obj_none()
  let mut v_baseline = obj_none()
  let mut v_seed = obj_none()
  let mut v_stopped = obj_none()
  let mut v_count = obj_none()
  let mut v_position = obj_none()
  let mut v_position_mode = obj_none()
  let mut v_final_meta = obj_none()
  let mut v_active_position = obj_none()
  let mut v_current = obj_none()
  if truth(
      op("eq", [
        invoke(built("len"), [attr(dependency("sys"), "argv")]),
        int(5L),
      ]),
    ) &&
    truth(
      op("eq", [
        get(attr(dependency("sys"), "argv"), int(1L)),
        txt("--supported-elbow"),
      ]),
    ) {
    let unpacked_1 = unpack(
      invoke(built("map"), [
        attr(dependency("pathlib"), "Path"),
        get(
          attr(dependency("sys"), "argv"),
          slice(int(2L), obj_none(), obj_none()),
        ),
      ]),
      3,
    )
    v_directory = get(unpacked_1, int(0L))
    v_profile_path = get(unpacked_1, int(1L))
    v_output = get(unpacked_1, int(2L))
    ensure(
      !truth(call(v_output, "exists", [])),
      "audit_shadow_hold_effort_main guard 1",
    )
    v_session = call(dependency("json"), "loads", [
      call(op("truediv", [v_directory, txt("session.json")]), "read_text", []),
    ])
    v_live = flag(truth(op("eq", [get(v_session, txt("kind")), txt("live")])))
    ensure(
      truth(
        op("contains", [
          tuple([txt("live"), txt("shadow")]),
          get(v_session, txt("kind")),
        ]),
      ) &&
      truth(op("eq", [get(v_session, txt("stage")), txt("supported-elbow")])),
      "audit_shadow_hold_effort_main guard 2",
    )
    ensure(
      same(get(v_session, txt("command_writers_created")), v_live),
      "audit_shadow_hold_effort_main guard 3",
    )
    v_validator = supported_elbow_validation_supported_elbow_validator_new(
      supported_elbow_validation_load_profile(v_profile_path, obj_none()).0,
      flag(!truth(v_live)),
    )
    v_reason = obj_none()
    let cursor_2 = iterator(
      call(op("truediv", [v_directory, txt("targets.ndjson")]), "open", []),
    )
    while step(cursor_2) is Some(element_3) {
      v_line = element_3
      if !truth(call(v_line, "startswith", [txt("{")])) {
        ensure(
          !same(v_reason, obj_none()) &&
          truth(op("eq", [call(v_line, "strip", []), v_reason])),
          "audit_shadow_hold_effort_main guard 4",
        )
        continue
      }
      v_row = call(dependency("json"), "loads", [v_line])
      if truth(op("eq", [get(v_row, txt("kind")), txt("stop")])) {
        ensure(
          same(v_reason, obj_none()),
          "audit_shadow_hold_effort_main guard 5",
        )
        v_reason = get(v_row, txt("reason"))
      } else {
        ensure(
          same(v_reason, obj_none()),
          "audit_shadow_hold_effort_main guard 6",
        )
        ignore(call(v_validator, "validate", [v_row]))
      }
    }
    ensure(
      truth(op("gt", [attr(attr(v_validator, "feedback"), "count"), int(0L)])) &&
      !same(v_reason, obj_none()),
      "supported elbow audit requires target events and a terminal stop",
    )
    ignore(
      call(v_validator, "verify_capture", [
        op("truediv", [v_directory, txt("status.ndjson")]),
      ]),
    )
    v_complete = {
      let candidate_4 = flag(truth(op("eq", [v_reason, txt("stage complete")])))
      if truth(candidate_4) {
        flag(
          {
            let lower_5 = get(v_session, txt("planner_status"))
            let middle_6 = get(v_session, txt("sender_status"))
            truth(op("eq", [lower_5, middle_6])) &&
            truth(op("eq", [middle_6, int(0L)]))
          },
        )
      } else {
        candidate_4
      }
    }
    if truth(v_complete) {
      ensure(
        truth(call(v_validator, "returned", [])),
        "audit_shadow_hold_effort_main guard 8",
      )
      v_planner = call(dependency("json"), "loads", [
        call(op("truediv", [v_directory, txt("planner.json")]), "read_text", []),
      ])
      ensure(
        same(get(v_planner, txt("software_stage_completed")), flag(true)) &&
        ({
          let lower_7 = int(18500L)
          let middle_8 = get(v_planner, txt("active_ms"))
          truth(op("le", [lower_7, middle_8])) &&
          truth(op("le", [middle_8, int(18540L)]))
        }),
        "audit_shadow_hold_effort_main guard 9",
      )
    }
    v_report = invoke(
      built("dict"),
      [],
      kw=fields([
        ("passed", v_complete),
        ("calculation_audit_passed", flag(true)),
        ("live", v_live),
        ("command_writers_created", v_live),
        (
          "profile_sha256",
          call(
            call(dependency("hashlib"), "sha256", [
              call(v_profile_path, "read_bytes", []),
            ]),
            "hexdigest",
            [],
          ),
        ),
        ("target_heartbeats", attr(attr(v_validator, "feedback"), "count")),
        ("sdk_stance", attr(v_validator, "sdk_stance")),
        ("final_reference_frame", attr(v_validator, "previous_frame")),
        ("targets_returned_exactly", call(v_validator, "returned", [])),
        ("fixed_leg_position_records", int(12L)),
        ("moving_slots", sequence([int(3L)])),
        (
          "maximum_bias_nm",
          attr(attr(v_validator, "feedback"), "maximum_bias_nm"),
        ),
        ("physical_handback_verified", flag(false)),
        ("powered_takeover_qualified", flag(false)),
        ("stop_reason", v_reason),
      ]),
    )
    ignore(
      call(v_output, "write_text", [
        op("add", [
          call(
            dependency("json"),
            "dumps",
            [v_report],
            kw=fields([("indent", int(2L))]),
          ),
          txt("\n"),
        ]),
      ]),
    )
    ignore(
      invoke(built("print"), [
        call(
          dependency("json"),
          "dumps",
          [v_report],
          kw=fields([("indent", int(2L))]),
        ),
      ]),
    )
    return obj_none()
  }
  if truth(
      op("eq", [
        invoke(built("len"), [attr(dependency("sys"), "argv")]),
        int(6L),
      ]),
    ) &&
    truth(
      op("eq", [get(attr(dependency("sys"), "argv"), int(1L)), txt("--trial")]),
    ) {
    ignore(
      {
        let values_9 = unpack(
          invoke(built("map"), [
            attr(dependency("pathlib"), "Path"),
            get(
              attr(dependency("sys"), "argv"),
              slice(int(2L), obj_none(), obj_none()),
            ),
          ]),
          4,
        )
        audit_shadow_hold_effort_audit_position_trial(
          get(values_9, int(0L)),
          get(values_9, int(1L)),
          get(values_9, int(2L)),
          get(values_9, int(3L)),
        )
      },
    )
    return obj_none()
  }
  let unpacked_10 = unpack(
    invoke(built("map"), [
      attr(dependency("pathlib"), "Path"),
      get(
        attr(dependency("sys"), "argv"),
        slice(int(1L), obj_none(), obj_none()),
      ),
    ]),
    2,
  )
  v_directory = get(unpacked_10, int(0L))
  v_output = get(unpacked_10, int(1L))
  ensure(
    !truth(call(v_output, "exists", [])),
    "audit_shadow_hold_effort_main guard 10",
  )
  v_session = call(dependency("json"), "loads", [
    call(op("truediv", [v_directory, txt("session.json")]), "read_text", []),
  ])
  v_planner = call(dependency("json"), "loads", [
    call(op("truediv", [v_directory, txt("planner.json")]), "read_text", []),
  ])
  ensure(
    truth(op("eq", [get(v_session, txt("kind")), txt("shadow")])) &&
    same(get(v_session, txt("command_writers_created")), flag(false)),
    "audit_shadow_hold_effort_main guard 11",
  )
  ensure(
    {
      let lower_11 = get(v_session, txt("planner_status"))
      let middle_12 = get(v_session, txt("sender_status"))
      truth(op("eq", [lower_11, middle_12])) &&
      truth(op("eq", [middle_12, int(0L)]))
    },
    "audit_shadow_hold_effort_main guard 12",
  )
  ensure(
    truth(op("eq", [get(v_planner, txt("stage")), txt("hold")])) &&
    same(get(v_planner, txt("software_stage_completed")), flag(true)),
    "audit_shadow_hold_effort_main guard 13",
  )
  ensure(
    truth(op("eq", [get(v_planner, txt("moving_slots")), sequence([])])) &&
    truth(op("ge", [get(v_planner, txt("active_ms")), int(1000L)])),
    "audit_shadow_hold_effort_main guard 14",
  )
  let value_13 = obj_none()
  v_baseline = value_13
  v_seed = value_13
  v_stopped = flag(false)
  v_count = int(0L)
  v_position = shadow_effort_validation_position_hold_audit_new(obj_none())
  v_position_mode = obj_none()
  v_final_meta = obj_none()
  let cursor_14 = iterator(
    call(op("truediv", [v_directory, txt("targets.ndjson")]), "open", []),
  )
  while step(cursor_14) is Some(element_15) {
    v_line = element_15
    v_row = call(dependency("json"), "loads", [v_line])
    if truth(op("eq", [get(v_row, txt("kind")), txt("stop")])) {
      ensure(
        truth(op("eq", [get(v_row, txt("reason")), txt("stage complete")])) &&
        !truth(v_stopped),
        "audit_shadow_hold_effort_main guard 15",
      )
      v_stopped = flag(true)
      continue
    }
    ensure(
      !truth(v_stopped) &&
      truth(op("eq", [get(v_row, txt("stage")), txt("hold")])) &&
      truth(op("eq", [get(v_row, txt("sequence")), v_count])),
      "audit_shadow_hold_effort_main guard 16",
    )
    v_active_position = flag(
      !same(call(v_row, "get", [txt("position_hold_shadow")]), obj_none()),
    )
    if same(v_position_mode, obj_none()) {
      v_position_mode = v_active_position
    }
    ensure(
      truth(op("eq", [v_active_position, v_position_mode])),
      "audit_shadow_hold_effort_main guard 17",
    )
    if truth(v_position_mode) {
      ignore(call(v_position, "observe", [v_row]))
      v_final_meta = get(v_row, txt("position_hold_shadow"))
      v_count = op("iadd", [v_count, int(1L)])
      continue
    }
    v_current = shadow_effort_validation_validate_shadow_effort(
      v_row, v_baseline,
    )
    if same(v_baseline, obj_none()) {
      v_seed = v_current
      ignore(
        shadow_effort_validation_verify_seed_capture(
          v_seed,
          op("truediv", [v_directory, txt("status.ndjson")]),
        ),
      )
      v_baseline = get(v_row, txt("motors"))
    }
    ensure(
      truth(op("eq", [v_current, v_seed])),
      "audit_shadow_hold_effort_main guard 18",
    )
    v_count = op("iadd", [v_count, int(1L)])
  }
  ensure(
    truth(v_stopped) &&
    truth(op("gt", [v_count, int(0L)])) &&
    truth(op("eq", [get(v_planner, txt("reported_leg_effort_shadow")), v_seed])),
    "audit_shadow_hold_effort_main guard 19",
  )
  if truth(v_position_mode) {
    ensure(
      truth(op("ge", [get(v_planner, txt("active_ms")), int(15000L)])),
      "audit_shadow_hold_effort_main guard 20",
    )
    ignore(
      call(v_position, "verify_capture", [
        op("truediv", [v_directory, txt("status.ndjson")]),
      ]),
    )
    ensure(
      truth(
        op("eq", [get(v_planner, txt("position_hold_shadow")), v_final_meta]),
      ),
      "audit_shadow_hold_effort_main guard 21",
    )
    ensure(
      truth(op("eq", [get(v_planner, txt("fixed_position_records")), int(24L)])) &&
      truth(op("eq", [get(v_planner, txt("fixed_motor_records")), int(12L)])),
      "audit_shadow_hold_effort_main guard 22",
    )
  }
  v_report = invoke(
    built("dict"),
    [],
    kw=fields([
      ("passed", flag(true)),
      ("command_writers_created", flag(false)),
      ("powered_takeover_qualified", flag(false)),
      ("target_heartbeats", v_count),
      (
        "fixed_records",
        if truth(v_position_mode) {
          int(12L)
        } else {
          int(24L)
        },
      ),
      ("fixed_position_records", int(24L)),
      ("reported_leg_effort_shadow", v_seed),
      ("position_feedback_shadow", invoke(built("bool"), [v_position_mode])),
      (
        "maximum_bias_nm",
        if truth(v_position_mode) {
          attr(v_position, "maximum_bias_nm")
        } else {
          obj_none()
        },
      ),
      (
        "scope",
        if truth(v_position_mode) {
          txt("position-feedback hold shadow")
        } else {
          txt("reported-effort hold shadow")
        },
      ),
    ]),
  )
  ignore(
    call(v_output, "write_text", [
      op("add", [
        call(
          dependency("json"),
          "dumps",
          [v_report],
          kw=fields([("indent", int(2L))]),
        ),
        txt("\n"),
      ]),
    ]),
  )
  ignore(
    invoke(built("print"), [
      call(
        dependency("json"),
        "dumps",
        [v_report],
        kw=fields([("indent", int(2L))]),
      ),
    ]),
  )
  obj_none()
}
