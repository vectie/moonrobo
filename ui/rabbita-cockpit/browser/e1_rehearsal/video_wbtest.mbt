///|
test "positive video offsets delay the first picture without clamping" {
  assert_eq(video_seconds(199, 200.0, 12.0), None)
  assert_eq(video_seconds(200, 200.0, 12.0), Some(0.0))
  assert_eq(video_seconds(220, 200.0, 12.0), Some(0.02))
}

///|
test "negative offsets advance the video and exclude the end boundary" {
  assert_eq(video_seconds(0, -500.0, 1.0), Some(0.5))
  assert_eq(video_seconds(499, -500.0, 1.0), Some(0.999))
  assert_eq(video_seconds(500, -500.0, 1.0), None)
  assert_eq(video_seconds(999, -500.0, 1.0), None)
}

///|
test "the pending video follows the latest cursor and hides stale frames" {
  let player = @host.obj([
    ("readyState", @host.v(0)),
    ("duration", @host.v(12)),
    ("videoWidth", @host.v(640)),
    ("paused", @host.v(true)),
    ("currentTime", @host.v(0)),
    ("style", @host.obj([])),
  ])
  let pair : VideoPair = {
    player,
    picker: @host.absent,
    offset: @host.obj([("valueAsNumber", @host.v(0))]),
    remove: @host.absent,
    status: @host.obj([]),
    url: "blob:test",
    message: "",
    at_ms: 0,
    playing: false,
  }
  pair.sync(436 * 20, false)
  pair.sync(465 * 20, false)
  assert_eq(@host.scalar(player, "currentTime"), 0)
  @host.put(player, "readyState", @host.v(4)) |> ignore
  pair.align()
  assert_eq(@host.scalar(player, "currentTime"), 9.3)
  @host.put(player, "seeking", @host.v(true)) |> ignore
  pair.sync(436 * 20, false)
  assert_eq(@host.scalar(player, "currentTime"), 8.72)
  assert_eq(@host.text(player, "style.visibility"), "hidden")
  @host.put(player, "seeking", @host.v(false)) |> ignore
  pair.align()
  assert_eq(@host.text(player, "style.visibility"), "")
  pair.sync(12000, false)
  assert_true(@host.truthy(@host.prop(player, "hidden")))
  @host.put(pair.offset, "valueAsNumber", @host.v(1000)) |> ignore
  pair.align()
  assert_false(@host.truthy(@host.prop(player, "hidden")))
  assert_eq(@host.scalar(player, "currentTime"), 11.0)
  @host.put(pair.offset, "valueAsNumber", @host.v(1.5)) |> ignore
  pair.align()
  assert_true(@host.truthy(@host.prop(player, "hidden")))
  @host.put(pair.offset, "valueAsNumber", @host.v(0)) |> ignore
  @host.put(player, "paused", @host.v(false)) |> ignore
  pair.sync(11020, true)
  // Normal decoder progress avoids a fresh seek on each replay sample.
  assert_eq(@host.scalar(player, "currentTime"), 11.0)
  pair.sync(11100, true)
  assert_eq(@host.scalar(player, "currentTime"), 11.1)
}
