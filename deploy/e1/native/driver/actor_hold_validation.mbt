///|
fn actor_hold_validation_load_actor_hold(
  v_profile_path : V,
  v_audit_path : V,
  v_config_path : V,
  v_handback_path : V,
  v_peer : V,
) -> V raise {
  let mut v_profile = obj_none()
  let mut v_proof = obj_none()
  let mut v_receipt = obj_none()
  v_profile = call(dependency("json"), "loads", [
    call(v_profile_path, "read_text", []),
  ])
  ignore(actor_hold_validation_actor_hold_validator_new(v_profile, flag(true)))
  v_proof = call(dependency("json"), "loads", [
    call(v_audit_path, "read_text", []),
  ])
  ensure(
    same(get(v_proof, txt("passed")), flag(true)) &&
    same(get(v_proof, txt("shadow")), flag(true)),
    "actor_hold_validation_load_actor_hold guard 1",
  )
  ensure(
    same(get(v_proof, txt("actor_position_hold")), flag(true)) &&
    same(get(v_proof, txt("raw_inputs_verified")), flag(true)),
    "actor_hold_validation_load_actor_hold guard 2",
  )
  ensure(
    truth(
      op("eq", [
        get(v_proof, txt("actor_config_sha256")),
        call(
          call(dependency("hashlib"), "sha256", [
            call(v_config_path, "read_bytes", []),
          ]),
          "hexdigest",
          [],
        ),
      ]),
    ),
    "actor_hold_validation_load_actor_hold guard 3",
  )
  ensure(
    truth(
      op("eq", [
        get(v_proof, txt("hold_profile_sha256")),
        call(
          call(dependency("hashlib"), "sha256", [
            call(v_profile_path, "read_bytes", []),
          ]),
          "hexdigest",
          [],
        ),
      ]),
    ),
    "actor_hold_validation_load_actor_hold guard 4",
  )
  ensure(
    truth(op("eq", [get(v_proof, txt("fixed_position_records")), int(22L)])) &&
    truth(op("gt", [get(v_proof, txt("policy_updates")), int(500L)])),
    "actor_hold_validation_load_actor_hold guard 5",
  )
  v_receipt = call(dependency("json"), "loads", [
    call(v_handback_path, "read_text", []),
  ])
  ensure(
    truth(op("eq", [get(v_receipt, txt("stage")), txt("supported-elbow")])) &&
    truth(op("eq", [get(v_receipt, txt("result")), txt("stage complete")])),
    "actor_hold_validation_load_actor_hold guard 6",
  )
  ensure(
    same(get(v_receipt, txt("live")), flag(true)) &&
    same(get(v_receipt, txt("participant_deleted")), flag(true)),
    "actor_hold_validation_load_actor_hold guard 7",
  )
  ensure(
    truth(op("eq", [get(v_receipt, txt("peer_prefix")), v_peer])) &&
    truth(op("eq", [get(v_receipt, txt("supported_elbow_trial")), v_profile])),
    "actor_hold_validation_load_actor_hold guard 8",
  )
  return tuple([v_profile, get(v_receipt, txt("current_pose_commissioning"))])
}

///|
fn actor_hold_validation_actor_hold_validator_init(
  v_self : V,
  v_profile : V,
  v_tracking_required : V,
) -> V raise {
  ignore(
    supported_elbow_validation_supported_elbow_validator_new(
      v_profile,
      flag(true),
    ),
  )
  ensure(
    truth(
      op("eq", [
        get(v_profile, txt("format")),
        txt("moonrobo.e1-supported-elbow.v2"),
      ]),
    ),
    "actor_hold_validation_actor_hold_validator_init guard 1",
  )
  assign(v_self, "profile", call(dependency("copy"), "deepcopy", [v_profile]))
  assign(v_self, "tracking_required", v_tracking_required)
  assign(
    v_self,
    "feedback",
    shadow_effort_validation_position_hold_audit_new(obj_none()),
  )
  assign(v_self, "previous", obj_none())
  obj_none()
}

///|
fn actor_hold_validation_actor_hold_validator_validate(
  v_self : V,
  v_row : V,
) -> V raise {
  let mut v_meta = obj_none()
  let mut v_inference = obj_none()
  let mut v_slot = obj_none()
  let mut v_actual = obj_none()
  let mut v_previous_target = obj_none()
  let mut v_old = obj_none()
  let mut v_motors = obj_none()
  let mut v_i = obj_none()
  let mut v_projected = obj_none()
  ensure(
    truth(op("eq", [get(v_row, txt("stage")), txt("actor-elbows")])) &&
    same(invoke(built("type"), [get(v_row, txt("shadow"))]), built("bool")),
    "actor_hold_validation_actor_hold_validator_validate guard 1",
  )
  ensure(
    same(call(v_row, "get", [txt("reported_leg_effort_shadow")]), obj_none()),
    "actor_hold_validation_actor_hold_validator_validate guard 2",
  )
  ensure(
    same(call(v_row, "get", [txt("position_hold_shadow")]), obj_none()),
    "actor_hold_validation_actor_hold_validator_validate guard 3",
  )
  ensure(
    same(call(v_row, "get", [txt("position_hold_trial")]), obj_none()) &&
    same(call(v_row, "get", [txt("supported_elbow_trial")]), obj_none()),
    "actor_hold_validation_actor_hold_validator_validate guard 4",
  )
  v_meta = get(v_row, txt("actor_position_hold"))
  ensure(
    truth(
      op("eq", [
        get(v_meta, txt("format")),
        txt("moonrobo.e1-actor-position-hold.v1"),
      ]),
    ),
    "actor_hold_validation_actor_hold_validator_validate guard 5",
  )
  ensure(
    truth(op("eq", [get(v_meta, txt("profile")), attr(v_self, "profile")])) &&
    truth(
      op("eq", [
        get(v_meta, txt("settings")),
        get(attr(v_self, "profile"), txt("feedback")),
      ]),
    ),
    "actor_hold_validation_actor_hold_validator_validate guard 6",
  )
  v_inference = get(v_row, txt("inference"))
  ensure(
    truth(
      op("eq", [
        get(v_meta, txt("input_packet_sequence")),
        get(v_inference, txt("input_packet_sequence")),
      ]),
    ),
    "actor_hold_validation_actor_hold_validator_validate guard 7",
  )
  ensure(
    truth(
      op("eq", [
        op("floordiv", [
          invoke(built("int"), [get(v_meta, txt("input_arrival_ns"))]),
          int(1000000L),
        ]),
        invoke(built("int"), [get(v_inference, txt("input_receipt_ms"))]),
      ]),
    ),
    "actor_hold_validation_actor_hold_validator_validate guard 8",
  )
  ensure(
    truth(
      op("eq", [
        get(v_meta, txt("update_ms")),
        get(v_inference, txt("adapter_tick_ms")),
      ]),
    ),
    "actor_hold_validation_actor_hold_validator_validate guard 9",
  )
  let cursor_1 = iterator(invoke(built("range"), [int(23L)]))
  while step(cursor_1) is Some(element_2) {
    v_slot = element_2
    v_actual = get(get(v_meta, txt("input_position")), v_slot)
    if truth(op("contains", [tuple([int(3L), int(14L)]), v_slot])) {
      ensure(
        {
          let lower_3 = op("neg", [real(2.44)])
          let middle_4 = v_actual
          truth(op("le", [lower_3, middle_4])) &&
          truth(op("le", [middle_4, real(0.0)]))
        },
        "actor_hold_validation_actor_hold_validator_validate guard 10",
      )
      v_previous_target = get(
        get(
          get(
            {
              let candidate_5 = attr(v_self, "previous")
              if !truth(candidate_5) {
                v_row
              } else {
                candidate_5
              }
            },
            txt("motors"),
          ),
          v_slot,
        ),
        txt("pos"),
      )
      if truth(attr(v_self, "tracking_required")) &&
        !truth(get(v_row, txt("shadow"))) {
        ensure(
          truth(
            op("le", [
              invoke(built("abs"), [op("sub", [v_actual, v_previous_target])]),
              op("truediv", [
                op("mul", [real(5.0), attr(dependency("math"), "pi")]),
                int(180L),
              ]),
            ]),
          ),
          "actor_hold_validation_actor_hold_validator_validate guard 11",
        )
      }
    } else {
      ensure(
        truth(
          op("le", [
            invoke(built("abs"), [
              op("sub", [
                v_actual,
                get(get(v_meta, txt("seed_position")), v_slot),
              ]),
            ]),
            op("truediv", [
              op("mul", [real(5.0), attr(dependency("math"), "pi")]),
              int(180L),
            ]),
          ]),
        ),
        "actor_hold_validation_actor_hold_validator_validate guard 12",
      )
    }
  }
  if !same(attr(v_self, "previous"), obj_none()) {
    v_old = attr(v_self, "previous")
    if truth(
        op("eq", [
          get(v_inference, txt("inference_sequence")),
          get(get(v_old, txt("inference")), txt("inference_sequence")),
        ]),
      ) {
      ensure(
        truth(op("eq", [v_meta, get(v_old, txt("actor_position_hold"))])) &&
        truth(op("eq", [get(v_row, txt("motors")), get(v_old, txt("motors"))])),
        "actor_hold_validation_actor_hold_validator_validate guard 13",
      )
      assign(v_self, "previous", v_row)
      return obj_none()
    }
  }
  v_motors = {
    let collection_6 = sequence([])
    let cursor_8 = iterator(get(v_row, txt("motors")))
    while step(cursor_8) is Some(item_7) {
      let v_m = item_7
      ignore(call(collection_6, "append", [invoke(built("dict"), [v_m])]))
    }
    collection_6
  }
  let cursor_9 = iterator(tuple([int(3L), int(14L)]))
  while step(cursor_9) is Some(element_10) {
    v_i = element_10
    set(
      get(v_motors, v_i),
      txt("pos"),
      get(get(v_meta, txt("seed_position")), v_i),
    )
  }
  v_projected = invoke(
    built("dict"),
    [v_row],
    kw=fields([
      ("stage", txt("hold")),
      ("shadow", flag(true)),
      ("motors", v_motors),
      ("position_hold_shadow", v_meta),
      ("sequence", get(v_inference, txt("inference_sequence"))),
      ("receipt_ms", get(v_meta, txt("update_ms"))),
      ("telemetry_source_ns", get(v_meta, txt("input_source_ns"))),
      (
        "telemetry_receipt_ms",
        invoke(built("str"), [
          op("floordiv", [
            invoke(built("int"), [get(v_meta, txt("input_arrival_ns"))]),
            int(1000000L),
          ]),
        ]),
      ),
    ]),
  )
  ignore(call(attr(v_self, "feedback"), "observe", [v_projected]))
  assign(v_self, "previous", v_row)
  obj_none()
}

///|
fn actor_hold_validation_actor_hold_validator_verify_capture(
  v_self : V,
  v_path : V,
) -> V raise {
  ignore(call(attr(v_self, "feedback"), "verify_capture", [v_path]))
  obj_none()
}

///|
fn actor_hold_validation_actor_hold_validator_new(
  v_profile : V,
  v_tracking_required : V,
) -> V raise {
  let receiver = call(dependency("types"), "SimpleNamespace", [])
  bind_method(
    receiver,
    "validate",
    callback((args, _) => {
      actor_hold_validation_actor_hold_validator_validate(
        get(args, int(0L)),
        get(args, int(1L)),
      )
    }),
  )
  bind_method(
    receiver,
    "verify_capture",
    callback((args, _) => {
      actor_hold_validation_actor_hold_validator_verify_capture(
        get(args, int(0L)),
        get(args, int(1L)),
      )
    }),
  )
  ignore(
    actor_hold_validation_actor_hold_validator_init(
      receiver, v_profile, v_tracking_required,
    ),
  )
  receiver
}
