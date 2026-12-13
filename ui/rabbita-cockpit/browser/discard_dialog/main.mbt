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
  same,
  obj,
}

///|
fn ask_to_discard(doc : V, question : V) -> V {
  let dialog : V = call(doc, "createElement", [v("dialog")])
  put(prop(dialog, "dataset"), "discardDialog", v("")) |> ignore
  call(dialog, "setAttribute", [v("aria-labelledby"), v("discard-question")])
  |> ignore
  put(
    dialog,
    "innerHTML",
    v(
      "<p id=\"discard-question\"></p><div>\n    <button type=\"button\" data-keep autofocus>Keep draft</button>\n    <button type=\"button\" data-discard>Discard draft</button>\n  </div>",
    ),
  )
  |> ignore
  put(call(dialog, "querySelector", [v("p")]), "textContent", question)
  |> ignore
  put(
    call(dialog, "querySelector", [v("[data-keep]")]),
    "onclick",
    v(() => call(dialog, "close", [])),
  )
  |> ignore
  put(
    call(dialog, "querySelector", [v("[data-discard]")]),
    "onclick",
    v(() => call(dialog, "close", [v("discard")])),
  )
  |> ignore
  call(prop(doc, "body"), "append", [dialog]) |> ignore
  call(dialog, "showModal", []) |> ignore
  return make(global_value("Promise"), [
    v((resolve : V) => {
      put(
        dialog,
        "onclose",
        v(() => {
          call(dialog, "remove", []) |> ignore
          invoke(resolve, [v(same(prop(dialog, "returnValue"), v("discard")))])
          |> ignore
          undef()
        }),
      )
      |> ignore
      undef()
    }),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([("askToDiscard", v(ask_to_discard))])
}
