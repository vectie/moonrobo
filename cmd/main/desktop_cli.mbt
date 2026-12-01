///|
fn desktop_port(
  text : String?,
  label : String,
  fallback : Int32,
  minimum : Int32,
) -> Int32 {
  guard text is Some(value) else { return fallback }
  let port = parse_port(value, -1)
  guard port >= minimum && port <= 65535 else {
    println("Invalid \{label} port '\{value}'. Expected \{minimum}–65535.")
    @env.exit(2)
  }
  port
}

///|
async fn run_desktop_command(
  command : String,
  root : String,
  args : Array[String],
) -> Unit {
  let ui_root = args.get(3).unwrap_or(@desktop_host.default_ui_root())
  let bridge_index = match command {
    "desktop-project" => 7
    "desktop-bundle" => 8
    _ => 6
  }
  let config = @desktop_host.config(
    root,
    ui_root~,
    host=args.get(4).unwrap_or(@desktop_host.default_host()),
    port=desktop_port(args.get(5), "cockpit", @desktop_host.default_port(), 0),
    sidecar_path=if bridge_index > 6 {
      args.get(6).unwrap_or(@desktop_host.default_sidecar_path())
    } else {
      @desktop_host.default_sidecar_path()
    },
    bridge_host=args
      .get(bridge_index)
      .unwrap_or(@desktop_host.default_bridge_host()),
    bridge_port=desktop_port(
      args.get(bridge_index + 1),
      "bridge",
      @desktop_host.default_bridge_port(),
      1,
    ),
  )
  match command {
    "serve" => serve(config)
    "host-manifest" => host_manifest(config)
    "desktop-project" => desktop_project(config)
    "desktop-bundle" =>
      desktop_bundle(
        config,
        args.get(7).unwrap_or(@desktop_bundle.default_bundle_root()),
      )
    _ => abort("unexpected desktop command: \{command}")
  }
}

///|
async fn build_default_cockpit(ui_root : String) -> Unit {
  let built_index = ui_root + "/dist/index.html"
  if @fsx.path_exists(built_index) {
    return
  }
  println("Building the MoonRobo cockpit…")
  let status = @process.run("npm", ["--prefix", ui_root, "run", "build"]) catch {
    error => {
      println("Could not run the cockpit build: \{error}")
      -1
    }
  }
  guard status == 0 && @fsx.path_exists(built_index) else {
    println(
      "Install cockpit dependencies with npm --prefix \{ui_root} ci, then run MoonRobo again.",
    )
    @env.exit(1)
  }
}

///|
async fn serve(config : @desktop_host.DesktopHostConfig) -> Unit {
  if config.ui_root == @desktop_host.default_ui_root() {
    build_default_cockpit(config.ui_root)
  }
  let server = @desktop_host.Server::new(config.host, config.port) catch {
    error => {
      println(
        "MoonRobo desktop host failed to bind \{config.host}:\{config.port}: \{error}",
      )
      @env.exit(1)
    }
  }
  println("MoonRobo cockpit: http://\{config.host}:\{server.port()}/")
  println("RoboBook root: \{config.robobook_root}")
  println("Rabbita UI root: \{config.ui_root}")
  println("Readiness: \{@desktop_host.readiness_path()}")
  @async.with_task_group(group => server.serve(group, config)) catch {
    error => {
      println("MoonRobo desktop host stopped: \{error}")
      @env.exit(1)
    }
  }
}
