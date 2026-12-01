///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct BundleCheck {
  code : String
  path : String
  ok : Bool
  message : String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct BundleIssue {
  code : String
  path : String
  message : String
}

///|
fn ok(code : String, path : String, message : String) -> BundleCheck {
  { code, path, ok: true, message, }
}

///|
fn fail(code : String, path : String, message : String) -> BundleCheck {
  { code, path, ok: false, message, }
}

///|
fn issue(code : String, path : String, message : String) -> BundleIssue {
  { code, path, message, }
}

///|
pub fn default_bundle_root() -> String {
  "_build/moonrobo-desktop"
}

///|
pub fn lepus_project_path(bundle_root : String) -> String {
  join_path(bundle_root, "lepus.project.json")
}

///|
pub fn lepusa_project_path(bundle_root : String) -> String {
  join_path(bundle_root, "lepusa.json")
}

///|
pub fn host_manifest_path(bundle_root : String) -> String {
  join_path(bundle_root, "moonrobo.desktop-host.json")
}

///|
pub fn bundle_manifest_path(bundle_root : String) -> String {
  join_path(bundle_root, "moonrobo.desktop-bundle.json")
}

///|
pub fn release_build_path(bundle_root : String) -> String {
  join_path(bundle_root, "moonrobo.release-build.sh")
}

///|
pub fn release_ui_dir(bundle_root : String) -> String {
  join_path(bundle_root, "ui")
}

///|
pub fn release_ui_index_path(bundle_root : String) -> String {
  join_path(release_ui_dir(bundle_root), "index.html")
}

///|
pub fn robobook_seed_dir(bundle_root : String) -> String {
  join_path(bundle_root, "robobook-seed")
}

///|
pub fn desktop_launch_path(bundle_root : String) -> String {
  join_path(bundle_root, "moonrobo.desktop-launch.sh")
}

///|
pub fn supervisor_runner_path(bundle_root : String) -> String {
  join_path(bundle_root, "moonrobo.runtime-supervisor.sh")
}

///|
pub fn supervisor_log_path(bundle_root : String) -> String {
  join_path(bundle_root, "moonrobo.runtime-supervisor.log")
}

///|
fn trim_trailing_slash(path : String) -> String {
  if path.length() > 1 && path.has_suffix("/") {
    path.trim(chars=['/']).to_owned()
  } else {
    path
  }
}

///|
fn join_path(root : String, leaf : String) -> String {
  trim_trailing_slash(root) + "/" + leaf
}

///|
pub fn release_bin_dir(bundle_root : String) -> String {
  join_path(bundle_root, "bin")
}

///|
pub fn release_desktop_host_path(bundle_root : String) -> String {
  join_path(release_bin_dir(bundle_root), "moonrobo-desktop-host")
}

///|
pub fn release_sdk_bridge_path(bundle_root : String) -> String {
  join_path(release_bin_dir(bundle_root), "moonrobo-sdk-e1-bridge")
}

///|
pub fn release_sdk_native_path(bundle_root : String) -> String {
  absolute_bundle_path(
    join_path(release_bin_dir(bundle_root), "moonrobo-sdk-e1-native"),
  )
}

///|
fn absolute_bundle_path(path : String) -> String {
  if @pathx.is_absolute(path) {
    path
  } else {
    match @env.current_dir() {
      Some(cwd) => @pathx.normalize(@pathx.join(cwd, path))
      None => ""
    }
  }
}

///|
fn built_sdk_native_path() -> String {
  built_command_path("sdk_e1_native")
}

///|
fn built_desktop_host_path() -> String {
  built_command_path("main")
}

///|
fn built_sdk_bridge_path() -> String {
  built_command_path("sdk_e1_bridge")
}

///|
fn built_command_path(command : String) -> String {
  "_build/native/debug/build/vectie/moonrobo/cmd/\{command}/\{command}.exe"
}

///|
fn built_rabbita_dist_path() -> String {
  "ui/rabbita-cockpit/dist"
}

///|
fn rabbita_source_root() -> String {
  "ui/rabbita-cockpit"
}

///|
fn bundle_host_config(
  config : @desktop_host.DesktopHostConfig,
  bundle_root : String,
) -> @desktop_host.DesktopHostConfig {
  if bundle_root == "" {
    config
  } else {
    @desktop_host.config(
      config.robobook_root,
      ui_root=release_ui_dir(bundle_root),
      host=config.host,
      port=config.port,
      sidecar_path=release_desktop_host_path(bundle_root),
      bridge_host=config.bridge_host,
      bridge_port=config.bridge_port,
    )
  }
}

///|
pub fn desktop_host_command(
  config : @desktop_host.DesktopHostConfig,
  bundle_root~ : String = "",
) -> Array[String] {
  let host_config = bundle_host_config(config, bundle_root)
  [
    host_config.sidecar_path,
    "serve",
    host_config.robobook_root,
    host_config.ui_root,
    host_config.host,
    host_config.port.to_string(),
    host_config.bridge_host,
    host_config.bridge_port.to_string(),
  ]
}

///|
pub fn launch_command(bundle_root : String) -> Array[String] {
  ["sh", desktop_launch_path(bundle_root)]
}

///|
fn robobook_check(root : String) -> BundleCheck {
  match @runtime.load_robobook(root) {
    Ok(book) =>
      if book.status.ready {
        ok("robobook-ready", root, "RoboBook is ready")
      } else {
        fail("robobook-not-ready", root, "RoboBook is missing required files")
      }
    Err(error) => fail(error.code, error.path, error.message)
  }
}

///|
fn ui_check(ui_root : String, bundle_root~ : String = "") -> BundleCheck {
  let path = if bundle_root == "" {
    @desktop_host.fallback_index_path(ui_root)
  } else {
    release_ui_index_path(bundle_root)
  }
  if @fsx.path_exists(path) {
    ok("ui-index", path, "Rabbita packaged entrypoint exists")
  } else {
    fail("ui-index-missing", path, "Rabbita packaged entrypoint is missing")
  }
}

///|
fn sidecar_check(sidecar_path : String) -> BundleCheck {
  if @fsx.path_exists(sidecar_path) {
    ok("sidecar-path", sidecar_path, "desktop host command path exists")
  } else {
    fail(
      "sidecar-missing", sidecar_path, "desktop host command path is missing",
    )
  }
}

///|
pub fn validate(
  config : @desktop_host.DesktopHostConfig,
  bundle_root~ : String = "",
) -> Array[BundleCheck] {
  [
    robobook_check(config.robobook_root),
    ui_check(config.ui_root, bundle_root~),
    sidecar_check(desktop_host_command(config, bundle_root~)[0]),
  ]
}

///|
pub fn checks_ready(checks : Array[BundleCheck]) -> Bool {
  for check in checks {
    if !check.ok {
      return false
    }
  }
  true
}

///|
fn checks_json(checks : Array[BundleCheck]) -> Array[Json] {
  [
    for check in checks => Json(check)
  ]
}

///|
fn bridge_sidecar_json(
  config : @desktop_host.DesktopHostConfig,
  bundle_root : String,
) -> Json {
  match @runtime.load_robobook(config.robobook_root) {
    Ok(book) => {
      let spec = @bridge_sidecar.spec_for_profile(
        book.profile,
        config.robobook_root,
        sidecar_path=release_sdk_bridge_path(bundle_root),
        host=config.bridge_host,
        port=config.bridge_port,
      )
      {
        "spec": Json(spec),
        "status": Json(
          @bridge_sidecar.status_for_spec(
            spec,
            !spec.command.is_empty() && @fsx.path_exists(spec.command[0]),
          ),
        ),
        "runtime": Json(
          @bridge_sidecar.runtime_spec_for_profile(
            book.profile,
            config.robobook_root,
            sidecar_path=release_sdk_bridge_path(bundle_root),
            collector_path=release_sdk_native_path(bundle_root),
            writer_path=release_sdk_native_path(bundle_root),
            backend=Native,
            host=config.bridge_host,
            port=config.bridge_port,
          ),
        ),
      }
    }
    Err(error) =>
      {
        "error": {
          "code": error.code,
          "path": error.path,
          "message": error.message,
        },
      }
  }
}

///|
fn runtime_supervisor_plan(
  config : @desktop_host.DesktopHostConfig,
  bundle_root : String,
) -> Result[@supervisor.SupervisorPlan, BundleIssue] {
  match @runtime.load_robobook(config.robobook_root) {
    Ok(book) =>
      Ok(
        @supervisor.plan(
          @bridge_sidecar.runtime_spec_for_profile(
            book.profile,
            config.robobook_root,
            sidecar_path=release_sdk_bridge_path(bundle_root),
            collector_path=release_sdk_native_path(bundle_root),
            writer_path=release_sdk_native_path(bundle_root),
            backend=Native,
            host=config.bridge_host,
            port=config.bridge_port,
          ),
        ),
      )
    Err(error) => Err(issue(error.code, error.path, error.message))
  }
}

///|
fn runtime_supervisor_json(
  config : @desktop_host.DesktopHostConfig,
  bundle_root : String,
) -> Json {
  match runtime_supervisor_plan(config, bundle_root) {
    Ok(plan) => Json(plan)
    Err(error) =>
      {
        "error": {
          "code": error.code,
          "path": error.path,
          "message": error.message,
        },
      }
  }
}

///|
fn supervisor_runner_json(bundle_root : String) -> Json {
  let path = supervisor_runner_path(bundle_root)
  {
    "path": path,
    "log_path": supervisor_log_path(bundle_root),
    "command": ["sh", path],
    "content_type": "text/x-shellscript",
  }
}

///|
fn desktop_launch_json(bundle_root : String) -> Json {
  let path = desktop_launch_path(bundle_root)
  {
    "path": path,
    "command": launch_command(bundle_root),
    "content_type": "text/x-shellscript",
  }
}

///|
fn release_artifacts_json(
  config : @desktop_host.DesktopHostConfig,
  bundle_root : String,
) -> Json {
  {
    "bin_dir": release_bin_dir(bundle_root),
    "build_commands": [
      ["moon", "build", "cmd/main", "--target", "native"],
      ["moon", "build", "cmd/sdk_e1_bridge", "--target", "native"],
      ["moon", "build", "cmd/sdk_e1_native", "--target", "native"],
      ["npm", "--prefix", rabbita_source_root(), "run", "build"],
    ],
    "artifacts": [
      {
        "name": "moonrobo-desktop-host",
        "source": built_desktop_host_path(),
        "path": release_desktop_host_path(bundle_root),
        "command": desktop_host_command(config, bundle_root~),
      },
      {
        "name": "moonrobo-sdk-e1-bridge",
        "source": built_sdk_bridge_path(),
        "path": release_sdk_bridge_path(bundle_root),
        "command": @bridge_sidecar.sdk_e1_command(
          config.robobook_root,
          sidecar_path=release_sdk_bridge_path(bundle_root),
          host=config.bridge_host,
          port=config.bridge_port,
        ),
      },
      {
        "name": "moonrobo-sdk-e1-native",
        "source": built_sdk_native_path(),
        "path": release_sdk_native_path(bundle_root),
        "commands": [
          [release_sdk_native_path(bundle_root), "read"],
          [release_sdk_native_path(bundle_root), "write"],
        ],
        "sdk_adapter": "external native E1 shared library; configure MOONROBO_SDK_E1_LIBRARY",
      },
      {
        "name": "moonrobo-rabbita-cockpit",
        "source": built_rabbita_dist_path(),
        "path": release_ui_dir(bundle_root),
        "entrypoint": release_ui_index_path(bundle_root),
      },
    ],
  }
}

///|
fn lepus_project_json(
  config : @desktop_host.DesktopHostConfig,
  bundle_root : String,
) -> Json {
  {
    "identifier": "app.vectie.moonrobo",
    "productName": "MoonRobo",
    "version": "0.1.0",
    "runtime": {
      "backend": "system-webview",
      "assetProtocol": "lepus",
      "devtools": false,
    },
    "window": {
      "label": "main",
      "title": "MoonRobo",
      "width": 1280,
      "height": 820,
      "resizable": true,
      "source": {
        "localhost": {
          "host": config.host,
          "port": config.port,
          "path": "/",
          "readinessPath": @desktop_host.readiness_path(),
          "command": launch_command(bundle_root),
        },
      },
    },
    "plugins": [{ "name": "localhost" }, { "name": "serviceDiscovery" }],
    "capabilities": [
      {
        "name": "main",
        "windows": ["main"],
        "permissions": ["localhost", "service-discovery"],
      },
    ],
  }
}

///|
fn lepusa_project_json(
  config : @desktop_host.DesktopHostConfig,
  _bundle_root : String,
) -> Json {
  {
    "identifier": "app.vectie.moonrobo",
    "productName": "MoonRobo",
    "version": "0.1.0",
    "runtime": {
      "backend": "system-webview",
      "assetProtocol": "lepusa",
      "devtools": false,
    },
    "signing": { "identity": "-" },
    "window": {
      "label": "main",
      "title": "MoonRobo",
      "width": 1280,
      "height": 820,
      "resizable": true,
      "source": {
        "localhost": {
          "host": config.host,
          "port": config.port,
          "path": "/",
          "readinessPath": @desktop_host.readiness_path(),
          "command": ["moonrobo-desktop-launch"],
        },
      },
    },
    "bundleResources": [
      {
        "source": "bin/moonrobo-desktop-host",
        "path": "moonrobo-desktop-host",
        "executable": true,
      },
      {
        "source": "bin/moonrobo-sdk-e1-bridge",
        "path": "moonrobo-sdk-e1-bridge",
        "executable": true,
      },
      {
        "source": "bin/moonrobo-sdk-e1-native",
        "path": "moonrobo-sdk-e1-native",
        "executable": true,
      },
      {
        "source": "moonrobo.desktop-launch.sh",
        "path": "moonrobo-desktop-launch",
        "executable": true,
      },
      {
        "source": "moonrobo.runtime-supervisor.sh",
        "path": "moonrobo-runtime-supervisor",
        "executable": true,
      },
      { "source": "ui", "path": "ui" },
      { "source": "robobook-seed", "path": "robobook-seed" },
    ],
    "plugins": [{ "name": "localhost" }, { "name": "serviceDiscovery" }],
    "capabilities": [
      {
        "name": "main",
        "windows": ["main"],
        "permissions": ["localhost", "service-discovery"],
      },
    ],
  }
}

///|
fn files_json(bundle_root : String) -> Array[Json] {
  [
    {
      "path": lepusa_project_path(bundle_root),
      "purpose": "Lepusa project descriptor",
      "content_type": "application/json",
    },
    {
      "path": lepus_project_path(bundle_root),
      "purpose": "Legacy Lepus project descriptor",
      "content_type": "application/json",
    },
    {
      "path": host_manifest_path(bundle_root),
      "purpose": "MoonRobo desktop host route manifest",
      "content_type": "application/json",
    },
    {
      "path": bundle_manifest_path(bundle_root),
      "purpose": "MoonRobo bundle manifest",
      "content_type": "application/json",
    },
    {
      "path": release_build_path(bundle_root),
      "purpose": "MoonRobo release binary build script",
      "content_type": "text/x-shellscript",
    },
    {
      "path": release_ui_dir(bundle_root),
      "purpose": "MoonRobo packaged Rabbita cockpit assets",
      "content_type": "text/html",
    },
    {
      "path": supervisor_runner_path(bundle_root),
      "purpose": "MoonRobo runtime supervisor runner",
      "content_type": "text/x-shellscript",
    },
    {
      "path": desktop_launch_path(bundle_root),
      "purpose": "MoonRobo desktop launch script",
      "content_type": "text/x-shellscript",
    },
  ]
}

///|
pub fn bundle_manifest_json(
  config : @desktop_host.DesktopHostConfig,
  bundle_root : String,
) -> Json {
  let checks = validate(config, bundle_root~)
  {
    "kind": "moonrobo-desktop-bundle",
    "version": "0.1.0",
    "ready": checks_ready(checks),
    "bundle_root": bundle_root,
    "base_url": @desktop_host.base_url(config),
    "launch_command": launch_command(bundle_root),
    "desktop_host_command": desktop_host_command(config, bundle_root~),
    "release_artifacts": release_artifacts_json(config, bundle_root),
    "files": files_json(bundle_root),
    "checks": checks_json(checks),
    "bridge_sidecar": bridge_sidecar_json(config, bundle_root),
    "runtime_supervisor": runtime_supervisor_json(config, bundle_root),
    "supervisor_runner": supervisor_runner_json(bundle_root),
    "desktop_launch": desktop_launch_json(bundle_root),
    "host_manifest": @desktop_host.service_manifest_json(
      bundle_host_config(config, bundle_root),
    ),
    "lepusa_project": lepusa_project_json(config, bundle_root),
    "lepus_project": lepus_project_json(config, bundle_root),
  }
}

///|
fn ensure_bundle_root(bundle_root : String) -> Result[Unit, BundleIssue] {
  if @fsx.path_exists(bundle_root) {
    Ok(())
  } else {
    @fsx.create_dir(bundle_root) catch {
      _ =>
        return Err(
          issue(
            "create-bundle-root", bundle_root, "failed to create bundle root",
          ),
        )
    }
    Ok(())
  }
}

///|
fn write_json(path : String, value : Json) -> Result[String, BundleIssue] {
  @fsx.write_string_to_file(path, value.stringify(indent=2)) catch {
    _ => return Err(issue("write-json", path, "failed to write JSON file"))
  }
  Ok(path)
}

///|
fn write_text(path : String, value : String) -> Result[String, BundleIssue] {
  @fsx.write_string_to_file(path, value) catch {
    _ => return Err(issue("write-text", path, "failed to write text file"))
  }
  Ok(path)
}

///|
fn write_supervisor_runner(
  config : @desktop_host.DesktopHostConfig,
  bundle_root : String,
) -> Result[String, BundleIssue] {
  match runtime_supervisor_plan(config, bundle_root) {
    Ok(plan) =>
      write_text(
        supervisor_runner_path(bundle_root),
        @supervisor.shell_script(
          plan,
          log_path=supervisor_log_path(bundle_root),
        ),
      )
    Err(error) => Err(error)
  }
}

///|
fn release_build_script(bundle_root : String) -> String {
  [
    "#!/usr/bin/env sh",
    "set -eu",
    "",
    "mkdir -p \{shell_quote(release_bin_dir(bundle_root))}",
    "rm -rf \{shell_quote(robobook_seed_dir(bundle_root))}",
    "mkdir -p \{shell_quote(robobook_seed_dir(bundle_root))}",
    "SEED_ARCHIVE=$(mktemp)",
    "trap 'rm -f \"$SEED_ARCHIVE\"' EXIT",
    "git archive --format=tar --output=\"$SEED_ARCHIVE\" HEAD examples/noetix-e1/agents examples/noetix-e1/bridge examples/noetix-e1/model examples/noetix-e1/runs examples/noetix-e1/safety examples/noetix-e1/robot.json",
    "tar -xf \"$SEED_ARCHIVE\" --strip-components 2 -C \{shell_quote(robobook_seed_dir(bundle_root))}",
    "moon build cmd/main --target native",
    "moon build cmd/sdk_e1_bridge --target native",
    "moon build cmd/sdk_e1_native --target native",
    "npm --prefix \{shell_quote(rabbita_source_root())} run build",
    "cp \{shell_quote(built_desktop_host_path())} \{shell_quote(release_desktop_host_path(bundle_root))}",
    "cp \{shell_quote(built_sdk_bridge_path())} \{shell_quote(release_sdk_bridge_path(bundle_root))}",
    "cp \{shell_quote(built_sdk_native_path())} \{shell_quote(release_sdk_native_path(bundle_root))}",
    "rm -rf \{shell_quote(release_ui_dir(bundle_root))}",
    "mkdir -p \{shell_quote(release_ui_dir(bundle_root))}",
    "cp -R \{shell_quote(built_rabbita_dist_path() + "/.")} \{shell_quote(release_ui_dir(bundle_root))}",
    "echo \{shell_quote("MoonRobo release artifacts installed under \{bundle_root}")}",
    "",
  ].join("\n")
}

///|
fn write_release_build(bundle_root : String) -> Result[String, BundleIssue] {
  write_text(release_build_path(bundle_root), release_build_script(bundle_root))
}

///|
fn shell_quote(value : String) -> String {
  "'" + value.replace_all(old="'", new="'\"'\"'") + "'"
}

///|
fn desktop_launch_script(
  config : @desktop_host.DesktopHostConfig,
  bundle_root : String,
) -> String {
  [
    "#!/usr/bin/env sh",
    "set -eu",
    "",
    "RUNTIME_PID=\"\"",
    "HOST_PID=\"\"",
    "ROBOBOOK_ROOT=\{shell_quote(config.robobook_root)}",
    "UI_ROOT=\{shell_quote(release_ui_dir(bundle_root))}",
    "RUNTIME_RUNNER=\{shell_quote(supervisor_runner_path(bundle_root))}",
    "DESKTOP_HOST=\{shell_quote(release_desktop_host_path(bundle_root))}",
    "MOONROBO_SDK_E1_BACKEND=native; export MOONROBO_SDK_E1_BACKEND",
    "MOONROBO_SDK_E1_NATIVE=\{shell_quote(release_sdk_native_path(bundle_root))}; export MOONROBO_SDK_E1_NATIVE",
    "MOONROBO_SDK_E1_BRIDGE=\{shell_quote(absolute_bundle_path(release_sdk_bridge_path(bundle_root)))}; export MOONROBO_SDK_E1_BRIDGE",
    "",
    "if [ -n \"${LEPUSA_RESOURCE_DIR:-}\" ]; then",
    "  : \"${LEPUSA_APP_DATA_DIR:?Lepusa app data directory is required}\"",
    "  BUNDLE_BIN_DIR=$(CDPATH= cd \"$(dirname \"$0\")\" && pwd)",
    "  ROBOBOOK_ROOT=\"$LEPUSA_APP_DATA_DIR/robobook\"",
    "  UI_ROOT=\"$LEPUSA_RESOURCE_DIR/ui\"",
    "  RUNTIME_RUNNER=\"$LEPUSA_APP_DATA_DIR/moonrobo.runtime-supervisor.sh\"",
    "  DESKTOP_HOST=\"$BUNDLE_BIN_DIR/moonrobo-desktop-host\"",
    "  MOONROBO_SDK_E1_NATIVE=\"$BUNDLE_BIN_DIR/moonrobo-sdk-e1-native\"; export MOONROBO_SDK_E1_NATIVE",
    "  MOONROBO_SDK_E1_BRIDGE=\"$BUNDLE_BIN_DIR/moonrobo-sdk-e1-bridge\"; export MOONROBO_SDK_E1_BRIDGE",
    "  if [ ! -f \"$ROBOBOOK_ROOT/robot.json\" ]; then",
    "    mkdir -p \"$ROBOBOOK_ROOT\"",
    "    cp -R \"$LEPUSA_RESOURCE_DIR/robobook-seed/.\" \"$ROBOBOOK_ROOT\"",
    "  fi",
    "fi",
    "",
    "cleanup() {",
    "  if [ -n \"${HOST_PID:-}\" ]; then kill \"$HOST_PID\" 2>/dev/null || true; fi",
    "  if [ -n \"${RUNTIME_PID:-}\" ]; then kill \"$RUNTIME_PID\" 2>/dev/null || true; fi",
    "}",
    "trap cleanup INT TERM EXIT",
    "",
    "SDK_ROOT=\"${MOONROBO_SDK_E1_ROOT:-$ROBOBOOK_ROOT/../sdk}\"",
    "MOONROBO_SDK_E1_ROOT=\"$SDK_ROOT\"; export MOONROBO_SDK_E1_ROOT",
    "if [ -d \"$SDK_ROOT\" ]; then",
    "  echo 'MoonRobo desktop launch: starting physical runtime supervisor'",
    // This CLI only constructs the current spec and dependency preflight. It
    // does not initialize the SDK, self-check, publish, or start a subprocess.
    "  \"$DESKTOP_HOST\" runtime-supervisor-script \"$ROBOBOOK_ROOT\" \{shell_quote(config.bridge_host)} \{shell_quote(config.bridge_port.to_string())} > \"$RUNTIME_RUNNER.tmp\"",
    "  mv \"$RUNTIME_RUNNER.tmp\" \"$RUNTIME_RUNNER\"",
    "  sh \"$RUNTIME_RUNNER\" &",
    "  RUNTIME_PID=$!",
    "else",
    "  echo 'MoonRobo desktop launch: SDK not installed; starting in safe cockpit-only mode'",
    "fi",
    "",
    "echo 'MoonRobo desktop launch: starting desktop host'",
    "\"$DESKTOP_HOST\" serve \"$ROBOBOOK_ROOT\" \"$UI_ROOT\" \{shell_quote(config.host)} \{shell_quote(config.port.to_string())} \{shell_quote(config.bridge_host)} \{shell_quote(config.bridge_port.to_string())} &",
    "HOST_PID=$!",
    "",
    "wait \"$HOST_PID\"",
    "",
  ].join("\n")
}

///|
fn write_desktop_launch(
  config : @desktop_host.DesktopHostConfig,
  bundle_root : String,
) -> Result[String, BundleIssue] {
  write_text(
    desktop_launch_path(bundle_root),
    desktop_launch_script(config, bundle_root),
  )
}

///|
pub fn write_bundle_files(
  config : @desktop_host.DesktopHostConfig,
  bundle_root : String,
) -> Result[Array[String], BundleIssue] {
  match ensure_bundle_root(bundle_root) {
    Err(error) => return Err(error)
    Ok(_) => ()
  }
  let written : Array[String] = []
  match write_release_build(bundle_root) {
    Ok(path) => written.push(path)
    Err(error) => return Err(error)
  }
  match
    write_json(
      lepusa_project_path(bundle_root),
      lepusa_project_json(config, bundle_root),
    ) {
    Ok(path) => written.push(path)
    Err(error) => return Err(error)
  }
  match
    write_json(
      lepus_project_path(bundle_root),
      lepus_project_json(config, bundle_root),
    ) {
    Ok(path) => written.push(path)
    Err(error) => return Err(error)
  }
  match
    write_json(
      host_manifest_path(bundle_root),
      @desktop_host.service_manifest_json(
        bundle_host_config(config, bundle_root),
      ),
    ) {
    Ok(path) => written.push(path)
    Err(error) => return Err(error)
  }
  match write_supervisor_runner(config, bundle_root) {
    Ok(path) => written.push(path)
    Err(error) => return Err(error)
  }
  match write_desktop_launch(config, bundle_root) {
    Ok(path) => written.push(path)
    Err(error) => return Err(error)
  }
  match
    write_json(
      bundle_manifest_path(bundle_root),
      bundle_manifest_json(config, bundle_root),
    ) {
    Ok(path) => written.push(path)
    Err(error) => return Err(error)
  }
  Ok(written)
}
