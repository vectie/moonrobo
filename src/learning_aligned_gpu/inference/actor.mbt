///|
/// SMC-style MLP compute precision. Master parameters and Adam stay FP32.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum MlpPrecision {
  Fp32
  Bf16
}

///|
/// Preserve the original separate matmul/bias path for paired comparisons.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum LinearMode {
  MatmulBias
  NativeLinear
}

///|
#derive(ToJson, FromJson)
pub(all) struct ActorSpec {
  format : String
  observation_mode : String
  hist : Int32
  goal_frames : Int32
  hidden : Array[Int32]
  // Existing actor artifacts omit this field and keep FP32 compute.
  mlp_precision : MlpPrecision?
  policy_linear_mode : LinearMode?
  obs_norm : @aligned.NormSnapshot
  goal_norm : @aligned.NormSnapshot
}

///|
pub fn ActorSpec::mode(self : ActorSpec) -> @aligned.ObservationMode raise {
  match self.observation_mode {
    "paper" => @aligned.Paper
    "smc" => @aligned.Smc
    "observable" => @aligned.Observable
    _ => fail("unsupported actor observation mode")
  }
}

///|
pub fn ActorSpec::validate(self : ActorSpec) -> Unit raise {
  let dim = self.mode().dim()
  guard self.format == "moonrobo.native-tensor-actor-spec.v1" &&
    self.hist > 0 &&
    self.hist <= 10 &&
    self.goal_frames > 0 &&
    self.goal_frames <= 10 &&
    self.hidden.length() <= 4 &&
    self.hidden.all(x => x > 0 && x <= 2048) else {
    fail("actor dimensions exceed bounded native inference profile")
  }
  for
    (norm, width) in [
      (self.obs_norm, dim),
      (self.goal_norm, self.goal_frames * 73),
    ] {
    guard norm.mean.length() == width &&
      norm.variance.length() == width &&
      norm.mean.all(@numeric.finite) &&
      norm.variance.all(x => @numeric.finite(x) && x >= 0.0) &&
      @numeric.finite(norm.count) &&
      norm.count >= 0.0 else {
      fail("invalid actor normalization checkpoint")
    }
  }
}
