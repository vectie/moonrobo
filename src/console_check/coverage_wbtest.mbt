///|
test "ordinary input starts at neutral, visits both directions and returns" {
  let input = bench_inventory()
  let events : Array[Json] = [
    { "event": "usb", "identity": "2e8a:000a", "status": "matched" },
    { "event": "hello", "reply": "T1B2 HELLO 0123456789abcdef" },
    { "event": "attached", "board_id": "0123456789abcdef" },
    {
      "event": "sample",
      "x": 80,
      "y": 0,
      "wrist_x": 0,
      "wrist_y": 0,
      "buttons": 0,
    },
  ]
  let idle = input_evidence(input, events)
  assert_true(
    idle
    is {
      "axes": [
        {
          "neutral": true,
          "positive": false,
          "negative": false,
          "returned": false,
          ..
        },
        ..,
      ],
      "handshake_verified": true,
      ..
    },
  )
  events.push({ "event": "sample", "x": -450, "wrist_y": 1000, "buttons": 2048 })
  events.push({ "event": "sample", "x": 900, "wrist_y": 80, "buttons": 0 })
  events.push({ "event": "sample", "x": 0, "buttons": 0 })
  let checked = input_evidence(input, events)
  guard checked
    is {
      "axes": [x, y, _, wrist_y],
      "buttons": Array(buttons),
      "usb": { "identity": "2e8a:000a", .. },
      ..
    } else {
    fail("Missing input evidence")
  }
  assert_true(x is { "negative": true, "positive": true, "returned": true, .. })
  assert_true(
    y is { "negative": false, "positive": false, "returned": false, .. },
  )
  assert_true(
    wrist_y is { "negative": false, "positive": true, "returned": true, .. },
  )
  assert_eq(buttons.length(), 14)
  assert_true(
    buttons.any(b => {
      b is { "name": "L1", "pressed": true, "released": true, .. }
    }),
  )
  assert_false(buttons.any(b => b is { "name": "Fn", .. }))
  assert_true(
    input_evidence({ ..input, revision: "R01", }, events)
    is { "handshake_verified": true, .. },
  )
  assert_true(
    input_evidence({ ..input, revision: "R1", }, events)
    is { "handshake_verified": false, .. },
  )
}

///|
test "a held button is not a press and wire errors cannot complete coverage" {
  let events : Array[Json] = [
    { "event": "sample", "x": -500, "enable": true, "grip": false },
    { "event": "sample", "x": 0, "enable": false, "grip": true },
    { "event": "wire", "reply": "unaccepted" },
    { "event": "fault", "reason": "HardwarePause" },
  ]
  let result = input_evidence({ ..bench_inventory(), revision: "R1", }, events)
  assert_true(
    result
    is {
      "axes": [{ "negative": false, "neutral": true, .. }, _],
      "buttons": [
        { "name": "Enable", "pressed": false, "released": false, .. },
        { "name": "Grip", "pressed": true, "released": false, .. },
      ],
      "pause_fault": true,
      "handshake_verified": false,
      ..
    },
  )
}

///|
test "derive old coverage without rewriting receipts and keep panel send time" {
  let root = "target/test-legacy-console-check"
  if !@fs.path_exists(root) {
    @fs.create_dir(root)
  }
  @fs.write_string_to_file(root + "/robot.json", "{}")
  let id = save(root, bench_inventory(), 1500L, "closed", [
    {
      "event": "sample",
      "x": 0,
      "sent_panel": "Ready",
      "sent_at_ms": 91,
      "at_ms": 100,
      "sequence": 17,
    },
  ])
  guard read_checked(root, id, ".json") is Object(fields) else {
    fail("Missing receipt")
  }
  fields.remove("evidence")
  let old_id = persist(root, Json::object(fields), ".json")
  let (old, _) = read_receipt(root, old_id)
  assert_true(old.evidence is { "axes": [{ "neutral": true, .. }, ..], .. })
  assert_false(read_checked(root, old_id, ".json") is { "evidence": _, .. })
  let observation = observe(root, old_id, 17, "Blank", 1900L)
  assert_true(
    read_checked(root, observation, ".panel")
    is {
      "sent_at_ms": 91,
      "at_ms": 100,
      "sent": "Ready",
      "observed": "Blank",
      ..
    },
  )
}
