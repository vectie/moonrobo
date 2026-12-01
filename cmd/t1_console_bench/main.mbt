///|
fn run() -> Unit raise {
  match @env.args() {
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
        "Usage: moon run cmd/t1_console_bench -- [--r2] --port <usb-cdc-path> --board-id <16 hex digits> --seconds <1..3600> | --r2-replay <capture.json>",
      )
  }
}

///|
fn main {
  run() catch {
    error => {
      eprintln(({ "error": error.to_string() } : Json).stringify())
      @env.exit(1)
    }
  }
}
