///|
fn bench_inventory() -> Inventory {
  {
    host: "test-fixture",
    enumeration: "present",
    usb_identity: "fixture",
    board_id: "0123456789abcdef",
    revision: "R2",
    firmware: "test",
    moonlink_build: "test-build",
    port: "offline",
    seconds: 1,
  }
}

///|
fn bench_test_book(name : String) -> String raise {
  let root = "target/" + name
  for path in ["target", root] {
    if !@fs.path_exists(path) {
      // Another package can create the shared parent in parallel.
      @fs.create_dir(path) catch {
        err => if !@fs.is_dir(path) { raise err }
      }
    }
  }
  @fs.write_string_to_file(root + "/robot.json", "{}")
  root
}

///|
test "console receipts reopen checked raw samples and link independent panel observations" {
  let root = bench_test_book("test-console-checks")
  let events : Array[Json] = [
    {
      "event": "sample",
      "sequence": 42,
      "at_ms": 120,
      "sent_panel": "Ready",
      "status": "Enabled",
    },
    { "event": "closed", "status": "Disarmed" },
  ]
  let input = bench_inventory()
  let id = save(root, input, 1200L, "closed", events)
  assert_eq(save(root, input, 1200L, "closed", events), id)
  let (receipt, _) = read_receipt(root, id)
  assert_eq(receipt.samples, 1)
  ignore(observe(root, id, 42, "Blank", 1600L))
  assert_true(catalogue(root).stringify().contains("\"sent\":\"Ready\""))
  assert_false(
    try {
      ignore(observe(root, id, 43, "Ready", 1600L))
      true
    } catch {
      _ => false
    },
  )
  let r01 = save(root, { ..input, revision: "R01", }, 1200L, "closed", events)
  assert_false(
    try {
      ignore(observe(root, r01, 42, "Ready", 1600L))
      true
    } catch {
      _ => false
    },
  )
  @fs.write_string_to_file(directory(root) + "/corrupt.json", "{}")
  let listing = catalogue(root)
  assert_true(listing is { "damaged": 1, .. })
}

///|
test "inventory differentiates unconfirmed input from a bounded live check" {
  let input = bench_inventory()
  for state in ["absent", "bootloader", "wrong-device"] {
    Inventory::validate({ ..input, enumeration: state, board_id: "", port: "", })
  }
  Inventory::validate({ ..input, revision: "unknown", board_id: "", })
  for
    invalid in [
      { ..input, seconds: 0, },
      { ..input, board_id: "", },
      { ..input, revision: "T1B2", },
    ] {
    assert_false(
      try {
        invalid.validate()
        true
      } catch {
        _ => false
      },
    )
  }
}
