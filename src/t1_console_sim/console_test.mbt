///|
fn sample(
  console : @t1_console_sim.Console,
  sequence : Int32,
  enable~ : Bool = false,
  x~ : Int32 = 0,
  y~ : Int32 = 0,
  grip~ : Bool = false,
  pause~ : Bool = false,
) -> @t1_console_sim.Observation {
  console.sample(sequence * 20, { sequence, enable, x, y, grip, pause, })
}

///|
test "startup and re-arm require neutral after an enable release" {
  let console = @t1_console_sim.Console::new()
  assert_eq(sample(console, 0, enable=true).status, AwaitNeutral)
  assert_eq(sample(console, 1).status, Ready)
  assert_eq(sample(console, 2, enable=true, x=600).status, AwaitNeutral)
  assert_eq(sample(console, 3, enable=true).status, AwaitNeutral)
  assert_eq(sample(console, 4, grip=true).status, AwaitNeutral)
  assert_eq(sample(console, 5).status, Ready)
  let armed = sample(console, 6, enable=true, y=80)
  assert_eq(armed.status, Enabled)
  assert_eq(armed.dy_um, 0)
  assert_eq(sample(console, 7, enable=true, y=500).dy_um, 500)
  assert_eq(sample(console, 8, y=500).dy_um, 0)
  assert_eq(sample(console, 9, enable=true).status, AwaitNeutral)
}

///|
test "grip reacts once per enabled edge and pause latches" {
  let console = @t1_console_sim.Console::new()
  sample(console, 0) |> ignore
  sample(console, 1, enable=true) |> ignore
  assert_true(sample(console, 2, enable=true, grip=true).gripped)
  assert_true(sample(console, 3, enable=true, grip=true).gripped)
  sample(console, 4, enable=true) |> ignore
  assert_false(sample(console, 5, enable=true, grip=true).gripped)
  let paused = sample(console, 6, enable=true, x=1000, pause=true)
  assert_eq(paused.status, Paused)
  assert_eq(paused.dx_um, 0)
  assert_eq(sample(console, 7).status, Paused)
  assert_eq(sample(console, 8, enable=true, grip=true).status, Paused)
}

///|
test "loss expires without a report and stale activity cannot restart motion" {
  let console = @t1_console_sim.Console::new()
  sample(console, 0) |> ignore
  sample(console, 1, enable=true) |> ignore
  assert_eq(console.tick(119).status, Enabled)
  assert_eq(console.tick(120).status, TimedOut)
  assert_eq(sample(console, 7, enable=true, x=900).dx_um, 0)
  assert_eq(sample(console, 8).status, TimedOut)
  assert_eq(console.disconnect().status, Disconnected)
  assert_eq(sample(console, 9).status, Disconnected)
}

///|
test "duplicate sequence, invalid axes and backward time latch" {
  let duplicate = @t1_console_sim.Console::new()
  sample(duplicate, 0) |> ignore
  assert_eq(sample(duplicate, 0).status, InvalidReport)
  let invalid = @t1_console_sim.Console::new()
  assert_eq(sample(invalid, 0, x=1001).status, InvalidReport)
  let reversed = @t1_console_sim.Console::new()
  reversed.tick(10) |> ignore
  assert_eq(sample(reversed, 0).status, InvalidReport)
}

///|
test "cursor remains inside its planar workspace" {
  let console = @t1_console_sim.Console::new()
  sample(console, 0) |> ignore
  sample(console, 1, enable=true) |> ignore
  for i in 2..<102 {
    sample(console, i, enable=true, x=1000, y=-1000) |> ignore
  }
  let edge = sample(console, 102, enable=true, x=1000, y=-1000)
  assert_eq((edge.x_um, edge.y_um), (100_000, -100_000))
  assert_eq((edge.dx_um, edge.dy_um), (0, 0))
}

///|
test "invalid and ambiguous replay events fail" {
  for
    source in [
      "[]x", "[{\"event\":\"tick\",\"at_ms\":0,\"at_ms\":100}]", "[{\"event\":\"sample\",\"at_ms\":0,\"report\":{\"sequence\":0}}]",
      "[{\"event\":\"unknown\"}]",
    ] {
    let rejected = try {
      @t1_console_sim.replay(source) |> ignore
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
  }
}
