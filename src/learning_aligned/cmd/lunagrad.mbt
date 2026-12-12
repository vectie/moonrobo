///|
/// Resolve the model recipe before probing the local installation. Missing
/// CUDA components must never switch an SMC job to different numerics.
fn aligned_recipe(
  config : Json,
  learner : @aligned.LearnerConfig,
) -> (String, String) raise {
  let standard = {
    ..@aligned.LearnerConfig::default(),
    learning_rate: learner.learning_rate,
  }
  let full = Json(learner) == Json(standard)
  let scalar = "moonbit-scalar-f64"
  let gpu = "lunagrad-supermimic-fp32-v1"
  let requested : String? = match config {
    Object(fields) =>
      match fields.get("numeric_backend") {
        Some(value) => Some(@json.from_json(value))
        None => None
      }
    _ => fail("training config must be a JSON object")
  }
  let mode = setting(
    config,
    "observation_mode",
    if full && requested != Some(scalar) {
      "smc"
    } else {
      "paper"
    },
  )
  let supported = full && mode == "smc"
  let backend = requested.unwrap_or(if supported { gpu } else { scalar })
  guard backend == gpu || backend == scalar else {
    fail(
      "numeric_backend must be lunagrad-supermimic-fp32-v1 or moonbit-scalar-f64",
    )
  }
  guard backend != gpu || supported else {
    fail(
      "LunaGrad requires the full G1 SMC architecture and optimizer schedule",
    )
  }
  (backend, mode)
}

///|
/// Installation selects the fixed learner executable and its paired AOT
/// artifact. Neither the model nor the sampled request supplies a program.
async fn installed_lunagrad() -> String {
  guard @env.get_env_var("LUNAGRAD_SUPERMIMIC_HOME") is Some(home) &&
    home.has_prefix("/") &&
    home != "/" &&
    @fs.exists(home + "/lunagrad-supermimic") &&
    @fs.exists(home + "/liblunagrad_banked.so") else {
    fail(
      "G1 SMC training requires LunaGrad. Set LUNAGRAD_SUPERMIMIC_HOME to the absolute directory containing lunagrad-supermimic and liblunagrad_banked.so. For scalar CPU training select numeric_backend=moonbit-scalar-f64 explicitly.",
    )
  }
  home
}
