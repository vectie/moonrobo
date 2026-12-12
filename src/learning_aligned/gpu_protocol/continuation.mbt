///|
struct ContinuationWorld {
  frame : Int32
  episode_step : Int32
  start_bin : Int32
  previous : Array[Double]
  xi : Array[Double]
  episode_return : Double
  discounted : Double
}

///|
/// Host bookkeeping only. The caller must preserve the matching physics owner
/// at the same post-step boundary and restore it separately before collection.
pub struct ProtocolContinuation {
  priv format : String
  priv backend : String
  priv config : ProtocolConfig
  priv motion_identity : Json
  priv worlds : Array[ContinuationWorld]
  priv bin_returns : Array[Double]
  priv bin_average : Array[Double]
  priv bin_completed : Array[Int32]
  priv rng : UInt32
}

///|
fn TrackingProtocol::motion_identity(self : TrackingProtocol) -> Json {
  let motion = self.motion
  {
    "names": Json(motion.names),
    "source_labels": Json(motion.source_sha256),
    "source_fps": Json(motion.source_fps),
    "orthonormal_heading": Json(motion.orthonormal_heading),
    "clip_start": Json(motion.clip_start),
    "clip_end": Json(motion.clip_end),
    "bins": Json(motion.bins.map(bin => Json([bin.start, bin.clip_end]))),
  }
}

///|
fn TrackingProtocol::require_continuation_boundary(
  self : TrackingProtocol,
) -> Unit raise {
  guard !self.eval_mode && self.pending_inspection is None else {
    fail(
      "GPU continuation requires a training boundary without pending inspection",
    )
  }
}

///|
/// Copies host state at a quiescent training boundary. No adapter call or
/// payload digest is needed. This is not a complete simulator checkpoint.
pub fn TrackingProtocol::capture_continuation(
  self : TrackingProtocol,
) -> ProtocolContinuation raise {
  self.require_continuation_boundary()
  let (bin_returns, bin_average, bin_completed) = self.sampler.snapshot()
  let worlds = Array::makei(self.adapter.num_envs, i => {
    frame: self.frames[i],
    episode_step: self.episode_steps[i],
    start_bin: self.start_bins[i],
    previous: self.previous[i].copy(),
    xi: self.xi[i].copy(),
    episode_return: self.returns[i],
    discounted: self.discounted[i],
  })
  {
    format: "moonrobo.aligned.gpu-host-continuation.v1",
    backend: self.adapter.backend,
    config: self.config,
    motion_identity: self.motion_identity(),
    worlds,
    bin_returns,
    bin_average,
    bin_completed,
    rng: self.rng.state(),
  }
}

///|
fn continuation_finite(value : Double) -> Bool {
  !value.is_nan() && !value.is_inf()
}

///|
/// Restores only the host half. Does not reset, upload context, read, or step
/// the adapter; its paired solver state must be supplied by the caller.
pub fn TrackingProtocol::restore_continuation(
  self : TrackingProtocol,
  saved : ProtocolContinuation,
) -> Unit raise {
  self.validate_continuation(saved)
  self.sampler.restore(
    saved.bin_returns,
    saved.bin_average,
    saved.bin_completed,
  )
  self.rng.set_state(saved.rng)
  for i, world in saved.worlds {
    self.frames[i] = world.frame
    self.episode_steps[i] = world.episode_step
    self.start_bins[i] = world.start_bin
    self.previous[i] = world.previous.copy()
    self.xi[i] = world.xi.copy()
    self.returns[i] = world.episode_return
    self.discounted[i] = world.discounted
  }
}

///|
fn TrackingProtocol::validate_continuation(
  self : TrackingProtocol,
  saved : ProtocolContinuation,
) -> Unit raise {
  self.require_continuation_boundary()
  let count = self.motion.bins.length()
  guard saved.format == "moonrobo.aligned.gpu-host-continuation.v1" &&
    saved.backend == self.adapter.backend &&
    Json(saved.config) == Json(self.config) &&
    saved.motion_identity == self.motion_identity() &&
    saved.worlds.length() == self.adapter.num_envs &&
    saved.rng != 0U &&
    saved.bin_returns.length() == count &&
    saved.bin_average.length() == count &&
    saved.bin_completed.length() == count &&
    saved.bin_returns.all(continuation_finite) &&
    saved.bin_average.all(value => continuation_finite(value) && value >= 0.0) &&
    saved.bin_average.any(value => value > 0.0) &&
    saved.bin_completed.all(n => n >= 0) else {
    fail("GPU host continuation identity or sampler differs")
  }
  for world in saved.worlds {
    guard world.frame >= 0 &&
      world.frame < self.motion.states.length() &&
      world.episode_step >= 0 &&
      world.episode_step < self.config.max_episode_steps &&
      world.start_bin >= 0 &&
      world.start_bin < count &&
      world.previous.length() == 29 &&
      world.previous.all(continuation_finite) &&
      world.xi.length() == 33 &&
      world.xi.all(continuation_finite) &&
      world.xi[0] > 0.0 &&
      continuation_finite(world.episode_return) &&
      continuation_finite(world.discounted) else {
      fail("invalid GPU host continuation world")
    }
  }
  let candidate = @aligned.ReturnBinSampler::new(
    self.motion.bins,
    gamma=self.config.gamma,
  )
  candidate.restore(saved.bin_returns, saved.bin_average, saved.bin_completed)
  let weights = candidate.probabilities()
  let usable = for i, bin in self.motion.bins; total = 0.0 {
    continue total + (if bin.clip_end > bin.start { weights[i] } else { 0.0 })
  } nobreak {
    total
  }
  guard weights.all(weight => continuation_finite(weight) && weight >= 0.0) &&
    continuation_finite(usable) &&
    usable > 0.0 else {
    fail("GPU host continuation yields invalid reset probabilities")
  }
}
