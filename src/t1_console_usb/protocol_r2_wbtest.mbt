///|
test "R2 sample retains both axes, four raw readings and the rear button mask" {
  let nonce = "0123456789abcdef"
  let sample = read_r2(
    "T1B2 R 0123456789abcdef 17 -120 80 900 -300 1900 2150 3420 1500 2048 3", nonce,
  )
  assert_eq(
    (sample.x, sample.y, sample.wrist_x, sample.wrist_y),
    (-120, 80, 900, -300),
  )
  assert_eq(sample.raw_axes, [1900, 2150, 3420, 1500])
  let console = @t1_console_sim.Console::new()
  assert_true(sample.simulate(console, 0).planar.status is AwaitNeutral)
}

///|
test "R2 rejects replay from a previous poll and open or interrupted inputs" {
  let nonce = "0123456789abcdef"
  let prefix = "T1B2 R 0123456789abcdef 17 0 0 0 0 2048 2048 2048 2048 "
  let cases : Array[(String, String, BenchError)] = [
    (prefix + "0 3", "1123456789abcdef", MalformedFrame),
    (prefix + "256 3", nonce, HardwarePause),
    (prefix + "2048 7", nonce, EnableInterrupted),
    (prefix + "0 1", nonce, KeypadUnavailable),
    (prefix + "0 2", nonce, BadAxes),
  ]
  for (line, query, expected) in cases {
    let error = try {
      read_r2(line, query) |> ignore
      None
    } catch {
      error => Some(error)
    }
    assert_eq(error, Some(expected))
  }
}

///|
test "R2 report drives planar and wrist axes, with explicit grip and release" {
  let console = @t1_console_sim.Console::new()
  let nonce = "0123456789abcdef"
  let inputs = [
    "0 0 0 900 0 2048 2048 3400 2048 0 3", "1 0 0 0 0 2048 2048 2048 2048 0 3", "2 0 0 0 0 2048 2048 2048 2048 2048 3",
    "3 600 0 800 -560 2919 2048 3210 1238 2080 3", "4 0 0 0 0 2048 2048 2048 2048 2120 3",
    "5 600 0 800 -560 2919 2048 3210 1238 0 3",
  ]
  let pose = inputs.mapi((index, body) => {
    let packet = read_r2("T1B2 R \{nonce} \{body}", nonce)
    packet.simulate(console, index * 20)
  })
  assert_true(pose[0].planar.status is AwaitNeutral)
  assert_true(pose[1].planar.status is Ready)
  assert_true(pose[2].planar.status is Enabled)
  assert_eq(
    (pose[3].planar.x_um, pose[3].yaw_tenths, pose[3].pitch_tenths),
    (600, 10, -7),
  )
  assert_true(pose[3].planar.gripped)
  assert_eq(pose[4].planar.dx_um, 320)
  assert_false(pose[4].planar.gripped)
  assert_true(pose[5].planar.status is AwaitNeutral)
  assert_eq(
    (pose[5].planar.x_um, pose[5].yaw_tenths, pose[5].pitch_tenths),
    (920, 10, -7),
  )
}

///|
fn replay_packet(at_ms : Int32, sequence : Int32, nonce : String) -> Json {
  {
    "at_ms": at_ms,
    "nonce": nonce,
    "reply": "T1B2 R \{nonce} \{sequence} 0 0 0 0 2048 2048 2048 2048 0 3",
  }
}

///|
test "R2 capture validates poll order even after the fixture times out" {
  let first = replay_packet(0, 10, "0123456789abcde0")
  let expired = replay_packet(100, 11, "0123456789abcde1")
  let valid : Json = [first, expired]
  let observations = replay_r2(valid.stringify())
  assert_true(observations[1].planar.status is TimedOut)
  let misplaced = [
    replay_packet(120, 11, "0123456789abcde2"),
    replay_packet(120, 12, "0123456789abcde0"),
    replay_packet(90, 12, "0123456789abcde2"),
  ]
  for frame in misplaced {
    let capture : Json = [first, expired, frame]
    let error = try {
      replay_r2(capture.stringify()) |> ignore
      None
    } catch {
      error => Some(error)
    }
    assert_true(error is Some(RejectedSequence))
  }
}
