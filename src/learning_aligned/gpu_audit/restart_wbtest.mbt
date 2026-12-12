///|
test "restart cut observes the next real step before reset or refresh" {
  for tape in [default_tape(), selected_tape(8)] {
    let cut = restart_cut_index(tape)
    assert_eq(tape.operations[cut].id, "step-2")
    assert_eq(tape.operations[cut + 1].id, "step-3")
    let suffix = [ for op in tape.operations[cut + 1:] => op.kind ]
    assert_true(suffix.contains("reset"))
    assert_true(suffix.contains("context"))
    assert_true(suffix.contains("refresh"))
    try
      restart_cut_index({
        ..tape,
        operations: tape.operations[:cut + 2].to_owned(),
      })
    catch {
      _ => ()
    } noraise {
      _ => fail("restart test accepted a suffix that misses all role changes")
    }
  }
}

///|
test "restart comparator retains a signed zero and names the first differing field" {
  let fixture = selected_fixture()
  let expected = restart_pack(fixture, 3)
  let changed_friction = fixture.shape_friction.map(row => row.copy())
  changed_friction[1][0] = 2.5
  let actual = restart_pack({ ..fixture, shape_friction: changed_friction, }, 3)
  let result = restart_compare_point(
    "context-world4",
    expected.values,
    actual,
    expected.widths,
  )
  assert_eq(result.differing, 1)
  assert_eq(result.compared, expected.values.length())
  guard result.first is Some(first) else {
    fail("missing restart difference location")
  }
  assert_eq((first.field, first.row, first.element), ("shape_friction", 1, 0))
  let zero = expected.values.copy()
  zero[0] = -0.0
  let positive_zero = expected.values.copy()
  positive_zero[0] = 0.0
  let zeros = restart_compare_point(
    "step-3",
    zero,
    { ..expected, values: positive_zero, },
    expected.widths,
  )
  assert_eq(zeros.differing, 1)
  guard zeros.first is Some(first) else { fail("lost signed zero") }
  assert_eq(first.expected_bits, (-0.0).reinterpret_as_int64())
  assert_eq(first.actual_bits, 0L)
  assert_eq(
    restart_compare_point("state", expected.values, expected, expected.widths).differing,
    0,
  )
}
