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
  lookup,
  truthy,
  string,
  number,
  same,
  obj,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  optional_lookup,
  type_name,
  wait,
  promise,
  throw_value,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let k_projection_bytes : Ref[V] = Ref(undef())

///|
let k_max_int64 : Ref[V] = Ref(undef())

///|
fn time(value : V) -> V {
  if truthy(
      fallback(
        fallback(v(!same(v(type_name(value)), v("string"))), () => {
          v(
            !truthy(
              call(
                make(global_value("RegExp"), [
                  v("^(0|[1-9][0-9]{0,18})$"),
                  v(""),
                ]),
                "test",
                [value],
              ),
            ),
          )
        }),
        () => {
          v(
            @host.exceeds(
              k_max_int64.val,
              invoke(global_value("BigInt"), [value]),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Recorded milliseconds must be exact nonnegative Int64 strings."),
      ]),
    )
  }
  return invoke(global_value("BigInt"), [value])
}

///|
let integer : Ref[V] = Ref(undef())

///|
let label : Ref[V] = Ref(undef())

///|
let escape : Ref[V] = Ref(undef())

///|
fn inspect_telemetry_projection(text : V) -> V {
  if truthy(
      fallback(v(!same(v(type_name(text)), v("string"))), () => {
        v(
          @host.before(
            k_projection_bytes.val,
            prop(
              call(make(global_value("TextEncoder"), []), "encode", [text]),
              "length",
            ),
          ),
        )
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Choose a telemetry-plot JSON projection no larger than 2 MiB."),
      ]),
    )
  }
  let mut p : V = undef()
  let attempted = wrap_exception(() => {
    ({
      p = call(global_value("JSON"), "parse", [text])
      p
    })
    |> ignore
    fallthrough
  })
  match attempted {
    Ok(value) => if !same(value, fallthrough) { return value }
    Err(thrown) => {
      ignore(thrown)
      return throw_value(
        make(global_value("Error"), [
          v("Choose valid telemetry-plot JSON, not CSV or a raw recording."),
        ]),
      )
    }
  }
  if truthy(
      fallback(v(!same(opt(p, "format"), v("moonrobo.telemetry-plot.v1"))), () => {
        v(!same(prop(p, "timebase"), v("milliseconds-as-recorded")))
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Expected moonrobo.telemetry-plot.v1 with recorded milliseconds."),
      ]),
    )
  }
  let start : V = time(prop(p, "start_ms"))
  let end : V = time(prop(p, "end_ms"))
  let gap : V = time(prop(p, "max_gap_ms"))
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(v(@host.before(end, start)), () => {
                      v(same(gap, v(0L)))
                    }),
                    () => {
                      v(
                        !truthy(
                          invoke(integer.val, [prop(p, "source_sample_count")]),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !truthy(
                        call(global_value("Array"), "isArray", [
                          prop(p, "channels"),
                        ]),
                      ),
                    )
                  },
                ),
                () => v(@host.before(prop(prop(p, "channels"), "length"), v(1))),
              ),
              () => v(@host.before(v(16), prop(prop(p, "channels"), "length"))),
            ),
            () => {
              v(
                !truthy(
                  call(global_value("Array"), "isArray", [prop(p, "samples")]),
                ),
              )
            },
          ),
          () => v(@host.before(prop(prop(p, "samples"), "length"), v(1))),
        ),
        () => v(@host.before(v(10000), prop(prop(p, "samples"), "length"))),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "Projection exceeds supported bounds (1–16 channels, 1–10000 observations) or has invalid selection metadata.",
        ),
      ]),
    )
  }
  let names : V = make(global_value("Set"), [])
  for c in entries(prop(p, "channels")) {
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(v(!truthy(c)), () => {
                    v(!truthy(invoke(label.val, [prop(c, "channel")])))
                  }),
                  () => v(!truthy(invoke(label.val, [prop(c, "unit_label")]))),
                ),
                () => call(names, "has", [prop(c, "channel")]),
              ),
              () => {
                v(
                  !truthy(
                    call(global_value("Number"), "isFinite", [
                      prop(c, "minimum"),
                    ]),
                  ),
                )
              },
            ),
            () => {
              v(
                !truthy(
                  call(global_value("Number"), "isFinite", [prop(c, "maximum")]),
                ),
              )
            },
          ),
          () => v(@host.before(prop(c, "maximum"), prop(c, "minimum"))),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [v("Invalid or duplicate channel summary.")]),
      )
    }
    call(names, "add", [prop(c, "channel")]) |> ignore
  }
  let mut prior : V = absent
  let mut segment : V = v(0)
  for s in entries(prop(p, "samples")) {
    if truthy(v(!truthy(s))) {
      return throw_value(
        make(global_value("Error"), [v("Invalid observation.")]),
      )
    }
    let t : V = time(prop(s, "timestamp_ms"))
    let connected : V = then_value(v(!same(prior, absent)), () => {
      v(
        @host.through(
          @host.subtract_sample(t, time(prop(prior, "timestamp_ms"))),
          gap,
        ),
      )
    })
    if truthy(then_value(prior, () => v(!truthy(connected)))) {
      ({
        let prior = segment
        ({
          segment = @host.add_sample(segment, v(1))
          segment
        })
        |> ignore
        prior
      })
      |> ignore
    }
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(v(@host.before(t, start)), () => {
                          v(@host.before(end, t))
                        }),
                        () => {
                          then_value(prior, () => {
                            fallback(
                              v(
                                @host.through(
                                  t,
                                  time(prop(prior, "timestamp_ms")),
                                ),
                              ),
                              () => {
                                v(
                                  !same(
                                    prop(s, "source_sample_index"),
                                    @host.add_sample(
                                      prop(prior, "source_sample_index"),
                                      v(1),
                                    ),
                                  ),
                                )
                              },
                            )
                          })
                        },
                      ),
                      () => {
                        v(
                          !truthy(
                            invoke(integer.val, [prop(s, "source_sample_index")]),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        @host.through(
                          prop(p, "source_sample_count"),
                          prop(s, "source_sample_index"),
                        ),
                      )
                    },
                  ),
                  () => v(!same(prop(s, "connected"), connected)),
                ),
                () => v(!same(prop(s, "segment"), segment)),
              ),
              () => {
                v(
                  !truthy(
                    call(global_value("Array"), "isArray", [prop(s, "values")]),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  prop(prop(s, "values"), "length"),
                  prop(prop(p, "channels"), "length"),
                ),
              )
            },
          ),
          () => {
            call(prop(s, "values"), "some", [
              v((v_value : V) => {
                v(!truthy(call(global_value("Number"), "isFinite", [v_value])))
              }),
            ])
          },
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v(
            "Observation order, source position, connection, segment or values are inconsistent.",
          ),
        ]),
      )
    }
    ({
      prior = s
      prior
    })
    |> ignore
  }
  if truthy(
      fallback(
        v(!same(prop(p, "segment_count"), @host.add_sample(segment, v(1)))),
        () => v(!same(prop(p, "gap_count"), segment)),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [v("Gap summary is inconsistent.")]),
    )
  }
  call(prop(p, "channels"), "forEach", [
    v((c : V, i : V) => {
      let mut min : V = global_value("Infinity")
      let mut max : V = v(-number(global_value("Infinity")))
      for s in entries(prop(p, "samples")) {
        ({
          min = call(global_value("Math"), "min", [
            min,
            lookup(prop(s, "values"), i),
          ])
          min
        })
        |> ignore
        ({
          max = call(global_value("Math"), "max", [
            max,
            lookup(prop(s, "values"), i),
          ])
          max
        })
        |> ignore
      }
      if truthy(
          fallback(v(!same(min, prop(c, "minimum"))), () => {
            v(!same(max, prop(c, "maximum")))
          }),
        ) {
        return throw_value(
          make(global_value("Error"), [
            v("Channel range does not match observations."),
          ]),
        )
      }
      undef()
    }),
  ])
  |> ignore
  return p
}

///|
fn select_telemetry_window(projection : V, start : V, end : V) -> V {
  let a : V = time(start)
  let b : V = time(end)
  if truthy(v(@host.before(b, a))) {
    return throw_value(
      make(global_value("Error"), [v("Window start must not exceed end.")]),
    )
  }
  return call(prop(projection, "samples"), "filter", [
    v((s : V) => {
      then_value(v(@host.through(a, time(prop(s, "timestamp_ms")))), () => {
        v(@host.through(time(prop(s, "timestamp_ms")), b))
      })
    }),
  ])
}

///|
fn telemetry_s_v_g(
  samples : V,
  channel : V,
  channel_index : V,
  selected_index : V,
  arg_4 : V,
  arg_5 : V,
) -> V {
  let reference : V = default_value(arg_4, () => absent)
  let zh : V = default_value(arg_5, () => v(false))
  if truthy(v(!truthy(prop(samples, "length")))) {
    return v("")
  }
  let first : V = time(prop(lookup(samples, v(0)), "timestamp_ms"))
  let span : V = @host.subtract_sample(
    time(prop(call(samples, "at", [v(-number(v(1)))]), "timestamp_ms")),
    first,
  )
  let mut min : V = global_value("Infinity")
  let mut max : V = v(-number(global_value("Infinity")))
  for s in entries(samples) {
    ({
      min = call(global_value("Math"), "min", [
        min,
        lookup(prop(s, "values"), channel_index),
      ])
      min
    })
    |> ignore
    ({
      max = call(global_value("Math"), "max", [
        max,
        lookup(prop(s, "values"), channel_index),
      ])
      max
    })
    |> ignore
  }
  let scale : V = fallback(
    call(global_value("Math"), "max", [
      call(global_value("Math"), "abs", [min]),
      call(global_value("Math"), "abs", [max]),
    ]),
    () => v(1),
  )
  let x : V = v((s : V) => {
    if truthy(v(same(span, v(0L)))) {
      v(400)
    } else {
      @host.add_sample(
        v(40),
        @host.multiply_sample(
          v(
            number(
              invoke(global_value("Number"), [
                @host.subtract_sample(time(prop(s, "timestamp_ms")), first),
              ]),
            ) /
            number(invoke(global_value("Number"), [span])),
          ),
          v(720),
        ),
      )
    }
  })
  let range : V = @host.subtract_sample(max, min)
  let y : V = v((s : V) => {
    if truthy(v(same(min, max))) {
      v(115)
    } else {
      @host.subtract_sample(
        v(190),
        @host.multiply_sample(
          if truthy(call(global_value("Number"), "isFinite", [range])) {
            v(
              number(
                @host.subtract_sample(
                  lookup(prop(s, "values"), channel_index),
                  min,
                ),
              ) /
              number(range),
            )
          } else {
            v(
              number(
                @host.subtract_sample(
                  v(
                    number(lookup(prop(s, "values"), channel_index)) /
                    number(scale),
                  ),
                  v(number(min) / number(scale)),
                ),
              ) /
              number(
                @host.subtract_sample(
                  v(number(max) / number(scale)),
                  v(number(min) / number(scale)),
                ),
              ),
            )
          },
          v(150),
        ),
      )
    }
  })
  let mut shapes : V = v("")
  call(samples, "forEach", [
    v((s : V, i : V) => {
      let previous : V = lookup(samples, @host.subtract_sample(i, v(1)))
      if truthy(previous) {
        ({
          shapes = @host.add_sample(
            shapes,
            if truthy(prop(s, "connected")) {
              v(
                "<line x1=\"" +
                string(invoke(x, [previous])) +
                "\" y1=\"" +
                string(invoke(y, [previous])) +
                "\" x2=\"" +
                string(invoke(x, [s])) +
                "\" y2=\"" +
                string(invoke(y, [s])) +
                "\" stroke=\"#44bce8\"/>",
              )
            } else {
              v(
                "<rect x=\"" +
                string(invoke(x, [previous])) +
                "\" y=\"35\" width=\"" +
                string(
                  @host.subtract_sample(invoke(x, [s]), invoke(x, [previous])),
                ) +
                "\" height=\"160\" fill=\"#c98d24\" opacity=\"0.2\"><title>" +
                string(
                  if truthy(zh) {
                    v("缺失区间")
                  } else {
                    v("Unobserved gap")
                  },
                ) +
                ": " +
                string(
                  invoke(escape.val, [
                    call(
                      @host.subtract_sample(
                        time(prop(s, "timestamp_ms")),
                        time(prop(previous, "timestamp_ms")),
                      ),
                      "toString",
                      [],
                    ),
                  ]),
                ) +
                " ms</title></rect>",
              )
            },
          )
          shapes
        })
        |> ignore
      }
      ({
        shapes = @host.add_sample(
          shapes,
          v(
            "<circle cx=\"" +
            string(invoke(x, [s])) +
            "\" cy=\"" +
            string(invoke(y, [s])) +
            "\" r=\"" +
            string(if truthy(v(same(i, selected_index))) { v(6) } else { v(3) }) +
            "\" fill=\"" +
            string(
              if truthy(v(same(i, selected_index))) {
                v("#ffd166")
              } else {
                v("#44bce8")
              },
            ) +
            "\"><title>" +
            string(invoke(escape.val, [prop(s, "timestamp_ms")])) +
            " ms · " +
            string(if truthy(zh) { v("观测值") } else { v("value") }) +
            " " +
            string(lookup(prop(s, "values"), channel_index)) +
            " · " +
            string(
              if truthy(zh) {
                v("原始样本")
              } else {
                v("source sample")
              },
            ) +
            " " +
            string(prop(s, "source_sample_index")) +
            " · " +
            string(if truthy(zh) { v("分段") } else { v("segment") }) +
            " " +
            string(prop(s, "segment")) +
            "</title></circle>",
          ),
        )
        shapes
      })
      |> ignore
      undef()
    }),
  ])
  |> ignore
  let reference_marker : V = if truthy(reference) {
    v(
      "<path d=\"M " +
      string(invoke(x, [reference])) +
      " 30 V 200\" stroke=\"#e98df0\" stroke-width=\"2\" stroke-dasharray=\"8 3\"><title>" +
      string(if truthy(zh) { v("参考观测") } else { v("Pinned reference") }) +
      ": " +
      string(invoke(escape.val, [prop(reference, "timestamp_ms")])) +
      " ms</title></path>",
    )
  } else {
    v("")
  }
  return v(
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 800 250\" role=\"img\" aria-label=\"" +
    string(
      if truthy(zh) {
        v("遥测记录曲线")
      } else {
        v("Recorded telemetry plot")
      },
    ) +
    ": " +
    string(invoke(escape.val, [prop(channel, "channel")])) +
    "\"><text x=\"20\" y=\"20\" fill=\"currentColor\">" +
    string(invoke(escape.val, [prop(channel, "channel")])) +
    " (" +
    string(invoke(escape.val, [prop(channel, "unit_label")])) +
    ") · " +
    string(
      if truthy(v(same(min, max))) {
        if truthy(zh) {
          v("恒定")
        } else {
          v("constant")
        }
      } else {
        v(string(min) + " – " + string(max))
      },
    ) +
    "</text>" +
    string(shapes) +
    string(reference_marker) +
    "<path d=\"M " +
    string(
      invoke(x, [
        fallback(lookup(samples, selected_index), () => lookup(samples, v(0))),
      ]),
    ) +
    " 35 V 195\" stroke=\"#ffd166\" stroke-dasharray=\"4 4\"><title>" +
    string(
      if truthy(zh) {
        v("共享观测游标")
      } else {
        v("Shared recorded observation cursor")
      },
    ) +
    "</title></path><text x=\"20\" y=\"222\" fill=\"currentColor\">" +
    string(invoke(escape.val, [prop(lookup(samples, v(0)), "timestamp_ms")])) +
    " → " +
    string(
      invoke(escape.val, [
        prop(call(samples, "at", [v(-number(v(1)))]), "timestamp_ms"),
      ]),
    ) +
    " ms</text><text x=\"20\" y=\"244\" fill=\"currentColor\">" +
    string(
      if truthy(zh) {
        v(
          "时间跨度 " +
          string(span) +
          " ms · 圆点为观测数据，连线仅供参考",
        )
      } else {
        v(
          "Elapsed span " +
          string(span) +
          " ms · dots are observations, lines are guides only",
        )
      },
    ) +
    "</text></svg>",
  )
}

///|
fn mount_telemetry_review(arg_0 : V) -> V {
  let group_6209 : V = arg_0
  let root : V = prop(group_6209, "root")
  let dialog : V = prop(group_6209, "dialog")
  let launcher : V = prop(group_6209, "launcher")
  if truthy(
      fallback(fallback(v(!truthy(root)), () => v(!truthy(dialog))), () => {
        v(!truthy(launcher))
      }),
    ) {
    return absent
  }
  put(
    root,
    "innerHTML",
    v(
      "<header class=\"digital-trials-heading\"><h2 id=\"telemetry-review-title\">Historical telemetry · offline inspection</h2><button id=\"tr-close\" type=\"button\">Close</button></header>\n    <p>Choose a moonrobo.telemetry-plot.v1 JSON file exported by telemetry_plot. It stays on this device.</p>\n    <label>Local projection (2 MiB maximum)<input id=\"tr-file\" type=\"file\" accept=\".json,application/json\"></label>\n    <p id=\"tr-status\" role=\"status\" aria-live=\"polite\">Choose a local projection.</p>\n    <div class=\"recording-fields\">\n      <label>Primary channel<select id=\"tr-channel\"></select></label>\n      <label>Compare channel<select id=\"tr-compare\"></select></label>\n      <label>Recorded window start (ms)<input id=\"tr-start\" type=\"text\" inputmode=\"numeric\"></label>\n      <label>Recorded window end (ms)<input id=\"tr-end\" type=\"text\" inputmode=\"numeric\"></label>\n    </div>\n    <div class=\"recording-actions\">\n      <button id=\"tr-window\" type=\"button\">Apply window</button><button id=\"tr-reset\" type=\"button\">Full projection</button>\n    </div>\n    <div id=\"tr-plot\" translate=\"no\"></div><p>Amber bands mark gaps. Channels share a cursor and time range. Each plot has its own scale and units.</p>\n    <div class=\"recording-actions\">\n      <button id=\"tr-prev\" type=\"button\">Previous observation</button><button id=\"tr-next\" type=\"button\">Next observation</button>\n    </div>\n    <div class=\"recording-fields\">\n      <label>Observation position<input id=\"tr-cursor\" type=\"range\" min=\"0\" max=\"0\" step=\"1\"></label>\n      <label>Exact recorded timestamp (ms)<input id=\"tr-exact\" type=\"text\" inputmode=\"numeric\"></label><button id=\"tr-seek\" type=\"button\">Find exact observation</button>\n    </div>\n    <pre id=\"tr-details\"></pre>\n    <div class=\"recording-actions\">\n      <button id=\"tr-pin\" type=\"button\">Pin current observation as reference</button><button id=\"tr-unpin\" type=\"button\">Clear reference</button>\n    </div>\n    <p>Purple marks the reference and gold marks the current observation. Differences use the two endpoints only.</p>\n    <pre id=\"tr-measurement\" aria-live=\"polite\"></pre>",
    ),
  )
  |> ignore
  let el : V = v((id : V) => {
    call(root, "querySelector", [v("#tr-" + string(id))])
  })
  let mut projection : V = absent
  let mut samples : V = sequence([])
  let mut cursor : V = v(0)
  let mut generation : V = v(0)
  let mut reference : V = absent
  fn render() -> V {
    let zh : V = v(
      same(
        opt(prop(prop(root, "ownerDocument"), "documentElement"), "lang"),
        v("zh-Hans"),
      ),
    )
    for
      id in entries(
        sequence([
          v("channel"),
          v("compare"),
          v("start"),
          v("end"),
          v("window"),
          v("reset"),
        ]),
      ) {
      put(invoke(el, [id]), "disabled", v(!truthy(projection))) |> ignore
    }
    for id in entries(sequence([v("cursor"), v("exact"), v("seek")])) {
      put(invoke(el, [id]), "disabled", v(!truthy(prop(samples, "length"))))
      |> ignore
    }
    put(
      invoke(el, [v("prev")]),
      "disabled",
      fallback(v(!truthy(prop(samples, "length"))), () => v(same(cursor, v(0)))),
    )
    |> ignore
    put(
      invoke(el, [v("next")]),
      "disabled",
      fallback(v(!truthy(prop(samples, "length"))), () => {
        v(
          @host.through(
            @host.subtract_sample(prop(samples, "length"), v(1)),
            cursor,
          ),
        )
      }),
    )
    |> ignore
    put(invoke(el, [v("pin")]), "disabled", v(!truthy(prop(samples, "length"))))
    |> ignore
    put(invoke(el, [v("unpin")]), "disabled", v(!truthy(reference))) |> ignore
    put(
      invoke(el, [v("cursor")]),
      "max",
      invoke(global_value("String"), [
        call(global_value("Math"), "max", [
          v(0),
          @host.subtract_sample(prop(samples, "length"), v(1)),
        ]),
      ]),
    )
    |> ignore
    put(
      invoke(el, [v("cursor")]),
      "value",
      invoke(global_value("String"), [cursor]),
    )
    |> ignore
    let channel : V = invoke(global_value("Number"), [
      fallback(prop(invoke(el, [v("channel")]), "value"), () => v(0)),
    ])
    let s : V = lookup(samples, cursor)
    if truthy(
        v(
          same(
            prop(invoke(el, [v("compare")]), "value"),
            invoke(global_value("String"), [channel]),
          ),
        ),
      ) {
      put(invoke(el, [v("compare")]), "value", v("")) |> ignore
    }
    let compared : V = prop(invoke(el, [v("compare")]), "value")
    let channels : V = if truthy(v(same(compared, v("")))) {
      sequence([channel])
    } else {
      sequence([channel, invoke(global_value("Number"), [compared])])
    }
    put(
      invoke(el, [v("compare")]),
      "disabled",
      fallback(v(!truthy(projection)), () => {
        v(@host.before(prop(prop(projection, "channels"), "length"), v(2)))
      }),
    )
    |> ignore
    for option in entries(prop(invoke(el, [v("compare")]), "children")) {
      put(
        option,
        "disabled",
        v(
          same(prop(option, "value"), invoke(global_value("String"), [channel])),
        ),
      )
      |> ignore
    }
    put(
      invoke(el, [v("plot")]),
      "innerHTML",
      if truthy(s) {
        call(
          call(channels, "map", [
            v((i : V) => {
              telemetry_s_v_g(
                samples,
                lookup(prop(projection, "channels"), i),
                i,
                cursor,
                reference,
                zh,
              )
            }),
          ]),
          "join",
          [v("")],
        )
      } else {
        v("")
      },
    )
    |> ignore
    let measurements : V = invoke(el, [v("measurement")])
    let details : V = invoke(el, [v("details")])
    if truthy(then_value(s, () => reference)) {
      let elapsed : V = @host.subtract_sample(
        time(prop(s, "timestamp_ms")),
        time(prop(reference, "timestamp_ms")),
      )
      let gaps : V = call(global_value("Math"), "abs", [
        @host.subtract_sample(prop(s, "segment"), prop(reference, "segment")),
      ])
      let lines : V = if truthy(zh) {
        sequence([
          v(
            "参考时间戳：" +
            string(prop(reference, "timestamp_ms")) +
            " ms，原始样本 " +
            string(prop(reference, "source_sample_index")),
          ),
          v(
            "当前时间戳：" +
            string(prop(s, "timestamp_ms")) +
            " ms，原始样本 " +
            string(prop(s, "source_sample_index")),
          ),
          v("时间差（当前 − 参考）：" + string(elapsed) + " ms"),
          v("跨越的缺失区间：" + string(gaps)),
        ])
      } else {
        sequence([
          v(
            "Reference timestamp: " +
            string(prop(reference, "timestamp_ms")) +
            " ms · source sample " +
            string(prop(reference, "source_sample_index")),
          ),
          v(
            "Current timestamp: " +
            string(prop(s, "timestamp_ms")) +
            " ms · source sample " +
            string(prop(s, "source_sample_index")),
          ),
          v(
            "Signed elapsed (current − reference): " + string(elapsed) + " ms",
          ),
          v("Unobserved gaps crossed: " + string(gaps)),
        ])
      }
      for i in entries(channels) {
        let c : V = lookup(prop(projection, "channels"), i)
        let delta : V = @host.subtract_sample(
          lookup(prop(s, "values"), i),
          lookup(prop(reference, "values"), i),
        )
        let difference : V = if truthy(
            call(global_value("Number"), "isFinite", [delta]),
          ) {
          invoke(global_value("String"), [delta])
        } else if truthy(zh) {
          v("超出数值范围")
        } else {
          v("outside representable range")
        }
        call(lines, "push", [
          if truthy(zh) {
            v(
              string(prop(c, "channel")) +
              " (" +
              string(prop(c, "unit_label")) +
              ")：参考 " +
              string(lookup(prop(reference, "values"), i)) +
              "，当前 " +
              string(lookup(prop(s, "values"), i)) +
              "，差值 " +
              string(difference),
            )
          } else {
            v(
              string(prop(c, "channel")) +
              " (" +
              string(prop(c, "unit_label")) +
              "): reference " +
              string(lookup(prop(reference, "values"), i)) +
              "; current " +
              string(lookup(prop(s, "values"), i)) +
              "; difference " +
              string(difference),
            )
          },
        ])
        |> ignore
      }
      call(lines, "push", [
        if truthy(zh) {
          v(
            "仅比较端点。差值采用浮点运算。未进行插值、速率计算、相关性分析或物理推断。",
          )
        } else {
          v(
            "Endpoint differences only. Numeric differences use floating-point arithmetic. No interpolation, rate, correlation or physical conclusion.",
          )
        },
      ])
      |> ignore
      put(measurements, "textContent", call(lines, "join", [v("\n")])) |> ignore
    } else {
      put(
        measurements,
        "textContent",
        if truthy(zh) {
          v("请先选取参考观测，再查看前后变化。")
        } else {
          v("Pin an observation to measure recorded before/after change.")
        },
      )
      |> ignore
    }
    if truthy(s) {
      let values : V = call(channels, "map", [
        v((i : V) => {
          v(
            string(prop(lookup(prop(projection, "channels"), i), "channel")) +
            ": " +
            string(lookup(prop(s, "values"), i)) +
            " " +
            string(prop(lookup(prop(projection, "channels"), i), "unit_label")),
          )
        }),
      ])
      let counts : V = if truthy(zh) {
        v(
          "原始样本数：" +
          string(prop(projection, "source_sample_count")) +
          "，加载的观测数：" +
          string(prop(prop(projection, "samples"), "length")),
        )
      } else {
        v(
          "Source recording samples: " +
          string(prop(projection, "source_sample_count")) +
          " · loaded projection observations: " +
          string(prop(prop(projection, "samples"), "length")),
        )
      }
      let fields : V = if truthy(zh) {
        sequence([
          v(
            "历史观测 " +
            string(@host.add_sample(cursor, v(1))) +
            "/" +
            string(prop(samples, "length")),
          ),
          v("记录时间戳：" + string(prop(s, "timestamp_ms")) + " ms"),
          v("原始样本序号：" + string(prop(s, "source_sample_index"))),
          v(
            "原始分段：" +
            string(prop(s, "segment")) +
            "，与上一条观测相连：" +
            string(
              if truthy(prop(s, "connected")) {
                v("是")
              } else {
                v("否")
              },
            ),
          ),
        ])
      } else {
        sequence([
          v(
            "Historical observation " +
            string(@host.add_sample(cursor, v(1))) +
            "/" +
            string(prop(samples, "length")),
          ),
          v("Recorded timestamp: " + string(prop(s, "timestamp_ms")) + " ms"),
          v("Source sample index: " + string(prop(s, "source_sample_index"))),
          v(
            "Original segment: " +
            string(prop(s, "segment")) +
            "; connected to prior artifact observation: " +
            string(prop(s, "connected")),
          ),
        ])
      }
      put(
        details,
        "textContent",
        call(
          sequence(
            spread([
              v(call(global_value("Array"), "from", [fields])),
              v(call(global_value("Array"), "from", [values])),
              sequence([counts]),
            ]).cast(),
          ),
          "join",
          [v("\n")],
        ),
      )
      |> ignore
    } else {
      put(
        details,
        "textContent",
        if truthy(zh) {
          v("此时间范围内没有观测数据。")
        } else {
          v("No observations in this window.")
        },
      )
      |> ignore
    }
    put(details, "hidden", put(measurements, "hidden", v(!truthy(s)))) |> ignore
    put(
      invoke(el, [v("exact")]),
      "value",
      fallback(opt(s, "timestamp_ms"), () => v("")),
    )
    |> ignore
    undef()
  }
  fn clear() -> V {
    ({
      projection = absent
      projection
    })
    |> ignore
    ({
      samples = sequence([])
      samples
    })
    |> ignore
    ({
      cursor = v(0)
      cursor
    })
    |> ignore
    ({
      reference = absent
      reference
    })
    |> ignore
    put(
      invoke(el, [v("start")]),
      "value",
      put(invoke(el, [v("end")]), "value", v("")),
    )
    |> ignore
    call(invoke(el, [v("channel")]), "replaceChildren", []) |> ignore
    call(invoke(el, [v("compare")]), "replaceChildren", []) |> ignore
    put(invoke(el, [v("compare")]), "value", v("")) |> ignore
    render() |> ignore
    undef()
  }
  fn apply_window() -> V {
    ({
      reference = absent
      reference
    })
    |> ignore
    let attempted = wrap_exception(() => {
      ({
        samples = select_telemetry_window(
          projection,
          prop(invoke(el, [v("start")]), "value"),
          prop(invoke(el, [v("end")]), "value"),
        )
        samples
      })
      |> ignore
      ({
        cursor = v(0)
        cursor
      })
      |> ignore
      render() |> ignore
      put(
        invoke(el, [v("status")]),
        "textContent",
        if truthy(prop(samples, "length")) {
          v(
            string(prop(samples, "length")) +
            " recorded observations in the inclusive window.",
          )
        } else {
          v(
            "No observations in this window. Widen the window or choose Full projection.",
          )
        },
      )
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        ({
          samples = sequence([])
          samples
        })
        |> ignore
        ({
          cursor = v(0)
          cursor
        })
        |> ignore
        render() |> ignore
        put(
          invoke(el, [v("status")]),
          "textContent",
          prop(error_value, "message"),
        )
        |> ignore
      }
    }
    undef()
  }
  fn reset() -> V {
    put(
      invoke(el, [v("start")]),
      "value",
      prop(lookup(prop(projection, "samples"), v(0)), "timestamp_ms"),
    )
    |> ignore
    put(
      invoke(el, [v("end")]),
      "value",
      prop(
        call(prop(projection, "samples"), "at", [v(-number(v(1)))]),
        "timestamp_ms",
      ),
    )
    |> ignore
    apply_window() |> ignore
    undef()
  }
  call(invoke(el, [v("file")]), "addEventListener", [
    v("change"),
    v(() => {
      promise(() => {
        let token : V = {
          generation = @host.add_sample(generation, v(1))
          generation
        }
        let file : V = @host.checked(() => {
          optional_lookup(prop(invoke(el, [v("file")]), "files"), v(0))
        })
        @host.checked(() => clear()) |> ignore
        if truthy(v(!truthy(file))) {
          @host.checked(() => {
            put(
              invoke(el, [v("status")]),
              "textContent",
              v("Choose a local projection."),
            )
          })
          |> ignore
          return undef()
        }
        @host.checked(() => {
          put(
            invoke(el, [v("status")]),
            "textContent",
            v("Reading local projection…"),
          )
        })
        |> ignore
        let attempted = wrap_async(() => {
          if truthy(
              @host.checked(() => {
                fallback(
                  fallback(
                    v(
                      !truthy(
                        call(global_value("Number"), "isSafeInteger", [
                          prop(file, "size"),
                        ]),
                      ),
                    ),
                    () => {
                      v(
                        @host.before(k_projection_bytes.val, prop(file, "size")),
                      )
                    },
                  ),
                  () => v(@host.before(prop(file, "size"), v(0))),
                )
              }),
            ) {
            return @host.reject(
              make(global_value("Error"), [
                v("Choose a file no larger than 2 MiB."),
              ]),
            )
          }
          let text : V = wait(() => call(file, "text", []))
          if truthy(v(!same(token, generation))) {
            return undef()
          }
          @host.checked(() => {
            projection = inspect_telemetry_projection(text)
            projection
          })
          |> ignore
          @host.checked(() => {
            call(
              invoke(el, [v("channel")]),
              "replaceChildren",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(prop(projection, "channels"), "map", [
                      v((c : V, i : V) => {
                        let option : V = call(
                          prop(root, "ownerDocument"),
                          "createElement",
                          [v("option")],
                        )
                        put(option, "translate", v(false)) |> ignore
                        put(
                          option,
                          "value",
                          invoke(global_value("String"), [i]),
                        )
                        |> ignore
                        put(
                          option,
                          "textContent",
                          v(
                            string(prop(c, "channel")) +
                            " (" +
                            string(prop(c, "unit_label")) +
                            ")",
                          ),
                        )
                        |> ignore
                        return option
                      }),
                    ]),
                  ]),
                ),
              ]).cast(),
            )
          })
          |> ignore
          let none : V = @host.checked(() => {
            call(prop(root, "ownerDocument"), "createElement", [v("option")])
          })
          @host.checked(() => put(none, "value", v(""))) |> ignore
          @host.checked(() => {
            put(none, "textContent", v("None (single channel)"))
          })
          |> ignore
          @host.checked(() => {
            call(
              invoke(el, [v("compare")]),
              "replaceChildren",
              spread([
                sequence([none]),
                v(
                  call(global_value("Array"), "from", [
                    call(prop(projection, "channels"), "map", [
                      v((c : V, i : V) => {
                        let option : V = call(
                          prop(root, "ownerDocument"),
                          "createElement",
                          [v("option")],
                        )
                        put(option, "translate", v(false)) |> ignore
                        put(
                          option,
                          "value",
                          invoke(global_value("String"), [i]),
                        )
                        |> ignore
                        put(
                          option,
                          "textContent",
                          v(
                            string(prop(c, "channel")) +
                            " (" +
                            string(prop(c, "unit_label")) +
                            ")",
                          ),
                        )
                        |> ignore
                        return option
                      }),
                    ]),
                  ]),
                ),
              ]).cast(),
            )
          })
          |> ignore
          @host.checked(() => put(invoke(el, [v("channel")]), "value", v("0")))
          |> ignore
          @host.checked(() => put(invoke(el, [v("compare")]), "value", v("")))
          |> ignore
          @host.checked(() => reset()) |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            let error_value = thrown
            if truthy(v(!same(token, generation))) {
              return undef()
            }
            @host.checked(() => clear()) |> ignore
            @host.checked(() => {
              put(
                invoke(el, [v("status")]),
                "textContent",
                prop(error_value, "message"),
              )
            })
            |> ignore
          }
        }
        undef()
      })
    }),
  ])
  |> ignore
  call(invoke(el, [v("window")]), "addEventListener", [
    v("click"),
    v(() => {
      if truthy(projection) {
        apply_window() |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("reset")]), "addEventListener", [
    v("click"),
    v(() => {
      if truthy(projection) {
        reset() |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("channel")]), "addEventListener", [v("change"), v(render)])
  |> ignore
  call(invoke(el, [v("compare")]), "addEventListener", [v("change"), v(render)])
  |> ignore
  call(invoke(el, [v("pin")]), "addEventListener", [
    v("click"),
    v(() => {
      ({
        reference = fallback(lookup(samples, cursor), () => absent)
        reference
      })
      |> ignore
      render() |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("unpin")]), "addEventListener", [
    v("click"),
    v(() => {
      ({
        reference = absent
        reference
      })
      |> ignore
      render() |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("prev")]), "addEventListener", [
    v("click"),
    v(() => {
      ({
        cursor = call(global_value("Math"), "max", [
          v(0),
          @host.subtract_sample(cursor, v(1)),
        ])
        cursor
      })
      |> ignore
      render() |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("next")]), "addEventListener", [
    v("click"),
    v(() => {
      ({
        cursor = call(global_value("Math"), "min", [
          @host.subtract_sample(prop(samples, "length"), v(1)),
          @host.add_sample(cursor, v(1)),
        ])
        cursor
      })
      |> ignore
      render() |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("cursor")]), "addEventListener", [
    v("input"),
    v(() => {
      ({
        cursor = call(global_value("Math"), "max", [
          v(0),
          call(global_value("Math"), "min", [
            @host.subtract_sample(prop(samples, "length"), v(1)),
            invoke(global_value("Number"), [
              prop(invoke(el, [v("cursor")]), "value"),
            ]),
          ]),
        ])
        cursor
      })
      |> ignore
      render() |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("seek")]), "addEventListener", [
    v("click"),
    v(() => {
      let attempted = wrap_exception(() => {
        let t : V = time(prop(invoke(el, [v("exact")]), "value"))
        let index : V = call(samples, "findIndex", [
          v((s : V) => v(same(time(prop(s, "timestamp_ms")), t))),
        ])
        if truthy(v(@host.before(index, v(0)))) {
          return throw_value(
            make(global_value("Error"), [
              v("No exact observation at this timestamp in the current window."),
            ]),
          )
        }
        ({
          cursor = index
          cursor
        })
        |> ignore
        render() |> ignore
        put(
          invoke(el, [v("status")]),
          "textContent",
          v("Exact recorded observation selected."),
        )
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          put(
            invoke(el, [v("status")]),
            "textContent",
            prop(error_value, "message"),
          )
          |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  let cancel : V = v(() => {
    ({
      generation = @host.add_sample(generation, v(1))
      generation
    })
    |> ignore
    put(invoke(el, [v("file")]), "value", v("")) |> ignore
    clear() |> ignore
    put(
      invoke(el, [v("status")]),
      "textContent",
      v("Choose a local projection."),
    )
    |> ignore
    undef()
  })
  call(invoke(el, [v("close")]), "addEventListener", [
    v("click"),
    v(() => {
      invoke(cancel, []) |> ignore
      call(dialog, "close", []) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(dialog, "addEventListener", [v("cancel"), cancel]) |> ignore
  call(dialog, "addEventListener", [v("close"), cancel]) |> ignore
  call(launcher, "addEventListener", [
    v("click"),
    v(() => {
      if truthy(v(!truthy(prop(dialog, "open")))) {
        call(dialog, "showModal", []) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  render() |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  k_projection_bytes.val = @host.multiply_sample(
    @host.multiply_sample(v(2), v(1024)),
    v(1024),
  )
  k_max_int64.val = v(9223372036854775807L)
  integer.val = v((value : V) => {
    then_value(call(global_value("Number"), "isSafeInteger", [value]), () => {
      v(@host.through(v(0), value))
    })
  })
  label.val = v((value : V) => {
    then_value(
      then_value(
        then_value(v(same(v(type_name(value)), v("string"))), () => {
          call(value, "trim", [])
        }),
        () => v(@host.through(prop(value, "length"), v(1024))),
      ),
      () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [
                v("[\\u0000-\\u0008\\u000a-\\u001f\\ufffe\\uffff]"),
                v("u"),
              ]),
              "test",
              [value],
            ),
          ),
        )
      },
    )
  })
  escape.val = v((value : V) => {
    call(invoke(global_value("String"), [value]), "replace", [
      make(global_value("RegExp"), [v("[&<>\"']"), v("g")]),
      v((ch : V) => {
        lookup(
          obj([
            ("&", v("&amp;")),
            ("<", v("&lt;")),
            (">", v("&gt;")),
            ("\"", v("&quot;")),
            ("'", v("&apos;")),
          ]),
          ch,
        )
      }),
    ])
  })
  obj([
    ("PROJECTION_BYTES", k_projection_bytes.val),
    ("inspectTelemetryProjection", v(inspect_telemetry_projection)),
    ("selectTelemetryWindow", v(select_telemetry_window)),
    ("telemetrySVG", v(telemetry_s_v_g)),
    ("mountTelemetryReview", v(mount_telemetry_review)),
  ])
}
