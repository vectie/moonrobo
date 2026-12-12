///|
#derive(ToJson, FromJson)
pub(all) struct ReplayCheckpointV2 {
  format : String
  capacity : Int32
  num_envs : Int32
  rows : Int32
  values : @checkpoint_stream.BlobDescriptor
  indices : @checkpoint_stream.BlobDescriptor
  flags : @checkpoint_stream.BlobDescriptor
}

///|
pub fn ReplayCheckpointV2::blobs(
  self : ReplayCheckpointV2,
) -> Array[@checkpoint_stream.BlobDescriptor] {
  [self.values, self.indices, self.flags]
}

///|
pub fn ReplayCheckpointV2::validate(
  self : ReplayCheckpointV2,
  capacity : Int32,
  num_envs : Int32,
  local_only~ : Bool = false,
) -> Unit raise {
  guard self.format == replay_checkpoint_format(local_only) &&
    self.capacity == capacity &&
    self.num_envs == num_envs &&
    capacity > 0 &&
    num_envs > 0 &&
    self.rows >= 0 &&
    self.rows <= capacity &&
    self.rows.to_int64() * num_envs.to_int64() <= 2147483647L / 234L else {
    fail("invalid replay stream dimensions")
  }
  checkpoint_blob(
    self.values,
    "replay.values.f64le",
    "f64le",
    [self.rows, num_envs, 234],
    local_only~,
  )
  checkpoint_blob(
    self.indices,
    "replay.indices.i32le",
    "i32le",
    [self.rows, num_envs, 2],
    local_only~,
  )
  checkpoint_blob(
    self.flags,
    "replay.flags.u8",
    "u8",
    [self.rows, num_envs, 2],
    local_only~,
  )
}

///|
fn ReplayBuffer::chronological_record(
  self : ReplayBuffer,
  record : Int32,
) -> Int32 {
  self.record(record / self.num_envs, record % self.num_envs)
}

///|
/// Training is paused by the caller. Read existing rows in chronological order
/// without snapshotting or cloning the complete replay. Float64 bits are kept.
pub async fn ReplayBuffer::write_checkpoint_v2(
  self : ReplayBuffer,
  directory : String,
  local_only~ : Bool = false,
) -> ReplayCheckpointV2 {
  self.write_checkpoint_rows(directory, 0, self.size(), local_only~)
}

///|
async fn ReplayBuffer::write_checkpoint_rows(
  self : ReplayBuffer,
  directory : String,
  age : Int32,
  rows : Int32,
  local_only~ : Bool,
) -> ReplayCheckpointV2 {
  guard !self.moved else { fail("prepared replay was consumed") }
  guard age >= 0 && rows >= 0 && age <= self.rows && rows <= self.rows - age else {
    fail("replay checkpoint range exceeds retained rows")
  }
  let first = age * self.num_envs
  let values = @checkpoint_stream.write_f64le(
    directory,
    "replay.values.f64le",
    [rows, self.num_envs, 234],
    (offset, count) => {
      Array::makei(count, i => {
        let flat = offset.to_int() + i
        let record = flat / 234
        self.value(self.chronological_record(first + record), flat % 234)
      })
    },
    local_only~,
  )
  let indices = @checkpoint_stream.write_i32le(
    directory,
    "replay.indices.i32le",
    [rows, self.num_envs, 2],
    (offset, count) => {
      Array::makei(count, i => {
        let flat = offset.to_int() + i
        let record = flat / 2
        self.index(self.chronological_record(first + record), flat % 2)
      })
    },
    local_only~,
  )
  let flags = @checkpoint_stream.write_u8(
    directory,
    "replay.flags.u8",
    [rows, self.num_envs, 2],
    (offset, count) => {
      Array::makei(count, i => {
        let flat = offset.to_int() + i
        let record = flat / 2
        self.flag(self.chronological_record(first + record), flat % 2)
      })
    },
    local_only~,
  )
  {
    format: replay_checkpoint_format(local_only),
    capacity: self.capacity,
    num_envs: self.num_envs,
    rows,
    values,
    indices,
    flags,
  }
}

///|
/// Decode into an isolated replay. The original buffer is untouched on any
/// metadata, hash, finite-value, episode or reference validation failure.
pub async fn ReplayBuffer::prepare_checkpoint_v2(
  self : ReplayBuffer,
  directory : String,
  saved : ReplayCheckpointV2,
  validate : (Transition) -> Unit raise,
  local_only~ : Bool = false,
) -> ReplayBuffer {
  guard !self.moved else { fail("prepared replay was consumed") }
  saved.validate(self.capacity, self.num_envs, local_only~)
  // Reject absent/corrupt payloads before reserving a full isolated replay.
  // Each reader still verifies its own second pass against in-place changes.
  if !local_only {
    for blob in saved.blobs() {
      @checkpoint_stream.verify_blob(directory, blob)
    }
  }
  let records = saved.rows * self.num_envs
  let staged = ReplayBuffer::new(self.capacity, self.num_envs)
  staged.ensure_records(records)
  staged.read_checkpoint_rows(directory, saved, 0, 0, local_only~)
  staged.finish_checkpoint_rows(saved.rows, saved.rows.to_int64(), validate)
  staged
}

///|
// Into newly allocated isolated slabs only. The retained suffix of a segment
// may start partway through its first codec chunk.
async fn ReplayBuffer::read_checkpoint_rows(
  staged : ReplayBuffer,
  directory : String,
  saved : ReplayCheckpointV2,
  skip_rows : Int32,
  destination_row : Int32,
  local_only~ : Bool,
) -> Unit {
  let skip = skip_rows * staged.num_envs
  let start = destination_row * staged.num_envs
  // Sidecar consumers write only these isolated primitive slabs. Each reader
  // completes its second SHA pass before any business validation or live commit.
  @checkpoint_stream.read_i32le(
    directory,
    saved.indices,
    (offset, values) => {
      for i, value in values {
        let flat = offset.to_int() + i
        let source = flat / 2
        if source >= skip {
          let record = start + source - skip
          staged.slabs[record / replay_slab_records].indices[record %
          replay_slab_records *
          2 +
          flat % 2] = value
        }
      }
    },
    local_only~,
  )
  @checkpoint_stream.read_u8(
    directory,
    saved.flags,
    (offset, values) => {
      for i, value in values {
        let flat = offset.to_int() + i
        let source = flat / 2
        if source >= skip {
          guard value == b'\x00' || value == b'\x01' else {
            fail("invalid replay terminal flags")
          }
          let record = start + source - skip
          staged.slabs[record / replay_slab_records].flags[record %
          replay_slab_records *
          2 +
          flat % 2] = value
        }
      }
    },
    local_only~,
  )
  @checkpoint_stream.read_f64le(
    directory,
    saved.values,
    (offset, values) => {
      for i, value in values {
        let flat = offset.to_int() + i
        let source = flat / 234
        if source >= skip {
          guard @numeric.finite(value) else { fail("nonfinite replay value") }
          let record = start + source - skip
          staged.slabs[record / replay_slab_records].values[record %
          replay_slab_records *
          234 +
          flat % 234] = value
        }
      }
    },
    local_only~,
  )
}

///|
fn ReplayBuffer::finish_checkpoint_rows(
  staged : ReplayBuffer,
  rows : Int32,
  next_row : Int64,
  validate : (Transition) -> Unit raise,
) -> Unit raise {
  for record in 0..<(rows * staged.num_envs) {
    // At most one compatibility Transition is materialized for the callback.
    validate(staged.transition(record))
  }
  staged.rows = rows
  staged.ptr = rows % staged.capacity
  staged.next_row = next_row
}

///|
/// Move verified slabs once. The consumed staging buffer cannot mutate or
/// republish the installed live storage; no second numeric replay is copied.
pub fn ReplayBuffer::commit_checkpoint_v2(
  self : ReplayBuffer,
  staged : ReplayBuffer,
) -> Unit raise {
  guard !physical_equal(self, staged) &&
    !self.moved &&
    !staged.moved &&
    self.capacity == staged.capacity &&
    self.num_envs == staged.num_envs else {
    fail("incompatible prepared replay")
  }
  self.slabs = staged.slabs
  self.rows = staged.rows
  self.ptr = staged.ptr
  self.next_row = staged.next_row
  staged.slabs = []
  staged.rows = 0
  staged.ptr = 0
  staged.next_row = 0L
  staged.moved = true
}

///|
fn replay_checkpoint_format(local_only : Bool) -> String {
  if local_only {
    "moonrobo.local-replay-stream.v1"
  } else {
    "moonrobo.replay-stream.v2"
  }
}
