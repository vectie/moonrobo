///|
async test "portable LunaKine actor executes the E1 shadow protocol without publishing" {
  let directory = @fs.tmpdir(prefix="e1-reference-export")
  defer @fs.rmdir(directory, recursive=true)
  @fs.mkdir(directory + "/bundle")
  @fs.mkdir(directory + "/motions")
  let robot = profile()
  let spec : @portable.Spec = {
    format: "lunakine.elu-actor.v1",
    history_frames: 1,
    observation_width: 99,
    encoder: [146, 32],
    decoder: [131, 29],
    observation_norm: {
      mean: Array::make(99, 0.0),
      variance: Array::make(99, 1.0),
      epsilon: 0.01,
    },
    goal_norm: {
      mean: Array::make(146, 0.0),
      variance: Array::make(146, 1.0),
      epsilon: 0.01,
    },
    action_mask: Array::makei(29, i => if i < 23 { 1.0 } else { 0.0 }),
  }
  let bundle = directory + "/bundle"
  let source : @inference.ActorSpec = {
    format: "moonrobo.native-tensor-actor-spec.v1",
    observation_mode: "smc",
    hist: 1,
    goal_frames: 2,
    hidden: [],
    mlp_precision: None,
    policy_linear_mode: None,
    obs_norm: {
      mean: spec.observation_norm.mean,
      variance: spec.observation_norm.variance,
      count: 1.0,
    },
    goal_norm: {
      mean: spec.goal_norm.mean,
      variance: spec.goal_norm.variance,
      count: 1.0,
    },
  }
  let identity : Identity = {
    robot,
    config: Config::smoke(),
    dataset_sha256: "fixture",
    scene_receipt_sha256: "fixture",
    tensor_library_sha256: "",
    mujoco_library_sha256: "",
    admission_sha256: None,
    training_revision: None,
  }
  let metadata : Json = {
    "format": "moonrobo.lunakine-e1.v1",
    "identity": Json(identity),
    "physical_action_count": 23,
    "source_spec": Json(source),
  }
  @fs.write_file(
    bundle + "/actor.json",
    Json(spec).stringify(),
    create_mode=CreateNew,
  )
  @fs.write_file(
    bundle + "/robot.json",
    metadata.stringify(),
    create_mode=CreateNew,
  )
  @fs.write_file(
    bundle + "/parameters.f32",
    Bytes::make(spec.parameter_count() * 4, b'\x00'),
    create_mode=CreateNew,
  )
  let portable = load_portable_reference(bundle)
  defer (portable.close() catch { _ => () })
  let tape : ActorReplay = {
    format: "moonrobo.actor-replay.v1",
    catalog: {
      catalog_id: "software-fixture",
      context_version: 0L,
      last_sequence: -1L,
      skills: [
        {
          id: "nominal",
          description: "synthetic calibrated frames; not a qualified physical skill",
          reference_id: "nominal-reference",
          maximum_duration_ms: 200,
          parameters: [],
        },
      ],
    },
    request: {
      request_id: "shadow-one",
      sequence: 0L,
      catalog_id: "software-fixture",
      context_version: 0L,
      expires_at_ms: 1000L,
      proposal: { skill_id: "nominal", parameters: Map([]), },
    },
    frames: {
      "nominal-reference": Array::makei(3, i => {
        captured_at_ms: 100L + i.to_int64() * 20L,
        observation: robot.observation(
          robot.default_q,
          Array::make(robot.joints.length(), 0.0),
          Array::make(robot.joints.length(), 0.0),
          [0.0, 0.0, 0.0],
          [0.0, 0.0, -1.0],
          @aligned.mat_to_6d(@aligned.identity()),
        ),
        goals: Array::make(source.goal_frames * 73, 0.0),
      }),
    },
  }
  let report = replay_actor(portable, tape)
  guard report
    is {
      "published": False,
      "frames": Array(rows),
      "execution": execution_json,
      ..
    } else {
    fail("shadow runner did not complete")
  }
  let execution : @skills.Execution = @json.from_json(execution_json)
  assert_true(execution.state is Completed)
  assert_eq(rows.length(), 3)
  for row in rows {
    guard row is { "actions": actions, .. } else { fail("missing actions") }
    assert_true(actions == Json(Array::make(23, 0.0)))
  }
}
