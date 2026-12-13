///|
fn audit_actor_targets_main() -> V raise {
  let mut v_args = obj_none()
  let mut v_config_path = obj_none()
  let mut v_trace_path = obj_none()
  let mut v_output = obj_none()
  let mut v_options = obj_none()
  let mut v_status_path = obj_none()
  let mut v_hold_path = obj_none()
  let mut v_hold_validator = obj_none()
  let mut v_profile = obj_none()
  let mut v_validator = obj_none()
  let mut v_baseline = obj_none()
  let mut v_previous = obj_none()
  let mut v_policy = obj_none()
  let mut v_model_steps = obj_none()
  let mut v_packets = obj_none()
  let mut v_clipped = obj_none()
  let mut v_limited = obj_none()
  let mut v_raw_min = obj_none()
  let mut v_raw_max = obj_none()
  let mut v_applied_min = obj_none()
  let mut v_applied_max = obj_none()
  let mut v_stopped = obj_none()
  let mut v_shadow = obj_none()
  let mut v_effort_seed = obj_none()
  let mut v_line = obj_none()
  let mut v_row = obj_none()
  let mut v_motors = obj_none()
  let mut v_current_seed = obj_none()
  let mut v_slot = obj_none()
  let mut v_motor = obj_none()
  let mut v_sample = obj_none()
  let mut v_i = obj_none()
  let mut v_report = obj_none()
  v_args = get(
    attr(dependency("sys"), "argv"),
    slice(int(1L), obj_none(), obj_none()),
  )
  ensure(
    truth(op("ge", [invoke(built("len"), [v_args]), int(3L)])) &&
    truth(
      op("eq", [
        op("mod", [
          op("sub", [invoke(built("len"), [v_args]), int(3L)]),
          int(2L),
        ]),
        int(0L),
      ]),
    ),
    "audit_actor_targets_main guard 1",
  )
  let unpacked_1 = unpack(
    invoke(built("map"), [
      attr(dependency("pathlib"), "Path"),
      get(v_args, slice(obj_none(), int(3L), obj_none())),
    ]),
    3,
  )
  v_config_path = get(unpacked_1, int(0L))
  v_trace_path = get(unpacked_1, int(1L))
  v_output = get(unpacked_1, int(2L))
  v_options = invoke(built("dict"), [
    invoke(built("zip"), [
      get(v_args, slice(int(3L), obj_none(), int(2L))),
      get(v_args, slice(int(4L), obj_none(), int(2L))),
    ]),
  ])
  ensure(
    truth(
      op("le", [
        invoke(built("set"), [v_options]),
        invoke(built("set"), [
          sequence([txt("--status"), txt("--hold-profile")]),
        ]),
      ]),
    ),
    "audit_actor_targets_main guard 2",
  )
  v_status_path = if truth(op("contains", [v_options, txt("--status")])) {
    call(dependency("pathlib"), "Path", [get(v_options, txt("--status"))])
  } else {
    obj_none()
  }
  v_hold_path = if truth(op("contains", [v_options, txt("--hold-profile")])) {
    call(dependency("pathlib"), "Path", [get(v_options, txt("--hold-profile"))])
  } else {
    obj_none()
  }
  v_hold_validator = if truth(v_hold_path) {
    actor_hold_validation_actor_hold_validator_new(
      call(dependency("json"), "loads", [call(v_hold_path, "read_text", [])]),
      flag(true),
    )
  } else {
    obj_none()
  }
  if truth(v_hold_validator) {
    ensure(!same(v_status_path, obj_none()), "audit_actor_targets_main guard 3")
  }
  ensure(
    !truth(call(v_output, "exists", [])),
    "audit_actor_targets_main guard 4",
  )
  v_profile = call(dependency("json"), "loads", [
    call(v_config_path, "read_text", []),
  ])
  v_validator = actor_validation_actor_validator_new(v_profile)
  let value_2 = obj_none()
  v_baseline = value_2
  v_previous = value_2
  let value_3 = int(0L)
  v_policy = value_3
  v_model_steps = value_3
  v_packets = value_3
  v_clipped = sequence([int(0L), int(0L)])
  v_limited = sequence([int(0L), int(0L)])
  let unpacked_4 = unpack(
    tuple([
      op("mul", [sequence([attr(dependency("math"), "inf")]), int(2L)]),
      op("mul", [
        sequence([op("neg", [attr(dependency("math"), "inf")])]),
        int(2L),
      ]),
    ]),
    2,
  )
  v_raw_min = get(unpacked_4, int(0L))
  v_raw_max = get(unpacked_4, int(1L))
  let unpacked_5 = unpack(
    tuple([
      op("mul", [sequence([attr(dependency("math"), "inf")]), int(2L)]),
      op("mul", [
        sequence([op("neg", [attr(dependency("math"), "inf")])]),
        int(2L),
      ]),
    ]),
    2,
  )
  v_applied_min = get(unpacked_5, int(0L))
  v_applied_max = get(unpacked_5, int(1L))
  v_stopped = flag(false)
  v_shadow = obj_none()
  v_effort_seed = obj_none()
  let cursor_6 = iterator(call(v_trace_path, "open", []))
  while step(cursor_6) is Some(element_7) {
    v_line = element_7
    v_row = call(dependency("json"), "loads", [v_line])
    if truth(op("eq", [get(v_row, txt("kind")), txt("stop")])) {
      ensure(
        truth(op("eq", [get(v_row, txt("reason")), txt("stage complete")])) &&
        !truth(v_stopped),
        "audit_actor_targets_main guard 5",
      )
      v_stopped = flag(true)
      continue
    }
    ensure(
      !truth(v_stopped) &&
      truth(op("eq", [get(v_row, txt("kind")), txt("target")])) &&
      truth(op("eq", [get(v_row, txt("stage")), txt("actor-elbows")])),
      "audit_actor_targets_main guard 6",
    )
    ensure(
      truth(op("eq", [get(v_row, txt("sequence")), v_packets])) &&
      truth(op("eq", [get(v_row, txt("profile")), txt("suspended")])),
      "audit_actor_targets_main guard 7",
    )
    ensure(
      truth(op("eq", [get(v_row, txt("action")), int(11L)])) &&
      truth(op("eq", [get(v_row, txt("axes")), sequence([int(0L), int(0L)])])),
      "audit_actor_targets_main guard 8",
    )
    ensure(
      truth(
        op("eq", [
          get(v_row, txt("motor_ids")),
          invoke(built("list"), [invoke(built("range"), [int(24L)])]),
        ]),
      ),
      "audit_actor_targets_main guard 9",
    )
    ensure(
      truth(
        op("le", [
          get(get(v_row, txt("inference")), txt("input_packet_sequence")),
          get(v_row, txt("packet_sequence")),
        ]),
      ),
      "audit_actor_targets_main guard 10",
    )
    if same(v_shadow, obj_none()) {
      v_shadow = get(v_row, txt("shadow"))
    }
    ensure(
      truth(op("eq", [get(v_row, txt("shadow")), v_shadow])),
      "audit_actor_targets_main guard 11",
    )
    v_motors = get(v_row, txt("motors"))
    if truth(v_hold_validator) {
      ignore(call(v_hold_validator, "validate", [v_row]))
    } else {
      ensure(
        same(call(v_row, "get", [txt("actor_position_hold")]), obj_none()),
        "audit_actor_targets_main guard 12",
      )
    }
    if !same(
        call(v_row, "get", [txt("reported_leg_effort_shadow")]),
        obj_none(),
      ) {
      v_current_seed = shadow_effort_validation_validate_shadow_effort(
        v_row, v_baseline,
      )
      if same(v_baseline, obj_none()) {
        ensure(
          !same(v_status_path, obj_none()),
          "captured status required for reported-effort shadow",
        )
        ignore(
          shadow_effort_validation_verify_seed_capture(
            v_current_seed, v_status_path,
          ),
        )
        v_effort_seed = v_current_seed
      }
      ensure(
        truth(op("eq", [v_current_seed, v_effort_seed])),
        "audit_actor_targets_main guard 13",
      )
    } else {
      ensure(same(v_effort_seed, obj_none()), "shadow effort seed disappeared")
    }
    ensure(
      truth(op("eq", [invoke(built("len"), [v_motors]), int(24L)])) &&
      truth(
        op("eq", [
          {
            let collection_8 = sequence([])
            let cursor_10 = iterator(v_motors)
            while step(cursor_10) is Some(item_9) {
              let v_m = item_9
              ignore(call(collection_8, "append", [get(v_m, txt("motor_id"))]))
            }
            collection_8
          },
          invoke(built("list"), [invoke(built("range"), [int(24L)])]),
        ]),
      ),
      "audit_actor_targets_main guard 14",
    )
    let cursor_11 = iterator(invoke(built("enumerate"), [v_motors]))
    while step(cursor_11) is Some(element_12) {
      let unpacked_13 = unpack(element_12, 2)
      v_slot = get(unpacked_13, int(0L))
      v_motor = get(unpacked_13, int(1L))
      ensure(
        truth(
          invoke(built("all"), [
            {
              let collection_14 = sequence([])
              let cursor_16 = iterator(
                tuple([txt("pos"), txt("vel"), txt("tau"), txt("kp"), txt("kd")]),
              )
              while step(cursor_16) is Some(item_15) {
                let v_k = item_15
                ignore(
                  call(collection_14, "append", [
                    call(dependency("math"), "isfinite", [get(v_motor, v_k)]),
                  ]),
                )
              }
              collection_14
            },
          ]),
        ),
        "audit_actor_targets_main guard 15",
      )
      ensure(
        truth(op("eq", [get(v_motor, txt("vel")), int(0L)])),
        "audit_actor_targets_main guard 16",
      )
      if same(v_effort_seed, obj_none()) &&
        !(truth(v_hold_validator) &&
        truth(op("contains", [shadow_effort_validation_legs(), v_slot]))) {
        ensure(
          truth(op("eq", [get(v_motor, txt("tau")), int(0L)])),
          "audit_actor_targets_main guard 17",
        )
      }
      ensure(
        truth(
          op("eq", [
            get(v_motor, txt("kp")),
            if truth(op("eq", [v_slot, int(23L)])) {
              int(0L)
            } else {
              int(50L)
            },
          ]),
        ),
        "audit_actor_targets_main guard 18",
      )
      ensure(
        truth(
          op("eq", [
            get(v_motor, txt("kd")),
            if truth(
                op("contains", [
                  tuple([int(9L), int(10L), int(20L), int(21L)]),
                  v_slot,
                ]),
              ) {
              int(1L)
            } else {
              int(5L)
            },
          ]),
        ),
        "audit_actor_targets_main guard 19",
      )
      if truth(v_baseline) &&
        !truth(op("contains", [tuple([int(3L), int(14L)]), v_slot])) {
        if truth(v_hold_validator) &&
          truth(op("contains", [shadow_effort_validation_legs(), v_slot])) {
          ensure(
            truth(
              invoke(built("all"), [
                {
                  let collection_17 = sequence([])
                  let cursor_19 = iterator(
                    tuple([
                      txt("motor_id"),
                      txt("pos"),
                      txt("vel"),
                      txt("kp"),
                      txt("kd"),
                    ]),
                  )
                  while step(cursor_19) is Some(item_18) {
                    let v_k = item_18
                    ignore(
                      call(collection_17, "append", [
                        flag(
                          truth(
                            op("eq", [
                              get(v_motor, v_k),
                              get(get(v_baseline, v_slot), v_k),
                            ]),
                          ),
                        ),
                      ]),
                    )
                  }
                  collection_17
                },
              ]),
            ),
            "audit_actor_targets_main guard 20",
          )
        } else {
          ensure(
            truth(op("eq", [v_motor, get(v_baseline, v_slot)])),
            "audit_actor_targets_main guard 21",
          )
        }
      }
    }
    ensure(
      truth(op("eq", [get(get(v_motors, int(23L)), txt("pos")), int(0L)])),
      "audit_actor_targets_main guard 22",
    )
    if same(v_baseline, obj_none()) {
      v_baseline = v_motors
    }
    if truth(v_previous) {
      ensure(
        truth(
          op("gt", [
            invoke(built("int"), [get(v_row, txt("receipt_ms"))]),
            invoke(built("int"), [get(v_previous, txt("receipt_ms"))]),
          ]),
        ),
        "audit_actor_targets_main guard 23",
      )
      ensure(
        truth(
          op("gt", [
            invoke(built("int"), [get(v_row, txt("telemetry_source_ns"))]),
            invoke(built("int"), [get(v_previous, txt("telemetry_source_ns"))]),
          ]),
        ),
        "audit_actor_targets_main guard 24",
      )
    }
    ignore(call(v_validator, "validate", [v_row, v_baseline, v_previous]))
    v_sample = get(v_row, txt("inference"))
    if same(v_previous, obj_none()) ||
      truth(
        op("ne", [
          get(v_sample, txt("inference_sequence")),
          get(get(v_previous, txt("inference")), txt("inference_sequence")),
        ]),
      ) {
      v_model_steps = op("iadd", [v_model_steps, int(1L)])
      if truth(op("eq", [get(v_sample, txt("phase")), txt("policy")])) {
        v_policy = op("iadd", [v_policy, int(1L)])
        let cursor_20 = iterator(
          invoke(built("enumerate"), [tuple([int(3L), int(14L)])]),
        )
        while step(cursor_20) is Some(element_21) {
          let unpacked_22 = unpack(element_21, 2)
          v_i = get(unpacked_22, int(0L))
          v_slot = get(unpacked_22, int(1L))
          set(
            v_clipped,
            v_i,
            op("iadd", [
              get(v_clipped, v_i),
              flag(
                truth(
                  op("ne", [
                    get(get(v_sample, txt("requested_elbow_rad")), v_i),
                    get(get(v_sample, txt("bounded_elbow_rad")), v_i),
                  ]),
                ),
              ),
            ]),
          )
          set(
            v_limited,
            v_i,
            op("iadd", [
              get(v_limited, v_i),
              get(get(v_sample, txt("rate_limited")), v_i),
            ]),
          )
          set(
            v_raw_min,
            v_i,
            invoke(built("min"), [
              get(v_raw_min, v_i),
              get(get(v_sample, txt("raw_elbow_rad")), v_i),
            ]),
          )
          set(
            v_raw_max,
            v_i,
            invoke(built("max"), [
              get(v_raw_max, v_i),
              get(get(v_sample, txt("raw_elbow_rad")), v_i),
            ]),
          )
          set(
            v_applied_min,
            v_i,
            invoke(built("min"), [
              get(v_applied_min, v_i),
              get(get(v_motors, v_slot), txt("pos")),
            ]),
          )
          set(
            v_applied_max,
            v_i,
            invoke(built("max"), [
              get(v_applied_max, v_i),
              get(get(v_motors, v_slot), txt("pos")),
            ]),
          )
        }
      }
    }
    v_previous = v_row
    v_packets = op("iadd", [v_packets, int(1L)])
  }
  ensure(
    truth(v_stopped) && truth(op("gt", [v_policy, int(500L)])),
    "audit_actor_targets_main guard 25",
  )
  let cursor_23 = iterator(tuple([int(3L), int(14L)]))
  while step(cursor_23) is Some(element_24) {
    v_slot = element_24
    ensure(
      truth(
        op("eq", [
          get(get(v_previous, txt("motors")), v_slot),
          get(v_baseline, v_slot),
        ]),
      ),
      "audit_actor_targets_main guard 26",
    )
  }
  if truth(v_hold_validator) {
    ignore(call(v_hold_validator, "verify_capture", [v_status_path]))
  }
  v_report = invoke(
    built("dict"),
    [],
    kw=fields([
      ("passed", flag(true)),
      ("scope", txt("saved command proposals; not a physical wire audit")),
      ("shadow", v_shadow),
      ("model_id", get(v_profile, txt("model_id"))),
      ("target_heartbeats", v_packets),
      ("reported_leg_effort_shadow", v_effort_seed),
      ("powered_takeover_qualified", flag(false)),
      ("inference_updates", v_model_steps),
      ("policy_updates", v_policy),
      ("status_motor_records", int(24L)),
      (
        "fixed_motor_records",
        if truth(v_hold_validator) {
          int(10L)
        } else {
          int(22L)
        },
      ),
      ("fixed_position_records", int(22L)),
      ("actor_position_hold", flag(!same(v_hold_validator, obj_none()))),
      ("raw_inputs_verified", flag(!same(v_hold_validator, obj_none()))),
      (
        "actor_config_sha256",
        call(
          call(dependency("hashlib"), "sha256", [
            call(v_config_path, "read_bytes", []),
          ]),
          "hexdigest",
          [],
        ),
      ),
      (
        "hold_profile_sha256",
        if truth(v_hold_path) {
          call(
            call(dependency("hashlib"), "sha256", [
              call(v_hold_path, "read_bytes", []),
            ]),
            "hexdigest",
            [],
          )
        } else {
          obj_none()
        },
      ),
      (
        "maximum_holding_bias_nm",
        if truth(v_hold_validator) {
          attr(attr(v_hold_validator, "feedback"), "maximum_bias_nm")
        } else {
          obj_none()
        },
      ),
      ("max_fixed_target_change", int(0L)),
      ("targets_returned_exactly", flag(true)),
      (
        "policy_authority",
        get(get(v_profile, txt("adapter")), txt("policy_authority")),
      ),
      ("position_bounded_policy_ticks", v_clipped),
      ("rate_limited_policy_ticks", v_limited),
      (
        "raw_elbow_range_rad",
        invoke(
          built("dict"),
          [],
          kw=fields([("minimum", v_raw_min), ("maximum", v_raw_max)]),
        ),
      ),
      (
        "applied_elbow_range_rad",
        invoke(
          built("dict"),
          [],
          kw=fields([("minimum", v_applied_min), ("maximum", v_applied_max)]),
        ),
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
