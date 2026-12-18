///|
/// A new root belongs to each opening. Closing the disclosure during a
/// download detaches the old root before the viewer can claim it.
fn e1_disclosure(
  app : @host.V,
  load : @host.V,
  selector : String,
  mount : String,
  loading : String,
  error : String,
) -> () -> Unit {
  let mut slot = @host.absent
  let mut dispose = @host.undef()
  fn close() {
    if @host.exists(dispose) {
      @host.invoke(dispose, []) |> ignore
      dispose = @host.undef()
    }
    if @host.exists(slot) {
      let body = @host.call(slot, "querySelector", [
        @host.v(".workspace-details-body"),
      ])
      @host.call_void(body, "replaceChildren", [])
    }
  }
  fn toggle() {
    close()
    guard @host.truthy(@host.prop(slot, "open")) else { return }
    let body = @host.call(slot, "querySelector", [
      @host.v(".workspace-details-body"),
    ])
    let root = @host.call(@host.global_value("document"), "createElement", [
      @host.v("div"),
    ])
    @host.put(root, "className", @host.v("e1-bench")) |> ignore
    @host.put(root, "textContent", @host.v(loading)) |> ignore
    @host.call_void(body, "append", [root])
    @host.promise(() => {
      let result = @host.wrap_async(() => {
        let panel = @host.wait(() => @host.invoke(load, []))
        guard @host.truthy(@host.prop(root, "isConnected")) else {
          return @host.undef()
        }
        @host.wait(() => @host.invoke(@host.prop(panel, mount), [root]))
      })
      match result {
        Ok(cleanup) =>
          if @host.truthy(@host.prop(root, "isConnected")) {
            dispose = cleanup
          } else if @host.exists(cleanup) {
            @host.invoke(cleanup, []) |> ignore
          }
        Err(_) => @host.put(root, "textContent", @host.v(error)) |> ignore
      }
      @host.undef()
    })
    |> ignore
  }
  () => {
    let current = @host.call(app, "querySelector", [@host.v(selector)])
    if !@host.same(current, slot) {
      if @host.exists(slot) {
        @host.put(slot, "ontoggle", @host.absent) |> ignore
        close()
      }
      slot = current
      if @host.exists(slot) {
        @host.put(slot, "ontoggle", @host.v(toggle)) |> ignore
      }
    }
  }
}
