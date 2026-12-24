///|
fn receive_save(v_path : V, v_value : V) -> V raise {
  let mut v_temporary = obj_none()
  v_temporary = call(v_path, "with_suffix", [txt(".tmp")])
  ignore(
    call(v_temporary, "write_text", [
      call(
        dependency("json"),
        "dumps",
        [v_value],
        kw=fields([
          ("allow_nan", flag(false)),
          ("separators", tuple([txt(","), txt(":")])),
        ]),
      ),
    ]),
  )
  ignore(call(dependency("os"), "replace", [v_temporary, v_path]))
  obj_none()
}

///|
fn stream_event(event : V) -> Unit raise {
  ignore(
    invoke(
      built("print"),
      [call(dependency("json"), "dumps", [event])],
      kw=fields([("flush", flag(true))]),
    ),
  )
}

///|
fn receive_main(camera~ : Bool, stream? : String) -> V raise {
  let mut v_out = obj_none()
  let mut v_mapping = obj_none()
  let mut v_participant = obj_none()
  let mut v_reader = obj_none()
  let mut v_discovery = obj_none()
  let mut v_end = obj_none()
  let mut v_endpoint = obj_none()
  let mut v_schema = obj_none()
  let mut _discard = obj_none()
  let mut v_partition = obj_none()
  let mut v_subscriber = obj_none()
  let mut v_baseline = obj_none()
  let mut v_orientation0 = obj_none()
  let mut v_stamp = obj_none()
  let mut v_last_write = obj_none()
  let mut v_samples = obj_none()
  let mut v_sample = obj_none()
  let mut v_state = obj_none()
  let mut v_motors = obj_none()
  let mut v_q = obj_none()
  let mut v_orientation = obj_none()
  v_out = call(dependency("pathlib"), "Path", [
    get(attr(dependency("sys"), "argv"), int(1L)),
  ])
  ignore(
    call(
      v_out,
      "mkdir",
      [],
      kw=fields([("parents", flag(true)), ("exist_ok", flag(true))]),
    ),
  )
  v_mapping = call(dependency("json"), "loads", [
    call(
      call(
        call(dependency("pathlib"), "Path", [deployment_file()]),
        "with_name",
        [txt("e1-joints.json")],
      ),
      "read_text",
      [],
    ),
  ])
  ensure(
    truth(op("eq", [invoke(built("len"), [v_mapping]), int(23L)])) &&
    truth(
      op("eq", [
        invoke(built("set"), [call(v_mapping, "values", [])]),
        invoke(built("set"), [invoke(built("range"), [int(23L)])]),
      ]),
    ),
    "receive_main guard 1",
  )
  ignore(receive_save(op("truediv", [v_out, txt("joint-map.json")]), v_mapping))
  v_participant = invoke(
    attr(dependency("cyclonedds.domain"), "DomainParticipant"),
    [int(0L)],
  )
  v_reader = obj_none()
  protect(
    () => {
      v_discovery = invoke(
        attr(dependency("cyclonedds.builtin"), "BuiltinDataReader"),
        [
          v_participant,
          attr(dependency("cyclonedds.builtin"), "BuiltinTopicDcpsPublication"),
        ],
      )
      v_end = op("add", [call(dependency("time"), "monotonic", []), int(25L)])
      while same(v_reader, obj_none()) &&
            truth(op("lt", [call(dependency("time"), "monotonic", []), v_end])) {
        let cursor_1 = iterator(call(v_discovery, "take", [int(32L)]))
        while step(cursor_1) is Some(element_2) {
          v_endpoint = element_2
          if !truth(attr(attr(v_endpoint, "sample_info"), "valid_data")) ||
            truth(
              op("ne", [
                attr(v_endpoint, "topic_name"),
                txt("Robot_Status_Topic"),
              ]),
            ) ||
            !truth(attr(v_endpoint, "type_id")) {
            continue
          }
          let unpacked_3 = unpack(
            invoke(
              attr(dependency("cyclonedds.dynamic"), "get_types_for_typeid"),
              [
                v_participant,
                attr(v_endpoint, "type_id"),
                invoke(
                  attr(dependency("cyclonedds.util"), "duration"),
                  [],
                  kw=fields([("seconds", int(4L))]),
                ),
              ],
            ),
            2,
          )
          v_schema = get(unpacked_3, int(0L))
          _discard = get(unpacked_3, int(1L))
          v_partition = get(
            attr(v_endpoint, "qos"),
            attr(attr(dependency("cyclonedds.qos"), "Policy"), "Partition"),
          )
          v_subscriber = invoke(
            attr(dependency("cyclonedds.sub"), "Subscriber"),
            [v_participant],
            kw=fields([
              (
                "qos",
                if truth(v_partition) {
                  invoke(attr(dependency("cyclonedds.qos"), "Qos"), [
                    v_partition,
                  ])
                } else {
                  obj_none()
                },
              ),
            ]),
          )
          v_reader = invoke(attr(dependency("cyclonedds.sub"), "DataReader"), [
            v_subscriber,
            invoke(attr(dependency("cyclonedds.topic"), "Topic"), [
              v_participant,
              attr(v_endpoint, "topic_name"),
              v_schema,
            ]),
          ])
          if stream is Some(link) {
            stream_event(
              fields([
                ("kind", txt("joint-map")),
                ("interface", txt(link)),
                ("ids", v_mapping),
              ]),
            )
          } else {
            ignore(
              invoke(
                built("print"),
                [txt("Subscribed read-only E1 status")],
                kw=fields([("flush", flag(true))]),
              ),
            )
          }
          break
        }
        ignore(call(dependency("time"), "sleep", [real(0.015)]))
      }
      if same(v_reader, obj_none()) {
        raise @bridge.Dependency(
          invoke(built("RuntimeError"), [txt("status publisher unavailable")]),
        )
      }
      let value_4 = obj_none()
      v_baseline = value_4
      v_orientation0 = value_4
      v_stamp = int(0L)
      v_last_write = real(0.0)
      let started = call(dependency("time"), "monotonic", [])
      while true {
        ignore(call(dependency("time"), "sleep", [real(0.02)]))
        v_samples = {
          let collection_5 = sequence([])
          let cursor_7 = iterator(call(v_reader, "take", [int(64L)]))
          while step(cursor_7) is Some(item_6) {
            let v_s = item_6
            if truth(attr(attr(v_s, "sample_info"), "valid_data")) &&
              truth(
                op("gt", [
                  attr(attr(v_s, "sample_info"), "source_timestamp"),
                  v_stamp,
                ]),
              ) {
              ignore(call(collection_5, "append", [v_s]))
            }
          }
          collection_5
        }
        if !truth(v_samples) {
          if stream is Some(link) {
            // Preserve the follower's feedback expiry on a direct pipe.
            let last = if truth(v_last_write) { v_last_write } else { started }
            if truth(
                op("ge", [
                  op("sub", [call(dependency("time"), "monotonic", []), last]),
                  real(0.8),
                ]),
              ) {
              stream_event(
                fields([
                  ("kind", txt("disconnected")),
                  ("interface", txt(link)),
                  ("reason", txt("no-fresh-feedback")),
                ]),
              )
              break
            }
          }
          continue
        }
        v_sample = invoke(
          built("max"),
          [v_samples],
          kw=fields([
            (
              "key",
              callback((args, _) => {
                let v_s = get(args, int(0L))
                attr(attr(v_s, "sample_info"), "source_timestamp")
              }),
            ),
          ]),
        )
        v_stamp = attr(attr(v_sample, "sample_info"), "source_timestamp")
        v_state = call(dependency("dataclasses"), "asdict", [v_sample])
        v_motors = get(get(v_state, txt("motorstatearray")), txt("motorstates"))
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
                    call(collection_8, "append", [get(v_m, txt("motor_id"))]),
                  )
                }
                collection_8
              },
              invoke(built("list"), [invoke(built("range"), [int(24L)])]),
            ]),
          ),
          "receive_main guard 2",
        )
        v_q = {
          let collection_11 = sequence([])
          let cursor_13 = iterator(call(v_mapping, "values", []))
          while step(cursor_13) is Some(item_12) {
            let v_i = item_12
            ignore(
              call(collection_11, "append", [
                get(get(v_motors, v_i), txt("pos")),
              ]),
            )
          }
          collection_11
        }
        v_orientation = get(get(v_state, txt("imudata")), txt("ori"))
        if !truth(
            invoke(built("all"), [
              {
                let collection_14 = sequence([])
                let cursor_16 = iterator(
                  op("add", [v_q, invoke(built("list"), [v_orientation])]),
                )
                while step(cursor_16) is Some(item_15) {
                  let v_x = item_15
                  ignore(
                    call(collection_14, "append", [
                      call(dependency("math"), "isfinite", [v_x]),
                    ]),
                  )
                }
                collection_14
              },
            ]),
          ) {
          continue
        }
        if same(v_baseline, obj_none()) {
          v_baseline = call(v_q, "copy", [])
          v_orientation0 = invoke(built("list"), [v_orientation])
        }
        // The camera consumer pairs 30 Hz pictures against this reader's
        // existing 20 ms samples. Publish each new sample for that consumer
        // while keeping the ordinary mirror's 80 ms write interval.
        if camera ||
          truth(
            op("ge", [
              op("sub", [
                call(dependency("time"), "monotonic", []),
                v_last_write,
              ]),
              real(0.08),
            ]),
          ) {
          let latest = op("truediv", [v_out, txt("latest.json")])
          let sample = fields([
            ("source_ns", invoke(built("str"), [v_stamp])),
            ("names", invoke(built("list"), [v_mapping])),
            ("q", v_q),
            ("ori", v_orientation),
            ("baseline", v_baseline),
            ("baseline_ori", v_orientation0),
          ])
          ignore(receive_save(latest, sample))
          if stream is Some(_) {
            let stamp = attr(call(latest, "stat", []), "st_mtime_ns")
            stream_event(
              fields([
                ("mirror_ms", op("floordiv", [stamp, int(1000000L)])),
                ("status", sample),
              ]),
            )
          }
          v_last_write = call(dependency("time"), "monotonic", [])
        }
      }
    },
    () => ignore(call(v_participant, "__del__", [])),
  )
  obj_none()
}
