///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  put,
  lookup,
  truthy,
  number,
  same,
  obj,
  sequence,
  spread,
  fallback,
  then_value,
  default_value,
}

///|
fn install_inspection_focus(app : V, arg_1 : V) -> V {
  let win : V = default_value(arg_1, () => global_value("window"))
  let stack : V = sequence([])
  let mut source : V = undef()
  call(app, "addEventListener", [
    v("click"),
    v((event : V) => {
      let trigger : V = call(prop(event, "target"), "closest", [
        v("button,summary"),
      ])
      if truthy(v(!truthy(trigger))) {
        return undef()
      }
      ({
        source = obj([
          ("key", prop(prop(trigger, "dataset"), "attemptKey")),
          ("id", prop(trigger, "id")),
          (
            "primary",
            call(prop(trigger, "classList"), "contains", [
              v("operator-next-action"),
            ]),
          ),
          (
            "all",
            call(prop(trigger, "classList"), "contains", [v("attempt-all")]),
          ),
          ("link", prop(prop(trigger, "dataset"), "workLink")),
          (
            "secondary",
            call(prop(trigger, "classList"), "contains", [v("work-secondary")]),
          ),
          ("scroll", prop(win, "scrollY")),
        ])
        source
      })
      |> ignore
      undef()
    }),
    v(true),
  ])
  |> ignore
  put(
    win,
    "__moonroboInspection",
    v((depth : V, returning : V) => {
      let page : V = call(app, "querySelector", [v("#workspace-content")])
      if truthy(v(!truthy(page))) {
        return undef()
      }
      if truthy(v(!truthy(returning))) {
        put(stack, "length", v(number(depth) - 1.0)) |> ignore
        call(stack, "push", [source]) |> ignore
        call(win, "scrollTo", [v(0), v(0)]) |> ignore
        let heading : V = fallback(
          call(page, "querySelector", [v(".attempt-detail")]),
          () => page,
        )
        call(heading, "focus", [obj([("preventScroll", v(true))])]) |> ignore
        return undef()
      }
      let previous : V = lookup(stack, depth)
      put(stack, "length", depth) |> ignore
      let mut target : V = undef()
      if truthy(opt(previous, "key")) {
        ({
          target = call(
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(page, "querySelectorAll", [v("[data-attempt-key]")]),
                  ]),
                ),
              ]).cast(),
            ),
            "find",
            [
              v((el : V) => {
                v(
                  same(
                    prop(prop(el, "dataset"), "attemptKey"),
                    prop(previous, "key"),
                  ),
                )
              }),
            ],
          )
          target
        })
        |> ignore
      } else if truthy(opt(previous, "id")) {
        ({
          target = call(prop(page, "ownerDocument"), "getElementById", [
            prop(previous, "id"),
          ])
          target
        })
        |> ignore
      } else if truthy(opt(previous, "link")) {
        ({
          target = call(
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(page, "querySelectorAll", [v("[data-work-link]")]),
                  ]),
                ),
              ]).cast(),
            ),
            "find",
            [
              v((el : V) => {
                v(
                  same(
                    prop(prop(el, "dataset"), "workLink"),
                    prop(previous, "link"),
                  ),
                )
              }),
            ],
          )
          target
        })
        |> ignore
      } else if truthy(opt(previous, "secondary")) {
        ({
          target = call(page, "querySelector", [v(".work-secondary")])
          target
        })
        |> ignore
      } else if truthy(
          fallback(opt(previous, "primary"), () => opt(previous, "all")),
        ) {
        ({
          target = call(page, "querySelector", [
            if truthy(prop(previous, "primary")) {
              v(".operator-next-action:not(.is-danger)")
            } else {
              v(".attempt-all")
            },
          ])
          target
        })
        |> ignore
      }
      for p = opt(target, "parentElement")
          truthy(then_value(p, () => v(!same(p, page))))
          p = prop(p, "parentElement") {
        if truthy(call(p, "matches", [v("details")])) {
          put(p, "open", v(true)) |> ignore
        }
      }
      call(win, "scrollTo", [
        v(0),
        fallback(opt(previous, "scroll"), () => v(0)),
      ])
      |> ignore
      call(fallback(target, () => page), "focus", [
        obj([("preventScroll", v(true))]),
      ])
      |> ignore
      undef()
    }),
  )
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([("installInspectionFocus", v(install_inspection_focus))])
}
