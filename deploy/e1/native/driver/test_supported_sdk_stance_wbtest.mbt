///|
fn sdk_stance_candidate() -> (V, V) raise {
  let candidates = test_supported_elbow_validation_candidates()
  let row = get(get(candidates, int(1L)), int(0L))
  let meta = get(row, txt("supported_elbow_trial"))
  let path = call(dependency("pathlib"), "Path", [deployment_file()])
  let (profile, _) = supported_elbow_validation_load_profile(
    call(path, "with_name", [txt("supported-elbow-5deg.json")]),
    obj_none(),
  )
  set(meta, txt("profile"), profile)
  set(meta, txt("settings"), get(profile, txt("feedback")))
  let pose = call(dependency("json"), "loads", [
    call(
      call(path, "with_name", [txt("supported-sdk-stance.json")]),
      "read_text",
      [],
    ),
  ])
  set(row, txt("current_pose_commissioning"), pose)
  for
    (slot, position) in [
      (1L, 0.01),
      (12L, -0.01),
      (8L, 0.16880321502685547),
      (19L, 0.18215465545654297),
    ] {
    set(get(get(row, txt("motors")), int(slot)), txt("pos"), real(position))
    set(get(meta, txt("seed_position")), int(slot), real(position))
    set(get(meta, txt("input_position")), int(slot), real(position))
  }
  let validator = supported_elbow_validation_supported_elbow_validator_new(
    profile,
    flag(false),
  )
  (row, validator)
}

///|
fn check_sdk_stance_frame(row : V, validator : V) -> Unit raise {
  ignore(
    january_transport_validate_frame(
      row,
      obj_none(),
      obj_none(),
      txt("supported-elbow"),
      obj_none(),
      obj_none(),
      validator,
      obj_none(),
    ),
  )
}

///|
test "ELF opening reports all three raw offsets before movement and accepts exact endpoints" {
  boot()
  let q = invoke(built("list"), [op("mul", [tuple([real(0.0)]), int(23L)])])
  let stamp = txt("1798116487033591950")
  let row = fields([
    ("interface", txt("eno1")),
    ("kind", txt("feedback")),
    ("sample", fields([("source_ns", stamp), ("measured_rad_sdk_order", q)])),
  ])
  let testcase = call(dependency("unittest"), "TestCase", [])
  for (id, angle) in [(1L, -0.08), (3L, 0.00019073486328125), (12L, 0.026)] {
    set(q, int(id), real(angle))
  }
  let report = opening_report(row)
  ignore(
    call(testcase, "assertEqual", [
      get(report, txt("outside_slots")),
      sequence([int(1L), int(3L), int(12L)]),
    ]),
  )
  ignore(call(testcase, "assertEqual", [get(report, txt("source_ns")), stamp]))
  for id in [1L, 3L, 12L] {
    set(q, int(id), real(0.0))
  }
  ignore(
    call(testcase, "assertEqual", [
      get(opening_report(row), txt("outside_slots")),
      sequence([]),
    ]),
  )
}

///|
test "SDK stance sender checks a normal bent knee and requires matching shadow scope" {
  boot()
  let testcase = call(dependency("unittest"), "TestCase", [])
  let (row, validator) = sdk_stance_candidate()
  assign(validator, "sdk_stance", flag(true))
  check_sdk_stance_frame(row, validator)
  let (other, legacy) = sdk_stance_candidate()
  assign(legacy, "sdk_stance", flag(false))
  under(call(testcase, "assertRaises", [built("AssertionError")]), _ => {
    check_sdk_stance_frame(other, legacy)
  })
}

///|
test "SDK audit rejects shoulder offsets in raw inputs or targets, negative knees and excessive fold" {
  boot()
  let testcase = call(dependency("unittest"), "TestCase", [])
  for
    (slot, invalid) in [
      (1L, -0.07991886138916016),
      (12L, 0.02574920654296875),
      (19L, -0.00476837158203125),
      (8L, -0.001),
    ] {
    for
      (field, label) in [
        ("seed_position", "seed"),
        ("input_position", "feedback"),
        ("motors", "target"),
      ] {
      let (row, _) = sdk_stance_candidate()
      supported_sdk_stance_check(row)
      if field == "motors" {
        set(get(get(row, txt("motors")), int(slot)), txt("pos"), real(invalid))
      } else {
        set(
          get(get(row, txt("supported_elbow_trial")), txt(field)),
          int(slot),
          real(invalid),
        )
      }
      under(
        call(testcase, "assertRaisesRegex", [
          built("AssertionError"),
          txt(
            "MoonRobo sender blocked \{label} at slot \{slot} against the published E1 joint table",
          ),
        ]),
        _ => supported_sdk_stance_check(row),
      )
    }
  }
  let (row, _) = sdk_stance_candidate()
  set(
    get(get(row, txt("supported_elbow_trial")), txt("seed_position")),
    int(3L),
    real(-2.22),
  )
  under(
    call(testcase, "assertRaisesRegex", [
      built("AssertionError"),
      txt("MoonRobo sender blocked the planned fold at slot 3"),
    ]),
    _ => supported_sdk_stance_check(row),
  )
}
