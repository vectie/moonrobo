///|
fn run() -> Unit raise {
  guard @env.args() is [_, path] else {
    fail("Usage: moon run cmd/t1_console_sim -- <replay.json>")
  }
  let events = @console.replay(@fs.read_file_to_string(path))
  println(ToJson::to_json(events).stringify(indent=2))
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
