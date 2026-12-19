///|
fn fold_fixture() -> Array[Double] raise {
  let asset = @json.parse(read_rig_asset("e1/elbow-reference.json", "utf8"))
  guard asset
    is {
      "joint": "l_arm_elbow_pitch_joint",
      "step_ms": 20,
      "offset_degrees": values,
      ..
    } else {
    fail("Unexpected E1 reference")
  }
  @json.from_json(values)
}

///|
test "supported elbow preview follows the native 5 degree reference and returns exactly" {
  let (scene, names, row) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  let curve = fold_fixture()
  for left in [true, false] {
    let col = elbow_column(names, left)
    row[col] = -0.3
    let trial = rig.elbow_trial(row, left, curve).unwrap()
    let original = row.copy()
    row[col] = -0.45
    for tick in 0..<=925 {
      let pose = trial.pose(rig, tick).unwrap()
      let i = (tick - 150).clamp(min=0, max=750)
      let offset = -2.5 * (1 - @math.cos(2.0 * @math.PI * i.to_double() / 750))
      let expected = original[col] + offset * @math.PI / 180
      assert_true((pose.row[col] - expected).abs() < 1.0e-10)
      if tick <= 150 || tick >= 900 {
        assert_eq(pose.row, original)
      }
      pose.row[col] = original[col]
      assert_eq(pose.row, original)
    }
    assert_true(trial.pose(rig, 926) is None)
    assert_eq(rig.elbow_trial(row, left, curve).unwrap().baseline[col], -0.45)
    row[col] = 0.00019073486328125
    assert_true(rig.elbow_trial(row, left, curve) is None)
    row[col] = -2.40
    assert_true(rig.elbow_trial(row, left, curve) is None)
  }
}

///|
/// Only the measured left elbow baseline is available in this summary.
/// Keep the archived return command, tracking and handback separate.
test "reconstruct the archived supported elbow stage without admitting a physical trial" {
  let dir = @host.text(global_value("process"), "env.MOONROBO_E1_SUPPORTED")
  guard dir != "" else { return }
  fn receipt(name : String) -> V {
    call(global_value("JSON"), "parse", [
      v(read_rig_asset(dir + "/" + name + ".json", "utf8")),
    ])
  }
  let planner = receipt("planner")
  let measured = receipt("measured-motion")
  let transport = receipt("transport")
  assert_eq(@host.text(planner, "stage"), "supported-elbow")
  assert_eq(@host.text(measured, "sender_stop_reason"), "stage complete")
  assert_eq(@host.text(measured, "planner_stop_reason"), "stage complete")
  assert_true(!truthy(prop(transport, "physical_handback_verified")))
  assert_eq(scalar(planner, "final_reference_frame"), 750)
  let (scene, names, row) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  let col = elbow_column(names, true)
  row[col] = scalar(measured, "initial_elbow_deg") * @math.PI / 180
  let trial = rig.elbow_trial(row, true, fold_fixture()).unwrap()
  let peak = trial.pose(rig, 525).unwrap()
  let offset = (peak.row[col] - row[col]) * 180 / @math.PI
  assert_true(
    (offset - scalar(measured, "commanded_elbow_min_offset_deg")).abs() < 1.0e-9,
  )
  assert_eq(trial.pose(rig, 925).unwrap().row, row)
  assert_eq(scalar(measured, "commanded_elbow_last_offset_deg"), 0)
  let tracked = scalar(measured, "measured_elbow_min_offset_deg")
  let residual = scalar(measured, "measured_elbow_last_active_offset_deg")
  assert_true((offset - tracked).abs() > 0.3 && residual.abs() > 1)
  println("Archived elbow peak \{tracked}°, last active offset \{residual}°")
}
