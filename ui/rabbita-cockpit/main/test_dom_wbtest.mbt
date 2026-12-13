///|
#module("node:module")
extern "js" fn test_dom_loader(path : String) -> @js.Value = "createRequire"

///|
fn test_dom_package_path() -> String {
  @host.string(@host.call(@host.global_value("process"), "cwd", [])) +
  "/package.json"
}

///|
fn test_dom_snapshot(loader : @js.Value, mount : (String) -> Unit) -> String {
  let harness = @host.invoke(loader, [@host.v("#test-dom")])
  let render = (id : String) => {
    let window = @host.global_value("window")
    if @host.exists(window) {
      ignore(
        @host.put(window, "queueMicrotask", @host.v((_ : @js.Value) => ())),
      )
    }
    let doc = @host.global_value("document")
    let markers : Array[@host.V] = []
    if @host.exists(doc) {
      let original = @host.call(@host.prop(doc, "createComment"), "bind", [doc])
      let comment = (text : String) => {
        let node = @host.invoke(original, [@host.v(text)])
        if text == "[" || text == "]" {
          markers.push(node)
        }
        node
      }
      ignore(@host.put(doc, "createComment", @host.v(comment)))
    }
    mount(id)
    for node in markers {
      ignore(@host.call(node, "remove", []))
    }
  }
  @host.string(
    @host.call(harness, "renderWithDOM", [@host.v(render), @host.v(false)]),
  )
}

///|
fn render_test_dom(root : () -> @rabbita.Val[@rabbita.Html]) -> String {
  test_dom_snapshot(test_dom_loader(test_dom_package_path()), fn(id) {
    @rabbita.new(root).mount(id)
  })
}
