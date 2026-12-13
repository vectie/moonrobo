///|
fn e1_command_packets_motor_signature(v_values : V) -> V raise {
  return invoke(built("tuple"), [
    {
      let collection_1 = sequence([])
      let cursor_3 = iterator(v_values)
      while step(cursor_3) is Some(item_2) {
        let v_m = item_2
        ignore(
          call(collection_1, "append", [
            invoke(built("tuple"), [
              {
                let collection_4 = sequence([])
                let cursor_6 = iterator(
                  tuple([
                    txt("motor_id"),
                    txt("pos"),
                    txt("vel"),
                    txt("tau"),
                    txt("kp"),
                    txt("kd"),
                  ]),
                )
                while step(cursor_6) is Some(item_5) {
                  let v_k = item_5
                  ignore(call(collection_4, "append", [get(v_m, v_k)]))
                }
                collection_4
              },
            ]),
          ]),
        )
      }
      collection_1
    },
  ])
}

///|
fn e1_command_packets_actor_wire_matches(
  v_values : V,
  v_stamp_ns : V,
  v_command_timestamp_us : V,
  v_proposals : V,
) -> V raise {
  let mut v_row = obj_none()
  let mut v_sample = obj_none()
  if truth(
      op("gt", [
        invoke(built("abs"), [
          op("sub", [
            op("mul", [v_command_timestamp_us, int(1000L)]),
            v_stamp_ns,
          ]),
        ]),
        int(1001L),
      ]),
    ) {
    return flag(false)
  }
  let cursor_1 = iterator(
    call(v_proposals, "get", [
      e1_command_packets_motor_signature(v_values),
      tuple([]),
    ]),
  )
  while step(cursor_1) is Some(element_2) {
    v_row = element_2
    v_sample = get(v_row, txt("inference"))
    if truth(
        op("le", [
          op("mul", [
            invoke(built("int"), [get(v_row, txt("receipt_ms"))]),
            int(1000000L),
          ]),
          v_stamp_ns,
        ]),
      ) &&
      truth(
        invoke(built("all"), [
          {
            let collection_3 = sequence([])
            let cursor_5 = iterator(
              tuple([
                get(v_row, txt("telemetry_receipt_ms")),
                get(v_sample, txt("inferred_at_ms")),
                get(v_sample, txt("input_receipt_ms")),
              ]),
            )
            while step(cursor_5) is Some(item_4) {
              let v_value = item_4
              ignore(
                call(collection_3, "append", [
                  flag(
                    {
                      let lower_6 = int(0L)
                      let middle_7 = op("sub", [
                        v_stamp_ns,
                        op("mul", [
                          invoke(built("int"), [v_value]),
                          int(1000000L),
                        ]),
                      ])
                      truth(op("le", [lower_6, middle_7])) &&
                      truth(op("le", [middle_7, int(40000000L)]))
                    },
                  ),
                ]),
              )
            }
            collection_3
          },
        ]),
      ) {
      return flag(true)
    }
  }
  return flag(false)
}

///|
fn e1_command_packets_position_hold_wire_matches(
  v_values : V,
  v_stamp_ns : V,
  v_command_timestamp_us : V,
  v_proposals : V,
) -> V raise {
  if !({
      let lower_1 = int(0L)
      let middle_2 = op("sub", [
        v_stamp_ns,
        op("mul", [v_command_timestamp_us, int(1000L)]),
      ])
      truth(op("le", [lower_1, middle_2])) &&
      truth(op("lt", [middle_2, int(1000L)]))
    }) {
    return flag(false)
  }
  return invoke(built("any"), [
    {
      let collection_3 = sequence([])
      let cursor_5 = iterator(
        call(v_proposals, "get", [
          e1_command_packets_motor_signature(v_values),
          tuple([]),
        ]),
      )
      while step(cursor_5) is Some(item_4) {
        let v_row = item_4
        ignore(
          call(collection_3, "append", [
            {
              let candidate_6 = flag(
                truth(
                  op("le", [
                    op("mul", [
                      invoke(built("int"), [get(v_row, txt("receipt_ms"))]),
                      int(1000000L),
                    ]),
                    v_stamp_ns,
                  ]),
                ),
              )
              if truth(candidate_6) {
                invoke(built("all"), [
                  {
                    let collection_7 = sequence([])
                    let cursor_9 = iterator(
                      tuple([txt("receipt_ms"), txt("telemetry_receipt_ms")]),
                    )
                    while step(cursor_9) is Some(item_8) {
                      let v_k = item_8
                      ignore(
                        call(collection_7, "append", [
                          flag(
                            {
                              let lower_10 = int(0L)
                              let middle_11 = op("sub", [
                                v_stamp_ns,
                                op("mul", [
                                  invoke(built("int"), [get(v_row, v_k)]),
                                  int(1000000L),
                                ]),
                              ])
                              truth(op("le", [lower_10, middle_11])) &&
                              truth(op("le", [middle_11, int(40000000L)]))
                            },
                          ),
                        ]),
                      )
                    }
                    collection_7
                  },
                ])
              } else {
                candidate_6
              }
            },
          ]),
        )
      }
      collection_3
    },
  ])
}

///|
fn e1_command_packets_read_position_hold_proposals(
  v_path : V,
  v_profile : V,
) -> V raise {
  let mut v_validator = obj_none()
  let mut v_indexed = obj_none()
  let mut v_line = obj_none()
  let mut v_row = obj_none()
  v_validator = shadow_effort_validation_position_hold_audit_new(v_profile)
  v_indexed = dict([])
  let cursor_1 = iterator(call(v_path, "open", []))
  while step(cursor_1) is Some(element_2) {
    v_line = element_2
    if !truth(call(v_line, "startswith", [txt("{")])) {
      continue
    }
    v_row = call(dependency("json"), "loads", [v_line])
    if truth(op("eq", [get(v_row, txt("kind")), txt("stop")])) {
      continue
    }
    ensure(
      same(get(v_row, txt("shadow")), flag(false)),
      "e1_command_packets_read_position_hold_proposals guard 1",
    )
    ignore(call(v_validator, "observe", [v_row]))
    ignore(
      call(
        call(v_indexed, "setdefault", [
          e1_command_packets_motor_signature(get(v_row, txt("motors"))),
          sequence([]),
        ]),
        "append",
        [v_row],
      ),
    )
  }
  ensure(
    truth(v_indexed),
    "e1_command_packets_read_position_hold_proposals guard 2",
  )
  ignore(
    call(v_validator, "verify_capture", [
      op("truediv", [attr(v_path, "parent"), txt("status.ndjson")]),
    ]),
  )
  return v_indexed
}

///|
fn e1_command_packets_read_supported_proposals(
  v_path : V,
  v_profile : V,
) -> V raise {
  let mut v_validator = obj_none()
  let mut v_indexed = obj_none()
  let mut v_line = obj_none()
  let mut v_row = obj_none()
  v_validator = supported_elbow_validation_supported_elbow_validator_new(
    v_profile,
    flag(false),
  )
  v_indexed = dict([])
  let cursor_1 = iterator(call(v_path, "open", []))
  while step(cursor_1) is Some(element_2) {
    v_line = element_2
    if !truth(call(v_line, "startswith", [txt("{")])) {
      continue
    }
    v_row = call(dependency("json"), "loads", [v_line])
    if truth(op("eq", [get(v_row, txt("kind")), txt("stop")])) {
      continue
    }
    ignore(call(v_validator, "validate", [v_row]))
    ignore(
      call(
        call(v_indexed, "setdefault", [
          e1_command_packets_motor_signature(get(v_row, txt("motors"))),
          sequence([]),
        ]),
        "append",
        [v_row],
      ),
    )
  }
  ensure(
    truth(v_indexed),
    "e1_command_packets_read_supported_proposals guard 1",
  )
  ignore(
    call(v_validator, "verify_capture", [
      op("truediv", [attr(v_path, "parent"), txt("status.ndjson")]),
    ]),
  )
  return v_indexed
}

///|
fn e1_command_packets_read_actor_proposals(
  v_path : V,
  v_profile : V,
  v_hold_profile : V,
) -> V raise {
  let mut v_validator = obj_none()
  let mut v_hold = obj_none()
  let mut v_indexed = obj_none()
  let mut v_baseline = obj_none()
  let mut v_previous = obj_none()
  let mut v_line = obj_none()
  let mut v_row = obj_none()
  v_validator = actor_validation_actor_validator_new(v_profile)
  v_hold = if truth(v_hold_profile) {
    actor_hold_validation_actor_hold_validator_new(v_hold_profile, flag(true))
  } else {
    obj_none()
  }
  v_indexed = dict([])
  let value_1 = obj_none()
  v_baseline = value_1
  v_previous = value_1
  let cursor_2 = iterator(call(v_path, "open", []))
  while step(cursor_2) is Some(element_3) {
    v_line = element_3
    if truth(call(v_line, "startswith", [txt("Failure(")])) {
      continue
    }
    v_row = call(dependency("json"), "loads", [v_line])
    if truth(op("eq", [get(v_row, txt("kind")), txt("stop")])) {
      continue
    }
    ensure(
      truth(op("eq", [get(v_row, txt("stage")), txt("actor-elbows")])) &&
      same(get(v_row, txt("shadow")), flag(false)),
      "e1_command_packets_read_actor_proposals guard 1",
    )
    ensure(
      truth(
        op("eq", [
          {
            let collection_4 = sequence([])
            let cursor_6 = iterator(get(v_row, txt("motors")))
            while step(cursor_6) is Some(item_5) {
              let v_m = item_5
              ignore(call(collection_4, "append", [get(v_m, txt("motor_id"))]))
            }
            collection_4
          },
          invoke(built("list"), [invoke(built("range"), [int(24L)])]),
        ]),
      ),
      "e1_command_packets_read_actor_proposals guard 2",
    )
    if same(v_baseline, obj_none()) {
      v_baseline = get(v_row, txt("motors"))
    }
    ignore(call(v_validator, "validate", [v_row, v_baseline, v_previous]))
    if truth(v_hold) {
      ignore(call(v_hold, "validate", [v_row]))
    } else {
      ensure(
        same(call(v_row, "get", [txt("actor_position_hold")]), obj_none()),
        "e1_command_packets_read_actor_proposals guard 3",
      )
    }
    ignore(
      call(
        call(v_indexed, "setdefault", [
          e1_command_packets_motor_signature(get(v_row, txt("motors"))),
          sequence([]),
        ]),
        "append",
        [v_row],
      ),
    )
    v_previous = v_row
  }
  ensure(truth(v_indexed), "recorded powered actor proposals required")
  if truth(v_hold) {
    ignore(
      call(v_hold, "verify_capture", [
        op("truediv", [attr(v_path, "parent"), txt("status.ndjson")]),
      ]),
    )
  }
  return v_indexed
}

///|
fn e1_command_packets_main() -> V raise {
  let mut v_arguments = obj_none()
  let mut v_expect_empty = obj_none()
  let mut v_actor_profile = obj_none()
  let mut v_position_profile = obj_none()
  let mut v_supported_profile = obj_none()
  let mut v_capture = obj_none()
  let mut v_ready_path = obj_none()
  let mut v_output = obj_none()
  let mut v_prefix = obj_none()
  let mut v_receipt = obj_none()
  let mut v_raised = obj_none()
  let mut v_typing = obj_none()
  let mut v_actor = obj_none()
  let mut v_position_hold = obj_none()
  let mut v_supported = obj_none()
  let mut v_actor_hold = obj_none()
  let mut v_drums = obj_none()
  let mut v_proposals = obj_none()
  let mut v_profile = obj_none()
  let mut v_peak_degrees = obj_none()
  let mut v_addresses = obj_none()
  let mut v_seen = obj_none()
  let mut v_baseline = obj_none()
  let mut v_modes = obj_none()
  let mut v_motors = obj_none()
  let mut v_duplicates = obj_none()
  let mut v_entities = obj_none()
  let mut v_first = obj_none()
  let mut v_last = obj_none()
  let mut v_minimum = obj_none()
  let mut v_maximum = obj_none()
  let mut v_final = obj_none()
  let mut v_right_minimum = obj_none()
  let mut v_right_final = obj_none()
  let mut v_left_strokes = obj_none()
  let mut v_right_strokes = obj_none()
  let mut v_left_active = obj_none()
  let mut v_right_active = obj_none()
  let mut v_left_absolute_min = obj_none()
  let mut v_right_absolute_min = obj_none()
  let mut v_left_drop = obj_none()
  let mut v_right_drop = obj_none()
  let mut v_raised_seen = obj_none()
  let mut v_stream = obj_none()
  let mut v_arrival = obj_none()
  let mut v_frame = obj_none()
  let mut v_ip = obj_none()
  let mut v_header = obj_none()
  let mut v_size = obj_none()
  let mut v_udp = obj_none()
  let mut v_data = obj_none()
  let mut v_offset = obj_none()
  let mut v_user_writers = obj_none()
  let mut v_tag = obj_none()
  let mut v_flags = obj_none()
  let mut v_endian = obj_none()
  let mut v_length = obj_none()
  let mut v_start = obj_none()
  let mut v_body = obj_none()
  let mut v_entity = obj_none()
  let mut v_sequence = obj_none()
  let mut v_stamp = obj_none()
  let mut v_payload = obj_none()
  let mut v_key = obj_none()
  let mut v_mode = obj_none()
  let mut v_command = obj_none()
  let mut v_values = obj_none()
  let mut v_i = obj_none()
  let mut v_motor = obj_none()
  let mut v_field = obj_none()
  let mut v_side = obj_none()
  let mut v_slot = obj_none()
  let mut v_lactive = obj_none()
  let mut v_ractive = obj_none()
  let mut v_target = obj_none()
  let mut v_angle = obj_none()
  let mut v_la = obj_none()
  let mut v_ra = obj_none()
  let mut v_report = obj_none()
  v_arguments = get(
    attr(dependency("sys"), "argv"),
    slice(int(1L), obj_none(), obj_none()),
  )
  v_expect_empty = {
    let candidate_1 = flag(
      truth(op("eq", [invoke(built("len"), [v_arguments]), int(4L)])),
    )
    if truth(candidate_1) {
      flag(
        truth(
          op("eq", [
            get(v_arguments, op("neg", [int(1L)])),
            txt("--expect-no-commands"),
          ]),
        ),
      )
    } else {
      candidate_1
    }
  }
  v_actor_profile = if truth(
      op("eq", [invoke(built("len"), [v_arguments]), int(5L)]),
    ) &&
    truth(op("eq", [get(v_arguments, int(3L)), txt("--actor-profile")])) {
    call(dependency("pathlib"), "Path", [get(v_arguments, int(4L))])
  } else {
    obj_none()
  }
  v_position_profile = if truth(
      op("eq", [invoke(built("len"), [v_arguments]), int(5L)]),
    ) &&
    truth(op("eq", [get(v_arguments, int(3L)), txt("--position-hold-trial")])) {
    call(dependency("pathlib"), "Path", [get(v_arguments, int(4L))])
  } else {
    obj_none()
  }
  v_supported_profile = if truth(
      op("eq", [invoke(built("len"), [v_arguments]), int(5L)]),
    ) &&
    truth(
      op("eq", [get(v_arguments, int(3L)), txt("--supported-elbow-profile")]),
    ) {
    call(dependency("pathlib"), "Path", [get(v_arguments, int(4L))])
  } else {
    obj_none()
  }
  ensure(
    truth(op("eq", [invoke(built("len"), [v_arguments]), int(3L)])) ||
    truth(v_expect_empty) ||
    !same(v_actor_profile, obj_none()) ||
    !same(v_position_profile, obj_none()) ||
    !same(v_supported_profile, obj_none()),
    "e1_command_packets_main guard 1",
  )
  let unpacked_2 = unpack(
    invoke(built("map"), [
      attr(dependency("pathlib"), "Path"),
      get(v_arguments, slice(obj_none(), int(3L), obj_none())),
    ]),
    3,
  )
  v_capture = get(unpacked_2, int(0L))
  v_ready_path = get(unpacked_2, int(1L))
  v_output = get(unpacked_2, int(2L))
  ensure(
    !truth(call(v_output, "exists", [])),
    "e1_command_packets_main guard 2",
  )
  v_prefix = call(built("bytes"), "fromhex", [
    get(
      call(dependency("json"), "loads", [call(v_ready_path, "read_text", [])]),
      txt("command_owner_prefix"),
    ),
  ])
  v_receipt = call(dependency("json"), "loads", [
    call(
      op("truediv", [attr(v_capture, "parent"), txt("transport.json")]),
      "read_text",
      [],
    ),
  ])
  ensure(
    truth(op("eq", [get(v_receipt, txt("profile")), txt("suspended")])),
    "e1_command_packets_main guard 3",
  )
  v_raised = flag(
    truth(op("eq", [get(v_receipt, txt("stage")), txt("raised-drums")])),
  )
  v_typing = flag(
    truth(op("eq", [get(v_receipt, txt("stage")), txt("typing-elbows")])),
  )
  v_actor = flag(
    truth(op("eq", [get(v_receipt, txt("stage")), txt("actor-elbows")])),
  )
  v_position_hold = flag(
    !same(call(v_receipt, "get", [txt("position_hold_trial")]), obj_none()),
  )
  v_supported = flag(
    truth(op("eq", [get(v_receipt, txt("stage")), txt("supported-elbow")])),
  )
  v_actor_hold = flag(
    !same(
      call(v_receipt, "get", [txt("actor_position_hold_profile")]),
      obj_none(),
    ),
  )
  ensure(
    !truth(v_actor_hold) || truth(v_actor),
    "e1_command_packets_main guard 4",
  )
  v_drums = {
    let candidate_3 = v_actor
    if !truth(candidate_3) {
      flag(
        truth(
          op("contains", [
            tuple([txt("drums"), txt("raised-drums"), txt("typing-elbows")]),
            get(v_receipt, txt("stage")),
          ]),
        ),
      )
    } else {
      candidate_3
    }
  }
  v_proposals = obj_none()
  v_profile = obj_none()
  if truth(v_actor) && !truth(v_expect_empty) {
    ensure(
      !same(v_actor_profile, obj_none()) &&
      truth(op("eq", [get(v_receipt, txt("timestamp_domain")), txt("host")])),
      "e1_command_packets_main guard 5",
    )
    v_profile = call(dependency("json"), "loads", [
      call(v_actor_profile, "read_text", []),
    ])
    v_proposals = e1_command_packets_read_actor_proposals(
      op("truediv", [attr(v_capture, "parent"), txt("targets.ndjson")]),
      v_profile,
      call(v_receipt, "get", [txt("actor_position_hold_profile")]),
    )
  }
  if truth(v_position_hold) && !truth(v_expect_empty) {
    ensure(
      truth(op("eq", [get(v_receipt, txt("stage")), txt("hold")])) &&
      truth(op("eq", [get(v_receipt, txt("timestamp_domain")), txt("host")])) &&
      !same(v_position_profile, obj_none()),
      "e1_command_packets_main guard 6",
    )
    v_profile = call(dependency("json"), "loads", [
      call(v_position_profile, "read_text", []),
    ])
    ensure(
      truth(op("eq", [v_profile, get(v_receipt, txt("position_hold_trial"))])),
      "e1_command_packets_main guard 7",
    )
    v_proposals = e1_command_packets_read_position_hold_proposals(
      op("truediv", [attr(v_capture, "parent"), txt("targets.ndjson")]),
      v_profile,
    )
  }
  if truth(v_supported) && !truth(v_expect_empty) {
    ensure(
      !same(v_supported_profile, obj_none()) &&
      truth(op("eq", [get(v_receipt, txt("timestamp_domain")), txt("host")])),
      "e1_command_packets_main guard 8",
    )
    v_profile = call(dependency("json"), "loads", [
      call(v_supported_profile, "read_text", []),
    ])
    ensure(
      truth(op("eq", [v_profile, get(v_receipt, txt("supported_elbow_trial"))])),
      "e1_command_packets_main guard 9",
    )
    v_proposals = e1_command_packets_read_supported_proposals(
      op("truediv", [attr(v_capture, "parent"), txt("targets.ndjson")]),
      v_profile,
    )
  }
  v_peak_degrees = if truth(v_raised) {
    int(90L)
  } else if truth(v_drums) {
    int(10L)
  } else if truth(op("eq", [get(v_receipt, txt("stage")), txt("elbow90")])) {
    int(90L)
  } else {
    int(5L)
  }
  ensure(
    truth(op("eq", [invoke(built("len"), [v_prefix]), int(12L)])),
    "e1_command_packets_main guard 10",
  )
  v_addresses = op("add", [
    attr(
      call(dependency("ipaddress"), "IPv4Address", [txt("192.168.55.101")]),
      "packed",
    ),
    attr(
      call(dependency("ipaddress"), "IPv4Address", [txt("192.168.55.102")]),
      "packed",
    ),
  ])
  v_seen = dict([])
  v_baseline = obj_none()
  v_modes = sequence([])
  v_motors = int(0L)
  v_duplicates = int(0L)
  v_entities = dict([])
  let value_4 = obj_none()
  v_first = value_4
  v_last = value_4
  let value_5 = real(0.0)
  v_minimum = value_5
  v_maximum = value_5
  v_final = value_5
  let value_6 = real(0.0)
  v_right_minimum = value_6
  v_right_final = value_6
  let value_7 = int(0L)
  v_left_strokes = value_7
  v_right_strokes = value_7
  let value_8 = flag(false)
  v_left_active = value_8
  v_right_active = value_8
  let value_9 = real(0.0)
  v_left_absolute_min = value_9
  v_right_absolute_min = value_9
  let value_10 = real(0.0)
  v_left_drop = value_10
  v_right_drop = value_10
  v_raised_seen = flag(false)
  under(call(v_capture, "open", [txt("rb")]), context_value => {
    v_stream = context_value
    e1_status_packets_ethernet_packets(v_stream, element_12 => {
      let unpacked_13 = unpack(element_12, 2)
      v_arrival = get(unpacked_13, int(0L))
      v_frame = get(unpacked_13, int(1L))
      if truth(
          op("ne", [
            get(v_frame, slice(int(12L), int(14L), obj_none())),
            raw(b"\x08\x00"),
          ]),
        ) {
        return ()
      }
      v_ip = get(v_frame, slice(int(14L), obj_none(), obj_none()))
      if truth(
          op("ne", [
            get(v_ip, slice(int(12L), int(20L), obj_none())),
            v_addresses,
          ]),
        ) ||
        truth(op("ne", [get(v_ip, int(9L)), int(17L)])) {
        return ()
      }
      v_header = op("mul", [op("and_", [get(v_ip, int(0L)), int(15L)]), int(4L)])
      v_size = call(built("int"), "from_bytes", [
        get(v_ip, slice(int(2L), int(4L), obj_none())),
        txt("big"),
      ])
      ensure(
        truth(op("eq", [op("rshift", [get(v_ip, int(0L)), int(4L)]), int(4L)])) &&
        truth(op("ge", [v_header, int(20L)])) &&
        ({
          let lower_14 = op("add", [v_header, int(8L)])
          let middle_15 = v_size
          truth(op("le", [lower_14, middle_15])) &&
          truth(op("le", [middle_15, invoke(built("len"), [v_ip])]))
        }),
        "e1_command_packets_main guard 11",
      )
      ensure(
        !truth(
          op("and_", [
            call(built("int"), "from_bytes", [
              get(v_ip, slice(int(6L), int(8L), obj_none())),
              txt("big"),
            ]),
            int(16383L),
          ]),
        ),
        "e1_command_packets_main guard 12",
      )
      v_udp = get(v_ip, slice(v_header, v_size, obj_none()))
      ensure(
        truth(
          op("eq", [
            call(built("int"), "from_bytes", [
              get(v_udp, slice(int(4L), int(6L), obj_none())),
              txt("big"),
            ]),
            invoke(built("len"), [v_udp]),
          ]),
        ),
        "e1_command_packets_main guard 13",
      )
      v_data = get(v_udp, slice(int(8L), obj_none(), obj_none()))
      if truth(
          op("ne", [
            get(v_data, slice(obj_none(), int(4L), obj_none())),
            raw(b"\x52\x54\x50\x53"),
          ]),
        ) ||
        truth(
          op("ne", [get(v_data, slice(int(8L), int(20L), obj_none())), v_prefix]),
        ) {
        return ()
      }
      v_offset = int(20L)
      v_user_writers = invoke(built("set"), [])
      while truth(op("lt", [v_offset, invoke(built("len"), [v_data])])) {
        let unpacked_16 = unpack(
          call(dependency("struct"), "unpack_from", [
            txt("BB"),
            v_data,
            v_offset,
          ]),
          2,
        )
        v_tag = get(unpacked_16, int(0L))
        v_flags = get(unpacked_16, int(1L))
        v_endian = if truth(op("and_", [v_flags, int(1L)])) {
          txt("<")
        } else {
          txt(">")
        }
        v_length = get(
          call(dependency("struct"), "unpack_from", [
            op("add", [v_endian, txt("H")]),
            v_data,
            op("add", [v_offset, int(2L)]),
          ]),
          int(0L),
        )
        v_start = op("add", [v_offset, int(4L)])
        v_offset = if truth(v_length) {
          op("add", [v_start, v_length])
        } else {
          invoke(built("len"), [v_data])
        }
        ensure(
          truth(op("le", [v_offset, invoke(built("len"), [v_data])])),
          "e1_command_packets_main guard 14",
        )
        v_body = get(v_data, slice(v_start, v_offset, obj_none()))
        if truth(op("contains", [tuple([int(21L), int(22L)]), v_tag])) &&
          truth(op("ge", [invoke(built("len"), [v_body]), int(12L)])) &&
          truth(
            op("contains", [tuple([int(2L), int(3L)]), get(v_body, int(11L))]),
          ) {
          ignore(
            call(v_user_writers, "add", [
              get(v_body, slice(int(8L), int(12L), obj_none())),
            ]),
          )
        }
      }
      let cursor_17 = iterator(v_user_writers)
      while step(cursor_17) is Some(element_18) {
        v_entity = element_18
        e1_status_packets_status_samples(
          v_data,
          op("add", [v_prefix, v_entity]),
          element_20 => {
            let unpacked_21 = unpack(element_20, 3)
            v_sequence = get(unpacked_21, int(0L))
            v_stamp = get(unpacked_21, int(1L))
            v_payload = get(unpacked_21, int(2L))
            v_key = tuple([v_entity, v_sequence])
            if truth(op("contains", [v_seen, v_key])) {
              ensure(
                truth(
                  op("eq", [get(v_seen, v_key), tuple([v_stamp, v_payload])]),
                ),
                "conflicting retransmission",
              )
              v_duplicates = op("iadd", [v_duplicates, int(1L)])
              return ()
            }
            set(v_seen, v_key, tuple([v_stamp, v_payload]))
            if truth(op("lt", [invoke(built("len"), [v_payload]), int(16L)])) {
              v_mode = call(idl_set_mode(), "deserialize", [v_payload])
              ensure(
                truth(op("eq", [attr(v_mode, "mode"), int(2L)])),
                "e1_command_packets_main guard 15",
              )
              ignore(call(v_modes, "append", [attr(v_mode, "mode")]))
              ignore(
                call(v_entities, "setdefault", [
                  call(v_entity, "hex", []),
                  txt("mode"),
                ]),
              )
              ensure(
                truth(
                  op("eq", [
                    get(v_entities, call(v_entity, "hex", [])),
                    txt("mode"),
                  ]),
                ),
                "e1_command_packets_main guard 16",
              )
              return ()
            }
            v_command = call(idl_motor_cmd_array(), "deserialize", [v_payload])
            v_values = {
              let collection_22 = sequence([])
              let cursor_24 = iterator(attr(v_command, "motorcmds"))
              while step(cursor_24) is Some(item_23) {
                let v_m = item_23
                ignore(
                  call(collection_22, "append", [
                    call(dependency("dataclasses"), "asdict", [v_m]),
                  ]),
                )
              }
              collection_22
            }
            ensure(
              truth(op("eq", [invoke(built("len"), [v_values]), int(24L)])) &&
              truth(
                op("eq", [
                  {
                    let collection_25 = sequence([])
                    let cursor_27 = iterator(v_values)
                    while step(cursor_27) is Some(item_26) {
                      let v_m = item_26
                      ignore(
                        call(collection_25, "append", [
                          get(v_m, txt("motor_id")),
                        ]),
                      )
                    }
                    collection_25
                  },
                  invoke(built("list"), [invoke(built("range"), [int(24L)])]),
                ]),
              ),
              "e1_command_packets_main guard 17",
            )
            ensure(
              truth(
                op("eq", [
                  attr(attr(v_command, "controlcmd"), "action"),
                  int(11L),
                ]),
              ) &&
              truth(
                op("eq", [
                  invoke(built("list"), [
                    attr(attr(v_command, "controlcmd"), "axes"),
                  ]),
                  sequence([real(0.0), real(0.0)]),
                ]),
              ),
              "e1_command_packets_main guard 18",
            )
            if same(v_baseline, obj_none()) {
              v_baseline = v_values
              v_first = v_arrival
            }
            let cursor_28 = iterator(invoke(built("enumerate"), [v_values]))
            while step(cursor_28) is Some(element_29) {
              let unpacked_30 = unpack(element_29, 2)
              v_i = get(unpacked_30, int(0L))
              v_motor = get(unpacked_30, int(1L))
              ensure(
                truth(
                  invoke(built("all"), [
                    {
                      let collection_31 = sequence([])
                      let cursor_33 = iterator(
                        tuple([
                          txt("pos"),
                          txt("vel"),
                          txt("tau"),
                          txt("kp"),
                          txt("kd"),
                        ]),
                      )
                      while step(cursor_33) is Some(item_32) {
                        let v_k = item_32
                        ignore(
                          call(collection_31, "append", [
                            call(dependency("math"), "isfinite", [
                              get(v_motor, v_k),
                            ]),
                          ]),
                        )
                      }
                      collection_31
                    },
                  ]),
                ),
                "e1_command_packets_main guard 19",
              )
              if truth(op("eq", [get(v_receipt, txt("stage")), txt("hold")])) ||
                !truth(
                  op("contains", [
                    if truth(v_drums) {
                      tuple([int(3L), int(14L)])
                    } else {
                      tuple([int(3L)])
                    },
                    v_i,
                  ]),
                ) {
                if (
                    truth(v_position_hold) ||
                    truth(v_supported) ||
                    truth(v_actor_hold)
                  ) &&
                  truth(op("contains", [shadow_effort_validation_legs(), v_i])) {
                  ensure(
                    truth(
                      invoke(built("all"), [
                        {
                          let collection_34 = sequence([])
                          let cursor_36 = iterator(
                            tuple([
                              txt("motor_id"),
                              txt("pos"),
                              txt("vel"),
                              txt("kp"),
                              txt("kd"),
                            ]),
                          )
                          while step(cursor_36) is Some(item_35) {
                            let v_k = item_35
                            ignore(
                              call(collection_34, "append", [
                                flag(
                                  truth(
                                    op("eq", [
                                      get(v_motor, v_k),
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
                    "e1_command_packets_main guard 20",
                  )
                } else {
                  ensure(
                    truth(op("eq", [v_motor, get(v_baseline, v_i)])),
                    "non-elbow target changed on wire",
                  )
                }
              }
              let cursor_37 = iterator(
                tuple([txt("vel"), txt("tau"), txt("kp"), txt("kd")]),
              )
              while step(cursor_37) is Some(element_38) {
                v_field = element_38
                if (
                    truth(v_position_hold) ||
                    truth(v_supported) ||
                    truth(v_actor_hold)
                  ) &&
                  truth(op("contains", [shadow_effort_validation_legs(), v_i])) &&
                  truth(op("eq", [v_field, txt("tau")])) {
                  continue
                }
                ensure(
                  truth(
                    op("eq", [
                      get(v_motor, v_field),
                      get(get(v_baseline, v_i), v_field),
                    ]),
                  ),
                  "e1_command_packets_main guard 21",
                )
              }
            }
            if truth(v_position_hold) || truth(v_supported) {
              ensure(
                truth(
                  e1_command_packets_position_hold_wire_matches(
                    v_values,
                    v_stamp,
                    attr(v_command, "timestamp"),
                    v_proposals,
                  ),
                ),
                "wire position-hold frame lacks identical fresh admitted proposal",
              )
            }
            v_final = call(dependency("math"), "degrees", [
              op("sub", [
                get(get(v_values, int(3L)), txt("pos")),
                get(get(v_baseline, int(3L)), txt("pos")),
              ]),
            ])
            if truth(v_actor) {
              ensure(
                truth(
                  e1_command_packets_actor_wire_matches(
                    v_values,
                    v_stamp,
                    attr(v_command, "timestamp"),
                    v_proposals,
                  ),
                ),
                "wire actor frame has no identical fresh admitted proposal",
              )
              let cursor_39 = iterator(
                invoke(built("enumerate"), [tuple([int(3L), int(14L)])]),
              )
              while step(cursor_39) is Some(element_40) {
                let unpacked_41 = unpack(element_40, 2)
                v_side = get(unpacked_41, int(0L))
                v_slot = get(unpacked_41, int(1L))
                ensure(
                  {
                    let lower_42 = get(
                      get(get(v_profile, txt("adapter")), txt("lower_rad")),
                      v_side,
                    )
                    let middle_43 = get(get(v_values, v_slot), txt("pos"))
                    truth(op("le", [lower_42, middle_43])) &&
                    truth(
                      op("le", [
                        middle_43,
                        get(
                          get(get(v_profile, txt("adapter")), txt("upper_rad")),
                          v_side,
                        ),
                      ]),
                    )
                  },
                  "e1_command_packets_main guard 22",
                )
              }
            }
            if !truth(v_raised) && !truth(v_typing) && !truth(v_actor) {
              ensure(
                {
                  let lower_44 = op("sub", [
                    op("neg", [v_peak_degrees]),
                    real(1.0e-06),
                  ])
                  let middle_45 = v_final
                  truth(op("le", [lower_44, middle_45])) &&
                  truth(op("le", [middle_45, real(1.0e-06)]))
                },
                "e1_command_packets_main guard 23",
              )
            }
            let unpacked_46 = unpack(
              tuple([
                invoke(built("min"), [v_minimum, v_final]),
                invoke(built("max"), [v_maximum, v_final]),
              ]),
              2,
            )
            v_minimum = get(unpacked_46, int(0L))
            v_maximum = get(unpacked_46, int(1L))
            if truth(v_drums) {
              v_right_final = call(dependency("math"), "degrees", [
                op("sub", [
                  get(get(v_values, int(14L)), txt("pos")),
                  get(get(v_baseline, int(14L)), txt("pos")),
                ]),
              ])
              if !truth(v_raised) && !truth(v_typing) && !truth(v_actor) {
                ensure(
                  {
                    let lower_47 = op("sub", [
                      op("neg", [v_peak_degrees]),
                      real(1.0e-06),
                    ])
                    let middle_48 = v_right_final
                    truth(op("le", [lower_47, middle_48])) &&
                    truth(op("le", [middle_48, real(1.0e-06)]))
                  },
                  "e1_command_packets_main guard 24",
                )
                ensure(
                  truth(
                    op("lt", [
                      invoke(built("abs"), [op("mul", [v_final, v_right_final])]),
                      real(1.0e-08),
                    ]),
                  ),
                  "e1_command_packets_main guard 25",
                )
              }
              v_right_minimum = invoke(built("min"), [
                v_right_minimum, v_right_final,
              ])
              if truth(v_actor) {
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
                let value_49 = flag(false)
                v_lactive = value_49
                v_ractive = value_49
              } else if truth(v_typing) {
                let cursor_50 = iterator(
                  tuple([
                    tuple([int(3L), op("neg", [real(1.4477981791899937)])]),
                    tuple([int(14L), op("neg", [real(0.5434064639344343)])]),
                  ]),
                )
                while step(cursor_50) is Some(element_51) {
                  let unpacked_52 = unpack(element_51, 2)
                  v_slot = get(unpacked_52, int(0L))
                  v_target = get(unpacked_52, int(1L))
                  v_angle = get(get(v_values, v_slot), txt("pos"))
                  ensure(
                    {
                      let lower_53 = op("neg", [
                        call(dependency("math"), "radians", [int(130L)]),
                      ])
                      let middle_54 = v_angle
                      truth(op("le", [lower_53, middle_54])) &&
                      truth(op("le", [middle_54, int(0L)]))
                    },
                    "e1_command_packets_main guard 26",
                  )
                  ensure(
                    {
                      let lower_55 = op("sub", [
                        invoke(built("min"), [
                          get(get(v_baseline, v_slot), txt("pos")),
                          v_target,
                        ]),
                        real(1.0e-09),
                      ])
                      let middle_56 = v_angle
                      truth(op("le", [lower_55, middle_56])) &&
                      truth(
                        op("le", [
                          middle_56,
                          op("add", [
                            invoke(built("max"), [
                              get(get(v_baseline, v_slot), txt("pos")),
                              v_target,
                            ]),
                            real(1.0e-09),
                          ]),
                        ]),
                      )
                    },
                    "e1_command_packets_main guard 27",
                  )
                }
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
                let value_57 = flag(false)
                v_lactive = value_57
                v_ractive = value_57
              } else if truth(v_raised) {
                let unpacked_58 = unpack(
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
                v_la = get(unpacked_58, int(0L))
                v_ra = get(unpacked_58, int(1L))
                v_left_absolute_min = invoke(built("min"), [
                  v_left_absolute_min, v_la,
                ])
                v_right_absolute_min = invoke(built("min"), [
                  v_right_absolute_min, v_ra,
                ])
                ensure(
                  {
                    let lower_59 = op("sub", [
                      invoke(built("min"), [
                        op("neg", [int(90L)]),
                        call(dependency("math"), "degrees", [
                          get(get(v_baseline, int(3L)), txt("pos")),
                        ]),
                      ]),
                      real(1.0e-06),
                    ])
                    let middle_60 = v_la
                    truth(op("le", [lower_59, middle_60])) &&
                    truth(
                      op("le", [
                        middle_60,
                        op("add", [
                          invoke(built("max"), [
                            op("neg", [int(60L)]),
                            call(dependency("math"), "degrees", [
                              get(get(v_baseline, int(3L)), txt("pos")),
                            ]),
                          ]),
                          real(1.0e-06),
                        ]),
                      ]),
                    )
                  },
                  "e1_command_packets_main guard 28",
                )
                ensure(
                  {
                    let lower_61 = op("sub", [
                      invoke(built("min"), [
                        op("neg", [int(90L)]),
                        call(dependency("math"), "degrees", [
                          get(get(v_baseline, int(14L)), txt("pos")),
                        ]),
                      ]),
                      real(1.0e-06),
                    ])
                    let middle_62 = v_ra
                    truth(op("le", [lower_61, middle_62])) &&
                    truth(
                      op("le", [
                        middle_62,
                        op("add", [
                          invoke(built("max"), [
                            op("neg", [int(60L)]),
                            call(dependency("math"), "degrees", [
                              get(get(v_baseline, int(14L)), txt("pos")),
                            ]),
                          ]),
                          real(1.0e-06),
                        ]),
                      ]),
                    )
                  },
                  "e1_command_packets_main guard 29",
                )
                v_raised_seen = {
                  let candidate_63 = v_raised_seen
                  if !truth(candidate_63) {
                    let candidate_64 = flag(
                      truth(
                        op("lt", [
                          invoke(built("abs"), [op("add", [v_la, int(90L)])]),
                          real(1.0e-08),
                        ]),
                      ),
                    )
                    if truth(candidate_64) {
                      flag(
                        truth(
                          op("lt", [
                            invoke(built("abs"), [op("add", [v_ra, int(90L)])]),
                            real(1.0e-08),
                          ]),
                        ),
                      )
                    } else {
                      candidate_64
                    }
                  } else {
                    candidate_63
                  }
                }
                v_lactive = {
                  let candidate_65 = v_raised_seen
                  if truth(candidate_65) {
                    let candidate_66 = flag(
                      truth(
                        op("lt", [
                          invoke(built("abs"), [op("add", [v_ra, int(90L)])]),
                          real(1.0e-08),
                        ]),
                      ),
                    )
                    if truth(candidate_66) {
                      flag(truth(op("gt", [v_la, op("neg", [int(75L)])])))
                    } else {
                      candidate_66
                    }
                  } else {
                    candidate_65
                  }
                }
                v_ractive = {
                  let candidate_67 = v_raised_seen
                  if truth(candidate_67) {
                    let candidate_68 = flag(
                      truth(
                        op("lt", [
                          invoke(built("abs"), [op("add", [v_la, int(90L)])]),
                          real(1.0e-08),
                        ]),
                      ),
                    )
                    if truth(candidate_68) {
                      flag(truth(op("gt", [v_ra, op("neg", [int(75L)])])))
                    } else {
                      candidate_68
                    }
                  } else {
                    candidate_67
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
                v_lactive = flag(
                  truth(
                    op("lt", [
                      v_final,
                      op("truediv", [op("neg", [v_peak_degrees]), int(2L)]),
                    ]),
                  ),
                )
                v_ractive = flag(
                  truth(
                    op("lt", [
                      v_right_final,
                      op("truediv", [op("neg", [v_peak_degrees]), int(2L)]),
                    ]),
                  ),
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
            v_last = v_arrival
            v_motors = op("iadd", [v_motors, int(1L)])
            ignore(
              call(v_entities, "setdefault", [
                call(v_entity, "hex", []),
                txt("motor"),
              ]),
            )
            ensure(
              truth(
                op("eq", [
                  get(v_entities, call(v_entity, "hex", [])),
                  txt("motor"),
                ]),
              ),
              "e1_command_packets_main guard 30",
            )
          },
        )
      }
    })
  })
  if truth(v_expect_empty) {
    ensure(
      truth(op("eq", [v_motors, int(0L)])) &&
      truth(op("eq", [v_modes, sequence([])])) &&
      truth(op("eq", [v_entities, dict([])])),
      "unexpected command DATA",
    )
  } else {
    ensure(
      truth(op("gt", [v_motors, int(0L)])) &&
      truth(op("eq", [v_modes, sequence([int(2L)])])) &&
      truth(
        op("eq", [
          invoke(built("sorted"), [call(v_entities, "values", [])]),
          sequence([txt("mode"), txt("motor")]),
        ]),
      ),
      "e1_command_packets_main guard 31",
    )
    if truth(v_actor) &&
      truth(op("eq", [get(v_receipt, txt("result")), txt("stage complete")])) {
      ensure(
        truth(op("eq", [v_final, int(0L)])) &&
        truth(op("eq", [v_right_final, int(0L)])),
        "completed actor wire targets did not return exactly",
      )
    }
    if truth(v_supported) &&
      truth(op("eq", [get(v_receipt, txt("result")), txt("stage complete")])) {
      ensure(
        truth(op("eq", [v_final, int(0L)])),
        "e1_command_packets_main guard 32",
      )
    }
  }
  v_report = dict([
    (txt("passed"), flag(true)),
    (
      txt("source"),
      txt("outbound captured RTPS DATA decoded with exact CDR types"),
    ),
    (txt("command_owner_prefix"), call(v_prefix, "hex", [])),
    (txt("motor_samples"), v_motors),
    (txt("motor_records_checked"), op("mul", [v_motors, int(24L)])),
    (txt("mode_requests"), v_modes),
    (txt("duplicate_retransmissions"), v_duplicates),
    (txt("writer_entities"), v_entities),
    (
      txt("duration_ms"),
      if same(v_first, obj_none()) {
        obj_none()
      } else {
        op("truediv", [op("sub", [v_last, v_first]), real(1000000.0)])
      },
    ),
    (txt("expected_no_commands"), v_expect_empty),
    (txt("action"), if !truth(v_motors) { obj_none() } else { int(11L) }),
    (
      txt("axes"),
      if !truth(v_motors) {
        obj_none()
      } else {
        sequence([int(0L), int(0L)])
      },
    ),
    (
      txt("max_fixed_target_change_deg"),
      if truth(v_motors) {
        int(0L)
      } else {
        obj_none()
      },
    ),
    (
      txt("elbow_min_offset_deg"),
      if truth(v_motors) {
        v_minimum
      } else {
        obj_none()
      },
    ),
    (
      txt("elbow_max_offset_deg"),
      if truth(v_motors) {
        v_maximum
      } else {
        obj_none()
      },
    ),
    (
      txt("elbow_final_offset_deg"),
      if truth(v_motors) {
        v_final
      } else {
        obj_none()
      },
    ),
    (txt("right_min_offset_deg"), v_right_minimum),
    (txt("right_final_offset_deg"), v_right_final),
    (txt("left_strokes"), v_left_strokes),
    (txt("right_strokes"), v_right_strokes),
    (txt("left_absolute_min"), v_left_absolute_min),
    (txt("right_absolute_min"), v_right_absolute_min),
    (txt("left_drop"), v_left_drop),
    (txt("right_drop"), v_right_drop),
    (txt("physical_handback_verified"), flag(false)),
    (
      txt("wire_frames_matched_to_fresh_actor_proposals"),
      if truth(v_actor) && !truth(v_expect_empty) {
        v_motors
      } else {
        obj_none()
      },
    ),
    (
      txt("wire_frames_matched_to_fresh_position_hold_proposals"),
      if truth(v_position_hold) && !truth(v_expect_empty) {
        v_motors
      } else {
        obj_none()
      },
    ),
    (
      txt("wire_frames_matched_to_fresh_supported_elbow_proposals"),
      if truth(v_supported) && !truth(v_expect_empty) {
        v_motors
      } else {
        obj_none()
      },
    ),
    (
      txt("stage_completed"),
      flag(
        truth(op("eq", [get(v_receipt, txt("result")), txt("stage complete")])),
      ),
    ),
  ])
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
