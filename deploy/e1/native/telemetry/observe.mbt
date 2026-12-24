///|
fn observe_main() -> V raise {
  let mut v_output = obj_none()
  let mut v_command_owner = obj_none()
  let mut v_ready = obj_none()
  let mut v_observe_seconds = obj_none()
  let mut v_p = obj_none()
  let mut v_sources = obj_none()
  let mut v_sinks = obj_none()
  let mut v_found = obj_none()
  let mut v_reader = obj_none()
  let mut v_good = obj_none()
  let mut v_first = obj_none()
  let mut v_last = obj_none()
  let mut v_expected = obj_none()
  let mut v_end = obj_none()
  let mut v_ep = obj_none()
  let mut v_schema = obj_none()
  let mut _discard = obj_none()
  let mut v_s = obj_none()
  let mut v_motors = obj_none()
  let mut v_prefix = obj_none()
  v_output = call(dependency("pathlib"), "Path", [
    get(attr(dependency("sys"), "argv"), int(1L)),
  ])
  ensure(!truth(call(v_output, "exists", [])), "observe_main guard 1")
  v_command_owner = obj_none()
  if truth(
      op("eq", [
        invoke(built("len"), [attr(dependency("sys"), "argv")]),
        int(4L),
      ]),
    ) {
    v_ready = call(dependency("json"), "loads", [
      call(
        call(dependency("pathlib"), "Path", [
          get(attr(dependency("sys"), "argv"), int(2L)),
        ]),
        "read_text",
        [],
      ),
    ])
    ensure(
      same(get(v_ready, txt("matched")), flag(true)) &&
      truth(op("eq", [get(v_ready, txt("mode_requests_sent")), int(0L)])),
      "observe_main guard 2",
    )
    ensure(
      {
        let lower_1 = int(0L)
        let middle_2 = op("sub", [
          call(dependency("time"), "time", []),
          get(v_ready, txt("created_epoch")),
        ])
        truth(op("le", [lower_1, middle_2])) &&
        truth(op("lt", [middle_2, int(10L)]))
      },
      "observe_main guard 3",
    )
    v_command_owner = get(v_ready, txt("command_owner_prefix"))
    ensure(
      truth(op("eq", [invoke(built("len"), [v_command_owner]), int(24L)])) &&
      truth(
        invoke(built("all"), [
          {
            let collection_3 = sequence([])
            let cursor_5 = iterator(v_command_owner)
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
      "observe_main guard 4",
    )
  } else {
    ensure(
      truth(
        op("eq", [
          invoke(built("len"), [attr(dependency("sys"), "argv")]),
          int(3L),
        ]),
      ),
      "observe_main guard 5",
    )
  }
  v_observe_seconds = invoke(built("float"), [
    get(attr(dependency("sys"), "argv"), op("neg", [int(1L)])),
  ])
  v_p = invoke(attr(dependency("cyclonedds.domain"), "DomainParticipant"), [
    int(0L),
  ])
  v_sources = invoke(
    attr(dependency("cyclonedds.builtin"), "BuiltinDataReader"),
    [v_p, attr(dependency("cyclonedds.builtin"), "BuiltinTopicDcpsPublication")],
  )
  v_sinks = invoke(
    attr(dependency("cyclonedds.builtin"), "BuiltinDataReader"),
    [
      v_p,
      attr(dependency("cyclonedds.builtin"), "BuiltinTopicDcpsSubscription"),
    ],
  )
  v_found = dict([])
  v_reader = obj_none()
  v_good = int(0L)
  v_first = obj_none()
  v_last = obj_none()
  v_expected = dict([
    (txt("Motor_Cmd_Topic"), txt("00070000f2f315417f2fd893ffc1e75f2c4f08")),
    (txt("Control_Mode_Topic"), txt("00070000f2cc773776cccd5cf6f3ba76cf79c6")),
  ])
  v_end = op("add", [
    op("add", [call(dependency("time"), "monotonic", []), v_observe_seconds]),
    int(8L),
  ])
  protect(
    () => {
      while truth(op("lt", [call(dependency("time"), "monotonic", []), v_end])) {
        let cursor_6 = iterator(call(v_sinks, "take", [int(64L)]))
        while step(cursor_6) is Some(element_7) {
          v_ep = element_7
          if truth(attr(attr(v_ep, "sample_info"), "valid_data")) &&
            truth(op("contains", [v_expected, attr(v_ep, "topic_name")])) {
            ensure(
              truth(
                op("eq", [
                  call(call(attr(v_ep, "type_id"), "serialize", []), "hex", []),
                  get(v_expected, attr(v_ep, "topic_name")),
                ]),
              ),
              "E1 interface changed",
            )
            set(
              v_found,
              attr(v_ep, "topic_name"),
              attr(attr(v_ep, "key"), "hex"),
            )
          }
        }
        let cursor_8 = iterator(call(v_sources, "take", [int(64L)]))
        while step(cursor_8) is Some(element_9) {
          v_ep = element_9
          if truth(attr(attr(v_ep, "sample_info"), "valid_data")) &&
            truth(op("contains", [v_expected, attr(v_ep, "topic_name")])) {
            ensure(
              !same(v_command_owner, obj_none()) &&
              truth(
                op("eq", [
                  get(
                    attr(attr(v_ep, "key"), "hex"),
                    slice(obj_none(), int(24L), obj_none()),
                  ),
                  v_command_owner,
                ]),
              ),
              "unexpected motor or mode publisher",
            )
          }
          if truth(attr(attr(v_ep, "sample_info"), "valid_data")) &&
            truth(
              op("eq", [attr(v_ep, "topic_name"), txt("Robot_Status_Topic")]),
            ) {
            ensure(
              same(v_reader, obj_none()) ||
              truth(
                op("eq", [
                  get(v_found, txt("Robot_Status_Topic")),
                  attr(attr(v_ep, "key"), "hex"),
                ]),
              ),
              "multiple status writers",
            )
            if same(v_reader, obj_none()) {
              let unpacked_10 = unpack(
                invoke(
                  attr(dependency("cyclonedds.dynamic"), "get_types_for_typeid"),
                  [
                    v_p,
                    attr(v_ep, "type_id"),
                    invoke(
                      attr(dependency("cyclonedds.util"), "duration"),
                      [],
                      kw=fields([("seconds", int(3L))]),
                    ),
                  ],
                ),
                2,
              )
              v_schema = get(unpacked_10, int(0L))
              _discard = get(unpacked_10, int(1L))
              v_reader = invoke(
                attr(dependency("cyclonedds.sub"), "DataReader"),
                [
                  v_p,
                  invoke(attr(dependency("cyclonedds.topic"), "Topic"), [
                    v_p,
                    attr(v_ep, "topic_name"),
                    v_schema,
                  ]),
                ],
                kw=fields([
                  (
                    "qos",
                    invoke(attr(dependency("cyclonedds.qos"), "Qos"), [
                      attr(
                        attr(
                          attr(dependency("cyclonedds.qos"), "Policy"),
                          "Reliability",
                        ),
                        "BestEffort",
                      ),
                      attr(
                        attr(
                          attr(dependency("cyclonedds.qos"), "Policy"),
                          "Durability",
                        ),
                        "Volatile",
                      ),
                    ]),
                  ),
                ]),
              )
              set(
                v_found,
                txt("Robot_Status_Topic"),
                attr(attr(v_ep, "key"), "hex"),
              )
            }
          }
        }
        if !same(v_reader, obj_none()) {
          let cursor_11 = iterator(call(v_reader, "take", [int(256L)]))
          while step(cursor_11) is Some(element_12) {
            v_s = element_12
            if !truth(attr(attr(v_s, "sample_info"), "valid_data")) {
              continue
            }
            v_motors = attr(attr(v_s, "motorstatearray"), "motorstates")
            ensure(
              truth(op("eq", [invoke(built("len"), [v_motors]), int(24L)])) &&
              truth(
                op("eq", [
                  {
                    let collection_13 = sequence([])
                    let cursor_15 = iterator(v_motors)
                    while step(cursor_15) is Some(item_14) {
                      let v_m = item_14
                      ignore(
                        call(collection_13, "append", [attr(v_m, "motor_id")]),
                      )
                    }
                    collection_13
                  },
                  invoke(built("list"), [invoke(built("range"), [int(24L)])]),
                ]),
              ),
              "observe_main guard 6",
            )
            ensure(
              truth(
                invoke(built("all"), [
                  {
                    let collection_16 = sequence([])
                    // Ignore the reserved status slot for motor health.
                    let cursor_18 = iterator(
                      get(v_motors, slice(obj_none(), int(23L), obj_none())),
                    )
                    while step(cursor_18) is Some(item_17) {
                      let v_m = item_17
                      ignore(
                        call(collection_16, "append", [
                          {
                            let candidate_19 = flag(
                              truth(op("eq", [attr(v_m, "error"), int(0L)])),
                            )
                            if truth(candidate_19) {
                              let candidate_20 = call(
                                dependency("math"),
                                "isfinite",
                                [attr(v_m, "pos")],
                              )
                              if truth(candidate_20) {
                                call(dependency("math"), "isfinite", [
                                  attr(v_m, "vel"),
                                ])
                              } else {
                                candidate_20
                              }
                            } else {
                              candidate_19
                            }
                          },
                        ]),
                      )
                    }
                    collection_16
                  },
                ]),
              ),
              "observe_main guard 7",
            )
            v_good = op("iadd", [v_good, int(1L)])
            v_last = {
              let collection_21 = sequence([])
              let cursor_23 = iterator(v_motors)
              while step(cursor_23) is Some(item_22) {
                let v_m = item_22
                ignore(
                  call(collection_21, "append", [
                    call(dependency("dataclasses"), "asdict", [v_m]),
                  ]),
                )
              }
              collection_21
            }
            if same(v_first, obj_none()) {
              v_first = call(dependency("time"), "monotonic", [])
            }
          }
        }
        if truth(op("eq", [invoke(built("len"), [v_found]), int(3L)])) &&
          truth(op("gt", [v_good, int(300L)])) &&
          truth(
            op("ge", [
              op("sub", [call(dependency("time"), "monotonic", []), v_first]),
              v_observe_seconds,
            ]),
          ) {
          break
        }
        ignore(call(dependency("time"), "sleep", [real(0.002)]))
      }
      ensure(
        truth(op("eq", [invoke(built("len"), [v_found]), int(3L)])) &&
        truth(op("gt", [v_good, int(300L)])) &&
        !same(v_first, obj_none()) &&
        truth(
          op("ge", [
            op("sub", [call(dependency("time"), "monotonic", []), v_first]),
            int(2L),
          ]),
        ),
        "fresh complete E1 telemetry unavailable",
      )
      v_prefix = get(
        get(v_found, txt("Robot_Status_Topic")),
        slice(obj_none(), int(24L), obj_none()),
      )
      ensure(
        truth(
          invoke(built("all"), [
            {
              let collection_24 = sequence([])
              let cursor_26 = iterator(call(v_found, "values", []))
              while step(cursor_26) is Some(item_25) {
                let v_v = item_25
                ignore(
                  call(collection_24, "append", [
                    flag(
                      truth(
                        op("eq", [
                          get(v_v, slice(obj_none(), int(24L), obj_none())),
                          v_prefix,
                        ]),
                      ),
                    ),
                  ]),
                )
              }
              collection_24
            },
          ]),
        ),
        "endpoints belong to different participants",
      )
      ignore(
        call(v_output, "write_text", [
          op("add", [
            call(
              dependency("json"),
              "dumps",
              [
                dict([
                  (txt("passed"), flag(true)),
                  (txt("created_epoch"), call(dependency("time"), "time", [])),
                  (txt("peer_prefix"), v_prefix),
                  (txt("status_guid"), get(v_found, txt("Robot_Status_Topic"))),
                  (txt("expected_reader_types"), v_expected),
                  (txt("received_samples"), v_good),
                  (
                    txt("motor_ids"),
                    invoke(built("list"), [invoke(built("range"), [int(24L)])]),
                  ),
                  (txt("last_motors"), v_last),
                  (txt("command_writers_created"), flag(false)),
                  (txt("allowed_command_owner_prefix"), v_command_owner),
                  (
                    txt("physical_controller_mode"),
                    txt("operator must identify"),
                  ),
                ]),
              ],
              kw=fields([("indent", int(2L))]),
            ),
            txt("\n"),
          ]),
        ]),
      )
    },
    () => ignore(call(v_p, "__del__", [])),
  )
  obj_none()
}
