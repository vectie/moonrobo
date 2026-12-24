///|
test "ELF projects only the supplied measured pose and keeps camera evidence separate" {
  let model = @fs.read_file_to_string(
    "ui/rabbita-cockpit/public/e1/assets/scene.xml",
  )
  let rig = @hand.SdkRig::load(model)
  let (header, frame) = mirror_fixture()
  let state = Observer::new(rig~)
  ignore(state.receive(header))
  guard state.receive(frame)
    is Some(
      {
        "physical_output": False,
        "sample": {
          "left_hand_projection": projection,
          "measured_rad_sdk_order": angles,
          ..
        },
        ..
      },
    ) else {
    fail("missing projection")
  }
  let q : Array[Double] = @json.from_json(angles)
  assert_eq(q[1], 0.01)
  assert_eq(q[12], 0.12)
  assert_true(
    projection
    is {
      "estimated_mount": True,
      "in_frame": False,
      "camera": "front_optical",
      ..
    },
  )
  assert_true(projection == measured_left_hand(rig, q))
  let path = @body.e1().look_at_hand(rig, Array::make(23, 0.0), true).unwrap()
  let end = measured_left_hand(rig, path.end.row)
  assert_true(
    end is { "in_frame": True, "wrist_px": [_, _], "tip_px": [_, _], .. },
  )
}

///|
fn mirror_fixture() -> (Json, Json) {
  // E1 model order from deploy/e1/e1-joints.json. Encode the ID in
  // each angle so a change of order is visible on all 23 joints.
  let order = [
    5, 6, 7, 8, 9, 10, 16, 17, 18, 19, 20, 21, 22, 0, 1, 2, 3, 4, 11, 12, 13, 14,
    15,
  ]
  let ids : Map[String, Int32] = Map([])
  for id in order {
    ids["j\{id}"] = id
  }
  let header : Json = {
    "interface": "eno1",
    "kind": "joint-map",
    "ids": Json(ids),
  }
  let frame : Json = {
    "mirror_ms": 1795063783738,
    "status": {
      "source_ns": "1795063783738061234",
      "names": Json(order.map(id => "j\{id}")),
      "q": Json(order.map(id => id.to_double() / 100.0)),
    },
  }
  (header, frame)
}

///|
test "the ELF observer reports a real link loss without inventing a pose" {
  let state = Observer::new()
  let end = state.receive({
    "interface": "eno1",
    "kind": "disconnected",
    "reason": "no-carrier",
  })
  assert_true(
    end
    is Some(
      {
        "interface": "eno1",
        "samples": 0,
        "last_good": Null,
        "reason": "no-carrier",
        "physical_output": False,
        ..
      },
    ),
  )
}

///|
test "join named positions by SDK ID and retain the last good sample" {
  let state = Observer::new()
  let (header, frame) = mirror_fixture()
  assert_true(state.receive(header) is None)
  guard state.receive(frame)
    is Some(
      { "kind": "feedback", "physical_output": False, "sample": sample, .. },
    ) &&
    sample
    is {
      "measured_rad_sdk_order": values,
      "source_ns": "1795063783738061234",
      "mirror_ms": 1795063783738,
      ..
    } else {
    fail("missing E1 sample")
  }
  let q : Array[Double] = @json.from_json(values)
  assert_eq(q.length(), 23)
  for id, angle in q {
    assert_eq(angle, id.to_double() / 100.0)
  }
  guard state.end_stream("end-of-stream")
    is { "samples": 1, "last_good": last, "reason": "end-of-stream", .. } else {
    fail("missing E1 end event")
  }
  assert_eq(last.stringify(), sample.stringify())
}

///|
test "a timed mirror without a joint map cannot stand in for SDK order" {
  let state = Observer::new()
  let (_, frame) = mirror_fixture()
  let result = Ok(state.receive(frame)) catch { e => Err(e) }
  assert_true(result is Err(_))
  assert_eq(state.samples, 0)
}

///|
test "an ELF stream keeps the direct interface through feedback and EOF" {
  let state = Observer::new()
  let (header, frame) = mirror_fixture()
  guard header is { "ids": ids, .. } else { fail("missing fixture map") }
  ignore(
    state.receive({ "interface": "eth0", "kind": "joint-map", "ids": ids }),
  )
  assert_true(
    state.receive(frame)
    is Some({ "interface": "eth0", "kind": "feedback", .. }),
  )
  assert_true(
    state.end_stream("end-of-stream")
    is { "interface": "eth0", "samples": 1, .. },
  )
}
