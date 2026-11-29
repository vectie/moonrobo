///|
fn main {
  let contract = @moonmoon_adapter.noetix_e1_moonmoon_locomotion_contract()
  println(Json(contract).stringify(indent=2))
}
