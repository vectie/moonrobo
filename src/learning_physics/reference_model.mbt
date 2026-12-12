///|
/// The reference studies use a Menagerie scene with sibling XML includes
/// and STL meshes in the compiler's mesh directory. Other MJCF layouts
/// retain the regular loader and have no inferred model identity.
fn relative_file(path : String) -> Bool {
  !path.contains("\\") &&
  !path.contains(":") &&
  path.split("/").all(part => !part.is_empty() && part != "." && part != "..")
}

///|
fn model_dependencies(
  node : @mjcf.Element,
  includes : Array[String],
  meshes : Array[String],
  directories : Array[String],
) -> Bool {
  let attrs = node.attributes
  if node.name == "compiler" {
    if attrs.contains("strippath") || attrs.contains("assetdir") {
      return false
    }
    if attrs.get("meshdir") is Some(directory) {
      if !relative_file(directory) || !directories.is_empty() {
        return false
      }
      directories.push(directory)
    }
  }
  if attrs.get("file") is Some(file) {
    if !relative_file(file) {
      return false
    }
    match node.name {
      "include" if !file.contains("/") => includes.push(file)
      "mesh" if file.to_lower().has_suffix(".stl") => meshes.push(file)
      _ => return false
    }
  }
  if node.name == "plugin" ||
    attrs.keys().any(key => key.has_prefix("file") && key != "file") {
    return false
  }
  node.children.all(child => {
    model_dependencies(child, includes, meshes, directories)
  })
}

///|
async fn reference_inputs(
  scene : String,
) -> (String, Map[String, Bytes], Json)? {
  let name = scene.split("/").collect().last().unwrap().to_owned()
  let directory = scene[:scene.length() - name.length()].to_owned()
  let files : Map[String, Bytes] = Map([])
  let includes = [name]
  let meshes : Array[String] = []
  let directories : Array[String] = []
  while includes.pop() is Some(file) {
    if files.contains(file) {
      continue
    }
    let bytes = @fs.read_file(directory + file).binary()
    let root = @mjcf.parse_xml(@utf8.decode(bytes)) catch { _ => return None }
    if !model_dependencies(root, includes, meshes, directories) {
      return None
    }
    files[file] = bytes
  }
  for mesh in meshes {
    let path = if directories.is_empty() {
      mesh
    } else {
      directories[0] + "/" + mesh
    }
    if !files.contains(path) {
      files[path] = @fs.read_file(directory + path).binary()
    }
  }
  let paths = files.keys().collect()
  paths.sort()
  let hashes = paths.map(path => [path, @artifacts.sha256(files[path])])
  let manifest : Json = {
    "format": "moonrobo.mjcf-inputs.v1",
    "scene": name,
    "scene_sha256": @artifacts.sha256(files[name]),
    "body_sha256": @artifacts.sha256(@utf8.encode(Json(hashes).stringify())),
    "files": hashes,
  }
  Some((name, files, manifest))
}

///|
/// Use a read-once snapshot for Menagerie studies. A different layout may
/// still load through the ordinary simulator but cannot acquire this seal.
pub async fn Runtime::open_reference(
  library : String,
  scene : String,
) -> Runtime {
  guard reference_inputs(scene) is Some((name, files, manifest)) else {
    return Runtime::open(library, scene)
  }
  let paths = files.keys().collect()
  let rt = open_native(
    @utf8.encode(library),
    @utf8.encode(name),
    true,
    FixedArray::makei(paths.length(), i => @utf8.encode(paths[i])),
    FixedArray::makei(paths.length(), i => files[paths[i]]),
    @utf8.encode(manifest.stringify()),
  )
  checked_runtime(rt, library, scene)
}

///|
/// An identity belongs to one load. A projection or replay may read it but
/// cannot retroactively supply it for a previous evaluation.
pub fn Runtime::model_identity(self : Runtime) -> Json? {
  let bytes = model_identity_native(self)
  if bytes.is_empty() {
    return None
  }
  let identity = try! @json.parse(@utf8.decode_lossy(bytes))
  guard identity is Object(fields) else { return None }
  fields["mujoco_version"] = Json(self.version())
  Some(identity)
}
