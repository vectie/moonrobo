///|
test "standalone Atlas hold cannot select the planner in either mode" {
  for
    args in [
      ["hold", "report"],
      ["hold", "report", "--shadow"],
      ["elbow", "report", "--shadow"],
    ] {
    let rejected = try {
      ignore(parse_stage(args[:]))
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
  }
  for
    stage in [
      "elbow", "elbow90", "supported-elbow", "drums", "raised-drums", "typing-elbows",
    ] {
    assert_eq(parse_stage([stage, "report"]), (stage, "report", false))
    if stage != "elbow" && stage != "elbow90" {
      assert_eq(
        parse_stage([stage, "report", "--shadow"]),
        (stage, "report", true),
      )
    }
  }
}
