///|
test "matched named inputs account for reordered exported graph" {
  let source = [6, 7, 10, 11, 14, 15, 19, 21, 22]
  let target = [8, 9, 12, 13, 16, 17, 5, 20, 22]
  for i, id in source {
    assert_eq(
      paired_name("primals_" + id.to_string()),
      "primals_" + target[i].to_string(),
    )
  }
  assert_eq(paired_name("addmm_0"), "addmm_0")
}
