///|
priv enum Motion {
  FreeReach(ShadowPath)
  Flex(ElbowTrial)
  Look(LookAtHand, V)
  Slide(PushTrial)
}

///|
/// All simulations share a 20 ms timeline. The elbow profile
/// has recorded reference timing. Reach and slide use rehearsal timing.
fn Motion::last(self : Motion) -> Int32 {
  match self {
    FreeReach(_) => 200
    Flex(_) => 925
    Look(trial, _) => trial.last()
    Slide(trial) => trial.block.length() - 1
  }
}

///|
fn Observation::pause_motion(self : Observation) -> Unit {
  guard self.shadow is Some(s) && s.timer != 0 else { return }
  invoke(global_value("cancelAnimationFrame"), [v(s.timer)]) |> ignore
  s.timer = 0
  write(self.at("run"), "Play from start")
}

///|
fn Observation::run_motion(self : Observation) -> Unit {
  guard self.shadow is Some(s) && s.path is Some(path) else { return }
  if s.timer != 0 {
    self.pause_motion()
    self.step_shadow(0)
    return
  }
  let last = path.last()
  let start = observation_now()
  let mut shown = -1
  fn tick(now : Double) -> Unit {
    guard self.active() else { return }
    let step = ((now - start) / 20.0).to_int().clamp(min=0, max=last)
    if step != shown {
      self.step_shadow(step)
      shown = step
    }
    if step == last {
      self.pause_motion()
    } else {
      s.timer = @host.number(
        invoke(global_value("requestAnimationFrame"), [v(tick)]),
      ).to_int()
    }
  }
  write(self.at("run"), "Stop simulation")
  tick(start)
}

///|
fn Observation::show_motion(
  self : Observation,
  shadow : Shadow,
  path : Motion,
  tick : Int32,
) -> Unit {
  shadow.path = Some(path)
  put(self.at("step"), "max", v(path.last())) |> ignore
  put(self.at("path"), "hidden", v(false)) |> ignore
  put(self.at("reach-stats"), "hidden", v(!(path is FreeReach(_)))) |> ignore
  put(self.at("push-stats"), "hidden", v(!(path is Slide(_)))) |> ignore
  self.step_shadow(tick)
}

///|
fn Observation::step_shadow(self : Observation, step : Int32) -> Unit {
  guard self.shadow is Some(s) && s.path is Some(path) else { return }
  let (sample, phase, target) = match path {
    Look(trial, _) => {
      guard trial.pose(s.rig, step) is Some(pose) else { return }
      let pixel = match trial.camera.hand(pose) {
        Some((x, y)) if x >= 0 && x < 640 && y >= 0 && y < 480 =>
          "(" + fixed(x, 0) + ", " + fixed(y, 0) + ") px"
        _ => "—"
      }
      write(self.at("coords"), pixel)
      let phase = if step == 0 || step == path.last() {
        "Measured pose"
      } else if step < trial.rise_ticks {
        "Raise hand"
      } else if step <= trial.last() - trial.rise_ticks {
        "Look at hand"
      } else {
        "Return"
      }
      (pose, phase, None)
    }
    FreeReach(reach) => {
      let phase = if step == 0 || step == 200 {
        "Measured pose"
      } else if step < 100 {
        "Approach"
      } else if step == 100 {
        "Reach"
      } else {
        "Return"
      }
      let left = @host.text(self.at("side"), "value") == "left"
      guard s.rig.between(
          reach.sample(step / 5),
          reach.sample((step + 4) / 5),
          step % 5,
          left,
        )
        is Some(pose) else {
        return
      }
      (pose, phase, Some(reach.target))
    }
    Slide(trial) => {
      guard s.guide is Some(view) else { return }
      self.display_block(view, trial, step)
      (trial.pose(step), trial.phase(step), None)
    }
    Flex(trial) => {
      guard trial.pose(s.rig, step) is Some(pose) else { return }
      write(
        self.at("coords"),
        degrees(trial.baseline[trial.column]) +
        " → " +
        degrees(pose.row[trial.column]),
      )
      (pose, elbow_phase(step), None)
    }
  }
  put(s.markers.mark, "visible", v(target is Some(_))) |> ignore
  if target is Some(p) {
    call_void(prop(s.markers.mark, "position"), "set", [v(p.x), v(p.y), v(p.z)])
  }
  put(s.markers.tip, "visible", v(true)) |> ignore
  let p = sample.point
  call_void(prop(s.markers.tip, "position"), "set", [v(p.x), v(p.y), v(p.z)])
  call_void(self.viewer, "pose", [v(FixedArray::makei(30, i => sample.row[i]))])
  if path is Look(_, camera) {
    put(s.markers.tip, "visible", v(false)) |> ignore
    self.draw_hand(camera)
    put(s.markers.tip, "visible", v(true)) |> ignore
  }
  call_void(self.viewer, "render", [])
  write(self.at("phase"), phase)
  let last = path.last()
  write(
    self.at("clock"),
    fixed((step * 20).to_double() / 1000, 2) +
    " / " +
    fixed((last * 20).to_double() / 1000, 1) +
    " s",
  )
  put(self.at("step"), "value", v(step)) |> ignore
}

///|
fn Observation::select_motion(self : Observation) -> Unit {
  guard self.shadow is Some(s) && self.row is Some(row) else { return }
  self.request += 1
  self.measured(s)
  let task = @host.text(self.at("task"), "value")
  let left = @host.text(self.at("side"), "value") == "left"
  for id in ["board", "instructions", "import"] {
    put(self.at(id), "hidden", v(task != "reach")) |> ignore
  }
  put(self.at("problem"), "hidden", v(true)) |> ignore
  put(self.at("block-label"), "hidden", v(task != "push")) |> ignore
  put(self.at("rise-label"), "hidden", v(task != "look")) |> ignore
  if task == "look" {
    let slow = @host.text(self.at("rise"), "value") == "slow"
    write(self.at("source"), "Simulated hand center · estimated D455 mount")
    guard s.rig.look_at_hand(row[:].to_owned(), left, slow~) is Some(trial) else {
      write(self.at("problem"), "Cannot center the hand from this pose.")
      put(self.at("problem"), "hidden", v(false)) |> ignore
      return
    }
    self.show_eye(true)
    self.show_motion(
      s,
      Look(trial, trial.camera.view(self.rend)),
      trial.last() / 2,
    )
    return
  }
  if task == "push" {
    self.preview_push(s, row[:].to_owned(), left)
    return
  }
  if task == "elbow" {
    write(
      self.at("source"),
      if left {
        "Left elbow · supported profile"
      } else {
        "Right elbow · mirrored simulation"
      },
    )
    guard s.rig.elbow_trial(row[:].to_owned(), left, self.fold_curve)
      is Some(trial) else {
      let angle = row[elbow_column(self.names, left)]
      write(self.at("coords"), fixed(angle * 180 / @math.PI, 3) + "°")
      write(
        self.at("problem"),
        "This 5° fold exceeds the joint limits. Choose another arm or frame.",
      )
      put(self.at("problem"), "hidden", v(false)) |> ignore
      return
    }
    self.show_motion(s, Flex(trial), 0)
    return
  }
  s.plane = practice_plane()
  write(self.at("source"), "Virtual target plane · 350 mm forward")
  put(self.at("board"), "className", v("e1-practice")) |> ignore
  self.pick(if left { 170 } else { 469 }, 290)
}
