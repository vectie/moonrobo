///|
test "MJPEG readers see short bursts in order and skip long backlogs" {
  let recent = @deque.Deque([])
  for i in 17..<=20 {
    recent.push_back({ ..example_frame(1000L), sequence: i, })
  }
  assert_eq(next_picture(recent, -1).unwrap().sequence, 20)
  assert_eq(next_picture(recent, 15).unwrap().sequence, 20)
  assert_eq(next_picture(recent, 16).unwrap().sequence, 17)
  assert_eq(next_picture(recent, 18).unwrap().sequence, 19)
  assert_true(next_picture(recent, 20) is None)
}

///|
fn example_pose(stamp : String, commit : Double) -> Mirror {
  {
    mirror_ms: commit,
    status: { source_ns: stamp, names: ["waist"], q: [0.5], ori: [0, 0, 0, 1], },
  }
}

///|
fn example_frame(pts_us : Int64) -> Picture {
  { sequence: 1, pts_us, depth_us: None, received_ms: 1040L, jpeg: b"", }
}

///|
test "closest sample uses source time, SSH jitter cannot reorder a pair" {
  let timeline = Timeline::new({ offset_ms: -5, rtt_ms: 20, }, {
    offset_ms: 3,
    rtt_ms: 24,
  })
  let frame = example_frame(1005000L)
  timeline.observe(example_pose("1564960000000", 950), 1020L)
  assert_false(timeline.ready(frame, 1040L))
  assert_false(timeline.ready(frame, 1134L))
  assert_true(timeline.ready(frame, 1135L))
  assert_true(timeline.ready({ ..frame, received_ms: 1170L, }, 1170L))
  assert_true(timeline.ready({ ..frame, pts_us: 3000000L, }, 1140L))
  timeline.observe(example_pose("1565040000000", 1034), 1110L)
  assert_true(timeline.ready(frame, 1110L))
  assert_true(
    timeline.pair(frame)
    is {
      "camera_us": "1005000",
      "camera_ms": 1000,
      "skew_ms": 33,
      "gap": false,
      "pose": {
        "time_ms": 1033,
        "mirror_ms": 1034,
        "received_ms": 1110,
        "source_ns": "1565040000000",
        ..
      },
      ..
    },
  )
}

///|
test "a delayed mirror write does not shift the DDS clock in either direction" {
  let clock : Clock = { offset_ms: 0, rtt_ms: 2, }
  let timeline = Timeline::new(clock, clock)
  timeline.observe(example_pose("2000000000", 1000), 1020L)
  // DDS moves 20 ms while a delayed write advances mtime by 125 ms.
  timeline.observe(example_pose("2020000000", 1125), 1130L)
  assert_false(
    timeline.ready({ ..example_frame(1070000L), received_ms: 1125L, }, 1130L),
  )
  assert_true(
    timeline.pair(example_frame(1070000L))
    is { "pose": { "time_ms": 1020, .. }, "skew_ms": -50, .. },
  )
  assert_true(
    timeline.pair(example_frame(1120000L)) is { "gap": true, "pose": Null, .. },
  )
  timeline.observe(example_pose("2160000000", 1160), 1180L)
  assert_true(
    timeline.pair(example_frame(1160000L)) is { "gap": false, "skew_ms": 0, .. },
  )
  timeline.observe(example_pose("1800000000", 1180), 1200L)
  assert_true(
    timeline.pair(example_frame(1180000L)) is { "gap": true, "pose": Null, .. },
  )
}

///|
test "replay marks lost pictures, missing telemetry and clock resets" {
  let clock : Clock = { offset_ms: 0, rtt_ms: 2, }
  let timeline = Timeline::new(clock, clock)
  timeline.observe(example_pose("2000000000", 1000), 1010L)
  assert_true(
    timeline.pair(example_frame(1000000L)) is { "gap": false, "skew_ms": 0, .. },
  )
  assert_true(
    timeline.pair(example_frame(1033333L))
    is { "gap": false, "skew_ms": -33, .. },
  )
  timeline.observe(example_pose("2100000000", 1100), 1125L)
  assert_true(
    timeline.pair(example_frame(1100000L)) is { "gap": true, "skew_ms": 0, .. },
  )
  assert_true(
    timeline.pair(example_frame(1190000L))
    is { "gap": true, "pose": Null, "skew_ms": Null, .. },
  )
  timeline.observe(example_pose("88000000000", 1220), 1250L)
  assert_true(
    timeline.pair(example_frame(1220000L)) is { "gap": true, "pose": Null, .. },
  )
  assert_true(
    timeline.pair(example_frame(1253333L))
    is { "gap": false, "skew_ms": -33, .. },
  )
  assert_true(
    timeline.pair(example_frame(1220000L)) is { "gap": true, "pose": Null, .. },
  )
}
