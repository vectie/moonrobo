///|
test "E1 profiles report the active LunaKine actor runtime" {
  let robot = profile()
  for legacy in [true, false] {
    assert_true(
      robot.sensor_contract(legacy~)
      is { "runtime": "LunaKine E1 actor with physical-axis projection", .. },
    )
  }
}
