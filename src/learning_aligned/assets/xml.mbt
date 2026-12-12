///|
fn collision_geoms(node : @mjcf.Element, self_collisions : Bool) -> Unit {
  if node.name == "geom" {
    let a = node.attributes
    if a.get("contype").unwrap_or("1") != "0" ||
      a.get("conaffinity").unwrap_or("1") != "0" {
      a["contype"] = "2"
      a["conaffinity"] = if self_collisions { "3" } else { "1" }
      a["friction"] = "1 0.005 0.0001"
    }
  }
  for child in node.children {
    collision_geoms(child, self_collisions)
  }
}
