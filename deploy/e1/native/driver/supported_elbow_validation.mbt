///|
fn supported_elbow_validation_rad() -> V raise {
  op("truediv", [attr(dependency("math"), "pi"), int(180L)])
}

///|
fn supported_elbow_validation_validate_profile(v_profile : V) -> V raise {
  let mut v_newer = obj_none()
  let mut v_feedback = obj_none()
  let mut v_budgets = obj_none()
  ensure(
    truth(
      op("contains", [
        tuple([
          txt("moonrobo.e1-supported-elbow.v1"),
          txt("moonrobo.e1-supported-elbow.v2"),
        ]),
        get(v_profile, txt("format")),
      ]),
    ) &&
    same(get(v_profile, txt("power_qualified")), flag(false)),
    "supported_elbow_validation_validate_profile guard 1",
  )
  v_newer = flag(
    truth(
      op("eq", [
        get(v_profile, txt("format")),
        txt("moonrobo.e1-supported-elbow.v2"),
      ]),
    ),
  )
  if truth(v_newer) {
    ensure(
      {
        let lower_1 = get(v_profile, txt("stationary_tolerance_deg"))
        let middle_2 = get(v_profile, txt("following_tolerance_deg"))
        truth(op("eq", [lower_1, middle_2])) &&
        truth(op("eq", [middle_2, real(5.0)]))
      },
      "supported_elbow_validation_validate_profile guard 2",
    )
  }
  ensure(
    truth(
      op("eq", [
        tuple([
          get(v_profile, txt("hold_ms")),
          get(v_profile, txt("motion_ms")),
          get(v_profile, txt("return_hold_ms")),
          get(v_profile, txt("maximum_total_ms")),
          get(v_profile, txt("amplitude_deg")),
        ]),
        tuple([int(3000L), int(15000L), int(500L), int(19000L), real(5.0)]),
      ]),
    ),
    "supported_elbow_validation_validate_profile guard 3",
  )
  v_feedback = get(v_profile, txt("feedback"))
  ensure(
    truth(
      op("eq", [
        get(v_feedback, txt("format")),
        txt("moonrobo.e1-position-hold-shadow.v1"),
      ]),
    ) &&
    same(get(v_feedback, txt("power_qualified")), flag(false)),
    "supported_elbow_validation_validate_profile guard 4",
  )
  ensure(
    truth(
      op("eq", [get(v_feedback, txt("integral_gain_nm_per_rad_s")), real(50.0)]),
    ) &&
    truth(
      op("eq", [
        get(v_feedback, txt("maximum_error_rad")),
        op("mul", [
          if truth(v_newer) {
            real(5.0)
          } else {
            real(3.0)
          },
          supported_elbow_validation_rad(),
        ]),
      ]),
    ),
    "supported_elbow_validation_validate_profile guard 5",
  )
  v_budgets = {
    let collection_3 = sequence([])
    let cursor_5 = iterator(invoke(built("range"), [int(24L)]))
    while step(cursor_5) is Some(item_4) {
      let v_i = item_4
      ignore(
        call(collection_3, "append", [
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
    collection_3
  }
  ensure(
    {
      let lower_6 = get(v_feedback, txt("bias_limit_nm"))
      let middle_7 = get(v_feedback, txt("slew_limit_nm_per_s"))
      truth(op("eq", [lower_6, middle_7])) &&
      truth(op("eq", [middle_7, v_budgets]))
    },
    "supported_elbow_validation_validate_profile guard 6",
  )
  obj_none()
}

///|
fn supported_elbow_validation_load_profile(
  v_path : V,
  v_proof_path : V,
) -> (V, Bool) raise {
  let mut v_content = obj_none()
  let mut v_profile = obj_none()
  let mut v_proof = obj_none()
  v_content = call(v_path, "read_bytes", [])
  v_profile = call(dependency("json"), "loads", [v_content])
  ignore(supported_elbow_validation_validate_profile(v_profile))
  if !same(v_proof_path, obj_none()) {
    v_proof = call(dependency("json"), "loads", [
      call(v_proof_path, "read_text", []),
    ])
    ensure(
      same(get(v_proof, txt("passed")), flag(true)) &&
      same(get(v_proof, txt("live")), flag(false)) &&
      same(get(v_proof, txt("command_writers_created")), flag(false)),
      "supported_elbow_validation_load_profile guard 1",
    )
    ensure(
      truth(
        op("eq", [
          get(v_proof, txt("profile_sha256")),
          call(
            call(dependency("hashlib"), "sha256", [v_content]),
            "hexdigest",
            [],
          ),
        ]),
      ),
      "supported_elbow_validation_load_profile guard 2",
    )
    ensure(
      truth(op("eq", [get(v_proof, txt("final_reference_frame")), int(750L)])) &&
      same(get(v_proof, txt("targets_returned_exactly")), flag(true)),
      "supported_elbow_validation_load_profile guard 3",
    )
    // Pre-stance audits can only match the original commissioning path.
    return (
      v_profile,
      same(call(v_proof, "get", [txt("sdk_stance")]), flag(true)),
    )
  }
  (v_profile, false)
}

///|
fn supported_elbow_validation_supported_elbow_validator_init(
  v_self : V,
  v_profile : V,
  v_shadow : V,
) -> V raise {
  ignore(supported_elbow_validation_validate_profile(v_profile))
  assign(v_self, "profile", v_profile)
  assign(v_self, "shadow", v_shadow)
  assign(
    v_self,
    "feedback",
    shadow_effort_validation_position_hold_audit_new(obj_none()),
  )
  assign(v_self, "started", obj_none())
  assign(v_self, "sdk_stance", obj_none())
  assign(v_self, "previous_frame", op("neg", [int(1L)]))
  assign(v_self, "previous_target", obj_none())
  assign(v_self, "last", obj_none())
  assign(v_self, "baseline", obj_none())
  obj_none()
}

///|
fn supported_elbow_validation_supported_elbow_validator_validate(
  v_self : V,
  v_row : V,
) -> V raise {
  let mut v_meta = obj_none()
  let mut v_now = obj_none()
  let mut v_elapsed = obj_none()
  let mut v_frame = obj_none()
  let mut v_seed = obj_none()
  let mut v_actual = obj_none()
  let mut v_target = obj_none()
  let mut v_motors = obj_none()
  let mut v_projected = obj_none()
  let mut v_projected_motors = obj_none()
  ensure(
    truth(op("eq", [get(v_row, txt("stage")), txt("supported-elbow")])) &&
    same(get(v_row, txt("shadow")), attr(v_self, "shadow")),
    "supported_elbow_validation_supported_elbow_validator_validate guard 1",
  )
  ensure(
    truth(op("eq", [get(v_row, txt("profile")), txt("suspended")])) &&
    truth(op("eq", [get(v_row, txt("action")), int(11L)])) &&
    truth(op("eq", [get(v_row, txt("axes")), sequence([int(0L), int(0L)])])),
    "supported_elbow_validation_supported_elbow_validator_validate guard 2",
  )
  ensure(
    same(call(v_row, "get", [txt("position_hold_shadow")]), obj_none()) &&
    same(call(v_row, "get", [txt("position_hold_trial")]), obj_none()),
    "supported_elbow_validation_supported_elbow_validator_validate guard 3",
  )
  ensure(
    same(call(v_row, "get", [txt("reported_leg_effort_shadow")]), obj_none()),
    "supported_elbow_validation_supported_elbow_validator_validate guard 4",
  )
  v_meta = get(v_row, txt("supported_elbow_trial"))
  let sdk = supported_sdk_stance_marker(
    call(v_row, "get", [txt("current_pose_commissioning")]),
  )
  if same(attr(v_self, "sdk_stance"), obj_none()) {
    assign(v_self, "sdk_stance", flag(sdk))
  }
  ensure(
    same(attr(v_self, "sdk_stance"), flag(sdk)),
    "supported stance differs from shadow or previous frame",
  )
  if sdk {
    supported_sdk_stance_check(v_row)
  }
  ensure(
    truth(op("eq", [get(v_meta, txt("profile")), attr(v_self, "profile")])) &&
    truth(
      op("eq", [
        get(v_meta, txt("settings")),
        get(attr(v_self, "profile"), txt("feedback")),
      ]),
    ),
    "supported_elbow_validation_supported_elbow_validator_validate guard 5",
  )
  ensure(
    same(get(v_meta, txt("power_qualified")), flag(false)),
    "supported_elbow_validation_supported_elbow_validator_validate guard 6",
  )
  v_now = invoke(built("int"), [get(v_row, txt("receipt_ms"))])
  if same(attr(v_self, "started"), obj_none()) {
    assign(v_self, "started", v_now)
  }
  v_elapsed = op("sub", [v_now, attr(v_self, "started")])
  ensure(
    truth(
      op("eq", [
        v_elapsed,
        invoke(built("int"), [get(v_meta, txt("elapsed_ms"))]),
      ]),
    ) &&
    ({
      let lower_1 = int(0L)
      let middle_2 = v_elapsed
      truth(op("le", [lower_1, middle_2])) &&
      truth(op("le", [middle_2, int(18500L)]))
    }),
    "supported_elbow_validation_supported_elbow_validator_validate guard 7",
  )
  v_frame = if truth(op("lt", [v_elapsed, int(3000L)])) {
    op("neg", [int(1L)])
  } else {
    invoke(built("min"), [
      int(750L),
      op("floordiv", [op("sub", [v_elapsed, int(3000L)]), int(20L)]),
    ])
  }
  ensure(
    truth(op("eq", [get(v_row, txt("reference_frame")), v_frame])) &&
    ({
      let lower_3 = int(0L)
      let middle_4 = op("sub", [v_frame, attr(v_self, "previous_frame")])
      truth(op("le", [lower_3, middle_4])) &&
      truth(op("le", [middle_4, int(1L)]))
    }),
    "supported_elbow_validation_supported_elbow_validator_validate guard 8",
  )
  v_seed = get(v_meta, txt("seed_position"))
  v_actual = get(v_meta, txt("input_position"))
  v_target = op("add", [
    get(v_seed, int(3L)),
    if truth(op("ge", [v_frame, int(0L)])) {
      op("truediv", [
        op("mul", [
          op("mul", [op("neg", [real(5.0)]), supported_elbow_validation_rad()]),
          op("sub", [
            real(1.0),
            call(dependency("math"), "cos", [
              op("truediv", [
                op("mul", [
                  op("mul", [real(2.0), attr(dependency("math"), "pi")]),
                  v_frame,
                ]),
                int(750L),
              ]),
            ]),
          ]),
        ]),
        real(2.0),
      ])
    } else {
      real(0.0)
    },
  ])
  v_motors = get(v_row, txt("motors"))
  ensure(
    ({
      let lower_5 = op("neg", [real(2.44)])
      let middle_6 = get(v_actual, int(3L))
      truth(op("le", [lower_5, middle_6])) &&
      truth(op("le", [middle_6, int(0L)]))
    }) &&
    ({
      let lower_7 = op("neg", [real(2.44)])
      let middle_8 = v_target
      truth(op("le", [lower_7, middle_8])) &&
      truth(op("le", [middle_8, int(0L)]))
    }),
    "supported_elbow_validation_supported_elbow_validator_validate guard 9",
  )
  ensure(
    truth(
      op("lt", [
        invoke(built("abs"), [
          op("sub", [get(get(v_motors, int(3L)), txt("pos")), v_target]),
        ]),
        real(1.0e-12),
      ]),
    ),
    "supported_elbow_validation_supported_elbow_validator_validate guard 10",
  )
  if !truth(attr(v_self, "shadow")) {
    ensure(
      truth(
        op("le", [
          invoke(built("abs"), [
            op("sub", [
              get(v_actual, int(3L)),
              if same(attr(v_self, "previous_target"), obj_none()) {
                get(v_seed, int(3L))
              } else {
                attr(v_self, "previous_target")
              },
            ]),
          ]),
          op("mul", [
            call(attr(v_self, "profile"), "get", [
              txt("following_tolerance_deg"),
              real(1.0),
            ]),
            supported_elbow_validation_rad(),
          ]),
        ]),
      ),
      "supported_elbow_validation_supported_elbow_validator_validate guard 11",
    )
  }
  ensure(
    truth(
      invoke(built("all"), [
        {
          let collection_9 = sequence([])
          let cursor_11 = iterator(invoke(built("range"), [int(23L)]))
          while step(cursor_11) is Some(item_10) {
            let v_i = item_10
            if !truth(op("contains", [shadow_effort_validation_legs(), v_i])) &&
              truth(op("ne", [v_i, int(3L)])) {
              ignore(
                call(collection_9, "append", [
                  flag(
                    truth(
                      op("le", [
                        invoke(built("abs"), [
                          op("sub", [get(v_actual, v_i), get(v_seed, v_i)]),
                        ]),
                        op("mul", [
                          call(attr(v_self, "profile"), "get", [
                            txt("stationary_tolerance_deg"),
                            real(1.0),
                          ]),
                          supported_elbow_validation_rad(),
                        ]),
                      ]),
                    ),
                  ),
                ]),
              )
            }
          }
          collection_9
        },
      ]),
    ),
    "supported_elbow_validation_supported_elbow_validator_validate guard 12",
  )
  v_projected = invoke(
    built("dict"),
    [v_row],
    kw=fields([
      ("stage", txt("hold")),
      ("shadow", flag(true)),
      ("position_hold_shadow", v_meta),
    ]),
  )
  v_projected_motors = {
    let collection_12 = sequence([])
    let cursor_14 = iterator(v_motors)
    while step(cursor_14) is Some(item_13) {
      let v_m = item_13
      ignore(call(collection_12, "append", [invoke(built("dict"), [v_m])]))
    }
    collection_12
  }
  set(get(v_projected_motors, int(3L)), txt("pos"), get(v_seed, int(3L)))
  set(v_projected, txt("motors"), v_projected_motors)
  ignore(call(attr(v_self, "feedback"), "observe", [v_projected]))
  if same(attr(v_self, "baseline"), obj_none()) {
    assign(v_self, "baseline", v_motors)
  }
  assign(v_self, "previous_frame", v_frame)
  assign(v_self, "previous_target", v_target)
  assign(v_self, "last", v_row)
  obj_none()
}

///|
fn supported_elbow_validation_supported_elbow_validator_verify_capture(
  v_self : V,
  v_path : V,
) -> V raise {
  ignore(call(attr(v_self, "feedback"), "verify_capture", [v_path]))
  obj_none()
}

///|
fn supported_elbow_validation_supported_elbow_validator_returned(
  v_self : V,
) -> V raise {
  return {
    let candidate_1 = flag(
      truth(op("eq", [attr(v_self, "previous_frame"), int(750L)])),
    )
    if truth(candidate_1) {
      invoke(built("all"), [
        {
          let collection_2 = sequence([])
          let cursor_4 = iterator(invoke(built("range"), [int(24L)]))
          while step(cursor_4) is Some(item_3) {
            let v_i = item_3
            ignore(
              call(collection_2, "append", [
                flag(
                  truth(
                    op("eq", [
                      get(
                        get(get(attr(v_self, "last"), txt("motors")), v_i),
                        txt("pos"),
                      ),
                      get(get(attr(v_self, "baseline"), v_i), txt("pos")),
                    ]),
                  ),
                ),
              ]),
            )
          }
          collection_2
        },
      ])
    } else {
      candidate_1
    }
  }
}

///|
fn supported_elbow_validation_supported_elbow_validator_new(
  v_profile : V,
  v_shadow : V,
) -> V raise {
  let receiver = call(dependency("types"), "SimpleNamespace", [])
  bind_method(
    receiver,
    "validate",
    callback((args, _) => {
      supported_elbow_validation_supported_elbow_validator_validate(
        get(args, int(0L)),
        get(args, int(1L)),
      )
    }),
  )
  bind_method(
    receiver,
    "verify_capture",
    callback((args, _) => {
      supported_elbow_validation_supported_elbow_validator_verify_capture(
        get(args, int(0L)),
        get(args, int(1L)),
      )
    }),
  )
  bind_method(
    receiver,
    "returned",
    callback((args, _) => {
      supported_elbow_validation_supported_elbow_validator_returned(
        get(args, int(0L)),
      )
    }),
  )
  ignore(
    supported_elbow_validation_supported_elbow_validator_init(
      receiver, v_profile, v_shadow,
    ),
  )
  receiver
}
