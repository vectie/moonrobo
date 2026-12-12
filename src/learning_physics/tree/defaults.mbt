///|
/// A class inherits completed defaults from its parent, including entries
/// declared later in the parent's XML block. Child values shadow them.
priv struct Defaults {
  tags : Map[String, Map[String, String]]
}

///|
fn Defaults::collect(
  parent : Defaults,
  node : @mjcf.Element,
  classes : Map[String, Defaults],
  depth : Int32,
) -> Unit raise {
  let name = attr(node, "class", "main")
  guard depth <= 32 && !classes.contains(name) else {
    fail("invalid defaults class " + name)
  }
  let derived : Defaults = { tags: parent.tags.copy(), }
  for child in node.children {
    if child.name == "default" {
      continue
    }
    guard ["geom", "joint", "site", "position", "motor", "camera", "light"].contains(
      child.name,
    ) else {
      fail("unsupported default " + child.name)
    }
    let fields : Map[String, String] = match derived.tags.get(child.name) {
      Some(v) => v.copy()
      None => Map([])
    }
    for k, v in child.attributes {
      fields[k] = v
    }
    derived.tags[child.name] = fields
  }
  classes[name] = derived
  for child in items(node, "default") {
    derived.collect(child, classes, depth + 1)
  }
}

///|
fn apply_defaults(root : @mjcf.Element) -> Unit raise {
  let classes : Map[String, Defaults] = Map([])
  let base : Defaults = { tags: Map([]), }
  base.collect(one(root, "default"), classes, 0)
  if !classes.contains("main") {
    classes["main"] = base
  }
  let materials : Map[String, String] = Map([])
  for mat in items(one(root, "asset"), "material") {
    if mat.attributes.get("rgba") is Some(color) {
      materials[attr(mat, "name", "")] = color
    }
  }
  fn visit(node : @mjcf.Element, parent : String) -> Unit raise {
    let name = attr(node, "class", parent)
    guard classes.get(name) is Some(defaults) else {
      fail("unknown class " + name)
    }
    if defaults.tags.get(node.name) is Some(fields) {
      for k, v in fields {
        if !node.attributes.contains(k) {
          node.attributes[k] = v
        }
      }
    }
    if node.name == "geom" &&
      !node.attributes.contains("rgba") &&
      materials.get(attr(node, "material", "")) is Some(color) {
      node.attributes["rgba"] = color
    }
    node.attributes.remove("class")
    let children = attr(node, "childclass", parent)
    node.attributes.remove("childclass")
    for child in node.children {
      visit(child, children)
    }
  }
  visit(one(root, "worldbody"), "main")
  visit(one(root, "actuator"), "main")
  let keep = root.children.filter(c => c.name != "default")
  root.children.clear()
  root.children.append(keep)
}

///|
/// Accept exactly one sibling model XML if the native caller supplied a
/// read-only resolver. Absolute paths, nested includes and plugins are denied.
fn expand(
  root : @mjcf.Element,
  resolver : ((String) -> String raise)?,
) -> Unit raise {
  let includes = items(root, "include")
  if !includes.is_empty() {
    let name = attr(includes[0], "file", "")
    guard includes.length() == 1 &&
      resolver is Some(read) &&
      name.length() <= 128 &&
      name.has_suffix(".xml") &&
      !name.has_prefix(".") &&
      name
      .iter()
      .all(c => {
        (c >= 'a' && c <= 'z') ||
        (c >= 'A' && c <= 'Z') ||
        (c >= '0' && c <= '9') ||
        c == '_' ||
        c == '-' ||
        c == '.'
      }) else {
      fail("expected one local sibling model")
    }
    let xml = read(name)
    guard xml.length() <= 4 * 1024 * 1024 else {
      fail("oversize included model")
    }
    let model = @mjcf.parse_xml(xml)
    guard model.name == "mujoco" && items(model, "include").is_empty() else {
      fail("invalid included model")
    }
    let original = root.children.copy()
    root.children.clear()
    root.children.append(model.children)
    for section in original {
      match section.name {
        "include" => ()
        "asset" | "worldbody" | "contact" | "keyframe" => {
          let combined = root.child(section.name)
          combined.children.append(section.children)
        }
        _ => root.children.push(section)
      }
    }
  }
  apply_defaults(root)
}
