///|
fn preflight_endpoint_summary(v_ep : V) -> V raise {
  return invoke(
    built("dict"),
    [],
    kw=fields([
      ("topic", attr(v_ep, "topic_name")),
      (
        "type_id",
        if same(attr(v_ep, "type_id"), obj_none()) {
          obj_none()
        } else {
          call(call(attr(v_ep, "type_id"), "serialize", []), "hex", [])
        },
      ),
    ]),
  )
}

///|
fn preflight_main(arm_opening~ : Bool = false) -> V raise {
  let mut last_stamp = obj_none()
  let mut last_received = obj_none()
  let mut prepare_ns = obj_none()
  let mut v_output = obj_none()
  let mut v_p = obj_none()
  let mut v_sources = obj_none()
  let mut v_sinks = obj_none()
  let mut v_found = obj_none()
  let mut v_reader = obj_none()
  let mut v_good = obj_none()
  let mut v_first = obj_none()
  let mut v_last = obj_none()
  let mut v_torque_min = obj_none()
  let mut v_torque_max = obj_none()
  let mut v_torque_nonzero = obj_none()
  let mut v_publications = obj_none()
  let mut v_subscriptions = obj_none()
  let mut v_expected = obj_none()
  let mut v_end = obj_none()
  let mut v_ep = obj_none()
  let mut v_schema = obj_none()
  let mut _discard = obj_none()
  let mut v_s = obj_none()
  let mut v_motors = obj_none()
  let mut v_i = obj_none()
  let mut v_m = obj_none()
  let mut v_prefix = obj_none()
  v_output = call(dependency("pathlib"), "Path", [
    get(
      attr(dependency("sys"), "argv"),
      if arm_opening {
        int(2L)
      } else {
        int(1L)
      },
    ),
  ])
  ensure(!truth(call(v_output, "exists", [])), "preflight_main guard 1")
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
  v_torque_min = op("mul", [
    sequence([attr(dependency("math"), "inf")]),
    int(24L),
  ])
  v_torque_max = op("mul", [
    sequence([op("neg", [attr(dependency("math"), "inf")])]),
    int(24L),
  ])
  v_torque_nonzero = op("mul", [sequence([int(0L)]), int(24L)])
  v_publications = dict([])
  v_subscriptions = dict([])
  v_expected = dict([
    (txt("Motor_Cmd_Topic"), txt("00070000f2f315417f2fd893ffc1e75f2c4f08")),
    (txt("Control_Mode_Topic"), txt("00070000f2cc773776cccd5cf6f3ba76cf79c6")),
  ])
  v_end = op("add", [call(dependency("time"), "monotonic", []), int(15L)])
  protect(
    () => {
      while truth(op("lt", [call(dependency("time"), "monotonic", []), v_end])) {
        let cursor_1 = iterator(call(v_sinks, "take", [int(64L)]))
        while step(cursor_1) is Some(element_2) {
          v_ep = element_2
          if truth(attr(attr(v_ep, "sample_info"), "valid_data")) {
            set(
              v_subscriptions,
              attr(attr(v_ep, "key"), "hex"),
              preflight_endpoint_summary(v_ep),
            )
          }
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
        let cursor_3 = iterator(call(v_sources, "take", [int(64L)]))
        while step(cursor_3) is Some(element_4) {
          v_ep = element_4
          if truth(attr(attr(v_ep, "sample_info"), "valid_data")) {
            set(
              v_publications,
              attr(attr(v_ep, "key"), "hex"),
              preflight_endpoint_summary(v_ep),
            )
          }
          if truth(attr(attr(v_ep, "sample_info"), "valid_data")) &&
            truth(op("contains", [v_expected, attr(v_ep, "topic_name")])) {
            raise @bridge.Dependency(
              invoke(built("RuntimeError"), [
                txt("another motor or mode publisher is already present"),
              ]),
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
              let unpacked_5 = unpack(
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
              v_schema = get(unpacked_5, int(0L))
              _discard = get(unpacked_5, int(1L))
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
          let received = call(dependency("time"), "monotonic_ns", [])
          let cursor_6 = iterator(call(v_reader, "take", [int(256L)]))
          while step(cursor_6) is Some(element_7) {
            v_s = element_7
            if !truth(attr(attr(v_s, "sample_info"), "valid_data")) {
              continue
            }
            last_stamp = invoke(built("str"), [
              attr(attr(v_s, "sample_info"), "source_timestamp"),
            ])
            last_received = received
            v_motors = attr(attr(v_s, "motorstatearray"), "motorstates")
            ensure(
              truth(op("eq", [invoke(built("len"), [v_motors]), int(24L)])) &&
              truth(
                op("eq", [
                  {
                    let collection_8 = sequence([])
                    let cursor_10 = iterator(v_motors)
                    while step(cursor_10) is Some(item_9) {
                      let v_m = item_9
                      ignore(
                        call(collection_8, "append", [attr(v_m, "motor_id")]),
                      )
                    }
                    collection_8
                  },
                  invoke(built("list"), [invoke(built("range"), [int(24L)])]),
                ]),
              ),
              "preflight_main guard 2",
            )
            ensure(
              truth(
                invoke(built("all"), [
                  {
                    let collection_11 = sequence([])
                    let cursor_13 = iterator(v_motors)
                    while step(cursor_13) is Some(item_12) {
                      let v_m = item_12
                      ignore(
                        call(collection_11, "append", [
                          {
                            let candidate_14 = flag(
                              truth(op("eq", [attr(v_m, "error"), int(0L)])),
                            )
                            if truth(candidate_14) {
                              invoke(built("all"), [
                                invoke(built("map"), [
                                  attr(dependency("math"), "isfinite"),
                                  tuple([
                                    attr(v_m, "pos"),
                                    attr(v_m, "vel"),
                                    attr(v_m, "tau"),
                                  ]),
                                ]),
                              ])
                            } else {
                              candidate_14
                            }
                          },
                        ]),
                      )
                    }
                    collection_11
                  },
                ]),
              ),
              "preflight_main guard 3",
            )
            let cursor_15 = iterator(invoke(built("enumerate"), [v_motors]))
            while step(cursor_15) is Some(element_16) {
              let unpacked_17 = unpack(element_16, 2)
              v_i = get(unpacked_17, int(0L))
              v_m = get(unpacked_17, int(1L))
              set(
                v_torque_min,
                v_i,
                invoke(built("min"), [get(v_torque_min, v_i), attr(v_m, "tau")]),
              )
              set(
                v_torque_max,
                v_i,
                invoke(built("max"), [get(v_torque_max, v_i), attr(v_m, "tau")]),
              )
              set(
                v_torque_nonzero,
                v_i,
                op("iadd", [
                  get(v_torque_nonzero, v_i),
                  invoke(built("int"), [
                    flag(truth(op("ne", [attr(v_m, "tau"), int(0L)]))),
                  ]),
                ]),
              )
            }
            v_good = op("iadd", [v_good, int(1L)])
            v_last = {
              let collection_18 = sequence([])
              let cursor_20 = iterator(v_motors)
              while step(cursor_20) is Some(item_19) {
                let v_m = item_19
                ignore(
                  call(collection_18, "append", [
                    call(dependency("dataclasses"), "asdict", [v_m]),
                  ]),
                )
              }
              collection_18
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
              int(2L),
            ]),
          ) {
          if !arm_opening ||
            (!same(prepare_ns, obj_none()) && !same(v_last, obj_none())) {
            break
          }
          if same(prepare_ns, obj_none()) {
            // Complete the readiness round trip before selecting the sample.
            // Drain feedback queued while ELF was starting its task.
            prepare_ns = prepare_arm_link()
            ignore(call(v_reader, "take", [int(256L)]))
            v_last = obj_none()
          }
        }
        ignore(call(dependency("time"), "sleep", [real(0.002)]))
      }
      ensure(
        truth(op("eq", [invoke(built("len"), [v_found]), int(3L)])) &&
        truth(op("gt", [v_good, int(300L)])) &&
        !same(v_first, obj_none()) &&
        !same(v_last, obj_none()) &&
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
              let collection_21 = sequence([])
              let cursor_23 = iterator(call(v_found, "values", []))
              while step(cursor_23) is Some(item_22) {
                let v_v = item_22
                ignore(
                  call(collection_21, "append", [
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
              collection_21
            },
          ]),
        ),
        "endpoints belong to different participants",
      )
      let opening = if arm_opening {
        let result = exchange_arm_opening(last_stamp, last_received, v_last)
        set(result, txt("prepare_ns"), prepare_ns)
        result
      } else {
        obj_none()
      }
      ignore(
        call(v_output, "write_text", [
          op("add", [
            call(
              dependency("json"),
              "dumps",
              [
                dict([
                  (
                    txt("passed"),
                    if arm_opening {
                      get(opening, txt("opening_accepted"))
                    } else {
                      flag(true)
                    },
                  ),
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
                  (txt("source_ns"), last_stamp),
                  (txt("arm_return"), opening),
                  (txt("command_writers_created"), flag(false)),
                  (txt("discovered_publications"), v_publications),
                  (txt("discovered_subscriptions"), v_subscriptions),
                  (
                    txt("holding_effort"),
                    invoke(
                      built("dict"),
                      [],
                      kw=fields([
                        ("reported_torque_min_nm", v_torque_min),
                        ("reported_torque_max_nm", v_torque_max),
                        ("nonzero_reported_torque_samples", v_torque_nonzero),
                        ("factory_commanded_effort_available", flag(false)),
                        ("reported_torque_semantics_qualified", flag(false)),
                        ("zero_reported_torque_proves_zero_load", flag(false)),
                      ]),
                    ),
                  ),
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
