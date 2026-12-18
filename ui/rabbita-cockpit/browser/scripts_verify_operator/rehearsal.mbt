///|
/// Run against the same read-only E1 seed, request log and phone layout
/// probe as the rest of the operator journey.
async fn verify_e1_rehearsal(
  page : @host.V,
  click : @host.V,
  fits : @host.V,
  check : @host.V,
) -> Unit {
  fn at(selector : String) -> @host.V {
    @host.call(page, "locator", [@host.v(selector)])
  }
  async fn press(selector : String) -> Unit {
    @host.wait(() => @host.invoke(click, [@host.v(selector)])) |> ignore
  }
  async fn read(selector : String) -> String {
    @host.string(@host.wait(() => @host.call(at(selector), "innerText", [])))
  }
  fn equal(actual : String, expected : String) {
    @host.call_void(check, "equal", [@host.v(actual), @host.v(expected)])
  }
  let summary = "#e1-rehearsal > summary"
  press(summary)
  press("#e1-peak")
  equal(read("#e1-timecode"), "#433 · 8.66 s")
  equal(read("#e1-angle"), "-36.0°")
  press("#e1-mark")
  equal(read("#e1-miss"), "#433 · 0.0 mm")
  @host.wait(() => @host.call(at("#e1-time"), "fill", [@host.v("423")]))
  |> ignore
  let original = read("#e1-tip")
  equal(read("#e1-miss"), "#433 · 80.8 mm")
  press("#e1-fit")
  equal(read("#e1-miss"), "#433 · 0.8 mm")
  press("#e1-reset")
  equal(read("#e1-tip"), original)
  equal(read("#e1-miss"), "#433 · 80.8 mm")
  @host.wait(() => @host.call(at("#e1-adjust"), "fill", [@host.v("-50")]))
  |> ignore
  equal(read("#e1-angle"), "-50.0°")
  equal(
    @host.string(
      @host.wait(() => @host.call(at("#e1-adjust"), "inputValue", [])),
    ),
    "-50",
  )
  @host.call_void(check, "notEqual", [
    @host.v(read("#e1-tip")),
    @host.v(original),
  ])
  press("#e1-peak")
  equal(read("#e1-angle"), "-36.0°")
  @host.wait(() => {
    @host.call(at("#e1-side"), "selectOption", [@host.v("right")])
  })
  |> ignore
  press("#e1-peak")
  equal(read("#e1-timecode"), "#476 · 9.52 s")
  let disabled = @host.wait(() => @host.call(at("#e1-fit"), "isDisabled", []))
  @host.call_void(check, "ok", [disabled])
  for width in [320, 390, 1360] {
    @host.wait(() => {
      @host.call(page, "setViewportSize", [
        @host.obj([("width", @host.v(width)), ("height", @host.v(890))]),
      ])
    })
    |> ignore
    @host.wait(() => @host.invoke(fits, [])) |> ignore
  }
  press(summary)
}
