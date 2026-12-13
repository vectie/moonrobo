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
  put,
  truthy,
  string,
  same,
  obj,
  sequence,
  entries,
  spread,
  fallback,
  optional_method,
}

///|
fn tool_tabs(prefix : V, sections : V) -> V {
  return v(
    "<div class=\"workspace-tabs\" role=\"tablist\" aria-label=\"Tool sections\">" +
    string(
      call(
        call(sections, "map", [
          v((arg_0 : V, index : V) => {
            let group_217 : V = arg_0
            let key : V = opt(group_217, "0")
            let label : V = opt(group_217, "1")
            let icon : V = opt(group_217, "2")
            v(
              "<button class=\"workspace-tab tool-tab" +
              string(
                if truthy(v(same(index, v(0)))) {
                  v(" active")
                } else {
                  v("")
                },
              ) +
              "\" id=\"" +
              string(prefix) +
              "-tab-" +
              string(key) +
              "\" type=\"button\" role=\"tab\" aria-controls=\"" +
              string(prefix) +
              "-panel-" +
              string(key) +
              "\" aria-selected=\"" +
              string(v(same(index, v(0)))) +
              "\" tabindex=\"" +
              string(if truthy(v(same(index, v(0)))) { v(0) } else { v(-1.0) }) +
              "\"><span class=\"robo-glyph glyph-" +
              string(icon) +
              "\" aria-hidden=\"true\"></span><span>" +
              string(label) +
              "</span></button>",
            )
          }),
        ]),
        "join",
        [v("")],
      ),
    ) +
    "</div>",
  )
}

///|
fn select_tool_tab(root : V, panel_id : V) -> V {
  let tabs : V = sequence(
    spread([
      v(
        call(global_value("Array"), "from", [
          fallback(
            optional_method(root, "querySelectorAll", [v(".tool-tab")]),
            () => sequence([]),
          ),
        ]),
      ),
    ]).cast(),
  )
  if truthy(
      v(
        !truthy(
          call(tabs, "some", [
            v((tab : V) => {
              v(same(call(tab, "getAttribute", [v("aria-controls")]), panel_id))
            }),
          ]),
        ),
      ),
    ) {
    return undef()
  }
  let focused_panel : V = optional_method(
    opt(prop(root, "ownerDocument"), "activeElement"),
    "closest",
    [v("[role=\"tabpanel\"]")],
  )
  for tab in entries(tabs) {
    let selected : V = v(
      same(call(tab, "getAttribute", [v("aria-controls")]), panel_id),
    )
    call(tab, "setAttribute", [
      v("aria-selected"),
      invoke(global_value("String"), [selected]),
    ])
    |> ignore
    put(tab, "tabIndex", if truthy(selected) { v(0) } else { v(-1.0) })
    |> ignore
    call(prop(tab, "classList"), "toggle", [v("active"), selected]) |> ignore
    let panel : V = call(root, "querySelector", [
      v("#" + string(call(tab, "getAttribute", [v("aria-controls")]))),
    ])
    if truthy(panel) {
      put(panel, "hidden", v(!truthy(selected))) |> ignore
    }
  }
  if truthy(opt(focused_panel, "hidden")) {
    optional_method(
      call(tabs, "find", [
        v((tab : V) => {
          v(same(call(tab, "getAttribute", [v("aria-controls")]), panel_id))
        }),
      ]),
      "focus",
      [],
    )
    |> ignore
  }
  undef()
}

///|
fn install_tool_tabs(document : V) -> V {
  call(document, "addEventListener", [
    v("click"),
    v((event : V) => {
      let tab : V = optional_method(prop(event, "target"), "closest", [
        v(".tool-tab"),
      ])
      if truthy(tab) {
        select_tool_tab(
          call(tab, "closest", [v("[data-tool-workspace]")]),
          call(tab, "getAttribute", [v("aria-controls")]),
        )
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([
    ("toolTabs", v(tool_tabs)),
    ("selectToolTab", v(select_tool_tab)),
    ("installToolTabs", v(install_tool_tabs)),
  ])
}
