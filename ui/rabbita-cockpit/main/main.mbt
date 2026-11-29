///|
priv struct RenderModel(AppModel)

///|
impl Eq for RenderModel with fn equal(_, _) {
  false
}

///|
fn main {
  @rabbita.new(() => {
    let (model, emit) = @rabbita.create_state_with_init(
      init=emit => {
        (
          RenderModel(init_model()),
          @rabbita.batch([
            register_urdf_mesh_pick_bridge(msg => emit(msg)),
            register_urdf_transform_commit_bridge(msg => emit(msg)),
            emit(RefreshSnapshot),
            emit(RefreshMoonData),
            emit(PollRuntimeHealth),
            emit(RefreshTaskMessages),
            emit(RefreshUrdfEditorDocument),
            emit(RefreshUrdfEditorHistory),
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
