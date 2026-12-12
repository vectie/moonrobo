///|
#derive(ToJson, FromJson)
pub(all) struct Identity {
  robot : Profile
  config : Config
  dataset_sha256 : String
  scene_receipt_sha256 : String
  tensor_library_sha256 : String
  mujoco_library_sha256 : String
  admission_sha256 : String?
  training_revision : String?
}

///|
pub async fn hash_file(path : String) -> String {
  let file = @fs.open(path, mode=ReadOnly)
  defer file.close()
  let size = file.size()
  guard size > 0L && size <= 536870912L else {
    fail("E1 artifact byte bound exceeded: " + path)
  }
  let hash = @crypto.SHA256::new()
  for offset = 0L; offset < size; {
    let count = (size - offset).min(262144L).to_int()
    hash.update(file.read_exactly_at(count, position=offset))
    continue offset + count.to_int64()
  }
  @crypto.bytes_to_hex_string(hash.finalize())
}
