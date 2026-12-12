///|
/// The native collector owns row-major networks. LunaGrad names individual
/// weight, bias and LayerNorm tensors, in that same storage order.
priv struct GradGroup {
  name : String
  networks : Array[Network]
  optimizer : @numeric.Adam
  updates : Int32
}

///|
fn Learner::grad_groups(self : Learner) -> Array[GradGroup] {
  [
    {
      name: "world",
      networks: [self.wm.net],
      optimizer: self.opt_wm,
      updates: 10,
    },
    {
      name: "policy",
      networks: [self.policy.encoder, self.policy.decoder],
      optimizer: self.opt_policy,
      updates: 1,
    },
    {
      name: "critic",
      networks: [self.critic.net],
      optimizer: self.opt_critic,
      updates: 20,
    },
  ]
}

///|
fn GradGroup::layout(self : GradGroup) -> Array[(Int32, Array[Int32])] raise {
  let slots = []
  let mut total = 0
  for net in self.networks {
    let mut extent = 0
    for i in 1..<net.dimensions.length() {
      let rows = net.dimensions[i]
      let cols = net.dimensions[i - 1]
      let vectors = if i + 1 < net.dimensions.length() && net.layer_norm {
        3
      } else {
        1
      }
      slots.push((slots.length(), [rows, cols]))
      for _ in 0..<vectors {
        slots.push((slots.length(), [rows]))
      }
      extent += rows * (cols + vectors)
    }
    guard extent > 0 && extent == net.parameters.length() else {
      fail("invalid network layout for LunaGrad")
    }
    total += extent
  }
  guard self.optimizer.first.length() == total &&
    self.optimizer.second.length() == total &&
    self.optimizer.steps >= 0 &&
    self.optimizer.steps <= 2147483647 - self.updates else {
    fail("invalid LunaGrad optimizer state")
  }
  slots
}

///|
fn GradGroup::metadata(self : GradGroup, rate : Double) -> Json raise {
  let size = self.layout().length()
  let opt = self.optimizer
  let slot : Json = {
    "present": Json(opt.steps > 0),
    "step": Json("\{opt.steps}"),
  }
  let group : Json = {
    "indices": Json(Array::makei(size, i => i)),
    "learning_rate": Json(rate),
    "beta1": Json(opt.beta1),
    "beta2": Json(opt.beta2),
    "eps": Json(opt.epsilon),
    "weight_decay": 0.0,
    "amsgrad": false,
  }
  {
    "parameter_count": Json(size),
    "states": Json(Array::make(size, slot)),
    "groups": Json([group]),
  }
}

///|
async fn GradGroup::write_parent(self : GradGroup, root : String) -> Unit {
  let layout = self.layout()
  let opt = self.optimizer
  let mut index = 0
  let mut start = 0
  for (slot, shape) in layout; base = 0 {
    let size = shape.fold(init=1, (n, d) => n * d)
    let prefix = self.name + "-\{slot}-"
    let values = self.networks[index].parameters
    guard start + size <= values.length() else {
      fail("inconsistent slot extent")
    }
    let fields = [("parameter", values, start)]
    if opt.steps > 0 {
      fields.push(("moment1", opt.first, base))
      fields.push(("moment2", opt.second, base))
    } else {
      guard opt.first[base:base + size].all(x => x == 0.0) &&
        opt.second[base:base + size].all(x => x == 0.0) else {
        fail("step zero must have empty Adam history")
      }
    }
    for (kind, bank, start_index) in fields {
      let name = prefix + kind + ".f64"
      ignore(
        @checkpoint_stream.write_f64le(
          root,
          name,
          shape,
          (offset, count) => {
            let begin = start_index + offset.to_int()
            let chunk = bank[begin:begin + count]
            guard chunk.all(x => Float::from_double(x).to_double().is_finite()) &&
              (kind != "moment2" || chunk.all(x => x >= 0.0)) else {
              fail("optimizer bank outside FP32 domain")
            }
            chunk.to_owned()
          },
          local_only=true,
        ),
      )
    }
    start += size
    if start == values.length() {
      index += 1
      start = 0
    }
    continue base + size
  }
}

///|
#derive(ToJson)
priv enum GradRecipe {
  AdamW(
    learning_rate~ : Double,
    beta1~ : Double,
    beta2~ : Double,
    epsilon~ : Double,
    weight_decay~ : Double,
  )
}

///|
fn grad_recipe(old : @numeric.Adam, rate : Double) -> Json {
  Json(
    GradRecipe::AdamW(
      learning_rate=rate,
      beta1=old.beta1,
      beta2=old.beta2,
      epsilon=old.epsilon,
      weight_decay=0.0,
    ),
  )
}

///|
#derive(FromJson)
priv struct GradBank {
  format : String
  step : Int32
  parameters : Array[(Int32, Array[Int32])]
  parameter_count : Int64
  rng_state : UInt32
  recipe : Json
}

///|
priv struct GradUpdate {
  group : GradGroup
  parameters : Array[Double]
  optimizer : @numeric.Adam
}

///|
async fn grad_json(path : String) -> Json {
  let file = @fs.open(path, mode=ReadOnly)
  defer file.close()
  let size = file.size()
  guard file.kind() is Regular && size > 0L && size <= 1048576L else {
    fail("invalid LunaGrad metadata extent")
  }
  @json.parse(@utf8.decode(file.read_exactly_at(size.to_int(), position=0L)))
}

///|
async fn GradGroup::stage(
  self : GradGroup,
  path : String,
  rate : Double,
) -> GradUpdate {
  let meta : GradBank = @json.from_json(grad_json(path + "/complete.json"))
  let old = self.optimizer
  let count = old.first.length()
  guard meta.format == "lunagrad.fp32-banks.v1" &&
    meta.step == old.steps + self.updates &&
    meta.rng_state == 0U &&
    meta.parameters == self.layout() &&
    meta.parameter_count == count.to_int64() &&
    meta.recipe == grad_recipe(old, rate) else {
    fail("LunaGrad optimizer recipe, layout or counter mismatch")
  }
  let data = @fs.open(path + "/state.f32", mode=ReadOnly)
  defer data.close()
  guard data.kind() is Regular && data.size() == count.to_int64() * 12L else {
    fail("incomplete LunaGrad banks")
  }
  // Decode the scalar metadata once. Populate the validated dense planes
  // directly so millions of optimizer entries never become JSON numbers.
  let optimizer : @numeric.Adam = @json.from_json({
    "first": [],
    "second": [],
    "steps": Json(meta.step),
    "learning_rate": Json(rate),
    "beta1": Json(old.beta1),
    "beta2": Json(old.beta2),
    "epsilon": Json(old.epsilon),
  })
  optimizer.first.append(Array::make(count, 0.0))
  optimizer.second.append(Array::make(count, 0.0))
  let parameters = Array::make(count, 0.0)
  for bank, dest in [parameters, optimizer.first, optimizer.second] {
    for offset = 0; offset < count; {
      let n = (count - offset).min(65536)
      let position = (bank.to_int64() * count.to_int64() + offset.to_int64()) *
        4L
      let blob = data.read_exactly_at(n * 4, position~)
      for i in 0..<n {
        let x = Float::reinterpret_from_uint(blob.unsafe_read_uint32_le(i * 4)).to_double()
        guard finite(x) && (bank != 2 || x >= 0.0) else {
          fail("invalid LunaGrad state value")
        }
        dest[offset + i] = x
      }
      continue offset + n
    }
  }
  { group: self, parameters, optimizer, }
}

///|
fn GradUpdate::apply(self : GradUpdate) -> Unit {
  for net in self.group.networks; offset = 0 {
    for i in 0..<net.parameters.length() {
      net.parameters[i] = self.parameters[offset + i]
    }
    continue offset + net.parameters.length()
  }
  self.group.optimizer.restore(self.optimizer)
}
