///|
// The ordinary operator run needs no camera. For a live or saved capture,
// check a named joint against the exact paired record served by the host.
async fn verify_e1_observation(
  page : V,
  click : V,
  fits : V,
  check : V,
) -> Unit {
  let env = prop(global_value("process"), "env")
  let frame = @host.text(env, "MOONROBO_VERIFY_FRAME")
  guard frame != "" else { return }
  fn at(selector : String) -> V {
    call(page, "locator", [v(selector)])
  }
  async fn press(selector : String) -> Unit {
    wait(() => invoke(click, [v(selector)])) |> ignore
  }
  async fn seek(id : String) -> Unit {
    wait(() => call(at("#e1-obs-time"), "fill", [v(id)])) |> ignore
    wait(() => call(at("#e1-obs-image[src$='/\{id}.jpg']"), "waitFor", []))
    |> ignore
  }
  fn equal(value : V, expected : V) -> Unit {
    @host.call_void(check, "equal", [value, expected])
  }
  async fn visible(selector : String) -> V {
    wait(() => call(at(selector), "isVisible", []))
  }
  let summary = "#e1-observation > summary"
  press(summary)
  wait(() => call(at("#e1-obs-time"), "waitFor", [])) |> ignore
  let live = @host.text(env, "MOONROBO_VERIFY_LIVE") == "1"
  async fn measure(live : Bool) -> Unit {
    let report = wait(() => {
      call(at("#e1-obs-image"), "evaluate", [
        prop(api_bindings, "moonrobo_observation_rate"),
      ])
    })
    let fps = prop(report, "fps")
    if live {
      @host.call_void(global_value("console"), "log", [
        v("D455 live fps and estimated presentation age in ms"),
        report,
      ])
    } else {
      @host.call_void(global_value("console"), "log", [
        v("D455 replay presentations/s"),
        fps,
      ])
    }
    @host.call_void(check, "ok", [v(number(fps) > 0)])
  }
  if live {
    measure(true)
    press("#e1-obs-play")
  }
  seek(frame)
  equal(visible("#e1-obs-scene canvas"), v(true))
  equal(wait(() => call(at("#e1-obs-joint option"), "count", [])), v(23))
  let joint = "r_leg_ankle_roll_joint"
  wait(() => call(at("#e1-obs-joint"), "selectOption", [v(joint)])) |> ignore
  let response = wait(() => {
    invoke(global_value("fetch"), [
      make(global_value("URL"), [
        v("/api/e1-observation/\{frame}.json"),
        host.val,
      ]),
    ])
  })
  let row = wait(() => call(response, "json", []))
  let pose = prop(row, "pose")
  let index = call(prop(pose, "names"), "indexOf", [v(joint)])
  let angle = number(lookup(prop(pose, "q"), index)) *
    180 /
    number(prop(global_value("Math"), "PI"))
  let expected = @host.string(call(v(angle), "toFixed", [v(1)])) + "°"
  equal(wait(() => call(at("#e1-obs-angle"), "innerText", [])), v(expected))
  equal(wait(() => call(at("#e1-obs-time"), "inputValue", [])), v(frame))
  let shot = @host.text(env, "MOONROBO_OBSERVATION_SCREENSHOT")
  async fn read(selector : String) -> V {
    wait(() => call(at(selector), "innerText", []))
  }
  async fn key(key : String) -> Unit {
    wait(() => call(at("#e1-obs-board"), "press", [v(key)])) |> ignore
  }
  if @host.text(env, "MOONROBO_VERIFY_DEPTH") == "1" {
    press("#e1-obs-inspect")
    wait(() => call(at("#e1-obs-board"), "waitFor", [])) |> ignore
    equal(visible("#e1-obs-path"), v(false))
    equal(visible("#e1-obs-previewing"), v(false))
    let board = at("#e1-obs-board")
    // Probe recorded pixels in the December 18 room capture. Browser
    // pointer coordinates are rounded, so print the actual selected pixel.
    let points = [(38, 222), (382, 216), (277, 204)]
    async fn pick(u : Int32, y : Int32) -> Unit {
      let box = wait(() => call(board, "boundingBox", []))
      let x = number(prop(box, "width")) * (u.to_double() + 0.5) / 640
      let top = number(prop(box, "height")) * (y.to_double() + 0.5) / 480
      wait(() => {
        call(board, "click", [
          obj([("position", obj([("x", v(x)), ("y", v(top))]))]),
        ])
      })
      |> ignore
    }
    for (u, y) in points {
      pick(u, y)
      equal(visible("#e1-obs-problem"), v(false))
      equal(visible("#e1-obs-coords"), v(true))
      @host.call_void(global_value("console"), "log", [
        v("D455 measured"),
        read("#e1-obs-coords"),
      ])
      equal(visible("#e1-obs-path"), v(false))
    }
    equal(visible("#e1-obs-problem"), v(false))
    equal(read("#e1-obs-angle"), v(expected))
    for width in [320, 390, 1360] {
      wait(() => {
        call(page, "setViewportSize", [
          obj([("width", v(width)), ("height", v(890))]),
        ])
      })
      |> ignore
      wait(() => invoke(fits, [])) |> ignore
      if shot != "" && width != 390 {
        wait(() => {
          call(at("#e1-observation"), "screenshot", [
            obj([("path", v("\{shot}-depth-\{width}.png"))]),
          ])
        })
        |> ignore
      }
    }
    // Optional test-only output of --fit-base with synthetic base
    // coordinates. All three room points should remain out of reach.
    let simulated = @host.text(env, "MOONROBO_VERIFY_SIMULATED_MOUNT")
    if simulated != "" {
      let side = at("#e1-obs-side")
      wait(() => call(at("#e1-obs-depth"), "setInputFiles", [v(simulated)]))
      |> ignore
      wait(() => {
        call(at("#e1-obs-source:has-text('Imported depth')"), "waitFor", [])
      })
      |> ignore
      for arm in ["left", "right"] {
        wait(() => call(side, "selectOption", [v(arm)])) |> ignore
        for (u, y) in points {
          pick(u, y)
          equal(visible("#e1-obs-path"), v(true))
          equal(read("#e1-obs-phase"), v("Reach"))
          equal(
            read("#e1-obs-problem"),
            v("The fitted tip misses the target by more than 2 mm."),
          )
          equal(read("#e1-obs-angle"), v(expected))
          @host.call_void(global_value("console"), "log", [
            v("Simulated mount"),
            v(arm),
            read("#e1-obs-coords"),
            read("#e1-obs-miss"),
          ])
        }
      }
      wait(() => call(side, "selectOption", [v("left")])) |> ignore
    }
    press("#e1-obs-reach")
    equal(visible("#e1-obs-board"), v(false))
  }
  press("#e1-obs-reach")
  equal(visible("#e1-obs-path"), v(true))
  equal(read("#e1-obs-phase"), v("Reach"))
  equal(read("#e1-obs-coords"), v("(170, 290) → XYZ 350 / 209 / 79 mm"))
  equal(read("#e1-obs-angle"), v(expected))
  @host.call_void(global_value("console"), "log", [
    v("Simulated left tip miss and plane clearance"),
    read("#e1-obs-miss"),
    read("#e1-obs-clearance"),
  ])
  for width in [320, 390, 1360] {
    wait(() => {
      call(page, "setViewportSize", [
        obj([("width", v(width)), ("height", v(890))]),
      ])
    })
    |> ignore
    wait(() => invoke(fits, [])) |> ignore
    if shot != "" && width != 390 {
      wait(() => {
        call(at("#e1-observation"), "screenshot", [
          obj([("path", v("\{shot}-shadow-\{width}.png"))]),
        ])
      })
      |> ignore
    }
  }
  press("#e1-obs-board")
  @host.call_void(check, "ok", [
    v(@host.string(read("#e1-obs-coords")).has_prefix("(3")),
  ])
  wait(() => call(at("#e1-obs-side"), "selectOption", [v("right")])) |> ignore
  wait(() => call(at("#e1-obs-step"), "fill", [v("200")])) |> ignore
  equal(read("#e1-obs-phase"), v("Measured pose"))
  equal(read("#e1-obs-angle"), v(expected))
  wait(() => call(at("#e1-obs-task"), "selectOption", [v("look")])) |> ignore
  equal(visible("#e1-obs-rise"), v(true))
  equal(read("#e1-obs-clock"), v("15.50 / 31.0 s"))
  let slow = @host.text(env, "MOONROBO_LOOK_RISE") == "15"
  let last = if slow { 1550 } else { 250 }
  for arm in ["left", "right"] {
    wait(() => call(at("#e1-obs-side"), "selectOption", [v(arm)])) |> ignore
    let pace = at("#e1-obs-rise")
    wait(() => call(pace, "selectOption", [v("slow")])) |> ignore
    let held = read("#e1-obs-coords")
    wait(() => call(at("#e1-obs-step"), "fill", [v("749")])) |> ignore
    equal(read("#e1-obs-phase"), v("Raise hand"))
    wait(() => call(at("#e1-obs-step"), "fill", [v("801")])) |> ignore
    equal(read("#e1-obs-phase"), v("Return"))
    wait(() => call(pace, "selectOption", [v("short")])) |> ignore
    equal(read("#e1-obs-clock"), v("2.50 / 5.0 s"))
    equal(read("#e1-obs-coords"), held)
    if slow {
      wait(() => call(pace, "selectOption", [v("slow")])) |> ignore
    }
    equal(read("#e1-obs-phase"), v("Look at hand"))
    equal(visible("#e1-obs-eye"), v(true))
    equal(visible("#e1-obs-image"), v(false))
    equal(visible("#e1-obs-board"), v(false))
    equal(read("#e1-obs-angle"), v(expected))
    let pixel = read("#e1-obs-coords")
    @host.call_void(check, "ok", [v(@host.string(pixel).has_suffix(" px"))])
    for width in [320, 1360] {
      wait(() => {
        call(page, "setViewportSize", [
          obj([("width", v(width)), ("height", v(890))]),
        ])
      })
      |> ignore
      wait(() => invoke(fits, [])) |> ignore
      if shot != "" {
        wait(() => {
          call(at("#e1-observation"), "screenshot", [
            obj([("path", v("\{shot}-look-\{arm}-\{width}.png"))]),
          ])
        })
        |> ignore
        if width == 1360 {
          wait(() => {
            call(at("#e1-obs-eye-panel"), "screenshot", [
              obj([("path", v("\{shot}-eye-\{arm}.png"))]),
            ])
          })
          |> ignore
        }
      }
    }
    // Optional 25 fps side-by-side replay, sampled from the simulation
    // clock so browser screenshot time never changes the motion speed.
    let frames = @host.text(env, "MOONROBO_LOOK_FRAMES")
    if frames != "" {
      let views = at("#e1-obs-body .e1-pair")
      for i in 0..<(last / 2) {
        wait(() => call(at("#e1-obs-step"), "fill", [v((2 * i).to_string())]))
        |> ignore
        wait(() => {
          call(views, "screenshot", [
            obj([("path", v("\{frames}/\{arm}-\{i}.png"))]),
          ])
        })
        |> ignore
      }
    }
    wait(() => call(at("#e1-obs-step"), "fill", [v(last.to_string())]))
    |> ignore
    equal(read("#e1-obs-phase"), v("Measured pose"))
    equal(
      read("#e1-obs-clock"),
      v(if slow { "31.00 / 31.0 s" } else { "5.00 / 5.0 s" }),
    )
  }
  press("#e1-obs-run")
  press("#e1-obs-reach")
  equal(visible("#e1-obs-eye"), v(false))
  equal(visible("#e1-obs-rise"), v(false))
  equal(visible("#e1-obs-image"), v(true))
  press("#e1-obs-reach")
  equal(read("#e1-obs-phase"), v("Reach"))
  if @host.text(env, "MOONROBO_VERIFY_DEPTH") == "1" {
    async fn select(id : String, option : String) -> Unit {
      wait(() => call(at("#e1-obs-" + id), "selectOption", [v(option)]))
      |> ignore
    }
    async fn scrub(step : String) -> Unit {
      wait(() => call(at("#e1-obs-step"), "fill", [v(step)])) |> ignore
    }
    select("task", "elbow")
    equal(visible("#e1-obs-board"), v(false))
    equal(read("#e1-obs-phase"), v("Initial hold"))
    let baseline = read("#e1-obs-coords")
    scrub("525")
    equal(read("#e1-obs-coords"), v("-1.8° → -6.8°"))
    equal(read("#e1-obs-angle"), v(expected))
    scrub("925")
    equal(read("#e1-obs-phase"), v("Final hold"))
    equal(read("#e1-obs-coords"), baseline)
    press("#e1-obs-run")
    equal(read("#e1-obs-run"), v("Stop simulation"))
    press("#e1-obs-run")
    equal(read("#e1-obs-phase"), v("Initial hold"))
    equal(read("#e1-obs-clock"), v("0.00 / 18.5 s"))
    select("side", "left")
    equal(visible("#e1-obs-path"), v(false))
    equal(visible("#e1-obs-problem"), v(true))
    equal(read("#e1-obs-coords"), v("0.011°"))
    select("side", "right")
    press("#e1-obs-run")
    seek("1")
    equal(visible("#e1-obs-shadow"), v(false))
    seek(frame)
    press("#e1-obs-reach")
    equal(read("#e1-obs-run"), v("Play from start"))
    equal(read("#e1-obs-phase"), v("Reach"))
    select("task", "push")
    equal(visible("#e1-obs-push-stats"), v(true))
    equal(visible("#e1-obs-import"), v(false))
    equal(read("#e1-obs-source"), v("In contact"))
    for width in [320, 390, 1360] {
      wait(() => {
        call(page, "setViewportSize", [
          obj([("width", v(width)), ("height", v(890))]),
        ])
      })
      |> ignore
      wait(() => invoke(fits, [])) |> ignore
      if shot != "" && width != 390 {
        wait(() => {
          call(at("#e1-observation"), "screenshot", [
            obj([("path", v("\{shot}-push-\{width}.png"))]),
          ])
        })
        |> ignore
      }
    }
    for arm in ["left", "right"] {
      select("side", arm)
      for
        (start, contact) in [
          ("350", "2.66 s"),
          ("400", "3.24 s"),
          ("500", "No contact"),
        ] {
        select("block", start)
        equal(read("#e1-obs-touch"), v(contact))
        equal(
          read("#e1-obs-release"),
          v(if start == "500" { "—" } else { "4.02 s" }),
        )
        @host.call_void(global_value("console"), "log", [
          v("Simulated push"),
          v(arm),
          v(start),
          read("#e1-obs-travel"),
          read("#e1-obs-final"),
        ])
        if start == "500" {
          equal(read("#e1-obs-travel"), v("0.0 mm"))
        } else {
          scrub(if start == "350" { "133" } else { "162" })
          equal(read("#e1-obs-phase"), v("Touch"))
          scrub("201")
          equal(read("#e1-obs-phase"), v("Release"))
        }
        scrub("400")
        equal(read("#e1-obs-clock"), v("8.00 / 8.0 s"))
        equal(read("#e1-obs-phase"), v("Measured pose"))
        equal(read("#e1-obs-source"), v("Separated"))
        equal(read("#e1-obs-angle"), v(expected))
      }
    }
    select("block", "350")
    press("#e1-obs-run")
    wait(() => call(at("#e1-obs-clock:has-text('8.00 / 8.0 s')"), "waitFor", []))
    |> ignore
    equal(read("#e1-obs-run"), v("Play from start"))
    equal(read("#e1-obs-phase"), v("Measured pose"))
    equal(
      read("#e1-obs-coords"),
      v("X = " + @host.string(read("#e1-obs-final"))),
    )
    select("task", "reach")
    equal(visible("#e1-obs-push-stats"), v(false))
    equal(visible("#e1-obs-board"), v(true))
  }
  press("#e1-obs-reach")
  equal(visible("#e1-obs-board"), v(false))
  press("#e1-obs-reach")
  equal(read("#e1-obs-coords"), v("(469, 290) → XYZ 350 / -209 / 79 mm"))
  @host.call_void(global_value("console"), "log", [
    v("Simulated right tip miss and plane clearance"),
    read("#e1-obs-miss"),
    read("#e1-obs-clearance"),
  ])
  key("Shift+ArrowRight")
  equal(read("#e1-obs-coords"), v("(470, 290) → XYZ 350 / -211 / 79 mm"))
  // Only one pixel has valid synthetic depth. The rest must clear the fit.
  let depth = call(make(global_value("Array"), [v(640 * 480)]), "fill", [v(0)])
  put(depth, (290 * 640 + 470).to_string(), v(350)) |> ignore
  async fn attach(stamp : String) -> Unit {
    let fixture = obj([
      ("camera_us", v(stamp)),
      ("pose_us", v(stamp)),
      ("stationary", v(true)),
      ("fx", v(250)),
      ("fy", v(250)),
      ("cx", v(319.5)),
      ("cy", v(239.5)),
      ("origin_m", sequence([v(0), v(0), v(0.15)])),
      ("optical_to_base_xyzw", sequence([v(-0.5), v(0.5), v(-0.5), v(0.5)])),
      ("support_z_m", v(-0.35)),
      ("aligned_mm", depth),
    ])
    let bytes = call(global_value("Buffer"), "from", [
      call(global_value("JSON"), "stringify", [fixture]),
    ])
    wait(() => {
      call(at("#e1-obs-depth"), "setInputFiles", [
        obj([
          ("name", v("synthetic.json")),
          ("mimeType", v("application/json")),
          ("buffer", bytes),
        ]),
      ])
    })
    |> ignore
  }
  attach("different-frame")
  wait(() => {
    call(at("#e1-obs-source:has-text('Choose calibrated depth')"), "waitFor", [])
  })
  |> ignore
  equal(visible("#e1-obs-path"), v(false))
  attach(@host.text(row, "camera_us"))
  wait(() => {
    call(at("#e1-obs-source:has-text('Imported depth')"), "waitFor", [])
  })
  |> ignore
  equal(visible("#e1-obs-path"), v(true))
  key("ArrowLeft")
  equal(visible("#e1-obs-path"), v(false))
  equal(visible("#e1-obs-problem"), v(true))
  key("ArrowRight")
  equal(visible("#e1-obs-path"), v(true))
  seek(if frame == "1" { "2" } else { "1" })
  equal(visible("#e1-obs-shadow"), v(false))
  seek(frame)
  if shot != "" {
    for width in [320, 1360] {
      wait(() => {
        call(page, "setViewportSize", [
          obj([("width", v(width)), ("height", v(890))]),
        ])
      })
      |> ignore
      wait(() => invoke(fits, [])) |> ignore
      wait(() => {
        call(at("#e1-observation"), "screenshot", [
          obj([("path", v("\{shot}-\{width}.png"))]),
        ])
      })
      |> ignore
    }
  }
  let gap = @host.text(env, "MOONROBO_VERIFY_GAP")
  if gap != "" {
    seek(gap)
    equal(visible("#e1-obs-gap"), v(true))
    equal(visible("#e1-obs-unpaired"), v(true))
    equal(visible("#e1-obs-scene canvas"), v(false))
    equal(wait(() => call(at("#e1-obs-reach"), "isDisabled", [])), v(true))
  }
  seek("1")
  press("#e1-obs-play")
  measure(false)
  press("#e1-obs-live")
  wait(() => call(at("#e1-obs-live:disabled"), "waitFor", [])) |> ignore
  press(summary)
}
