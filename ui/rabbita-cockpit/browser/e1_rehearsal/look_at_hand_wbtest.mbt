///|
test "LookAtHand follows the torso, centers either distal mesh and restores the measured row" {
  let (scene, names, row) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  for yaw in [0.0, 0.6, -0.8] {
    row[7 + names.search("waist_yaw_joint").unwrap()] = yaw
    row[0] = 0.72
    row[3] = @math.sin(0.15)
    row[6] = @math.cos(0.15)
    let original = row.copy()
    for left in [true, false] {
      let arm = if left { "l_arm_" } else { "r_arm_" }
      let trial = rig.look_at_hand(row, left).unwrap()
      let camera = trial.camera
      assert_true(camera.pixel(camera.eye.sub(camera.forward)) is None)
      let (u, v) = camera.hand(trial.end).unwrap()
      assert_true((u - camera.cx).abs() < 2 && (v - camera.cy).abs() < 2)
      assert_eq(trial.pose(rig, 0).unwrap().row, original)
      assert_eq(trial.pose(rig, 250).unwrap().row, original)
      assert_true(trial.pose(rig, 251) is None)
      for tick in 0..<=125 {
        let sample = trial.pose(rig, tick).unwrap()
        assert_eq(sample.row, trial.pose(rig, 250 - tick).unwrap().row)
        if tick >= 100 {
          assert_eq(sample.row, trial.end.row)
        }
        for i, name in names {
          if name.has_prefix(arm) {
            let (lo, hi) = rig.limits(name).unwrap()
            assert_true(sample.row[7 + i] >= lo && sample.row[7 + i] <= hi)
          } else {
            assert_eq(sample.row[7 + i], original[7 + i])
          }
        }
      }
      let mesh = "public/e1/assets/meshes/" + arm + "elbow_yaw_link.STL.mesh"
      let (vertices, _) = @tree.triangles(read_rig_mesh(mesh), true)
      let distal = vertices.filter(p => p.z <= -0.165)
      assert_true(distal.length() > 0)
      for p in distal {
        let (x, y) = camera.pixel(trial.end.forearm.transform_point(p)).unwrap()
        assert_true(x >= 0 && x < 640 && y >= 0 && y < 480)
      }
      assert_eq(row, original)
    }
  }
}

///|
fn check_slow_lift(
  rig : Rig,
  names : Array[String],
  row : Array[Double],
  left : Bool,
) -> Double raise {
  let original = row.copy()
  let arm = if left { "l_arm_" } else { "r_arm_" }
  let moving = ["shoulder_pitch", "shoulder_yaw", "elbow_pitch", "elbow_yaw"].map(axis => {
      7 + names.search(arm + axis + "_joint").unwrap()
    },
  )
  let trial = rig.look_at_hand(row, left, slow=true).unwrap()
  assert_eq(trial.last(), 1550)
  assert_eq(trial.end.row, rig.look_at_hand(row, left).unwrap().end.row)
  let mut previous = original
  let mut max_step = 0.0
  for tick in 0..<=1550 {
    let pose = trial.pose(rig, tick).unwrap().row
    if tick == 0 || tick == 1550 {
      assert_eq(pose, original)
    } else if tick >= 750 && tick <= 800 {
      assert_eq(pose, trial.end.row)
    }
    for i, angle in pose {
      if moving.contains(i) {
        max_step = max_step.max((angle - previous[i]).abs())
      } else {
        assert_eq(angle, original[i])
      }
    }
    previous = pose
  }
  assert_true(trial.pose(rig, 1551) is None)
  assert_eq(row, original)
  max_step * 180 / @math.PI
}

///|
test "LookAtHand preserves the E1's asymmetric shoulder rolls for the entire motion" {
  let (scene, names, row) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  // Measured at frame 75. Keep the signed angles, including the left
  // reading just below the nominal lower stop in the assembly model.
  row[7 + names.search("l_arm_shoulder_roll_joint").unwrap()] = -0.08106327056884766
  row[7 + names.search("r_arm_shoulder_roll_joint").unwrap()] = 0.058556556701660156
  let original = row.copy()
  for left in [true, false] {
    let step = check_slow_lift(rig, names, row, left)
    assert_true(step > 0 && step <= 0.181)
    let arm = if left { "l_arm_" } else { "r_arm_" }
    let trial = rig.look_at_hand(row, left).unwrap()
    let moving = ["shoulder_pitch", "shoulder_yaw", "elbow_pitch", "elbow_yaw"].map(axis => {
        arm + axis + "_joint"
      },
    )
    for tick in 0..<=250 {
      let pose = trial.pose(rig, tick).unwrap()
      for i, name in names {
        if !moving.contains(name) || tick == 0 || tick == 250 {
          assert_eq(pose.row[7 + i], original[7 + i])
        }
      }
    }
    let (x, y) = trial.camera.hand(trial.end).unwrap()
    assert_true(
      (x - trial.camera.cx).abs() < 2 && (y - trial.camera.cy).abs() < 2,
    )
    assert_eq(row, original)
  }
}

///|
test "the simulated lens looks out from in front of the E1 head shell" {
  let (xml, names, row) = rig_fixture()
  let camera = load_rig(xml, names).unwrap().hand_camera(row).unwrap()
  let scene = @tree.load(xml)
  let q = scene.initial.q.copy()
  for i in 0..<row.length() {
    q[i] = row[i]
  }
  let motion = scene.tree.forward({ q, v: scene.initial.v, })
  let name = "waist_roll_link.STL"
  guard scene.collision_meshes.filter(v => v.mesh == name) is [mesh] else {
    fail("expected the head and torso mesh")
  }
  let transform = motion.frames[mesh.body].pose.compose(mesh.placement)
  let (vertices, _) = @tree.triangles(
    read_rig_mesh("public/e1/assets/meshes/" + name + ".mesh"),
    true,
  )
  for vertex in vertices {
    assert_true(transform.transform_point(vertex).x < camera.eye.x)
  }
}

///|
test "LookAtHand on a paired private frame reports projections separately from measured angles" {
  let path = @host.text(global_value("process"), "env.MOONROBO_LOOK_FRAME")
  guard path != "" else { return }
  let frame = call(global_value("JSON"), "parse", [
    v(read_rig_asset(path, "utf8")),
  ])
  let (scene, names, _) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  let row = measured_row(names, prop(frame, "pose")).unwrap()[:].to_owned()
  for left in [true, false] {
    let step = check_slow_lift(rig, names, row, left)
    let trial = rig.look_at_hand(row, left).unwrap()
    let (u, v) = trial.camera.hand(trial.end).unwrap()
    let side = if left { "left" } else { "right" }
    let first = match trial.camera.hand(trial.start) {
      Some((x, y)) => "(\{x}, \{y})"
      None => "behind lens"
    }
    println(
      "LookAtHand \{side} measured pose projection \{first}, simulated hand (\{u}, \{v}), largest slow step \{step} degrees",
    )
    assert_true((u - 320).abs() < 10 && (v - 240).abs() < 10)
    assert_eq(trial.pose(rig, 250).unwrap().row, row)
  }
}
