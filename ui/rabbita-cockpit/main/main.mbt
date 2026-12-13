///|
priv struct RenderModel(AppModel)

///|
impl Eq for RenderModel with fn equal(_, _) {
  false
}

///|
fn install_console_decoder(
  decode : (String) -> String,
  jobs : () -> String,
) -> Unit {
  let app = @host.call(@host.global_value("document"), "getElementById", [
    @host.v("app"),
  ])
  ignore(@host.put(app, "replayConsole", @host.v(decode)))
  ignore(@host.put(app, "simulateJobs", @host.v(jobs)))
}

///|
fn main {
  install_console_decoder(replay_console, () => {
    let result = @t1_console_sim.pick_carry_place() catch { _ => return "[]" }
    ToJson::to_json(result).stringify()
  })
  @rabbita.new(() => {
    let (model, emit) = @rabbita.create_state_with_init(
      init=emit => {
        let initial = init_model()
        (
          RenderModel(initial),
          @rabbita.batch([
            register_urdf_mesh_pick_bridge(msg => emit(msg)),
            register_urdf_transform_commit_bridge(msg => emit(msg)),
            emit(RefreshSnapshot),
            if initial.robot_context == "workspace" {
              emit(RefreshMoonData)
            } else {
              @rabbita.none
            },
            emit(PollRuntimeHealth),
          ]),
        )
      },
      update=(model, msg, emit) => {
        let (command, next) = update(message => emit(message), msg, model.0)
        (RenderModel(next), command)
      },
    )
    model.map(model => render_app(msg => emit(msg), model.0))
  }).mount("app")
}

///|
/// This JS target includes the wire decoder and simulator only.
fn replay_console(capture : String) -> String {
  let observations = @t1_console_usb.replay_r2(capture) catch {
    @t1_console_usb.RejectedSequence => return "RejectedSequence"
    _ => return "InvalidCapture"
  }
  ToJson::to_json(observations).stringify()
}
