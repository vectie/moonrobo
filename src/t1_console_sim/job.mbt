///|
/// Kinematic tabletop fixture. Contact occurs only on closure inside the
/// capture window. Height measures clearance above the supporting table.
#derive(Debug, Eq, ToJson)
pub(all) struct ObjectObservation {
  x_um : Int32
  y_um : Int32
  z_um : Int32
  contact : Bool
  supported : Bool
}

///|
/// Each input has a gripper observation and a separate object observation.
/// A disconnect preserves a suspended load until supervised recovery.
#derive(ToJson)
pub(all) struct JobAttempt {
  scenario : String
  completed : Bool
  failure_stage : String
  stopped : Bool
  recovery_required : Bool
  inputs : Array[Json]
  observations : Array[Observation]
  object_trace : Array[ObjectObservation]
}

///|
fn ObjectObservation::step(
  self : ObjectObservation,
  hand : Observation,
  was_closed : Bool,
) -> ObjectObservation {
  guard hand.status is Enabled else { return self }
  if self.contact {
    // While held, the object keeps its offset from the gripper. On
    // release it settles on the table within one 20 ms sample.
    {
      x_um: self.x_um + hand.dx_um,
      y_um: self.y_um + hand.dy_um,
      z_um: if hand.gripped {
        200
      } else {
        0
      },
      contact: hand.gripped,
      supported: !hand.gripped,
    }
  } else if !was_closed &&
    hand.gripped &&
    (self.x_um - hand.x_um).abs() <= 100 &&
    (self.y_um - hand.y_um).abs() <= 100 {
    { ..self, z_um: 200, contact: true, supported: false, }
  } else {
    self
  }
}

///|
fn ObjectObservation::lifted(self : ObjectObservation) -> Bool {
  self.contact && !self.supported && self.z_um > 0
}

///|
fn ObjectObservation::at_goal(self : ObjectObservation) -> Bool {
  (self.x_um - 1000).abs() <= 100 && self.y_um.abs() <= 100
}

///|
/// Score the evidence independently of the scenario name. Missing object
/// observations cannot establish a successful pick, placement or stop.
fn assess_job(
  scenario : String,
  inputs : Array[Json],
  observations : Array[Observation],
  object_trace : Array[ObjectObservation],
) -> JobAttempt {
  let last = observations.length() - 1
  let known = last >= 3 &&
    inputs.length() == observations.length() &&
    object_trace.length() == observations.length()
  let stopped = known &&
    observations[last].status is Disconnected &&
    observations[last] ==
    { ..observations[last - 1], status: Disconnected, dx_um: 0, dy_um: 0, } &&
    object_trace[last] == object_trace[last - 1]
  let failure_stage = if !known {
    "unknown"
  } else if !object_trace[2].lifted() {
    "pick"
  } else if !object_trace.any(frame => frame.lifted() && frame.at_goal()) {
    "carry"
  } else if !object_trace[last].at_goal() ||
    !object_trace[last].supported ||
    object_trace[last].z_um != 0 ||
    object_trace[last].contact ||
    observations[last].gripped {
    "place"
  } else if !stopped {
    "stop"
  } else {
    ""
  }
  {
    scenario,
    completed: failure_stage == "",
    failure_stage,
    stopped,
    recovery_required: !stopped ||
    !object_trace[last].supported ||
    object_trace[last].contact,
    inputs,
    observations,
    object_trace,
  }
}

///|
fn simulate_job(
  scenario : String,
  start_x_um : Int32,
  interrupt~ : Bool = false,
) -> JobAttempt raise {
  let inputs : Array[Json] = []
  let observations : Array[Observation] = []
  let trace : Array[ObjectObservation] = []
  let console = Console::new()
  let mut object : ObjectObservation = {
    x_um: start_x_um,
    y_um: 0,
    z_um: 0,
    contact: false,
    supported: true,
  }
  let record = fn(event : Json) raise {
    let was_closed = console.gripped
    let hand = console.apply_event(event)
    object = object.step(hand, was_closed)
    inputs.push(event)
    observations.push(hand)
    trace.push(object)
  }
  let send = fn(x : Int32, grip : Bool, pause : Bool) raise {
    let step = inputs.length()
    record({
      "event": "sample",
      "at_ms": ToJson::to_json(step * 20),
      "report": {
        "sequence": ToJson::to_json(step),
        "x": ToJson::to_json(x),
        "y": 0,
        "grip": ToJson::to_json(grip),
        "enable": ToJson::to_json(step > 0),
        "pause": ToJson::to_json(pause),
      },
    })
  }
  send(0, false, false)
  send(0, false, false)
  send(0, true, false)
  if object.lifted() {
    send(500, false, false)
    if interrupt {
      send(0, false, true)
    } else {
      send(500, false, false)
      send(0, true, false)
    }
  }
  record({ "event": "disconnect" })
  assess_job(scenario, inputs, observations, trace)
}

///|
/// Compare identical grasp inputs with the object in reach and just outside
/// the jaws. Use a fresh console for every attempt, including interruption.
///
/// ```mbt check
/// test {
///   let jobs = @t1_console_sim.pick_carry_place()
///   assert_true(jobs[0].completed)
///   assert_eq(jobs[1].failure_stage, "pick")
///   assert_true(jobs[2].recovery_required)
/// }
/// ```
pub fn pick_carry_place() -> Array[JobAttempt] raise {
  [
    simulate_job("complete", 0),
    simulate_job("missed-grasp", 250),
    simulate_job("interrupted", 0, interrupt=true),
  ]
}
