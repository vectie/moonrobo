///|
fn clearance_fixture() -> @urdf.UrdfModel {
  @urdf.parse(
    (
      #|<robot name="fixture">
      #|  <link name="base">
      #|    <collision><origin xyz="0 1 0" rpy="0 0 1.5707963267948966"/><geometry><box size="1 .2 .2"/></geometry></collision>
      #|  </link>
      #|  <link name="tool">
      #|    <collision><origin xyz="1 0 0"/><geometry><sphere radius=".1"/></geometry></collision>
      #|  </link>
      #|  <joint name="turn" type="revolute">
      #|    <parent link="base"/><child link="tool"/><axis xyz="0 0 1"/>
      #|    <limit lower="0" upper="1.8" effort="0" velocity="0"/>
      #|  </joint>
      #|</robot>
    ),
  )
}

///|
fn clearance_request() -> @urdf_viewport.ClearanceRequest {
  {
    tool_link: "tool",
    joint_names: ["turn"],
    pose_waypoints_rad: [[0.0], [1.5707963267948966]],
    subdivisions: 4,
    pairs: [{ first: "tool", second: "base", }],
  }
}

///|
test "sampled collision proxies use joint and rotated box frames" {
  let report = @urdf_viewport.inspect_clearance(
    clearance_fixture(),
    clearance_request(),
  )
  assert_eq(report.samples.length(), 5)
  let start = report.samples[0]
  let end = report.samples[4]
  assert_true((start.gaps_m[0] - (1.06.sqrt() - 0.1)).abs() < 1.0e-9)
  assert_true((end.gaps_m[0] + 0.2).abs() < 1.0e-9)
  assert_true((end.tool.world_basis.yx - 1.0).abs() < 1.0e-9)
}

///|
test "sampled collision proxies reject an out-of-limit waypoint" {
  let request = { ..clearance_request(), pose_waypoints_rad: [[0.0], [2.0]], }
  let rejected = try {
    ignore(@urdf_viewport.inspect_clearance(clearance_fixture(), request))
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}

///|
test "clearance refuses disconnected frames, invalid axes and malformed origins" {
  let fixture = clearance_fixture()
  let models = [
    { ..fixture, links: [..fixture.links, "unrelated-root"], },
    {
      ..fixture,
      joints: fixture.joints.map(joint => { ..joint, axis: "0 0 0", }),
    },
    {
      ..fixture,
      joints: fixture.joints.map(joint => { ..joint, axis: "invalid 1 0", }),
    },
    {
      ..fixture,
      joints: fixture.joints.map(joint => {
        ..joint,
        origin: { ..joint.origin, xyz: "0 invalid 0", },
      }),
    },
    {
      ..fixture,
      collisions: fixture.collisions.map(collision => {
        ..collision,
        origin: { ..collision.origin, rpy: "0 0", },
      }),
    },
  ]
  for model in models {
    let rejected = try {
      ignore(@urdf_viewport.inspect_clearance(model, clearance_request()))
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
  }
}

///|
test "wrist study measures signed gravity torque and a radius-24 mm cable corner" {
  let fixture = clearance_fixture()
  let model = {
    ..fixture,
    joints: fixture.joints.map(joint => { ..joint, axis: "0 1 0", }),
  }
  let request = clearance_request()
  let study : @urdf_viewport.WristStudyInput = {
    cable_points: [
      { link: "base", local_m: { x: 0.0, y: 0.0, z: 0.45, }, },
      { link: "base", local_m: { x: 0.1, y: 0.0, z: 0.45, }, },
      { link: "base", local_m: { x: 0.1, y: 0.1, z: 0.45, }, },
    ],
    cable_radius_m: 0.003,
    cable_bend_m: 0.024,
    cable_obstacles: ["base"],
    masses: [],
    payload: {
      point: { link: "tool", local_m: { x: 0.35, y: 0.0, z: 0.0, }, },
      mass_kg: 1.0,
    },
    torque_joints: ["turn"],
  }
  let result = @urdf_viewport.inspect_wrist_study(model, request, study)
  let first = result.study_samples[0]
  assert_true((first.torque_loaded_nm[0] - 3.4323275).abs() < 1.0e-9)
  assert_eq(first.torque_unloaded_nm[0], 0.0)
  let length = first.cable_length_m.unwrap()
  assert_true((length - (0.152 + 0.024 * 1.5707963267948966)).abs() < 1.0e-9)
  assert_true(first.cable_gaps_m[0] > 0.0)
  assert_true(result.final_cable_centerline_m.length() > 12)
  let unfit = @urdf_viewport.inspect_wrist_study(model, request, {
    ..study,
    cable_bend_m: 0.2,
  })
  assert_true(
    unfit.study_samples.all(sample => {
      sample.cable_length_m is None && sample.cable_gaps_m.is_empty()
    }),
  )
  assert_true(unfit.final_cable_centerline_m.is_empty())
}
