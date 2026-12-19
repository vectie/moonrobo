///|
fn reversed_sample(names : Array[String]) -> V {
  obj([
    ("names", v(FixedArray::makei(23, i => names[22 - i]))),
    ("q", v(FixedArray::makei(23, i => (22 - i).to_double() / 10))),
    ("ori", v(([0.0, 0, 0.6, 0.8] : FixedArray[Double]))),
  ])
}

///|
test "measured E1 pose follows joint names and XYZW, never the DDS column order" {
  let (_, names, _) = rig_fixture()
  let pose = reversed_sample(names)
  let row = measured_row(names, pose).unwrap()
  assert_eq(row[:7].to_owned(), [0.0, 0, 0.85, 0, 0, 0.6, 0.8])
  for i in 0..<23 {
    assert_eq(row[7 + i], i.to_double() / 10)
  }
  put(prop(pose, "names"), "0", v(names[1])) |> ignore
  assert_true(measured_row(names, pose) is None)
  assert_true(measured_row(names, @host.absent) is None)
}

///|
test "D455 replay preserves camera gaps and compensates for decode time" {
  let camera = 1797585870950.0
  let origin = 300.0 - camera
  assert_eq(replay_delay(origin, camera + 80, 317), 63)
  assert_eq(replay_delay(origin, camera + 350, 400), 250)
  assert_eq(replay_delay(origin, camera + 430, 750), 0)
  assert_eq(replay_delay(origin, camera + 510, 765), 45)
}

///|
test "30 Hz follow paces bursts, skips a backlog and respects a paused cursor" {
  assert_eq(poll_delay(true, 4) + 4, 1000.0 / 60)
  assert_eq(poll_delay(true, 48), 0)
  assert_eq(poll_delay(false, 3), 600)
  let panel = Observation::new(@host.absent, @host.absent)
  panel.cursor = 3
  panel.latest = 4
  assert_eq(panel.next_live(), Some(4))
  panel.pending = true
  panel.latest = 6
  assert_eq(panel.next_live(), None)
  panel.cursor = 4
  panel.pending = false
  assert_eq(panel.next_live(), Some(5))
  panel.latest = 40
  assert_eq(panel.next_live(), Some(40))
  panel.cursor = 0
  assert_eq(panel.next_live(), Some(40))
  panel.stopped = true
  assert_eq(panel.next_live(), Some(40))
  panel.latest = 6
  panel.mode = Paused
  assert_eq(panel.next_live(), None)
  panel.mode = Replay
  assert_eq(panel.next_live(), None)
  panel.mode = Follow
  panel.cursor = 6
  assert_eq(panel.next_live(), None)
}

///|
test "camera, measured angle, 3D row and timing share one cursor through a telemetry drop" {
  let (_, names, _) = rig_fixture()
  let elements : Map[String, V] = Map([])
  let root = obj([
    (
      "querySelector",
      v((selector : String) => {
        if !elements.contains(selector) {
          elements[selector] = obj([])
        }
        elements[selector]
      }),
    ),
  ])
  let panel = Observation::new(root, @host.absent)
  let mut rendered = @host.absent
  panel.viewer = obj([
    ("pose", v((row : V) => rendered = row)),
    ("render", v(() => ())),
  ])
  panel.names = names
  panel.start_ms = 1797585870950.0
  let mut picture = ""
  put(panel.at("image"), "replaceWith", v((image : String) => picture = image))
  |> ignore
  put(panel.at("joint"), "selectedIndex", v(1)) |> ignore
  let frame = obj([
    ("sequence", v(2)),
    ("camera_ms", v(panel.start_ms + 80)),
    ("received_ms", v(panel.start_ms + 123)),
    ("skew_ms", v(10)),
    ("gap", v(false)),
    ("pose", reversed_sample(names)),
  ])
  panel.present(frame, v("2.jpg"))
  assert_eq(picture, "2.jpg")
  assert_eq(@host.text(panel.at("timecode"), "textContent"), "#2 · 0.080 s")
  assert_eq(@host.text(panel.at("age"), "textContent"), "43 ms")
  assert_eq(@host.text(panel.at("skew"), "textContent"), "+10 ms")
  assert_eq(@host.text(panel.at("angle"), "textContent"), "5.7°")
  assert_eq(@host.number(@host.lookup(rendered, v(8))), 0.1)
  assert_false(truthy(prop(node(root, "#e1-obs-scene canvas"), "hidden")))
  put(frame, "sequence", v(3)) |> ignore
  put(frame, "camera_ms", v(panel.start_ms + 650)) |> ignore
  put(frame, "received_ms", v(panel.start_ms + 703)) |> ignore
  put(frame, "gap", v(true)) |> ignore
  put(frame, "pose", @host.absent) |> ignore
  put(frame, "skew_ms", @host.absent) |> ignore
  panel.present(frame, v("3.jpg"))
  assert_eq(picture, "3.jpg")
  assert_eq(@host.text(panel.at("timecode"), "textContent"), "#3 · 0.650 s")
  assert_eq(@host.text(panel.at("skew"), "textContent"), "—")
  assert_eq(@host.text(panel.at("angle"), "textContent"), "—")
  assert_true(truthy(prop(node(root, "#e1-obs-scene canvas"), "hidden")))
  assert_false(truthy(prop(panel.at("unpaired"), "hidden")))
  assert_false(truthy(prop(panel.at("gap"), "hidden")))
  put(frame, "pose", reversed_sample(names)) |> ignore
  put(frame, "skew_ms", v(-12)) |> ignore
  panel.present(frame, v("3.jpg"))
  assert_false(truthy(prop(node(root, "#e1-obs-scene canvas"), "hidden")))
  assert_eq(@host.text(panel.at("skew"), "textContent"), "-12 ms")
}
