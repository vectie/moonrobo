///|
test "absolute and relative tolerance are combined against SMC" {
  let m = Metrics::new()
  m.observe(0.000001, 0.0)
  m.observe(2.0002, 2.0)
  m.observe(2.0005, 2.0)
  assert_eq(m.unequal, 3L)
  assert_eq(m.violations, 1L)
}

///|
async test "hash the exact bytes consumed and reject changed snapshots" {
  @async.with_task_group() <| group => {
    let root = @fs.tmpdir(prefix="moonrobo-boundaries-")
    group.add_defer(() => @fs.rmdir(root, recursive=true))
    let bytes = b"\x00\x00\x00\x00\x00\x00\xf0\x3f"
    let sha = @crypto.SHA256::new()
    sha.update(bytes)
    let digest = @crypto.bytes_to_hex_string(sha.finalize())
    let manifest : Json = {
      "records": [
        {
          "name": "raw-policy-a",
          "blob": {
            "file": "slice.bin",
            "count": 1,
            "shape": [1],
            "sha256": Json(digest),
          },
        },
      ],
    }
    @fs.write_file(
      root + "/boundaries.json",
      manifest.stringify(),
      create_mode=CreateNew,
    )
    @fs.write_file(root + "/slice.bin", bytes, create_mode=CreateNew)
    @fs.write_file(root + "/training.stdout.log", "", create_mode=CreateNew)
    assert_true(
      report(root, root)
      is {
        "numerical_pass": True,
        "host_cgroup_guards_passed": False,
        "raw_policy_gradient_cosine": Number(1.0, ..),
        ..
      },
    )
    @fs.write_file(
      root + "/slice.bin",
      b"\x00\x00\x00\x00\x00\x00\x00\x40",
      create_mode=TruncateExisting,
    )
    assert_true((Ok(report(root, root)) catch { e => Err(e) }) is Err(_))
  }
}
