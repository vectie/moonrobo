///|
// Bound the expiring prefix of the oldest segment, even after a full anchor.
let replay_segment_rows : Int32 = 16

///|
#derive(ToJson, FromJson)
priv struct ReplaySegment {
  name : String
  first : Int64
  payload : ReplayCheckpointV2
}

///|
/// Exact trusted-local replay window. This is a list of immutable segments,
/// not a chain of predecessor checkpoint manifests.
#derive(ToJson, FromJson)
pub struct RollingReplayCheckpoint {
  priv format : String
  priv store : String
  priv capacity : Int32
  priv num_envs : Int32
  priv next_row : Int64
  priv segments : Array[ReplaySegment]
}

///|
fn replay_attempt_label(value : String) -> Bool {
  value.length() > 0 &&
  value.length() <= 64 &&
  value
  .iter()
  .all(c => (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || c == '-')
}

///|
fn ReplaySegment::end(self : ReplaySegment) -> Int64 {
  self.first + self.payload.rows.to_int64()
}

///|
fn RollingReplayCheckpoint::first(self : RollingReplayCheckpoint) -> Int64 {
  (self.next_row - self.capacity.to_int64()).max(0L)
}

///|
/// Candidate directories that can no longer intersect the retained window.
/// This never removes files. The external journal owner decides which manifests
/// remain recoverable and must keep their referenced segments alive.
pub fn RollingReplayCheckpoint::expired_segment_names(
  self : RollingReplayCheckpoint,
  retained : RollingReplayCheckpoint,
  store? : String,
) -> Array[String] raise {
  guard store is None || store == Some(self.store) else {
    fail("replay retirement belongs to a different store")
  }
  self.validate(retained.store, retained.capacity, retained.num_envs)
  retained.validate(self.store, self.capacity, self.num_envs)
  guard self.next_row <= retained.next_row else {
    fail("cannot retire segments against an older replay window")
  }
  let oldest = retained.first()
  [
    for segment in self.segments if segment.end() <= oldest => segment.name
  ]
}

///|
fn RollingReplayCheckpoint::validate(
  self : RollingReplayCheckpoint,
  store : String,
  capacity : Int32,
  num_envs : Int32,
) -> Unit raise {
  guard self.format == "moonrobo.local-rolling-replay.v1" &&
    self.store == store &&
    self.capacity == capacity &&
    self.num_envs == num_envs &&
    capacity > 0 &&
    num_envs > 0 &&
    self.next_row >= 0L &&
    self.segments.length() <= capacity else {
    fail("rolling replay geometry or owner differs")
  }
  let oldest = self.first()
  let mut covered = oldest
  for i, segment in self.segments {
    guard segment.name.has_prefix("rows-") &&
      segment.name.length() <= 116 &&
      segment.name
      .iter()
      .all(c => (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || c == '-') &&
      segment.name.has_suffix("-\{segment.first}") &&
      segment.payload.rows > 0 &&
      segment.payload.rows <= replay_segment_rows &&
      segment.first >= 0L &&
      segment.first <= self.next_row &&
      segment.payload.rows.to_int64() <= self.next_row - segment.first &&
      (if i == 0 { segment.first <= oldest } else { segment.first == covered }) &&
      segment.end() > covered else {
      fail(
        "rolling replay segment has a gap, overlap, unsafe name, or bad extent",
      )
    }
    segment.payload.validate(capacity, num_envs, local_only=true)
    covered = segment.end()
  }
  guard covered == self.next_row else {
    fail("rolling replay does not cover the current window")
  }
}

///|
async fn replay_sync_directory(path : String) -> Unit {
  let dir = @fs.open(path, mode=ReadOnly)
  defer dir.close()
  dir.sync()
}

///|
/// Write only rows added since the caller's last published checkpoint in this
/// store. The caller owns the paused replay and retains the returned manifest
/// only after its complete generation is durable. A fresh attempt label leaves
/// failed writes unreferenced rather than reusing or overwriting their bytes.
pub async fn ReplayBuffer::write_rolling_checkpoint(
  self : ReplayBuffer,
  directory : String,
  attempt : String,
  previous? : RollingReplayCheckpoint,
) -> RollingReplayCheckpoint {
  guard !self.moved &&
    replay_attempt_label(attempt) &&
    directory.has_prefix("/") else {
    fail("rolling replay requires an absolute store and fresh attempt label")
  }
  let end = self.next_row
  let oldest = end - self.rows.to_int64()
  let store = @fs.realpath(directory)
  guard @fs.kind(store, follow_symlink=false) is Directory else {
    fail("rolling replay store is not a directory")
  }
  let segments = []
  let mut start = oldest
  if previous is Some(parent) {
    parent.validate(store, self.capacity, self.num_envs)
    guard parent.next_row <= end && parent.first() <= oldest else {
      fail("rolling replay cursor precedes its parent")
    }
    for segment in parent.segments {
      if segment.end() > oldest {
        segments.push(segment)
      }
    }
    start = parent.next_row.max(oldest)
  }
  for cursor = start; cursor < end; {
    guard self.next_row == end && !self.moved else {
      fail("rolling replay changed during checkpoint")
    }
    let rows = (end - cursor).min(replay_segment_rows.to_int64()).to_int()
    let name = "rows-\{attempt}-\{cursor}"
    let path = store + "/" + name
    @fs.mkdir(path, permission=0o700)
    let payload = self.write_checkpoint_rows(
      path,
      (cursor - oldest).to_int(),
      rows,
      local_only=true,
    )
    replay_sync_directory(path)
    segments.push({ name, first: cursor, payload, })
    continue cursor + rows.to_int64()
  }
  if start < end {
    replay_sync_directory(store)
  }
  guard self.next_row == end && !self.moved else {
    fail("rolling replay changed during checkpoint")
  }
  let saved : RollingReplayCheckpoint = {
    format: "moonrobo.local-rolling-replay.v1",
    store,
    next_row: end,
    capacity: self.capacity,
    num_envs: self.num_envs,
    segments,
  }
  saved.validate(store, self.capacity, self.num_envs)
  saved
}

///|
/// Reads directly into a single isolated replay. Retained records are decoded
/// oldest first, irrespective of the source ring's physical slot assignment.
pub async fn ReplayBuffer::prepare_rolling_checkpoint(
  self : ReplayBuffer,
  directory : String,
  saved : RollingReplayCheckpoint,
  validate : (Transition) -> Unit raise,
) -> ReplayBuffer {
  guard !self.moved && directory.has_prefix("/") else {
    fail("rolling replay restore requires its active owner")
  }
  let store = @fs.realpath(directory)
  saved.validate(store, self.capacity, self.num_envs)
  let oldest = saved.first()
  let rows = (saved.next_row - oldest).to_int()
  let staged = ReplayBuffer::new(self.capacity, self.num_envs)
  staged.ensure_records(rows * self.num_envs)
  for segment in saved.segments {
    let path = store + "/" + segment.name
    guard @fs.kind(path, follow_symlink=false) is Directory else {
      fail("rolling replay segment is not a directory")
    }
    staged.read_checkpoint_rows(
      path,
      segment.payload,
      (oldest - segment.first).max(0L).to_int(),
      (segment.first - oldest).max(0L).to_int(),
      local_only=true,
    )
  }
  staged.finish_checkpoint_rows(rows, saved.next_row, validate)
  staged
}
