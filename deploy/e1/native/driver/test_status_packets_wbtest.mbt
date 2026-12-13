///|
fn test_status_packets_status_deduplicator_tests_test_adjacent_and_late_exact_duplicates_do_not_advance_delivery(
  v_self : V,
) -> V raise {
  let mut v_samples = obj_none()
  v_samples = e1_status_packets_status_deduplicator_new(int(2048L))
  ignore(
    call(v_self, "assertTrue", [
      call(v_samples, "accept", [
        int(10L),
        int(100L),
        raw(b"\x66\x69\x72\x73\x74\x20\x72\x61\x77\x20\x43\x44\x52"),
      ]),
    ]),
  )
  ignore(
    call(v_self, "assertFalse", [
      call(v_samples, "accept", [
        int(10L),
        int(100L),
        raw(b"\x66\x69\x72\x73\x74\x20\x72\x61\x77\x20\x43\x44\x52"),
      ]),
    ]),
  )
  ignore(
    call(v_self, "assertTrue", [
      call(v_samples, "accept", [
        int(11L),
        int(102L),
        raw(b"\x73\x65\x63\x6f\x6e\x64\x20\x72\x61\x77\x20\x43\x44\x52"),
      ]),
    ]),
  )
  ignore(
    call(v_self, "assertFalse", [
      call(v_samples, "accept", [
        int(10L),
        int(100L),
        raw(b"\x66\x69\x72\x73\x74\x20\x72\x61\x77\x20\x43\x44\x52"),
      ]),
    ]),
  )
  ignore(
    call(v_self, "assertEqual", [
      tuple([
        attr(v_samples, "unique"),
        attr(v_samples, "duplicates"),
        attr(v_samples, "latest"),
      ]),
      tuple([int(2L), int(2L), int(11L)]),
    ]),
  )
  obj_none()
}

///|
test "StatusDeduplicatorTests adjacent and late exact duplicates do not advance delivery" {
  boot()
  ignore(
    test_status_packets_status_deduplicator_tests_test_adjacent_and_late_exact_duplicates_do_not_advance_delivery(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_status_packets_status_deduplicator_tests_test_changed_raw_payload_or_timestamp_is_a_conflict(
  v_self : V,
) -> V raise {
  let mut v_stamp = obj_none()
  let mut v_payload = obj_none()
  let mut v_samples = obj_none()
  let cursor_1 = iterator(
    tuple([
      tuple([int(101L), raw(b"\x72\x61\x77\x20\x43\x44\x52")]),
      tuple([int(100L), raw(b"\x63\x68\x61\x6e\x67\x65\x64\x20\x43\x44\x52")]),
    ]),
  )
  while step(cursor_1) is Some(element_2) {
    let unpacked_3 = unpack(element_2, 2)
    v_stamp = get(unpacked_3, int(0L))
    v_payload = get(unpacked_3, int(1L))
    under(
      call(
        v_self,
        "subTest",
        [],
        kw=fields([("stamp", v_stamp), ("payload", v_payload)]),
      ),
      _ => {
        v_samples = e1_status_packets_status_deduplicator_new(int(2048L))
        ignore(
          call(v_samples, "accept", [
            int(10L),
            int(100L),
            raw(b"\x72\x61\x77\x20\x43\x44\x52"),
          ]),
        )
        under(
          call(v_self, "assertRaisesRegex", [
            built("ValueError"),
            txt("conflicting duplicate"),
          ]),
          _ => ignore(call(v_samples, "accept", [int(10L), v_stamp, v_payload])),
        )
      },
    )
  }
  obj_none()
}

///|
test "StatusDeduplicatorTests changed raw payload or timestamp is a conflict" {
  boot()
  ignore(
    test_status_packets_status_deduplicator_tests_test_changed_raw_payload_or_timestamp_is_a_conflict(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_status_packets_status_deduplicator_tests_test_real_sequence_gap_is_preserved_for_the_guard(
  v_self : V,
) -> V raise {
  let mut v_samples = obj_none()
  let mut v_delivered = obj_none()
  v_samples = e1_status_packets_status_deduplicator_new(int(2048L))
  v_delivered = {
    let collection_1 = sequence([])
    let cursor_3 = iterator(tuple([int(10L), int(10L), int(12L), int(12L)]))
    while step(cursor_3) is Some(item_2) {
      let v_seq = item_2
      if truth(
          call(v_samples, "accept", [
            v_seq,
            op("mul", [v_seq, int(2L)]),
            invoke(built("bytes"), [sequence([v_seq])]),
          ]),
        ) {
        ignore(call(collection_1, "append", [v_seq]))
      }
    }
    collection_1
  }
  ignore(
    call(v_self, "assertEqual", [v_delivered, sequence([int(10L), int(12L)])]),
  )
  obj_none()
}

///|
test "StatusDeduplicatorTests real sequence gap is preserved for the guard" {
  boot()
  ignore(
    test_status_packets_status_deduplicator_tests_test_real_sequence_gap_is_preserved_for_the_guard(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_status_packets_status_deduplicator_tests_test_unknown_old_sample_fails_after_bounded_cache_eviction(
  v_self : V,
) -> V raise {
  let mut v_samples = obj_none()
  let mut v_seq = obj_none()
  v_samples = e1_status_packets_status_deduplicator_new(int(2L))
  let cursor_1 = iterator(tuple([int(10L), int(11L), int(12L)]))
  while step(cursor_1) is Some(element_2) {
    v_seq = element_2
    ignore(
      call(v_samples, "accept", [
        v_seq,
        op("mul", [v_seq, int(2L)]),
        invoke(built("bytes"), [sequence([v_seq])]),
      ]),
    )
  }
  ignore(
    call(v_self, "assertEqual", [
      invoke(built("len"), [attr(v_samples, "recent")]),
      int(2L),
    ]),
  )
  under(
    call(v_self, "assertRaisesRegex", [built("ValueError"), txt("unknown old")]),
    _ => {
      ignore(
        call(v_samples, "accept", [
          int(10L),
          int(20L),
          invoke(built("bytes"), [sequence([int(10L)])]),
        ]),
      )
    },
  )
  obj_none()
}

///|
test "StatusDeduplicatorTests unknown old sample fails after bounded cache eviction" {
  boot()
  ignore(
    test_status_packets_status_deduplicator_tests_test_unknown_old_sample_fails_after_bounded_cache_eviction(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_status_packets_status_deduplicator_tests_test_first_receipt_is_kept_by_not_redelivering_a_duplicate(
  v_self : V,
) -> V raise {
  let mut v_samples = obj_none()
  let mut v_delivered = obj_none()
  v_samples = e1_status_packets_status_deduplicator_new(int(2048L))
  v_delivered = {
    let collection_1 = sequence([])
    let cursor_3 = iterator(
      tuple([tuple([int(1000L), int(100L)]), tuple([int(9000L), int(100L)])]),
    )
    while step(cursor_3) is Some(item_2) {
      let unpacked_4 = unpack(item_2, 2)
      let v_arrival = get(unpacked_4, int(0L))
      let v_source = get(unpacked_4, int(1L))
      if truth(
          call(v_samples, "accept", [
            int(10L),
            v_source,
            raw(b"\x73\x61\x6d\x65\x20\x72\x61\x77\x20\x43\x44\x52"),
          ]),
        ) {
        ignore(call(collection_1, "append", [tuple([v_arrival, v_source])]))
      }
    }
    collection_1
  }
  ignore(
    call(v_self, "assertEqual", [
      v_delivered,
      sequence([tuple([int(1000L), int(100L)])]),
    ]),
  )
  obj_none()
}

///|
test "StatusDeduplicatorTests first receipt is kept by not redelivering a duplicate" {
  boot()
  ignore(
    test_status_packets_status_deduplicator_tests_test_first_receipt_is_kept_by_not_redelivering_a_duplicate(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_status_packets_motor_fields_tests_test_torque_uses_sdk_stride_without_replacing_missing_effort(
  v_self : V,
) -> V raise {
  let mut v_values = obj_none()
  let mut v_i = obj_none()
  let mut v_ids = obj_none()
  let mut v_packet = obj_none()
  v_values = op("mul", [sequence([real(0.0)]), int(171L)])
  let cursor_1 = iterator(invoke(built("range"), [int(24L)]))
  while step(cursor_1) is Some(element_2) {
    v_i = element_2
    set(
      v_values,
      slice(
        op("mul", [int(6L), v_i]),
        op("add", [op("mul", [int(6L), v_i]), int(6L)]),
        obj_none(),
      ),
      sequence([
        v_i,
        op("add", [v_i, real(0.1)]),
        op("add", [v_i, real(0.2)]),
        op("neg", [op("add", [v_i, real(0.3)])]),
        int(0L),
        int(30L),
      ]),
    )
  }
  let unpacked_3 = unpack(
    e1_status_packets_motor_packet(v_values, int(4L), int(1000L), int(2000L)),
    2,
  )
  v_ids = get(unpacked_3, int(0L))
  v_packet = get(unpacked_3, int(1L))
  ignore(
    call(v_self, "assertEqual", [
      v_ids,
      invoke(built("list"), [invoke(built("range"), [int(24L)])]),
    ]),
  )
  ignore(
    call(v_self, "assertEqual", [
      get(v_packet, txt("q")),
      {
        let collection_4 = sequence([])
        let cursor_6 = iterator(invoke(built("range"), [int(24L)]))
        while step(cursor_6) is Some(item_5) {
          let v_i = item_5
          ignore(call(collection_4, "append", [op("add", [v_i, real(0.1)])]))
        }
        collection_4
      },
    ]),
  )
  ignore(
    call(v_self, "assertEqual", [
      get(v_packet, txt("qd")),
      {
        let collection_7 = sequence([])
        let cursor_9 = iterator(invoke(built("range"), [int(24L)]))
        while step(cursor_9) is Some(item_8) {
          let v_i = item_8
          ignore(call(collection_7, "append", [op("add", [v_i, real(0.2)])]))
        }
        collection_7
      },
    ]),
  )
  ignore(
    call(v_self, "assertEqual", [
      get(v_packet, txt("tau")),
      {
        let collection_10 = sequence([])
        let cursor_12 = iterator(invoke(built("range"), [int(24L)]))
        while step(cursor_12) is Some(item_11) {
          let v_i = item_11
          ignore(
            call(collection_10, "append", [
              op("neg", [op("add", [v_i, real(0.3)])]),
            ]),
          )
        }
        collection_10
      },
    ]),
  )
  ignore(
    call(v_self, "assertEqual", [
      tuple([get(v_packet, txt("arrival_ns")), get(v_packet, txt("source_ns"))]),
      tuple([txt("1000"), txt("2000")]),
    ]),
  )
  set(
    v_values,
    op("add", [op("mul", [int(7L), int(6L)]), int(3L)]),
    invoke(built("float"), [txt("nan")]),
  )
  under(
    call(v_self, "assertRaisesRegex", [built("ValueError"), txt("nonfinite")]),
    _ => {
      ignore(
        e1_status_packets_motor_packet(
          v_values,
          int(4L),
          int(1000L),
          int(2000L),
        ),
      )
    },
  )
  set(v_values, op("add", [op("mul", [int(7L), int(6L)]), int(3L)]), real(0.0))
  set(v_values, op("mul", [int(7L), int(6L)]), int(8L))
  under(call(v_self, "assertRaisesRegex", [built("ValueError"), txt("IDs")]), _ => {
    ignore(
      e1_status_packets_motor_packet(v_values, int(4L), int(1000L), int(2000L)),
    )
  })
  obj_none()
}

///|
test "MotorFieldsTests torque uses sdk stride without replacing missing effort" {
  boot()
  ignore(
    test_status_packets_motor_fields_tests_test_torque_uses_sdk_stride_without_replacing_missing_effort(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}
