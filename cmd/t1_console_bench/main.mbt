///|
async fn run() -> Unit {
  match @env.args() {
    [_, "--record", root, config] => record(root, config)
    [_, "--observe", root, id, sequence, observed] =>
      println(
        @console_check.observe(
          root,
          id,
          @string.parse_int(sequence),
          observed,
          @async.now(),
        ),
      )
    [_, "--r2-replay", capture] => {
      let poses = @t1_console_usb.replay_r2(@fs.read_file_to_string(capture))
      let result : Json = {
        "source": "offline-replay",
        "simulation": ToJson::to_json(poses),
      }
      println(result.stringify(indent=2))
    }
    [_, "--r2", "--port", port, "--board-id", board_id, "--seconds", duration] =>
      @t1_console_usb.monitor_r2(port, board_id, @string.parse_int(duration), event => {
        println(event.stringify())
      })
    [_, "--port", port, "--board-id", board_id, "--seconds", duration] =>
      @t1_console_usb.monitor(port, board_id, @string.parse_int(duration), event => {
        println(event.stringify())
      })
    _ =>
      fail(
        "Usage: moon run cmd/t1_console_bench -- [--r2] --port <usb-cdc-path> --board-id <16 hex digits> --seconds <1..3600> | --r2-replay <capture.json> | --record <book> <inventory.json> | --observe <book> <check-id> <sequence> <panel>",
      )
  }
}

///|
async fn main {
  run() catch {
    error => {
      eprintln(({ "error": error.to_string() } : Json).stringify())
      @env.exit(1)
    }
  }
}

///|
async fn record(root : String, config : String) -> Unit {
  let input : @console_check.Inventory = @json.from_json(
    @json.parse(@fs.read_file_to_string(config), reject_duplicate_keys=true),
  )
  input.validate()
  guard @fs.path_exists(root + "/robot.json") else {
    fail("Select an existing RoboBook")
  }
  let events = []
  let emit = fn(event : Json) {
    events.push(event)
    if event is { "event": "sample", .. } {
      println(event.stringify())
    }
  }
  let usb = inspect_port(input)
  emit(usb)
  let start = @async.now()
  let reason = if input.enumeration != "present" {
    input.enumeration
  } else if input.revision == "unknown" {
    "unknown-revision"
  } else if usb is { "status": "mismatch", .. } {
    "wrong-device"
  } else if usb is { "status": "absent", .. } {
    "absent"
  } else {
    try {
      if input.revision == "R1" {
        @t1_console_usb.monitor(
          input.port,
          input.board_id,
          input.seconds,
          emit,
          record_wire=true,
        )
      } else {
        @t1_console_usb.monitor_r2(
          input.port,
          input.board_id,
          input.seconds,
          emit,
          record_wire=true,
        )
      }
      if events.any(e => e is { "event": "sample", .. }) {
        "closed"
      } else {
        "no-samples"
      }
    } catch {
      error => "\{Repr(error)}"
    }
  }
  let id = @console_check.save(root, input, start, reason, events)
  println(
    (
      {
        "check_id": ToJson::to_json(id),
        "terminal": ToJson::to_json(reason),
        "started_ms": ToJson::to_json(start),
      } : Json).stringify(),
  )
  if reason != "closed" {
    fail("Console input not confirmed: " + reason)
  }
}
