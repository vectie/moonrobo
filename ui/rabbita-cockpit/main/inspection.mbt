///|
// A return address holds UI state only. Never roll back fresh telemetry,
// command state or a changed workspace when the operator goes back.
priv struct InspectionOrigin {
  view : String
  tasks : String
  robot : String
  diagnostics : String
  history : HistoryFilter
}

///|
fn focus_inspection(depth : Int32, returning : Bool) -> Unit {
  ignore(
    @host.optional_invoke(@host.global_value("__moonroboInspection"), [
      @host.v(depth),
      @host.v(returning),
    ]),
  )
}

///|
fn inspection_focus(depth : Int32, returning~ : Bool = false) -> @rabbita.Cmd {
  @cmd.custom_cmd(
    _ => focus_inspection(depth, returning),
    kind=@cmd.after_render,
  )
}

///|
fn inspect_section(
  model : AppModel,
  section : String,
  filter : HistoryFilter,
) -> (@rabbita.Cmd, AppModel) {
  let next = open_inspection(clear_pending_task_message(model), section)
  let next = if section == "history" {
    { ..next, history_filter: filter, }
  } else {
    next
  }
  let same_page = model.active_view == next.active_view &&
    cockpit_section(model) == cockpit_section(next)
  if same_page && !filter.exact_snapshot {
    // Typing in search, paging and clearing a filter are not navigation.
    return (@rabbita.none, next)
  }
  let origin = InspectionOrigin::{
    view: model.active_view,
    tasks: model.tasks_section,
    robot: model.robot_section,
    diagnostics: model.diagnostics_section,
    history: model.history_filter,
  }
  let path = [..model.inspection_path, origin]
  (inspection_focus(path.length()), { ..next, inspection_path: path, })
}

///|
fn return_from_inspection(model : AppModel) -> (@rabbita.Cmd, AppModel) {
  let path = model.inspection_path.copy()
  guard path.pop() is Some(origin) else { return (@rabbita.none, model) }
  (
    inspection_focus(path.length(), returning=true),
    {
      ..clear_pending_task_message(model),
      active_view: origin.view,
      tasks_section: origin.tasks,
      robot_section: origin.robot,
      diagnostics_section: origin.diagnostics,
      history_filter: origin.history,
      inspection_path: path,
    },
  )
}

///|
fn inspection_back_button(dispatch : @rabbita.Emit[Msg]) -> Html {
  button(
    class="inspection-back",
    type_="button",
    on_click=dispatch(ReturnFromInspection),
    "Back",
  )
}
