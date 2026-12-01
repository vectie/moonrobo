///|
#derive(FromJson)
priv struct ReplayFrame {
  at_ms : Int32
  nonce : String
  reply : String
}

///|
/// Feed sampled T1B2 wire frames through the same parser and bench fixture as USB.
/// This opens no serial device and reports an offline simulation only.
pub fn replay_r2(
  capture : String,
) -> Array[@t1_console_sim.R2Observation] raise {
  let frames : Array[ReplayFrame] = @json.from_json(
    @json.parse(capture, reject_duplicate_keys=true),
  )
  let console = @t1_console_sim.Console::new()
  let observations = []
  let nonces : Set[String] = Set([])
  let mut last_sequence = -1
  let mut last_time = -1
  for frame in frames {
    guard valid_id(frame.nonce[:]) else { raise MalformedFrame }
    let sample = read_r2(frame.reply, frame.nonce)
    guard frame.at_ms >= 0 &&
      frame.at_ms >= last_time &&
      sample.sequence > last_sequence &&
      !nonces.contains(frame.nonce) else {
      raise RejectedSequence
    }
    last_time = frame.at_ms
    last_sequence = sample.sequence
    nonces.insert(frame.nonce)
    let simulated = sample.simulate(console, frame.at_ms)
    if simulated.planar.status is InvalidReport {
      raise RejectedSequence
    }
    observations.push(simulated)
  }
  observations
}
