///|
fn e1_status_packets_ethernet_packets(
  v_stream : V,
  emit : (V) -> Unit raise,
) -> Unit raise {
  let mut v_header = obj_none()
  let mut v_formats = obj_none()
  let mut v_endian = obj_none()
  let mut v_scale = obj_none()
  let mut v_major = obj_none()
  let mut v_minor = obj_none()
  let mut _discard = obj_none()
  let mut v_link = obj_none()
  let mut v_record = obj_none()
  let mut v_sec = obj_none()
  let mut v_fraction = obj_none()
  let mut v_length = obj_none()
  let mut v_original = obj_none()
  let mut v_frame = obj_none()
  v_header = call(v_stream, "read", [int(24L)])
  if truth(op("ne", [invoke(built("len"), [v_header]), int(24L)])) {
    raise @bridge.Dependency(
      invoke(built("ValueError"), [txt("missing pcap header")]),
    )
  }
  v_formats = dict([
    (
      call(built("bytes"), "fromhex", [txt("d4c3b2a1")]),
      tuple([txt("<"), int(1000L)]),
    ),
    (
      call(built("bytes"), "fromhex", [txt("a1b2c3d4")]),
      tuple([txt(">"), int(1000L)]),
    ),
    (
      call(built("bytes"), "fromhex", [txt("4d3cb2a1")]),
      tuple([txt("<"), int(1L)]),
    ),
    (
      call(built("bytes"), "fromhex", [txt("a1b23c4d")]),
      tuple([txt(">"), int(1L)]),
    ),
  ])
  let unpacked_1 = unpack(
    get(v_formats, get(v_header, slice(obj_none(), int(4L), obj_none()))),
    2,
  )
  v_endian = get(unpacked_1, int(0L))
  v_scale = get(unpacked_1, int(1L))
  let unpacked_2 = unpack(
    call(dependency("struct"), "unpack_from", [
      op("add", [v_endian, txt("HHIIII")]),
      v_header,
      int(4L),
    ]),
    6,
  )
  v_major = get(unpacked_2, int(0L))
  v_minor = get(unpacked_2, int(1L))
  _discard = get(unpacked_2, int(2L))
  _discard = get(unpacked_2, int(3L))
  _discard = get(unpacked_2, int(4L))
  v_link = get(unpacked_2, int(5L))
  if truth(
      op("ne", [
        tuple([v_major, v_minor, v_link]),
        tuple([int(2L), int(4L), int(1L)]),
      ]),
    ) {
    raise @bridge.Dependency(
      invoke(built("ValueError"), [txt("expected Ethernet pcap 2.4")]),
    )
  }
  while truth(
          {
            v_record = call(v_stream, "read", [int(16L)])
            v_record
          },
        ) {
    let unpacked_3 = unpack(
      call(dependency("struct"), "unpack", [
        op("add", [v_endian, txt("IIII")]),
        v_record,
      ]),
      4,
    )
    v_sec = get(unpacked_3, int(0L))
    v_fraction = get(unpacked_3, int(1L))
    v_length = get(unpacked_3, int(2L))
    v_original = get(unpacked_3, int(3L))
    if truth(op("ne", [v_original, v_length])) ||
      truth(op("gt", [v_length, int(262144L)])) ||
      truth(
        op("ge", [
          op("mul", [v_fraction, v_scale]),
          op("pow", [int(10L), int(9L)]),
        ]),
      ) {
      raise @bridge.Dependency(
        invoke(built("ValueError"), [txt("invalid or truncated pcap record")]),
      )
    }
    v_frame = call(v_stream, "read", [v_length])
    if truth(op("ne", [invoke(built("len"), [v_frame]), v_length])) {
      raise @bridge.Dependency(
        invoke(built("ValueError"), [txt("incomplete Ethernet frame")]),
      )
    }
    emit(
      tuple([
        op("add", [
          op("mul", [v_sec, op("pow", [int(10L), int(9L)])]),
          op("mul", [v_fraction, v_scale]),
        ]),
        v_frame,
      ]),
    )
  }
}

///|
fn e1_status_packets_rtps_payload(v_frame : V, v_addresses : V) -> V raise {
  let mut v_ip = obj_none()
  let mut v_header_size = obj_none()
  let mut v_size = obj_none()
  let mut v_udp = obj_none()
  let mut v_data = obj_none()
  let mut v_pseudo = obj_none()
  let mut v_total = obj_none()
  if truth(
      op("ne", [
        get(v_frame, slice(int(12L), int(14L), obj_none())),
        raw(b"\x08\x00"),
      ]),
    ) {
    return obj_none()
  }
  v_ip = get(v_frame, slice(int(14L), obj_none(), obj_none()))
  if truth(
      op("ne", [get(v_ip, slice(int(12L), int(20L), obj_none())), v_addresses]),
    ) ||
    truth(op("ne", [get(v_ip, int(9L)), int(17L)])) {
    return obj_none()
  }
  v_header_size = op("mul", [
    op("and_", [get(v_ip, int(0L)), int(15L)]),
    int(4L),
  ])
  v_size = call(built("int"), "from_bytes", [
    get(v_ip, slice(int(2L), int(4L), obj_none())),
    txt("big"),
  ])
  if truth(op("ne", [op("rshift", [get(v_ip, int(0L)), int(4L)]), int(4L)])) ||
    truth(op("lt", [v_header_size, int(20L)])) ||
    !({
      let lower_1 = op("add", [v_header_size, int(8L)])
      let middle_2 = v_size
      truth(op("le", [lower_1, middle_2])) &&
      truth(op("le", [middle_2, invoke(built("len"), [v_ip])]))
    }) {
    raise @bridge.Dependency(
      invoke(built("ValueError"), [txt("invalid IPv4 length")]),
    )
  }
  if truth(
      op("and_", [
        call(built("int"), "from_bytes", [
          get(v_ip, slice(int(6L), int(8L), obj_none())),
          txt("big"),
        ]),
        int(16383L),
      ]),
    ) {
    raise @bridge.Dependency(
      invoke(built("ValueError"), [txt("fragmented status traffic")]),
    )
  }
  v_udp = get(v_ip, slice(v_header_size, v_size, obj_none()))
  v_data = get(v_udp, slice(int(8L), obj_none(), obj_none()))
  if truth(
      op("ne", [
        get(v_data, slice(obj_none(), int(4L), obj_none())),
        raw(b"\x52\x54\x50\x53"),
      ]),
    ) {
    return obj_none()
  }
  if truth(op("lt", [invoke(built("len"), [v_data]), int(20L)])) ||
    truth(
      op("ne", [
        call(built("int"), "from_bytes", [
          get(v_udp, slice(int(4L), int(6L), obj_none())),
          txt("big"),
        ]),
        invoke(built("len"), [v_udp]),
      ]),
    ) {
    raise @bridge.Dependency(
      invoke(built("ValueError"), [txt("invalid RTPS datagram")]),
    )
  }
  v_pseudo = op("add", [
    op("add", [
      op("add", [v_addresses, raw(b"\x00\x11")]),
      get(v_udp, slice(int(4L), int(6L), obj_none())),
    ]),
    v_udp,
  ])
  if truth(op("mod", [invoke(built("len"), [v_pseudo]), int(2L)])) {
    v_pseudo = op("iadd", [v_pseudo, raw(b"\x00")])
  }
  v_total = invoke(built("sum"), [
    call(dependency("struct"), "unpack", [
      invoke(attr(txt(""), "join"), [
        sequence([
          txt("!"),
          invoke(built("str"), [
            op("floordiv", [invoke(built("len"), [v_pseudo]), int(2L)]),
          ]),
          txt("H"),
        ]),
      ]),
      v_pseudo,
    ]),
  ])
  while truth(op("rshift", [v_total, int(16L)])) {
    v_total = op("add", [
      op("and_", [v_total, int(65535L)]),
      op("rshift", [v_total, int(16L)]),
    ])
  }
  if truth(
      op("eq", [
        get(v_udp, slice(int(6L), int(8L), obj_none())),
        raw(b"\x00\x00"),
      ]),
    ) ||
    truth(op("ne", [v_total, int(65535L)])) {
    raise @bridge.Dependency(
      invoke(built("ValueError"), [txt("invalid E1 UDP checksum")]),
    )
  }
  return v_data
}

///|
fn e1_status_packets_status_samples(
  v_data : V,
  v_writer : V,
  emit : (V) -> Unit raise,
) -> Unit raise {
  let mut v_offset = obj_none()
  let mut v_stamp = obj_none()
  let mut v_tag = obj_none()
  let mut v_flags = obj_none()
  let mut v_endian = obj_none()
  let mut v_size = obj_none()
  let mut v_start = obj_none()
  let mut v_body = obj_none()
  let mut v_sec = obj_none()
  let mut v_frac = obj_none()
  let mut v_high = obj_none()
  let mut v_low = obj_none()
  let mut v_payload_at = obj_none()
  if truth(
      op("ne", [
        get(v_data, slice(int(8L), int(20L), obj_none())),
        get(v_writer, slice(obj_none(), int(12L), obj_none())),
      ]),
    ) {
    return ()
  }
  v_offset = int(20L)
  v_stamp = obj_none()
  while truth(op("lt", [v_offset, invoke(built("len"), [v_data])])) {
    let unpacked_1 = unpack(
      call(dependency("struct"), "unpack_from", [txt("BB"), v_data, v_offset]),
      2,
    )
    v_tag = get(unpacked_1, int(0L))
    v_flags = get(unpacked_1, int(1L))
    v_endian = if truth(op("and_", [v_flags, int(1L)])) {
      txt("<")
    } else {
      txt(">")
    }
    v_size = get(
      call(dependency("struct"), "unpack_from", [
        op("add", [v_endian, txt("H")]),
        v_data,
        op("add", [v_offset, int(2L)]),
      ]),
      int(0L),
    )
    v_start = op("add", [v_offset, int(4L)])
    v_offset = if truth(v_size) {
      op("add", [v_start, v_size])
    } else {
      invoke(built("len"), [v_data])
    }
    if truth(op("gt", [v_offset, invoke(built("len"), [v_data])])) {
      raise @bridge.Dependency(
        invoke(built("ValueError"), [txt("invalid RTPS submessage length")]),
      )
    }
    v_body = get(v_data, slice(v_start, v_offset, obj_none()))
    if truth(op("eq", [v_tag, int(9L)])) {
      if truth(op("and_", [v_flags, int(2L)])) {
        v_stamp = obj_none()
      } else {
        let unpacked_2 = unpack(
          call(dependency("struct"), "unpack", [
            op("add", [v_endian, txt("iI")]),
            v_body,
          ]),
          2,
        )
        v_sec = get(unpacked_2, int(0L))
        v_frac = get(unpacked_2, int(1L))
        v_stamp = op("add", [
          op("mul", [v_sec, op("pow", [int(10L), int(9L)])]),
          op("rshift", [
            op("add", [
              op("mul", [v_frac, op("pow", [int(10L), int(9L)])]),
              op("lshift", [int(1L), int(31L)]),
            ]),
            int(32L),
          ]),
        ])
      }
    }
    if truth(op("contains", [tuple([int(21L), int(22L)]), v_tag])) &&
      truth(
        op("eq", [
          get(v_body, slice(int(8L), int(12L), obj_none())),
          get(v_writer, slice(int(12L), obj_none(), obj_none())),
        ]),
      ) {
      if truth(op("ne", [v_tag, int(21L)])) ||
        truth(op("ne", [v_flags, int(5L)])) ||
        truth(op("lt", [invoke(built("len"), [v_body]), int(20L)])) ||
        same(v_stamp, obj_none()) {
        raise @bridge.Dependency(
          invoke(built("ValueError"), [txt("unsupported E1 DATA encoding")]),
        )
      }
      let unpacked_3 = unpack(
        call(dependency("struct"), "unpack_from", [txt("<iI"), v_body, int(12L)]),
        2,
      )
      v_high = get(unpacked_3, int(0L))
      v_low = get(unpacked_3, int(1L))
      v_payload_at = op("add", [
        int(4L),
        get(
          call(dependency("struct"), "unpack_from", [txt("<H"), v_body, int(2L)]),
          int(0L),
        ),
      ])
      if truth(op("lt", [v_payload_at, int(20L)])) ||
        truth(op("gt", [v_payload_at, invoke(built("len"), [v_body])])) {
        raise @bridge.Dependency(
          invoke(built("ValueError"), [txt("invalid E1 payload offset")]),
        )
      }
      emit(
        tuple([
          op("add", [op("lshift", [v_high, int(32L)]), v_low]),
          v_stamp,
          get(v_body, slice(v_payload_at, obj_none(), obj_none())),
        ]),
      )
    }
  }
}

///|
/// Preserve every motor's reported torque alongside raw position/velocity.
/// 
///     Reported torque is not the factory controller's commanded holding effort.
///     A stream of zero values must not be treated as verified zero load.
///     
fn e1_status_packets_motor_packet(
  v_values : V,
  v_seq : V,
  v_arrival : V,
  v_stamp : V,
) -> V raise {
  let mut v_ids = obj_none()
  let mut v_packet = obj_none()
  v_ids = invoke(built("list"), [
    invoke(built("map"), [
      built("int"),
      get(v_values, slice(obj_none(), int(144L), int(6L))),
    ]),
  ])
  if truth(
      op("ne", [
        v_ids,
        invoke(built("list"), [invoke(built("range"), [int(24L)])]),
      ]),
    ) {
    raise @bridge.Dependency(
      invoke(built("ValueError"), [txt("invalid SDK motor IDs")]),
    )
  }
  v_packet = invoke(
    built("dict"),
    [],
    kw=fields([
      ("seq", v_seq),
      ("arrival_ns", invoke(built("str"), [v_arrival])),
      ("source_ns", invoke(built("str"), [v_stamp])),
      (
        "q",
        invoke(built("list"), [
          get(v_values, slice(int(1L), int(144L), int(6L))),
        ]),
      ),
      (
        "qd",
        invoke(built("list"), [
          get(v_values, slice(int(2L), int(144L), int(6L))),
        ]),
      ),
      (
        "tau",
        invoke(built("list"), [
          get(v_values, slice(int(3L), int(144L), int(6L))),
        ]),
      ),
      (
        "error",
        invoke(built("list"), [
          invoke(built("map"), [
            built("int"),
            get(v_values, slice(int(4L), int(144L), int(6L))),
          ]),
        ]),
      ),
    ]),
  )
  if !truth(
      invoke(built("all"), [
        {
          let collection_1 = sequence([])
          let cursor_3 = iterator(tuple([txt("q"), txt("qd"), txt("tau")]))
          while step(cursor_3) is Some(item_2) {
            let v_name = item_2
            let cursor_5 = iterator(get(v_packet, v_name))
            while step(cursor_5) is Some(item_4) {
              let v_x = item_4
              ignore(
                call(collection_1, "append", [
                  call(dependency("math"), "isfinite", [v_x]),
                ]),
              )
            }
          }
          collection_1
        },
      ]),
    ) {
    raise @bridge.Dependency(
      invoke(built("ValueError"), [txt("nonfinite motor telemetry")]),
    )
  }
  return tuple([v_ids, v_packet])
}

///|
fn e1_status_packets_main() -> V raise {
  let mut v_parser = obj_none()
  let mut v_args = obj_none()
  let mut v_writer = obj_none()
  let mut v_addresses = obj_none()
  let mut v_decode = obj_none()
  let mut v_values = obj_none()
  let mut v_error = obj_none()
  let mut v_mirror_dir = obj_none()
  let mut v_joint_map = obj_none()
  let mut v_mirror = obj_none()
  let mut v_baseline = obj_none()
  let mut v_baseline_ori = obj_none()
  let mut v_last_mirror = obj_none()
  let mut v_samples = obj_none()
  let mut v_arrival = obj_none()
  let mut v_frame = obj_none()
  let mut v_data = obj_none()
  let mut v_seq = obj_none()
  let mut v_stamp = obj_none()
  let mut v_payload = obj_none()
  let mut v_ids = obj_none()
  let mut v_packet = obj_none()
  let mut v_positions = obj_none()
  let mut v_orientation = obj_none()
  let mut v_pose = obj_none()
  v_parser = call(
    dependency("argparse"),
    "ArgumentParser",
    [],
    kw=fields([
      (
        "description",
        txt(
          "Decode incoming Atlas E1 status packets from an Ethernet pcap on stdin.\n\nOutput is one SDK-ordered status line per DDS sample. The only SDK symbol\ncalled here consumes serialized bytes. This process opens no network socket.\n",
        ),
      ),
    ]),
  )
  ignore(call(v_parser, "add_argument", [txt("library")]))
  ignore(
    call(
      v_parser,
      "add_argument",
      [txt("writer_guid")],
      kw=fields([("help", txt("32 hex digits from the verified status writer"))]),
    ),
  )
  ignore(
    call(
      v_parser,
      "add_argument",
      [txt("--source")],
      kw=fields([("default", txt("192.168.55.102"))]),
    ),
  )
  ignore(
    call(
      v_parser,
      "add_argument",
      [txt("--destination")],
      kw=fields([("default", txt("192.168.55.101"))]),
    ),
  )
  ignore(
    call(
      v_parser,
      "add_argument",
      [txt("--mirror-dir")],
      kw=fields([
        (
          "help",
          txt("update the local read-only pose relay from decoded packets"),
        ),
      ]),
    ),
  )
  v_args = call(v_parser, "parse_args", [])
  v_writer = call(built("bytes"), "fromhex", [attr(v_args, "writer_guid")])
  if truth(op("ne", [invoke(built("len"), [v_writer]), int(16L)])) {
    ignore(call(v_parser, "error", [txt("writer GUID must be 16 bytes")]))
  }
  v_addresses = call(raw(b""), "join", [
    {
      let collection_1 = sequence([])
      let cursor_3 = iterator(
        tuple([attr(v_args, "source"), attr(v_args, "destination")]),
      )
      while step(cursor_3) is Some(item_2) {
        let v_a = item_2
        ignore(
          call(collection_1, "append", [
            attr(call(dependency("ipaddress"), "IPv4Address", [v_a]), "packed"),
          ]),
        )
      }
      collection_1
    },
  ])
  v_decode = attr(
    call(dependency("ctypes"), "CDLL", [attr(v_args, "library")]),
    "moonrobo_e1_status_decode",
  )
  assign(
    v_decode,
    "argtypes",
    sequence([
      attr(dependency("ctypes"), "c_int"),
      attr(dependency("ctypes"), "c_char_p"),
      attr(dependency("ctypes"), "c_size_t"),
      call(dependency("ctypes"), "POINTER", [
        attr(dependency("ctypes"), "c_double"),
      ]),
      attr(dependency("ctypes"), "c_int"),
      attr(dependency("ctypes"), "c_char_p"),
      attr(dependency("ctypes"), "c_int"),
    ]),
  )
  assign(v_decode, "restype", attr(dependency("ctypes"), "c_int"))
  v_values = invoke(
    op("mul", [attr(dependency("ctypes"), "c_double"), int(171L)]),
    [],
  )
  v_error = call(dependency("ctypes"), "create_string_buffer", [int(512L)])
  v_mirror_dir = if truth(attr(v_args, "mirror_dir")) {
    call(dependency("pathlib"), "Path", [attr(v_args, "mirror_dir")])
  } else {
    obj_none()
  }
  if truth(v_mirror_dir) {
    v_joint_map = call(dependency("json"), "loads", [
      call(op("truediv", [v_mirror_dir, txt("joint-map.json")]), "read_text", []),
    ])
    ensure(
      truth(op("eq", [invoke(built("len"), [v_joint_map]), int(23L)])) &&
      truth(
        op("eq", [
          invoke(built("set"), [call(v_joint_map, "values", [])]),
          invoke(built("set"), [invoke(built("range"), [int(23L)])]),
        ]),
      ),
      "e1_status_packets_main guard 1",
    )
  }
  v_mirror = if truth(v_mirror_dir) {
    e1_status_packets_mirror_writer_new(v_mirror_dir)
  } else {
    obj_none()
  }
  let value_4 = obj_none()
  v_baseline = value_4
  v_baseline_ori = value_4
  v_last_mirror = int(0L)
  v_samples = e1_status_packets_status_deduplicator_new(int(2048L))
  e1_status_packets_ethernet_packets(
    attr(attr(dependency("sys"), "stdin"), "buffer"),
    element_6 => {
      let unpacked_7 = unpack(element_6, 2)
      v_arrival = get(unpacked_7, int(0L))
      v_frame = get(unpacked_7, int(1L))
      v_data = e1_status_packets_rtps_payload(v_frame, v_addresses)
      if same(v_data, obj_none()) {
        return ()
      }
      e1_status_packets_status_samples(v_data, v_writer, element_9 => {
        let unpacked_10 = unpack(element_9, 3)
        v_seq = get(unpacked_10, int(0L))
        v_stamp = get(unpacked_10, int(1L))
        v_payload = get(unpacked_10, int(2L))
        if !truth(call(v_samples, "accept", [v_seq, v_stamp, v_payload])) {
          return ()
        }
        if truth(
            invoke(v_decode, [
              int(0L),
              v_payload,
              invoke(built("len"), [v_payload]),
              v_values,
              invoke(built("len"), [v_values]),
              v_error,
              invoke(built("len"), [v_error]),
            ]),
          ) {
          raise @bridge.Dependency(
            invoke(built("ValueError"), [
              call(attr(v_error, "value"), "decode", []),
            ]),
          )
        }
        let unpacked_11 = unpack(
          e1_status_packets_motor_packet(v_values, v_seq, v_arrival, v_stamp),
          2,
        )
        v_ids = get(unpacked_11, int(0L))
        v_packet = get(unpacked_11, int(1L))
        if truth(v_mirror_dir) &&
          truth(
            op("ge", [op("sub", [v_arrival, v_last_mirror]), int(80000000L)]),
          ) {
          v_positions = {
            let collection_12 = sequence([])
            let cursor_14 = iterator(call(v_joint_map, "values", []))
            while step(cursor_14) is Some(item_13) {
              let v_slot = item_13
              ignore(
                call(collection_12, "append", [
                  get(get(v_packet, txt("q")), v_slot),
                ]),
              )
            }
            collection_12
          }
          v_orientation = invoke(built("list"), [
            get(v_values, slice(int(144L), int(148L), obj_none())),
          ])
          if truth(
              invoke(built("all"), [
                {
                  let collection_15 = sequence([])
                  let cursor_17 = iterator(
                    op("add", [v_positions, v_orientation]),
                  )
                  while step(cursor_17) is Some(item_16) {
                    let v_v = item_16
                    ignore(
                      call(collection_15, "append", [
                        call(dependency("math"), "isfinite", [v_v]),
                      ]),
                    )
                  }
                  collection_15
                },
              ]),
            ) {
            if same(v_baseline, obj_none()) {
              let unpacked_18 = unpack(
                tuple([
                  call(v_positions, "copy", []),
                  call(v_orientation, "copy", []),
                ]),
                2,
              )
              v_baseline = get(unpacked_18, int(0L))
              v_baseline_ori = get(unpacked_18, int(1L))
            }
            v_pose = invoke(
              built("dict"),
              [],
              kw=fields([
                ("source_ns", invoke(built("str"), [v_stamp])),
                ("names", invoke(built("list"), [v_joint_map])),
                ("q", v_positions),
                ("ori", v_orientation),
                ("baseline", v_baseline),
                ("baseline_ori", v_baseline_ori),
              ]),
            )
            ignore(call(v_mirror, "offer", [v_pose]))
            v_last_mirror = v_arrival
          }
        }
        ignore(
          invoke(
            built("print"),
            [
              call(
                dependency("json"),
                "dumps",
                [
                  invoke(
                    built("dict"),
                    [],
                    kw=fields([
                      ("packet", v_packet),
                      ("motor_ids", v_ids),
                      (
                        "orientation",
                        invoke(built("list"), [
                          get(v_values, slice(int(144L), int(148L), obj_none())),
                        ]),
                      ),
                      (
                        "angular_velocity",
                        invoke(built("list"), [
                          get(v_values, slice(int(148L), int(151L), obj_none())),
                        ]),
                      ),
                    ]),
                  ),
                ],
                kw=fields([
                  ("separators", tuple([txt(","), txt(":")])),
                  ("allow_nan", flag(false)),
                ]),
              ),
            ],
            kw=fields([("flush", flag(true))]),
          ),
        )
      })
    },
  )
  if truth(v_mirror) {
    ignore(call(v_mirror, "close", []))
  }
  ignore(
    invoke(
      built("print"),
      [
        call(dependency("json"), "dumps", [
          invoke(
            built("dict"),
            [],
            kw=fields([
              ("status_unique_samples", attr(v_samples, "unique")),
              ("exact_duplicate_samples", attr(v_samples, "duplicates")),
            ]),
          ),
        ]),
      ],
      kw=fields([
        ("file", attr(dependency("sys"), "stderr")),
        ("flush", flag(true)),
      ]),
    ),
  )
  obj_none()
}

///|
fn e1_status_packets_status_deduplicator_init(
  v_self : V,
  v_capacity : V,
) -> V raise {
  if truth(op("lt", [v_capacity, int(1L)])) {
    raise @bridge.Dependency(
      invoke(built("ValueError"), [
        txt("positive sample cache capacity required"),
      ]),
    )
  }
  assign(v_self, "capacity", v_capacity)
  assign(
    v_self,
    "recent",
    invoke(attr(dependency("collections"), "OrderedDict"), []),
  )
  assign(v_self, "latest", obj_none())
  assign(v_self, "unique", int(0L))
  assign(v_self, "duplicates", int(0L))
  obj_none()
}

///|
fn e1_status_packets_status_deduplicator_accept(
  v_self : V,
  v_sequence : V,
  v_source_ns : V,
  v_payload : V,
) -> V raise {
  let mut v_identity = obj_none()
  v_identity = tuple([v_source_ns, v_payload])
  if truth(op("contains", [attr(v_self, "recent"), v_sequence])) {
    if truth(op("ne", [get(attr(v_self, "recent"), v_sequence), v_identity])) {
      raise @bridge.Dependency(
        invoke(built("ValueError"), [
          txt("conflicting duplicate E1 status sample"),
        ]),
      )
    }
    assign(
      v_self,
      "duplicates",
      op("iadd", [attr(v_self, "duplicates"), int(1L)]),
    )
    return flag(false)
  }
  if !same(attr(v_self, "latest"), obj_none()) &&
    truth(op("le", [v_sequence, attr(v_self, "latest")])) {
    raise @bridge.Dependency(
      invoke(built("ValueError"), [txt("unknown old E1 status sample")]),
    )
  }
  set(attr(v_self, "recent"), v_sequence, v_identity)
  assign(v_self, "latest", v_sequence)
  assign(v_self, "unique", op("iadd", [attr(v_self, "unique"), int(1L)]))
  if truth(
      op("gt", [
        invoke(built("len"), [attr(v_self, "recent")]),
        attr(v_self, "capacity"),
      ]),
    ) {
    ignore(
      call(
        attr(v_self, "recent"),
        "popitem",
        [],
        kw=fields([("last", flag(false))]),
      ),
    )
  }
  return flag(true)
}

///|
fn e1_status_packets_status_deduplicator_new(v_capacity : V) -> V raise {
  let receiver = call(dependency("types"), "SimpleNamespace", [])
  bind_method(
    receiver,
    "accept",
    callback((args, _) => {
      e1_status_packets_status_deduplicator_accept(
        get(args, int(0L)),
        get(args, int(1L)),
        get(args, int(2L)),
        get(args, int(3L)),
      )
    }),
  )
  ignore(e1_status_packets_status_deduplicator_init(receiver, v_capacity))
  receiver
}

///|
fn e1_status_packets_mirror_writer_init(v_self : V, v_directory : V) -> V raise {
  assign(v_self, "directory", v_directory)
  assign(
    v_self,
    "pending",
    call(dependency("queue"), "Queue", [], kw=fields([("maxsize", int(1L))])),
  )
  assign(v_self, "stopped", call(dependency("threading"), "Event", []))
  assign(
    v_self,
    "thread",
    call(
      dependency("threading"),
      "Thread",
      [],
      kw=fields([("target", attr(v_self, "_run")), ("daemon", flag(true))]),
    ),
  )
  ignore(call(attr(v_self, "thread"), "start", []))
  obj_none()
}

///|
fn e1_status_packets_mirror_writer_offer(v_self : V, v_pose : V) -> V raise {
  ignore(call(attr(v_self, "pending"), "put_nowait", [v_pose])) catch {
    @bridge.Dependency(reason) as exception => {
      if !truth(
          invoke(built("isinstance"), [
            reason,
            attr(dependency("queue"), "Full"),
          ]),
        ) {
        raise exception
      }
      ()
    }
  }
  obj_none()
}

///|
fn e1_status_packets_mirror_writer_run(v_self : V) -> V raise {
  let mut v_pose = obj_none()
  let mut v_temporary = obj_none()
  while !truth(call(attr(v_self, "stopped"), "is_set", [])) {
    try {
      v_pose = call(
        attr(v_self, "pending"),
        "get",
        [],
        kw=fields([("timeout", real(0.1))]),
      )
    } catch {
      @bridge.Dependency(reason) as exception => {
        if !truth(
            invoke(built("isinstance"), [
              reason,
              attr(dependency("queue"), "Empty"),
            ]),
          ) {
          raise exception
        }
        continue
      }
    }
    try {
      v_temporary = op("truediv", [
        attr(v_self, "directory"),
        txt("packet-mirror.tmp"),
      ])
      ignore(
        call(v_temporary, "write_text", [
          call(
            dependency("json"),
            "dumps",
            [v_pose],
            kw=fields([
              ("allow_nan", flag(false)),
              ("separators", tuple([txt(","), txt(":")])),
            ]),
          ),
        ]),
      )
      ignore(
        call(dependency("os"), "replace", [
          v_temporary,
          op("truediv", [attr(v_self, "directory"), txt("latest.json")]),
        ]),
      )
    } catch {
      @bridge.Dependency(reason) as exception => {
        if !truth(
            invoke(built("isinstance"), [
              reason,
              tuple([built("OSError"), built("ValueError")]),
            ]),
          ) {
          raise exception
        }
        let v_error = reason
        ignore(
          invoke(
            built("print"),
            [
              invoke(attr(txt(""), "join"), [
                sequence([
                  txt("read-only mirror update failed: "),
                  invoke(built("str"), [v_error]),
                ]),
              ]),
            ],
            kw=fields([
              ("file", attr(dependency("sys"), "stderr")),
              ("flush", flag(true)),
            ]),
          ),
        )
      }
    }
  }
  obj_none()
}

///|
fn e1_status_packets_mirror_writer_close(v_self : V) -> V raise {
  ignore(call(attr(v_self, "stopped"), "set", []))
  ignore(
    call(
      attr(v_self, "thread"),
      "join",
      [],
      kw=fields([("timeout", real(0.2))]),
    ),
  )
  obj_none()
}

///|
fn e1_status_packets_mirror_writer_new(v_directory : V) -> V raise {
  let receiver = call(dependency("types"), "SimpleNamespace", [])
  bind_method(
    receiver,
    "offer",
    callback((args, _) => {
      e1_status_packets_mirror_writer_offer(
        get(args, int(0L)),
        get(args, int(1L)),
      )
    }),
  )
  bind_method(
    receiver,
    "_run",
    callback((args, _) => {
      e1_status_packets_mirror_writer_run(get(args, int(0L)))
    }),
  )
  bind_method(
    receiver,
    "close",
    callback((args, _) => {
      e1_status_packets_mirror_writer_close(get(args, int(0L)))
    }),
  )
  ignore(e1_status_packets_mirror_writer_init(receiver, v_directory))
  receiver
}
