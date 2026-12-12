///|
/// Start at neutral, observe each direction beyond the simulator deadband,
/// then return to neutral. A last sample alone cannot establish that sequence.
#derive(ToJson)
priv struct Axis {
  name : String
  mut neutral : Bool
  mut negative : Bool
  mut positive : Bool
  mut returned : Bool
}

///|
fn Axis::sample(self : Axis, value : Int32) -> Unit {
  if value >= -80 && value <= 80 {
    self.neutral = true
    self.returned = self.negative || self.positive
  } else if self.neutral {
    self.negative = self.negative || value < 0
    self.positive = self.positive || value > 0
    self.returned = false
  }
}

///|
#derive(ToJson)
priv struct Button {
  name : String
  mut up : Bool
  mut pressed : Bool
  mut released : Bool
}

///|
fn Button::sample(self : Button, down : Bool) -> Unit {
  if down && self.up {
    self.pressed = true
    self.released = false
  } else if !down && self.pressed {
    self.released = true
  }
  self.up = !down
}

///|
/// Derive coverage from accepted monitor samples only. A wire reply may have
/// failed validation. Fn/Pause terminates the monitor before the next sample.
fn input_evidence(inventory : Inventory, events : Array[Json]) -> Json {
  let dual = ["R2", "R01"].contains(inventory.revision)
  let axis_names = if dual {
    ["x", "y", "wrist_x", "wrist_y"]
  } else {
    ["x", "y"]
  }
  let names = if dual {
    // T1B2 wire order, including the separate terminal Fn bit.
    [
      "↑", "↓", "←", "→", "X", "A", "B", "Y", "Fn", "Select", "Start", "L1",
      "L2", "R2", "R1",
    ]
  } else {
    ["Enable", "Grip"]
  }
  let axes : Array[Axis] = axis_names.map(name => {
    name,
    neutral: false,
    negative: false,
    positive: false,
    returned: false,
  })
  let buttons : Array[Button] = names.map(name => {
    name,
    up: false,
    pressed: false,
    released: false,
  })
  let mut hello = ""
  let mut attached = false
  let mut usb = Json::null()
  let mut pause_fault = false
  for event in events {
    match event {
      { "event": "usb", .. } => usb = event
      { "event": "hello", "reply": String(reply), .. } => hello = reply
      { "event": "attached", "board_id": String(id), .. } =>
        attached = id == inventory.board_id
      { "event": "fault", "reason": "HardwarePause", .. } => pause_fault = true
      { "event": "sample", .. } => {
        guard event is Object(fields) else { continue }
        for axis in axes {
          if fields.get(axis.name) is Some(Number(value, ..)) &&
            value >= -1000.0 &&
            value <= 1000.0 {
            axis.sample(value.to_int())
          }
        }
        if dual {
          if event is { "buttons": Number(mask, ..), .. } {
            for bit, button in buttons {
              button.sample((mask.to_int() & (1 << bit)) != 0)
            }
          }
        } else if event is { "enable": enable, "grip": grip, .. } {
          buttons[0].sample(enable is True)
          buttons[1].sample(grip is True)
        }
      }
      _ => ()
    }
  }
  let protocol = if dual { "T1B2" } else { "T1B1" }
  let known = dual || inventory.revision == "R1"
  let handshake = known &&
    attached &&
    hello == protocol + " HELLO " + inventory.board_id
  {
    "usb": usb,
    "hello": ToJson::to_json(hello),
    "handshake_verified": ToJson::to_json(handshake),
    "axes": ToJson::to_json(if known { axes } else { [] }),
    "buttons": ToJson::to_json(
      buttons.filter(button => known && button.name != "Fn"),
    ),
    "pause_fault": ToJson::to_json(pause_fault),
  }
}
