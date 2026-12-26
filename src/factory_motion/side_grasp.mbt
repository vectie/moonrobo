///|
/// Historical Wrist65 R03 left-arm waypoints, in radians. Keep them
/// separate from Factory 01 and do not label them R04 solutions.
fn historical() -> Array[Array[Double]] {
  [
    [
      -0.9470156521321232, -0.8524188066740307, 2.322684168554054, -1.1815879036001613,
      -1.4919074446047529, -1.2730431564046638, 0.47507862239285653,
    ],
    [
      -0.873188224772763, -0.805818515645782, 2.0690878282392777, -0.9796533091444172,
      -1.7133897266828333, -1.0979866324296326, 0.8288568617721072,
    ],
    [
      -0.879645943005142, -0.655894732899469, 2.0121900946242626, -0.6590363255530588,
      -1.9764108449583786, -0.9536479032897017, 1.1192796493039634,
    ],
  ]
}

///|
fn compare_limits(arm : Arm) -> (Int32, Int32) {
  let q = historical()
  let mut pitch = 0
  let mut yaw = 0
  for step in 0..<=1600 {
    let i = if step <= 800 { 0 } else { 1 }
    let t = (step - 800 * i).to_double() / 800
    for j in [5, 6] {
      let angle = q[i][j] * (1 - t) + q[i + 1][j] * t
      if angle < arm.lower[j] || angle > arm.upper[j] {
        if j == 5 {
          pitch += 1
        } else {
          yaw += 1
        }
      }
    }
  }
  (pitch, yaw)
}

///|
/// Reconstruct only the kinematic chain in t1-wrist65-r03.urdf. Its root
/// sits at shoulder height (1.100 m). No dynamics are transferred.
fn original_tip() -> @geo.Vec3 {
  let arm = left_arm(66)
  arm.offsets[0] = @geo.vec3(0, 0.185, 1.100)
  arm.offsets[1] = @geo.vec3(0, 0.025, 0)
  arm.offsets[2] = @geo.vec3(0, 0, -0.045)
  arm.offsets[3] = @geo.vec3(0, 0, -0.200)
  arm.offsets[4] = @geo.vec3(0, 0, -0.1247)
  arm.offsets[5] = @geo.vec3(0, 0, -0.0903)
  forward(arm, historical()[2]).tip
}

///|
fn side_grasp() -> Json raise {
  let waypoints = [[300.0, 200, 800], [350.0, 175, 800], [400.0, 150, 800]]
  let path = interpolate(waypoints.map(metres))
  let goal = @geo.yaw_basis3(rad(60)).mul_basis3(
    @geo.axis_angle_basis3(@geo.vec3(0, 1, 0), rad(-90)),
  )
  let results : Array[Json] = []
  let original = original_tip().scale(1000)
  for wrist in [110, 66] {
    let arm = left_arm(wrist)
    let (pitch, yaw) = compare_limits(arm)
    let replay = forward(arm, historical()[2]).tip.scale(1000)
    let transfer = evaluate_t1(wrist, path, goal, 1, [], None)
    results.push({
      "wrist_mm": wrist,
      "archive_pitch_outside": pitch,
      "archive_yaw_outside": yaw,
      "archive_q_replayed_tip_mm": [replay.x, replay.y, replay.z],
      "replay_target_error_mm": replay.sub(@geo.vec3(400, 150, 800)).length(),
      "replan_reason": transfer.reason,
      "samples_reached": transfer.reached,
      "peak_nm": transfer.peak,
      "load_ratio": transfer.ratio,
      "max_tcp_error_mm": transfer.error_mm,
      "max_angle_error_deg": transfer.error_deg,
      "corner_deg": transfer.corner_deg,
    })
  }
  {
    "scope": "Independent T1 side approach. Historical limits comparison plus new 1 kg static IK in free space. No fixture, cable or collision qualification.",
    "archive": "wrist65-r03",
    "archive_tip_mm": [original.x, original.y, original.z],
    "archived_samples": 1601,
    "replanned_samples": path.length(),
    "waypoints_mm": waypoints,
    "yaw_deg": 60,
    "payload_kg": 1,
    "candidates": results,
  }
}
