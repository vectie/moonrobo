///|
/// Before the stationary check, the existing owner still controls the E1.
/// A boundary is a recovery goal, never a replacement for encoder feedback.
priv struct RangeRecovery {
  fold_deg : Double
  mut previous : @ankle.Packet?
  mut pending : Array[Int32]
  mut first_request : Json?
}

///|
fn RangeRecovery::new(fold_deg~ : Double = 0.0) -> RangeRecovery {
  { fold_deg, previous: None, pending: [], first_request: None, }
}

///|
priv enum RangeStep {
  AwaitRange
  BeginStationary(@ankle.Packet)
}

///|
/// The caller only supplies pre-ownership samples. Once the stationary
/// window begins its detector owns continuity and ankle confirmation.
fn RangeRecovery::observe(
  self : RangeRecovery,
  p : @ankle.Packet,
  now_ms : Int64,
  startup_origin : Int64,
) -> RangeStep raise {
  guard now_ms >= startup_origin && now_ms - startup_origin <= 10000L else {
    let slots = self.pending.map(i => i.to_string()).join(", ")
    fail("range recovery timed out, still outside at slots \{slots}")
  }
  let age = now_ms - p.arrival_ns / 1000000L
  guard age >= 0L && age <= 40L else {
    fail("stale telemetry during range recovery")
  }
  if @ankle.status_check(p) is Stop(reason, slot) {
    fail("\{reason} slot \{slot}")
  }
  if self.previous is Some(prev) {
    guard p.seq > prev.seq &&
      p.source_ns > prev.source_ns &&
      p.arrival_ns > prev.arrival_ns &&
      p.source_ns - prev.source_ns <= 40000000L &&
      p.arrival_ns - prev.arrival_ns <= 40000000L else {
      fail("packet continuity lost during range recovery")
    }
  }
  let nearest = @e1_pose.left_arm_ready_rad(
    p.q[:@e1_pose.JOINT_COUNT],
    fold_deg=self.fold_deg,
  )
  let outside = []
  for slot, angle in nearest {
    if angle != p.q[slot] {
      outside.push(slot)
    }
  }
  self.previous = Some(p)
  self.pending = outside
  if outside.is_empty() {
    return BeginStationary(p)
  }
  if self.first_request is None {
    let changes : Array[Json] = outside.map(i => {
      "slot": Json(i),
      "from_deg": Json(p.q[i] / @e1_pose.RAD_PER_DEG),
      "to_deg": Json(nearest[i] / @e1_pose.RAD_PER_DEG),
    })
    self.first_request = Some({
      "phase": "await-range",
      "sequence": Json(p.seq),
      "changes": Json(changes),
      "motor_targets_sent": 0,
    })
  }
  AwaitRange
}

///|
/// Keep recovery diagnostics off stdout. That pipe feeds the motor sender.
async fn await_sdk_range(
  first : @ankle.Packet,
  startup_origin : Int64,
  fold_deg~ : Double,
) -> (@ankle.Packet, Json, Int32) {
  let recovery = RangeRecovery::new(fold_deg~)
  let mut p = first
  let mut waiting_packets = 0
  let log : &@io.Writer = @stdio.stderr
  for ;; {
    let now = @env.now().reinterpret_as_int64()
    match recovery.observe(p, now, startup_origin) {
      BeginStationary(measured) => {
        guard recovery.first_request is Some(request) else {
          return (measured, Json::null(), 0)
        }
        let report : Json = {
          "request": request,
          "returned_at_sequence": Json(measured.seq),
        }
        log.write(report.stringify() + "\n")
        return (measured, report, waiting_packets)
      }
      AwaitRange => {
        if waiting_packets == 0 {
          log.write(recovery.first_request.unwrap().stringify() + "\n")
        }
        waiting_packets += 1
        let (next, _) = @async.with_timeout(40, read_status)
        p = next
      }
    }
  }
}
