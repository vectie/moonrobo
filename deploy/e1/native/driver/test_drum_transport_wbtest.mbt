///|
fn test_drum_transport_row() -> V raise {
  let mut v_now = obj_none()
  let mut v_motors = obj_none()
  v_now = invoke(built("str"), [
    op("floordiv", [call(dependency("time"), "time_ns", []), int(1000000L)]),
  ])
  v_motors = {
    let collection_1 = sequence([])
    let cursor_3 = iterator(invoke(built("range"), [int(24L)]))
    while step(cursor_3) is Some(item_2) {
      let v_i = item_2
      ignore(
        call(collection_1, "append", [
          invoke(
            built("dict"),
            [],
            kw=fields([
              ("motor_id", v_i),
              (
                "pos",
                if truth(op("contains", [tuple([int(3L), int(14L)]), v_i])) {
                  op("neg", [real(0.1)])
                } else {
                  real(0.0)
                },
              ),
              ("vel", real(0.0)),
              ("tau", real(0.0)),
              (
                "kp",
                if truth(op("eq", [v_i, int(23L)])) {
                  real(0.0)
                } else {
                  real(50.0)
                },
              ),
              (
                "kd",
                if truth(
                    op("contains", [
                      tuple([int(9L), int(10L), int(20L), int(21L)]),
                      v_i,
                    ]),
                  ) {
                  real(1.0)
                } else {
                  real(5.0)
                },
              ),
            ]),
          ),
        ]),
      )
    }
    collection_1
  }
  return invoke(
    built("dict"),
    [],
    kw=fields([
      ("kind", txt("target")),
      ("stage", txt("drums")),
      ("profile", txt("suspended")),
      ("action", int(11L)),
      ("axes", sequence([int(0L), int(0L)])),
      ("receipt_ms", v_now),
      ("telemetry_receipt_ms", v_now),
      ("telemetry_source_ns", txt("1")),
      ("sequence", int(0L)),
      ("motors", v_motors),
    ]),
  )
}

///|
fn test_drum_transport_drum_transport_test_test_valid_baseline_and_each_arm(
  _v_self : V,
) -> V raise {
  let mut v_first = obj_none()
  let mut v_baseline = obj_none()
  let mut v_slot = obj_none()
  let mut v_sample = obj_none()
  v_first = test_drum_transport_row()
  v_baseline = january_transport_validate_frame(
    v_first,
    obj_none(),
    obj_none(),
    txt("drums"),
    obj_none(),
    obj_none(),
    obj_none(),
    obj_none(),
  )
  let cursor_1 = iterator(tuple([int(3L), int(14L)]))
  while step(cursor_1) is Some(element_2) {
    v_slot = element_2
    v_sample = call(dependency("copy"), "deepcopy", [v_first])
    set(
      get(get(v_sample, txt("motors")), v_slot),
      txt("pos"),
      op("isub", [
        get(get(get(v_sample, txt("motors")), v_slot), txt("pos")),
        real(0.1),
      ]),
    )
    ignore(
      january_transport_validate_frame(
        v_sample,
        v_baseline,
        obj_none(),
        txt("drums"),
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
test "DrumTransportTest valid baseline and each arm" {
  boot()
  ignore(
    test_drum_transport_drum_transport_test_test_valid_baseline_and_each_arm(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_drum_transport_drum_transport_test_test_shadow_and_wrong_joints_and_simultaneous_strokes_rejected(
  v_self : V,
) -> V raise {
  let mut v_first = obj_none()
  let mut v_baseline = obj_none()
  let mut v_fault = obj_none()
  let mut v_sample = obj_none()
  v_first = test_drum_transport_row()
  v_baseline = january_transport_validate_frame(
    v_first,
    obj_none(),
    obj_none(),
    txt("drums"),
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
      set(v_sample, txt("shadow"), flag(true))
    }
    if truth(op("eq", [v_fault, int(1L)])) {
      set(
        get(get(v_sample, txt("motors")), int(12L)),
        txt("pos"),
        op("iadd", [
          get(get(get(v_sample, txt("motors")), int(12L)), txt("pos")),
          real(0.01),
        ]),
      )
    }
    if truth(op("eq", [v_fault, int(2L)])) {
      set(
        get(get(v_sample, txt("motors")), int(14L)),
        txt("pos"),
        op("iadd", [
          get(get(get(v_sample, txt("motors")), int(14L)), txt("pos")),
          int(1L),
        ]),
      )
    }
    if truth(op("eq", [v_fault, int(3L)])) {
      set(
        get(get(v_sample, txt("motors")), int(14L)),
        txt("kp"),
        op("iadd", [
          get(get(get(v_sample, txt("motors")), int(14L)), txt("kp")),
          int(1L),
        ]),
      )
    }
    if truth(op("eq", [v_fault, int(4L)])) {
      set(
        get(get(v_sample, txt("motors")), int(3L)),
        txt("pos"),
        op("isub", [
          get(get(get(v_sample, txt("motors")), int(3L)), txt("pos")),
          real(0.1),
        ]),
      )
      set(
        get(get(v_sample, txt("motors")), int(14L)),
        txt("pos"),
        op("isub", [
          get(get(get(v_sample, txt("motors")), int(14L)), txt("pos")),
          real(0.1),
        ]),
      )
    }
    under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
      ignore(
        january_transport_validate_frame(
          v_sample,
          v_baseline,
          obj_none(),
          txt("drums"),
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
test "DrumTransportTest shadow and wrong joints and simultaneous strokes rejected" {
  boot()
  ignore(
    test_drum_transport_drum_transport_test_test_shadow_and_wrong_joints_and_simultaneous_strokes_rejected(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}
