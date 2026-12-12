///|
/// Operator inventory. Never infer the panel from a T1B2 handshake.
#derive(ToJson, FromJson)
pub(all) struct Inventory {
  host : String
  enumeration : String
  usb_identity : String
  board_id : String
  revision : String
  firmware : String
  moonlink_build : String
  port : String
  seconds : Int32
}

///|
pub fn Inventory::validate(self : Inventory) -> Unit raise {
  guard self.host.trim() != "" &&
    ["present", "absent", "bootloader", "wrong-device"].contains(
      self.enumeration,
    ) &&
    ["R1", "R2", "R01", "unknown"].contains(self.revision) &&
    (self.enumeration == "absent" || self.usb_identity.trim() != "") else {
    fail("Enter the bench host, USB inventory and assembly revision")
  }
  if self.enumeration == "present" && self.revision != "unknown" {
    guard self.board_id.length() == 16 &&
      self.board_id.iter().all(c => c is ('0'..<='9' | 'a'..<='f')) &&
      self.port.trim() != "" &&
      self.seconds >= 1 &&
      self.seconds <= 60 &&
      self.firmware.trim() != "" &&
      self.moonlink_build.trim() != "" else {
      fail(
        "Select a port, board ID, firmware, MoonLink build and 1–60 seconds",
      )
    }
  }
}

///|
#derive(ToJson, FromJson)
priv struct Receipt {
  inventory : Inventory
  started_ms : Int64
  terminal : String
  samples : Int32
  last_sample : Json
  evidence : Json
  raw_uri : String
  checksum : String
}

///|
fn directory(root : String) -> String {
  root + "/runs/console-checks"
}

///|
fn digest(text : String) -> String {
  @data.text_checksum(text)[7:].to_owned()
}

///|
fn id_valid(id : String) -> Bool {
  id.length() == 64 && id.iter().all(c => c is ('0'..<='9' | 'a'..<='f'))
}

///|
/// Only write immutable content. Neither this index nor the raw capture is
/// an execution receipt, safety decision or restorable device state.
fn persist(root : String, body : Json, suffix : String) -> String raise {
  let text = body.stringify()
  let id = digest(text)
  let path = directory(root) + "/" + id + suffix
  if !@fs.path_exists(path) {
    @fs.write_string_to_file(path, text)
  }
  guard @fs.read_file_to_string(path) == text else {
    fail("Receipt checksum mismatch")
  }
  id
}

///|
pub fn save(
  root : String,
  inventory : Inventory,
  started_ms : Int64,
  terminal : String,
  events : Array[Json],
) -> String raise {
  inventory.validate()
  guard @fs.path_exists(root + "/robot.json") && started_ms > 0 else {
    fail("Expected RoboBook and capture time")
  }
  let raw : Json = {
    "inventory": ToJson::to_json(inventory),
    "started_ms": ToJson::to_json(started_ms),
    "terminal": ToJson::to_json(terminal),
    "events": ToJson::to_json(events),
  }
  let blob = match
    @blob.put_local_bytes(
      root + "/moondata",
      @utf8.encode(raw.stringify()),
      kind="t1-console-capture",
      content_type="application/json",
    ) {
    Ok(value) => value
    Err(issue) => fail(issue.message)
  }
  let samples = events.filter(e => e is { "event": "sample", .. })
  let receipt : Receipt = {
    inventory,
    started_ms,
    terminal,
    samples: samples.length(),
    last_sample: samples.last().unwrap_or(Json::null()),
    evidence: input_evidence(inventory, events),
    raw_uri: blob.uri,
    checksum: blob.data_ref.checksum,
  }
  if !@fs.path_exists(root + "/runs") {
    @fs.create_dir(root + "/runs")
  }
  if !@fs.path_exists(directory(root)) {
    @fs.create_dir(directory(root))
  }
  persist(root, ToJson::to_json(receipt), ".json")
}

///|
fn read_checked(root : String, id : String, suffix : String) -> Json raise {
  guard id_valid(id) else { fail("Invalid console check ID") }
  let body = @fs.read_file_to_string(directory(root) + "/" + id + suffix)
  guard digest(body) == id else { fail("Console receipt changed") }
  @json.parse(body, reject_duplicate_keys=true)
}

///|
fn read_receipt(root : String, id : String) -> (Receipt, String) raise {
  let body = read_checked(root, id, ".json")
  if body is Object(fields) && !fields.contains("evidence") {
    fields["evidence"] = Json::null()
  }
  let receipt : Receipt = @json.from_json(body)
  receipt.inventory.validate()
  guard @data.moondata_payload_uri_relative_path(receipt.raw_uri)
    is Some(relative) else {
    fail("Invalid MoonData reference")
  }
  let path = root + "/moondata/" + relative
  guard @blob.local_file_checksum(path) is Ok(checksum) &&
    checksum == receipt.checksum else {
    fail("Capture missing or changed")
  }
  // Old receipts predate the summary. Derive from the verified capture
  // without rewriting either immutable record.
  if receipt.evidence is Null {
    let evidence = input_evidence(receipt.inventory, read_events(path))
    return ({ ..receipt, evidence, }, path)
  }
  (receipt, path)
}

///|
fn read_events(path : String) -> Array[Json] raise {
  guard @json.parse(@fs.read_file_to_string(path))
    is { "events": Array(events), .. } else {
    fail("Invalid capture")
  }
  events
}

///|
/// A human observation is tied to one specific poll. Do not use the simulated
/// state after that poll as a prediction of what had already been sent.
pub fn observe(
  root : String,
  id : String,
  sequence : Int32,
  observed : String,
  recorded_ms : Int64,
) -> String raise {
  let (receipt, path) = read_receipt(root, id)
  guard ["R1", "R2"].contains(receipt.inventory.revision) &&
    ["Ready", "Enabled", "Unverified", "Blank", "Other"].contains(observed) &&
    recorded_ms >= receipt.started_ms else {
    fail("Invalid display observation")
  }
  for event in read_events(path) {
    if event
      is {
        "event": "sample",
        "sequence": seq,
        "at_ms": at,
        "sent_panel": String(expected),
        ..
      } &&
      seq == ToJson::to_json(sequence) {
      let sent_at = match event {
        { "sent_at_ms": sent, .. } => sent
        _ => Json::null()
      }
      return persist(
        root,
        {
          "check_id": ToJson::to_json(id),
          "sequence": seq,
          "at_ms": at,
          "sent_at_ms": sent_at,
          "sent": ToJson::to_json(expected),
          "observed": ToJson::to_json(observed),
          "recorded_ms": ToJson::to_json(recorded_ms),
        },
        ".panel",
      )
    }
  }
  fail("Sequence is absent from this capture")
}

///|
pub fn catalogue(root : String) -> Json raise {
  let rows : Array[Json] = []
  let panels : Array[Json] = []
  let mut damaged = 0
  if @fs.path_exists(directory(root)) {
    for file in @fs.read_dir(directory(root)) {
      try {
        if file.strip_suffix(".json") is Some(name) {
          let id = name.to_owned()
          let (receipt, _) = read_receipt(root, id)
          rows.push({
            "id": ToJson::to_json(id),
            "receipt": ToJson::to_json(receipt),
          })
        } else if file.strip_suffix(".panel") is Some(name) {
          panels.push(read_checked(root, name.to_owned(), ".panel"))
        }
      } catch {
        _ => damaged += 1
      }
    }
  }
  {
    "checks": ToJson::to_json(rows),
    "observations": ToJson::to_json(panels),
    "damaged": ToJson::to_json(damaged),
  }
}
