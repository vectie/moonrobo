///|
fn shadow_effort_validation_legs() -> V raise {
  op("add", [
    invoke(built("tuple"), [invoke(built("range"), [int(5L), int(11L)])]),
    invoke(built("tuple"), [invoke(built("range"), [int(16L), int(22L)])]),
  ])
}

///|
fn shadow_effort_validation_validate_position_trial_profile(
  v_profile : V,
) -> V raise {
  let mut v_digest = obj_none()
  let mut v_settings = obj_none()
  let mut v_expected = obj_none()
  ensure(
    truth(
      op("eq", [
        get(v_profile, txt("format")),
        txt("moonrobo.e1-position-hold-trial.v1"),
      ]),
    ),
    "shadow_effort_validation_validate_position_trial_profile guard 1",
  )
  ensure(
    same(get(v_profile, txt("power_qualified")), flag(false)) &&
    truth(op("eq", [get(v_profile, txt("maximum_active_ms")), int(1000L)])),
    "shadow_effort_validation_validate_position_trial_profile guard 2",
  )
  v_digest = get(v_profile, txt("shadow_audit_sha256"))
  ensure(
    truth(op("eq", [invoke(built("len"), [v_digest]), int(64L)])) &&
    truth(
      invoke(built("all"), [
        {
          let collection_1 = sequence([])
          let cursor_3 = iterator(v_digest)
          while step(cursor_3) is Some(item_2) {
            let v_c = item_2
            ignore(
              call(collection_1, "append", [
                flag(truth(op("contains", [txt("0123456789abcdef"), v_c]))),
              ]),
            )
          }
          collection_1
        },
      ]),
    ),
    "shadow_effort_validation_validate_position_trial_profile guard 3",
  )
  v_settings = get(v_profile, txt("feedback"))
  ensure(
    truth(
      op("eq", [
        get(v_settings, txt("format")),
        txt("moonrobo.e1-position-hold-shadow.v1"),
      ]),
    ) &&
    same(get(v_settings, txt("power_qualified")), flag(false)),
    "shadow_effort_validation_validate_position_trial_profile guard 4",
  )
  ensure(
    truth(
      op("eq", [get(v_settings, txt("integral_gain_nm_per_rad_s")), real(50.0)]),
    ) &&
    truth(
      op("eq", [
        get(v_settings, txt("maximum_error_rad")),
        op("truediv", [attr(dependency("math"), "pi"), int(180L)]),
      ]),
    ),
    "shadow_effort_validation_validate_position_trial_profile guard 5",
  )
  v_expected = {
    let collection_4 = sequence([])
    let cursor_6 = iterator(invoke(built("range"), [int(24L)]))
    while step(cursor_6) is Some(item_5) {
      let v_i = item_5
      ignore(
        call(collection_4, "append", [
          if truth(
              op("contains", [
                tuple([int(7L), int(8L), int(18L), int(19L)]),
                v_i,
              ]),
            ) {
            real(7.5)
          } else if truth(
              op("contains", [
                tuple([int(5L), int(6L), int(16L), int(17L)]),
                v_i,
              ]),
            ) {
            real(4.5)
          } else if truth(
              op("contains", [
                tuple([int(9L), int(10L), int(20L), int(21L)]),
                v_i,
              ]),
            ) {
            real(3.5)
          } else {
            real(0.0)
          },
        ]),
      )
    }
    collection_4
  }
  ensure(
    truth(op("eq", [get(v_settings, txt("bias_limit_nm")), v_expected])) &&
    truth(op("eq", [get(v_settings, txt("slew_limit_nm_per_s")), v_expected])),
    "shadow_effort_validation_validate_position_trial_profile guard 6",
  )
  obj_none()
}

///|
fn shadow_effort_validation_load_position_trial(
  v_profile_path : V,
  v_shadow_audit_path : V,
) -> V raise {
  let mut v_profile = obj_none()
  let mut v_proof = obj_none()
  let mut v_evidence = obj_none()
  v_profile = call(dependency("json"), "loads", [
    call(v_profile_path, "read_text", []),
  ])
  ignore(shadow_effort_validation_validate_position_trial_profile(v_profile))
  v_proof = call(v_shadow_audit_path, "read_bytes", [])
  ensure(
    truth(
      op("eq", [
        call(call(dependency("hashlib"), "sha256", [v_proof]), "hexdigest", []),
        get(v_profile, txt("shadow_audit_sha256")),
      ]),
    ),
    "shadow evidence digest mismatch",
  )
  v_evidence = call(dependency("json"), "loads", [v_proof])
  ensure(
    same(get(v_evidence, txt("passed")), flag(true)) &&
    same(get(v_evidence, txt("position_feedback_shadow")), flag(true)),
    "shadow_effort_validation_load_position_trial guard 1",
  )
  ensure(
    same(get(v_evidence, txt("command_writers_created")), flag(false)) &&
    same(get(v_evidence, txt("powered_takeover_qualified")), flag(false)),
    "shadow_effort_validation_load_position_trial guard 2",
  )
  ensure(
    truth(op("eq", [get(v_evidence, txt("fixed_position_records")), int(24L)])) &&
    truth(op("ge", [get(v_evidence, txt("target_heartbeats")), int(1000L)])),
    "shadow_effort_validation_load_position_trial guard 3",
  )
  return v_profile
}

///|
fn shadow_effort_validation_verify_seed_capture(
  v_seed : V,
  v_path : V,
) -> V raise {
  let mut v_trace = obj_none()
  let mut v_line = obj_none()
  let mut v_record = obj_none()
  let mut v_packet = obj_none()
  let mut v_key = obj_none()
  let mut v_field = obj_none()
  let mut found = false
  under(call(v_path, "open", []), context_value => {
    v_trace = context_value
    let cursor_1 = iterator(v_trace)
    while step(cursor_1) is Some(element_2) {
      v_line = element_2
      v_record = call(dependency("json"), "loads", [v_line])
      v_packet = get(v_record, txt("packet"))
      if truth(
          op("eq", [
            get(v_packet, txt("seq")),
            get(v_seed, txt("seed_packet_sequence")),
          ]),
        ) {
        ensure(
          truth(
            op("eq", [
              get(v_record, txt("motor_ids")),
              invoke(built("list"), [invoke(built("range"), [int(24L)])]),
            ]),
          ) &&
          truth(
            op("eq", [
              get(v_packet, txt("error")),
              op("mul", [sequence([int(0L)]), int(24L)]),
            ]),
          ),
          "shadow_effort_validation_verify_seed_capture guard 1",
        )
        ensure(
          truth(
            op("eq", [
              get(v_packet, txt("arrival_ns")),
              get(v_seed, txt("seed_arrival_ns")),
            ]),
          ),
          "shadow_effort_validation_verify_seed_capture guard 2",
        )
        let cursor_3 = iterator(
          tuple([
            tuple([txt("q"), txt("seed_position")]),
            tuple([txt("qd"), txt("seed_velocity")]),
            tuple([txt("tau"), txt("reported_torque")]),
          ]),
        )
        while step(cursor_3) is Some(element_4) {
          let unpacked_5 = unpack(element_4, 2)
          v_key = get(unpacked_5, int(0L))
          v_field = get(unpacked_5, int(1L))
          ensure(
            truth(op("eq", [get(v_packet, v_key), get(v_seed, v_field)])),
            "shadow seed differs from captured telemetry",
          )
        }
        found = true
        return ()
      }
    }
  })
  if found {
    return obj_none()
  }
  raise @bridge.Dependency(
    invoke(built("AssertionError"), [
      txt("shadow seed sequence missing from capture"),
    ]),
  )
}

///|
fn shadow_effort_validation_validate_shadow_effort(
  v_row : V,
  v_baseline : V,
) -> V raise {
  let mut v_seed = obj_none()
  let mut v_key = obj_none()
  let mut v_motors = obj_none()
  let mut v_i = obj_none()
  let mut v_motor = obj_none()
  let mut v_expected = obj_none()
  v_seed = get(v_row, txt("reported_leg_effort_shadow"))
  ensure(
    same(get(v_row, txt("shadow")), flag(true)),
    "reported-effort candidate must remain shadow",
  )
  ensure(
    truth(
      op("eq", [
        get(v_seed, txt("format")),
        txt("moonrobo.e1-reported-leg-effort-shadow.v1"),
      ]),
    ),
    "shadow_effort_validation_validate_shadow_effort guard 1",
  )
  ensure(
    same(get(v_seed, txt("power_qualified")), flag(false)),
    "shadow_effort_validation_validate_shadow_effort guard 2",
  )
  let cursor_1 = iterator(
    tuple([txt("seed_position"), txt("seed_velocity"), txt("reported_torque")]),
  )
  while step(cursor_1) is Some(element_2) {
    v_key = element_2
    ensure(
      truth(op("eq", [invoke(built("len"), [get(v_seed, v_key)]), int(24L)])) &&
      truth(
        invoke(built("all"), [
          invoke(built("map"), [
            attr(dependency("math"), "isfinite"),
            get(v_seed, v_key),
          ]),
        ]),
      ),
      "shadow_effort_validation_validate_shadow_effort guard 3",
    )
  }
  ensure(
    truth(
      invoke(built("all"), [
        {
          let collection_3 = sequence([])
          let cursor_5 = iterator(shadow_effort_validation_legs())
          while step(cursor_5) is Some(item_4) {
            let v_i = item_4
            ignore(
              call(collection_3, "append", [
                flag(
                  truth(
                    op("ne", [
                      get(get(v_seed, txt("reported_torque")), v_i),
                      int(0L),
                    ]),
                  ),
                ),
              ]),
            )
          }
          collection_3
        },
      ]),
    ),
    "shadow_effort_validation_validate_shadow_effort guard 4",
  )
  v_motors = get(v_row, txt("motors"))
  ensure(
    truth(op("eq", [invoke(built("len"), [v_motors]), int(24L)])) &&
    truth(
      op("eq", [
        {
          let collection_6 = sequence([])
          let cursor_8 = iterator(v_motors)
          while step(cursor_8) is Some(item_7) {
            let v_m = item_7
            ignore(call(collection_6, "append", [get(v_m, txt("motor_id"))]))
          }
          collection_6
        },
        invoke(built("list"), [invoke(built("range"), [int(24L)])]),
      ]),
    ),
    "shadow_effort_validation_validate_shadow_effort guard 5",
  )
  let cursor_9 = iterator(invoke(built("enumerate"), [v_motors]))
  while step(cursor_9) is Some(element_10) {
    let unpacked_11 = unpack(element_10, 2)
    v_i = get(unpacked_11, int(0L))
    v_motor = get(unpacked_11, int(1L))
    v_expected = if truth(
        op("contains", [shadow_effort_validation_legs(), v_i]),
      ) {
      op("add", [
        get(get(v_seed, txt("reported_torque")), v_i),
        op("mul", [
          get(v_motor, txt("kd")),
          get(get(v_seed, txt("seed_velocity")), v_i),
        ]),
      ])
    } else {
      real(0.0)
    }
    ensure(
      truth(call(dependency("math"), "isfinite", [v_expected])) &&
      truth(
        op("lt", [
          invoke(built("abs"), [
            op("sub", [get(v_motor, txt("tau")), v_expected]),
          ]),
          real(1.0e-12),
        ]),
      ),
      "shadow_effort_validation_validate_shadow_effort guard 6",
    )
    ensure(
      truth(op("eq", [get(v_motor, txt("vel")), real(0.0)])),
      "shadow_effort_validation_validate_shadow_effort guard 7",
    )
    ensure(
      truth(
        op("eq", [
          get(v_motor, txt("kp")),
          if truth(op("eq", [v_i, int(23L)])) {
            real(0.0)
          } else {
            real(50.0)
          },
        ]),
      ),
      "shadow_effort_validation_validate_shadow_effort guard 8",
    )
    ensure(
      truth(
        op("eq", [
          get(v_motor, txt("kd")),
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
        ]),
      ),
      "shadow_effort_validation_validate_shadow_effort guard 9",
    )
    if truth(op("contains", [shadow_effort_validation_legs(), v_i])) {
      ensure(
        truth(
          op("eq", [
            get(v_motor, txt("pos")),
            get(get(v_seed, txt("seed_position")), v_i),
          ]),
        ),
        "shadow_effort_validation_validate_shadow_effort guard 10",
      )
    }
    if truth(v_baseline) &&
      (
        truth(op("eq", [get(v_row, txt("stage")), txt("hold")])) ||
        !truth(op("contains", [tuple([int(3L), int(14L)]), v_i]))
      ) {
      ensure(
        truth(op("eq", [v_motor, get(v_baseline, v_i)])),
        "held shadow motor record changed",
      )
    }
  }
  ensure(
    truth(op("eq", [get(get(v_motors, int(23L)), txt("pos")), real(0.0)])) &&
    truth(op("eq", [get(get(v_motors, int(23L)), txt("tau")), real(0.0)])),
    "shadow_effort_validation_validate_shadow_effort guard 11",
  )
  if same(v_baseline, obj_none()) {
    if truth(op("contains", [v_row, txt("packet_sequence")])) {
      ensure(
        truth(
          op("eq", [
            get(v_row, txt("packet_sequence")),
            get(v_seed, txt("seed_packet_sequence")),
          ]),
        ),
        "shadow_effort_validation_validate_shadow_effort guard 12",
      )
    }
    ensure(
      truth(
        op("eq", [
          invoke(built("int"), [get(v_row, txt("telemetry_receipt_ms"))]),
          op("floordiv", [
            invoke(built("int"), [get(v_seed, txt("seed_arrival_ns"))]),
            int(1000000L),
          ]),
        ]),
      ),
      "shadow_effort_validation_validate_shadow_effort guard 13",
    )
  }
  return v_seed
}

///|
fn shadow_effort_validation_position_hold_audit_init(
  v_self : V,
  v_trial_profile : V,
) -> V raise {
  if !same(v_trial_profile, obj_none()) {
    ignore(
      shadow_effort_validation_validate_position_trial_profile(v_trial_profile),
    )
  }
  assign(v_self, "trial_profile", v_trial_profile)
  let value_1 = obj_none()
  assign(v_self, "started_ms", value_1)
  assign(v_self, "shadow", value_1)
  let value_2 = obj_none()
  assign(v_self, "seed", value_2)
  assign(v_self, "settings", value_2)
  assign(v_self, "baseline", value_2)
  assign(v_self, "previous", value_2)
  assign(v_self, "bias", op("mul", [sequence([real(0.0)]), int(24L)]))
  assign(v_self, "inputs", dict([]))
  assign(v_self, "count", int(0L))
  assign(v_self, "maximum_bias_nm", real(0.0))
  obj_none()
}

///|
fn shadow_effort_validation_position_hold_audit_observe(
  v_self : V,
  v_row : V,
) -> V raise {
  let mut v_meta = obj_none()
  let mut v_settings = obj_none()
  let mut v_gain = obj_none()
  let mut v_tolerance = obj_none()
  let mut v_limits = obj_none()
  let mut v_rates = obj_none()
  let mut v_i = obj_none()
  let mut v_limit = obj_none()
  let mut v_rate = obj_none()
  let mut v_peak = obj_none()
  let mut v_seed = obj_none()
  let mut v_q = obj_none()
  let mut v_qd = obj_none()
  let mut v_source = obj_none()
  let mut v_arrival = obj_none()
  let mut v_receipt = obj_none()
  let mut v_dt = obj_none()
  let mut v_motors = obj_none()
  let mut v_motor = obj_none()
  let mut v_expected = obj_none()
  let mut v_error = obj_none()
  let mut v_accumulated = obj_none()
  let mut v_capped = obj_none()
  let mut v_delta = obj_none()
  let mut v_seq = obj_none()
  ensure(
    truth(op("eq", [get(v_row, txt("stage")), txt("hold")])),
    "shadow_effort_validation_position_hold_audit_observe guard 1",
  )
  if same(attr(v_self, "trial_profile"), obj_none()) {
    ensure(
      same(get(v_row, txt("shadow")), flag(true)) &&
      same(call(v_row, "get", [txt("position_hold_trial")]), obj_none()),
      "shadow_effort_validation_position_hold_audit_observe guard 2",
    )
    v_meta = get(v_row, txt("position_hold_shadow"))
  } else {
    ensure(
      same(call(v_row, "get", [txt("position_hold_shadow")]), obj_none()),
      "shadow_effort_validation_position_hold_audit_observe guard 3",
    )
    ensure(
      same(invoke(built("type"), [get(v_row, txt("shadow"))]), built("bool")),
      "shadow_effort_validation_position_hold_audit_observe guard 4",
    )
    if same(attr(v_self, "shadow"), obj_none()) {
      assign(v_self, "shadow", get(v_row, txt("shadow")))
    }
    ensure(
      truth(op("eq", [get(v_row, txt("shadow")), attr(v_self, "shadow")])),
      "shadow_effort_validation_position_hold_audit_observe guard 5",
    )
    v_meta = get(v_row, txt("position_hold_trial"))
    ensure(
      truth(
        op("eq", [
          get(v_meta, txt("trial_profile")),
          attr(v_self, "trial_profile"),
        ]),
      ),
      "shadow_effort_validation_position_hold_audit_observe guard 6",
    )
    ensure(
      truth(
        op("eq", [
          get(v_meta, txt("settings")),
          get(attr(v_self, "trial_profile"), txt("feedback")),
        ]),
      ),
      "shadow_effort_validation_position_hold_audit_observe guard 7",
    )
    if same(attr(v_self, "started_ms"), obj_none()) {
      assign(
        v_self,
        "started_ms",
        invoke(built("int"), [get(v_row, txt("receipt_ms"))]),
      )
    }
    ensure(
      {
        let lower_1 = int(0L)
        let middle_2 = op("sub", [
          invoke(built("int"), [get(v_row, txt("receipt_ms"))]),
          attr(v_self, "started_ms"),
        ])
        truth(op("le", [lower_1, middle_2])) &&
        truth(op("le", [middle_2, int(1000L)]))
      },
      "shadow_effort_validation_position_hold_audit_observe guard 8",
    )
  }
  ensure(
    truth(op("eq", [get(v_row, txt("sequence")), attr(v_self, "count")])),
    "shadow_effort_validation_position_hold_audit_observe guard 9",
  )
  ensure(
    truth(op("eq", [get(v_row, txt("action")), int(11L)])) &&
    truth(op("eq", [get(v_row, txt("axes")), sequence([real(0.0), real(0.0)])])),
    "shadow_effort_validation_position_hold_audit_observe guard 10",
  )
  ensure(
    same(call(v_row, "get", [txt("reported_leg_effort_shadow")]), obj_none()),
    "shadow_effort_validation_position_hold_audit_observe guard 11",
  )
  ensure(
    same(get(v_meta, txt("power_qualified")), flag(false)),
    "shadow_effort_validation_position_hold_audit_observe guard 12",
  )
  v_settings = get(v_meta, txt("settings"))
  ensure(
    truth(
      op("eq", [
        get(v_settings, txt("format")),
        txt("moonrobo.e1-position-hold-shadow.v1"),
      ]),
    ),
    "shadow_effort_validation_position_hold_audit_observe guard 13",
  )
  ensure(
    same(get(v_settings, txt("power_qualified")), flag(false)),
    "shadow_effort_validation_position_hold_audit_observe guard 14",
  )
  v_gain = get(v_settings, txt("integral_gain_nm_per_rad_s"))
  ensure(
    truth(call(dependency("math"), "isfinite", [v_gain])) &&
    truth(op("gt", [v_gain, int(0L)])),
    "shadow_effort_validation_position_hold_audit_observe guard 15",
  )
  v_tolerance = get(v_settings, txt("maximum_error_rad"))
  ensure(
    truth(call(dependency("math"), "isfinite", [v_tolerance])) &&
    ({
      let lower_3 = int(0L)
      let middle_4 = v_tolerance
      truth(op("lt", [lower_3, middle_4])) &&
      truth(
        op("le", [
          middle_4,
          op("mul", [
            real(5.0),
            op("truediv", [attr(dependency("math"), "pi"), int(180L)]),
          ]),
        ]),
      )
    }),
    "shadow_effort_validation_position_hold_audit_observe guard 16",
  )
  let unpacked_5 = unpack(
    tuple([
      get(v_settings, txt("bias_limit_nm")),
      get(v_settings, txt("slew_limit_nm_per_s")),
    ]),
    2,
  )
  v_limits = get(unpacked_5, int(0L))
  v_rates = get(unpacked_5, int(1L))
  ensure(
    {
      let lower_6 = invoke(built("len"), [v_limits])
      let middle_7 = invoke(built("len"), [v_rates])
      truth(op("eq", [lower_6, middle_7])) &&
      truth(op("eq", [middle_7, int(24L)]))
    },
    "shadow_effort_validation_position_hold_audit_observe guard 17",
  )
  let cursor_8 = iterator(
    invoke(built("enumerate"), [invoke(built("zip"), [v_limits, v_rates])]),
  )
  while step(cursor_8) is Some(element_9) {
    let unpacked_10 = unpack(element_9, 2)
    v_i = get(unpacked_10, int(0L))
    let unpacked_11 = unpack(get(unpacked_10, int(1L)), 2)
    v_limit = get(unpacked_11, int(0L))
    v_rate = get(unpacked_11, int(1L))
    ensure(
      truth(call(dependency("math"), "isfinite", [v_limit])) &&
      truth(call(dependency("math"), "isfinite", [v_rate])),
      "shadow_effort_validation_position_hold_audit_observe guard 18",
    )
    if truth(op("contains", [shadow_effort_validation_legs(), v_i])) {
      v_peak = if truth(
          op("contains", [tuple([int(7L), int(8L), int(18L), int(19L)]), v_i]),
        ) {
        real(150.0)
      } else if truth(
          op("contains", [tuple([int(5L), int(6L), int(16L), int(17L)]), v_i]),
        ) {
        real(90.0)
      } else {
        real(70.0)
      }
      ensure(
        ({
          let lower_12 = int(0L)
          let middle_13 = v_limit
          truth(op("lt", [lower_12, middle_13])) &&
          truth(op("le", [middle_13, v_peak]))
        }) &&
        truth(op("gt", [v_rate, int(0L)])),
        "shadow_effort_validation_position_hold_audit_observe guard 19",
      )
    } else {
      ensure(
        {
          let lower_14 = v_limit
          let middle_15 = v_rate
          truth(op("eq", [lower_14, middle_15])) &&
          truth(op("eq", [middle_15, real(0.0)]))
        },
        "shadow_effort_validation_position_hold_audit_observe guard 20",
      )
    }
  }
  v_seed = {
    let collection_16 = dict([])
    let cursor_18 = iterator(call(v_meta, "items", []))
    while step(cursor_18) is Some(item_17) {
      let unpacked_19 = unpack(item_17, 2)
      let v_key = get(unpacked_19, int(0L))
      let v_value = get(unpacked_19, int(1L))
      if truth(call(v_key, "startswith", [txt("seed_")])) {
        set(collection_16, v_key, v_value)
      }
    }
    collection_16
  }
  let unpacked_20 = unpack(
    tuple([
      get(v_meta, txt("input_position")),
      get(v_meta, txt("input_velocity")),
    ]),
    2,
  )
  v_q = get(unpacked_20, int(0L))
  v_qd = get(unpacked_20, int(1L))
  ensure(
    {
      let lower_21 = invoke(built("len"), [v_q])
      let middle_22 = invoke(built("len"), [v_qd])
      truth(op("eq", [lower_21, middle_22])) &&
      ({
        let lower_23 = middle_22
        let middle_24 = invoke(built("len"), [get(v_seed, txt("seed_position"))])
        truth(op("eq", [lower_23, middle_24])) &&
        truth(op("eq", [middle_24, int(24L)]))
      })
    },
    "shadow_effort_validation_position_hold_audit_observe guard 21",
  )
  ensure(
    truth(
      invoke(built("all"), [
        invoke(built("map"), [
          attr(dependency("math"), "isfinite"),
          op("add", [op("add", [v_q, v_qd]), get(v_seed, txt("seed_position"))]),
        ]),
      ]),
    ),
    "shadow_effort_validation_position_hold_audit_observe guard 22",
  )
  let unpacked_25 = unpack(
    tuple([
      invoke(built("int"), [get(v_meta, txt("input_source_ns"))]),
      invoke(built("int"), [get(v_meta, txt("input_arrival_ns"))]),
    ]),
    2,
  )
  v_source = get(unpacked_25, int(0L))
  v_arrival = get(unpacked_25, int(1L))
  v_receipt = op("floordiv", [v_arrival, int(1000000L)])
  ensure(
    truth(op("gt", [v_source, int(0L)])) &&
    truth(op("ge", [v_receipt, int(0L)])),
    "shadow_effort_validation_position_hold_audit_observe guard 23",
  )
  ensure(
    truth(
      op("eq", [
        invoke(built("int"), [get(v_row, txt("telemetry_source_ns"))]),
        v_source,
      ]),
    ),
    "shadow_effort_validation_position_hold_audit_observe guard 24",
  )
  ensure(
    truth(
      op("eq", [
        invoke(built("int"), [get(v_row, txt("telemetry_receipt_ms"))]),
        v_receipt,
      ]),
    ),
    "shadow_effort_validation_position_hold_audit_observe guard 25",
  )
  ensure(
    {
      let lower_26 = int(0L)
      let middle_27 = op("sub", [
        invoke(built("int"), [get(v_row, txt("receipt_ms"))]),
        v_receipt,
      ])
      truth(op("le", [lower_26, middle_27])) &&
      truth(op("le", [middle_27, int(40L)]))
    },
    "shadow_effort_validation_position_hold_audit_observe guard 26",
  )
  if same(attr(v_self, "seed"), obj_none()) {
    let unpacked_28 = unpack(tuple([v_seed, v_settings]), 2)
    assign(v_self, "seed", get(unpacked_28, int(0L)))
    assign(v_self, "settings", get(unpacked_28, int(1L)))
    ensure(
      truth(
        op("eq", [
          get(v_meta, txt("input_packet_sequence")),
          get(v_seed, txt("seed_packet_sequence")),
        ]),
      ),
      "shadow_effort_validation_position_hold_audit_observe guard 27",
    )
    ensure(
      truth(
        op("eq", [
          get(v_meta, txt("input_arrival_ns")),
          get(v_seed, txt("seed_arrival_ns")),
        ]),
      ),
      "shadow_effort_validation_position_hold_audit_observe guard 28",
    )
    ensure(
      truth(
        op("eq", [
          get(v_meta, txt("input_source_ns")),
          get(v_seed, txt("seed_source_ns")),
        ]),
      ),
      "shadow_effort_validation_position_hold_audit_observe guard 29",
    )
    ensure(
      truth(op("eq", [v_q, get(v_seed, txt("seed_position"))])),
      "shadow_effort_validation_position_hold_audit_observe guard 30",
    )
    v_dt = real(0.0)
  } else {
    ensure(
      truth(op("eq", [v_seed, attr(v_self, "seed")])) &&
      truth(op("eq", [v_settings, attr(v_self, "settings")])),
      "shadow_effort_validation_position_hold_audit_observe guard 31",
    )
    ensure(
      {
        let lower_29 = int(0L)
        let middle_30 = op("sub", [
          v_source,
          get(attr(v_self, "previous"), int(0L)),
        ])
        truth(op("lt", [lower_29, middle_30])) &&
        truth(op("le", [middle_30, int(40000000L)]))
      },
      "shadow_effort_validation_position_hold_audit_observe guard 32",
    )
    ensure(
      {
        let lower_31 = int(0L)
        let middle_32 = op("sub", [
          v_receipt,
          get(attr(v_self, "previous"), int(1L)),
        ])
        truth(op("lt", [lower_31, middle_32])) &&
        truth(op("le", [middle_32, int(40L)]))
      },
      "shadow_effort_validation_position_hold_audit_observe guard 33",
    )
    v_dt = op("truediv", [
      op("sub", [v_source, get(attr(v_self, "previous"), int(0L))]),
      real(1000000000.0),
    ])
  }
  v_motors = get(v_row, txt("motors"))
  ensure(
    truth(op("eq", [invoke(built("len"), [v_motors]), int(24L)])) &&
    truth(
      op("eq", [
        {
          let collection_33 = sequence([])
          let cursor_35 = iterator(v_motors)
          while step(cursor_35) is Some(item_34) {
            let v_m = item_34
            ignore(call(collection_33, "append", [get(v_m, txt("motor_id"))]))
          }
          collection_33
        },
        invoke(built("list"), [invoke(built("range"), [int(24L)])]),
      ]),
    ),
    "shadow_effort_validation_position_hold_audit_observe guard 34",
  )
  let cursor_36 = iterator(invoke(built("enumerate"), [v_motors]))
  while step(cursor_36) is Some(element_37) {
    let unpacked_38 = unpack(element_37, 2)
    v_i = get(unpacked_38, int(0L))
    v_motor = get(unpacked_38, int(1L))
    ensure(
      truth(
        op("eq", [
          get(v_motor, txt("pos")),
          if truth(op("eq", [v_i, int(23L)])) {
            real(0.0)
          } else {
            get(get(v_seed, txt("seed_position")), v_i)
          },
        ]),
      ),
      "shadow_effort_validation_position_hold_audit_observe guard 35",
    )
    ensure(
      truth(op("eq", [get(v_motor, txt("vel")), real(0.0)])) &&
      truth(
        op("eq", [
          get(v_motor, txt("kp")),
          if truth(op("eq", [v_i, int(23L)])) {
            real(0.0)
          } else {
            real(50.0)
          },
        ]),
      ),
      "shadow_effort_validation_position_hold_audit_observe guard 36",
    )
    ensure(
      truth(
        op("eq", [
          get(v_motor, txt("kd")),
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
        ]),
      ),
      "shadow_effort_validation_position_hold_audit_observe guard 37",
    )
    v_expected = real(0.0)
    if truth(op("contains", [shadow_effort_validation_legs(), v_i])) {
      v_error = op("sub", [
        get(get(v_seed, txt("seed_position")), v_i),
        get(v_q, v_i),
      ])
      ensure(
        truth(op("le", [invoke(built("abs"), [v_error]), v_tolerance])),
        "shadow_effort_validation_position_hold_audit_observe guard 38",
      )
      v_accumulated = op("add", [
        get(attr(v_self, "bias"), v_i),
        op("mul", [op("mul", [v_gain, v_error]), v_dt]),
      ])
      v_capped = invoke(built("max"), [
        op("neg", [get(v_limits, v_i)]),
        invoke(built("min"), [get(v_limits, v_i), v_accumulated]),
      ])
      v_delta = invoke(built("max"), [
        op("mul", [op("neg", [get(v_rates, v_i)]), v_dt]),
        invoke(built("min"), [
          op("mul", [get(v_rates, v_i), v_dt]),
          op("sub", [v_capped, get(attr(v_self, "bias"), v_i)]),
        ]),
      ])
      v_expected = op("add", [get(attr(v_self, "bias"), v_i), v_delta])
    }
    ensure(
      truth(call(dependency("math"), "isfinite", [get(v_motor, txt("tau"))])) &&
      truth(
        op("lt", [
          invoke(built("abs"), [
            op("sub", [get(v_motor, txt("tau")), v_expected]),
          ]),
          real(1.0e-12),
        ]),
      ),
      "shadow_effort_validation_position_hold_audit_observe guard 39",
    )
    set(attr(v_self, "bias"), v_i, v_expected)
    assign(
      v_self,
      "maximum_bias_nm",
      invoke(built("max"), [
        attr(v_self, "maximum_bias_nm"),
        invoke(built("abs"), [v_expected]),
      ]),
    )
  }
  v_seq = get(v_meta, txt("input_packet_sequence"))
  ensure(
    !truth(op("contains", [attr(v_self, "inputs"), v_seq])),
    "shadow_effort_validation_position_hold_audit_observe guard 40",
  )
  set(
    attr(v_self, "inputs"),
    v_seq,
    tuple([
      invoke(built("str"), [v_arrival]),
      invoke(built("str"), [v_source]),
      v_q,
      v_qd,
    ]),
  )
  assign(v_self, "previous", tuple([v_source, v_receipt]))
  assign(v_self, "count", op("iadd", [attr(v_self, "count"), int(1L)]))
  obj_none()
}

///|
fn shadow_effort_validation_position_hold_audit_verify_capture(
  v_self : V,
  v_path : V,
) -> V raise {
  let mut v_remaining = obj_none()
  let mut v_capture = obj_none()
  let mut v_line = obj_none()
  let mut v_record = obj_none()
  let mut v_packet = obj_none()
  let mut v_expected = obj_none()
  let mut v_actual = obj_none()
  v_remaining = invoke(built("dict"), [attr(v_self, "inputs")])
  under(call(v_path, "open", []), context_value => {
    v_capture = context_value
    let cursor_1 = iterator(v_capture)
    while step(cursor_1) is Some(element_2) {
      v_line = element_2
      v_record = call(dependency("json"), "loads", [v_line])
      v_packet = get(v_record, txt("packet"))
      v_expected = call(v_remaining, "get", [get(v_packet, txt("seq"))])
      if same(v_expected, obj_none()) {
        continue
      }
      ensure(
        truth(
          op("eq", [
            get(v_record, txt("motor_ids")),
            invoke(built("list"), [invoke(built("range"), [int(24L)])]),
          ]),
        ) &&
        truth(
          op("eq", [
            get(v_packet, txt("error")),
            op("mul", [sequence([int(0L)]), int(24L)]),
          ]),
        ),
        "shadow_effort_validation_position_hold_audit_verify_capture guard 1",
      )
      v_actual = tuple([
        get(v_packet, txt("arrival_ns")),
        get(v_packet, txt("source_ns")),
        get(v_packet, txt("q")),
        get(v_packet, txt("qd")),
      ])
      ensure(
        truth(op("eq", [v_actual, v_expected])),
        "position-feedback input differs from captured telemetry",
      )
      ignore(op("delitem", [v_remaining, get(v_packet, txt("seq"))]))
    }
  })
  ensure(
    !truth(v_remaining),
    "position-feedback inputs missing from raw capture",
  )
  obj_none()
}

///|
fn shadow_effort_validation_position_hold_audit_new(
  v_trial_profile : V,
) -> V raise {
  let receiver = call(dependency("types"), "SimpleNamespace", [])
  bind_method(
    receiver,
    "observe",
    callback((args, _) => {
      shadow_effort_validation_position_hold_audit_observe(
        get(args, int(0L)),
        get(args, int(1L)),
      )
    }),
  )
  bind_method(
    receiver,
    "verify_capture",
    callback((args, _) => {
      shadow_effort_validation_position_hold_audit_verify_capture(
        get(args, int(0L)),
        get(args, int(1L)),
      )
    }),
  )
  ignore(
    shadow_effort_validation_position_hold_audit_init(receiver, v_trial_profile),
  )
  receiver
}
