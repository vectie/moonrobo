///|
#borrow(handle)
extern "c" fn checkpoint_supported_native(handle : NativeHandle) -> Bool = "mr_mbt_apic_checkpoint_supported_v1"

///|
#borrow(handle)
extern "c" fn checkpoint_begin_native(
  handle : NativeHandle,
  mode : Int32,
  role : Int32,
) -> Int32 = "mr_mbt_apic_checkpoint_begin_v1"

///|
#borrow(handle)
extern "c" fn checkpoint_read_native(
  handle : NativeHandle,
  region : Int32,
  offset : Int64,
  count : Int32,
) -> Bytes = "mr_mbt_apic_checkpoint_read_v1"

///|
#borrow(handle, payload)
extern "c" fn checkpoint_write_native(
  handle : NativeHandle,
  region : Int32,
  offset : Int64,
  payload : Bytes,
) -> Bool = "mr_mbt_apic_checkpoint_write_v1"

///|
#borrow(handle)
extern "c" fn checkpoint_end_native(
  handle : NativeHandle,
  commit : Int32,
) -> Bool = "mr_mbt_apic_checkpoint_end_v1"

///|
/// Describes the raw persistent graph-transfer union; it does not establish
/// that a particular APIC bundle reproduces the next physical transition.
#derive(ToJson, FromJson)
pub struct UnionCheckpoint {
  priv format : String
  priv owner_role : Int32
  priv byte_length : Int64
  priv identity : Json
  priv layout : Json
}

///|
pub fn NativeBatch::supports_union_checkpoint(self : NativeBatch) -> Bool {
  checkpoint_supported_native(self.handle)
}

///|
fn NativeBatch::checkpoint_union_bytes(self : NativeBatch) -> Int64 raise {
  let regions = self.manifest.shared_regions
  guard !regions.is_empty() && regions.length() <= 8192 else {
    fail("invalid APIC checkpoint union region count")
  }
  let size = regions.fold(init=0L, (total, item) => {
    total + item.bytes.to_int64()
  })
  guard size > 0L && size <= 2147483648L else {
    fail("APIC checkpoint exceeds 2 GiB registered union bound")
  }
  size
}

///|
fn NativeBatch::checkpoint_begin(
  self : NativeBatch,
  mode : Int32,
  role : Int32,
) -> Int32 raise {
  let actual = checkpoint_begin_native(self.handle, mode, role)
  checked(self.handle, actual >= 0 && actual <= 3)
  actual
}

///|
/// Caller pauses collection and publishes the returned metadata only after
/// the output directory and its companion host state are committed.
pub async fn NativeBatch::write_union_checkpoint(
  self : NativeBatch,
  directory : String,
) -> UnionCheckpoint {
  guard self.supports_union_checkpoint() else {
    fail("APIC plugin does not support union checkpoints")
  }
  let byte_length = self.checkpoint_union_bytes()
  let file = @fs.open(
    directory + "/apic.union.bin",
    mode=WriteOnly,
    create_mode=CreateNew,
    permission=0o600,
  )
  defer file.close()
  let owner_role = self.checkpoint_begin(1, -1)
  errdefer ignore(checkpoint_end_native(self.handle, 0))
  for region, item in self.manifest.shared_regions; start = 0L {
    let extent = item.bytes.to_int64()
    for offset = 0L; offset < extent; {
      let count = (extent - offset).min(65536L).to_int()
      let bytes = checkpoint_read_native(self.handle, region, offset, count)
      checked(self.handle, bytes.length() == count)
      file.write_at(bytes, position=start + offset)
      continue offset + count.to_int64()
    }
    continue start + extent
  }
  file.sync()
  guard file.size() == byte_length else {
    fail("APIC checkpoint file length differs")
  }
  checked(self.handle, checkpoint_end_native(self.handle, 1))
  {
    format: "moonrobo.apic-persistent-union.v1",
    owner_role,
    byte_length,
    identity: self.provenance,
    layout: Json(self.manifest.shared_regions),
  }
}

///|
/// Reloads registered primitive bytes into the recorded graph owner. No reset
/// or forward graph runs during import. A partial import invalidates the solver.
pub async fn NativeBatch::restore_union_checkpoint(
  self : NativeBatch,
  directory : String,
  saved : UnionCheckpoint,
) -> Unit {
  guard self.supports_union_checkpoint() else {
    fail("APIC plugin does not support union checkpoints")
  }
  guard saved.format == "moonrobo.apic-persistent-union.v1" &&
    saved.identity == self.provenance &&
    saved.layout == Json(self.manifest.shared_regions) &&
    saved.byte_length == self.checkpoint_union_bytes() &&
    saved.owner_role >= 0 &&
    saved.owner_role <= 3 else {
    fail("APIC checkpoint bundle or union metadata differs")
  }
  let file = @fs.open(directory + "/apic.union.bin", mode=ReadOnly)
  defer file.close()
  guard file.kind() is Regular && file.size() == saved.byte_length else {
    fail("APIC checkpoint file extent differs")
  }
  ignore(self.checkpoint_begin(2, saved.owner_role))
  errdefer ignore(checkpoint_end_native(self.handle, 0))
  for region, item in self.manifest.shared_regions; start = 0L {
    let extent = item.bytes.to_int64()
    for offset = 0L; offset < extent; {
      let count = (extent - offset).min(65536L).to_int()
      let bytes = file.read_exactly_at(count, position=start + offset)
      checked(
        self.handle,
        checkpoint_write_native(self.handle, region, offset, bytes),
      )
      continue offset + count.to_int64()
    }
    continue start + extent
  }
  guard file.size() == saved.byte_length else {
    fail("APIC checkpoint file changed size")
  }
  checked(self.handle, checkpoint_end_native(self.handle, 1))
}
