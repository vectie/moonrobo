///|
test "binds only to the selected firmware identity" {
  let selected = "0123456789abcdef"
  check_hello("T1B1 HELLO 0123456789abcdef", selected)
  let wrong = try {
    check_hello("T1B1 HELLO 1123456789abcdef", selected)
    None
  } catch {
    error => Some(error)
  }
  assert_true(wrong is Some(DeviceMismatch))
  assert_false(valid_id("0123456789abcdeF"))
}

///|
test "reports carry normalized input and ADC values with a fresh echo" {
  let nonce = "0123456789abcdef"
  let sample = decode_sample(
    "T1B1 R 0123456789abcdef 0 -500 1000 1300 3490 11", nonce,
  )
  assert_eq(sample.report.sequence, 0)
  assert_eq((sample.report.x, sample.report.y), (-500, 1000))
  assert_eq((sample.adc_x, sample.adc_y), (1300, 3490))
  assert_true(
    sample.report.enable && sample.report.grip && !sample.report.pause,
  )
  for
    line in [
      "T1B1 R 1123456789abcdef 0 0 0 2048 2048 8", "T1B1 R 0123456789abcdef 01 0 0 2048 2048 8",
      "T1B1 R 0123456789abcdef 0 -0 0 2048 2048 8", "T1B1 R 0123456789abcdef 0 1001 0 2048 2048 8",
      "T1B1 R 0123456789abcdef 0 0 0 2048 2048 32", "T1B1 R 0123456789abcdef 0 0 0 2048 2048 8 extra",
    ] {
    let error = try {
      decode_sample(line, nonce) |> ignore
      None
    } catch {
      error => Some(error)
    }
    assert_true(error is Some(MalformedFrame))
  }
}

///|
test "pause, broken axes, interrupted enable and reboot are distinct faults" {
  let nonce = "0123456789abcdef"
  let cases : Array[(String, BenchError)] = [
    ("T1B1 R 0123456789abcdef 1 0 0 2048 2048 12", HardwarePause),
    ("T1B1 R 0123456789abcdef 1 0 0 0 2048 8", BadAxes),
    ("T1B1 R 0123456789abcdef 1 0 0 2048 2048 0", BadAxes),
    ("T1B1 R 0123456789abcdef 1 0 0 2048 2048 25", EnableInterrupted),
    ("T1B1 HELLO 0123456789abcdef", LinkLost),
  ]
  for (line, expected) in cases {
    let error = try {
      decode_sample(line, nonce) |> ignore
      None
    } catch {
      error => Some(error)
    }
    assert_eq(error, Some(expected))
  }
}

///|
#cfg(target="native")
test "native entropy and explicit port restriction" {
  let candidate = random_nonce()
  assert_true(valid_id(@utf8.decode_lossy(candidate[:])[:]))
  assert_eq(port_open(@utf8.encode("/dev/null")), -1)
}
