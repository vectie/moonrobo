///|
test "G1 SMC defaults to the fixed LunaGrad worker with no runtime fallback" {
  for
    config in [
      Json::object({}),
      { "observation_mode": "smc", "lr": 0.0001 },
      { "numeric_backend": "lunagrad-supermimic-fp32-v1" },
    ] {
    let (backend, mode) = aligned_recipe(config, learner_config(config))
    assert_eq(backend, "lunagrad-supermimic-fp32-v1")
    assert_eq(mode, "smc")
  }
}

///|
test "explicit scalar and nonstandard CPU recipes retain their observation modes" {
  let cases : Array[(Json, String)] = [
    ({ "numeric_backend": "moonbit-scalar-f64" }, "paper"),
    (
      { "numeric_backend": "moonbit-scalar-f64", "observation_mode": "smc" },
      "smc",
    ),
    ({ "observation_mode": "paper" }, "paper"),
    ({ "observation_mode": "observable" }, "observable"),
    ({ "observation_mode": "smc", "wm_batch": 8, "pi_batch": 4 }, "smc"),
    ({ "wm_hidden": [64, 64, 64] }, "paper"),
  ]
  for (config, observation) in cases {
    let (backend, mode) = aligned_recipe(config, learner_config(config))
    assert_eq(backend, "moonbit-scalar-f64")
    assert_eq(mode, observation)
  }
}

///|
test "an incompatible or misspelled explicit learner fails before allocation" {
  let cases : Array[Json] = [
    { "numeric_backend": "lunagrad-supermimic-fp32-v1", "horizon": 1 },
    {
      "numeric_backend": "lunagrad-supermimic-fp32-v1",
      "observation_mode": "paper",
    },
    { "numeric_backend": "unknown" },
    { "numeric_backend": Json::null() },
  ]
  for config in cases {
    try aligned_recipe(config, learner_config(config)) catch {
      _ => ()
    } noraise {
      _ => fail("invalid explicit learner was accepted")
    }
  }
}
