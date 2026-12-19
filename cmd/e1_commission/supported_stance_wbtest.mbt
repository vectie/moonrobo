///|
async test "normal supported stance uses fresh knees and cannot borrow the November exception" {
  let request = @fs.read_file("deploy/e1/supported-sdk-stance.json").json()
  assert_true(supported_pose(request) is SdkStance)
  let (packet, _) = decode_status(raw_status(Json::null()), position_only=true)
  packet.q[8] = 0.16880321502685547
  packet.q[19] = 0.18215465545654297
  packet.validate_sdk_legs()
  let original : Json = {
    "format": "moonrobo.e1-current-pose-commissioning.v1",
    "scope": "unchanged-raw-hold-and-elbows-only",
    "expected_knee_raw_rad": -0.00476837158203125,
    "evidence_sha256": "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef",
  }
  guard supported_pose(original) is Commissioned(v1) else {
    fail("expected legacy profile")
  }
  try v1.validate_baseline(packet.q[:]) catch {
    err => assert_true(err.to_string().contains("current knee differs"))
  } noraise {
    _ => fail("accepted a mismatched November commissioning profile")
  }
  packet.q[19] = -0.00476837158203125
  v1.validate_baseline(packet.q[:])
  try packet.validate_sdk_legs() catch {
    err => assert_true(err.to_string().contains("slot 19"))
  } noraise {
    _ => fail("inherited the negative knee exception")
  }
  try
    supported_pose({ "format": "moonrobo.e1-sdk-stance.v1", "scope": "hold" })
  catch {
    _ => ()
  } noraise {
    _ => fail("admitted an unrelated stage")
  }
}

///|
test "only a passive shadow may observe the two shoulder offsets" {
  for shadow in [true, false] {
    assert_false(supported_observation_only([], shadow~))
    for slots in [[1], [12], [1, 12], [1, 3], [19], [22]] {
      if shadow && slots.all(i => i == 1 || i == 12) {
        assert_true(supported_observation_only(slots, shadow~))
      } else {
        try supported_observation_only(slots, shadow~) catch {
          err => {
            let reason = err.to_string()
            assert_true(
              reason.contains(
                "MoonRobo planner blocked the pose before sending",
              ),
            )
            assert_true(
              reason.contains(
                "Slots \{slots.map(i => i.to_string()).join(", ")} fall outside the published E1 joint table",
              ),
            )
          }
        } noraise {
          _ => fail("out-of-range setpoint admitted")
        }
      }
    }
  }
}
