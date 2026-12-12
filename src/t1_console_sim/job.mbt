///|
/// A logical workflow fixture. The object is at x=0 and the destination
/// is at x=1000 µm. Grip state is a simulated latch, not a contact sensor.
#derive(ToJson)
pub(all) struct JobAttempt {
  scenario : String
  completed : Bool
  failure_stage : String
  stopped : Bool
  inputs : Array[Json]
  observations : Array[Observation]
}

///|
fn simulate_job(scenario : String) -> JobAttempt raise {
  let inputs : Array[Json] = []
  let send = fn(x : Int32, grip : Bool, pause : Bool) {
    let step = inputs.length()
    let event : Json = {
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
    }
    inputs.push(event)
  }
  send(0, false, false)
  send(0, false, false)
  send(0, scenario != "missed-grasp", false)
  if scenario != "missed-grasp" {
    send(500, false, false)
    if scenario == "interrupted" {
      send(0, false, true)
    } else {
      send(500, false, false)
      send(0, true, false)
    }
  }
  inputs.push({ "event": "disconnect" })
  let observations = replay(ToJson::to_json(inputs).stringify())
  let last = observations.length() - 1
  let end = observations[last]
  let previous = observations[last - 1]
  let stopped = end.status is Disconnected &&
    end.dx_um == 0 &&
    end.dy_um == 0 &&
    end.x_um == previous.x_um &&
    end.y_um == previous.y_um &&
    end.gripped == previous.gripped
  let failure_stage = if !observations[2].gripped || observations[2].x_um != 0 {
    "pick"
  } else if previous.status is Paused ||
    !observations[3].gripped ||
    end.x_um != 1000 {
    "carry"
  } else if end.gripped {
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
    inputs,
    observations,
  }
}

///|
/// Use a fresh console per scheduled attempt. Never resume an interrupted job.
pub fn pick_carry_place() -> Array[JobAttempt] raise {
  ["complete", "missed-grasp", "interrupted"].map(simulate_job)
}
