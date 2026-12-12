///|
/// The exchange is private scratch. Transfer little-endian FP32 draw inputs
/// in bounded chunks and keep the collector's native RNG order.
fn grad_f32(values : ArrayView[Double]) -> Bytes raise {
  let words = values.map(x => {
    let value = Float::from_double(x)
    guard value.to_double().is_finite() else {
      fail("LunaGrad draw exceeds the finite FP32 domain")
    }
    value.reinterpret_as_uint()
  })
  Bytes::makei(values.length() * 4, i => {
    (words[i / 4] >> (8 * (i % 4))).to_byte()
  })
}

///|
async fn grad_write_rows(
  root : String,
  name : String,
  shape : Array[Int32],
  row : (Int32) -> Array[Double] raise,
) -> Json {
  let width = shape[1:].fold(init=1, (n, d) => n * d)
  let path = name + ".f32"
  let file = @fs.open(root + "/" + path, mode=WriteOnly, create_mode=CreateNew)
  defer file.close()
  let block = (65536 / width).max(1)
  for begin = 0; begin < shape[0]; {
    let end = (begin + block).min(shape[0])
    let data = Array(capacity=(end - begin) * width)
    for i in begin..<end {
      let values = row(i)
      guard values.length() == width else {
        fail("LunaGrad field shape differs: \{name}")
      }
      data.append(values)
    }
    file.write_at(
      grad_f32(data),
      position=begin.to_int64() * width.to_int64() * 4L,
    )
    continue end
  }
  {
    "name": Json(name),
    "blob": { "file": Json(path), "shape": Json(shape), "dtype": "f32le" },
  }
}

///|
async fn grad_world_draw(root : String, draw : WorldReplayFields) -> Unit {
  @fs.mkdir(root, permission=448)
  for
    (name, values) in [
      ("s", draw.s),
      ("actions", draw.actions),
      ("xi", draw.xi),
      ("s1", draw.s1),
      ("mask", draw.mask),
    ] {
    let file = @fs.open(
      root + "/world-" + name + ".f32",
      mode=WriteOnly,
      create_mode=CreateNew,
    )
    defer file.close()
    for offset = 0; offset < values.length(); {
      let count = (values.length() - offset).min(65536)
      let data = Array::makei(count, i => values[offset + i])
      file.write_at(grad_f32(data), position=4L * offset.to_int64())
      continue offset + count
    }
  }
}

///|
fn grad_rig(kin : Kinematics, default_q : Array[Double]) -> Json raise {
  guard kin.bodies is [{ name: "pelvis", parent: -1, .. }, ..] &&
    kin.bodies.filter(b => b.joint >= 0).length() == 29 &&
    kin.tracked.length() == 14 &&
    kin.q_lo.length() == 29 &&
    kin.q_hi.length() == 29 &&
    default_q.length() == 29 else {
    fail("LunaGrad needs the 29-joint G1 rig")
  }
  let bodies : Array[Json] = kin.bodies[1:].map(b => {
    "parent": Json(b.parent),
    "joint": Json(b.joint),
    "axis": Json(if b.joint == -1 { [] } else { b.axis }),
    "offset": Json(b.offset_p),
    "rotation": Json(b.offset_rotation),
    "pivot": Json(b.pivot),
    "reference": Json(b.qref),
  })
  let soft_lo = []
  let soft_hi = []
  for i in 0..<29 {
    let mid = (kin.q_lo[i] + kin.q_hi[i]) / 2.0
    let half = (kin.q_hi[i] - kin.q_lo[i]) * 0.9 / 2.0
    guard finite(mid) && finite(half) && half >= 0.0 else {
      fail("invalid G1 joint limit")
    }
    soft_lo.push(mid - half)
    soft_hi.push(mid + half)
  }
  {
    "bodies": Json(bodies),
    "tracked": Json(kin.tracked),
    "default_q": Json(default_q),
    "soft_lo": Json(soft_lo),
    "soft_hi": Json(soft_hi),
  }
}

///|
fn grad_history(
  sample : ReplayStart,
  motion : MotionLibrary,
  default_q : Array[Double],
  widths : Array[Double],
  rng : @numeric.Rng,
) -> Array[Double] {
  let values = []
  for past in sample.history {
    let obs = observation(
      unflatten_state(past.s),
      past.a_prev,
      past.xi,
      default_q,
      motion.states[past.frame],
      Smc,
    )
    for i, value in obs {
      values.push(value + (rng.uniform() * 2.0 - 1.0) * widths[i])
    }
  }
  values
}

///|
fn grad_permutation(count : Int32, rng : @numeric.Rng) -> Array[Double] {
  let order = Array::makei(count, i => i.to_double())
  for i = count - 1; i > 0; i = i - 1 {
    let j = rng.index(i + 1)
    let old = order[i]
    order[i] = order[j]
    order[j] = old
  }
  order
}

///|
async fn TrainingRunner::grad_policy_draw(
  self : TrainingRunner,
  root : String,
  lanes~ : Int32 = 4096,
) -> Unit {
  @fs.mkdir(root, permission=448)
  let learner = self.learner
  let motion = learner.motion
  let rng = learner.rng
  let widths = observation_noise(Smc)
  let starts = self.replay.sample_starts(
    lanes,
    10,
    n => rng.index(n),
    clip_end=f => motion.clip_end[motion.clip_id[f]],
    horizon=32,
  )
  let records = [
    grad_write_rows(root, "state", [lanes, 71], i => starts[i].start.s),
    grad_write_rows(root, "xi", [lanes, 33], i => starts[i].start.xi),
    grad_write_rows(root, "previous", [lanes, 29], i => starts[i].start.a_prev),
    grad_write_rows(root, "history", [lanes, 10, 99], i => {
      grad_history(starts[i], motion, learner.default_q, widths, rng)
    }),
  ]
  for t in 0..<33 {
    let references = starts.map(sample => motion.states[sample.start.frame + t])
    for
      (field, shape) in [
        ("p", [lanes, 3]),
        ("r", [lanes, 3, 3]),
        ("v", [lanes, 3]),
        ("w", [lanes, 3]),
        ("q", [lanes, 29]),
        ("qd", [lanes, 29]),
      ] {
      records.push(
        grad_write_rows(root, "reference-\{t}-" + field, shape, i => {
          let state = references[i]
          match field {
            "p" => state.p
            "r" => state.rotation
            "v" => state.v
            "w" => state.w
            "q" => state.q
            _ => state.qd
          }
        }),
      )
    }
    records.push(
      grad_write_rows(root, "goal-\{t}", [lanes, 730], i => {
        motion.goal(starts[i].start.frame + t, 10)
      }),
    )
    if t < 32 {
      records.push(
        grad_write_rows(root, "noise-\{t}", [lanes, 99], _ => {
          widths.map(w => (rng.uniform() * 2.0 - 1.0) * w)
        }),
      )
    }
  }
  for epoch in 0..<5 {
    let order = grad_permutation(lanes * 32, rng)
    records.push(
      grad_write_rows(root, "order-\{epoch}", [lanes * 32], i => [order[i]]),
    )
  }
  let manifest : Json = {
    "schema": "moonrobo.supermimic.policy-batch.v1",
    "first_outer": Json(self.iteration),
    "world_start_step": Json(learner.opt_wm.steps),
    "actor_start_step": Json(learner.opt_policy.steps),
    "actor_normalizers": Json([
      learner.policy.obs_norm.save(),
      learner.policy.goal_norm.save(),
    ]),
    "records": Json(records),
  }
  @fs.write_file(
    root + "/policy.json",
    manifest.stringify(),
    create_mode=CreateNew,
  )
}
