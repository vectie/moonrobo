///|
test "planning preserves eager and mmap component accounting and scale gates" {
  let size : MotionSize = {
    source_frames: 61L,
    resampled_frames: 101L,
    largest_source_clip: 61L,
    clips: 1,
  }
  let cfg : Map[String, Json] = {
    "num_envs": 16,
    "wm_batch": 32,
    "pi_batch": 32,
  }
  let host = 128L * GIB
  let device = 96L * GIB
  let estimate = estimate_training_memory(
    cfg,
    size,
    device_free_bytes=device,
    host_free_bytes=host,
  )
  assert_eq(estimate.free_bytes, device)
  assert_eq(estimate.components["reference_resident_envelope"], 1356L * 101L)
  assert_eq(
    estimate.components["replay_plus_checkpoint_copies"],
    951L * 3L * 1000L * 16L,
  )
  enforce(cfg, estimate)
  let mapped = estimate_training_memory(
    cfg,
    size,
    device_free_bytes=device,
    host_free_bytes=host,
    reference_storage="mmap",
  )
  assert_eq(mapped.components["reference_resident_envelope"], 348L * 101L)
  assert_eq(mapped.components["reference_construction_extra"], GIB)
  enforce(cfg, mapped)
  cfg["max_reference_gather_frames"] = Json(1055)
  assert_true((Ok(enforce(cfg, mapped)) catch { e => Err(e) }) is Err(_))
  cfg["num_envs"] = Json(513)
  assert_true((Ok(enforce(cfg, estimate)) catch { e => Err(e) }) is Err(_))
  assert_true(
    (Ok(
      estimate_training_memory(
        cfg,
        size,
        device_free_bytes=0L,
        host_free_bytes=host,
      ),
    ) catch {
      e => Err(e)
    })
    is Err(_),
  )
  assert_true((Ok(mul(9007199254740991L, 2L)) catch { e => Err(e) }) is Err(_))
  assert_eq(available_kb("MemAvailable:    42 kB\n"), Some(43008L))
}

///|
async test "memory preflight counts actual rows and honors train split and FPS" {
  @async.with_task_group() <| group => {
    let dir = @fs.tmpdir(prefix="moonrobo-plan-")
    group.add_defer(() => @fs.rmdir(dir, recursive=true))
    @fs.write_file(dir + "/clip.csv", "a\nb\nc", create_mode=CreateNew)
    @fs.write_file(dir + "/extra.csv", "a\nb\n", create_mode=CreateNew)
    let plain = motion_size(dir)
    assert_eq(plain.source_frames, 5L)
    assert_eq(plain.clips, 2)
    let catalog : Json = {
      "format": "moonrobo.aligned-motion-catalog.v1",
      "source_fps": 25,
      "splits": { "train": ["one"] },
      "clips": [{ "id": "one", "path": "clip.csv", "frames": 90000 }],
    }
    let manifest = dir + "/catalog.json"
    @fs.write_file(manifest, catalog.stringify(), create_mode=CreateNew)
    let split = motion_size(dir, manifest_path=manifest)
    assert_eq(split.source_frames, 3L)
    assert_eq(split.resampled_frames, 5L)
    let cfg : Map[String, Json] = {
      "num_envs": 16,
      "wm_batch": 32,
      "pi_batch": 32,
    }
    ignore(
      check_training_memory(
        cfg,
        dir,
        device_free_bytes=Some(96L * GIB),
        host_free_bytes=96L * GIB,
      ),
    )
    assert_true(
      (Ok(
        check_training_memory(
          cfg,
          dir,
          device_free_bytes=Some(16L * GIB),
          host_free_bytes=96L * GIB,
        ),
      ) catch {
        e => Err(e)
      })
      is Err(_),
    )
  }
}
