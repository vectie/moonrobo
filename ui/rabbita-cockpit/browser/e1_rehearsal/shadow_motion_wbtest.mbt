///|
/// Compare two fixed-base FK paths on a saved raised-drums trial. The
/// measured input was sampled before each target. A receipt-time offset
/// therefore includes the planner cadence and isn't a motor latency.
priv struct TipPair {
  receipt_ms : Double
  feedback_ms : Double
  goal : @geo.Vec3
  measured : @geo.Vec3
}

///|
fn halfway_offsets(
  stroke : Array[TipPair],
  normalized~ : Bool = false,
) -> Array[Double] {
  guard !stroke.is_empty() else { return [] }
  let start = stroke[0].goal
  let direction = stroke.fold(init=@geo.vec3(0, 0, 0), (longest, pair) => {
    let d = pair.goal.sub(start)
    if d.length_squared() > longest.length_squared() {
      d
    } else {
      longest
    }
  })
  guard direction.length_squared() > 0 else { return [] }
  fn crossings(measured : Bool) {
    // A static angular error shifts the crossing time in opposite directions
    // on the outward and return legs. Also compare half of each excursion.
    let origin = if measured && normalized { stroke[0].measured } else { start }
    let halfway = if measured && normalized {
      stroke.fold(init=0.0, (m, p) => {
        m.max(p.measured.sub(origin).dot(direction))
      }) /
      2
    } else {
      direction.length_squared() / 2
    }
    guard halfway > 0 else { return [] }
    let times = []
    for pair in stroke {
      let p = if measured { pair.measured } else { pair.goal }
      let out = p.sub(origin).dot(direction) >= halfway
      if (out && times.length() == 0) || (!out && times.length() == 1) {
        times.push(if measured { pair.feedback_ms } else { pair.receipt_ms })
      }
    }
    times
  }
  let predicted = crossings(false)
  let observed = crossings(true)
  guard predicted.length() == 2 && observed.length() == 2 else { return [] }
  [observed[0] - predicted[0], observed[1] - predicted[1]]
}

///|
test "compare outward and return times along the predicted stroke axis" {
  let path = Array::makei(5, i => {
    let p = @geo.vec3(1, 0, (2 - (2 - i).abs()).to_double())
    let ms = i.to_double() * 20
    { receipt_ms: ms, feedback_ms: ms + 5, goal: p, measured: p, }
  })
  assert_eq(halfway_offsets(path), [5, 5])
  let shifted = path.map(p => {
    ..p,
    measured: p.measured.add(@geo.vec3(0, 0, 1)),
  })
  assert_eq(halfway_offsets(shifted, normalized=true), [5, 5])
  assert_eq(halfway_offsets(path.map(p => { ..p, measured: path[0].goal, })), [])
}

///|
/// Optional full replay on the operator's original files. Only the named
/// 23 joints enter FK. Match DDS stamps as strings to keep nanosecond IDs.
test "replay four archived E1 strokes against their exact DDS feedback" {
  let dir = @host.text(global_value("process"), "env.MOONROBO_E1_STROKES")
  guard dir != "" else { return }
  let (scene, names, base) = rig_fixture()
  let rig = load_rig(scene, names).unwrap()
  fn parse(line : String) -> V {
    call(global_value("JSON"), "parse", [v(line)])
  }
  let mapping = parse(read_rig_asset("../../deploy/e1/e1-joints.json", "utf8"))
  let ids = names.map(n => scalar(mapping, n).to_int())
  let stamps = Map([])
  let commands = []
  for line in read_rig_asset(dir + "/targets.ndjson", "utf8").split("\n") {
    if line.is_empty() {
      continue
    }
    let cmd = parse(line.to_owned())
    let frame = scalar(cmd, "reference_frame")
    if frame >= 3100 && frame < 6300 {
      assert_eq(@host.text(cmd, "stage"), "raised-drums")
      let key = @host.text(cmd, "telemetry_source_ns")
      stamps[key] = @host.absent
      commands.push(cmd)
    }
  }
  for line in read_rig_asset(dir + "/status.ndjson", "utf8").split("\n") {
    if line.is_empty() {
      continue
    }
    let status = parse(line.to_owned())
    let packet = prop(status, "packet")
    let key = @host.text(packet, "source_ns")
    if stamps.contains(key) {
      for id in ids {
        assert_eq(
          @host.number(@host.lookup(prop(status, "motor_ids"), v(id))),
          id.to_double(),
        )
      }
      stamps[key] = prop(packet, "q")
    }
  }
  let errors = []
  let strokes : Array[Array[TipPair]] = [[], [], [], []]
  for cmd in commands {
    let index = (scalar(cmd, "reference_frame").to_int() - 3100) / 800
    let left = index % 2 == 0
    let source = stamps[@host.text(cmd, "telemetry_source_ns")]
    assert_true(exists(source))
    let measured = base.copy()
    let predicted = base.copy()
    for i, id in ids {
      let motor = @host.lookup(prop(cmd, "motors"), v(id))
      assert_eq(scalar(motor, "motor_id"), id.to_double())
      predicted[7 + i] = scalar(motor, "pos")
      measured[7 + i] = @host.number(@host.lookup(source, v(id)))
    }
    let a = rig.preview(predicted, {}, left).unwrap().point
    let b = rig.preview(measured, {}, left).unwrap().point
    errors.push(a.sub(b).length() * 1000)
    strokes[index].push({
      receipt_ms: scalar(cmd, "receipt_ms"),
      feedback_ms: scalar(cmd, "telemetry_receipt_ms"),
      goal: a,
      measured: b,
    })
  }
  let times = strokes.map(path => halfway_offsets(path))
  let relative = strokes.map(path => halfway_offsets(path, normalized=true))
  assert_true(times.all(pair => pair.length() == 2))
  assert_true(relative.all(pair => pair.length() == 2))
  errors.sort()
  let n = errors.length()
  println(
    "Active arm matches \{n}, tip separation in mm p50 \{errors[(n-1)/2]} p95 \{errors[(n*95-1)/100]}",
  )
  println("Halfway offsets in ms \{Json(times).stringify()}")
  println("Per-path halfway offsets in ms \{Json(relative).stringify()}")
}
