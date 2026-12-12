///|
test "vendor NPZ maps breadth-first joints and WXYZ root into the embedded contract" {
  let data : Map[String, @artifacts.NumericArray] = {
    "fps": { shape: [], dtype: "<f8", values: [50.0], },
    "joint_pos": {
      shape: [2, 24],
      dtype: "<f8",
      values: Array::makei(48, i => i.to_double()),
    },
    "body_pos_w": {
      shape: [2, 1, 3],
      dtype: "<f8",
      values: [1.0, 2.0, 0.8, 1.1, 2.1, 0.8],
    },
    "body_quat_w": {
      shape: [2, 1, 4],
      dtype: "<f8",
      values: [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0],
    },
  }
  let (clip, fps) = vendor_motion(
    @artifacts.encode_npz(data),
    "fixture",
    profile(),
  )
  assert_eq(fps, 50.0)
  assert_eq(clip.rows[0][:7].to_owned(), [1.0, 2.0, 0.8, 0.0, 0.0, 0.0, 1.0])
  assert_eq(clip.rows[0][7:19].to_owned(), [
    0.0, 3.0, 6.0, 10.0, 14.0, 18.0, 1.0, 4.0, 7.0, 11.0, 15.0, 19.0,
  ])
  assert_eq(clip.rows[0][30:].to_owned(), Array::make(6, 0.0))
}

///|
test "damped retarget solve pivots and satisfies a known system" {
  let x = solve_ik([[0.0, 2.0], [3.0, 4.0]], [2.0, 7.0])
  assert_true((x[0] - 1.0).abs() < 1.0e-12)
  assert_true((x[1] - 1.0).abs() < 1.0e-12)
}
