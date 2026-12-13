///|
fn test_raised_transport_raised_transport_test_initial(_v_self : V) -> V raise {
  let mut v_sample = obj_none()
  v_sample = test_drum_transport_row()
  set(v_sample, txt("stage"), txt("raised-drums"))
  set(v_sample, txt("reference_frame"), op("neg", [int(1L)]))
  return v_sample
}

///|
fn test_raised_transport_raised_transport_test_test_raised_hold_alternating_drops_and_return(
  v_self : V,
) -> V raise {
  let mut v_first = obj_none()
  let mut v_baseline = obj_none()
  let mut v_frame = obj_none()
  let mut v_sample = obj_none()
  let mut v_left = obj_none()
  let mut v_right = obj_none()
  v_first = test_raised_transport_raised_transport_test_initial(v_self)
  v_baseline = january_transport_validate_frame(
    v_first,
    obj_none(),
    obj_none(),
    txt("raised-drums"),
    obj_none(),
    obj_none(),
    obj_none(),
    obj_none(),
  )
  let cursor_1 = iterator(
    tuple([
      int(0L),
      int(3000L),
      int(3100L),
      int(3500L),
      int(4300L),
      int(5100L),
      int(5900L),
      int(6300L),
      int(8550L),
    ]),
  )
  while step(cursor_1) is Some(element_2) {
    v_frame = element_2
    v_sample = call(dependency("copy"), "deepcopy", [v_first])
    set(v_sample, txt("reference_frame"), v_frame)
    let unpacked_3 = unpack(
      january_transport_raised_targets(v_frame, v_baseline),
      2,
    )
    v_left = get(unpacked_3, int(0L))
    v_right = get(unpacked_3, int(1L))
    set(get(get(v_sample, txt("motors")), int(3L)), txt("pos"), v_left)
    set(get(get(v_sample, txt("motors")), int(14L)), txt("pos"), v_right)
    ignore(
      january_transport_validate_frame(
        v_sample,
        v_baseline,
        obj_none(),
        txt("raised-drums"),
        obj_none(),
        obj_none(),
        obj_none(),
        obj_none(),
      ),
    )
  }
  obj_none()
}

///|
test "RaisedTransportTest raised hold alternating drops and return" {
  boot()
  ignore(
    test_raised_transport_raised_transport_test_test_raised_hold_alternating_drops_and_return(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_raised_transport_raised_transport_test_test_wrong_frame_shadow_other_joints_and_reference_rejected(
  v_self : V,
) -> V raise {
  let mut v_first = obj_none()
  let mut v_baseline = obj_none()
  let mut v_fault = obj_none()
  let mut v_sample = obj_none()
  v_first = test_raised_transport_raised_transport_test_initial(v_self)
  v_baseline = january_transport_validate_frame(
    v_first,
    obj_none(),
    obj_none(),
    txt("raised-drums"),
    obj_none(),
    obj_none(),
    obj_none(),
    obj_none(),
  )
  let cursor_1 = iterator(invoke(built("range"), [int(4L)]))
  while step(cursor_1) is Some(element_2) {
    v_fault = element_2
    v_sample = call(dependency("copy"), "deepcopy", [v_first])
    if truth(op("eq", [v_fault, int(0L)])) {
      set(v_sample, txt("shadow"), flag(true))
    }
    if truth(op("eq", [v_fault, int(1L)])) {
      set(v_sample, txt("reference_frame"), int(8551L))
    }
    if truth(op("eq", [v_fault, int(2L)])) {
      set(
        get(get(v_sample, txt("motors")), int(12L)),
        txt("pos"),
        op("iadd", [
          get(get(get(v_sample, txt("motors")), int(12L)), txt("pos")),
          real(0.01),
        ]),
      )
    }
    if truth(op("eq", [v_fault, int(3L)])) {
      set(v_sample, txt("reference_frame"), int(3000L))
    }
    under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
      ignore(
        january_transport_validate_frame(
          v_sample,
          v_baseline,
          obj_none(),
          txt("raised-drums"),
          obj_none(),
          obj_none(),
          obj_none(),
          obj_none(),
        ),
      )
    })
  }
  obj_none()
}

///|
test "RaisedTransportTest wrong frame shadow other joints and reference rejected" {
  boot()
  ignore(
    test_raised_transport_raised_transport_test_test_wrong_frame_shadow_other_joints_and_reference_rejected(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_raised_transport_raised_transport_test_test_skipped_reference_and_expired_receipt_rejected(
  v_self : V,
) -> V raise {
  let mut v_first = obj_none()
  let mut v_baseline = obj_none()
  let mut v_now = obj_none()
  let mut v_sample = obj_none()
  v_first = test_raised_transport_raised_transport_test_initial(v_self)
  v_baseline = january_transport_validate_frame(
    v_first,
    obj_none(),
    obj_none(),
    txt("raised-drums"),
    obj_none(),
    obj_none(),
    obj_none(),
    obj_none(),
  )
  v_now = op("floordiv", [
    call(dependency("time"), "time_ns", []),
    int(1000000L),
  ])
  set(
    v_first,
    txt("receipt_ms"),
    invoke(built("str"), [op("sub", [v_now, int(1L)])]),
  )
  v_sample = call(dependency("copy"), "deepcopy", [v_first])
  set(v_sample, txt("sequence"), int(1L))
  set(v_sample, txt("receipt_ms"), invoke(built("str"), [v_now]))
  set(v_sample, txt("telemetry_source_ns"), txt("2"))
  set(v_sample, txt("reference_frame"), int(3000L))
  let unpacked_1 = unpack(
    january_transport_raised_targets(int(3000L), v_baseline),
    2,
  )
  set(
    get(get(v_sample, txt("motors")), int(3L)),
    txt("pos"),
    get(unpacked_1, int(0L)),
  )
  set(
    get(get(v_sample, txt("motors")), int(14L)),
    txt("pos"),
    get(unpacked_1, int(1L)),
  )
  under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
    ignore(
      january_transport_validate_frame(
        v_sample,
        v_baseline,
        v_first,
        txt("raised-drums"),
        obj_none(),
        obj_none(),
        obj_none(),
        obj_none(),
      ),
    )
  })
  v_sample = test_raised_transport_raised_transport_test_initial(v_self)
  set(
    v_sample,
    txt("receipt_ms"),
    invoke(built("str"), [op("sub", [v_now, int(41L)])]),
  )
  under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
    ignore(
      january_transport_validate_frame(
        v_sample,
        v_baseline,
        obj_none(),
        txt("raised-drums"),
        obj_none(),
        obj_none(),
        obj_none(),
        obj_none(),
      ),
    )
  })
  obj_none()
}

///|
test "RaisedTransportTest skipped reference and expired receipt rejected" {
  boot()
  ignore(
    test_raised_transport_raised_transport_test_test_skipped_reference_and_expired_receipt_rejected(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_raised_transport_typing_transport_test_initial(_v_self : V) -> V raise {
  let mut v_sample = obj_none()
  v_sample = test_drum_transport_row()
  set(v_sample, txt("stage"), txt("typing-elbows"))
  set(v_sample, txt("reference_frame"), op("neg", [int(1L)]))
  return v_sample
}

///|
fn test_raised_transport_typing_transport_test_test_typing_entry_hold_and_exact_return(
  v_self : V,
) -> V raise {
  let mut v_first = obj_none()
  let mut v_baseline = obj_none()
  let mut v_frame = obj_none()
  let mut v_sample = obj_none()
  v_first = test_raised_transport_typing_transport_test_initial(v_self)
  v_baseline = january_transport_validate_frame(
    v_first,
    obj_none(),
    obj_none(),
    txt("typing-elbows"),
    obj_none(),
    obj_none(),
    obj_none(),
    obj_none(),
  )
  let cursor_1 = iterator(
    tuple([int(0L), int(1500L), int(3000L), int(3100L), int(4600L), int(6100L)]),
  )
  while step(cursor_1) is Some(element_2) {
    v_frame = element_2
    v_sample = call(dependency("copy"), "deepcopy", [v_first])
    set(v_sample, txt("reference_frame"), v_frame)
    let unpacked_3 = unpack(
      january_transport_typing_targets(v_frame, v_baseline),
      2,
    )
    set(
      get(get(v_sample, txt("motors")), int(3L)),
      txt("pos"),
      get(unpacked_3, int(0L)),
    )
    set(
      get(get(v_sample, txt("motors")), int(14L)),
      txt("pos"),
      get(unpacked_3, int(1L)),
    )
    ignore(
      january_transport_validate_frame(
        v_sample,
        v_baseline,
        obj_none(),
        txt("typing-elbows"),
        obj_none(),
        obj_none(),
        obj_none(),
        obj_none(),
      ),
    )
  }
  obj_none()
}

///|
test "TypingTransportTest typing entry hold and exact return" {
  boot()
  ignore(
    test_raised_transport_typing_transport_test_test_typing_entry_hold_and_exact_return(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_raised_transport_typing_transport_test_test_non_elbow_change_wrong_target_and_shadow_are_rejected(
  v_self : V,
) -> V raise {
  let mut v_first = obj_none()
  let mut v_baseline = obj_none()
  let mut v_fault = obj_none()
  let mut v_sample = obj_none()
  v_first = test_raised_transport_typing_transport_test_initial(v_self)
  v_baseline = january_transport_validate_frame(
    v_first,
    obj_none(),
    obj_none(),
    txt("typing-elbows"),
    obj_none(),
    obj_none(),
    obj_none(),
    obj_none(),
  )
  let cursor_1 = iterator(invoke(built("range"), [int(5L)]))
  while step(cursor_1) is Some(element_2) {
    v_fault = element_2
    v_sample = call(dependency("copy"), "deepcopy", [v_first])
    if truth(op("eq", [v_fault, int(0L)])) {
      set(
        get(get(v_sample, txt("motors")), int(5L)),
        txt("pos"),
        op("iadd", [
          get(get(get(v_sample, txt("motors")), int(5L)), txt("pos")),
          real(0.01),
        ]),
      )
    }
    if truth(op("eq", [v_fault, int(1L)])) {
      set(
        get(get(v_sample, txt("motors")), int(0L)),
        txt("pos"),
        op("iadd", [
          get(get(get(v_sample, txt("motors")), int(0L)), txt("pos")),
          real(0.01),
        ]),
      )
    }
    if truth(op("eq", [v_fault, int(2L)])) {
      set(
        get(get(v_sample, txt("motors")), int(3L)),
        txt("pos"),
        op("isub", [
          get(get(get(v_sample, txt("motors")), int(3L)), txt("pos")),
          real(0.01),
        ]),
      )
    }
    if truth(op("eq", [v_fault, int(3L)])) {
      set(v_sample, txt("shadow"), flag(true))
    }
    if truth(op("eq", [v_fault, int(4L)])) {
      set(v_sample, txt("reference_frame"), int(6101L))
    }
    under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
      ignore(
        january_transport_validate_frame(
          v_sample,
          v_baseline,
          obj_none(),
          txt("typing-elbows"),
          obj_none(),
          obj_none(),
          obj_none(),
          obj_none(),
        ),
      )
    })
  }
  obj_none()
}

///|
test "TypingTransportTest non elbow change wrong target and shadow are rejected" {
  boot()
  ignore(
    test_raised_transport_typing_transport_test_test_non_elbow_change_wrong_target_and_shadow_are_rejected(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}
