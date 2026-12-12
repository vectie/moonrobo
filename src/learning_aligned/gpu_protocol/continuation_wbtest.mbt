///|
fn assert_same_host(
  left : ProtocolContinuation,
  right : ProtocolContinuation,
) -> Unit raise {
  assert_eq(left.rng, right.rng)
  assert_eq(left.bin_completed, right.bin_completed)
  assert_eq(
    left.bin_returns.map(Double::reinterpret_as_int64),
    right.bin_returns.map(Double::reinterpret_as_int64),
  )
  assert_eq(
    left.bin_average.map(Double::reinterpret_as_int64),
    right.bin_average.map(Double::reinterpret_as_int64),
  )
  assert_eq(left.worlds.length(), right.worlds.length())
  for i, world in left.worlds {
    let expected = right.worlds[i]
    assert_eq(
      (world.frame, world.episode_step, world.start_bin),
      (expected.frame, expected.episode_step, expected.start_bin),
    )
    assert_eq(
      world.previous.map(Double::reinterpret_as_int64),
      expected.previous.map(Double::reinterpret_as_int64),
    )
    assert_eq(
      world.xi.map(Double::reinterpret_as_int64),
      expected.xi.map(Double::reinterpret_as_int64),
    )
    assert_eq(
      world.episode_return.reinterpret_as_int64(),
      expected.episode_return.reinterpret_as_int64(),
    )
    assert_eq(
      world.discounted.reinterpret_as_int64(),
      expected.discounted.reinterpret_as_int64(),
    )
  }
}

///|
async test "paired host continuation preserves the next transition and reset" {
  @async.with_task_group() <| group => {
    let root = @fs.tmpdir(prefix="moonrobo-host-continuation-")
    group.add_defer(() => @fs.rmdir(root, recursive=true))
    let config = contract_config(
      context_resampling="episode",
      max_episode_steps=2,
    )
    let source = ContractDevice::new()
    let uninterrupted = contract_env(source, config~)
    uninterrupted.reset(frames=[0, 0])
    let actions = Array::makei(2, i => {
      Array::make(29, (i + 1).to_double() / 8.0)
    })
    actions[0][0] = -0.0
    let first = uninterrupted.step(actions)
    assert_eq(first.done, [false, false])
    let saved = uninterrupted.capture_continuation()
    // Use the serialized representation; retain the separately owned state as
    // a fixture for exactly the device half of a paired checkpoint.
    let staged = saved.write_local(root)
    let metadata : ProtocolContinuationFile = @json.from_json(
      @json.parse(Json(staged).stringify()),
    )
    assert_eq(staged.worlds_value.sha256, "")
    let target = ContractDevice::new()
    let restored = contract_env(target, config~)
    for i, state in source.states {
      target.states[i] = clone_contract_state(state)
      target.mu[i] = source.mu[i]
      target.com[i] = source.com[i].copy()
    }
    let resets = target.resets.length()
    let contexts = target.contexts.length()
    let reads = target.reads.length()
    restored.restore_continuation(
      restored.read_local_continuation(root, metadata),
    )
    assert_eq(target.resets.length(), resets)
    assert_eq(target.contexts.length(), contexts)
    assert_eq(target.reads.length(), reads)
    assert_true(target.steps.is_empty())
    assert_same_host(restored.capture_continuation(), saved)
    assert_eq(
      restored.capture_continuation().worlds[0].previous[0].reinterpret_as_int64(),
      (-0.0).reinterpret_as_int64(),
    )
    let next = Array::make(2, Array::make(29, -0.25))
    let expected = uninterrupted.step(next)
    let actual = restored.step(next)
    assert_eq(actual.done, expected.done)
    assert_eq(actual.timeout, expected.timeout)
    assert_eq(actual.active, expected.active)
    assert_eq(actual.reset_ids, [0, 1])
    assert_eq(actual.reset_ids, expected.reset_ids)
    assert_eq(target.targets, source.targets)
    for i, observed in actual.transitions {
      let reference = expected.transitions[i]
      assert_eq(observed.frame, reference.frame)
      assert_eq(observed.ep_step, reference.ep_step)
      assert_eq(observed.s, reference.s)
      assert_eq(observed.s1, reference.s1)
      assert_eq(observed.r, reference.r)
      assert_eq(observed.a_prev, reference.a_prev)
      assert_eq(observed.xi, reference.xi)
      assert_eq(observed.terminated, reference.terminated)
      assert_eq(observed.truncated, reference.truncated)
    }
    assert_same_host(
      restored.capture_continuation(),
      uninterrupted.capture_continuation(),
    )
    assert_eq(
      target.states.map(@aligned.flatten_state),
      source.states.map(@aligned.flatten_state),
    )
    assert_eq(target.mu, source.mu)
    assert_eq(target.com, source.com)
    let before = restored.capture_continuation()
    let wrong = { ..metadata, worlds_value: metadata.sampler_value, }
    try restored.read_local_continuation(root, wrong) catch {
      _ => ()
    } noraise {
      _ => fail("accepted a sampler sidecar as world state")
    }
    assert_same_host(restored.capture_continuation(), before)
  }
}

///|
test "host continuation rejects invalid worlds before changing the owner" {
  let device = ContractDevice::new()
  let env = contract_env(device, reuse_pre_step_state=true)
  let saved = env.capture_continuation()
  let malformed = {
    ..saved,
    worlds: [saved.worlds[0], { ..saved.worlds[1], frame: -1, }],
  }
  try env.restore_continuation(malformed) catch {
    _ => ()
  } noraise {
    _ => fail("restored an invalid frame")
  }
  assert_same_host(env.capture_continuation(), saved)
  let invalid_sampler = { ..saved, bin_returns: [-1.0e308], }
  try env.restore_continuation(invalid_sampler) catch {
    _ => ()
  } noraise {
    _ => fail("restored unusable sampler probabilities")
  }
  assert_same_host(env.capture_continuation(), saved)
  ignore(env.inspect())
  try env.restore_continuation(saved) catch {
    _ => ()
  } noraise {
    _ => fail("restored over a pending pre-step inspection")
  }
}
