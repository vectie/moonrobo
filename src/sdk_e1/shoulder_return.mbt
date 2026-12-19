///|
/// Generate a ten-second pose reference from a preflight or SDK reading.
/// At 20 ms spacing the 501 frames include both endpoints. For example,
/// frames[250] contains the half-way pose. No transport is involved.
pub fn shoulder_return_trajectory(
  profile : @core.RobotProfile,
  frame : Json,
) -> Json raise {
  guard profile.platform == "noetix-e1" else { fail("expected an E1 RoboBook") }
  let start = measured_pose_rad(frame)
  let path = @e1_pose.ShoulderReturn::new(start)
  let duration_ms = @e1_pose.SHOULDER_RETURN_MS.to_int()
  let step_ms = 20
  let frames : Array[Json] = Array::makei(duration_ms / step_ms + 1, i => {
    let ms = i * step_ms
    {
      "elapsed_ms": Json(ms),
      "position_rad_sdk_order": Json(path.at_ms(ms.to_int64())),
    }
  })
  {
    "format": "moonrobo.e1-shoulder-return.v1",
    "robot_id": Json(profile.id),
    "published": false,
    "duration_ms": Json(duration_ms),
    "step_ms": Json(step_ms),
    "frames": Json(frames),
  }
}
