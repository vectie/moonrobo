///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  make,
  put,
  truthy,
  same,
  obj,
  sequence,
  entries,
  optional_method,
  wrap_exception,
  fallthrough,
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  invoke(
    v(() => {
      let key : V = v("moonrobo.theme")
      let mut theme : V = v("dark")
      let attempted = wrap_exception(() => {
        if truthy(
            v(
              same(
                call(global_value("localStorage"), "getItem", [key]),
                v("light"),
              ),
            ),
          ) {
          ({
            theme = v("light")
            theme
          })
          |> ignore
        }
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => ignore(thrown)
      }
      let root : V = prop(global_value("document"), "documentElement")
      fn sync_buttons() -> V {
        let chinese : V = call(prop(root, "lang"), "startsWith", [v("zh")])
        let label : V = if truthy(v(same(theme, v("dark")))) {
          if truthy(chinese) {
            v("切换浅色模式")
          } else {
            v("Switch to light mode")
          }
        } else if truthy(chinese) {
          v("切换深色模式")
        } else {
          v("Switch to dark mode")
        }
        for
          button in entries(
            call(global_value("document"), "querySelectorAll", [
              v("[data-theme-toggle]"),
            ]),
          ) {
          if truthy(v(!same(prop(button, "title"), label))) {
            put(button, "title", label) |> ignore
          }
          if truthy(
              v(!same(call(button, "getAttribute", [v("aria-label")]), label)),
            ) {
            call(button, "setAttribute", [v("aria-label"), label]) |> ignore
          }
          call(button, "setAttribute", [
            v("aria-pressed"),
            invoke(global_value("String"), [v(same(theme, v("light")))]),
          ])
          |> ignore
        }
        undef()
      }
      fn apply_value() -> V {
        put(prop(root, "dataset"), "theme", theme) |> ignore
        put(prop(root, "style"), "colorScheme", theme) |> ignore
        sync_buttons() |> ignore
        call(global_value("window"), "dispatchEvent", [
          make(global_value("CustomEvent"), [
            v("moonrobo:theme-change"),
            obj([("detail", obj([("theme", theme)]))]),
          ]),
        ])
        |> ignore
        undef()
      }
      apply_value() |> ignore
      call(global_value("document"), "addEventListener", [
        v("click"),
        v((event : V) => {
          if truthy(
              v(
                !truthy(
                  optional_method(prop(event, "target"), "closest", [
                    v("[data-theme-toggle]"),
                  ]),
                ),
              ),
            ) {
            return undef()
          }
          ({
            theme = if truthy(v(same(theme, v("dark")))) {
              v("light")
            } else {
              v("dark")
            }
            theme
          })
          |> ignore
          let attempted = wrap_exception(() => {
            call(global_value("localStorage"), "setItem", [key, theme])
            |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => ignore(thrown)
          }
          apply_value() |> ignore
          undef()
        }),
      ])
      |> ignore
      call(
        make(global_value("MutationObserver"), [v(sync_buttons)]),
        "observe",
        [root, obj([("childList", v(true)), ("subtree", v(true))])],
      )
      |> ignore
      call(
        make(global_value("MutationObserver"), [v(sync_buttons)]),
        "observe",
        [
          root,
          obj([
            ("attributes", v(true)),
            ("attributeFilter", sequence([v("lang")])),
          ]),
        ],
      )
      |> ignore
      call(global_value("window"), "addEventListener", [
        v("storage"),
        v((event : V) => {
          if truthy(v(!same(prop(event, "key"), key))) {
            return undef()
          }
          ({
            theme = if truthy(v(same(prop(event, "newValue"), v("light")))) {
              v("light")
            } else {
              v("dark")
            }
            theme
          })
          |> ignore
          apply_value() |> ignore
          undef()
        }),
      ])
      |> ignore
      undef()
    }),
    [],
  )
  |> ignore
  obj([])
}
