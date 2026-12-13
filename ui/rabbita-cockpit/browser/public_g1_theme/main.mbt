///|
using @host {type V, v, prop, global_value, call, make, truthy, same, obj}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  if truthy(
      v(
        same(
          call(
            make(global_value("URLSearchParams"), [
              prop(global_value("location"), "search"),
            ]),
            "get",
            [v("view")],
          ),
          v("demo"),
        ),
      ),
    ) {
    call(
      prop(prop(global_value("document"), "documentElement"), "classList"),
      "add",
      [v("demo-only")],
    )
    |> ignore
  }
  obj([])
}
