///|
// The cockpit uses a floating XYZ + XYZW root. The task sees only the
// 23 SDK axes. Relate manifest columns by name before introducing the root.
priv struct E1 {
  rig : @hand.Rig
  start : Array[Double]
}

///|
fn E1::load(body : @body.Body, xml : String, manifest : Json) -> E1 raise {
  guard manifest is { "robot": { "joints": names, "default_q": q, .. }, .. } else {
    fail("missing E1 simulation pose")
  }
  let names : Array[String] = @json.from_json(names)
  let angles : Array[Double] = @json.from_json(q)
  let ordered = body.joints.map(j => j.model_name)
  guard names.length() == angles.length() &&
    @hand.load_rig(xml, ordered) is Some(rig) else {
    fail("E1 MJCF does not match the named body axes")
  }
  let start : Array[Double] = []
  for name in ordered {
    guard names.search(name) is Some(i) else {
      fail("missing E1 joint \{name}")
    }
    start.push(angles[i])
  }
  { rig, start, }
}

///|
fn paired(q : Array[Double]) -> Array[Double] {
  [0.0, 0, 0.85, 0, 0, 0, 1, ..q]
}

///|
impl @body.Kinematics for E1 with fn cameras(self, row) {
  self.rig.hand_camera(paired(row)).map(c => [c])
}

///|
impl @body.Kinematics for E1 with fn preview(self, row, edits, left) {
  guard self.rig.preview(paired(row), edits, left) is Some(p) else {
    return None
  }
  Some({ ..p, row: p.row[7:].to_owned(), })
}
