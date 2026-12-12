///|
fn header_value(header : String, prefix : String, suffix : String) -> String raise {
  guard header.split(prefix).collect() is [_, rest] &&
    rest.split(suffix).next() is Some(value) else {
    fail("invalid stock names NPY header")
  }
  value.trim().to_owned()
}

///|
// Stock NumPy writes names as fixed-width little-endian Unicode, not pickles.
fn stock_names(bytes : Bytes) -> Array[String] raise {
  guard bytes.length() >= 10 && bytes[0:8] == b"\x93NUMPY\x01\x00" else {
    fail("expected stock names NPY v1")
  }
  let header_bytes = bytes[8].to_int() + 256 * bytes[9].to_int()
  let start = 10 + header_bytes
  guard start <= bytes.length() else { fail("truncated stock names header") }
  let header = @utf8.decode(bytes[10:start].to_owned())
  guard header.contains("'fortran_order': False") else {
    fail("expected row-major stock names")
  }
  let width = @string.parse_int(header_value(header, "'descr': '<U", "'"))
  let count = @string.parse_int(header_value(header, "'shape': (", ",)"))
  guard width > 0 && width <= 1024 && count > 0 && count <= 4096 &&
    bytes.length() - start == count * width * 4 else {
    fail("invalid stock names extent")
  }
  let seen : Map[String, Unit] = Map([])
  Array::makei(count, i => {
    let name = StringBuilder()
    let mut padding = false
    for j in 0..<width {
      let p = start + 4 * (i * width + j)
      let c = bytes[p].to_int() | (bytes[p + 1].to_int() << 8) |
        (bytes[p + 2].to_int() << 16) | (bytes[p + 3].to_int() << 24)
      if c == 0 {
        padding = true
      } else {
        guard !padding && c.to_char() is Some(ch) else {
          fail("invalid Unicode in stock clip name")
        }
        name.write_char(ch)
      }
    }
    let name = name.to_string()
    guard !name.is_empty() && !seen.contains(name) else {
      fail("duplicate or empty stock clip name")
    }
    seen[name] = ()
    name
  })
}

///|
fn required_member(members : Map[String, Bytes], name : String) -> Bytes raise {
  guard members.get(name + ".npy") is Some(bytes) else {
    fail("stock recording missing " + name)
  }
  bytes
}

///|
fn expect_array(
  members : Map[String, Bytes],
  name : String,
  shape : Array[Int32],
  dtypes : Array[String],
) -> Array[Double] raise {
  let array = @artifacts.decode_npy(required_member(members, name))
  guard array.shape == shape && dtypes.contains(array.dtype) else {
    fail("stock recording array shape or type differs: " + name)
  }
  array.values
}

///|
fn pose(p : Array[Double], rotation : Array[Double], q : Array[Double]) -> @aligned.State {
  { p, rotation, q, v: [], w: [], qd: [] }
}

///|
fn score_stock_recording(members : Map[String, Bytes]) -> Json raise {
  let names = stock_names(required_member(members, "names"))
  let count = names.length()
  let alive = @artifacts.decode_npy(required_member(members, "alive"))
  guard alive.shape is [ticks, worlds] && worlds == count && ticks > 0 &&
    alive.dtype == "|b1" else {
    fail("stock alive mask must be time by clip")
  }
  let int = ["<i4", "<i8"]
  let float = ["<f4", "<f8"]
  let starts = expect_array(members, "clip_start", [count], int)
  let lengths = expect_array(members, "clip_len", [count], int)
  let frames = for i in 0..<count; total = 0 {
    guard starts[i] == total.to_double() && lengths[i] >= 2.0 &&
      lengths[i] <= (1000000 - total).to_double() else {
      fail("invalid concatenated stock reference spans")
    }
    continue total + lengths[i].to_int()
  } nobreak { total }
  let f = expect_array(members, "f", [ticks, count], int)
  let positions = expect_array(members, "root_p", [ticks, count, 3], float)
  let rotations = expect_array(members, "root_quat", [ticks, count, 4], float)
  let joints = expect_array(members, "q", [ticks, count, 29], float)
  let ref_positions = expect_array(members, "ref_root_p", [frames, 3], float)
  let ref_rotations = expect_array(members, "ref_root_R", [frames, 3, 3], float)
  let ref_joints = expect_array(members, "ref_q", [frames, 29], float)
  let rows = names.mapi((slot, clip) => {
    let start = starts[slot].to_int()
    let expected = lengths[slot].to_int() - 1
    let mut executed = 0
    let mut ended = false
    let mut joint = 0.0
    let mut position = 0.0
    let mut orientation = 0.0
    for time in 0..<ticks {
      let at = time * count + slot
      if alive.values[at] == 0.0 {
        ended = true
        continue
      }
      let ref_index = start + executed
      guard !ended && executed < expected && f[at] == ref_index.to_double() else {
        fail("active stock clip frames are not a complete prefix: " + clip)
      }
      let q = rotations[at * 4:at * 4 + 4].to_owned()
      let norm2 = q.fold(init=0.0, (sum, x) => sum + x * x)
      guard (norm2 - 1.0).abs() < 0.01 else {
        fail("invalid active stock root quaternion: " + clip)
      }
      let measured = pose(
        positions[at * 3:at * 3 + 3].to_owned(), @aligned.quat_to_mat(q),
        joints[at * 29:at * 29 + 29].to_owned(),
      )
      let reference = pose(
        ref_positions[ref_index * 3:ref_index * 3 + 3].to_owned(),
        ref_rotations[ref_index * 9:ref_index * 9 + 9].to_owned(),
        ref_joints[ref_index * 29:ref_index * 29 + 29].to_owned(),
      )
      let (j, p, r) = @aligned.squared_pose_errors(measured, reference)
      joint += j
      position += p
      orientation += r
      executed += 1
    }
    guard executed > 0 else { fail("stock clip has no active samples: " + clip) }
    let samples = executed.to_double()
    ({
      "clip_id": Json(clip),
      "expected_steps": Json(expected),
      "executed_steps": Json(executed),
      "rmse": {
        "joint_rmse_rad": Json((joint / samples).sqrt()),
        "root_position_rmse_m": Json((position / samples).sqrt()),
        "root_orientation_rmse_rad": Json((orientation / samples).sqrt()),
      },
    } : Json)
  })
  {
    "format": "moonrobo.stock-supermimic-tracking.v1",
    "sample_boundary": "pre_action_state_vs_current_reference_active_prefix",
    "per_clip": Json(rows),
  }
}
