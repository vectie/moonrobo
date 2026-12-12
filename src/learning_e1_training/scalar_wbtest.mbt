///|
async test "E1 scalar updates world actor and critic from 23-axis local reference" {
  let path = "ui/rabbita-cockpit/public/e1/assets"
  let source = if @fs.exists(path + "/scene.xml") {
    path
  } else {
    "../../" + path
  }
  let folder = @fs.tmpdir(prefix="e1-scalar")
  defer @fs.rmdir(folder, recursive=true)
  let robot = profile()
  let scene = @fs.read_file(source + "/scene.xml").binary()
  @fs.write_file(folder + "/scene.xml", scene)
  @fs.mkdir(folder + "/meshes")
  let hashes : Map[String, String] = Map([])
  for name in @fs.readdir(source + "/meshes") {
    let data = @fs.read_file(source + "/meshes/" + name).binary()
    hashes[name] = @artifacts.sha256(data)
    @fs.write_file(folder + "/meshes/" + name, data)
  }
  let receipt : Json = { "meshes": Json(hashes) }
  @fs.write_file(folder + "/scene.json", @utf8.encode(receipt.stringify()))
  let bytes = @fs.read_file(source + "/motions/0_boxing.f32").binary()
  assert_eq(bytes.length(), 200 * 30 * 4)
  assert_eq(
    @artifacts.sha256(bytes),
    "cf0c460e5d75f66662d28b194246cd7e1b9cb1f39fc58d674fa09b097ace0016",
  )
  let rows = Array::makei(200, frame => {
    Array::makei(36, col => {
      if col < 30 {
        Float::reinterpret_from_uint(
          bytes.unsafe_read_uint32_le((frame * 30 + col) * 4),
        ).to_double()
      } else {
        0.0
      }
    })
  })
  let motion = @utf8.encode(Json(rows).stringify())
  @fs.write_file(folder + "/reference.json", motion)
  let dataset : Dataset = {
    format: "moonrobo.e1-dataset.v1",
    robot,
    scene_sha256: @artifacts.sha256(scene),
    entries: [
      {
        id: "0_boxing",
        file: "reference.json",
        sha256: @artifacts.sha256(motion),
        source_sha256: @artifacts.sha256(bytes),
        split: "train",
        fps: 50.0,
      },
    ],
  }
  @fs.write_file(
    folder + "/dataset.json",
    @utf8.encode(Json(dataset).stringify()),
  )
  let file = folder + "/result.json"
  let report = train_scalar(folder, file, 2)
  assert_true(
    report
    is {
      "iterations": 2,
      "simulation_only": true,
      "counters": {
        "model_updates": 2,
        "actor_updates": 2,
        "critic_updates": 2,
        ..
      },
      ..
    },
  )
  let saved = @json.parse(@utf8.decode(@fs.read_file(file).binary()))
  let snapshot : @aligned.LearnerSnapshot = json_field(saved, "learner")
  let weights = snapshot.parameters[2]
  // Decoder biases for the padded channels must have zero gradient.
  assert_true(weights[weights.length() - 6:].all(x => x == 0.0))
  assert_true(
    weights[weights.length() - 29:weights.length() - 6].any(x => x != 0.0),
  )
  let world = snapshot.parameters[0]
  for offset in [12, 41] {
    let start = world.length() - 70 + offset
    assert_true(world[start + 23:start + 29].all(x => x == 0.0))
  }
  assert_true((Some(train_scalar(folder, file, 1)) catch { _ => None }) is None)
}
