///|
fn verify_push(
  rig : Rig,
  row : Array[Double],
  left : Bool,
  start : Double,
) -> Unit raise {
  let original = row.copy()
  guard rig.push(row, left, start) is Some(trial) else {
    fail("no push for arm \{left}, start \{start}")
  }
  let last = trial.block.length() - 1
  let end = trial.block[last]
  let moved = end.x - start
  println(
    "Guide simulation left=\{left}, start=\{start}, travel=\{moved}, contact=\{trial.first_touch.unwrap_or(-1)}, release=\{trial.release.unwrap_or(-1)}",
  )
  assert_eq(trial.pose(0).row, original)
  assert_eq(trial.pose(last).row, original)
  assert_eq(row, original)
  assert_eq(last, 400)
  assert_eq(end.speed, 0)
  assert_true(!end.touching)
  if start == 0.5 {
    assert_true(trial.first_touch is None && trial.release is None)
    assert_eq(moved, 0)
  } else {
    let hit = trial.first_touch.unwrap()
    let clear = trial.release.unwrap()
    assert_true(hit > 100 && hit <= 200 && clear > 200 && clear < 300)
    assert_eq(trial.phase(hit), "Touch")
    assert_eq(trial.phase(clear), "Release")
    assert_true((end.x - 0.44).abs() < 0.002)
    assert_true(trial.block[hit - 1].x == start)
    assert_true(trial.block[clear].x <= end.x)
  }
  for tick in 1..<=last {
    let pose = trial.pose(tick)
    let sample = trial.block[tick]
    let tip = trial.guide.in_guide(pose.point)
    assert_true(sample.x >= trial.block[tick - 1].x)
    assert_true(tip.x + 0.026 <= sample.x - block_half.x + 1.0e-8)
    let prefix = if left { "l_arm_" } else { "r_arm_" }
    for name, axis in rig.editable {
      if !name.has_prefix(prefix) {
        assert_eq(pose.row[axis.0], row[axis.0])
      }
    }
    assert_eq(pose.row[:19].to_owned(), original[:19].to_owned())
  }
}

///|
test "both forearm tips drive the block through contact and release, never pull it back" {
  let (scene, names, row) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  for left in [true, false] {
    for start in [0.35, 0.40, 0.50] {
      verify_push(rig, row, left, start)
    }
  }
}

///|
test "the E1 room capture supplies the measured starting pose for a virtual guide" {
  let root = @host.text(global_value("process"), "env.MOONROBO_E1_RGBD")
  guard root != "" else { return }
  let (scene, names, _) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  let frame = call(global_value("JSON"), "parse", [
    v(read_rig_asset(root + "/media/imports/82.json", "utf8")),
  ])
  let row = measured_row(names, prop(frame, "pose")).unwrap()[:].to_owned()
  for left in [true, false] {
    for start in [0.35, 0.40, 0.50] {
      verify_push(rig, row, left, start)
    }
  }
}

///|
test "guide contact resolves forward closing speed and the block coasts to a stop on release" {
  let start : BlockSample = { x: 0.35, speed: 0, touching: false, }
  let pushed = start
    .advance(@geo.vec3(0.288, 0, 0), @geo.vec3(0.291, 0, 0))
    .unwrap()
  assert_true(pushed.touching)
  assert_true(
    (pushed.x - 0.351).abs() < 1.0e-10 && (pushed.speed - 0.15).abs() < 1.0e-10,
  )
  let away = @geo.vec3(0.25, 0, 0)
  let released = pushed.advance(@geo.vec3(0.291, 0, 0), away).unwrap()
  assert_true(
    !released.touching && released.x > pushed.x && released.speed < pushed.speed,
  )
  let final_sample = released
    .advance(away, away)
    .unwrap()
    .advance(away, away)
    .unwrap()
  assert_eq(final_sample.speed, 0)
  let slide = pushed.speed * pushed.speed / (2.0 * 0.3 * 9.81)
  assert_true((final_sample.x - pushed.x - slide).abs() < 1.0e-10)
  assert_true(start.advance(away, rail_center) is None)
  assert_true(start.advance(away, @geo.vec3(0.35, 0.06, 0)) is None)
}
