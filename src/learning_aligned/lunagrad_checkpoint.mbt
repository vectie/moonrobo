///|
/// A single file preserves the existing atomic rename and digest contract.
/// Keep replay, simulator and optimizer metadata in JSON. The four networks
/// and three moment pairs remain exact F64LE, including untrained weights.
#derive(ToJson, FromJson)
priv struct GradHeader {
  sizes : Array[Int32]
  state : TrainingCheckpoint
}

///|
fn grad_sizes(parameters : Array[Int32]) -> Array[Int32] raise {
  guard parameters.length() == 4 && parameters.all(n => n > 0 && n <= 33554432) else {
    fail("invalid native learner plane sizes")
  }
  let sizes = parameters.copy()
  for n in [parameters[0], parameters[1] + parameters[2], parameters[3]] {
    sizes.push(n)
    sizes.push(n)
  }
  sizes
}

///|
fn grad_planes(learner : LearnerSnapshot) -> Array[Array[Double]] raise {
  guard learner.parameters.length() == 4 && learner.optimizers.length() == 3 else {
    fail("invalid native learner checkpoint")
  }
  let planes = learner.parameters.copy()
  for opt in learner.optimizers {
    planes.push(opt.first)
    planes.push(opt.second)
  }
  planes
}

///|
async fn save_grad_checkpoint(
  path : String,
  saved : TrainingCheckpoint,
) -> String {
  let learner = saved.learner
  let planes = grad_planes(learner)
  let sizes = learner.parameters.map(p => p.length())
  guard grad_sizes(sizes) == planes.map(p => p.length()) else {
    fail("optimizer moments differ from the native model sizes")
  }
  let metadata : Array[@numeric.Adam] = learner.optimizers.map(opt => {
    @json.from_json({
      "first": [],
      "second": [],
      "steps": Json(opt.steps),
      "learning_rate": Json(opt.learning_rate),
      "beta1": Json(opt.beta1),
      "beta2": Json(opt.beta2),
      "epsilon": Json(opt.epsilon),
    })
  })
  let header : GradHeader = {
    sizes,
    state: {
      ..saved,
      learner: {
        ..learner,
        parameters: [[], [], [], []],
        optimizers: metadata,
      },
    },
  }
  let encoded = @utf8.encode(Json(header).stringify())
  let file = @fs.open(
    path,
    mode=WriteOnly,
    create_mode=CreateOrTruncate,
    permission=0o600,
  )
  defer file.close()
  let hash = @crypto.SHA256::new()
  let mut position = 0L
  let size = Bytes::makei(4, i => (encoded.length() >> (i * 8)).to_byte())
  for bytes in [b"MRLGF641", size, encoded] {
    file.write_at(bytes, position~)
    hash.update(bytes)
    position += bytes.length().to_int64()
  }
  for plane in planes {
    for i = 0; i < plane.length(); {
      let n = (plane.length() - i).min(65536)
      let bytes = Bytes::makei(n * 8, k => {
        (plane[i + k / 8].reinterpret_as_int64() >> (k % 8 * 8)).to_byte()
      })
      file.write_at(bytes, position~)
      hash.update(bytes)
      position += bytes.length().to_int64()
      continue i + n
    }
  }
  file.sync()
  guard file.size() == position else { fail("short native checkpoint write") }
  @crypto.bytes_to_hex_string(hash.finalize())
}

///|
fn decode_aligned_checkpoint(bytes : Bytes) -> TrainingCheckpoint raise {
  if !bytes.has_prefix(b"MRLGF641") {
    let legacy : @artifacts.Checkpoint = @json.from_json(
      @json.parse(@utf8.decode(bytes)),
    )
    legacy.validate()
    guard legacy.model_kind == "aligned-supermimic" else {
      fail("checkpoint model kind differs")
    }
    return @json.from_json(legacy.metadata)
  }
  guard bytes.length() >= 12 else { fail("truncated native checkpoint") }
  let n = bytes.unsafe_read_uint32_le(8).reinterpret_as_int()
  guard n > 0 && n <= bytes.length() - 12 else {
    fail("bad native header length")
  }
  let header : GradHeader = @json.from_json(
    @json.parse(@utf8.decode(bytes[12:12 + n])),
  )
  let sizes = grad_sizes(header.sizes)
  let planes = grad_planes(header.state.learner)
  let count = sizes.fold(init=0L, (total, size) => total + size.to_int64())
  guard header.state.identity
    is { "numeric_backend": "lunagrad-supermimic-fp32-v1", .. } &&
    planes.all(p => p.is_empty()) &&
    count * 8L == (bytes.length() - 12 - n).to_int64() else {
    fail("invalid native checkpoint layout")
  }
  let mut offset = 12 + n
  for bank, plane in planes {
    plane.append(
      Array::makei(sizes[bank], i => {
        let value = bytes
          .unsafe_read_uint64_le(offset + i * 8)
          .reinterpret_as_double()
        guard finite(value) && (bank < 4 || bank % 2 == 0 || value >= 0.0) else {
          fail("invalid native checkpoint value")
        }
        value
      }),
    )
    offset += sizes[bank] * 8
  }
  header.state
}
