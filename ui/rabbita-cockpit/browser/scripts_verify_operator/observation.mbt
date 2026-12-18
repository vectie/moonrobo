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
  }
  seek("1")
  press("#e1-obs-play")
  measure(false)
  press("#e1-obs-live")
  wait(() => call(at("#e1-obs-live:disabled"), "waitFor", [])) |> ignore
  press(summary)
}
