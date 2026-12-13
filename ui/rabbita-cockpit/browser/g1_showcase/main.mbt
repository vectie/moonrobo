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
  number,
  same,
  combine,
  obj,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  wait,
  promise,
  scalar,
}

///|
let query_node : Ref[V] = Ref(undef())

///|
let standalone : Ref[V] = Ref(undef())

///|
let reduce : Ref[V] = Ref(undef())

///|
let hero : Ref[V] = Ref(undef())

///|
let toggle : Ref[V] = Ref(undef())

///|
let visible : Ref[V] = Ref(undef())

///|
let requested : Ref[V] = Ref(undef())

///|
fn sync_film() -> V {
  if truthy(
      then_value(
        then_value(
          then_value(v(!truthy(standalone.val)), () => requested.val),
          () => visible.val,
        ),
        () => v(!truthy(prop(global_value("document"), "hidden"))),
      ),
    ) {
    call(call(hero.val, "play", []), "catch", [
      v(() => {
        ({
          requested.val = v(false)
          requested.val
        })
        |> ignore
        reflect() |> ignore
        undef()
      }),
    ])
    |> ignore
  } else {
    call(hero.val, "pause", []) |> ignore
  }
  undef()
}

///|
fn reflect() -> V {
  let on : V = v(!truthy(prop(hero.val, "paused")))
  call(toggle.val, "setAttribute", [
    v("aria-label"),
    if truthy(on) {
      v("Pause hero film")
    } else {
      v("Play hero film")
    },
  ])
  |> ignore
  put(
    prop(toggle.val, "firstElementChild"),
    "textContent",
    if truthy(on) {
      v("⏸")
    } else {
      v("▶")
    },
  )
  |> ignore
  undef()
}

///|
let menu : Ref[V] = Ref(undef())

///|
let reel : Ref[V] = Ref(undef())

///|
let dots : Ref[V] = Ref(undef())

///|
fn go(i : V) -> V {
  let step : V = v(
    number(prop(lookup(prop(reel.val, "children"), v(1)), "offsetLeft")) -
    number(prop(lookup(prop(reel.val, "children"), v(0)), "offsetLeft")),
  )
  call(reel.val, "scrollTo", [
    obj([
      ("left", v(number(i) * number(step))),
      (
        "behavior",
        if truthy(prop(reduce.val, "matches")) {
          v("instant")
        } else {
          v("smooth")
        },
      ),
    ]),
  ])
  |> ignore
  undef()
}

///|
let qs : Ref[V] = Ref(undef())

///|
let expand : Ref[V] = Ref(undef())

///|
fn sync_faq() -> V {
  put(
    expand.val,
    "textContent",
    if truthy(call(qs.val, "every", [v((q : V) => prop(q, "open"))])) {
      v("Collapse all ⌃")
    } else {
      v("Expand all ⌄")
    },
  )
  |> ignore
  undef()
}

///|
let both : Ref[V] = Ref(undef())

///|
fn draw_returns(rows : V) -> V {
  if truthy(fallback(v(!truthy(prop(rows, "length"))), () => standalone.val)) {
    return undef()
  }
  let plot : V = invoke(query_node.val, [v("returns-plot")])
  let slider : V = invoke(query_node.val, [v("inspect-return")])
  let x : V = v((i : V) => {
    combine(
      v(43),
      v(
        number(i) *
        690.0 /
        number(
          call(global_value("Math"), "max", [
            v(1),
            v(scalar(rows, "length") - 1.0),
          ]),
        ),
      ),
    )
  })
  let y : V = v((r : V) => v(195.0 - number(r) * 168.0))
  let svg : V = v((tag : V, props : V, content : V) => {
    let el : V = call(global_value("document"), "createElementNS", [
      v("http://www.w3.org/2000/svg"),
      tag,
    ])
    for
      element_3117 in entries(call(global_value("Object"), "entries", [props])) {
      let group_3117 : V = element_3117
      let k : V = opt(group_3117, "0")
      let v_value : V = opt(group_3117, "1")
      call(el, "setAttribute", [k, v_value]) |> ignore
    }
    if truthy(v(!same(content, undef()))) {
      put(el, "textContent", content) |> ignore
    }
    call(plot, "append", [el]) |> ignore
    return el
  })
  for n in entries(sequence([v(0), v(0.25), v(0.5), v(0.75), v(1)])) {
    invoke(svg, [
      v("line"),
      obj([
        ("x1", v(40)),
        ("y1", invoke(y, [n])),
        ("x2", v(739)),
        ("y2", invoke(y, [n])),
        ("stroke", v("#dcdce0")),
      ]),
    ])
    |> ignore
    invoke(svg, [
      v("text"),
      obj([
        ("x", v(32)),
        ("y", combine(invoke(y, [n]), v(4))),
        ("text-anchor", v("end")),
        ("fill", v("#62626a")),
        ("font-size", v(12)),
      ]),
      call(n, "toFixed", [v(2)]),
    ])
    |> ignore
  }
  let marker : V = invoke(svg, [
    v("line"),
    obj([
      ("x1", invoke(x, [v(0)])),
      ("x2", invoke(x, [v(0)])),
      ("y1", v(16)),
      ("y2", v(198)),
      ("stroke", v("#49494f")),
      ("stroke-dasharray", v("3 3")),
    ]),
  ])
  for element_3737 in entries(call(rows, "entries", [])) {
    let group_3737 : V = element_3737
    let i : V = opt(group_3737, "0")
    let r : V = opt(group_3737, "1")
    invoke(svg, [
      v("line"),
      obj([
        ("x1", invoke(x, [i])),
        ("x2", invoke(x, [i])),
        ("y1", invoke(y, [prop(r, "early_return")])),
        ("y2", invoke(y, [prop(r, "final_return")])),
        ("stroke", v("#cfdcec")),
        ("stroke-width", v(2)),
      ]),
    ])
    |> ignore
    invoke(svg, [
      v("circle"),
      obj([
        ("cx", invoke(x, [i])),
        ("cy", invoke(y, [prop(r, "early_return")])),
        ("r", v(3.8)),
        ("fill", v("#83838a")),
      ]),
    ])
    |> ignore
    invoke(svg, [
      v("circle"),
      obj([
        ("cx", invoke(x, [i])),
        ("cy", invoke(y, [prop(r, "final_return")])),
        ("r", v(3.8)),
        ("fill", v("#0071df")),
      ]),
    ])
    |> ignore
  }
  invoke(svg, [
    v("text"),
    obj([
      ("x", v(40)),
      ("y", v(218)),
      ("fill", v("#62626a")),
      ("font-size", v(12)),
    ]),
    v("1"),
  ])
  |> ignore
  invoke(svg, [
    v("text"),
    obj([
      ("x", v(739)),
      ("y", v(218)),
      ("text-anchor", v("end")),
      ("fill", v("#62626a")),
      ("font-size", v(12)),
    ]),
    invoke(global_value("String"), [prop(rows, "length")]),
  ])
  |> ignore
  put(slider, "max", prop(rows, "length")) |> ignore
  fn select_value(i : V) -> V {
    let r : V = lookup(rows, i)
    call(marker, "setAttribute", [v("x1"), invoke(x, [i])]) |> ignore
    call(marker, "setAttribute", [v("x2"), invoke(x, [i])]) |> ignore
    put(slider, "value", combine(i, v(1))) |> ignore
    put(
      invoke(query_node.val, [v("return-detail")]),
      "value",
      combine(
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(combine(i, v(1)), v("/")),
                    prop(rows, "length"),
                  ),
                  v(" · "),
                ),
                call(call(prop(r, "clip"), "split", [v("/")]), "at", [v(-1.0)]),
              ),
              v(" · "),
            ),
            call(prop(r, "early_return"), "toFixed", [v(4)]),
          ),
          v(" → "),
        ),
        call(prop(r, "final_return"), "toFixed", [v(4)]),
      ),
    )
    |> ignore
    undef()
  }
  put(
    slider,
    "oninput",
    v(() => {
      select_value(
        v(number(invoke(global_value("Number"), [prop(slider, "value")])) - 1.0),
      )
    }),
  )
  |> ignore
  put(
    plot,
    "onpointermove",
    v((e : V) => {
      let b : V = call(plot, "getBoundingClientRect", [])
      select_value(
        call(global_value("Math"), "min", [
          v(scalar(rows, "length") - 1.0),
          call(global_value("Math"), "max", [
            v(0),
            call(global_value("Math"), "round", [
              v(
                (
                  (number(prop(e, "clientX")) - number(prop(b, "left"))) /
                  number(prop(b, "width")) *
                  750.0 -
                  43.0
                ) /
                690.0 *
                (scalar(rows, "length") - 1.0),
              ),
            ]),
          ]),
        ]),
      )
      |> ignore
      undef()
    }),
  )
  |> ignore
  put(invoke(query_node.val, [v("returns-figure")]), "hidden", v(false))
  |> ignore
  select_value(v(0)) |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  promise(() => {
    query_node.val = v((id : V) => {
      call(global_value("document"), "getElementById", [id])
    })
    standalone.val = call(
      prop(prop(global_value("document"), "documentElement"), "classList"),
      "contains",
      [v("demo-only")],
    )
    reduce.val = invoke(global_value("matchMedia"), [
      v("(prefers-reduced-motion: reduce)"),
    ])
    hero.val = invoke(query_node.val, [v("hero-film")])
    toggle.val = invoke(query_node.val, [v("hero-play")])
    visible.val = v(false)
    requested.val = v(!truthy(prop(reduce.val, "matches")))
    put(
      toggle.val,
      "onclick",
      v(() => {
        ({
          requested.val = prop(hero.val, "paused")
          requested.val
        })
        |> ignore
        sync_film() |> ignore
        undef()
      }),
    )
    |> ignore
    call(hero.val, "addEventListener", [v("play"), v(reflect)]) |> ignore
    call(hero.val, "addEventListener", [v("pause"), v(reflect)]) |> ignore
    call(
      make(global_value("IntersectionObserver"), [
        v((arg_0 : V) => {
          let group_929 : V = arg_0
          let entry : V = opt(group_929, "0")
          ({
            visible.val = prop(entry, "isIntersecting")
            visible.val
          })
          |> ignore
          sync_film() |> ignore
          undef()
        }),
      ]),
      "observe",
      [hero.val],
    )
    |> ignore
    call(global_value("document"), "addEventListener", [
      v("visibilitychange"),
      v(sync_film),
    ])
    |> ignore
    call(reduce.val, "addEventListener", [
      v("change"),
      v(() => {
        ({
          requested.val = v(!truthy(prop(reduce.val, "matches")))
          requested.val
        })
        |> ignore
        sync_film() |> ignore
        undef()
      }),
    ])
    |> ignore
    menu.val = invoke(query_node.val, [v("explore")])
    call(menu.val, "addEventListener", [
      v("click"),
      v((e : V) => {
        if truthy(call(prop(e, "target"), "closest", [v("a")])) {
          put(menu.val, "open", v(false)) |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    call(global_value("document"), "addEventListener", [
      v("click"),
      v((e : V) => {
        if truthy(v(!truthy(call(menu.val, "contains", [prop(e, "target")])))) {
          put(menu.val, "open", v(false)) |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    call(global_value("document"), "addEventListener", [
      v("keydown"),
      v((e : V) => {
        if truthy(
            then_value(v(same(prop(e, "key"), v("Escape"))), () => {
              prop(menu.val, "open")
            }),
          ) {
          put(menu.val, "open", v(false)) |> ignore
          call(call(menu.val, "querySelector", [v("summary")]), "focus", [])
          |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    reel.val = invoke(query_node.val, [v("reel")])
    dots.val = sequence(
      spread([
        v(
          call(global_value("Array"), "from", [
            call(global_value("document"), "querySelectorAll", [
              v(".reel-nav button"),
            ]),
          ]),
        ),
      ]).cast(),
    )
    call(dots.val, "forEach", [
      v((d : V, i : V) => put(d, "onclick", v(() => go(i)))),
    ])
    |> ignore
    call(reel.val, "addEventListener", [
      v("scroll"),
      v(() => {
        let step : V = v(
          number(prop(lookup(prop(reel.val, "children"), v(1)), "offsetLeft")) -
          number(prop(lookup(prop(reel.val, "children"), v(0)), "offsetLeft")),
        )
        let current : V = call(global_value("Math"), "round", [
          v(number(prop(reel.val, "scrollLeft")) / number(step)),
        ])
        call(dots.val, "forEach", [
          v((d : V, i : V) => {
            call(d, "setAttribute", [v("aria-pressed"), v(same(i, current))])
          }),
        ])
        |> ignore
        undef()
      }),
      obj([("passive", v(true))]),
    ])
    |> ignore
    qs.val = sequence(
      spread([
        v(
          call(global_value("Array"), "from", [
            call(global_value("document"), "querySelectorAll", [v(".qa")]),
          ]),
        ),
      ]).cast(),
    )
    expand.val = invoke(query_node.val, [v("expand")])
    put(
      expand.val,
      "onclick",
      v(() => {
        let on : V = v(
          !truthy(call(qs.val, "every", [v((q : V) => prop(q, "open"))])),
        )
        call(qs.val, "forEach", [v((q : V) => put(q, "open", on))]) |> ignore
        sync_faq() |> ignore
        undef()
      }),
    )
    |> ignore
    call(qs.val, "forEach", [
      v((q : V) => call(q, "addEventListener", [v("toggle"), v(sync_faq)])),
    ])
    |> ignore
    both.val = call(global_value("document"), "querySelectorAll", [
      v(".paired video"),
    ])
    put(
      invoke(query_node.val, [v("paired-play")]),
      "onclick",
      v(() => {
        promise(() => {
          for v_value in entries(both.val) {
            @host.checked(() => put(v_value, "muted", v(true))) |> ignore
            @host.checked(() => put(v_value, "currentTime", v(0))) |> ignore
          }
          wait(() => {
            call(global_value("Promise"), "allSettled", [
              call(
                sequence(
                  spread([v(call(global_value("Array"), "from", [both.val]))]).cast(),
                ),
                "map",
                [v((v_value : V) => call(v_value, "play", []))],
              ),
            ])
          })
          |> ignore
          undef()
        })
      }),
    )
    |> ignore
    obj([("standalone", standalone.val), ("drawReturns", v(draw_returns))])
  })
}
