///|
fn test_actor_wire_audit_actor_wire_tests_test_position_hold_wire_requires_identical_effort_and_fresh_clocks(
  v_self : V,
) -> V raise {
  let mut v_values = obj_none()
  let mut v_proposals = obj_none()
  let mut v_changed = obj_none()
  v_values = {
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
              ("pos", real(0.0)),
              ("vel", real(0.0)),
              (
                "tau",
                if truth(op("eq", [v_i, int(7L)])) {
                  real(0.01)
                } else {
                  real(0.0)
                },
              ),
              ("kp", real(50.0)),
              ("kd", real(5.0)),
            ]),
          ),
        ]),
      )
    }
    collection_1
  }
  v_proposals = dict([
    (
      e1_command_packets_motor_signature(v_values),
      sequence([
        invoke(
          built("dict"),
          [],
          kw=fields([
            ("receipt_ms", txt("1000")),
            ("telemetry_receipt_ms", txt("1000")),
          ]),
        ),
      ]),
    ),
  ])
  ignore(
    call(v_self, "assertTrue", [
      e1_command_packets_position_hold_wire_matches(
        v_values,
        int(1001000123L),
        int(1001000L),
        v_proposals,
      ),
    ]),
  )
  ignore(
    call(v_self, "assertFalse", [
      e1_command_packets_position_hold_wire_matches(
        v_values,
        int(1041000000L),
        int(1041000L),
        v_proposals,
      ),
    ]),
  )
  ignore(
    call(v_self, "assertFalse", [
      e1_command_packets_position_hold_wire_matches(
        v_values,
        int(999000000L),
        int(999000L),
        v_proposals,
      ),
    ]),
  )
  v_changed = call(dependency("copy"), "deepcopy", [v_values])
  set(
    get(v_changed, int(7L)),
    txt("tau"),
    op("iadd", [get(get(v_changed, int(7L)), txt("tau")), real(0.01)]),
  )
  ignore(
    call(v_self, "assertFalse", [
      e1_command_packets_position_hold_wire_matches(
        v_changed,
        int(1001000123L),
        int(1001000L),
        v_proposals,
      ),
    ]),
  )
  obj_none()
}

///|
test "ActorWireTests position hold wire requires identical effort and fresh clocks" {
  boot()
  ignore(
    test_actor_wire_audit_actor_wire_tests_test_position_hold_wire_requires_identical_effort_and_fresh_clocks(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_actor_wire_audit_actor_wire_tests_test_identical_fresh_proposal_matches_and_changed_wire_values_fail(
  v_self : V,
) -> V raise {
  let mut v_values = obj_none()
  let mut v_row = obj_none()
  let mut v_proposals = obj_none()
  let mut v_changed = obj_none()
  v_values = {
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
              ("pos", real(0.0)),
              ("vel", real(0.0)),
              ("tau", real(0.0)),
              ("kp", real(50.0)),
              ("kd", real(5.0)),
            ]),
          ),
        ]),
      )
    }
    collection_1
  }
  v_row = invoke(
    built("dict"),
    [],
    kw=fields([
      ("receipt_ms", txt("1000")),
      ("telemetry_receipt_ms", txt("1000")),
      (
        "inference",
        invoke(
          built("dict"),
          [],
          kw=fields([
            ("inferred_at_ms", txt("1000")),
            ("input_receipt_ms", txt("1000")),
          ]),
        ),
      ),
    ]),
  )
  v_proposals = dict([
    (e1_command_packets_motor_signature(v_values), sequence([v_row])),
  ])
  ignore(
    call(v_self, "assertTrue", [
      e1_command_packets_actor_wire_matches(
        v_values,
        int(1001000000L),
        int(1001000L),
        v_proposals,
      ),
    ]),
  )
  v_changed = call(dependency("copy"), "deepcopy", [v_values])
  set(
    get(v_changed, int(19L)),
    txt("pos"),
    op("iadd", [get(get(v_changed, int(19L)), txt("pos")), real(0.001)]),
  )
  ignore(
    call(v_self, "assertFalse", [
      e1_command_packets_actor_wire_matches(
        v_changed,
        int(1001000000L),
        int(1001000L),
        v_proposals,
      ),
    ]),
  )
  ignore(
    call(v_self, "assertFalse", [
      e1_command_packets_actor_wire_matches(
        v_values,
        int(1041000000L),
        int(1041000L),
        v_proposals,
      ),
    ]),
  )
  ignore(
    call(v_self, "assertFalse", [
      e1_command_packets_actor_wire_matches(
        v_values,
        int(999000000L),
        int(999000L),
        v_proposals,
      ),
    ]),
  )
  ignore(
    call(v_self, "assertFalse", [
      e1_command_packets_actor_wire_matches(
        v_values,
        int(1001000000L),
        int(999000L),
        v_proposals,
      ),
    ]),
  )
  obj_none()
}

///|
test "ActorWireTests identical fresh proposal matches and changed wire values fail" {
  boot()
  ignore(
    test_actor_wire_audit_actor_wire_tests_test_identical_fresh_proposal_matches_and_changed_wire_values_fail(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_actor_wire_audit_actor_wire_tests_test_fresh_heartbeat_cannot_mask_old_model_input(
  v_self : V,
) -> V raise {
  let mut v_values = obj_none()
  let mut v_row = obj_none()
  v_values = {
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
              ("pos", real(0.0)),
              ("vel", real(0.0)),
              ("tau", real(0.0)),
              ("kp", real(50.0)),
              ("kd", real(5.0)),
            ]),
          ),
        ]),
      )
    }
    collection_1
  }
  v_row = invoke(
    built("dict"),
    [],
    kw=fields([
      ("receipt_ms", txt("1100")),
      ("telemetry_receipt_ms", txt("1100")),
      (
        "inference",
        invoke(
          built("dict"),
          [],
          kw=fields([
            ("inferred_at_ms", txt("1100")),
            ("input_receipt_ms", txt("1000")),
          ]),
        ),
      ),
    ]),
  )
  ignore(
    call(v_self, "assertFalse", [
      e1_command_packets_actor_wire_matches(
        v_values,
        int(1101000000L),
        int(1101000L),
        dict([(e1_command_packets_motor_signature(v_values), sequence([v_row]))]),
      ),
    ]),
  )
  obj_none()
}

///|
test "ActorWireTests fresh heartbeat cannot mask old model input" {
  boot()
  ignore(
    test_actor_wire_audit_actor_wire_tests_test_fresh_heartbeat_cannot_mask_old_model_input(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}
