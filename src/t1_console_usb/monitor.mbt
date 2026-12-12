///|
#borrow(device)
extern "c" fn port_open(device : Bytes) -> Int32 = "t1_usb_open"

///|
extern "c" fn port_close(fd : Int32) -> Unit = "t1_usb_close"

///|
extern "c" fn monotonic_ms() -> Int64 = "t1_usb_clock"

///|
extern "c" fn port_wait(ms : Int32) -> Unit = "t1_usb_wait"

///|
extern "c" fn random_nonce() -> Bytes = "t1_usb_nonce"

///|
#borrow(nonce)
extern "c" fn port_poll(
  fd : Int32,
  nonce : Bytes,
  status : Int32,
  deadline : Int64,
) -> Int32 = "t1_usb_poll"

///|
extern "c" fn port_line(fd : Int32, deadline : Int64) -> Bytes = "t1_usb_line"

///|
fn now() -> Int64 raise BenchError {
  let value = monotonic_ms()
  if value < 0 {
    raise ClockUnavailable
  }
  value
}

///|
fn read_line(fd : Int32, deadline : Int64) -> String raise BenchError {
  match port_line(fd, deadline)[:] {
    [b'O', .. line] => {
      if now() >= deadline {
        raise ResponseTimeout
      }
      @utf8.decode_lossy(line)
    }
    [b'T'] => raise ResponseTimeout
    [b'D'] => raise LinkLost
    _ => raise MalformedFrame
  }
}

///|
/// Observe an explicitly selected USB console using the R0 simulator gate.
/// Each event is input evidence. This adapter only sends console sample polls.
pub fn monitor(
  device : String,
  board_id : String,
  seconds : Int32,
  emit : (Json) -> Unit,
  record_wire~ : Bool = false,
) -> Unit raise BenchError {
  monitor_protocol(device, board_id, seconds, emit, record_wire~, r2=false)
}

///|
/// Read the R2 handset's four axes and 15 controls. Output is input evidence.
pub fn monitor_r2(
  device : String,
  board_id : String,
  seconds : Int32,
  emit : (Json) -> Unit,
  record_wire~ : Bool = false,
) -> Unit raise BenchError {
  monitor_protocol(device, board_id, seconds, emit, record_wire~, r2=true)
}

///|
fn monitor_protocol(
  device : String,
  board_id : String,
  seconds : Int32,
  emit : (Json) -> Unit,
  record_wire~ : Bool,
  r2~ : Bool,
) -> Unit raise BenchError {
  if !valid_id(board_id[:]) {
    raise InvalidBoardId
  }
  if seconds < 1 || seconds > 3600 {
    raise InvalidDuration
  }
  let fd = port_open(@utf8.encode(device))
  if fd < 0 {
    raise InvalidPort
  }
  defer port_close(fd)
  let console = @t1_console_sim.Console::new()
  let start = now()
  let stop = start + seconds.to_int64() * 1000
  let failure = try {
    let hello = read_line(fd, start + 2000)
    if record_wire {
      emit({ "event": "hello", "reply": ToJson::to_json(hello) })
    }
    check_hello(
      hello,
      board_id,
      prefix=if r2 { "T1B2 HELLO " } else { "T1B1 HELLO " },
    )
    emit({ "event": "attached", "board_id": board_id })
    for next = now(); next < stop; {
      let remaining = next - now()
      if remaining > 0 {
        port_wait(remaining.to_int())
        continue next
      }
      let sent = now()
      if sent >= stop {
        break
      }
      let at = (sent - start).to_int()
      let previous = console.tick(at).status
      let indicator = match previous {
        TimedOut => raise ResponseTimeout
        Ready => b'R'
        Enabled => b'E'
        _ => b'U'
      }
      let nonce = random_nonce()
      if nonce.length() != 16 {
        raise EntropyUnavailable
      }
      let deadline = sent + 60
      let result = port_poll(fd, nonce, indicator.to_int(), deadline)
      if result == 0 {
        raise ResponseTimeout
      }
      if result < 0 {
        raise LinkLost
      }
      let line = read_line(fd, deadline)
      let echo = @utf8.decode_lossy(nonce[:])
      let at = (now() - start).to_int()
      let sent_panel = match previous {
        Ready => "Ready"
        Enabled => "Enabled"
        _ => "Unverified"
      }
      if record_wire {
        emit({
          "event": "wire",
          "at_ms": ToJson::to_json(at),
          "nonce": ToJson::to_json(echo),
          "reply": ToJson::to_json(line),
        })
      }
      let (observed, fields) = if r2 {
        let sample = read_r2(line, echo)
        let simulated = sample.simulate(console, at)
        (
          simulated.planar,
          {
            "sequence": ToJson::to_json(sample.sequence),
            "x": ToJson::to_json(sample.x),
            "y": ToJson::to_json(sample.y),
            "wrist_x": ToJson::to_json(sample.wrist_x),
            "wrist_y": ToJson::to_json(sample.wrist_y),
            "raw_axes": ToJson::to_json(sample.raw_axes),
            "buttons": ToJson::to_json(sample.buttons),
            "simulation": ToJson::to_json(simulated),
          },
        )
      } else {
        let sample = decode_sample(line, echo)
        (
          console.sample(at, sample.report),
          {
            "sequence": ToJson::to_json(sample.report.sequence),
            "x": ToJson::to_json(sample.report.x),
            "y": ToJson::to_json(sample.report.y),
            "adc_x": ToJson::to_json(sample.adc_x),
            "adc_y": ToJson::to_json(sample.adc_y),
            "enable": ToJson::to_json(sample.report.enable),
            "grip": ToJson::to_json(sample.report.grip),
          },
        )
      }
      if observed.status is InvalidReport {
        raise RejectedSequence
      }
      if observed.status is TimedOut {
        raise ResponseTimeout
      }
      if record_wire {
        fields["sent_panel"] = ToJson::to_json(sent_panel)
        fields["sent_at_ms"] = ToJson::to_json((sent - start).to_int())
      }
      fields["event"] = Json::string("sample")
      fields["at_ms"] = ToJson::to_json(at)
      fields["status"] = ToJson::to_json(observed.status)
      emit(Json::object(fields))
      continue sent + 20
    }
    emit({ "event": "closed", "status": "Disarmed" })
    None
  } catch {
    error => Some(error)
  }
  if failure is Some(error) {
    emit({ "event": "fault", "reason": "\{Repr(error)}", "status": "Inhibited" })
    raise error
  }
}
