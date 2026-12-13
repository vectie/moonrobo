///|
fn test_supported_elbow_validation_candidates() -> V raise {
  let mut v_profile = obj_none()
  let mut _discard = obj_none()
  let mut v_rows = obj_none()
  let mut v_i = obj_none()
  let mut v_row = obj_none()
  let mut v_meta = obj_none()
  v_profile = call(dependency("json"), "loads", [
    call(
      call(
        call(dependency("pathlib"), "Path", [deployment_file()]),
        "with_name",
        [txt("supported-elbow.json")],
      ),
      "read_text",
      [],
    ),
  ])
  let unpacked_1 = unpack(test_shadow_effort_validation_trial_candidates(), 2)
  _discard = get(unpacked_1, int(0L))
  v_rows = get(unpacked_1, int(1L))
  let cursor_2 = iterator(invoke(built("enumerate"), [v_rows]))
  while step(cursor_2) is Some(element_3) {
    let unpacked_4 = unpack(element_3, 2)
    v_i = get(unpacked_4, int(0L))
    v_row = get(unpacked_4, int(1L))
    v_meta = call(v_row, "pop", [txt("position_hold_trial")])
    ignore(call(v_meta, "pop", [txt("trial_profile")]))
    ignore(
      call(
        v_meta,
        "update",
        [],
        kw=fields([
          ("profile", call(dependency("copy"), "deepcopy", [v_profile])),
          (
            "settings",
            call(dependency("copy"), "deepcopy", [
              get(v_profile, txt("feedback")),
            ]),
          ),
          ("elapsed_ms", invoke(built("str"), [op("mul", [v_i, int(20L)])])),
        ]),
      ),
    )
    ignore(
      call(
        v_row,
        "update",
        [],
        kw=fields([
          ("stage", txt("supported-elbow")),
          ("supported_elbow_trial", v_meta),
          ("reference_frame", op("neg", [int(1L)])),
        ]),
      ),
    )
    if truth(v_i) {
      set(
        get(v_meta, txt("input_position")),
        int(7L),
        op("sub", [
          get(get(v_meta, txt("seed_position")), int(7L)),
          op("mul", [real(2.5), supported_elbow_validation_rad()]),
        ]),
      )
      set(
        get(get(v_row, txt("motors")), int(7L)),
        txt("tau"),
        op("mul", [
          op("mul", [
            real(50.0),
            op("sub", [
              get(get(v_meta, txt("seed_position")), int(7L)),
              get(get(v_meta, txt("input_position")), int(7L)),
            ]),
          ]),
          real(0.02),
        ]),
      )
    }
  }
  return tuple([v_profile, v_rows])
}

///|
fn test_supported_elbow_validation_supported_elbow_tests_test_five_degree_profile_covers_all_non_target_joints_and_elbow_tracking(
  v_self : V,
) -> V raise {
  let mut v_profile = obj_none()
  let mut v_slot = obj_none()
  let mut _discard = obj_none()
  let mut v_first = obj_none()
  let mut v_second = obj_none()
  let mut v_row = obj_none()
  let mut v_validator = obj_none()
  let mut v_meta = obj_none()
  v_profile = call(dependency("json"), "loads", [
    call(
      call(
        call(dependency("pathlib"), "Path", [deployment_file()]),
        "with_name",
        [txt("supported-elbow-5deg.json")],
      ),
      "read_text",
      [],
    ),
  ])
  let cursor_1 = iterator(
    tuple([int(1L), int(7L), int(12L), int(18L), int(22L), int(3L)]),
  )
  while step(cursor_1) is Some(element_2) {
    v_slot = element_2
    let unpacked_3 = unpack(test_supported_elbow_validation_candidates(), 2)
    _discard = get(unpacked_3, int(0L))
    let unpacked_4 = unpack(get(unpacked_3, int(1L)), 2)
    v_first = get(unpacked_4, int(0L))
    v_second = get(unpacked_4, int(1L))
    let cursor_5 = iterator(tuple([v_first, v_second]))
    while step(cursor_5) is Some(element_6) {
      v_row = element_6
      ignore(
        call(
          get(v_row, txt("supported_elbow_trial")),
          "update",
          [],
          kw=fields([
            ("profile", call(dependency("copy"), "deepcopy", [v_profile])),
            (
              "settings",
              call(dependency("copy"), "deepcopy", [
                get(v_profile, txt("feedback")),
              ]),
            ),
          ]),
        ),
      )
    }
    v_validator = supported_elbow_validation_supported_elbow_validator_new(
      v_profile,
      flag(false),
    )
    ignore(call(v_validator, "validate", [v_first]))
    v_meta = get(v_second, txt("supported_elbow_trial"))
    set(
      get(v_meta, txt("input_position")),
      v_slot,
      op("sub", [
        get(get(v_meta, txt("seed_position")), v_slot),
        op("mul", [real(4.5), supported_elbow_validation_rad()]),
      ]),
    )
    if truth(op("contains", [tuple([int(7L), int(18L)]), v_slot])) {
      set(
        get(get(v_second, txt("motors")), v_slot),
        txt("tau"),
        op("mul", [
          op("mul", [
            real(50.0),
            op("sub", [
              get(get(v_meta, txt("seed_position")), v_slot),
              get(get(v_meta, txt("input_position")), v_slot),
            ]),
          ]),
          real(0.02),
        ]),
      )
    }
    ignore(call(v_validator, "validate", [v_second]))
    v_validator = supported_elbow_validation_supported_elbow_validator_new(
      v_profile,
      flag(false),
    )
    ignore(call(v_validator, "validate", [v_first]))
    set(
      get(v_meta, txt("input_position")),
      v_slot,
      op("sub", [
        get(get(v_meta, txt("seed_position")), v_slot),
        op("mul", [real(5.1), supported_elbow_validation_rad()]),
      ]),
    )
    under(call(v_self, "subTest", [], kw=fields([("slot", v_slot)])), _ => {
      under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
        ignore(call(v_validator, "validate", [v_second]))
      })
    })
  }
  obj_none()
}

///|
test "SupportedElbowTests five degree profile covers all non target joints and elbow tracking" {
  boot()
  ignore(
    test_supported_elbow_validation_supported_elbow_tests_test_five_degree_profile_covers_all_non_target_joints_and_elbow_tracking(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_supported_elbow_validation_supported_elbow_tests_test_explicit_three_degree_profile_admits_settling_without_changing_leg_targets(
  v_self : V,
) -> V raise {
  let mut v_profile = obj_none()
  let mut v_first = obj_none()
  let mut v_second = obj_none()
  let mut v_validator = obj_none()
  let mut v_baseline = obj_none()
  let unpacked_1 = unpack(test_supported_elbow_validation_candidates(), 2)
  v_profile = get(unpacked_1, int(0L))
  let unpacked_2 = unpack(get(unpacked_1, int(1L)), 2)
  v_first = get(unpacked_2, int(0L))
  v_second = get(unpacked_2, int(1L))
  v_validator = supported_elbow_validation_supported_elbow_validator_new(
    v_profile,
    flag(false),
  )
  v_baseline = january_transport_validate_frame(
    v_first,
    obj_none(),
    obj_none(),
    txt("supported-elbow"),
    obj_none(),
    obj_none(),
    v_validator,
    obj_none(),
  )
  ignore(
    january_transport_validate_frame(
      v_second,
      v_baseline,
      v_first,
      txt("supported-elbow"),
      obj_none(),
      obj_none(),
      v_validator,
      obj_none(),
    ),
  )
  ignore(
    call(v_self, "assertEqual", [
      {
        let collection_3 = sequence([])
        let cursor_5 = iterator(get(v_first, txt("motors")))
        while step(cursor_5) is Some(item_4) {
          let v_m = item_4
          ignore(call(collection_3, "append", [get(v_m, txt("pos"))]))
        }
        collection_3
      },
      {
        let collection_6 = sequence([])
        let cursor_8 = iterator(get(v_second, txt("motors")))
        while step(cursor_8) is Some(item_7) {
          let v_m = item_7
          ignore(call(collection_6, "append", [get(v_m, txt("pos"))]))
        }
        collection_6
      },
    ]),
  )
  obj_none()
}

///|
test "SupportedElbowTests explicit three degree profile admits settling without changing leg targets" {
  boot()
  ignore(
    test_supported_elbow_validation_supported_elbow_tests_test_explicit_three_degree_profile_admits_settling_without_changing_leg_targets(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_supported_elbow_validation_supported_elbow_tests_test_excess_drift_bad_effort_other_joint_motion_or_profile_change_fail(
  v_self : V,
) -> V raise {
  let mut v_fault = obj_none()
  let mut v_profile = obj_none()
  let mut v_first = obj_none()
  let mut v_second = obj_none()
  let mut v_validator = obj_none()
  let cursor_1 = iterator(
    tuple([
      txt("drift"),
      txt("effort"),
      txt("leg-target"),
      txt("other-arm"),
      txt("profile"),
      txt("shadow"),
      txt("reference"),
    ]),
  )
  while step(cursor_1) is Some(element_2) {
    v_fault = element_2
    let unpacked_3 = unpack(test_supported_elbow_validation_candidates(), 2)
    v_profile = get(unpacked_3, int(0L))
    let unpacked_4 = unpack(get(unpacked_3, int(1L)), 2)
    v_first = get(unpacked_4, int(0L))
    v_second = get(unpacked_4, int(1L))
    v_validator = supported_elbow_validation_supported_elbow_validator_new(
      v_profile,
      flag(false),
    )
    ignore(call(v_validator, "validate", [v_first]))
    if truth(op("eq", [v_fault, txt("drift")])) {
      set(
        get(get(v_second, txt("supported_elbow_trial")), txt("input_position")),
        int(7L),
        op("isub", [
          get(
            get(
              get(v_second, txt("supported_elbow_trial")),
              txt("input_position"),
            ),
            int(7L),
          ),
          supported_elbow_validation_rad(),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("effort")])) {
      set(
        get(get(v_second, txt("motors")), int(7L)),
        txt("tau"),
        op("iadd", [
          get(get(get(v_second, txt("motors")), int(7L)), txt("tau")),
          real(0.1),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("leg-target")])) {
      set(
        get(get(v_second, txt("motors")), int(7L)),
        txt("pos"),
        op("iadd", [
          get(get(get(v_second, txt("motors")), int(7L)), txt("pos")),
          real(0.01),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("other-arm")])) {
      set(
        get(get(v_second, txt("supported_elbow_trial")), txt("input_position")),
        int(1L),
        op("iadd", [
          get(
            get(
              get(v_second, txt("supported_elbow_trial")),
              txt("input_position"),
            ),
            int(1L),
          ),
          op("mul", [real(1.1), supported_elbow_validation_rad()]),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("profile")])) {
      set(
        get(get(v_second, txt("supported_elbow_trial")), txt("profile")),
        txt("amplitude_deg"),
        real(90.0),
      )
    }
    if truth(op("eq", [v_fault, txt("shadow")])) {
      set(v_second, txt("shadow"), flag(true))
    }
    if truth(op("eq", [v_fault, txt("reference")])) {
      set(v_second, txt("reference_frame"), int(50L))
    }
    under(call(v_self, "subTest", [], kw=fields([("fault", v_fault)])), _ => {
      under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
        ignore(call(v_validator, "validate", [v_second]))
      })
    })
  }
  obj_none()
}

///|
test "SupportedElbowTests excess drift bad effort other joint motion or profile change fail" {
  boot()
  ignore(
    test_supported_elbow_validation_supported_elbow_tests_test_excess_drift_bad_effort_other_joint_motion_or_profile_change_fail(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_supported_elbow_validation_supported_elbow_tests_test_unprofiled_transport_and_changed_budget_are_rejected(
  v_self : V,
) -> V raise {
  let mut v_profile = obj_none()
  let mut v_first = obj_none()
  let mut _discard = obj_none()
  let mut v_changed = obj_none()
  let unpacked_1 = unpack(test_supported_elbow_validation_candidates(), 2)
  v_profile = get(unpacked_1, int(0L))
  let unpacked_2 = unpack(get(unpacked_1, int(1L)), 2)
  v_first = get(unpacked_2, int(0L))
  _discard = get(unpacked_2, int(1L))
  under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
    ignore(
      january_transport_validate_frame(
        v_first,
        obj_none(),
        obj_none(),
        txt("supported-elbow"),
        obj_none(),
        obj_none(),
        obj_none(),
        obj_none(),
      ),
    )
  })
  v_changed = call(dependency("copy"), "deepcopy", [v_profile])
  set(
    get(v_changed, txt("feedback")),
    txt("maximum_error_rad"),
    op("mul", [real(4.0), supported_elbow_validation_rad()]),
  )
  under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
    ignore(supported_elbow_validation_validate_profile(v_changed))
  })
  obj_none()
}

///|
test "SupportedElbowTests unprofiled transport and changed budget are rejected" {
  boot()
  ignore(
    test_supported_elbow_validation_supported_elbow_tests_test_unprofiled_transport_and_changed_budget_are_rejected(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}
