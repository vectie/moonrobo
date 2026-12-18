///|
test "the shipped lift has distinct left and right elbow peaks on its 20 ms clock" {
  let (_, names, _) = rig_fixture()
  let bytes = read_rig_mesh("public/e1/assets/panel-7000/7k-lift.f32")
  let floats = @host.create("Float32Array", [
    @host.prop(@host.v(bytes), "buffer"),
    @host.prop(@host.v(bytes), "byteOffset"),
    @host.v(bytes.length() / 4),
  ])
  let lift : Recording = {
    id: "7k-lift",
    rows: Array::makei(bytes.length() / 120, i => recorded_row(floats, i * 30)),
    candidates: None,
  }
  assert_eq(lift.rows.length(), 574)
  let l = elbow_column(names, true)
  let r = elbow_column(names, false)
  assert_eq(lift.peak(l), 433)
  assert_eq(lift.peak(r), 476)
  assert_true((lift.rows[433][l] * 180.0 / @math.PI + 36.021885).abs() < 0.001)
  let held = { ..lift, rows: [lift.rows[0], lift.rows[433], lift.rows[433]], }
  assert_eq(held.peak(l), 1)
}
