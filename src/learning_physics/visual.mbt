///|
/// A separate view used by replay and USDA export. Each file is resolved
/// against the scene directory using names validated by the MJCF reader.
pub struct ModelView {
  model : @tree.Scene
  priv directory : String
  priv hashes : Map[String, String]
}

///|
pub fn Runtime::model_view(self : Runtime, scene : String) -> ModelView raise {
  guard self.model_identity()
    is Some(
      { "scene_sha256": String(hash), "collision_meshes": Array(files), .. },
    ) else {
    fail("expected a sealed MoonPhys model")
  }
  let bytes = @io.read_file_to_bytes(scene)
  guard @artifacts.sha256(bytes) == hash else {
    fail("model changed before visualization")
  }
  let name = scene.split("/").last().unwrap()
  let directory = scene[:scene.length() - name.length()].to_owned()
  let model = @tree.load(@utf8.decode(bytes), resolver=file => {
    let source = @io.read_file_to_bytes(directory + file)
    guard self.model_identity() is Some({ "includes": Array(included), .. }) &&
      included == [Json([file, @artifacts.sha256(source)])] else {
      fail("included model changed before visualization")
    }
    @utf8.decode(source)
  })
  let hashes : Map[String, String] = Map([])
  for file in files {
    guard file is Array([String(path), String(sha)]) else {
      fail("invalid model identity")
    }
    hashes[path] = sha
  }
  { model, directory, hashes, }
}

///|
pub fn ModelView::mesh(
  self : ModelView,
  id : Int32,
) -> (Array[@geo.Vec3], Array[Int32]) raise {
  guard self.model.shapes.get(id) is Some(shape) && shape.kind == "mesh" else {
    fail("expected model mesh")
  }
  let (path, packed) = asset_path(
    self.directory,
    self.model.meshdir,
    shape.mesh,
  )
  let bytes = @io.read_file_to_bytes(path)
  if self.hashes.get(path[self.directory.length():].to_owned()) is Some(hash) &&
    hash != @artifacts.sha256(bytes) {
    fail("collision asset changed before visualization")
  }
  @tree.triangles(bytes, packed)
}

///|
fn asset_path(
  directory : String,
  meshdir : String,
  mesh : String,
) -> (String, Bool) {
  let path = directory + meshdir + mesh
  if @io.path_exists(path) {
    (path, false)
  } else if mesh.contains("/") || !meshdir.is_empty() {
    (path + ".mesh", true)
  } else {
    (directory + "meshes/" + mesh + ".mesh", true)
  }
}

///|
pub fn quaternion_wxyz(matrix : @geo.Basis3) -> Array[Double] {
  Array::makei(4, i => quat(matrix, i))
}
