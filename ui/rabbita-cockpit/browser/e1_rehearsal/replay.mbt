///|
priv struct Recording {
  id : String
  rows : Array[Array[Double]]
  candidates : Array[(Array[Double], Array[Double])]?
}

///|
fn elbow_column(names : Array[String], left : Bool) -> Int32 {
  let side = if left { "l" } else { "r" }
  7 + names.search(side + "_arm_elbow_pitch_joint").unwrap()
}

///|
/// Flexion is negative in both E1 elbows. Keep the first sample of a hold.
fn Recording::peak(self : Recording, column : Int32) -> Int32 {
  for i = 1, best = 0; i < self.rows.length(); {
    continue i + 1,
      if self.rows[i][column] < self.rows[best][column] {
        i
      } else {
        best
      }
  } nobreak {
    best
  }
}

///|
fn recorded_row(data : @host.V, start : Int32) -> Array[Double] {
  Array::makei(30, col => @host.number(@host.lookup(data, @host.v(start + col))))
}

///|
async fn bundled_lift(viewer : @host.V) -> Recording {
  let load = @host.prop(viewer, "loadFile")
  let panel = @host.wait(() => {
    @host.invoke(load, [@host.v("panel-7000/manifest.json")])
  })
  let meta = @host.call(@host.prop(panel, "clips"), "find", [
    @host.v((c : @host.V) => @host.text(c, "id") == "7k-lift"),
  ])
  guard @host.exists(meta) &&
    @host.scalar(meta, "fps") == 50 &&
    @host.scalar(meta, "width") == 30 else {
    fail("E1 lift unavailable")
  }
  let data = @host.wait(() => {
    @host.invoke(load, [@host.prop(meta, "file"), @host.v("arrayBuffer")])
  })
  @host.wait(() => {
    @host.invoke(@host.prop(viewer, "verify"), [
      data,
      @host.prop(meta, "sha256"),
    ])
  })
  |> ignore
  let frames = @host.scalar(meta, "frames").to_int()
  guard frames > 0 && @host.scalar(data, "byteLength").to_int() == frames * 120 else {
    fail("Incomplete lift recording")
  }
  let values = @host.create("Float32Array", [data])
  {
    id: @host.text(meta, "id"),
    rows: Array::makei(frames, i => recorded_row(values, 30 * i)),
    candidates: None,
  }
}

///|
/// The existing actor tape parser checks profile order, 20 ms cadence and
/// unsent status. Only measured rows can become the starting observation.
async fn local_recording(
  parser : @host.V,
  names : @host.V,
  file : @host.V,
) -> Recording {
  let raw = @host.wait(() => @host.call(file, "text", []))
  let tape = @host.checked(() => {
    let json = @host.call(@host.global_value("JSON"), "parse", [raw])
    @host.invoke(parser, [json, names])
  })
  let rows = []
  let candidates = []
  for frame in @host.entries(@host.prop(tape, "frames")) {
    rows.push(recorded_row(@host.prop(frame, "measured"), 0))
    candidates.push(
      (
        recorded_row(@host.prop(frame, "raw"), 0),
        recorded_row(@host.prop(frame, "applied"), 0),
      ),
    )
  }
  { id: @host.text(file, "name"), rows, candidates: Some(candidates), }
}
