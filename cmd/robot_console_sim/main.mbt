///|
let session : @bench.Session = @bench.Session::new()

///|
fn target(id : String) -> @bench.Target? {
  match id {
    "vectie-t1" => Some(T1)
    "noetix-e1" => Some(E1)
    _ => None
  }
}

///|
pub fn select(id : String) -> Bool {
  guard target(id) is Some(value) else { return false }
  session.select(value)
  true
}

///|
pub fn frame(
  id : String,
  generation : Int32,
  sequence : Int32,
  captured : Int32,
  now : Int32,
) -> Bool {
  guard target(id) is Some(value) else { return false }
  session.frame(value, generation, sequence, captured, now)
}

///|
pub fn step(
  now : Int32,
  online : Bool,
  lx : Int32,
  ly : Int32,
  rx : Int32,
  ry : Int32,
  buttons : Int32,
) -> String {
  ToJson::to_json(session.step(now, online, (lx, ly, rx, ry), buttons)).stringify()
}

///|
pub fn observe(now : Int32) -> String {
  ToJson::to_json(session.observe(now)).stringify()
}
