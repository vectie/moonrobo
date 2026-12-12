///|
/// Body-local vertices and geom transforms are kept separate. An original
/// STL and its packed derivative therefore produce independent asset hashes.
async fn export_moonphys(
  runtime : @physics.Runtime,
  scene : String,
  directory : String,
) -> @replay.Model {
  let view = runtime.model_view(scene)
  let bodies : Array[@replay.Body] = []
  let visuals : Array[@replay.Visual] = []
  let meshes : Map[String, Json] = Map([])
  for i in 0..<runtime.body_count() {
    bodies.push({
      id: i.to_string(),
      name: runtime.body_name(i),
      parent_id: if i == 0 {
        None
      } else {
        Some(runtime.body_parent(i).to_string())
      },
    })
  }
  @fs.mkdir(directory, recursive=true)
  for i, shape in view.model.shapes {
    if shape.group > 2 || shape.color[3] == 0 {
      continue
    }
    let s = shape.size
    let geometry : Json = match shape.kind {
      "plane" => { "kind": "plane", "size": [2.0 * s[0], 2.0 * s[1]] }
      "box" => { "kind": "box", "size": s.map(x => 2.0 * x) }
      "sphere" => { "kind": "sphere", "radius": s[0] }
      "capsule" => { "kind": "capsule", "radius": s[0], "length": 2.0 * s[1] }
      "cylinder" => { "kind": "cylinder", "radius": s[0], "length": 2.0 * s[1] }
      "mesh" => {
        if !meshes.contains(shape.mesh) {
          let (points, indices) = view.mesh(i)
          let text = StringBuilder()
          text.write_string("# MoonPhys body-local mesh, metres\n")
          for p in points {
            text.write_string("v \{p.x} \{p.y} \{p.z}\n")
          }
          for j in 0..<(indices.length() / 3) {
            let k = 3 * j
            text.write_string(
              "f \{indices[k]+1} \{indices[k+1]+1} \{indices[k+2]+1}\n",
            )
          }
          let bytes = @utf8.encode(text.to_string())
          let sha = @artifacts.sha256(bytes)
          let name = sha + ".obj"
          let path = directory + "/" + name
          if @fs.exists(path) {
            guard @artifacts.sha256(@fs.read_file(path).binary()) == sha else {
              fail("replay mesh changed")
            }
          } else {
            @fs.write_file(path, bytes, create_mode=CreateNew)
          }
          meshes[shape.mesh] = {
            "kind": "mesh",
            "asset": name,
            "sha256": sha,
            "scale": [1, 1, 1],
          }
        }
        meshes[shape.mesh]
      }
      _ => fail("unsupported replay shape")
    }
    let p = shape.placement.translation
    visuals.push({
      id: "geom-\{i}",
      body_id: (shape.body + 1).to_string(),
      geometry,
      local_position: [p.x, p.y, p.z],
      local_quaternion_wxyz: @physics.quaternion_wxyz(shape.placement.basis),
      rgba: shape.color,
    })
  }
  let descriptor : Json = {
    "coordinate_system": "right-handed-z-up",
    "bodies": bodies,
    "visuals": visuals,
  }
  let sha = @artifacts.sha256(@utf8.encode(descriptor.stringify()))
  let model : @replay.Model = {
    id: "moonphys-" + sha[:16].to_owned(),
    sha256: sha,
    coordinate_system: "right-handed-z-up",
    bodies,
    visuals,
  }
  model.validate()
  model
}
