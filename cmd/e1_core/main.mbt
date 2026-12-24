///|
extern "c" fn monotonic_ms() -> Int64 = "moonrobo_e1_monotonic_ms"

///|
extern "c" fn sleep_ms(ms : Int32) -> Int32 = "moonrobo_e1_sleep_ms"

///|
fn roll_deg(q : Array[Double]) -> Json {
  Json([q[1] / @pose.RAD_PER_DEG, q[12] / @pose.RAD_PER_DEG])
}

///|
fn log_event(event : Json) -> Unit {
  println(event.stringify())
}

///|
fn phase_name(phase : @control.Phase) -> String {
  match phase {
    Hold => "hold"
    ReturnRoll => "return-roll"
    Confirm => "confirm"
    Releasing => "releasing"
    Released => "released"
  }
}

///|
fn run_bench(scenario : String, snapshot : String?) -> Unit raise {
  let initial = match snapshot {
    Some(text) => @sdk_e1.measured_pose_rad(@json.parse(text))
    None => default_pose()
  }
  let board : Bench = {
    feedback: initial.copy(),
    owned: true,
    blocked: scenario == "blocked",
  }
  let session = @control.Session::begin(
    0L,
    board.feedback,
    settle_ms=500L,
    band_rad=0.0001,
  )
  let origin = monotonic_ms()
  guard origin >= 0L else { fail("monotonic clock unavailable") }
  log_event({
    "kind": "session",
    "version": 1,
    "board": "software",
    "scenario": Json(scenario),
    "physical_output": false,
    "opening": if snapshot is Some(_) {
      "snapshot"
    } else {
      "fixture"
    },
    "initial_roll_deg": roll_deg(initial),
    "joints": Json(initial.length()),
  })
  let mut prior = 0L
  let mut max_gap = 0L
  let mut next = 20L
  let mut prior_phase : @control.Phase? = None
  let mut samples = 0
  let mut started : Int64? = None
  let mut duration : Int32? = None
  let mut max_other_change = 0.0
  let mut report_at = 0L
  for ;; {
    let clock = monotonic_ms()
    guard clock >= origin else { fail("monotonic clock unavailable") }
    let now = clock - origin
    if now < next {
      guard sleep_ms((next - now).to_int()) == 0 else { fail("sleep failed") }
      continue
    }
    // Anchor the 20 ms cadence to the actual start of the return. A late
    // hold tick must not add a whole extra period at the end of ten seconds.
    let anchor = started.unwrap_or(0L)
    next = anchor + ((now - anchor) / 20L + 1L) * 20L
    samples += 1
    max_gap = max_gap.max(now - prior)
    prior = now
    let output = if (scenario == "stop" && now >= 1600L) || now >= 13000L {
      session.stop()
    } else {
      session.tick(now, board.feedback)
    }
    match output {
      Reference(q) => {
        let phase = session.phase()
        if phase == ReturnRoll && started is None {
          started = Some(now)
          next = now + 20L
        }
        if phase == Confirm && duration is None && started is Some(t) {
          duration = Some((now - t).to_int())
        }
        for i, angle in q {
          if i != 1 && i != 12 {
            max_other_change = max_other_change.max((angle - initial[i]).abs())
          }
        }
        if prior_phase != Some(phase) || now >= report_at {
          log_event({
            "kind": "feedback",
            "phase": Json(phase_name(phase)),
            "elapsed_ms": Json(now.to_int()),
            "reference_roll_deg": roll_deg(q),
            "observed_roll_deg": roll_deg(board.feedback),
          })
          prior_phase = Some(phase)
          report_at = now + 500L
        }
        board.apply(phase, now, q)
      }
      Release(reason) => {
        log_event({
          "kind": "release-request",
          "elapsed_ms": Json(now.to_int()),
        })
        board.release()
        guard !board.owned &&
          session.released() is Finished(done) &&
          done == reason else {
          fail("bench release failed")
        }
        log_event({
          "kind": "result",
          "phase": Json(phase_name(session.phase())),
          "outcome": match reason {
            Completed => "completed"
            Stopped => "stopped"
            FeedbackLost => "feedback-lost"
          },
          "elapsed_ms": Json(now.to_int()),
          "ticks": Json(samples),
          "max_tick_gap_ms": Json(max_gap.to_int()),
          "return_ms": match duration {
            Some(ms) => Json(ms)
            None => Json::null()
          },
          "final_feedback_roll_deg": roll_deg(board.feedback),
          "max_other_reference_change_rad": Json(max_other_change),
          "software_released": true,
          "physical_output": false,
        })
        guard max_other_change == 0.0 &&
          (match scenario {
            "normal" => reason == Completed
            "stop" => reason == Stopped && prior_phase == Some(ReturnRoll)
            _ => reason == Stopped && prior_phase == Some(Confirm)
          }) else {
          fail("unexpected bench outcome")
        }
        break
      }
      Finished(_) => fail("unexpected release acknowledgement")
    }
  }
}

///|
fn main {
  let args = @env.args()[1:]
  match args {
    [command, xml] if command == "look-left-live" ||
      command == "look-right-live" =>
      send_hand_references(xml, right=command == "look-right-live") catch {
        err => {
          log_event({ "kind": "stop", "reason": Json(err.to_string()) })
          @env.exit(1)
        }
      }
    ["look-left-references", xml, receipt] =>
      write_left_references(xml, receipt) catch {
        err => {
          eprintln("E1 left-hand references failed: \{err}")
          @env.exit(1)
        }
      }
    ["joint-log", receipt] =>
      println(joint_log(@json.parse(receipt))) catch {
        err => {
          println("E1 joint log failed: \{err}")
          @env.exit(1)
        }
      }
    ["hold-reference"] | ["arm-return"] =>
      try {
        if args[0] == "arm-return" {
          run_arm_return()
        } else {
          read_hold_opening()
        }
      } catch {
        err => {
          log_event({ "kind": "error", "reason": Json("\{err}") })
          @env.exit(1)
        }
      }
    ["bench", "look-left", xml, snapshot]
    | ["bench", "look-left", "--nearest", xml, snapshot] =>
      try {
        let rig = @hand.SdkRig::load(xml)
        let frame = @json.parse(snapshot)
        let q = @sdk_e1.measured_pose_rad(frame)
        if args.length() == 5 {
          log_event(nearest_left_report(rig, q, frame))
        } else {
          log_event(left_hand_bench(rig, q))
        }
      } catch {
        err => {
          println("E1 bench failed: \{err}")
          @env.exit(1)
        }
      }
    ["observe"] | ["observe", "--left-hand", _] =>
      observe(args.get(2)) catch {
        err => {
          log_event({
            "kind": "error",
            "reason": Json("\{err}"),
            "physical_output": false,
          })
          @env.exit(1)
        }
      }
    ["bench", "normal" | "stop" | "blocked" as scenario, .. rest] if rest.length() <=
      1 =>
      run_bench(scenario, rest.get(0)) catch {
        err => {
          println("E1 bench failed: \{err}")
          @env.exit(1)
        }
      }
    _ => {
      println(
        "usage: e1_core look-left-live|look-right-live MJCF | look-left-references MJCF RECEIPT | joint-log RECEIPT | hold-reference | arm-return | observe [--left-hand MJCF] | bench normal|stop|blocked [snapshot-json] | bench look-left [--nearest] MJCF snapshot-json",
      )
      @env.exit(2)
    }
  }
}
