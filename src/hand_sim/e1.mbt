///|
// Relate manifest columns to SDK axes by name.
priv struct E1 {
  rig : @hand.SdkRig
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
  guard names.length() == angles.length() else {
    fail("E1 manifest columns do not match the pose")
  }
  let start : Array[Double] = []
  for name in ordered {
    guard names.search(name) is Some(i) else {
      fail("missing E1 joint \{name}")
    }
    start.push(angles[i])
  }
  { rig: @hand.SdkRig::load(xml), start, }
}
