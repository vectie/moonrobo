///|
test "LunaGrad collector ELU inference preserves the scalar tape result" {
  let rng = @numeric.Rng::new(34U)
  for dims in [[4, 3], [4, 8, 7, 5, 3]] {
    let network = Network::new(dims, rng)
    for _ in 0..<9 {
      let x = Array::makei(4, _ => rng.normal())
      let tape = @numeric.Tape::new()
      let expected = network.forward(tape, network.bind(tape), tape.vector(x))
      assert_eq(network.predict(x), expected.map(v => v.value))
    }
  }
}

///|
test "LunaGrad parent layout includes all norm vectors and both policy networks" {
  let learner = contract_learner()
  let groups = learner.grad_groups()
  assert_eq(groups[0].layout().length(), 14)
  assert_eq(groups[0].layout()[0], (0, [8, 133]))
  assert_eq(groups[0].layout()[3], (3, [8]))
  assert_eq(groups[1].layout().length(), 12)
  assert_eq(groups[1].layout()[6], (6, [8, 32 + 93 * 3]))
  assert_eq(groups[2].layout().length(), 6)
}

///|
test "LunaGrad native profile rejects other models before collection" {
  let runner = TrainingRunner::new(contract_learner(), 12, 1)
  let options : TrainingOptions = {
    iterations: 1,
    warmup_steps: 10,
    world_only_iterations: 1,
    update_to_data: 0.4,
    learning_rate_decay_iterations: 1000,
    action_noise: 0.1,
  }
  try runner.check_grad_profile(options) catch {
    _ => assert_eq(runner.replay.size(), 0)
  } noraise {
    _ => fail("unexpected model accepted")
  }
}

///|
test "LunaGrad rig keeps fixed links and offsets all non-root bodies" {
  let kin = fixture_kin()
  for i in 0..<29 {
    kin.bodies.push({ ..kin.bodies[0], joint: i, parent: i, name: "j\{i}", })
  }
  kin.bodies.push({ ..kin.bodies[0], parent: 3, name: "fixed", })
  let rig = grad_rig(kin, default_joint_positions())
  guard rig is { "bodies": Array(bodies), "soft_lo": Array(lo), .. } else {
    fail("missing rig")
  }
  assert_eq(bodies.length(), 30)
  assert_true(bodies[29] is { "joint": -1, "axis": Array([]), "parent": 3, .. })
  assert_eq(lo[0], Json(-1.8))
}

///|
async test "LunaGrad transfer writes exact little endian shapes and sampler continuation" {
  let root = @fs.tmpdir(prefix="moonrobo-lunagrad-")
  defer @fs.rmdir(root, recursive=true)
  let base = contract_learner()
  let make = fn() raise {
    let learner = Learner::new(base.kin, base.motion, mode=Smc, seed=5U, config={
      ..base.config,
      hist: 10,
      goal_frames: 10,
      horizon: 32,
    })
    let runner = TrainingRunner::new(learner, 12, 1)
    for i in 0..<8 {
      runner.replay.add([fixture_transition(i, i)])
    }
    runner
  }
  let runner = make()
  let saved = runner.checkpoint(Json::null(), Json::null())
  let copy = make()
  copy.restore(saved, true)
  for (subject, dir) in [(runner, "first"), (copy, "resumed")] {
    let draw = subject.replay.sample_world_fields(
      2,
      8,
      n => subject.learner.rng.index(n),
      max_values=3280L,
    )
    grad_world_draw(root + "/" + dir, draw)
    subject.grad_policy_draw(root + "/" + dir + "/policy", lanes=3)
  }
  assert_eq(runner.learner.rng.state(), copy.learner.rng.state())
  let first = root + "/first/"
  let resumed = root + "/resumed/"
  for
    (name, size) in [
      ("world-s", 2 * 8 * 71),
      ("world-xi", 2 * 8 * 33),
      ("world-mask", 16),
      ("policy/noise-31", 3 * 99),
      ("policy/reference-32-r", 3 * 9),
      ("policy/history", 3 * 10 * 99),
      ("policy/goal-0", 3 * 730),
      ("policy/order-4", 96),
    ] {
    let data = @fs.read_file(first + name + ".f32").binary()
    assert_eq(data.length(), size * 4)
    assert_eq(data, @fs.read_file(resumed + name + ".f32").binary())
  }
  let manifest = grad_json(first + "policy/policy.json")
  guard manifest is { "records": Array(records), "actor_start_step": 0, .. } else {
    fail("unexpected first policy draw")
  }
  assert_eq(records.length(), 272)
  let group = runner.learner.grad_groups()[1]
  group.write_parent(root)
  let weights = @fs.read_file(root + "/policy-0-parameter.f64").binary()
  assert_eq(
    weights.unsafe_read_uint64_le(0).reinterpret_as_double(),
    runner.learner.policy.encoder.parameters[0],
  )
  assert_false(@fs.exists(root + "/policy-0-moment1.f64"))
  runner.learner.opt_policy.first[0] = 1.0
  @fs.mkdir(root + "/invalid")
  try group.write_parent(root + "/invalid") catch {
    _ => ()
  } noraise {
    _ => fail("accepted nonzero step-zero moments")
  }
}

///|
/// Write only a synthetic bank to exercise the transport. No model update
/// is executed by this fixture.
async fn fixture_grad_bank(
  group : GradGroup,
  path : String,
  rate : Double,
  second : Double,
) -> Unit {
  @fs.mkdir(path, recursive=true)
  let size = group.optimizer.first.length()
  let meta : Json = {
    "format": "lunagrad.fp32-banks.v1",
    "step": Json(group.optimizer.steps + group.updates),
    "parameters": Json(group.layout()),
    "parameter_count": Json(size.to_int64()),
    "rng_state": Json(0U),
    "recipe": grad_recipe(group.optimizer, rate),
  }
  @fs.write_file(
    path + "/complete.json",
    meta.stringify(),
    create_mode=CreateNew,
  )
  let data = Array::makei(size * 3, i => {
    if i < size {
      0.5
    } else if i < 2 * size {
      -0.125
    } else {
      second
    }
  })
  @fs.write_file(path + "/state.f32", grad_f32(data), create_mode=CreateNew)
}

///|
async test "LunaGrad reads complete banks, rejects negative second moments and stale steps" {
  let root = @fs.tmpdir(prefix="moonrobo-grad-banks-")
  defer @fs.rmdir(root, recursive=true)
  let learner = contract_learner()
  let group = learner.grad_groups()[1]
  let rate = 0.0002
  fixture_grad_bank(group, root + "/bad", rate, -0.1)
  fixture_grad_bank(group, root + "/good", rate, 0.25)
  let before = learner.policy.encoder.parameters.copy()
  try group.stage(root + "/bad", rate) catch {
    _ => ()
  } noraise {
    _ => fail("negative second moment accepted")
  }
  let update = group.stage(root + "/good", rate)
  assert_eq(learner.policy.encoder.parameters, before)
  assert_eq(learner.opt_policy.steps, 0)
  update.apply()
  assert_true(learner.policy.encoder.parameters.all(x => x == 0.5))
  assert_true(learner.policy.decoder.parameters.all(x => x == 0.5))
  assert_eq(learner.opt_policy.steps, 1)
  assert_true(learner.opt_policy.first.all(x => x == -0.125))
  assert_true(learner.opt_policy.second.all(x => x == 0.25))
  try group.stage(root + "/good", rate) catch {
    _ => ()
  } noraise {
    _ => fail("same result adopted twice")
  }
  group.write_parent(root)
  let mean = @fs.read_file(root + "/policy-6-moment1.f64").binary()
  assert_eq(mean.unsafe_read_uint64_le(0).reinterpret_as_double(), -0.125)
}

///|
test "aligned counters round-trip both legacy and long runs as numbers" {
  let counts = TrainingCounters::new()
  let empty : TrainingCounters = @json.from_json({
    "physical_transitions": 0,
    "actor_updates": 0,
    "model_updates": 0,
    "critic_updates": 0,
    "imagined_transitions": 0,
    "model_fit_transition_slots": 0,
  })
  assert_eq(Json(empty), Json(counts))
  counts.model_fit_transition_slots = 320000L * 163840L
  counts.imagined_transitions = 319500L * 131072L
  let full = @json.parse(Json(counts).stringify())
  assert_true(full is { "model_fit_transition_slots": Number(_, ..), .. })
  let decoded : TrainingCounters = @json.from_json(full)
  assert_eq(decoded.model_fit_transition_slots, 52428800000L)
  assert_eq(decoded.imagined_transitions, counts.imagined_transitions)
}

///|
/// Synthetic output from a small network exercises all validation and
/// publication branches without running the optimizer or a simulator.
async test "a stale critic cut cannot partially publish otherwise complete banks" {
  let root = @fs.tmpdir(prefix="moonrobo-grad-adoption-")
  defer @fs.rmdir(root, recursive=true)
  let base = contract_learner()
  let learner = Learner::new(base.kin, base.motion, mode=Smc, config={
    ..base.config,
    goal_frames: 10,
  })
  let runner = TrainingRunner::new(learner, 12, 1)
  let rate = 0.000192835815932
  let groups = learner.grad_groups()
  for i, name in ["world", "actor", "critic"] {
    fixture_grad_bank(groups[i], root + "/" + name + "/checkpoint", rate, 0.25)
  }
  let world_trace = StringBuilder()
  world_trace <+ "{\"step\":0}\n"
  for i in 1..<11 {
    let row : Json = {
      "step": Json(i),
      "outer": 0,
      "learning_rate": Json(rate),
      "loss": 0.75,
      "gradient_norm": 1.5,
    }
    world_trace.write_string(row.stringify())
    world_trace <+ "\n"
  }
  @fs.write_file(
    root + "/world/trace.jsonl",
    world_trace.to_string(),
    create_mode=CreateNew,
  )
  let actor : Json = {
    "schema": "supermimic-trained-actor-native-fp32-replay-v1",
    "actor_step": 0,
    "world_step": 10,
    "next_step": 1,
    "windows": 4096,
    "horizon": 32,
    "learning_rate": Json(rate),
    "loss": -1.25,
    "raw_norm": 4,
  }
  let trace = Array::makei(20, i => {
    Json({ "step": Json(i + 1), "loss": 3, "raw_norm": 0.5 })
  })
  let critic : Json = {
    "schema": "supermimic-trained-critic-fit-fp32-v1",
    "start_step": 0,
    "learning_rate": Json(rate),
    "trace": Json(trace),
  }
  let result : Json = {
    "schema": "lunagrad.supermimic.native-result.v1",
    "outer": 0,
    "fit_policy": true,
    "learning_rate": Json(rate),
    "world_step": 10,
    "actor_step": 1,
    "critic_step": 20,
  }
  for
    (path, value) in [
      ("actor/scope", actor),
      ("critic/scope", critic),
      ("result", result),
    ] {
    @fs.write_file(
      root + "/" + path + ".json",
      value.stringify(),
      create_mode=CreateNew,
    )
  }
  @fs.mkdir(root + "/critic-cut")
  let path = root + "/critic-cut/scope.json"
  let before = learner.wm.net.parameters.copy()
  for n in [135167, 135168] {
    let norm = { ..learner.critic.norm.save(), count: n.to_double(), }
    let cut : Json = {
      "schema": "supermimic-trained-critic-cut-fp32-v1",
      "producer": "lunagrad",
      "world_step": 10,
      "actor_step": 0,
      "normalizer": Json(norm),
    }
    @fs.write_file(path, cut.stringify(), create_mode=CreateNew)
    if n < 135168 {
      try runner.adopt_grad_result(root, true, rate) catch {
        _ => ()
      } noraise {
        _ => fail("partial normalizer accepted")
      }
      assert_eq(runner.iteration, 0)
      assert_eq(learner.wm.net.parameters, before)
      assert_eq(learner.opt_wm.steps, 0)
      assert_eq(learner.critic.norm.count, 0.0)
      @fs.remove(path)
    } else {
      let report = runner.adopt_grad_result(root, true, rate)
      assert_true(report is { "policy": { "v_loss": 3, .. }, .. })
      assert_eq(learner.opt_wm.steps, 10)
      assert_eq(learner.opt_policy.steps, 1)
      assert_eq(learner.opt_critic.steps, 20)
      assert_eq(learner.critic.norm.count, 135168.0)
      assert_eq(runner.iteration, 1)
      assert_eq(runner.counters.model_fit_transition_slots, 163840L)
      assert_eq(runner.counters.imagined_transitions, 131072L)
      let id : Json = { "numeric_backend": "lunagrad-supermimic-fp32-v1" }
      let snapshot = runner.checkpoint(id, Json::null())
      let checkpoint = root + "/trained"
      let sha = save_training_checkpoint(checkpoint, snapshot)
      let bytes = @fs.read_file(checkpoint).binary()
      assert_eq(sha, @artifacts.sha256(bytes))
      let restored = load_training_checkpoint(checkpoint, id)
      assert_true(Json(restored) == Json(snapshot))
      for
        broken in [
          b"MRLGF641",
          bytes[:bytes.length() - 1].to_owned(),
          bytes + b"x",
        ] {
        try decode_aligned_checkpoint(broken) catch {
          _ => ()
        } noraise {
          _ => fail("damaged learner checkpoint accepted")
        }
      }
      try load_training_checkpoint(checkpoint, Json::null()) catch {
        _ => ()
      } noraise {
        _ => fail("mismatched learner checkpoint identity accepted")
      }
      let previous = @artifacts.Checkpoint::new(
        "aligned-supermimic",
        Json(snapshot),
      )
      let legacy = decode_aligned_checkpoint(
        @utf8.encode(Json(previous).stringify()),
      )
      assert_true(Json(legacy) == Json(snapshot))
      let resumed = TrainingRunner::new(
        Learner::new(base.kin, base.motion, mode=Smc, config=learner.config),
        12,
        1,
      )
      resumed.restore(restored, true)
      assert_eq(resumed.learner.opt_critic.steps, 20)
      assert_eq(resumed.learner.opt_policy.second, learner.opt_policy.second)
      assert_eq(resumed.learner.critic.norm.count, 135168.0)
      assert_eq(resumed.learner.wm.net.parameters, learner.wm.net.parameters)
    }
  }
}

///|
/// These banks are emitted by the independent LunaGrad CPU qualification.
/// The topology is deliberately small. The production shape gate stays on.
async test "LunaGrad CPU publication round-trips through the native loader" {
  let root = @fs.tmpdir(prefix="moonrobo-grad-portable-")
  defer @fs.rmdir(root, recursive=true)
  let rng = @numeric.Rng::new(37U)
  let rate = 0.00019
  for
    (name, group, steps, networks) in [
      (
        "world",
        "world",
        10,
        [
          Network::new(
            [133, 2, 2, 2, 70],
            rng,
            layer_norm=true,
            activation=Silu,
          ),
        ],
      ),
      (
        "actor",
        "policy",
        1,
        [Network::new([1, 1], rng), Network::new([991, 29], rng)],
      ),
      ("critic", "critic", 20, [Network::new([149, 2, 2, 1], rng)]),
    ] {
    let count = networks.fold(init=0, (n, net) => n + net.parameters.length())
    let adam = @numeric.Adam::new(
      count,
      rate,
      beta2=if name == "actor" { 0.95 } else { 0.999 },
    )
    let bank : GradGroup = {
      name: group,
      networks,
      optimizer: adam,
      updates: steps,
    }
    let source = "src/learning_aligned/fixtures/lunagrad-cpu-v1/" + name
    let update = bank.stage(source, rate)
    update.apply()
    assert_eq(adam.steps, steps)
    assert_true(adam.first.any(x => x != 0.0))
    assert_true(adam.second.any(x => x > 0.0))
    let restored = []
    for network in networks {
      restored.append(network.parameters)
    }
    restored.append(adam.first)
    restored.append(adam.second)
    assert_true(
      grad_f32(restored) == @fs.read_file(source + "/state.f32").binary(),
    )
    bank.write_parent(root)
    let mut offset = 0
    for (slot, dims) in bank.layout() {
      let n = dims.fold(init=1, (a, b) => a * b)
      for i, field in ["parameter", "moment1", "moment2"] {
        let payload = @fs.read_file(root + "/\{group}-\{slot}-\{field}.f64").binary()
        assert_eq(payload.length(), 8 * n)
        for j in 0..<n {
          let value = payload
            .unsafe_read_uint64_le(8 * j)
            .reinterpret_as_double()
          assert_eq(value, restored[i * count + offset + j])
        }
      }
      offset += n
    }
    assert_eq(offset, count)
  }
}
