///|
/// Conservative planning only. Free memory is shared between CUDA and the
/// host on GB10. It never provides evidence of a measured training peak.
pub(all) struct MotionSize {
  source_frames : Int64
  resampled_frames : Int64
  largest_source_clip : Int64
  clips : Int32
}

///|
pub(all) struct MemoryEstimate {
  motion : MotionSize
  reference_storage : String
  free_bytes : Int64
  budget_bytes : Int64
  peak_bytes : Int64
  components : Map[String, Int64]
}

///|
const GIB : Int64 = 1073741824L

///|
fn gib(bytes : Int64) -> Double {
  @math.round(bytes.to_double() / GIB.to_double() * 100.0) / 100.0
}

///|
pub fn MemoryEstimate::as_dict(self : MemoryEstimate) -> Json {
  let parts = Map([])
  for k, v in self.components {
    parts[k] = gib(v)
  }
  {
    "motion": {
      "source_frames": Json(self.motion.source_frames.to_double()),
      "resampled_frames": Json(self.motion.resampled_frames.to_double()),
      "largest_source_clip": Json(self.motion.largest_source_clip.to_double()),
      "clips": Json(self.motion.clips),
    },
    "reference_storage": Json(self.reference_storage),
    "free_gib": Json(gib(self.free_bytes)),
    "budget_gib": Json(gib(self.budget_bytes)),
    "peak_planning_gib": Json(gib(self.peak_bytes)),
    "components_gib": Json(parts),
    "estimate_only": true,
  }
}

///|
fn positive(value : Json) -> Int64 raise {
  let n = match value {
    Number(v, ..) => v
    String(s) => @string.parse_double(s)
    _ => fail("expected training dimension")
  }
  guard n >= 1.0 && n <= 9007199254740991.0 && n.trunc() == n else {
    fail("all training dimensions must be positive exact integers")
  }
  n.to_int64()
}

///|
fn sizes(
  config : Map[String, Json],
  key : String,
  default_value : Array[Int64],
) -> Array[Int64] raise {
  match config.get(key) {
    None => default_value
    Some(Array(items)) => items.map(positive)
    _ => fail("expected an array of layer widths")
  }
}

///|
fn dimension(
  config : Map[String, Json],
  key : String,
  default_value : Int64,
) -> Int64 raise {
  match config.get(key) {
    Some(v) => positive(v)
    None => default_value
  }
}

///|
fn mul(a : Int64, b : Int64) -> Int64 raise {
  guard a >= 0L && b >= 0L && (b == 0L || a <= 9007199254740991L / b) else {
    fail("memory dimension exceeds exact range")
  }
  a * b
}

///|
fn plus(a : Int64, b : Int64) -> Int64 raise {
  guard a >= 0L && b >= 0L && a <= 9007199254740991L - b else {
    fail("memory sum exceeds exact range")
  }
  a + b
}

///|
fn mlp_params(
  input : Int64,
  hidden : Array[Int64],
  output : Int64,
  layer_norm : Bool,
) -> Int64 raise {
  let mut left = input
  let mut total = 0L
  for right in hidden {
    total = plus(total, mul(left + 1L, right))
    if layer_norm {
      total = plus(total, mul(2L, right))
    }
    left = right
  }
  plus(total, mul(left + 1L, output))
}

///|
pub fn estimate_training_memory(
  config : Map[String, Json],
  size : MotionSize,
  device_free_bytes~ : Int64,
  host_free_bytes~ : Int64,
  reference_storage~ : String = "eager",
) -> MemoryEstimate raise {
  let free = device_free_bytes.min(host_free_bytes)
  guard free > 0L else {
    fail("memory availability is unknown or exhausted; refuse CUDA training")
  }
  guard size.resampled_frames > 0L &&
    size.largest_source_clip >= 2L &&
    size.clips > 0 else {
    fail("invalid motion size")
  }
  let stride = match reference_storage {
    "eager" => 1356L
    "mmap" => 348L
    _ => fail("unknown reference storage mode")
  }
  let n = dimension(config, "num_envs", 0L)
  guard n > 0L else { fail("missing num_envs") }
  let steps = dimension(config, "buffer_steps", 1000L)
  let pi_batch = dimension(config, "pi_batch", 4096L)
  let wm_batch = dimension(config, "wm_batch", 2048L)
  let horizon = dimension(config, "horizon", 32L)
  let window = dimension(config, "wm_window", 8L)
  let hist = dimension(config, "hist", 10L)
  let goals = dimension(config, "goal_frames", 10L)
  let obs = match config.get("observation_mode") {
    None | Some(String("paper")) => 93L
    Some(String("smc")) => 99L
    Some(String("observable")) => 102L
    _ => fail("unknown observation mode")
  }
  let wm = sizes(config, "wm_hidden", [2048L, 2048L, 2048L])
  let pi = sizes(config, "pi_hidden", [2048L, 1024L, 512L, 256L])
  let critic = sizes(config, "critic_hidden", [256L, 128L])
  let goal_dim = mul(goals, 73L)
  let params = plus(
    plus(mlp_params(133L, wm, 70L, true), mlp_params(goal_dim, pi, 32L, false)),
    plus(
      mlp_params(32L + mul(obs, hist), pi, 29L, false),
      mlp_params(184L + goal_dim, critic, 1L, false),
    ),
  )
  let reference = mul(size.resampled_frames, stride)
  // Replay includes done/terminated/truncated as three single-byte flags.
  let replay_stride = 2L * 71L * 4L +
    2L * 29L * 4L +
    33L * 4L +
    4L +
    8L +
    4L +
    3L
  let scene = 24L * GIB
  let components : Map[String, Int64] = {
    "reference_resident_envelope": reference,
    "replay_plus_checkpoint_copies": mul(mul(steps, n), 3L * replay_stride),
    "parameters_gradients_adam_and_allocator": plus(
      mul(params, 16L),
      536870912L,
    ),
    "history_and_live_environment": plus(
      mul(mul(n, hist), obs * 4L),
      mul(n, 1048576L),
    ),
    "actor_bptt_envelope": mul(mul(horizon, pi_batch), 262144L),
    "world_model_bptt_envelope": mul(mul(window, wm_batch), 131072L),
    "newton_warp_scene_reserve": scene,
  }
  let mut steady = 0L
  for _, amount in components {
    steady = plus(steady, amount)
  }
  let clip = mul(768L, size.largest_source_clip)
  let extra = if reference_storage == "eager" {
    plus(mul(448L, size.resampled_frames), clip)
  } else {
    GIB.max(clip)
  }
  components["reference_construction_extra"] = extra
  let peak = steady.max(plus(plus(reference, extra), scene))
  {
    motion: size,
    reference_storage,
    free_bytes: free,
    budget_bytes: (free.to_double() * 0.65).to_int64(),
    peak_bytes: peak,
    components,
  }
}

///|
fn enforce(config : Map[String, Json], result : MemoryEstimate) -> Unit raise {
  let n = dimension(config, "num_envs", 0L)
  let pi = dimension(config, "pi_batch", 4096L)
  if result.reference_storage == "mmap" {
    let required = n.max(mul(dimension(config, "horizon", 32L) + 1L, pi))
    let cap = dimension(config, "max_reference_gather_frames", 131072L)
    guard cap >= required else {
      fail(
        "max_reference_gather_frames=\{cap} is below required batch \{required}",
      )
    }
  }
  guard n <= 512L && pi <= 512L && dimension(config, "wm_batch", 2048L) <= 512L else {
    fail(
      "unmeasured >512 environment/actor/model batch scale is disabled; stage at <=512 first; estimate=" +
      result.as_dict().stringify(),
    )
  }
  guard result.peak_bytes <= result.budget_bytes else {
    fail("memory planning budget exceeded: " + result.as_dict().stringify())
  }
}

///|
pub async fn check_training_memory(
  config : Map[String, Json],
  motion_dir : String,
  device_free_bytes~ : Int64?,
  host_free_bytes? : Int64,
  manifest_path? : String,
  reference_storage~ : String = "eager",
) -> MemoryEstimate {
  guard device_free_bytes is Some(device) else {
    fail("CUDA free-memory query is required for safe training")
  }
  let host = match host_free_bytes {
    Some(value) => value
    None => {
      guard host_available_memory_bytes() is Some(n) else {
        fail("host available-memory query is required for safe training")
      }
      n
    }
  }
  let size = motion_size(motion_dir, manifest_path?)
  let result = estimate_training_memory(
    config,
    size,
    device_free_bytes=device,
    host_free_bytes=host,
    reference_storage~,
  )
  enforce(config, result)
  result
}
