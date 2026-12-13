///|
/// Loopback reader that validates the bounded January commissioning sender.
fn robot_fixture_main() -> V raise {
  let mut v_p = obj_none()
  let mut v_motor = obj_none()
  let mut v_mode = obj_none()
  let mut v_baseline = obj_none()
  let mut v_count = obj_none()
  let mut v_peak = obj_none()
  let mut v_last = obj_none()
  let mut v_modes = obj_none()
  let mut v_seen = obj_none()
  let mut v_first = obj_none()
  let mut v_finish = obj_none()
  let mut v_position_hold = obj_none()
  let mut v_supported = obj_none()
  let mut v_maximum_position_hold_bias_nm = obj_none()
  let mut v_raised = obj_none()
  let mut v_typing = obj_none()
  let mut v_actor_supported = obj_none()
  let mut v_actor = obj_none()
  let mut v_drums = obj_none()
  let mut v_left_absolute_min = obj_none()
  let mut v_right_absolute_min = obj_none()
  let mut v_left_drop = obj_none()
  let mut v_right_drop = obj_none()
  let mut v_raised_seen = obj_none()
  let mut v_last_feedback = obj_none()
  let mut v_right_peak = obj_none()
  let mut v_right_last = obj_none()
  let mut v_left_strokes = obj_none()
  let mut v_right_strokes = obj_none()
  let mut v_left_active = obj_none()
  let mut v_right_active = obj_none()
  let mut v_previous_stamp = obj_none()
  let mut v_end = obj_none()
  let mut v_matches = obj_none()
  let mut v_row = obj_none()
  let mut v_values = obj_none()
  let mut v_temporary = obj_none()
  let mut v_i = obj_none()
  let mut v_m = obj_none()
  let mut v_limit = obj_none()
  let mut v_name = obj_none()
  let mut v_lactive = obj_none()
  let mut v_ractive = obj_none()
  let mut v_la = obj_none()
  let mut v_ra = obj_none()
  ensure(
    truth(
      op("eq", [
        {
          let collection_1 = sequence([])
          let cursor_3 = iterator(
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
          while step(cursor_3) is Some(item_2) {
            let v_x = item_2
            if truth(op("contains", [v_x, txt(":")])) {
              ignore(
                call(collection_1, "append", [
                  call(get(call(v_x, "split", [txt(":")]), int(0L)), "strip", []),
                ]),
              )
            }
          }
          collection_1
        },
        sequence([txt("lo")]),
      ]),
    ),
    "robot_fixture_main guard 1",
  )
  v_p = invoke(attr(dependency("cyclonedds.domain"), "DomainParticipant"), [
    int(0L),
  ])
  v_motor = invoke(
    attr(dependency("cyclonedds.sub"), "DataReader"),
    [
      v_p,
      invoke(attr(dependency("cyclonedds.topic"), "Topic"), [
        v_p,
        txt("Motor_Cmd_Topic"),
        idl_motor_cmd_array(),
      ]),
    ],
    kw=fields([
      (
        "qos",
        invoke(attr(dependency("cyclonedds.qos"), "Qos"), [
          attr(
            attr(attr(dependency("cyclonedds.qos"), "Policy"), "Reliability"),
            "BestEffort",
          ),
          attr(
            attr(attr(dependency("cyclonedds.qos"), "Policy"), "Durability"),
            "Volatile",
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
          call(
            attr(attr(dependency("cyclonedds.qos"), "Policy"), "History"),
            "KeepLast",
            [int(256L)],
          ),
        ]),
      ),
    ]),
  )
  v_mode = invoke(attr(dependency("cyclonedds.sub"), "DataReader"), [
    v_p,
    invoke(attr(dependency("cyclonedds.topic"), "Topic"), [
      v_p,
      txt("Control_Mode_Topic"),
      idl_set_mode(),
    ]),
  ])
  v_baseline = obj_none()
  v_count = int(0L)
  v_peak = real(0.0)
  v_last = real(0.0)
  v_modes = sequence([])
  v_seen = flag(false)
  v_first = obj_none()
  v_finish = obj_none()
  v_position_hold = {
    let candidate_4 = flag(
      truth(
        op("gt", [
          invoke(built("len"), [attr(dependency("sys"), "argv")]),
          int(2L),
        ]),
      ),
    )
    if truth(candidate_4) {
      flag(
        truth(
          op("eq", [
            get(attr(dependency("sys"), "argv"), int(2L)),
            txt("position-hold"),
          ]),
        ),
      )
    } else {
      candidate_4
    }
  }
  v_supported = {
    let candidate_5 = flag(
      truth(
        op("gt", [
          invoke(built("len"), [attr(dependency("sys"), "argv")]),
          int(2L),
        ]),
      ),
    )
    if truth(candidate_5) {
      flag(
        truth(
          op("eq", [
            get(attr(dependency("sys"), "argv"), int(2L)),
            txt("supported-elbow"),
          ]),
        ),
      )
    } else {
      candidate_5
    }
  }
  v_maximum_position_hold_bias_nm = real(0.0)
  v_raised = {
    let candidate_6 = flag(
      truth(
        op("gt", [
          invoke(built("len"), [attr(dependency("sys"), "argv")]),
          int(2L),
        ]),
      ),
    )
    if truth(candidate_6) {
      flag(
        truth(
          op("eq", [
            get(attr(dependency("sys"), "argv"), int(2L)),
            txt("raised-drums"),
          ]),
        ),
      )
    } else {
      candidate_6
    }
  }
  v_typing = {
    let candidate_7 = flag(
      truth(
        op("gt", [
          invoke(built("len"), [attr(dependency("sys"), "argv")]),
          int(2L),
        ]),
      ),
    )
    if truth(candidate_7) {
      flag(
        truth(
          op("eq", [
            get(attr(dependency("sys"), "argv"), int(2L)),
            txt("typing-elbows"),
          ]),
        ),
      )
    } else {
      candidate_7
    }
  }
  v_actor_supported = {
    let candidate_8 = flag(
      truth(
        op("gt", [
          invoke(built("len"), [attr(dependency("sys"), "argv")]),
          int(2L),
        ]),
      ),
    )
    if truth(candidate_8) {
      flag(
        truth(
          op("eq", [
            get(attr(dependency("sys"), "argv"), int(2L)),
            txt("actor-supported"),
          ]),
        ),
      )
    } else {
      candidate_8
    }
  }
  v_actor = {
    let candidate_9 = flag(
      truth(
        op("gt", [
          invoke(built("len"), [attr(dependency("sys"), "argv")]),
          int(2L),
        ]),
      ),
    )
    if truth(candidate_9) {
      flag(
        truth(
          op("contains", [
            tuple([txt("actor-elbows"), txt("actor-supported")]),
            get(attr(dependency("sys"), "argv"), int(2L)),
          ]),
        ),
      )
    } else {
      candidate_9
    }
  }
  v_drums = {
    let candidate_10 = flag(
      truth(
        op("gt", [
          invoke(built("len"), [attr(dependency("sys"), "argv")]),
          int(2L),
        ]),
      ),
    )
    if truth(candidate_10) {
      flag(
        truth(
          op("contains", [
            tuple([
              txt("drums"),
              txt("raised-drums"),
              txt("typing-elbows"),
              txt("actor-elbows"),
              txt("actor-supported"),
            ]),
            get(attr(dependency("sys"), "argv"), int(2L)),
          ]),
        ),
      )
    } else {
      candidate_10
    }
  }
  let value_11 = real(0.0)
  v_left_absolute_min = value_11
  v_right_absolute_min = value_11
  let value_12 = real(0.0)
  v_left_drop = value_12
  v_right_drop = value_12
  v_raised_seen = flag(false)
  v_last_feedback = real(0.0)
  v_right_peak = real(0.0)
  v_right_last = real(0.0)
  let value_13 = int(0L)
  v_left_strokes = value_13
  v_right_strokes = value_13
  let value_14 = flag(false)
  v_left_active = value_14
  v_right_active = value_14
  v_previous_stamp = obj_none()
  v_end = op("add", [
    call(dependency("time"), "monotonic", []),
    if truth(v_raised) {
      int(225L)
    } else {
      int(192L)
    },
  ])
  while truth(op("lt", [call(dependency("time"), "monotonic", []), v_end])) {
    v_matches = call(v_motor, "get_matched_publications", [])
    v_seen = {
      let candidate_15 = v_seen
      if !truth(candidate_15) {
        invoke(built("bool"), [v_matches])
      } else {
        candidate_15
      }
    }
    let cursor_16 = iterator(call(v_mode, "take", [int(64L)]))
    while step(cursor_16) is Some(element_17) {
      v_row = element_17
      if truth(attr(attr(v_row, "sample_info"), "valid_data")) {
        ignore(call(v_modes, "append", [attr(v_row, "mode")]))
      }
    }
    let cursor_18 = iterator(call(v_motor, "take", [int(256L)]))
    while step(cursor_18) is Some(element_19) {
      v_row = element_19
      if !truth(attr(attr(v_row, "sample_info"), "valid_data")) {
        continue
      }
      ensure(
        truth(op("eq", [attr(attr(v_row, "controlcmd"), "action"), int(11L)])) &&
        truth(
          op("eq", [
            invoke(built("list"), [attr(attr(v_row, "controlcmd"), "axes")]),
            sequence([int(0L), int(0L)]),
          ]),
        ),
        "robot_fixture_main guard 2",
      )
      ensure(
        {
          let lower_20 = int(0L)
          let middle_21 = op("sub", [
            attr(attr(v_row, "sample_info"), "source_timestamp"),
            op("mul", [attr(v_row, "timestamp"), int(1000L)]),
          ])
          truth(op("le", [lower_20, middle_21])) &&
          truth(op("lt", [middle_21, int(1000L)]))
        },
        "robot_fixture_main guard 3",
      )
      ensure(
        same(v_previous_stamp, obj_none()) ||
        truth(op("gt", [attr(v_row, "timestamp"), v_previous_stamp])),
        "robot_fixture_main guard 4",
      )
      v_previous_stamp = attr(v_row, "timestamp")
      v_values = {
        let collection_22 = sequence([])
        let cursor_24 = iterator(attr(v_row, "motorcmds"))
        while step(cursor_24) is Some(item_23) {
          let v_x = item_23
          ignore(
            call(collection_22, "append", [
              call(dependency("dataclasses"), "asdict", [v_x]),
            ]),
          )
        }
        collection_22
      }
      if (truth(v_raised) || truth(v_typing) || truth(v_supported)) &&
        truth(
          op("ge", [
            op("sub", [
              call(dependency("time"), "monotonic", []),
              v_last_feedback,
            ]),
            real(0.01),
          ]),
        ) {
        v_temporary = op("truediv", [
          attr(
            call(dependency("pathlib"), "Path", [
              get(attr(dependency("sys"), "argv"), int(1L)),
            ]),
            "parent",
          ),
          txt("feedback.tmp"),
        ])
        ignore(
          call(v_temporary, "write_text", [
            call(dependency("json"), "dumps", [
              sequence([
                get(get(v_values, int(3L)), txt("pos")),
                get(get(v_values, int(14L)), txt("pos")),
              ]),
            ]),
          ]),
        )
        ignore(
          call(dependency("os"), "replace", [
            v_temporary,
            call(v_temporary, "with_name", [txt("feedback.json")]),
          ]),
        )
        v_last_feedback = call(dependency("time"), "monotonic", [])
      }
      ensure(
        truth(op("eq", [invoke(built("len"), [v_values]), int(24L)])) &&
        truth(
          op("eq", [
            {
              let collection_25 = sequence([])
              let cursor_27 = iterator(v_values)
              while step(cursor_27) is Some(item_26) {
                let v_x = item_26
                ignore(
                  call(collection_25, "append", [get(v_x, txt("motor_id"))]),
                )
              }
              collection_25
            },
            invoke(built("list"), [invoke(built("range"), [int(24L)])]),
          ]),
        ),
        "robot_fixture_main guard 5",
      )
      if same(v_baseline, obj_none()) {
        v_baseline = v_values
        v_first = call(dependency("time"), "monotonic", [])
      }
      let cursor_28 = iterator(invoke(built("enumerate"), [v_values]))
      while step(cursor_28) is Some(element_29) {
        let unpacked_30 = unpack(element_29, 2)
        v_i = get(unpacked_30, int(0L))
        v_m = get(unpacked_30, int(1L))
        if truth(v_actor_supported) {
          ensure(
            truth(
              invoke(built("all"), [
                {
                  let collection_31 = sequence([])
                  let cursor_33 = iterator(
                    tuple([txt("motor_id"), txt("vel"), txt("kp"), txt("kd")]),
                  )
                  while step(cursor_33) is Some(item_32) {
                    let v_k = item_32
                    ignore(
                      call(collection_31, "append", [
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
                  collection_31
                },
              ]),
            ),
            "robot_fixture_main guard 6",
          )
          if !truth(op("contains", [tuple([int(3L), int(14L)]), v_i])) {
            ensure(
              truth(
                op("eq", [
                  get(v_m, txt("pos")),
                  get(get(v_baseline, v_i), txt("pos")),
                ]),
              ),
              "robot_fixture_main guard 7",
            )
          }
          v_limit = if truth(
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
          }
          ensure(
            truth(
              op("le", [invoke(built("abs"), [get(v_m, txt("tau"))]), v_limit]),
            ),
            "robot_fixture_main guard 8",
          )
          v_maximum_position_hold_bias_nm = invoke(built("max"), [
            v_maximum_position_hold_bias_nm,
            invoke(built("abs"), [get(v_m, txt("tau"))]),
          ])
          continue
        }
        if truth(v_supported) {
          ensure(
            truth(
              invoke(built("all"), [
                {
                  let collection_34 = sequence([])
                  let cursor_36 = iterator(
                    tuple([txt("motor_id"), txt("vel"), txt("kp"), txt("kd")]),
                  )
                  while step(cursor_36) is Some(item_35) {
                    let v_k = item_35
                    ignore(
                      call(collection_34, "append", [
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
                  collection_34
                },
              ]),
            ),
            "robot_fixture_main guard 9",
          )
          if truth(op("ne", [v_i, int(3L)])) {
            ensure(
              truth(
                op("eq", [
                  get(v_m, txt("pos")),
                  get(get(v_baseline, v_i), txt("pos")),
                ]),
              ),
              "robot_fixture_main guard 10",
            )
          }
          if truth(op("eq", [v_i, int(7L)])) {
            ensure(
              {
                let lower_37 = int(0L)
                let middle_38 = get(v_m, txt("tau"))
                truth(op("le", [lower_37, middle_38])) &&
                truth(op("le", [middle_38, real(7.5)]))
              },
              "robot_fixture_main guard 11",
            )
            v_maximum_position_hold_bias_nm = invoke(built("max"), [
              v_maximum_position_hold_bias_nm,
              get(v_m, txt("tau")),
            ])
          } else {
            ensure(
              truth(op("eq", [get(v_m, txt("tau")), int(0L)])),
              "robot_fixture_main guard 12",
            )
          }
          continue
        }
        if truth(v_position_hold) {
          ensure(
            truth(
              invoke(built("all"), [
                {
                  let collection_39 = sequence([])
                  let cursor_41 = iterator(
                    tuple([
                      txt("motor_id"),
                      txt("pos"),
                      txt("vel"),
                      txt("kp"),
                      txt("kd"),
                    ]),
                  )
                  while step(cursor_41) is Some(item_40) {
                    let v_k = item_40
                    ignore(
                      call(collection_39, "append", [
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
                  collection_39
                },
              ]),
            ),
            "robot_fixture_main guard 13",
          )
          if truth(op("eq", [v_i, int(7L)])) {
            ensure(
              {
                let lower_42 = int(0L)
                let middle_43 = get(v_m, txt("tau"))
                truth(op("le", [lower_42, middle_43])) &&
                truth(op("lt", [middle_43, real(0.1)]))
              },
              "robot_fixture_main guard 14",
            )
            v_maximum_position_hold_bias_nm = invoke(built("max"), [
              v_maximum_position_hold_bias_nm,
              get(v_m, txt("tau")),
            ])
          } else {
            ensure(
              truth(op("eq", [get(v_m, txt("tau")), int(0L)])),
              "robot_fixture_main guard 15",
            )
          }
          continue
        }
        if !truth(
            op("contains", [
              if truth(v_drums) {
                tuple([int(3L), int(14L)])
              } else {
                tuple([int(3L)])
              },
              v_i,
            ]),
          ) {
          ensure(
            truth(op("eq", [v_m, get(v_baseline, v_i)])),
            "robot_fixture_main guard 16",
          )
        }
        let cursor_44 = iterator(
          tuple([txt("kp"), txt("kd"), txt("tau"), txt("vel")]),
        )
        while step(cursor_44) is Some(element_45) {
          v_name = element_45
          ensure(
            truth(
              op("eq", [get(v_m, v_name), get(get(v_baseline, v_i), v_name)]),
            ),
            "robot_fixture_main guard 17",
          )
        }
      }
      v_last = call(dependency("math"), "degrees", [
        op("sub", [
          get(get(v_values, int(3L)), txt("pos")),
          get(get(v_baseline, int(3L)), txt("pos")),
        ]),
      ])
      if truth(v_actor) {
        ensure(
          {
            let lower_46 = op("neg", [real(90.000001)])
            let middle_47 = call(dependency("math"), "degrees", [
              get(get(v_values, int(3L)), txt("pos")),
            ])
            truth(op("le", [lower_46, middle_47])) &&
            truth(op("le", [middle_47, real(1.0e-06)]))
          },
          "robot_fixture_main guard 18",
        )
      } else {
        ensure(
          {
            let lower_48 = op("neg", [real(90.000001)])
            let middle_49 = v_last
            truth(op("le", [lower_48, middle_49])) &&
            truth(op("le", [middle_49, real(1.0e-06)]))
          },
          "robot_fixture_main guard 19",
        )
      }
      v_peak = invoke(built("min"), [v_peak, v_last])
      v_count = op("iadd", [v_count, int(1L)])
      if truth(v_drums) {
        v_right_last = call(dependency("math"), "degrees", [
          op("sub", [
            get(get(v_values, int(14L)), txt("pos")),
            get(get(v_baseline, int(14L)), txt("pos")),
          ]),
        ])
        if truth(v_actor) {
          ensure(
            {
              let lower_50 = op("neg", [real(90.000001)])
              let middle_51 = call(dependency("math"), "degrees", [
                get(get(v_values, int(14L)), txt("pos")),
              ])
              truth(op("le", [lower_50, middle_51])) &&
              truth(op("le", [middle_51, real(1.0e-06)]))
            },
            "robot_fixture_main guard 20",
          )
        } else {
          ensure(
            ({
              let lower_52 = op("sub", [
                op("neg", [
                  if truth(v_raised) || truth(v_typing) {
                    int(90L)
                  } else {
                    int(10L)
                  },
                ]),
                real(1.0e-06),
              ])
              let middle_53 = v_last
              truth(op("le", [lower_52, middle_53])) &&
              truth(op("le", [middle_53, real(1.0e-06)]))
            }) &&
            ({
              let lower_54 = op("sub", [
                op("neg", [
                  if truth(v_raised) || truth(v_typing) {
                    int(90L)
                  } else {
                    int(10L)
                  },
                ]),
                real(1.0e-06),
              ])
              let middle_55 = v_right_last
              truth(op("le", [lower_54, middle_55])) &&
              truth(op("le", [middle_55, real(1.0e-06)]))
            }),
            "robot_fixture_main guard 21",
          )
        }
        if !truth(v_raised) && !truth(v_typing) && !truth(v_actor) {
          ensure(
            truth(
              op("lt", [
                invoke(built("abs"), [op("mul", [v_last, v_right_last])]),
                real(1.0e-08),
              ]),
            ),
            "robot_fixture_main guard 22",
          )
        }
        v_right_peak = invoke(built("min"), [v_right_peak, v_right_last])
        if truth(v_typing) || truth(v_actor) {
          v_left_absolute_min = invoke(built("min"), [
            v_left_absolute_min,
            call(dependency("math"), "degrees", [
              get(get(v_values, int(3L)), txt("pos")),
            ]),
          ])
          v_right_absolute_min = invoke(built("min"), [
            v_right_absolute_min,
            call(dependency("math"), "degrees", [
              get(get(v_values, int(14L)), txt("pos")),
            ]),
          ])
          let value_56 = flag(false)
          v_lactive = value_56
          v_ractive = value_56
        } else if truth(v_raised) {
          let unpacked_57 = unpack(
            tuple([
              call(dependency("math"), "degrees", [
                get(get(v_values, int(3L)), txt("pos")),
              ]),
              call(dependency("math"), "degrees", [
                get(get(v_values, int(14L)), txt("pos")),
              ]),
            ]),
            2,
          )
          v_la = get(unpacked_57, int(0L))
          v_ra = get(unpacked_57, int(1L))
          v_left_absolute_min = invoke(built("min"), [v_left_absolute_min, v_la])
          v_right_absolute_min = invoke(built("min"), [
            v_right_absolute_min, v_ra,
          ])
          v_raised_seen = {
            let candidate_58 = v_raised_seen
            if !truth(candidate_58) {
              let candidate_59 = flag(
                truth(
                  op("lt", [
                    invoke(built("abs"), [op("add", [v_la, int(90L)])]),
                    real(1.0e-08),
                  ]),
                ),
              )
              if truth(candidate_59) {
                flag(
                  truth(
                    op("lt", [
                      invoke(built("abs"), [op("add", [v_ra, int(90L)])]),
                      real(1.0e-08),
                    ]),
                  ),
                )
              } else {
                candidate_59
              }
            } else {
              candidate_58
            }
          }
          v_lactive = {
            let candidate_60 = v_raised_seen
            if truth(candidate_60) {
              let candidate_61 = flag(
                truth(
                  op("lt", [
                    invoke(built("abs"), [op("add", [v_ra, int(90L)])]),
                    real(1.0e-08),
                  ]),
                ),
              )
              if truth(candidate_61) {
                flag(truth(op("gt", [v_la, op("neg", [int(75L)])])))
              } else {
                candidate_61
              }
            } else {
              candidate_60
            }
          }
          v_ractive = {
            let candidate_62 = v_raised_seen
            if truth(candidate_62) {
              let candidate_63 = flag(
                truth(
                  op("lt", [
                    invoke(built("abs"), [op("add", [v_la, int(90L)])]),
                    real(1.0e-08),
                  ]),
                ),
              )
              if truth(candidate_63) {
                flag(truth(op("gt", [v_ra, op("neg", [int(75L)])])))
              } else {
                candidate_63
              }
            } else {
              candidate_62
            }
          }
          if truth(v_raised_seen) &&
            truth(
              op("lt", [
                invoke(built("abs"), [op("add", [v_ra, int(90L)])]),
                real(1.0e-08),
              ]),
            ) {
            v_left_drop = invoke(built("max"), [
              v_left_drop,
              op("add", [v_la, int(90L)]),
            ])
          }
          if truth(v_raised_seen) &&
            truth(
              op("lt", [
                invoke(built("abs"), [op("add", [v_la, int(90L)])]),
                real(1.0e-08),
              ]),
            ) {
            v_right_drop = invoke(built("max"), [
              v_right_drop,
              op("add", [v_ra, int(90L)]),
            ])
          }
        } else {
          v_lactive = flag(truth(op("lt", [v_last, op("neg", [int(5L)])])))
          v_ractive = flag(
            truth(op("lt", [v_right_last, op("neg", [int(5L)])])),
          )
        }
        if truth(v_lactive) && !truth(v_left_active) {
          v_left_strokes = op("iadd", [v_left_strokes, int(1L)])
        }
        if truth(v_ractive) && !truth(v_right_active) {
          v_right_strokes = op("iadd", [v_right_strokes, int(1L)])
        }
        v_left_active = v_lactive
        v_right_active = v_ractive
      }
    }
    if truth(v_seen) &&
      !truth(v_matches) &&
      !truth(call(v_mode, "get_matched_publications", [])) {
      v_finish = call(dependency("time"), "monotonic", [])
      break
    }
    ignore(call(dependency("time"), "sleep", [real(0.0005)]))
  }
  ensure(!same(v_finish, obj_none()), "DDS writer still alive")
  if !truth(
      op("contains", [tuple([sequence([]), sequence([int(2L)])]), v_modes]),
    ) {
    raise @bridge.Dependency(invoke(built("AssertionError"), [v_modes]))
  }
  ignore(
    call(
      call(dependency("pathlib"), "Path", [
        get(attr(dependency("sys"), "argv"), int(1L)),
      ]),
      "write_text",
      [
        op("add", [
          call(
            dependency("json"),
            "dumps",
            [
              dict([
                (txt("motor_samples"), v_count),
                (txt("motor_records_checked"), op("mul", [int(24L), v_count])),
                (
                  txt("maximum_position_hold_bias_nm"),
                  v_maximum_position_hold_bias_nm,
                ),
                (txt("mode_requests"), v_modes),
                (txt("elbow_peak_deg"), v_peak),
                (txt("elbow_final_deg"), v_last),
                (txt("right_peak_deg"), v_right_peak),
                (txt("right_final_deg"), v_right_last),
                (txt("left_strokes"), v_left_strokes),
                (txt("right_strokes"), v_right_strokes),
                (txt("max_other_target_delta"), int(0L)),
                (txt("left_absolute_min"), v_left_absolute_min),
                (txt("right_absolute_min"), v_right_absolute_min),
                (txt("left_drop"), v_left_drop),
                (txt("right_drop"), v_right_drop),
                (txt("motor_and_mode_writers_disconnected"), flag(true)),
                (
                  txt("seconds_until_disconnect"),
                  if same(v_first, obj_none()) {
                    obj_none()
                  } else {
                    op("sub", [v_finish, v_first])
                  },
                ),
              ]),
            ],
            kw=fields([("indent", int(2L))]),
          ),
          txt("\n"),
        ]),
      ],
    ),
  )
  obj_none()
}
