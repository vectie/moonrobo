///|
/// Replay a JSON event array with sample, tick, and disconnect events.
pub fn replay(source : String) -> Array[Observation] raise {
  let events : Array[Json] = @json.from_json(
    @json.parse(source, reject_duplicate_keys=true),
  )
  let console = Console::new()
  events.map(event => {
    match event {
      { "event": "sample", "at_ms": at, "report": report, .. } =>
        console.sample(@json.from_json(at), @json.from_json(report))
      { "event": "tick", "at_ms": at, .. } => console.tick(@json.from_json(at))
      { "event": "disconnect", .. } => console.disconnect()
      _ => fail("Unknown or incomplete simulation event")
    }
  })
}
