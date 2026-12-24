///|
test "opening angles cannot be changed by later samples or an earlier consumer" {
  let q = [0.5, -0.125, 0.00019073486328125]
  let hold = @body_control.Hold::capture(q)
  q[1] = 0.0
  let first = hold.reference()
  first[0] = -0.5
  assert_eq(hold.reference(), [0.5, -0.125, 0.00019073486328125])
}
