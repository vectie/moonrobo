///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  make,
  put,
  truthy,
  number,
  same,
  combine,
  sequence,
  then_value,
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(bindings)
  // Count distinct decoded image presentations at paint opportunities.
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_observation_rate",
      v((image : V) => {
        let mut previous = image
        let ages : Array[Double] = []
        let ingress = []
        let matching = []
        let display = []
        let now = () => number(call(global_value("performance"), "now", []))
        let start = now()
        let duration : Double = if @host.text(
            call(global_value("document"), "getElementById", [
              v("e1-obs-status"),
            ]),
            "textContent",
          ) ==
          "Live" {
          10000
        } else {
          3000
        }
        make(global_value("Promise"), [
          v((resolve : V) => {
            fn paint() -> Unit {
              let current = call(global_value("document"), "getElementById", [
                v("e1-obs-image"),
              ])
              if !same(previous, current) &&
                number(prop(current, "naturalWidth")) == 640 {
                previous = current
                let current_ms = number(call(global_value("Date"), "now", []))
                let times = prop(current, "dataset")
                let camera = number(prop(times, "cameraMs"))
                let received = number(prop(times, "receivedMs"))
                let paired = number(prop(times, "pairedMs"))
                ages.push(current_ms - camera)
                ingress.push(received - camera)
                if paired >= received {
                  matching.push(paired - received)
                  display.push(current_ms - paired)
                }
              }
              let elapsed = now() - start
              if elapsed >= duration {
                let n = ages.length()
                let report = @host.obj([
                  ("fps", v(n.to_double() * 1000 / elapsed)),
                ])
                for
                  (label, samples) in [
                    ("total", ages),
                    ("toRelay", ingress),
                    ("matching", matching),
                    ("toPaint", display),
                  ] {
                  samples.sort()
                  let size = samples.length()
                  if size > 0 {
                    put(
                      report,
                      label,
                      @host.obj([
                        ("p50", v(samples[(size - 1) / 2])),
                        ("p95", v(samples[(95 * size - 1) / 100])),
                      ]),
                    )
                    |> ignore
                  }
                }
                invoke(resolve, [report]) |> ignore
              } else {
                invoke(global_value("requestAnimationFrame"), [v(paint)])
                |> ignore
              }
            }
            paint()
          }),
        ])
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_0",
      v(() => {
        v(
          number(prop(prop(global_value("document"), "body"), "scrollWidth")) <=
          number(global_value("innerWidth")),
        )
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_1",
      v((node : V) => {
        let group_5548 : V = call(node, "getBoundingClientRect", [])
        let left : V = prop(group_5548, "left")
        let right : V = prop(group_5548, "right")
        let top : V = prop(group_5548, "top")
        let bottom : V = prop(group_5548, "bottom")
        let header : V = call(
          call(global_value("document"), "querySelector", [v(".cockpit-header")]),
          "getBoundingClientRect",
          [],
        )
        let nav : V = call(
          call(global_value("document"), "querySelector", [v(".cockpit-nav")]),
          "getBoundingClientRect",
          [],
        )
        return then_value(
          then_value(
            then_value(v(number(left) >= 0.0), () => {
              v(number(right) <= number(global_value("innerWidth")))
            }),
            () => {
              v(
                number(top) >=
                number(
                  if truthy(call(node, "closest", [v(".cockpit-header")])) {
                    v(0)
                  } else {
                    prop(header, "bottom")
                  },
                ),
              )
            },
          ),
          () => {
            v(
              number(bottom) <=
              number(
                if truthy(
                    v(
                      number(prop(nav, "top")) >
                      number(global_value("innerHeight")) / 2.0,
                    ),
                  ) {
                  prop(nav, "top")
                } else {
                  global_value("innerHeight")
                },
              ),
            )
          },
        )
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_2",
      v((el : V) => {
        then_value(
          v(number(prop(el, "scrollWidth")) <= number(prop(el, "clientWidth"))),
          () => {
            v(
              number(prop(el, "scrollHeight")) <=
              number(prop(el, "clientHeight")),
            )
          },
        )
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_3",
      v((el : V) => {
        v(number(prop(call(el, "getBoundingClientRect", []), "height")) >= 44.0)
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_4",
      v(() => {
        call(global_value("document"), "querySelector", [
          v("[data-load-state=\"ready\"], [data-load-state=\"partial\"]"),
        ])
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_5",
      v((links : V) => {
        call(links, "map", [
          v((a : V) => sequence([prop(a, "href"), prop(a, "target")])),
        ])
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_6",
      v((el : V) => {
        v(number(prop(el, "scrollWidth")) <= number(prop(el, "clientWidth")))
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_7",
      v(() => {
        v(
          same(
            opt(
              call(global_value("document"), "getElementById", [
                v("simulation-target"),
              ]),
              "textContent",
            ),
            v("Noetix E1"),
          ),
        )
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_8",
      v((el : V) => {
        prop(invoke(global_value("getComputedStyle"), [el]), "color")
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_9",
      v((button : V) => {
        let luminance : V = v((rgb : V) => {
          let group_12236 : V = call(
            call(
              call(rgb, "match", [
                make(global_value("RegExp"), [v("\\d+"), v("g")]),
              ]),
              "map",
              [
                v((n : V) => {
                  v(number(invoke(global_value("Number"), [n])) / 255.0)
                }),
              ],
            ),
            "map",
            [
              v((v_value : V) => {
                if truthy(v(number(v_value) <= 0.04045)) {
                  v(number(v_value) / 12.92)
                } else {
                  call(global_value("Math"), "pow", [
                    v(number(combine(v_value, v(0.055))) / 1.055),
                    v(2.4),
                  ])
                }
              }),
            ],
          )
          let r : V = opt(group_12236, "0")
          let g : V = opt(group_12236, "1")
          let b : V = opt(group_12236, "2")
          return combine(
            combine(v(0.2126 * number(r)), v(0.7152 * number(g))),
            v(0.0722 * number(b)),
          )
        })
        let style : V = invoke(global_value("getComputedStyle"), [button])
        let a : V = invoke(luminance, [prop(style, "color")])
        let b : V = invoke(luminance, [prop(style, "backgroundColor")])
        return v(
          number(combine(call(global_value("Math"), "max", [a, b]), v(0.05))) /
          number(combine(call(global_value("Math"), "min", [a, b]), v(0.05))),
        )
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_10",
      v((node : V) => {
        v(
          number(prop(call(node, "getBoundingClientRect", []), "bottom")) <=
          number(global_value("innerHeight")) - 64.0,
        )
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_11",
      v((nodes : V) => {
        call(nodes, "map", [
          v((node : V) => prop(prop(node, "dataset"), "chooseRef")),
        ])
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_12",
      v((el : V) => v(same(el, prop(global_value("document"), "activeElement")))),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_13",
      v((el : V) => {
        v(number(prop(el, "scrollWidth")) <= number(prop(el, "clientWidth")))
      }),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_14",
      v((el : V) => prop(el, "open")),
    ),
  )
  ignore(
    put(
      global_value("globalThis"),
      "moonrobo_operator_probe_15",
      v((el : V) => v(same(el, prop(global_value("document"), "activeElement")))),
    ),
  )
  undef()
}
