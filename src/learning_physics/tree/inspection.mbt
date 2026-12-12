///|
/// Extract only the floating-root link tree and hinge coordinates. Geometry,
/// actuators and mesh paths are excluded from this inspection-only view.
/// No effort is inferred for CAD exports which set all joint efforts to zero.
pub fn inspect_description(xml : String) -> Scene raise {
  guard xml.length() <= 4 * 1024 * 1024 else {
    fail("oversize kinematic description")
  }
  let source = @mjcf.parse_xml(xml)
  let root = match source.name {
    "robot" => {
      for link in items(source, "link") {
        let keep = link.children.filter(c => {
          c.name != "visual" && c.name != "collision"
        })
        link.children.clear()
        link.children.append(keep)
      }
      @mjcf.parse_xml(urdf(source.xml(), inspection=true))
    }
    "mujoco" => source
    _ => fail("expected URDF or MJCF")
  }
  let keep = root.children.filter(c => {
    !["asset", "actuator", "sensor", "contact", "keyframe", "visual"].contains(
      c.name,
    )
  })
  root.children.clear()
  root.children.append(keep)
  root.child("compiler").attributes.remove("meshdir")
  let actuators = @mjcf.element("actuator", {})
  let world = one(root, "worldbody", required=true)
  let base = one(world, "body", required=true)
  world.children.clear()
  world.children.push(base)
  fn strip(body : @mjcf.Element) -> Unit raise {
    let keep = body.children.filter(c => c.name != "geom")
    body.children.clear()
    for node in keep {
      if node.name == "joint" && attr(node, "type", "hinge") == "free" {
        guard attr(body, "name", "") == attr(base, "name", "") else {
          fail("unexpected free child")
        }
        body.children.push(
          @mjcf.element("freejoint", { "name": attr(node, "name", "root") }),
        )
        continue
      }
      body.children.push(node)
      if node.name == "body" {
        strip(node)
      }
      if node.name == "joint" {
        let name = attr(node, "name", "")
        actuators.children.push(
          @mjcf.element("position", {
            "joint": name,
            "kp": "0",
            "kv": "0",
            "forcerange": "0 0",
          }),
        )
      }
    }
  }
  strip(base)
  if items(base, "freejoint").is_empty() {
    base.children.push(@mjcf.element("freejoint", { "name": "root" }))
  }
  root.children.push(actuators)
  load(root.xml())
}
