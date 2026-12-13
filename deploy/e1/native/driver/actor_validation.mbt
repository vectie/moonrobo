///|
fn actor_validation_actor_validator_init(v_self : V, v_profile : V) -> V raise {
  let mut v_key = obj_none()
  let mut v_i = obj_none()
  let mut v_robot = obj_none()
  ensure(
    truth(
      op("eq", [
        get(v_profile, txt("format")),
        txt("moonrobo.e1-actor-elbows.v1"),
      ]),
    ),
    "actor_validation_actor_validator_init guard 1",
  )
  ensure(
    truth(
      op("eq", [
        get(v_profile, txt("model_id")),
        get(v_profile, txt("model_om_sha256")),
      ]),
    ) &&
    truth(
      op("eq", [
        invoke(built("len"), [get(v_profile, txt("model_id"))]),
        int(64L),
      ]),
    ),
    "actor_validation_actor_validator_init guard 2",
  )
  assign(v_self, "profile", v_profile)
  assign(v_self, "settings", get(v_profile, txt("adapter")))
  let cursor_1 = iterator(
    tuple([txt("lower_rad"), txt("upper_rad"), txt("maximum_speed_rad_s")]),
  )
  while step(cursor_1) is Some(element_2) {
    v_key = element_2
    ensure(
      truth(
        op("eq", [
          invoke(built("len"), [get(attr(v_self, "settings"), v_key)]),
          int(2L),
        ]),
      ) &&
      truth(
        invoke(built("all"), [
          invoke(built("map"), [
            attr(dependency("math"), "isfinite"),
            get(attr(v_self, "settings"), v_key),
          ]),
        ]),
      ),
      "actor_validation_actor_validator_init guard 3",
    )
  }
  let cursor_3 = iterator(invoke(built("range"), [int(2L)]))
  while step(cursor_3) is Some(element_4) {
    v_i = element_4
    ensure(
      {
        let lower_5 = op("neg", [
          call(dependency("math"), "radians", [int(130L)]),
        ])
        let middle_6 = get(get(attr(v_self, "settings"), txt("lower_rad")), v_i)
        truth(op("le", [lower_5, middle_6])) &&
        ({
          let lower_7 = middle_6
          let middle_8 = get(
            get(attr(v_self, "settings"), txt("upper_rad")),
            v_i,
          )
          truth(op("lt", [lower_7, middle_8])) &&
          truth(op("le", [middle_8, int(0L)]))
        })
      },
      "actor_validation_actor_validator_init guard 4",
    )
    ensure(
      truth(
        op("gt", [
          get(get(attr(v_self, "settings"), txt("maximum_speed_rad_s")), v_i),
          int(0L),
        ]),
      ),
      "actor_validation_actor_validator_init guard 5",
    )
  }
  ensure(
    truth(
      op("ge", [get(attr(v_self, "settings"), txt("response_ms")), int(20L)]),
    ) &&
    truth(op("ge", [get(attr(v_self, "settings"), txt("engage_ms")), int(20L)])),
    "actor_validation_actor_validator_init guard 6",
  )
  ensure(
    {
      let lower_9 = int(0L)
      let middle_10 = get(attr(v_self, "settings"), txt("policy_authority"))
      truth(op("lt", [lower_9, middle_10])) &&
      truth(op("le", [middle_10, int(1L)]))
    },
    "actor_validation_actor_validator_init guard 7",
  )
  v_robot = get(v_profile, txt("actor_robot"))
  assign(
    v_self,
    "axes",
    get(get(v_profile, txt("joint_calibration")), txt("axes")),
  )
  ensure(
    {
      let lower_11 = invoke(built("len"), [get(v_robot, txt("joints"))])
      let middle_12 = invoke(built("len"), [attr(v_self, "axes")])
      truth(op("eq", [lower_11, middle_12])) &&
      truth(op("eq", [middle_12, int(23L)]))
    },
    "actor_validation_actor_validator_init guard 8",
  )
  ensure(
    truth(
      op("eq", [
        invoke(built("sorted"), [
          {
            let collection_13 = sequence([])
            let cursor_15 = iterator(attr(v_self, "axes"))
            while step(cursor_15) is Some(item_14) {
              let v_a = item_14
              ignore(call(collection_13, "append", [get(v_a, txt("motor_id"))]))
            }
            collection_13
          },
        ]),
        invoke(built("list"), [invoke(built("range"), [int(23L)])]),
      ]),
    ),
    "actor_validation_actor_validator_init guard 9",
  )
  ensure(
    truth(
      op("eq", [
        invoke(built("len"), [
          invoke(built("set"), [get(v_robot, txt("joints"))]),
        ]),
        int(23L),
      ]),
    ),
    "actor_validation_actor_validator_init guard 10",
  )
  ensure(
    {
      let lower_16 = invoke(built("len"), [get(v_robot, txt("default_q"))])
      let middle_17 = invoke(built("len"), [get(v_robot, txt("scales"))])
      truth(op("eq", [lower_16, middle_17])) &&
      truth(op("eq", [middle_17, int(23L)]))
    },
    "actor_validation_actor_validator_init guard 11",
  )
  ensure(
    truth(
      invoke(built("all"), [
        {
          let collection_18 = sequence([])
          let cursor_20 = iterator(
            op("add", [
              get(v_robot, txt("default_q")),
              get(v_robot, txt("scales")),
            ]),
          )
          while step(cursor_20) is Some(item_19) {
            let v_x = item_19
            ignore(
              call(collection_18, "append", [
                call(dependency("math"), "isfinite", [v_x]),
              ]),
            )
          }
          collection_18
        },
      ]),
    ),
    "actor_validation_actor_validator_init guard 12",
  )
  ensure(
    truth(
      invoke(built("all"), [
        {
          let collection_21 = sequence([])
          let cursor_23 = iterator(get(v_robot, txt("scales")))
          while step(cursor_23) is Some(item_22) {
            let v_x = item_22
            ignore(
              call(collection_21, "append", [
                flag(truth(op("gt", [v_x, int(0L)]))),
              ]),
            )
          }
          collection_21
        },
      ]),
    ),
    "actor_validation_actor_validator_init guard 13",
  )
  assign(v_self, "robot", v_robot)
  ensure(
    {
      let lower_24 = int(0L)
      let middle_25 = get(v_profile, txt("maximum_policy_ms"))
      truth(op("lt", [lower_24, middle_25])) &&
      truth(op("le", [middle_25, int(30000L)]))
    },
    "actor_validation_actor_validator_init guard 14",
  )
  ensure(
    truth(op("lt", [int(0L), get(v_profile, txt("reference_duration_ms"))])),
    "actor_validation_actor_validator_init guard 15",
  )
  ensure(
    {
      let lower_26 = int(0L)
      let middle_27 = get(v_profile, txt("approach_ms"))
      truth(op("le", [lower_26, middle_27])) &&
      truth(op("le", [middle_27, int(60000L)]))
    },
    "actor_validation_actor_validator_init guard 16",
  )
  assign(
    v_self,
    "reference_duration",
    invoke(built("min"), [
      get(v_profile, txt("reference_duration_ms")),
      get(v_profile, txt("maximum_policy_ms")),
    ]),
  )
  assign(
    v_self,
    "duration",
    op("add", [
      attr(v_self, "reference_duration"),
      get(v_profile, txt("approach_ms")),
    ]),
  )
  assign(v_self, "first_tick", obj_none())
  obj_none()
}

///|
fn actor_validation_actor_validator_actions(
  v_self : V,
  v_motors : V,
) -> V raise {
  let mut v_actions = obj_none()
  let mut v_axis = obj_none()
  let mut v_index = obj_none()
  let mut v_q = obj_none()
  v_actions = op("mul", [sequence([real(0.0)]), int(29L)])
  let cursor_1 = iterator(attr(v_self, "axes"))
  while step(cursor_1) is Some(element_2) {
    v_axis = element_2
    v_index = call(get(attr(v_self, "robot"), txt("joints")), "index", [
      get(v_axis, txt("actor_joint")),
    ])
    ensure(
      truth(
        op("contains", [
          tuple([op("neg", [int(1L)]), int(1L)]),
          get(v_axis, txt("direction")),
        ]),
      ) &&
      truth(call(dependency("math"), "isfinite", [get(v_axis, txt("zero"))])),
      "actor_validation_actor_validator_actions guard 1",
    )
    v_q = op("mul", [
      get(v_axis, txt("direction")),
      op("sub", [
        get(get(v_motors, get(v_axis, txt("motor_id"))), txt("pos")),
        get(v_axis, txt("zero")),
      ]),
    ])
    set(
      v_actions,
      v_index,
      op("truediv", [
        op("sub", [
          v_q,
          get(get(attr(v_self, "robot"), txt("default_q")), v_index),
        ]),
        get(get(attr(v_self, "robot"), txt("scales")), v_index),
      ]),
    )
  }
  return v_actions
}

///|
fn actor_validation_actor_validator_close(
  v_actual : V,
  v_expected : V,
) -> V raise {
  ensure(
    truth(
      op("eq", [
        invoke(built("len"), [v_actual]),
        invoke(built("len"), [v_expected]),
      ]),
    ),
    "actor_validation_actor_validator_close guard 1",
  )
  ensure(
    truth(
      invoke(built("all"), [
        {
          let collection_1 = sequence([])
          let cursor_3 = iterator(invoke(built("zip"), [v_actual, v_expected]))
          while step(cursor_3) is Some(item_2) {
            let unpacked_4 = unpack(item_2, 2)
            let v_a = get(unpacked_4, int(0L))
            let v_b = get(unpacked_4, int(1L))
            ignore(
              call(collection_1, "append", [
                {
                  let candidate_5 = call(dependency("math"), "isfinite", [v_a])
                  if truth(candidate_5) {
                    flag(
                      truth(
                        op("lt", [
                          invoke(built("abs"), [op("sub", [v_a, v_b])]),
                          real(1.0e-09),
                        ]),
                      ),
                    )
                  } else {
                    candidate_5
                  }
                },
              ]),
            )
          }
          collection_1
        },
      ]),
    ),
    "actor_validation_actor_validator_close guard 2",
  )
  obj_none()
}

///|
fn actor_validation_actor_validator_validate(
  v_self : V,
  v_row : V,
  v_baseline : V,
  v_previous : V,
) -> V raise {
  let mut v_sample = obj_none()
  let mut v_name = obj_none()
  let mut v_count = obj_none()
  let mut v_prior = obj_none()
  let mut v_tick = obj_none()
  let mut v_dt = obj_none()
  let mut v_scheduled = obj_none()
  let mut v_elapsed = obj_none()
  let mut v_policy_elapsed = obj_none()
  let mut v_phase = obj_none()
  let mut v_preceding = obj_none()
  let mut v_u = obj_none()
  let mut v_authority = obj_none()
  let mut v_raw = obj_none()
  let mut v_slot = obj_none()
  let mut v_axis = obj_none()
  let mut v_index = obj_none()
  let mut v_requested = obj_none()
  let mut v_bounded = obj_none()
  let mut v_i = obj_none()
  let mut v_goal = obj_none()
  let mut v_old = obj_none()
  let mut v_maximum = obj_none()
  let mut v_delta = obj_none()
  let mut v_shift = obj_none()
  v_sample = get(v_row, txt("inference"))
  ensure(
    truth(
      op("eq", [
        get(v_sample, txt("model_id")),
        get(attr(v_self, "profile"), txt("model_id")),
      ]),
    ),
    "actor_validation_actor_validator_validate guard 1",
  )
  let cursor_1 = iterator(
    tuple([
      tuple([txt("observation"), int(99L)]),
      tuple([txt("goals"), int(730L)]),
      tuple([txt("raw_actions"), int(29L)]),
      tuple([txt("previous_applied_actions"), int(29L)]),
      tuple([txt("applied_actions"), int(29L)]),
    ]),
  )
  while step(cursor_1) is Some(element_2) {
    let unpacked_3 = unpack(element_2, 2)
    v_name = get(unpacked_3, int(0L))
    v_count = get(unpacked_3, int(1L))
    ensure(
      truth(op("eq", [invoke(built("len"), [get(v_sample, v_name)]), v_count])) &&
      truth(
        invoke(built("all"), [
          invoke(built("map"), [
            attr(dependency("math"), "isfinite"),
            get(v_sample, v_name),
          ]),
        ]),
      ),
      "actor_validation_actor_validator_validate guard 2",
    )
  }
  ensure(
    truth(
      op("eq", [
        get(
          get(v_sample, txt("raw_actions")),
          slice(int(23L), obj_none(), obj_none()),
        ),
        op("mul", [sequence([real(0.0)]), int(6L)]),
      ]),
    ),
    "actor_validation_actor_validator_validate guard 3",
  )
  ensure(
    {
      let lower_4 = int(0L)
      let middle_5 = op("sub", [
        invoke(built("int"), [get(v_row, txt("receipt_ms"))]),
        invoke(built("int"), [get(v_sample, txt("inferred_at_ms"))]),
      ])
      truth(op("le", [lower_4, middle_5])) &&
      truth(op("le", [middle_5, int(40L)]))
    },
    "actor inference expired",
  )
  ensure(
    {
      let lower_6 = int(0L)
      let middle_7 = op("sub", [
        invoke(built("int"), [get(v_row, txt("receipt_ms"))]),
        invoke(built("int"), [get(v_sample, txt("input_receipt_ms"))]),
      ])
      truth(op("le", [lower_6, middle_7])) &&
      truth(op("le", [middle_7, int(40L)]))
    },
    "actor input expired",
  )
  ensure(
    {
      let lower_8 = int(0L)
      let middle_9 = op("sub", [
        invoke(built("int"), [get(v_sample, txt("inferred_at_ms"))]),
        invoke(built("int"), [get(v_sample, txt("input_receipt_ms"))]),
      ])
      truth(op("le", [lower_8, middle_9])) &&
      truth(op("le", [middle_9, int(40L)]))
    },
    "actor_validation_actor_validator_validate guard 4",
  )
  ensure(
    {
      let lower_10 = int(0L)
      let middle_11 = op("sub", [
        invoke(built("int"), [get(v_sample, txt("inferred_at_ms"))]),
        invoke(built("int"), [get(v_sample, txt("adapter_tick_ms"))]),
      ])
      truth(op("le", [lower_10, middle_11])) &&
      truth(op("le", [middle_11, int(40L)]))
    },
    "actor_validation_actor_validator_validate guard 5",
  )
  v_prior = if truth(v_previous) {
    get(v_previous, txt("inference"))
  } else {
    obj_none()
  }
  ignore(
    call(v_self, "close", [
      get(v_sample, txt("applied_actions")),
      call(v_self, "actions", [get(v_row, txt("motors"))]),
    ]),
  )
  if truth(v_prior) &&
    truth(
      op("eq", [
        get(v_sample, txt("inference_sequence")),
        get(v_prior, txt("inference_sequence")),
      ]),
    ) {
    ensure(
      truth(op("eq", [v_sample, v_prior])),
      "inference changed without a new inference sequence",
    )
    ensure(
      truth(
        op("eq", [get(v_row, txt("motors")), get(v_previous, txt("motors"))]),
      ),
      "heartbeat changed actor targets",
    )
    return obj_none()
  }
  ensure(
    truth(
      op("eq", [
        get(v_sample, txt("inference_sequence")),
        if truth(v_prior) {
          op("add", [get(v_prior, txt("inference_sequence")), int(1L)])
        } else {
          int(0L)
        },
      ]),
    ),
    "actor_validation_actor_validator_validate guard 6",
  )
  v_tick = invoke(built("int"), [get(v_sample, txt("adapter_tick_ms"))])
  v_dt = if truth(v_prior) {
    op("sub", [
      v_tick,
      invoke(built("int"), [get(v_prior, txt("adapter_tick_ms"))]),
    ])
  } else {
    int(0L)
  }
  if truth(v_prior) {
    ensure(
      {
        let lower_12 = int(10L)
        let middle_13 = v_dt
        truth(op("le", [lower_12, middle_13])) &&
        truth(op("le", [middle_13, int(30L)]))
      },
      "actor tick interval invalid",
    )
  } else {
    assign(v_self, "first_tick", v_tick)
  }
  v_scheduled = invoke(built("int"), [get(v_sample, txt("scheduled_tick_ms"))])
  ensure(
    truth(
      op("eq", [
        v_scheduled,
        op("add", [
          attr(v_self, "first_tick"),
          op("mul", [get(v_sample, txt("inference_sequence")), int(20L)]),
        ]),
      ]),
    ),
    "actor_validation_actor_validator_validate guard 7",
  )
  ensure(
    {
      let lower_14 = int(0L)
      let middle_15 = op("sub", [v_tick, v_scheduled])
      truth(op("le", [lower_14, middle_15])) &&
      truth(op("le", [middle_15, int(10L)]))
    },
    "actor schedule deadline missed",
  )
  v_elapsed = op("sub", [v_scheduled, attr(v_self, "first_tick")])
  v_policy_elapsed = invoke(built("max"), [
    int(0L),
    op("sub", [v_elapsed, int(1000L)]),
  ])
  v_phase = if truth(op("lt", [v_elapsed, int(1000L)])) {
    txt("baseline")
  } else if truth(op("le", [v_policy_elapsed, attr(v_self, "duration")])) {
    txt("policy")
  } else {
    txt("return")
  }
  ensure(
    truth(op("eq", [get(v_sample, txt("phase")), v_phase])),
    "actor_validation_actor_validator_validate guard 8",
  )
  ensure(
    truth(
      op("eq", [
        invoke(built("int"), [get(v_sample, txt("policy_elapsed_ms"))]),
        v_policy_elapsed,
      ]),
    ),
    "actor_validation_actor_validator_validate guard 9",
  )
  ensure(
    truth(
      op("eq", [
        get(v_sample, txt("reference_step")),
        op("floordiv", [
          invoke(built("min"), [
            invoke(built("max"), [
              int(0L),
              op("sub", [
                v_policy_elapsed,
                get(attr(v_self, "profile"), txt("approach_ms")),
              ]),
            ]),
            attr(v_self, "reference_duration"),
          ]),
          int(20L),
        ]),
      ]),
    ),
    "actor_validation_actor_validator_validate guard 10",
  )
  ensure(
    truth(
      op("eq", [
        get(v_sample, txt("reference")),
        get(attr(v_self, "profile"), txt("reference_id")),
      ]),
    ),
    "actor_validation_actor_validator_validate guard 11",
  )
  ensure(
    truth(v_prior) ||
    truth(
      invoke(built("all"), [
        {
          let collection_16 = sequence([])
          let cursor_18 = iterator(tuple([int(3L), int(14L)]))
          while step(cursor_18) is Some(item_17) {
            let v_slot = item_17
            ignore(
              call(collection_16, "append", [
                flag(
                  truth(
                    op("eq", [
                      get(get(v_row, txt("motors")), v_slot),
                      get(v_baseline, v_slot),
                    ]),
                  ),
                ),
              ]),
            )
          }
          collection_16
        },
      ]),
    ),
    "actor_validation_actor_validator_validate guard 12",
  )
  v_preceding = if truth(v_prior) {
    get(v_previous, txt("motors"))
  } else {
    v_baseline
  }
  ignore(
    call(v_self, "close", [
      get(v_sample, txt("previous_applied_actions")),
      call(v_self, "actions", [v_preceding]),
    ]),
  )
  ignore(
    call(v_self, "close", [
      get(
        get(v_sample, txt("observation")),
        slice(int(64L), int(93L), obj_none()),
      ),
      get(v_sample, txt("previous_applied_actions")),
    ]),
  )
  v_u = invoke(built("min"), [
    real(1.0),
    op("truediv", [
      v_policy_elapsed,
      get(attr(v_self, "settings"), txt("engage_ms")),
    ]),
  ])
  v_authority = if truth(op("eq", [v_phase, txt("policy")])) {
    op("mul", [
      op("mul", [
        op("mul", [
          op("mul", [
            get(attr(v_self, "settings"), txt("policy_authority")),
            v_u,
          ]),
          v_u,
        ]),
        v_u,
      ]),
      op("add", [
        int(10L),
        op("mul", [
          v_u,
          op("add", [op("neg", [int(15L)]), op("mul", [int(6L), v_u])]),
        ]),
      ]),
    ])
  } else {
    real(0.0)
  }
  ensure(
    truth(
      op("lt", [
        invoke(built("abs"), [
          op("sub", [get(v_sample, txt("authority")), v_authority]),
        ]),
        real(1.0e-12),
      ]),
    ),
    "actor_validation_actor_validator_validate guard 13",
  )
  v_raw = sequence([])
  let cursor_19 = iterator(tuple([int(3L), int(14L)]))
  while step(cursor_19) is Some(element_20) {
    v_slot = element_20
    v_axis = invoke(built("next"), [
      iterator(
        {
          let collection_21 = sequence([])
          let cursor_23 = iterator(attr(v_self, "axes"))
          while step(cursor_23) is Some(item_22) {
            let v_a = item_22
            if truth(op("eq", [get(v_a, txt("motor_id")), v_slot])) {
              ignore(call(collection_21, "append", [v_a]))
            }
          }
          collection_21
        },
      ),
    ])
    v_index = call(get(attr(v_self, "robot"), txt("joints")), "index", [
      get(v_axis, txt("actor_joint")),
    ])
    ignore(
      call(v_raw, "append", [
        op("add", [
          get(v_axis, txt("zero")),
          op("mul", [
            get(v_axis, txt("direction")),
            op("add", [
              get(get(attr(v_self, "robot"), txt("default_q")), v_index),
              op("mul", [
                get(get(attr(v_self, "robot"), txt("scales")), v_index),
                get(get(v_sample, txt("raw_actions")), v_index),
              ]),
            ]),
          ]),
        ]),
      ]),
    )
  }
  ignore(call(v_self, "close", [get(v_sample, txt("raw_elbow_rad")), v_raw]))
  v_requested = {
    let collection_24 = sequence([])
    let cursor_26 = iterator(
      invoke(built("enumerate"), [tuple([int(3L), int(14L)])]),
    )
    while step(cursor_26) is Some(item_25) {
      let unpacked_27 = unpack(item_25, 2)
      let v_i = get(unpacked_27, int(0L))
      let v_slot = get(unpacked_27, int(1L))
      ignore(
        call(collection_24, "append", [
          op("add", [
            get(get(v_baseline, v_slot), txt("pos")),
            op("mul", [
              v_authority,
              op("sub", [
                get(v_raw, v_i),
                get(get(v_baseline, v_slot), txt("pos")),
              ]),
            ]),
          ]),
        ]),
      )
    }
    collection_24
  }
  ignore(
    call(v_self, "close", [
      get(v_sample, txt("requested_elbow_rad")),
      v_requested,
    ]),
  )
  v_bounded = {
    let collection_28 = sequence([])
    let cursor_30 = iterator(invoke(built("enumerate"), [v_requested]))
    while step(cursor_30) is Some(item_29) {
      let unpacked_31 = unpack(item_29, 2)
      let v_i = get(unpacked_31, int(0L))
      let v_value = get(unpacked_31, int(1L))
      ignore(
        call(collection_28, "append", [
          invoke(built("max"), [
            get(get(attr(v_self, "settings"), txt("lower_rad")), v_i),
            invoke(built("min"), [
              get(get(attr(v_self, "settings"), txt("upper_rad")), v_i),
              v_value,
            ]),
          ]),
        ]),
      )
    }
    collection_28
  }
  ignore(
    call(v_self, "close", [get(v_sample, txt("bounded_elbow_rad")), v_bounded]),
  )
  let cursor_32 = iterator(
    invoke(built("enumerate"), [tuple([int(3L), int(14L)])]),
  )
  while step(cursor_32) is Some(element_33) {
    let unpacked_34 = unpack(element_33, 2)
    v_i = get(unpacked_34, int(0L))
    v_slot = get(unpacked_34, int(1L))
    v_goal = get(v_bounded, v_i)
    v_old = get(get(v_preceding, v_slot), txt("pos"))
    v_maximum = op("truediv", [
      op("mul", [
        get(get(attr(v_self, "settings"), txt("maximum_speed_rad_s")), v_i),
        v_dt,
      ]),
      int(1000L),
    ])
    v_delta = op("truediv", [
      op("mul", [op("sub", [v_goal, v_old]), v_dt]),
      op("add", [get(attr(v_self, "settings"), txt("response_ms")), v_dt]),
    ])
    v_shift = if truth(op("eq", [v_phase, txt("return")])) &&
      truth(
        op("le", [invoke(built("abs"), [op("sub", [v_goal, v_old])]), v_maximum]),
      ) {
      op("sub", [v_goal, v_old])
    } else {
      invoke(built("max"), [
        op("neg", [v_maximum]),
        invoke(built("min"), [v_maximum, v_delta]),
      ])
    }
    ensure(
      truth(
        op("lt", [
          invoke(built("abs"), [
            op("sub", [
              get(get(get(v_row, txt("motors")), v_slot), txt("pos")),
              op("add", [v_old, v_shift]),
            ]),
          ]),
          real(1.0e-09),
        ]),
      ),
      "actor adapter target differs",
    )
    ensure(
      {
        let lower_35 = get(get(attr(v_self, "settings"), txt("lower_rad")), v_i)
        let middle_36 = get(get(get(v_row, txt("motors")), v_slot), txt("pos"))
        truth(op("le", [lower_35, middle_36])) &&
        truth(
          op("le", [
            middle_36,
            get(get(attr(v_self, "settings"), txt("upper_rad")), v_i),
          ]),
        )
      },
      "actor_validation_actor_validator_validate guard 14",
    )
  }
  obj_none()
}

///|
fn actor_validation_actor_validator_new(v_profile : V) -> V raise {
  let receiver = call(dependency("types"), "SimpleNamespace", [])
  bind_method(
    receiver,
    "actions",
    callback((args, _) => {
      actor_validation_actor_validator_actions(
        get(args, int(0L)),
        get(args, int(1L)),
      )
    }),
  )
  assign(
    receiver,
    "close",
    callback((args, _) => {
      actor_validation_actor_validator_close(
        get(args, int(0L)),
        get(args, int(1L)),
      )
    }),
  )
  bind_method(
    receiver,
    "validate",
    callback((args, _) => {
      actor_validation_actor_validator_validate(
        get(args, int(0L)),
        get(args, int(1L)),
        get(args, int(2L)),
        get(args, int(3L)),
      )
    }),
  )
  ignore(actor_validation_actor_validator_init(receiver, v_profile))
  receiver
}
