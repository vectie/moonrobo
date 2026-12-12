///|
fn test_names() -> Bytes {
  let header = @utf8.encode(
    "{'descr': '<U2', 'fortran_order': False, 'shape': (2,), }\n",
  )
  let bytes : Array[Byte] = [
    0x93,
    0x4e,
    0x55,
    0x4d,
    0x50,
    0x59,
    1,
    0,
    header.length().to_byte(),
    0,
  ]
  for
    part in [header, b"a\x00\x00\x00\x00\x00\x00\x00b\x00\x00\x00c\x00\x00\x00"] {
    for byte in part {
      bytes.push(byte)
    }
  }
  Bytes::from_array(bytes)
}

///|
test "stock scorer matches current reference indices and ignores padding after a fall" {
  let members : Map[String, Bytes] = { "names.npy": test_names() }
  let fields : Array[(String, Array[Int32], Array[Double], String)] = [
    ("clip_start", [2], [0.0, 3.0], "<i8"),
    ("clip_len", [2], [3.0, 3.0], "<i8"),
    ("f", [2, 2], [0.0, 3.0, 1.0, 4.0], "<i8"),
    ("alive", [2, 2], [1.0, 1.0, 1.0, 0.0], "|b1"),
    (
      "root_p",
      [2, 2, 3],
      [0.0, 0.0, 0.0, 0.0, 0.0, 0.25, 1.0, 0.0, 0.0, 0.0, 0.0, 99.0],
      "<f4",
    ),
    (
      "root_quat",
      [2, 2, 4],
      [
        1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
        0.0,
      ],
      "<f4",
    ),
    (
      "q",
      [2, 2, 29],
      Array::makei(116, i => if 29 <= i && i < 58 { 0.5 } else { 0.0 }),
      "<f4",
    ),
    (
      "ref_root_p",
      [6, 3],
      Array::makei(18, i => if i == 3 { 1.0 } else { 0.0 }),
      "<f4",
    ),
    (
      "ref_root_R",
      [6, 3, 3],
      Array::makei(54, i => @aligned.identity()[i % 9]),
      "<f4",
    ),
    ("ref_q", [6, 29], Array::make(174, 0.0), "<f4"),
  ]
  for (name, shape, values, dtype) in fields {
    members[name + ".npy"] = @artifacts.encode_npy(shape, values, dtype~)
  }
  let result = score_stock_recording(members)
  assert_eq(result, {
    "format": "moonrobo.stock-supermimic-tracking.v1",
    "sample_boundary": "pre_action_state_vs_current_reference_active_prefix",
    "per_clip": [
      {
        "clip_id": "a",
        "expected_steps": 2,
        "executed_steps": 2,
        "rmse": {
          "joint_rmse_rad": 0,
          "root_position_rmse_m": 0,
          "root_orientation_rmse_rad": 0,
        },
      },
      {
        "clip_id": "bc",
        "expected_steps": 2,
        "executed_steps": 1,
        "rmse": {
          "joint_rmse_rad": 0.5,
          "root_position_rmse_m": 0.25,
          "root_orientation_rmse_rad": 0,
        },
      },
    ],
  })
  let zero : Json = {
    "joint_rmse_rad": 0,
    "root_position_rmse_m": 0,
    "root_orientation_rmse_rad": 0,
  }
  let candidate : Json = {
    "format": "moonrobo.supermimic-full-clip-evaluation.v1",
    "benchmark_complete": true,
    "strict_tracking": {
      "sample_boundary": "pre_action_state_vs_current_reference_active_prefix",
    },
    "per_clip": [
      {
        "clip_id": "bc",
        "expected_steps": 2,
        "executed_steps": 2,
        "strict_tracking": { "rmse": zero },
      },
      {
        "clip_id": "a",
        "expected_steps": 2,
        "executed_steps": 2,
        "strict_tracking": { "rmse": zero },
      },
    ],
  }
  let compared = compare_tracking_reports(result, candidate)
  guard compared
    is {
      "per_clip": [
        { "clip_id": "a", "moonrobo_minus_stock_rmse": Object(delta), .. },
        { "clip_id": "bc", "moonrobo_minus_stock_rmse": Null, .. },
      ],
      ..
    } else {
    fail("expected clip-ID pairing and no RMSE delta after differing falls")
  }
  assert_eq(Json::object(delta), zero)
  members["f.npy"] = @artifacts.encode_npy(
    [2, 2],
    [0.0, 3.0, 2.0, 4.0],
    dtype="<i8",
  )
  try score_stock_recording(members) catch {
    _ => ()
  } noraise {
    _ => fail("a shifted active reference frame must not be scored")
  }
}
