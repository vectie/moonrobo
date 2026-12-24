///|
test "LookAtHand runs both arms of each packaged model through hold, lift, dwell and return" {
  guard @hand_sim.look_at_hand()
    is { "physical_output": False, "runs": Array(runs), "tick_ms": 20, .. } else {
    fail("expected the offline simulation report")
  }
  assert_eq(runs.length(), 4)
  for i, run in runs {
    guard run
      is {
        "platform": String(platform),
        "side": String(side),
        "hold_ms": 500,
        "total_ms": 6020,
        "front_entry_ms_from_lift": Number(entry, ..),
        "centered_dwell_samples": 50,
        "other_joints_held": True,
        "returned_to_start": True,
        "software_released": True,
        "moving_joints": Array(active),
        "peak": {
          "center_px": [Number(u, ..), Number(v, ..)],
          "optical_frames": Array(views),
          ..
        },
        "trace": Array(trace),
        ..
      } else {
      fail("incomplete trial")
    }
    let e1 = i % 2 == 0
    assert_eq(platform, if e1 { "noetix-e1" } else { "vectie-t1" })
    assert_eq(side, if i < 2 { "left" } else { "right" })
    assert_eq(views.length(), if e1 { 1 } else { 3 })
    assert_eq(active.length(), 4)
    assert_eq(trace.length(), 251)
    guard views[0] is { "cx": Number(cx, ..), "cy": Number(cy, ..), .. } else {
      fail("missing principal point")
    }
    assert_true((u - cx) * (u - cx) + (v - cy) * (v - cy) <= 4)
    assert_true(entry > 0 && entry < 2000)
    assert_true(trace[0] is { "in_frame": False, .. })
    for tick in 0..<=125 {
      guard trace[tick] is { "q_rad": Array(q), .. } &&
        trace[250 - tick] is { "q_rad": Array(reverse), .. } else {
        fail("missing references")
      }
      assert_eq(q.length(), if e1 { 23 } else { 28 })
      assert_true(q == reverse)
    }
    for tick in 100..<150 {
      guard trace[tick]
        is {
          "wrist_px": [Number(x, ..), Number(y, ..)],
          "tip_px": [Number(a, ..), Number(b, ..)],
          "in_frame": True,
          ..
        } else {
        fail("missing dwell projection")
      }
      assert_true(x >= 0 && x < 640 && y >= 0 && y < 480)
      assert_true(a >= 0 && a < 640 && b >= 0 && b < 480)
    }
  }
}

///|
test "the slow right-hand rehearsal preserves a measured E1 stance" {
  let opening = Array::make(23, 0.0)
  opening[2] = 0.07
  opening[12] = 0.06
  opening[13] = 0.03
  guard @hand_sim.look_at_hand(e1_right_from=opening)
    is {
      "physical_output": False,
      "runs": [
        {
          "platform": "noetix-e1",
          "side": "right",
          "front_entry_ms_from_lift": Number(entry, ..),
          "centered_dwell_samples": 50,
          "returned_to_start": True,
          "trace": Array(trace),
          ..
        },
      ],
      ..
    } else {
    fail("expected a single E1 right-hand rehearsal")
  }
  assert_true(entry > 0 && entry < 15000)
  assert_eq(trace.length(), 1551)
  assert_true(trace[750] is { "ms": 15000, "in_frame": True, .. })
  let moving = [11, 13, 14, 15]
  for frame in trace {
    guard frame is { "q_rad": row, .. } else { fail("missing trajectory row") }
    let q : Array[Double] = @json.from_json(row)
    for id, angle in q {
      if !moving.contains(id) {
        assert_eq(angle, opening[id])
      }
    }
  }
  assert_true(trace[0] is { "q_rad": first, .. } && first == Json(opening))
  assert_true(trace[1550] is { "q_rad": last, .. } && last == Json(opening))
}
