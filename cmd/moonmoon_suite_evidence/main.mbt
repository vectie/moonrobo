///|
fn main {
  let evidence = @moonmoon_adapter.noetix_e1_moonmoon_live_suite_evidence()
  println(Json(evidence).stringify(indent=2))
}
