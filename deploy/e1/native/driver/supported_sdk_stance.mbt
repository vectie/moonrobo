///|
/// This driver is a standalone deployment. Independently check the SDK
/// degree column for the 23 physical motor IDs in January wire order.
fn supported_sdk_stance_marker(pose : V) -> Bool raise {
  truth(
    op("eq", [
      pose,
      fields([
        ("format", txt("moonrobo.e1-sdk-stance.v1")),
        ("scope", txt("supported-elbow-only")),
      ]),
    ]),
  )
}

///|
fn supported_sdk_travel() -> Array[(Double, Double)] {
  [
    (-163.0, 163.0),
    (0.0, 135.0),
    (-150.0, 150.0),
    (-130.0, 10.0),
    (-160.0, 160.0),
    (-40.0, 53.0),
    (-40.0, 35.0),
    (-85.0, 50.0),
    (0.0, 135.0),
    (-58.0, 24.0),
    (-90.0, 90.0),
    (-163.0, 163.0),
    (-135.0, 0.0),
    (-150.0, 150.0),
    (-130.0, 10.0),
    (-160.0, 160.0),
    (-53.0, 40.0),
    (-35.0, 40.0),
    (-85.0, 50.0),
    (0.0, 135.0),
    (-58.0, 24.0),
    (-15.0, 15.0),
    (-90.0, 90.0),
  ]
}

///|
fn sender_elbow_in_range(value : V) -> Bool raise {
  truth(op("le", [real(-2.44), value])) && truth(op("le", [value, int(0L)]))
}

///|
fn inside_sdk_interval(value : V, lo : V, hi : V) -> Bool raise {
  truth(op("le", [lo, value])) && truth(op("le", [value, hi]))
}

///|
fn supported_sdk_stance_check(row : V) -> Unit raise {
  let meta = get(row, txt("supported_elbow_trial"))
  let seed = get(meta, txt("seed_position"))
  let actual = get(meta, txt("input_position"))
  let motors = get(row, txt("motors"))
  let rad = 0.017453292519943295
  for slot, bounds in supported_sdk_travel() {
    let i = int(slot.to_int64())
    let lo = real(bounds.0 * rad)
    let hi = real(bounds.1 * rad)
    let q = get(seed, i)
    for
      (field, value) in [
        ("seed", q),
        ("feedback", get(actual, i)),
        ("target", get(get(motors, i), txt("pos"))),
      ] {
      ensure(
        inside_sdk_interval(value, lo, hi),
        "MoonRobo sender blocked \{field} at slot \{slot} against the published E1 joint table.",
      )
    }
    if slot == 3 {
      ensure(
        truth(op("le", [lo, op("sub", [q, real(5.0 * rad)])])),
        "MoonRobo sender blocked the planned fold at slot 3 against the published E1 joint table.",
      )
    }
  }
}
