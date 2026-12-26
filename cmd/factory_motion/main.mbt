///|
fn run() -> Unit raise {
  guard @env.args()[1:] is [path] else {
    fail(
      "Usage: moon run cmd/factory_motion --target native -- <factory-job.json>",
    )
  }
  let data = @fs.read_file_to_string(path)
  guard data.length() <= 262144 else { fail("Oversized job") }
  let job = @json.parse(data, reject_duplicate_keys=true)
  println(@motion.evaluate(job).stringify())
}

///|
fn main {
  run() catch {
    error => {
      let result : Json = { "error": error.to_string(), "released": false }
      println(result.stringify())
      @env.exit(1)
    }
  }
}
