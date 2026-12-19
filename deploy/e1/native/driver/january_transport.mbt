///|
fn january_transport_raised_targets(v_frame : V, v_baseline : V) -> V raise {
  let mut v_initial = obj_none()
  let mut v_raised = obj_none()
  let mut v_blend = obj_none()
  let mut v_stroke = obj_none()
  let mut v_local = obj_none()
  let mut v_drop = obj_none()
  ensure(
    {
      let lower_1 = op("neg", [int(1L)])
      let middle_2 = v_frame
      truth(op("le", [lower_1, middle_2])) &&
      truth(op("le", [middle_2, int(8550L)]))
    },
    "january_transport_raised_targets guard 1",
  )
  v_initial = tuple([
    get(get(v_baseline, int(3L)), txt("pos")),
    get(get(v_baseline, int(14L)), txt("pos")),
  ])
  if truth(op("lt", [v_frame, int(0L)])) ||
    truth(op("eq", [v_frame, int(8550L)])) {
    return v_initial
  }
  v_raised = op("truediv", [
    op("neg", [attr(dependency("math"), "pi")]),
    int(2L),
  ])
  if truth(op("le", [v_frame, int(3000L)])) {
    v_blend = op("truediv", [
      op("sub", [
        int(1L),
        call(dependency("math"), "cos", [
          op("truediv", [
            op("mul", [attr(dependency("math"), "pi"), v_frame]),
            int(3000L),
          ]),
        ]),
      ]),
      int(2L),
    ])
    return invoke(built("tuple"), [
      {
        let collection_3 = sequence([])
        let cursor_5 = iterator(v_initial)
        while step(cursor_5) is Some(item_4) {
          let v_x = item_4
          ignore(
            call(collection_3, "append", [
              op("add", [v_x, op("mul", [op("sub", [v_raised, v_x]), v_blend])]),
            ]),
          )
        }
        collection_3
      },
    ])
  }
  if truth(op("lt", [v_frame, int(3100L)])) {
    return tuple([v_raised, v_raised])
  }
  if truth(op("lt", [v_frame, int(6300L)])) {
    let unpacked_6 = unpack(
      invoke(built("divmod"), [op("sub", [v_frame, int(3100L)]), int(800L)]),
      2,
    )
    v_stroke = get(unpacked_6, int(0L))
    v_local = get(unpacked_6, int(1L))
    v_drop = op("truediv", [
      op("mul", [
        call(dependency("math"), "radians", [int(30L)]),
        op("sub", [
          int(1L),
          call(dependency("math"), "cos", [
            op("truediv", [
              op("mul", [
                op("mul", [int(2L), attr(dependency("math"), "pi")]),
                v_local,
              ]),
              int(800L),
            ]),
          ]),
        ]),
      ]),
      int(2L),
    ])
    return if truth(op("eq", [op("mod", [v_stroke, int(2L)]), int(0L)])) {
      tuple([op("add", [v_raised, v_drop]), v_raised])
    } else {
      tuple([v_raised, op("add", [v_raised, v_drop])])
    }
  }
  v_blend = op("truediv", [
    op("sub", [
      int(1L),
      call(dependency("math"), "cos", [
        op("truediv", [
          op("mul", [
            attr(dependency("math"), "pi"),
            op("sub", [v_frame, int(6300L)]),
          ]),
          int(2250L),
        ]),
      ]),
    ]),
    int(2L),
  ])
  return invoke(built("tuple"), [
    {
      let collection_7 = sequence([])
      let cursor_9 = iterator(v_initial)
      while step(cursor_9) is Some(item_8) {
        let v_x = item_8
        ignore(
          call(collection_7, "append", [
            op("add", [
              v_raised,
              op("mul", [op("sub", [v_x, v_raised]), v_blend]),
            ]),
          ]),
        )
      }
      collection_7
    },
  ])
}

///|
fn january_transport_typing_targets(v_frame : V, v_baseline : V) -> V raise {
  let mut v_initial = obj_none()
  let mut v_target = obj_none()
  let mut v_u = obj_none()
  let mut v_blend = obj_none()
  ensure(
    truth(invoke(built("isinstance"), [v_frame, built("int")])) &&
    ({
      let lower_1 = op("neg", [int(1L)])
      let middle_2 = v_frame
      truth(op("le", [lower_1, middle_2])) &&
      truth(op("le", [middle_2, int(6100L)]))
    }),
    "january_transport_typing_targets guard 1",
  )
  v_initial = tuple([
    get(get(v_baseline, int(3L)), txt("pos")),
    get(get(v_baseline, int(14L)), txt("pos")),
  ])
  v_target = tuple([
    op("neg", [real(1.4477981791899937)]),
    op("neg", [real(0.5434064639344343)]),
  ])
  if truth(op("le", [v_frame, int(0L)])) ||
    truth(op("eq", [v_frame, int(6100L)])) {
    return v_initial
  }
  if ({
      let lower_3 = int(3000L)
      let middle_4 = v_frame
      truth(op("le", [lower_3, middle_4])) &&
      truth(op("le", [middle_4, int(3100L)]))
    }) {
    return v_target
  }
  v_u = if truth(op("lt", [v_frame, int(3000L)])) {
    op("truediv", [v_frame, int(3000L)])
  } else {
    op("truediv", [op("sub", [v_frame, int(3100L)]), int(3000L)])
  }
  v_blend = op("mul", [
    op("mul", [op("mul", [v_u, v_u]), v_u]),
    op("add", [
      int(10L),
      op("mul", [
        v_u,
        op("add", [op("neg", [int(15L)]), op("mul", [int(6L), v_u])]),
      ]),
    ]),
  ])
  if truth(op("gt", [v_frame, int(3100L)])) {
    v_blend = op("sub", [int(1L), v_blend])
  }
  return invoke(built("tuple"), [
    {
      let collection_5 = sequence([])
      let cursor_7 = iterator(invoke(built("zip"), [v_initial, v_target]))
      while step(cursor_7) is Some(item_6) {
        let unpacked_8 = unpack(item_6, 2)
        let v_x = get(unpacked_8, int(0L))
        let v_y = get(unpacked_8, int(1L))
        ignore(
          call(collection_5, "append", [
            op("add", [v_x, op("mul", [op("sub", [v_y, v_x]), v_blend])]),
          ]),
        )
      }
      collection_5
    },
  ])
}

///|
fn january_transport_validate_current_pose_profile(
  v_profile : V,
  v_motors : V,
  v_stage : V,
) -> V raise {
  let mut v_expected = obj_none()
  let mut v_digest = obj_none()
  let mut v_bounds = obj_none()
  let mut v_slot = obj_none()
  let mut v_lower = obj_none()
  let mut v_upper = obj_none()
  if same(v_profile, obj_none()) {
    return obj_none()
  }
  ensure(
    truth(
      op("contains", [
        tuple([txt("hold"), txt("actor-elbows"), txt("supported-elbow")]),
        v_stage,
      ]),
    ),
    "commissioned raw pose is limited to explicit commissioning stages",
  )
  ensure(
    truth(
      op("eq", [
        get(v_profile, txt("format")),
        txt("moonrobo.e1-current-pose-commissioning.v1"),
      ]),
    ),
    "january_transport_validate_current_pose_profile guard 1",
  )
  ensure(
    truth(
      op("eq", [
        get(v_profile, txt("scope")),
        txt("unchanged-raw-hold-and-elbows-only"),
      ]),
    ),
    "january_transport_validate_current_pose_profile guard 2",
  )
  v_expected = get(v_profile, txt("expected_knee_raw_rad"))
  ensure(
    truth(call(dependency("math"), "isfinite", [v_expected])) &&
    ({
      let lower_1 = op("neg", [call(dependency("math"), "radians", [int(1L)])])
      let middle_2 = v_expected
      truth(op("le", [lower_1, middle_2])) &&
      truth(op("lt", [middle_2, int(0L)]))
    }),
    "january_transport_validate_current_pose_profile guard 3",
  )
  v_digest = get(v_profile, txt("evidence_sha256"))
  ensure(
    truth(op("eq", [invoke(built("len"), [v_digest]), int(64L)])) &&
    truth(
      invoke(built("all"), [
        {
          let collection_3 = sequence([])
          let cursor_5 = iterator(v_digest)
          while step(cursor_5) is Some(item_4) {
            let v_c = item_4
            ignore(
              call(collection_3, "append", [
                flag(truth(op("contains", [txt("0123456789abcdef"), v_c]))),
              ]),
            )
          }
          collection_3
        },
      ]),
    ),
    "january_transport_validate_current_pose_profile guard 4",
  )
  ensure(
    truth(op("eq", [get(get(v_motors, int(19L)), txt("pos")), v_expected])),
    "current knee differs from commissioned raw hold",
  )
  v_bounds = dict([
    (int(5L), tuple([op("neg", [int(40L)]), int(53L)])),
    (int(6L), tuple([op("neg", [int(40L)]), int(35L)])),
    (int(7L), tuple([op("neg", [int(85L)]), int(50L)])),
    (int(8L), tuple([int(0L), int(135L)])),
    (int(9L), tuple([op("neg", [int(58L)]), int(24L)])),
    (int(10L), tuple([op("neg", [int(90L)]), int(90L)])),
    (int(16L), tuple([op("neg", [int(53L)]), int(40L)])),
    (int(17L), tuple([op("neg", [int(35L)]), int(40L)])),
    (int(18L), tuple([op("neg", [int(85L)]), int(50L)])),
    (int(20L), tuple([op("neg", [int(58L)]), int(24L)])),
    (int(21L), tuple([op("neg", [int(15L)]), int(15L)])),
  ])
  let cursor_6 = iterator(call(v_bounds, "items", []))
  while step(cursor_6) is Some(element_7) {
    let unpacked_8 = unpack(element_7, 2)
    v_slot = get(unpacked_8, int(0L))
    let unpacked_9 = unpack(get(unpacked_8, int(1L)), 2)
    v_lower = get(unpacked_9, int(0L))
    v_upper = get(unpacked_9, int(1L))
    ensure(
      {
        let lower_10 = call(dependency("math"), "radians", [v_lower])
        let middle_11 = get(get(v_motors, v_slot), txt("pos"))
        truth(op("le", [lower_10, middle_11])) &&
        truth(
          op("le", [middle_11, call(dependency("math"), "radians", [v_upper])]),
        )
      },
      "uncommissioned leg range discrepancy",
    )
  }
  obj_none()
}

///|
fn january_transport_validate_frame(
  v_row : V,
  v_baseline : V,
  v_previous : V,
  v_stage : V,
  v_actor_validator : V,
  v_position_validator : V,
  v_supported_validator : V,
  v_actor_hold_validator : V,
) -> V raise {
  let mut v_dual = obj_none()
  let mut v_motors = obj_none()
  let mut v_i = obj_none()
  let mut v_m = obj_none()
  let mut v_movable = obj_none()
  let mut v_frame = obj_none()
  let mut v_expected = obj_none()
  let mut v_peak = obj_none()
  let mut v_slot = obj_none()
  let mut v_duration_s = obj_none()
  let mut v_max_step = obj_none()
  if !same(v_actor_hold_validator, obj_none()) {
    ensure(
      truth(op("eq", [v_stage, txt("actor-elbows")])),
      "january_transport_validate_frame guard 1",
    )
    ignore(call(v_actor_hold_validator, "validate", [v_row]))
  } else {
    ensure(
      same(call(v_row, "get", [txt("actor_position_hold")]), obj_none()),
      "january_transport_validate_frame guard 2",
    )
  }
  if truth(op("eq", [v_stage, txt("supported-elbow")])) {
    ensure(
      !same(v_supported_validator, obj_none()) &&
      same(get(v_row, txt("shadow")), flag(false)),
      "january_transport_validate_frame guard 3",
    )
    ensure(
      {
        let lower_1 = int(0L)
        let middle_2 = op("sub", [
          op("floordiv", [
            call(dependency("time"), "time_ns", []),
            int(1000000L),
          ]),
          invoke(built("int"), [get(v_row, txt("receipt_ms"))]),
        ])
        truth(op("le", [lower_1, middle_2])) &&
        truth(op("le", [middle_2, int(40L)]))
      },
      "january_transport_validate_frame guard 4",
    )
    ensure(
      {
        let lower_3 = int(0L)
        let middle_4 = op("sub", [
          op("floordiv", [
            call(dependency("time"), "time_ns", []),
            int(1000000L),
          ]),
          invoke(built("int"), [get(v_row, txt("telemetry_receipt_ms"))]),
        ])
        truth(op("le", [lower_3, middle_4])) &&
        truth(op("le", [middle_4, int(40L)]))
      },
      "january_transport_validate_frame guard 5",
    )
    ensure(
      !same(call(v_row, "get", [txt("current_pose_commissioning")]), obj_none()),
      "january_transport_validate_frame guard 6",
    )
    let pose = get(v_row, txt("current_pose_commissioning"))
    if supported_sdk_stance_marker(pose) {
      // The shared supported validator checks all SDK targets and feedback.
      ensure(
        same(attr(v_supported_validator, "sdk_stance"), flag(true)),
        "SDK stance requires its own supported shadow",
      )
    } else {
      ignore(
        january_transport_validate_current_pose_profile(
          pose,
          get(v_row, txt("motors")),
          v_stage,
        ),
      )
    }
    if truth(v_previous) {
      ensure(
        truth(
          op("eq", [
            get(v_row, txt("current_pose_commissioning")),
            get(v_previous, txt("current_pose_commissioning")),
          ]),
        ),
        "january_transport_validate_frame guard 7",
      )
    }
    ignore(call(v_supported_validator, "validate", [v_row]))
    return get(v_row, txt("motors"))
  }
  ensure(
    same(call(v_row, "get", [txt("supported_elbow_trial")]), obj_none()),
    "supported elbow metadata requires its explicit stage",
  )
  v_dual = flag(
    truth(
      op("contains", [
        tuple([
          txt("drums"),
          txt("raised-drums"),
          txt("typing-elbows"),
          txt("actor-elbows"),
        ]),
        v_stage,
      ]),
    ),
  )
  ensure(
    !truth(call(v_row, "get", [txt("shadow"), flag(false)])),
    "shadow targets cannot drive live transport",
  )
  ensure(
    same(call(v_row, "get", [txt("position_hold_shadow")]), obj_none()),
    "unqualified position feedback cannot drive live transport",
  )
  ensure(
    same(call(v_row, "get", [txt("reported_leg_effort_shadow")]), obj_none()),
    "unqualified reported effort cannot drive live transport",
  )
  if !same(call(v_row, "get", [txt("position_hold_trial")]), obj_none()) {
    ensure(
      truth(op("eq", [v_stage, txt("hold")])) &&
      !same(v_position_validator, obj_none()),
      "explicit finite position-hold trial required",
    )
  } else {
    ensure(
      same(v_position_validator, obj_none()),
      "position-hold trial metadata disappeared",
    )
  }
  ensure(
    truth(op("eq", [get(v_row, txt("kind")), txt("target")])) &&
    truth(op("eq", [get(v_row, txt("stage")), v_stage])) &&
    truth(op("eq", [get(v_row, txt("profile")), txt("suspended")])),
    "january_transport_validate_frame guard 8",
  )
  ensure(
    truth(op("eq", [get(v_row, txt("action")), int(11L)])) &&
    truth(op("eq", [get(v_row, txt("axes")), sequence([int(0L), int(0L)])])),
    "january_transport_validate_frame guard 9",
  )
  v_motors = get(v_row, txt("motors"))
  ensure(
    truth(op("eq", [invoke(built("len"), [v_motors]), int(24L)])) &&
    truth(
      op("eq", [
        {
          let collection_5 = sequence([])
          let cursor_7 = iterator(v_motors)
          while step(cursor_7) is Some(item_6) {
            let v_m = item_6
            ignore(call(collection_5, "append", [get(v_m, txt("motor_id"))]))
          }
          collection_5
        },
        invoke(built("list"), [invoke(built("range"), [int(24L)])]),
      ]),
    ),
    "january_transport_validate_frame guard 10",
  )
  ensure(
    {
      let lower_8 = int(0L)
      let middle_9 = op("sub", [
        op("floordiv", [call(dependency("time"), "time_ns", []), int(1000000L)]),
        invoke(built("int"), [get(v_row, txt("receipt_ms"))]),
      ])
      truth(op("le", [lower_8, middle_9])) &&
      truth(op("le", [middle_9, int(40L)]))
    },
    "january_transport_validate_frame guard 11",
  )
  ensure(
    {
      let lower_10 = int(0L)
      let middle_11 = op("sub", [
        op("floordiv", [call(dependency("time"), "time_ns", []), int(1000000L)]),
        invoke(built("int"), [get(v_row, txt("telemetry_receipt_ms"))]),
      ])
      truth(op("le", [lower_10, middle_11])) &&
      truth(op("le", [middle_11, int(40L)]))
    },
    "january_transport_validate_frame guard 12",
  )
  ensure(
    truth(
      op("gt", [
        invoke(built("int"), [get(v_row, txt("telemetry_source_ns"))]),
        int(0L),
      ]),
    ),
    "january_transport_validate_frame guard 13",
  )
  ensure(
    truth(
      op("eq", [
        get(v_row, txt("sequence")),
        if truth(v_previous) {
          op("add", [get(v_previous, txt("sequence")), int(1L)])
        } else {
          int(0L)
        },
      ]),
    ),
    "january_transport_validate_frame guard 14",
  )
  let cursor_12 = iterator(invoke(built("enumerate"), [v_motors]))
  while step(cursor_12) is Some(element_13) {
    let unpacked_14 = unpack(element_13, 2)
    v_i = get(unpacked_14, int(0L))
    v_m = get(unpacked_14, int(1L))
    ensure(
      truth(
        invoke(built("all"), [
          {
            let collection_15 = sequence([])
            let cursor_17 = iterator(
              tuple([txt("pos"), txt("vel"), txt("tau"), txt("kp"), txt("kd")]),
            )
            while step(cursor_17) is Some(item_16) {
              let v_k = item_16
              ignore(
                call(collection_15, "append", [
                  call(dependency("math"), "isfinite", [get(v_m, v_k)]),
                ]),
              )
            }
            collection_15
          },
        ]),
      ),
      "january_transport_validate_frame guard 15",
    )
    ensure(
      truth(op("eq", [get(v_m, txt("vel")), int(0L)])),
      "january_transport_validate_frame guard 16",
    )
    if (
        same(v_position_validator, obj_none()) &&
        same(v_actor_hold_validator, obj_none())
      ) ||
      !truth(op("contains", [shadow_effort_validation_legs(), v_i])) {
      ensure(
        truth(op("eq", [get(v_m, txt("tau")), int(0L)])),
        "january_transport_validate_frame guard 17",
      )
    }
    ensure(
      truth(
        op("eq", [
          get(v_m, txt("kp")),
          if truth(op("eq", [v_i, int(23L)])) {
            int(0L)
          } else {
            int(50L)
          },
        ]),
      ),
      "january_transport_validate_frame guard 18",
    )
    ensure(
      truth(
        op("eq", [
          get(v_m, txt("kd")),
          if truth(
              op("contains", [
                tuple([int(9L), int(10L), int(20L), int(21L)]),
                v_i,
              ]),
            ) {
            int(1L)
          } else {
            int(5L)
          },
        ]),
      ),
      "january_transport_validate_frame guard 19",
    )
    v_movable = if truth(v_dual) {
      tuple([int(3L), int(14L)])
    } else {
      tuple([int(3L)])
    }
    if truth(v_baseline) &&
      (
        !truth(op("contains", [v_movable, v_i])) ||
        truth(op("eq", [v_stage, txt("hold")]))
      ) {
      if (
          !same(v_position_validator, obj_none()) ||
          !same(v_actor_hold_validator, obj_none())
        ) &&
        truth(op("contains", [shadow_effort_validation_legs(), v_i])) {
        ensure(
          truth(
            invoke(built("all"), [
              {
                let collection_18 = sequence([])
                let cursor_20 = iterator(
                  tuple([
                    txt("motor_id"),
                    txt("pos"),
                    txt("vel"),
                    txt("kp"),
                    txt("kd"),
                  ]),
                )
                while step(cursor_20) is Some(item_19) {
                  let v_k = item_19
                  ignore(
                    call(collection_18, "append", [
                      flag(
                        truth(
                          op("eq", [
                            get(v_m, v_k),
                            get(get(v_baseline, v_i), v_k),
                          ]),
                        ),
                      ),
                    ]),
                  )
                }
                collection_18
              },
            ]),
          ),
          "january_transport_validate_frame guard 20",
        )
      } else {
        ensure(
          truth(op("eq", [v_m, get(v_baseline, v_i)])),
          "january_transport_validate_frame guard 21",
        )
      }
    }
  }
  ensure(
    truth(op("eq", [get(get(v_motors, int(23L)), txt("pos")), int(0L)])) &&
    ({
      let lower_21 = op("neg", [real(2.44)])
      let middle_22 = get(get(v_motors, int(3L)), txt("pos"))
      truth(op("le", [lower_21, middle_22])) &&
      truth(op("le", [middle_22, int(0L)]))
    }),
    "january_transport_validate_frame guard 22",
  )
  ignore(
    january_transport_validate_current_pose_profile(
      call(v_row, "get", [txt("current_pose_commissioning")]),
      v_motors,
      v_stage,
    ),
  )
  if truth(v_previous) {
    ensure(
      truth(
        op("eq", [
          call(v_row, "get", [txt("current_pose_commissioning")]),
          call(v_previous, "get", [txt("current_pose_commissioning")]),
        ]),
      ),
      "commissioning profile changed",
    )
  }
  if !same(v_position_validator, obj_none()) {
    ensure(
      !same(call(v_row, "get", [txt("current_pose_commissioning")]), obj_none()),
      "january_transport_validate_frame guard 23",
    )
    ignore(call(v_position_validator, "observe", [v_row]))
  }
  if truth(v_dual) {
    ensure(
      truth(
        invoke(built("all"), [
          {
            let collection_23 = sequence([])
            let cursor_25 = iterator(tuple([int(3L), int(14L)]))
            while step(cursor_25) is Some(item_24) {
              let v_slot = item_24
              ignore(
                call(collection_23, "append", [
                  flag(
                    {
                      let lower_26 = op("neg", [
                        call(dependency("math"), "radians", [int(130L)]),
                      ])
                      let middle_27 = get(get(v_motors, v_slot), txt("pos"))
                      truth(op("le", [lower_26, middle_27])) &&
                      truth(op("le", [middle_27, int(0L)]))
                    },
                  ),
                ]),
              )
            }
            collection_23
          },
        ]),
      ),
      "january_transport_validate_frame guard 24",
    )
  }
  if truth(op("eq", [v_stage, txt("actor-elbows")])) {
    ensure(
      !same(v_actor_validator, obj_none()),
      "actor deployment profile required",
    )
    ignore(
      call(v_actor_validator, "validate", [
        v_row,
        {
          let candidate_28 = v_baseline
          if !truth(candidate_28) {
            v_motors
          } else {
            candidate_28
          }
        },
        v_previous,
      ]),
    )
  } else if truth(op("eq", [v_stage, txt("typing-elbows")])) {
    v_frame = get(v_row, txt("reference_frame"))
    ensure(
      truth(invoke(built("isinstance"), [v_frame, built("int")])) &&
      ({
        let lower_29 = op("neg", [int(1L)])
        let middle_30 = v_frame
        truth(op("le", [lower_29, middle_30])) &&
        truth(op("le", [middle_30, int(6100L)]))
      }),
      "january_transport_validate_frame guard 25",
    )
    if same(v_baseline, obj_none()) {
      ensure(
        truth(op("eq", [v_frame, op("neg", [int(1L)])])),
        "january_transport_validate_frame guard 26",
      )
    } else {
      v_expected = january_transport_typing_targets(v_frame, v_baseline)
      ensure(
        truth(
          invoke(built("all"), [
            {
              let collection_31 = sequence([])
              let cursor_33 = iterator(
                invoke(built("zip"), [tuple([int(3L), int(14L)]), v_expected]),
              )
              while step(cursor_33) is Some(item_32) {
                let unpacked_34 = unpack(item_32, 2)
                let v_slot = get(unpacked_34, int(0L))
                let v_target = get(unpacked_34, int(1L))
                ignore(
                  call(collection_31, "append", [
                    flag(
                      truth(
                        op("lt", [
                          invoke(built("abs"), [
                            op("sub", [
                              get(get(v_motors, v_slot), txt("pos")),
                              v_target,
                            ]),
                          ]),
                          real(1.0e-09),
                        ]),
                      ),
                    ),
                  ]),
                )
              }
              collection_31
            },
          ]),
        ),
        "january_transport_validate_frame guard 27",
      )
    }
    if truth(v_previous) {
      ensure(
        {
          let lower_35 = int(0L)
          let middle_36 = op("sub", [
            v_frame,
            get(v_previous, txt("reference_frame")),
          ])
          truth(op("le", [lower_35, middle_36])) &&
          truth(op("le", [middle_36, int(1L)]))
        },
        "january_transport_validate_frame guard 28",
      )
    }
  } else if truth(op("eq", [v_stage, txt("raised-drums")])) {
    v_frame = get(v_row, txt("reference_frame"))
    ensure(
      truth(invoke(built("isinstance"), [v_frame, built("int")])) &&
      ({
        let lower_37 = op("neg", [int(1L)])
        let middle_38 = v_frame
        truth(op("le", [lower_37, middle_38])) &&
        truth(op("le", [middle_38, int(8550L)]))
      }),
      "january_transport_validate_frame guard 29",
    )
    if same(v_baseline, obj_none()) {
      ensure(
        truth(op("eq", [v_frame, op("neg", [int(1L)])])),
        "january_transport_validate_frame guard 30",
      )
    } else {
      v_expected = january_transport_raised_targets(v_frame, v_baseline)
      ensure(
        truth(
          invoke(built("all"), [
            {
              let collection_39 = sequence([])
              let cursor_41 = iterator(
                invoke(built("zip"), [tuple([int(3L), int(14L)]), v_expected]),
              )
              while step(cursor_41) is Some(item_40) {
                let unpacked_42 = unpack(item_40, 2)
                let v_slot = get(unpacked_42, int(0L))
                let v_target = get(unpacked_42, int(1L))
                ignore(
                  call(collection_39, "append", [
                    flag(
                      truth(
                        op("lt", [
                          invoke(built("abs"), [
                            op("sub", [
                              get(get(v_motors, v_slot), txt("pos")),
                              v_target,
                            ]),
                          ]),
                          real(1.0e-09),
                        ]),
                      ),
                    ),
                  ]),
                )
              }
              collection_39
            },
          ]),
        ),
        "january_transport_validate_frame guard 31",
      )
    }
    if truth(v_previous) {
      ensure(
        {
          let lower_43 = int(0L)
          let middle_44 = op("sub", [
            v_frame,
            get(v_previous, txt("reference_frame")),
          ])
          truth(op("le", [lower_43, middle_44])) &&
          truth(op("le", [middle_44, int(1L)]))
        },
        "january_transport_validate_frame guard 32",
      )
    }
  } else if truth(v_baseline) {
    v_peak = if truth(op("eq", [v_stage, txt("drums")])) {
      int(10L)
    } else if truth(op("eq", [v_stage, txt("elbow90")])) {
      int(90L)
    } else {
      int(5L)
    }
    let cursor_45 = iterator(
      if truth(op("eq", [v_stage, txt("drums")])) {
        tuple([int(3L), int(14L)])
      } else {
        tuple([int(3L)])
      },
    )
    while step(cursor_45) is Some(element_46) {
      v_slot = element_46
      ensure(
        {
          let lower_47 = op("sub", [
            op("neg", [call(dependency("math"), "radians", [v_peak])]),
            real(1.0e-10),
          ])
          let middle_48 = op("sub", [
            get(get(v_motors, v_slot), txt("pos")),
            get(get(v_baseline, v_slot), txt("pos")),
          ])
          truth(op("le", [lower_47, middle_48])) &&
          truth(op("le", [middle_48, real(1.0e-10)]))
        },
        "january_transport_validate_frame guard 33",
      )
      if truth(op("eq", [v_stage, txt("drums")])) {
        ensure(
          {
            let lower_49 = op("neg", [
              call(dependency("math"), "radians", [int(130L)]),
            ])
            let middle_50 = get(get(v_motors, v_slot), txt("pos"))
            truth(op("le", [lower_49, middle_50])) &&
            truth(op("le", [middle_50, int(0L)]))
          },
          "january_transport_validate_frame guard 34",
        )
      }
    }
    if truth(op("eq", [v_stage, txt("drums")])) {
      ensure(
        truth(
          op("lt", [
            invoke(built("abs"), [
              op("mul", [
                op("sub", [
                  get(get(v_motors, int(3L)), txt("pos")),
                  get(get(v_baseline, int(3L)), txt("pos")),
                ]),
                op("sub", [
                  get(get(v_motors, int(14L)), txt("pos")),
                  get(get(v_baseline, int(14L)), txt("pos")),
                ]),
              ]),
            ]),
            real(1.0e-12),
          ]),
        ),
        "january_transport_validate_frame guard 35",
      )
    }
  }
  if truth(v_previous) {
    ensure(
      truth(
        op("gt", [
          invoke(built("int"), [get(v_row, txt("telemetry_source_ns"))]),
          invoke(built("int"), [get(v_previous, txt("telemetry_source_ns"))]),
        ]),
      ),
      "january_transport_validate_frame guard 36",
    )
    ensure(
      truth(
        op("gt", [
          invoke(built("int"), [get(v_row, txt("receipt_ms"))]),
          invoke(built("int"), [get(v_previous, txt("receipt_ms"))]),
        ]),
      ),
      "january_transport_validate_frame guard 37",
    )
    if truth(op("eq", [v_stage, txt("actor-elbows")])) {
      return v_motors
    }
    v_peak = if truth(op("eq", [v_stage, txt("raised-drums")])) {
      int(30L)
    } else if truth(op("eq", [v_stage, txt("drums")])) {
      int(10L)
    } else if truth(op("eq", [v_stage, txt("elbow90")])) {
      int(90L)
    } else {
      int(5L)
    }
    v_duration_s = if truth(op("eq", [v_stage, txt("raised-drums")])) {
      int(16L)
    } else if truth(op("eq", [v_stage, txt("drums")])) {
      int(12L)
    } else if truth(op("eq", [v_stage, txt("elbow90")])) {
      int(180L)
    } else {
      int(15L)
    }
    v_max_step = if truth(op("eq", [v_stage, txt("typing-elbows")])) {
      op("mul", [
        op("truediv", [
          op("mul", [
            invoke(built("max"), [
              invoke(built("abs"), [
                op("add", [
                  get(get(v_baseline, int(3L)), txt("pos")),
                  real(1.4477981791899937),
                ]),
              ]),
              invoke(built("abs"), [
                op("add", [
                  get(get(v_baseline, int(14L)), txt("pos")),
                  real(0.5434064639344343),
                ]),
              ]),
            ]),
            real(1.875),
          ]),
          int(60L),
        ]),
        real(0.02),
      ])
    } else {
      op("mul", [
        op("truediv", [
          op("mul", [
            call(dependency("math"), "radians", [v_peak]),
            attr(dependency("math"), "pi"),
          ]),
          v_duration_s,
        ]),
        real(0.02),
      ])
    }
    let cursor_51 = iterator(
      if truth(v_dual) {
        tuple([int(3L), int(14L)])
      } else {
        tuple([int(3L)])
      },
    )
    while step(cursor_51) is Some(element_52) {
      v_slot = element_52
      ensure(
        truth(
          op("le", [
            invoke(built("abs"), [
              op("sub", [
                get(get(v_motors, v_slot), txt("pos")),
                get(get(get(v_previous, txt("motors")), v_slot), txt("pos")),
              ]),
            ]),
            op("add", [v_max_step, real(1.0e-10)]),
          ]),
        ),
        "january_transport_validate_frame guard 38",
      )
    }
  }
  return v_motors
}

///|
fn january_transport_command_timestamp_ns(
  v_row : V,
  v_host_now_ns : V,
  v_domain : V,
  v_previous_ns : V,
) -> V raise {
  let mut v_age_ns = obj_none()
  let mut v_stamp = obj_none()
  v_age_ns = op("sub", [
    v_host_now_ns,
    op("mul", [
      invoke(built("int"), [get(v_row, txt("telemetry_receipt_ms"))]),
      int(1000000L),
    ]),
  ])
  ensure(
    {
      let lower_1 = int(0L)
      let middle_2 = v_age_ns
      truth(op("le", [lower_1, middle_2])) &&
      truth(op("le", [middle_2, int(40000000L)]))
    },
    "source telemetry expired",
  )
  if truth(op("eq", [call(v_row, "get", [txt("stage")]), txt("actor-elbows")])) {
    ensure(
      {
        let lower_3 = int(0L)
        let middle_4 = op("sub", [
          v_host_now_ns,
          op("mul", [
            invoke(built("int"), [
              get(get(v_row, txt("inference")), txt("inferred_at_ms")),
            ]),
            int(1000000L),
          ]),
        ])
        truth(op("le", [lower_3, middle_4])) &&
        truth(op("le", [middle_4, int(40000000L)]))
      },
      "actor inference expired",
    )
    ensure(
      {
        let lower_5 = int(0L)
        let middle_6 = op("sub", [
          v_host_now_ns,
          op("mul", [
            invoke(built("int"), [
              get(get(v_row, txt("inference")), txt("input_receipt_ms")),
            ]),
            int(1000000L),
          ]),
        ])
        truth(op("le", [lower_5, middle_6])) &&
        truth(op("le", [middle_6, int(40000000L)]))
      },
      "actor input expired",
    )
  }
  v_stamp = if truth(op("eq", [v_domain, txt("host")])) {
    v_host_now_ns
  } else {
    op("add", [
      invoke(built("int"), [get(v_row, txt("telemetry_source_ns"))]),
      v_age_ns,
    ])
  }
  ensure(
    same(v_previous_ns, obj_none()) || truth(op("gt", [v_stamp, v_previous_ns])),
    "command source clock reversed",
  )
  return v_stamp
}

///|
fn january_transport_main() -> V raise {
  let mut v_ap = obj_none()
  let mut v_args = obj_none()
  let mut v_actor_validator = obj_none()
  let mut v_position_validator = obj_none()
  let mut v_position_profile = obj_none()
  let mut v_supported_validator = obj_none()
  let mut v_supported_profile = obj_none()
  let mut v_handback_profile = obj_none()
  let mut v_actor_hold_validator = obj_none()
  let mut v_actor_hold_profile = obj_none()
  let mut v_path = obj_none()
  let mut v_interfaces = obj_none()
  let mut v_s = obj_none()
  let mut v_reply = obj_none()
  let mut v_previous = obj_none()
  let mut v_participant = obj_none()
  let mut v_status_discovered = obj_none()
  let mut v_discovery = obj_none()
  let mut v_end = obj_none()
  let mut v_ep = obj_none()
  let mut v_motor_topic = obj_none()
  let mut v_mode_topic = obj_none()
  let mut v_motor = obj_none()
  let mut v_mode = obj_none()
  let mut v_modes = obj_none()
  let mut v_count = obj_none()
  let mut v_active = obj_none()
  let mut v_latest = obj_none()
  let mut v_baseline = obj_none()
  let mut v_first_send = obj_none()
  let mut v_last_send = obj_none()
  let mut v_last_command_timestamp = obj_none()
  let mut v_result = obj_none()
  let mut v_deadline = obj_none()
  let mut v_writer = obj_none()
  let mut v_handles = obj_none()
  let mut v_endpoint = obj_none()
  let mut v_buffer = obj_none()
  let mut v_last_update = obj_none()
  let mut v_due = obj_none()
  let mut v_startup_deadline = obj_none()
  let mut v_ready = obj_none()
  let mut _discard = obj_none()
  let mut v_chunk = obj_none()
  let mut v_line = obj_none()
  let mut v_row = obj_none()
  let mut v_motors = obj_none()
  let mut v_now = obj_none()
  let mut v_stamp_ns = obj_none()
  let mut v_receipt = obj_none()
  v_ap = call(
    dependency("argparse"),
    "ArgumentParser",
    [],
    kw=fields([
      (
        "description",
        txt(
          "Bounded January E1 motor transport. Planner commands arrive on stdin.",
        ),
      ),
    ]),
  )
  ignore(
    call(
      v_ap,
      "add_argument",
      [txt("--stage")],
      kw=fields([
        ("required", flag(true)),
        (
          "choices",
          tuple([
            txt("hold"),
            txt("elbow"),
            txt("elbow90"),
            txt("drums"),
            txt("raised-drums"),
            txt("typing-elbows"),
            txt("actor-elbows"),
            txt("supported-elbow"),
          ]),
        ),
      ]),
    ),
  )
  ignore(call(v_ap, "add_argument", [txt("--supported-elbow-profile")]))
  ignore(call(v_ap, "add_argument", [txt("--supported-elbow-shadow-audit")]))
  ignore(call(v_ap, "add_argument", [txt("--actor-profile")]))
  ignore(call(v_ap, "add_argument", [txt("--actor-hold-profile")]))
  ignore(call(v_ap, "add_argument", [txt("--actor-hold-shadow-audit")]))
  ignore(call(v_ap, "add_argument", [txt("--position-hold-trial")]))
  ignore(call(v_ap, "add_argument", [txt("--position-hold-shadow-audit")]))
  ignore(
    call(
      v_ap,
      "add_argument",
      [txt("--live")],
      kw=fields([("action", txt("store_true"))]),
    ),
  )
  ignore(
    call(
      v_ap,
      "add_argument",
      [txt("--execute")],
      kw=fields([("action", txt("store_true"))]),
    ),
  )
  ignore(
    call(
      v_ap,
      "add_argument",
      [txt("--peer-prefix")],
      kw=fields([("default", txt(""))]),
    ),
  )
  ignore(call(v_ap, "add_argument", [txt("--handback-from")]))
  ignore(
    call(
      v_ap,
      "add_argument",
      [txt("--timestamp-domain")],
      kw=fields([
        ("choices", tuple([txt("host"), txt("robot")])),
        ("default", txt("host")),
      ]),
    ),
  )
  ignore(
    call(
      v_ap,
      "add_argument",
      [txt("--ready")],
      kw=fields([("required", flag(true))]),
    ),
  )
  ignore(
    call(
      v_ap,
      "add_argument",
      [txt("--receipt")],
      kw=fields([("required", flag(true))]),
    ),
  )
  v_args = call(v_ap, "parse_args", [])
  v_actor_validator = obj_none()
  v_position_validator = obj_none()
  v_position_profile = obj_none()
  v_supported_validator = obj_none()
  v_supported_profile = obj_none()
  if truth(op("eq", [attr(v_args, "stage"), txt("supported-elbow")])) {
    ensure(
      truth(attr(v_args, "supported_elbow_profile")) &&
      truth(attr(v_args, "supported_elbow_shadow_audit")),
      "january_transport_main guard 1",
    )
    let (profile, sdk_stance) = supported_elbow_validation_load_profile(
      call(dependency("pathlib"), "Path", [
        attr(v_args, "supported_elbow_profile"),
      ]),
      call(dependency("pathlib"), "Path", [
        attr(v_args, "supported_elbow_shadow_audit"),
      ]),
    )
    v_supported_profile = profile
    v_supported_validator = supported_elbow_validation_supported_elbow_validator_new(
      v_supported_profile,
      flag(false),
    )
    assign(v_supported_validator, "sdk_stance", flag(sdk_stance))
  } else {
    ensure(
      same(attr(v_args, "supported_elbow_profile"), obj_none()) &&
      same(attr(v_args, "supported_elbow_shadow_audit"), obj_none()),
      "january_transport_main guard 2",
    )
  }
  if truth(attr(v_args, "position_hold_trial")) {
    ensure(
      truth(op("eq", [attr(v_args, "stage"), txt("hold")])) &&
      truth(attr(v_args, "position_hold_shadow_audit")),
      "january_transport_main guard 3",
    )
    v_position_profile = shadow_effort_validation_load_position_trial(
      call(dependency("pathlib"), "Path", [attr(v_args, "position_hold_trial")]),
      call(dependency("pathlib"), "Path", [
        attr(v_args, "position_hold_shadow_audit"),
      ]),
    )
    v_position_validator = shadow_effort_validation_position_hold_audit_new(
      v_position_profile,
    )
  } else {
    ensure(
      same(attr(v_args, "position_hold_shadow_audit"), obj_none()),
      "january_transport_main guard 4",
    )
  }
  v_handback_profile = obj_none()
  v_actor_hold_validator = obj_none()
  v_actor_hold_profile = obj_none()
  if truth(op("eq", [attr(v_args, "stage"), txt("actor-elbows")])) {
    ensure(truth(attr(v_args, "actor_profile")), "actor profile required")
    v_actor_validator = actor_validation_actor_validator_new(
      call(dependency("json"), "loads", [
        call(
          call(dependency("pathlib"), "Path", [attr(v_args, "actor_profile")]),
          "read_text",
          [],
        ),
      ]),
    )
  }
  if truth(attr(v_args, "actor_hold_profile")) {
    ensure(
      truth(op("eq", [attr(v_args, "stage"), txt("actor-elbows")])),
      "january_transport_main guard 5",
    )
    v_actor_hold_profile = call(dependency("json"), "loads", [
      call(
        call(dependency("pathlib"), "Path", [attr(v_args, "actor_hold_profile")]),
        "read_text",
        [],
      ),
    ])
    v_actor_hold_validator = actor_hold_validation_actor_hold_validator_new(
      v_actor_hold_profile,
      attr(v_args, "live"),
    )
  } else {
    ensure(
      same(attr(v_args, "actor_hold_shadow_audit"), obj_none()),
      "january_transport_main guard 6",
    )
  }
  let cursor_1 = iterator(
    tuple([attr(v_args, "ready"), attr(v_args, "receipt")]),
  )
  while step(cursor_1) is Some(element_2) {
    v_path = element_2
    ensure(
      !truth(call(call(dependency("pathlib"), "Path", [v_path]), "exists", [])),
      "output exists",
    )
  }
  v_interfaces = {
    let collection_3 = sequence([])
    let cursor_5 = iterator(
      call(
        call(
          call(dependency("pathlib"), "Path", [txt("/proc/net/dev")]),
          "read_text",
          [],
        ),
        "splitlines",
        [],
      ),
    )
    while step(cursor_5) is Some(item_4) {
      let v_x = item_4
      if truth(op("contains", [v_x, txt(":")])) {
        ignore(
          call(collection_3, "append", [
            call(get(call(v_x, "split", [txt(":")]), int(0L)), "strip", []),
          ]),
        )
      }
    }
    collection_3
  }
  if truth(attr(v_args, "live")) {
    ensure(
      truth(attr(v_args, "execute")) &&
      truth(
        op("eq", [invoke(built("len"), [attr(v_args, "peer_prefix")]), int(24L)]),
      ),
      "january_transport_main guard 7",
    )
    under(
      call(dependency("socket"), "socket", [
        attr(dependency("socket"), "AF_INET"),
        attr(dependency("socket"), "SOCK_DGRAM"),
      ]),
      context_value => {
        v_s = context_value
        v_reply = call(dependency("fcntl"), "ioctl", [
          call(v_s, "fileno", []),
          int(35093L),
          call(dependency("struct"), "pack", [
            txt("256s"),
            raw(b"\x65\x6e\x6f\x31"),
          ]),
        ])
        ensure(
          truth(
            op("eq", [
              call(dependency("socket"), "inet_ntoa", [
                get(v_reply, slice(int(20L), int(24L), obj_none())),
              ]),
              txt("192.168.55.101"),
            ]),
          ),
          "january_transport_main guard 8",
        )
      },
    )
    if truth(attr(v_args, "actor_hold_profile")) {
      ensure(
        truth(op("eq", [attr(v_args, "stage"), txt("actor-elbows")])) &&
        truth(attr(v_args, "actor_hold_shadow_audit")) &&
        truth(attr(v_args, "handback_from")),
        "january_transport_main guard 9",
      )
      let unpacked_6 = unpack(
        actor_hold_validation_load_actor_hold(
          call(dependency("pathlib"), "Path", [
            attr(v_args, "actor_hold_profile"),
          ]),
          call(dependency("pathlib"), "Path", [
            attr(v_args, "actor_hold_shadow_audit"),
          ]),
          call(dependency("pathlib"), "Path", [attr(v_args, "actor_profile")]),
          call(dependency("pathlib"), "Path", [attr(v_args, "handback_from")]),
          attr(v_args, "peer_prefix"),
        ),
        2,
      )
      v_actor_hold_profile = get(unpacked_6, int(0L))
      v_handback_profile = get(unpacked_6, int(1L))
      v_actor_hold_validator = actor_hold_validation_actor_hold_validator_new(
        v_actor_hold_profile,
        flag(true),
      )
    } else if truth(
        op("contains", [
          tuple([txt("elbow"), txt("typing-elbows"), txt("actor-elbows")]),
          attr(v_args, "stage"),
        ]),
      ) {
      ensure(
        truth(attr(v_args, "handback_from")),
        "verified hold receipt required",
      )
      v_previous = call(dependency("json"), "loads", [
        call(
          call(dependency("pathlib"), "Path", [attr(v_args, "handback_from")]),
          "read_text",
          [],
        ),
      ])
      ensure(
        truth(op("eq", [get(v_previous, txt("stage")), txt("hold")])) &&
        truth(op("eq", [get(v_previous, txt("result")), txt("stage complete")])),
        "january_transport_main guard 10",
      )
      ensure(
        same(get(v_previous, txt("live")), flag(true)) &&
        same(get(v_previous, txt("participant_deleted")), flag(true)),
        "january_transport_main guard 11",
      )
      ensure(
        truth(
          op("eq", [
            get(v_previous, txt("peer_prefix")),
            attr(v_args, "peer_prefix"),
          ]),
        ),
        "january_transport_main guard 12",
      )
      ensure(
        same(
          call(v_previous, "get", [txt("operator_confirmed_factory_control")]),
          flag(true),
        ),
        "january_transport_main guard 13",
      )
      ensure(
        same(
          call(v_previous, "get", [txt("hold_session_verified")]),
          flag(true),
        ),
        "january_transport_main guard 14",
      )
      ensure(
        same(call(v_previous, "get", [txt("position_hold_trial")]), obj_none()),
        "position-feedback hold trial does not commission actor takeover",
      )
      ensure(
        {
          let lower_7 = int(0L)
          let middle_8 = op("sub", [
            call(dependency("time"), "time", []),
            get(v_previous, txt("finished_epoch")),
          ])
          truth(op("le", [lower_7, middle_8])) &&
          truth(op("le", [middle_8, int(600L)]))
        },
        "january_transport_main guard 15",
      )
      v_handback_profile = call(v_previous, "get", [
        txt("current_pose_commissioning"),
      ])
    }
  } else {
    ensure(
      truth(op("eq", [v_interfaces, sequence([txt("lo")])])),
      "offline run requires isolated loopback",
    )
  }
  ensure(
    truth(
      op("eq", [
        call(
          call(
            call(attr(idl_motor_cmd_array(), "__idl__"), "get_type_id", []),
            "serialize",
            [],
          ),
          "hex",
          [],
        ),
        txt("00070000f2f315417f2fd893ffc1e75f2c4f08"),
      ]),
    ),
    "january_transport_main guard 16",
  )
  ensure(
    truth(
      op("eq", [
        call(
          call(
            call(attr(idl_set_mode(), "__idl__"), "get_type_id", []),
            "serialize",
            [],
          ),
          "hex",
          [],
        ),
        txt("00070000f2cc773776cccd5cf6f3ba76cf79c6"),
      ]),
    ),
    "january_transport_main guard 17",
  )
  v_participant = invoke(
    attr(dependency("cyclonedds.domain"), "DomainParticipant"),
    [int(0L)],
  )
  v_status_discovered = flag(false)
  if truth(attr(v_args, "live")) {
    v_discovery = invoke(
      attr(dependency("cyclonedds.builtin"), "BuiltinDataReader"),
      [
        v_participant,
        attr(dependency("cyclonedds.builtin"), "BuiltinTopicDcpsPublication"),
      ],
    )
    v_end = op("add", [call(dependency("time"), "monotonic", []), int(8L)])
    while !truth(v_status_discovered) &&
          truth(op("lt", [call(dependency("time"), "monotonic", []), v_end])) {
      let cursor_9 = iterator(call(v_discovery, "take", [int(64L)]))
      while step(cursor_9) is Some(element_10) {
        v_ep = element_10
        if truth(attr(attr(v_ep, "sample_info"), "valid_data")) &&
          truth(
            op("contains", [
              tuple([txt("Motor_Cmd_Topic"), txt("Control_Mode_Topic")]),
              attr(v_ep, "topic_name"),
            ]),
          ) {
          raise @bridge.Dependency(
            invoke(built("RuntimeError"), [
              txt("another command publisher is present"),
            ]),
          )
        }
        if truth(attr(attr(v_ep, "sample_info"), "valid_data")) &&
          truth(op("eq", [attr(v_ep, "topic_name"), txt("Robot_Status_Topic")])) &&
          truth(
            op("eq", [
              get(
                attr(attr(v_ep, "key"), "hex"),
                slice(obj_none(), int(24L), obj_none()),
              ),
              attr(v_args, "peer_prefix"),
            ]),
          ) {
          ignore(
            invoke(
              attr(dependency("cyclonedds.dynamic"), "get_types_for_typeid"),
              [
                v_participant,
                attr(v_ep, "type_id"),
                invoke(
                  attr(dependency("cyclonedds.util"), "duration"),
                  [],
                  kw=fields([("seconds", int(3L))]),
                ),
              ],
            ),
          )
          v_status_discovered = flag(true)
          break
        }
      }
      ignore(call(dependency("time"), "sleep", [real(0.01)]))
    }
    ensure(truth(v_status_discovered), "fresh E1 status writer missing")
  }
  v_motor_topic = invoke(attr(dependency("cyclonedds.topic"), "Topic"), [
    v_participant,
    txt("Motor_Cmd_Topic"),
    idl_motor_cmd_array(),
  ])
  v_mode_topic = invoke(attr(dependency("cyclonedds.topic"), "Topic"), [
    v_participant,
    txt("Control_Mode_Topic"),
    idl_set_mode(),
  ])
  v_motor = invoke(
    attr(dependency("cyclonedds.pub"), "DataWriter"),
    [v_participant, v_motor_topic],
    kw=fields([
      (
        "qos",
        invoke(attr(dependency("cyclonedds.qos"), "Qos"), [
          call(
            attr(attr(dependency("cyclonedds.qos"), "Policy"), "Reliability"),
            "Reliable",
            [],
            kw=fields([("max_blocking_time", int(10000000L))]),
          ),
          attr(
            attr(attr(dependency("cyclonedds.qos"), "Policy"), "Durability"),
            "Volatile",
          ),
          call(
            attr(attr(dependency("cyclonedds.qos"), "Policy"), "History"),
            "KeepLast",
            [int(1L)],
          ),
          call(
            attr(attr(dependency("cyclonedds.qos"), "Policy"), "Liveliness"),
            "Automatic",
            [],
            kw=fields([("lease_duration", int(500000000L))]),
          ),
          call(
            attr(dependency("cyclonedds.qos"), "Policy"),
            "Deadline",
            [],
            kw=fields([("deadline", int(2000000L))]),
          ),
        ]),
      ),
    ]),
  )
  v_mode = invoke(
    attr(dependency("cyclonedds.pub"), "DataWriter"),
    [v_participant, v_mode_topic],
    kw=fields([
      (
        "qos",
        invoke(attr(dependency("cyclonedds.qos"), "Qos"), [
          call(
            attr(attr(dependency("cyclonedds.qos"), "Policy"), "Reliability"),
            "Reliable",
            [],
            kw=fields([("max_blocking_time", int(10000000L))]),
          ),
          attr(
            attr(attr(dependency("cyclonedds.qos"), "Policy"), "Durability"),
            "TransientLocal",
          ),
          call(
            attr(attr(dependency("cyclonedds.qos"), "Policy"), "History"),
            "KeepLast",
            [int(1L)],
          ),
        ]),
      ),
    ]),
  )
  v_modes = int(0L)
  v_count = int(0L)
  v_active = obj_none()
  v_latest = obj_none()
  v_baseline = obj_none()
  v_first_send = obj_none()
  v_last_send = obj_none()
  v_last_command_timestamp = obj_none()
  v_result = txt("startup failed")
  let v_interrupted = callback((_, _) => {
    raise @bridge.Dependency(
      invoke(built("RuntimeError"), [
        txt("operator or supervisor stopped the session"),
      ]),
    )
  })
  ignore(
    call(dependency("signal"), "signal", [
      attr(dependency("signal"), "SIGTERM"),
      v_interrupted,
    ]),
  )
  ignore(
    call(dependency("signal"), "signal", [
      attr(dependency("signal"), "SIGINT"),
      v_interrupted,
    ]),
  )
  protect(
    () => {
      try {
        v_deadline = op("add", [
          call(dependency("time"), "monotonic", []),
          int(5L),
        ])
        while truth(
                op("lt", [call(dependency("time"), "monotonic", []), v_deadline]),
              ) {
          if truth(call(v_motor, "get_matched_subscriptions", [])) &&
            truth(call(v_mode, "get_matched_subscriptions", [])) {
            break
          }
          ignore(call(dependency("time"), "sleep", [real(0.01)]))
        }
        let cursor_11 = iterator(tuple([v_motor, v_mode]))
        while step(cursor_11) is Some(element_12) {
          v_writer = element_12
          v_handles = call(v_writer, "get_matched_subscriptions", [])
          ensure(
            truth(op("eq", [invoke(built("len"), [v_handles]), int(1L)])),
            "exactly one matching reader required",
          )
          v_endpoint = call(v_writer, "get_matched_subscription_data", [
            get(v_handles, int(0L)),
          ])
          if truth(attr(v_args, "live")) {
            ensure(
              truth(
                op("eq", [
                  get(
                    attr(attr(v_endpoint, "key"), "hex"),
                    slice(obj_none(), int(24L), obj_none()),
                  ),
                  attr(v_args, "peer_prefix"),
                ]),
              ),
              "unexpected robot reader",
            )
          }
        }
        ignore(
          call(
            call(dependency("pathlib"), "Path", [attr(v_args, "ready")]),
            "write_text",
            [
              op("add", [
                call(dependency("json"), "dumps", [
                  dict([
                    (txt("matched"), flag(true)),
                    (txt("mode_requests_sent"), int(0L)),
                    (
                      txt("command_owner_prefix"),
                      get(
                        attr(call(v_participant, "get_guid", []), "hex"),
                        slice(obj_none(), int(24L), obj_none()),
                      ),
                    ),
                    (txt("created_epoch"), call(dependency("time"), "time", [])),
                  ]),
                ]),
                txt("\n"),
              ]),
            ],
          ),
        )
        ignore(
          call(dependency("os"), "set_blocking", [
            call(attr(dependency("sys"), "stdin"), "fileno", []),
            flag(false),
          ]),
        )
        v_buffer = raw(b"")
        v_last_update = obj_none()
        v_due = call(dependency("time"), "monotonic", [])
        v_startup_deadline = op("add", [v_due, int(12L)])
        while true {
          if truth(attr(v_args, "live")) {
            let cursor_13 = iterator(call(v_discovery, "take", [int(128L)]))
            while step(cursor_13) is Some(element_14) {
              v_ep = element_14
              if truth(attr(attr(v_ep, "sample_info"), "valid_data")) &&
                truth(
                  op("contains", [
                    tuple([txt("Motor_Cmd_Topic"), txt("Control_Mode_Topic")]),
                    attr(v_ep, "topic_name"),
                  ]),
                ) {
                ensure(
                  truth(
                    op("eq", [
                      get(
                        attr(attr(v_ep, "key"), "hex"),
                        slice(obj_none(), int(24L), obj_none()),
                      ),
                      get(
                        attr(call(v_participant, "get_guid", []), "hex"),
                        slice(obj_none(), int(24L), obj_none()),
                      ),
                    ]),
                  ),
                  "competing command publisher",
                )
              }
            }
          }
          let unpacked_15 = unpack(
            call(dependency("select"), "select", [
              sequence([attr(dependency("sys"), "stdin")]),
              sequence([]),
              sequence([]),
              invoke(built("max"), [
                int(0L),
                invoke(built("min"), [
                  real(0.002),
                  op("sub", [v_due, call(dependency("time"), "monotonic", [])]),
                ]),
              ]),
            ]),
            3,
          )
          v_ready = get(unpacked_15, int(0L))
          _discard = get(unpacked_15, int(1L))
          _discard = get(unpacked_15, int(2L))
          if truth(v_ready) {
            v_chunk = call(dependency("os"), "read", [
              call(attr(dependency("sys"), "stdin"), "fileno", []),
              int(65536L),
            ])
            if !truth(v_chunk) {
              raise @bridge.Dependency(
                invoke(built("RuntimeError"), [txt("planner pipe closed")]),
              )
            }
            v_buffer = op("iadd", [v_buffer, v_chunk])
            ensure(
              truth(op("lt", [invoke(built("len"), [v_buffer]), int(1048576L)])),
              "planner output overflow",
            )
            while truth(op("contains", [v_buffer, raw(b"\x0a")])) {
              let unpacked_16 = unpack(
                call(v_buffer, "split", [raw(b"\x0a"), int(1L)]),
                2,
              )
              v_line = get(unpacked_16, int(0L))
              v_buffer = get(unpacked_16, int(1L))
              v_row = call(dependency("json"), "loads", [v_line])
              if truth(op("eq", [get(v_row, txt("kind")), txt("stop")])) {
                v_result = get(v_row, txt("reason"))
                return ()
              }
              v_motors = january_transport_validate_frame(
                v_row,
                v_baseline,
                v_latest,
                attr(v_args, "stage"),
                v_actor_validator,
                v_position_validator,
                v_supported_validator,
                v_actor_hold_validator,
              )
              if truth(attr(v_args, "live")) &&
                truth(op("eq", [attr(v_args, "stage"), txt("actor-elbows")])) {
                ensure(
                  truth(
                    op("eq", [
                      call(v_row, "get", [txt("current_pose_commissioning")]),
                      v_handback_profile,
                    ]),
                  ),
                  "hold and actor commissioning profiles differ",
                )
              }
              if same(v_baseline, obj_none()) {
                v_baseline = v_motors
              }
              v_latest = v_row
              v_last_update = call(dependency("time"), "monotonic", [])
              v_active = invoke(idl_motor_cmd_array(), [
                {
                  let collection_17 = sequence([])
                  let cursor_19 = iterator(v_motors)
                  while step(cursor_19) is Some(item_18) {
                    let v_m = item_18
                    ignore(
                      call(collection_17, "append", [
                        invoke(idl_motor_cmd(), [], kw=v_m),
                      ]),
                    )
                  }
                  collection_17
                },
                invoke(idl_control_cmd(), [
                  sequence([real(0.0), real(0.0)]),
                  int(11L),
                ]),
                int(0L),
              ])
            }
          }
          v_now = call(dependency("time"), "monotonic", [])
          if same(v_active, obj_none()) {
            ensure(
              truth(op("lt", [v_now, v_startup_deadline])),
              "no fresh baseline",
            )
            v_due = op("add", [v_now, real(0.002)])
            continue
          }
          ensure(
            truth(op("le", [op("sub", [v_now, v_last_update]), real(0.04)])),
            "planner heartbeat expired",
          )
          ensure(
            {
              let lower_20 = int(0L)
              let middle_21 = op("sub", [
                op("floordiv", [
                  call(dependency("time"), "time_ns", []),
                  int(1000000L),
                ]),
                invoke(built("int"), [get(v_latest, txt("receipt_ms"))]),
              ])
              truth(op("le", [lower_20, middle_21])) &&
              truth(op("le", [middle_21, int(40L)]))
            },
            "telemetry expired",
          )
          ensure(
            {
              let lower_22 = int(0L)
              let middle_23 = op("sub", [
                op("floordiv", [
                  call(dependency("time"), "time_ns", []),
                  int(1000000L),
                ]),
                invoke(built("int"), [
                  get(v_latest, txt("telemetry_receipt_ms")),
                ]),
              ])
              truth(op("le", [lower_22, middle_23])) &&
              truth(op("le", [middle_23, int(40L)]))
            },
            "source telemetry expired",
          )
          if !same(v_first_send, obj_none()) {
            ensure(
              truth(
                op("le", [
                  op("sub", [v_now, v_first_send]),
                  if truth(v_supported_validator) {
                    real(19.0)
                  } else if truth(v_actor_validator) {
                    op("truediv", [
                      get(
                        attr(v_actor_validator, "profile"),
                        txt("maximum_total_ms"),
                      ),
                      int(1000L),
                    ])
                  } else if truth(
                      op("contains", [
                        tuple([txt("raised-drums"), txt("typing-elbows")]),
                        attr(v_args, "stage"),
                      ]),
                    ) {
                    real(203.0)
                  } else if truth(
                      op("eq", [attr(v_args, "stage"), txt("hold")]),
                    ) {
                    real(1.25)
                  } else if truth(
                      op("eq", [attr(v_args, "stage"), txt("drums")]),
                    ) {
                    real(50.0)
                  } else if truth(
                      op("eq", [attr(v_args, "stage"), txt("elbow90")]),
                    ) {
                    real(182.0)
                  } else {
                    real(17.0)
                  },
                ]),
              ),
              "stage time limit",
            )
          }
          if truth(op("ge", [v_now, v_due])) {
            ensure(
              truth(op("le", [op("sub", [v_now, v_due]), real(0.01)])),
              "publication deadline missed",
            )
            v_stamp_ns = january_transport_command_timestamp_ns(
              v_latest,
              call(dependency("time"), "time_ns", []),
              attr(v_args, "timestamp_domain"),
              v_last_command_timestamp,
            )
            assign(
              v_active,
              "timestamp",
              op("floordiv", [v_stamp_ns, int(1000L)]),
            )
            ignore(
              call(
                v_motor,
                "write",
                [v_active],
                kw=fields([("timestamp", v_stamp_ns)]),
              ),
            )
            v_last_command_timestamp = v_stamp_ns
            v_count = op("iadd", [v_count, int(1L)])
            v_last_send = v_now
            if same(v_first_send, obj_none()) {
              v_first_send = v_now
              ignore(
                call(
                  v_mode,
                  "write",
                  [invoke(idl_set_mode(), [int(2L)])],
                  kw=fields([("timestamp", v_stamp_ns)]),
                ),
              )
              v_modes = op("iadd", [v_modes, int(1L)])
            }
            v_due = op("add", [v_now, real(0.002)])
          }
        }
      } catch {
        @bridge.Dependency(reason) as exception => {
          if !truth(invoke(built("isinstance"), [reason, built("Exception")])) {
            raise exception
          }
          let v_error = reason
          v_result = {
            let candidate_24 = invoke(built("str"), [v_error])
            if !truth(candidate_24) {
              attr(invoke(built("type"), [v_error]), "__name__")
            } else {
              candidate_24
            }
          }
          raise exception
        }
        other => raise other
      }
    },
    () => {
      ignore(call(v_participant, "__del__", []))
      v_receipt = dict([
        (txt("stage"), attr(v_args, "stage")),
        (txt("profile"), txt("suspended")),
        (txt("timestamp_domain"), attr(v_args, "timestamp_domain")),
        (txt("result"), v_result),
        (txt("physical_handback_verified"), flag(false)),
        (txt("operator_confirmed_factory_control"), flag(false)),
        (txt("peer_prefix"), attr(v_args, "peer_prefix")),
        (txt("finished_epoch"), call(dependency("time"), "time", [])),
        (txt("action"), int(11L)),
        (txt("axes"), sequence([int(0L), int(0L)])),
        (txt("mode_request"), int(2L)),
        (txt("mode_requests_sent"), v_modes),
        (txt("motor_samples_sent"), v_count),
        (txt("live"), attr(v_args, "live")),
        (
          txt("current_pose_commissioning"),
          if same(v_latest, obj_none()) {
            obj_none()
          } else {
            call(v_latest, "get", [txt("current_pose_commissioning")])
          },
        ),
        (txt("position_hold_trial"), v_position_profile),
        (txt("supported_elbow_trial"), v_supported_profile),
        (txt("actor_position_hold_profile"), v_actor_hold_profile),
        (txt("participant_deleted"), flag(true)),
        (
          txt("active_seconds"),
          if same(v_first_send, obj_none()) {
            obj_none()
          } else {
            op("sub", [v_last_send, v_first_send])
          },
        ),
      ])
      ignore(
        call(
          call(dependency("pathlib"), "Path", [attr(v_args, "receipt")]),
          "write_text",
          [
            op("add", [
              call(
                dependency("json"),
                "dumps",
                [v_receipt],
                kw=fields([("indent", int(2L))]),
              ),
              txt("\n"),
            ]),
          ],
        ),
      )
    },
  )
  obj_none()
}
