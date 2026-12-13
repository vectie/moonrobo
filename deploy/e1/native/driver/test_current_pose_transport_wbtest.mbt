///|
fn test_current_pose_transport_current() -> V raise {
  let mut v_sample = obj_none()
  v_sample = test_drum_transport_row()
  set(v_sample, txt("stage"), txt("hold"))
  set(
    get(get(v_sample, txt("motors")), int(19L)),
    txt("pos"),
    op("neg", [real(0.00476837158203125)]),
  )
  set(
    v_sample,
    txt("current_pose_commissioning"),
    dict([
      (txt("format"), txt("moonrobo.e1-current-pose-commissioning.v1")),
      (txt("scope"), txt("unchanged-raw-hold-and-elbows-only")),
      (
        txt("expected_knee_raw_rad"),
        get(get(get(v_sample, txt("motors")), int(19L)), txt("pos")),
      ),
      (txt("evidence_sha256"), op("mul", [txt("a"), int(64L)])),
    ]),
  )
  return v_sample
}

///|
fn test_current_pose_transport_current_pose_tests_test_exact_current_hold_is_admitted(
  v_self : V,
) -> V raise {
  let mut v_sample = obj_none()
  v_sample = test_current_pose_transport_current()
  ignore(
    call(v_self, "assertEqual", [
      january_transport_validate_frame(
        v_sample,
        obj_none(),
        obj_none(),
        txt("hold"),
        obj_none(),
        obj_none(),
        obj_none(),
        obj_none(),
      ),
      get(v_sample, txt("motors")),
    ]),
  )
  obj_none()
}

///|
test "CurrentPoseTests exact current hold is admitted" {
  boot()
  ignore(
    test_current_pose_transport_current_pose_tests_test_exact_current_hold_is_admitted(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_current_pose_transport_current_pose_tests_test_changed_raw_knee_other_leg_bad_profile_and_shadow_are_rejected(
  v_self : V,
) -> V raise {
  let mut v_fault = obj_none()
  let mut v_sample = obj_none()
  let cursor_1 = iterator(
    tuple([
      txt("knee"),
      txt("other-leg"),
      txt("scope"),
      txt("digest"),
      txt("shadow"),
      txt("stage"),
    ]),
  )
  while step(cursor_1) is Some(element_2) {
    v_fault = element_2
    v_sample = test_current_pose_transport_current()
    if truth(op("eq", [v_fault, txt("knee")])) {
      set(
        get(get(v_sample, txt("motors")), int(19L)),
        txt("pos"),
        op("iadd", [
          get(get(get(v_sample, txt("motors")), int(19L)), txt("pos")),
          real(0.001),
        ]),
      )
    }
    if truth(op("eq", [v_fault, txt("other-leg")])) {
      set(
        get(get(v_sample, txt("motors")), int(8L)),
        txt("pos"),
        op("neg", [real(0.001)]),
      )
    }
    if truth(op("eq", [v_fault, txt("scope")])) {
      set(
        get(v_sample, txt("current_pose_commissioning")),
        txt("scope"),
        txt("whole-body"),
      )
    }
    if truth(op("eq", [v_fault, txt("digest")])) {
      set(
        get(v_sample, txt("current_pose_commissioning")),
        txt("evidence_sha256"),
        txt("not-evidence"),
      )
    }
    if truth(op("eq", [v_fault, txt("shadow")])) {
      set(v_sample, txt("shadow"), flag(true))
    }
    if truth(op("eq", [v_fault, txt("stage")])) {
      set(v_sample, txt("stage"), txt("elbow"))
    }
    under(call(v_self, "subTest", [], kw=fields([("fault", v_fault)])), _ => {
      under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
        ignore(
          january_transport_validate_frame(
            v_sample,
            obj_none(),
            obj_none(),
            get(v_sample, txt("stage")),
            obj_none(),
            obj_none(),
            obj_none(),
            obj_none(),
          ),
        )
      })
    })
  }
  obj_none()
}

///|
test "CurrentPoseTests changed raw knee other leg bad profile and shadow are rejected" {
  boot()
  ignore(
    test_current_pose_transport_current_pose_tests_test_changed_raw_knee_other_leg_bad_profile_and_shadow_are_rejected(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_current_pose_transport_current_pose_tests_test_held_targets_cannot_change(
  v_self : V,
) -> V raise {
  let mut v_sample = obj_none()
  let mut v_baseline = obj_none()
  let mut v_changed = obj_none()
  v_sample = test_current_pose_transport_current()
  v_baseline = january_transport_validate_frame(
    v_sample,
    obj_none(),
    obj_none(),
    txt("hold"),
    obj_none(),
    obj_none(),
    obj_none(),
    obj_none(),
  )
  v_changed = call(dependency("copy"), "deepcopy", [v_sample])
  set(
    get(get(v_changed, txt("motors")), int(18L)),
    txt("pos"),
    op("iadd", [
      get(get(get(v_changed, txt("motors")), int(18L)), txt("pos")),
      real(0.001),
    ]),
  )
  under(call(v_self, "assertRaises", [built("AssertionError")]), _ => {
    ignore(
      january_transport_validate_frame(
        v_changed,
        v_baseline,
        obj_none(),
        txt("hold"),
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
test "CurrentPoseTests held targets cannot change" {
  boot()
  ignore(
    test_current_pose_transport_current_pose_tests_test_held_targets_cannot_change(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}
