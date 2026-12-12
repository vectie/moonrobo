///|
/// Trusted-local journal descriptor. Floating-point state travels in f64le
/// sidecars, not JSON numbers (which need not preserve signed zero).
#derive(ToJson, FromJson)
pub struct ProtocolContinuationFile {
  priv format : String
  priv backend : String
  priv config : ProtocolConfig
  priv motion_identity : Json
  priv worlds_index : @checkpoint_stream.BlobDescriptor
  priv worlds_value : @checkpoint_stream.BlobDescriptor
  priv sampler_index : @checkpoint_stream.BlobDescriptor
  priv sampler_value : @checkpoint_stream.BlobDescriptor
  priv rng : UInt32
}

///|
let continuation_world_index = "gpu-host.worlds.i32le"

///|
let continuation_world_value = "gpu-host.worlds.f64le"

///|
let continuation_sampler_index = "gpu-host.sampler.i32le"

///|
let continuation_sampler_value = "gpu-host.sampler.f64le"

///|
/// Stages an already captured record into a fresh, private collector journal.
/// The caller publishes the descriptor together with the paired solver state.
pub async fn ProtocolContinuation::write_local(
  self : ProtocolContinuation,
  directory : String,
) -> ProtocolContinuationFile {
  let n = self.worlds.length()
  let bins = self.bin_completed.length()
  let worlds_index = @checkpoint_stream.write_i32le(
    directory,
    continuation_world_index,
    [n, 3],
    (offset, len) => {
      Array::makei(len, i => {
        let j = offset.to_int() + i
        let world = self.worlds[j / 3]
        match j % 3 {
          0 => world.frame
          1 => world.episode_step
          _ => world.start_bin
        }
      })
    },
    local_only=true,
  )
  let worlds_value = @checkpoint_stream.write_f64le(
    directory,
    continuation_world_value,
    [n, 64],
    (offset, len) => {
      Array::makei(len, i => {
        let j = offset.to_int() + i
        let world = self.worlds[j / 64]
        match j % 64 {
          62 => world.episode_return
          63 => world.discounted
          k if k < 29 => world.previous[k]
          k => world.xi[k - 29]
        }
      })
    },
    local_only=true,
  )
  let sampler_index = @checkpoint_stream.write_i32le(
    directory,
    continuation_sampler_index,
    [bins],
    (offset, len) => {
      Array::makei(len, i => self.bin_completed[offset.to_int() + i])
    },
    local_only=true,
  )
  let sampler_value = @checkpoint_stream.write_f64le(
    directory,
    continuation_sampler_value,
    [bins, 2],
    (offset, len) => {
      Array::makei(len, i => {
        let j = offset.to_int() + i
        if j % 2 == 0 {
          self.bin_returns[j / 2]
        } else {
          self.bin_average[j / 2]
        }
      })
    },
    local_only=true,
  )
  {
    format: self.format,
    backend: self.backend,
    config: self.config,
    motion_identity: self.motion_identity,
    worlds_index,
    worlds_value,
    sampler_index,
    sampler_value,
    rng: self.rng,
  }
}

///|
async fn read_continuation_f64(
  directory : String,
  blob : @checkpoint_stream.BlobDescriptor,
  count : Int32,
) -> Array[Double] {
  let values = Array::make(count, 0.0)
  @checkpoint_stream.read_f64le(
    directory,
    blob,
    (offset, chunk) => {
      for i, value in chunk {
        values[offset.to_int() + i] = value
      }
    },
    local_only=true,
  )
  values
}

///|
/// Validates the trusted-local descriptor and stages the host state without
/// mutating host counters or touching the simulator.
pub async fn TrackingProtocol::read_local_continuation(
  self : TrackingProtocol,
  directory : String,
  saved : ProtocolContinuationFile,
) -> ProtocolContinuation {
  self.require_continuation_boundary()
  let n = self.adapter.num_envs
  let bins = self.motion.bins.length()
  guard saved.format == "moonrobo.aligned.gpu-host-continuation.v1" &&
    saved.backend == self.adapter.backend &&
    Json(saved.config) == Json(self.config) &&
    saved.motion_identity == self.motion_identity() &&
    saved.rng != 0U &&
    n <= 2147483647 / 64 &&
    bins <= 2147483647 / 2 else {
    fail("GPU host continuation descriptor differs")
  }
  @aligned.checkpoint_blob(
    saved.worlds_index,
    continuation_world_index,
    "i32le",
    [n, 3],
    local_only=true,
  )
  @aligned.checkpoint_blob(
    saved.worlds_value,
    continuation_world_value,
    "f64le",
    [n, 64],
    local_only=true,
  )
  @aligned.checkpoint_blob(
    saved.sampler_index,
    continuation_sampler_index,
    "i32le",
    [bins],
    local_only=true,
  )
  @aligned.checkpoint_blob(
    saved.sampler_value,
    continuation_sampler_value,
    "f64le",
    [bins, 2],
    local_only=true,
  )
  let indexes = @aligned.checkpoint_read_i32(
    directory,
    saved.worlds_index,
    n * 3,
    local_only=true,
  )
  let values = read_continuation_f64(directory, saved.worlds_value, n * 64)
  let bin_completed = @aligned.checkpoint_read_i32(
    directory,
    saved.sampler_index,
    bins,
    local_only=true,
  )
  let bin_values = read_continuation_f64(
    directory,
    saved.sampler_value,
    bins * 2,
  )
  let worlds = Array::makei(n, i => {
    let base = i * 64
    {
      frame: indexes[i * 3],
      episode_step: indexes[i * 3 + 1],
      start_bin: indexes[i * 3 + 2],
      previous: values[base:base + 29].to_owned(),
      xi: values[base + 29:base + 62].to_owned(),
      episode_return: values[base + 62],
      discounted: values[base + 63],
    }
  })
  let prepared : ProtocolContinuation = {
    format: saved.format,
    backend: saved.backend,
    config: saved.config,
    motion_identity: saved.motion_identity,
    worlds,
    bin_returns: Array::makei(bins, i => bin_values[2 * i]),
    bin_average: Array::makei(bins, i => bin_values[2 * i + 1]),
    bin_completed,
    rng: saved.rng,
  }
  self.validate_continuation(prepared)
  prepared
}
