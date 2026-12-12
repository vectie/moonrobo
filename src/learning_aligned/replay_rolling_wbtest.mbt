///|
async test "rolling replay writes only delta rows and cold restores after wrap" {
  @async.with_task_group() <| group => {
    let root = @fs.tmpdir(prefix="moonrobo-rolling-replay-")
    group.add_defer(() => @fs.rmdir(root, recursive=true))
    let source = ReplayBuffer::new(40, 2)
    for i in 0..<45 {
      source.add([stream_transition(i), stream_transition(i + 100)])
    }
    let anchor = source.write_rolling_checkpoint(root, "anchor")
    assert_eq(anchor.next_row, 45L)
    assert_eq(anchor.segments.map(segment => segment.first), [5L, 21L, 37L])
    for i in 45..<47 {
      source.add([stream_transition(i), stream_transition(i + 100)])
    }
    let delta = source.write_rolling_checkpoint(root, "delta", previous=anchor)
    assert_eq(delta.segments.map(segment => segment.first), [5L, 21L, 37L, 45L])
    assert_eq(delta.first(), 7L)
    assert_eq(delta.segments[3].payload.rows, 2)
    let new_bytes = delta.segments[3].payload
      .blobs()
      .fold(init=0L, (n, blob) => n + blob.byte_length)
    assert_eq(new_bytes, 7528L)
    let checkpoint : RollingReplayCheckpoint = @json.from_json(
      @json.parse(Json(delta).stringify()),
    )
    let target = ReplayBuffer::new(40, 2)
    target.add([stream_transition(999), stream_transition(999)])
    let before = Json(target.snapshot())
    let staged = target.prepare_rolling_checkpoint(root, checkpoint, _ => ())
    assert_eq(Json(target.snapshot()), before)
    target.commit_checkpoint_v2(staged)
    assert_eq(target.next_row, 47L)
    assert_eq(target.snapshot()[0][0].frame, 7)
    let source_dump = root + "/source"
    let target_dump = root + "/target"
    @fs.mkdir(source_dump)
    @fs.mkdir(target_dump)
    let full = source.write_checkpoint_v2(source_dump, local_only=true)
    ignore(target.write_checkpoint_v2(target_dump, local_only=true))
    for blob in full.blobs() {
      assert_eq(
        @fs.read_file(source_dump + "/" + blob.file).binary(),
        @fs.read_file(target_dump + "/" + blob.file).binary(),
      )
    }
    let source_draw = @numeric.Rng::new(11U)
    let restored_draw = @numeric.Rng::new(11U)
    let world_inputs = source.sample_windows(20, 8, n => {
      (source_draw.uniform() * n.to_double()).to_int()
    })
    let restored_inputs = target.sample_windows(20, 8, n => {
      (restored_draw.uniform() * n.to_double()).to_int()
    })
    for i, window in world_inputs {
      assert_eq(window.mask, restored_inputs[i].mask)
      assert_eq(Json(window.transitions), Json(restored_inputs[i].transitions))
    }
    for i in 47..<68 {
      target.add([stream_transition(i), stream_transition(i + 100)])
    }
    let second = target.write_rolling_checkpoint(
      root,
      "second",
      previous=checkpoint,
    )
    assert_eq(second.first(), 28L)
    assert_eq(second.segments.map(segment => segment.first), [
      21L, 37L, 45L, 47L, 63L,
    ])
    assert_eq(anchor.expired_segment_names(second), [anchor.segments[0].name])
    // A future active manifest can drop an expired segment without removing
    // data needed by the previous durable window.
    assert_true(@fs.exists(root + "/" + anchor.segments[0].name))
    let idle = target.write_rolling_checkpoint(root, "idle", previous=second)
    assert_eq(Json(idle), Json(second))
    let stable = Json(target.snapshot())
    let latest = second.segments[4]
    let flags = @fs.open(
      root + "/" + latest.name + "/" + latest.payload.flags.file,
      mode=ReadWrite,
    )
    flags.write_at(b"\xfe", position=0L)
    flags.close()
    try target.prepare_rolling_checkpoint(root, second, _ => ()) catch {
      _ => ()
    } noraise {
      _ => fail("corrupt referenced segment was accepted")
    }
    assert_eq(Json(target.snapshot()), stable)
    let retained = target.prepare_rolling_checkpoint(root, checkpoint, _ => ())
    assert_eq(retained.snapshot()[0][0].frame, 7)
  }
}

///|
async test "a 4096-world replay delta writes exactly one vectorized row" {
  @async.with_task_group() <| group => {
    let root = @fs.tmpdir(prefix="moonrobo-rolling-paper-width-")
    group.add_defer(() => @fs.rmdir(root, recursive=true))
    let source = ReplayBuffer::new(2, 4096)
    source.add(Array::make(4096, stream_transition(1)))
    source.add(Array::make(4096, stream_transition(2)))
    let anchor = source.write_rolling_checkpoint(root, "anchor")
    source.add(Array::make(4096, stream_transition(3)))
    let next = source.write_rolling_checkpoint(root, "next", previous=anchor)
    assert_eq(next.segments.length(), 2)
    assert_eq(next.segments[1].payload.rows, 1)
    let added = next.segments[1]
    let mut bytes = 0L
    for blob in added.payload.blobs() {
      let file = @fs.open(
        root + "/" + added.name + "/" + blob.file,
        mode=ReadOnly,
      )
      let actual = file.size()
      file.close()
      assert_eq(actual, blob.byte_length)
      bytes += actual
    }
    assert_eq(bytes, 7708672L)
    let restored = source.prepare_rolling_checkpoint(root, next, tr => {
      assert_true(tr.frame == 2 || tr.frame == 3)
    })
    assert_eq(restored.next_row, 3L)
    assert_eq(restored.index(restored.record(0, 4095), 0), 2)
    assert_eq(restored.index(restored.record(1, 4095), 0), 3)
  }
}
