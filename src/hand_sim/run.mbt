///|
fn pixel_json(point : (Double, Double)?) -> Json {
  match point {
    Some(p) => Json(p)
    None => Json::null()
  }
}

///|
/// Ideal position tracking, with the previous sample fed back to the
/// shared session. Project the FK result, never the desired pixel.
fn[R : @body.Kinematics] trial(
  body : @body.Body,
  rig : R,
  initial : Array[Double],
  left : Bool,
  slow~ : Bool = false,
) -> Json raise {
  let side = if left { "left" } else { "right" }
  let task = body.platform + " " + side
  let mut planned : @body.LookAtHand? = None
  let session = @body.Session::begin(
    0L,
    initial,
    settle_ms=500L,
    band_rad=0.0001,
    prepare=(_, settled) => {
      guard body.look_at_hand(rig, settled, left, slow~) is Some(plan) else {
        fail("cannot center \{task} in the front camera")
      }
      planned = Some(plan)
      plan.motion()
    },
  )
  let mut q = initial.copy()
  let mut origin = 0
  let mut first_visible : Int32? = None
  let mut dwell_samples = 0
  let mut peak : Json = Json::null()
  let mut moved : Array[String] = []
  let trace : Array[Json] = []
  let active = [
    "shoulder_pitch", "shoulder_yaw", "elbow_pitch", "forearm_rotation",
  ].map(suffix => side + "_" + suffix)
  for step in 1..<=1620 {
    let ms = step * 20
    match session.tick(ms.to_int64(), q) {
      Reference(target) => q = target
      Release(Completed) => {
        guard first_visible is Some(entry_ms) &&
          session.released() is Finished(Completed) &&
          dwell_samples == 50 &&
          moved.length() == 4 &&
          q == initial else {
          fail("incomplete simulated cycle for \{task}")
        }
        return {
          "platform": Json(body.platform),
          "side": Json(side),
          "hold_ms": Json(origin),
          "total_ms": Json(ms),
          "front_entry_ms_from_lift": Json(entry_ms),
          "centered_dwell_samples": Json(dwell_samples),
          "moving_joints": Json(moved),
          "peak": peak,
          "other_joints_held": true,
          "returned_to_start": true,
          "software_released": true,
          "trace": Json(trace),
        }
      }
      _ => fail("unexpected session outcome for \{task}")
    }
    guard planned is Some(plan) else { continue }
    if origin == 0 {
      origin = ms
    }
    let tick = (ms - origin) / 20
    if tick > plan.last() {
      continue
    }
    for i, j in body.joints {
      if !active.contains(j.name) && q[i] != initial[i] {
        fail("held axis changed at \{task} tick \{tick}: \{j.name}")
      }
    }
    guard rig.preview(q, {}, left) is Some(pose) &&
      rig.cameras(q) is Some([front, .. others]) else {
      fail("incomplete forward kinematics at \{task} tick \{tick}")
    }
    let visible = front.in_frame(pose.wrist) && front.in_frame(pose.point)
    if visible && first_visible is None {
      first_visible = Some(tick * 20)
    }
    let center = front.hand(pose)
    if tick >= plan.rise_ticks && tick < plan.rise_ticks + 50 {
      guard visible &&
        center is Some((u, v)) &&
        (u - front.cx) * (u - front.cx) + (v - front.cy) * (v - front.cy) <= 4 else {
        fail("lost target during dwell at \{task} tick \{tick}")
      }
      dwell_samples += 1
    }
    if tick == plan.rise_ticks {
      moved = active.filter(name => {
        let i = body.index(name).unwrap()
        q[i] != initial[i]
      })
      let elbow = body.index(side + "_elbow_pitch").unwrap()
      peak = {
        "center_px": pixel_json(center),
        "elbow_deg": Json(q[elbow] * 180 / @math.PI),
        "optical_frames": Json([front, ..others]),
        "front_fov_deg": Json(front.fov_deg()),
      }
    }
    trace.push({
      "ms": Json(tick * 20),
      "q_rad": Json(q),
      "wrist_px": pixel_json(front.pixel(pose.wrist)),
      "tip_px": pixel_json(front.pixel(pose.point)),
      "in_frame": Json(visible),
    })
  }
  fail("unfinished simulated session for \{task}")
}

///|
/// Simulate both arms of the packaged bodies, or the slow E1 right-hand
/// action from a measured 23-position row in SDK order.
pub fn look_at_hand(e1_right_from? : Array[Double]) -> Json raise {
  let assets = "ui/rabbita-cockpit/public/e1/assets/"
  let e1 = @body.e1()
  let xml = @fs.read_file_to_string(assets + "scene.xml")
  let (bodies, runs) = match e1_right_from {
    Some(start) => {
      guard start.length() == e1.joints.length() else {
        fail("expected 23 E1 positions in SDK order")
      }
      let rig = @hand.SdkRig::load(xml)
      ([e1], [trial(e1, rig, start, false, slow=true)])
    }
    None => {
      let first = E1::load(
        e1,
        xml,
        @json.parse(@fs.read_file_to_string(assets + "manifest.json")),
      )
      let t1 = "examples/vectie-t1/model/"
      let second = T1::load(
        @fs.read_file_to_string(t1 + "upper-body-r01.urdf"),
        @json.parse(@fs.read_file_to_string(t1 + "pose.json")),
      )
      let runs : Array[Json] = []
      for left in [true, false] {
        runs.push(trial(e1, first.rig, first.start, left))
        runs.push(trial(second.body, second, second.start, left))
      }
      ([e1, second.body], runs)
    }
  }
  {
    "format": "moonrobo.look-at-hand.simulation.v1",
    "physical_output": false,
    "simulation": "kinematic",
    "visibility": "two projected endpoints, no occlusion test",
    "tick_ms": 20,
    "bodies": Json(bodies),
    "runs": Json(runs),
  }
}
