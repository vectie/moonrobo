///|
test "desktop host defaults describe localhost cockpit service" {
  let config = @desktop_host.default_config("examples/noetix-e1")
  assert_eq(config.host, "127.0.0.1")
  assert_eq(config.port, 5290)
  assert_eq(config.ui_root, "ui/rabbita-cockpit")
  assert_eq(@desktop_host.readiness_path(), "/__moonrobo_health")
  assert_eq(@desktop_host.base_url(config), "http://127.0.0.1:5290")
}

///|
async test "desktop host reports its bound ephemeral port" {
  let server = @desktop_host.Server::new("127.0.0.1", 0)
  defer server.close()
  assert_true(server.port() > 0)
}

///|
test "desktop host manifest advertises lepus localhost source" {
  let config = @desktop_host.config(
    "examples/noetix-e1",
    ui_root="dist/ui",
    host="127.0.0.1",
    port=5401,
    sidecar_path="/tmp/moonrobo-sidecar",
    bridge_host="127.0.0.2",
    bridge_port=5999,
  )
  let text = @desktop_host.lepus_project_json(config).stringify(indent=2)
  assert_true(text.contains("\"productName\": \"MoonRobo\""))
  assert_true(text.contains("\"assetProtocol\": \"lepus\""))
  assert_true(text.contains("\"readinessPath\": \"/__moonrobo_health\""))
  assert_true(text.contains("\"/api/cockpit/snapshot\"") == false)
  assert_true(text.contains("\"/tmp/moonrobo-sidecar\""))
  assert_true(text.contains("\"serve\""))
  assert_true(text.contains("\"127.0.0.2\""))
  assert_true(text.contains("\"5999\""))
}

///|
test "desktop host service manifest lists runtime api routes" {
  let text = @desktop_host.service_manifest_json(
    @desktop_host.default_config("examples/noetix-e1"),
  ).stringify(indent=2)
  assert_true(text.contains("\"kind\": \"moonrobo-desktop-host\""))
  assert_true(text.contains("\"/api/health\""))
  assert_true(text.contains("\"/api/cockpit/snapshot\""))
  assert_true(text.contains("\"read_only\": true"))
}

///|
test "desktop host static path resolver rejects traversal" {
  assert_true(
    @desktop_host.resolve_static_request_path("ui/dist", "/")
    is Some("ui/dist/index.html"),
  )
  assert_true(
    @desktop_host.resolve_static_request_path("ui/dist/", "/assets/app.js?x=1")
    is Some("ui/dist/assets/app.js"),
  )
  assert_true(
    @desktop_host.resolve_static_request_path("ui/dist", "/../robot.json")
    is None,
  )
  assert_eq(@desktop_host.content_type("main.css"), "text/css; charset=utf-8")
  assert_eq(@desktop_host.content_type("mesh.STL"), "model/stl")
  assert_true(
    @desktop_host.resolve_robobook_asset_request_path(
      "/tmp/robobook", "/api/robobook/assets/model/imports/e1/meshes/base_link.STL?cache=1",
    )
    is Some("/tmp/robobook/model/imports/e1/meshes/base_link.STL"),
  )
  assert_true(
    @desktop_host.resolve_robobook_asset_request_path(
      "examples/noetix-e1", "/api/robobook/assets/examples/noetix-e1/e1_asm_251028/meshes/base_link.STL",
    )
    is Some("examples/noetix-e1/e1_asm_251028/meshes/base_link.STL"),
  )
  assert_true(
    @desktop_host.resolve_robobook_asset_request_path(
      "/tmp/robobook", "/api/robobook/assets/tmp/robobook/model/imports/e1/meshes/base_link.STL",
    )
    is Some("/tmp/robobook/model/imports/e1/meshes/base_link.STL"),
  )
  assert_true(
    @desktop_host.resolve_robobook_asset_request_path(
      "/tmp/robobook", "/api/robobook/assets/../robot.json",
    )
    is None,
  )
  assert_true(
    @desktop_host.resolve_robobook_asset_request_path(
      "/tmp/robobook", "/api/cockpit/snapshot",
    )
    is None,
  )
}

///|
test "desktop host serves built dist when ui root is project root" {
  let root = "/tmp/moonrobo-desktop-static-root-test"
  if !@fsx.path_exists(root) {
    @fsx.create_dir(root) catch {
      _ => fail("failed to create static root test dir")
    }
  }
  let dist = root + "/dist"
  if !@fsx.path_exists(dist) {
    @fsx.create_dir(dist) catch {
      _ => fail("failed to create static root dist dir")
    }
  }
  @fsx.write_string_to_file(root + "/index.html", "source") catch {
    _ => fail("failed to write source index")
  }
  @fsx.write_string_to_file(dist + "/index.html", "built") catch {
    _ => fail("failed to write built index")
  }
  let built_index = dist + "/index.html"
  assert_eq(@desktop_host.effective_static_root(root), dist)
  match @desktop_host.resolve_static_request_path(root, "/") {
    Some(path) => assert_eq(path, built_index)
    None => fail("failed to resolve project-root static index")
  }
  assert_eq(@desktop_host.fallback_index_path(root), built_index)
}

///|
test "desktop host describes browser burst routes" {
  let port = 5531
  let config = @desktop_host.config(
    "examples/noetix-e1",
    ui_root="ui/rabbita-cockpit",
    host="127.0.0.1",
    port~,
  )
  let routes = @desktop_host.route_catalog()
  assert_true(routes.any(route => route.path == "/__moonrobo_health"))
  assert_true(routes.any(route => route.path == "/api/robobook/assets/{path}"))
  assert_true(routes.any(route => route.path == "/api/moonrobo/readiness"))
  assert_true(routes.any(route => route.path == "/api/moonrobo/session"))
  assert_true(routes.any(route => route.path == "/api/moonrobo/handoff"))
  assert_true(routes.any(route => route.path == "/api/moonrobo/ask"))
  assert_true(routes.any(route => route.path == "/api/moonrobo/loop"))
  assert_true(routes.any(route => route.path == "/api/moonrobo/turn"))
  assert_true(routes.any(route => route.path == "/api/moonrobo/loops"))
  assert_true(routes.any(route => route.path == "/api/moonrobo/turns"))
  assert_true(
    routes.any(route => route.path == "/api/moonrobo/loops/{loop_id}"),
  )
  assert_true(
    routes.any(route => route.path == "/api/moonrobo/turns/{turn_id}"),
  )
  assert_true(
    routes.any(route => {
      route.path == "/api/moonrobo/console-checks" && route.http_method == "GET"
    }),
  )
  assert_true(routes.any(route => route.path == "/api/moonrobo/executions"))
  for verb in ["GET", "POST"] {
    assert_true(
      routes.any(route => {
        route.path == "/api/moonrobo/job-observations" &&
        route.http_method == verb
      }),
    )
  }
  assert_true(
    routes.any(route => route.path == "/api/moonrobo/executions/feedback"),
  )
  assert_true(routes.any(route => route.path == "/api/moonrobo/bootstrap"))
  assert_true(!routes.any(route => route.path == "/api/moonrobo/advance"))
  assert_true(!routes.any(route => route.path == "/api/moonrobo/first-loop"))
  assert_true(!routes.any(route => route.path == "/api/moonrobo/task-loop"))
  assert_true(
    !routes.any(route => route.path == "/api/moonrobo/task-loop/continue"),
  )
  assert_true(routes.any(route => route.path == "/api/moonrobo/runtime-proof"))
  assert_true(!routes.any(route => route.path == "/api/moonrobo/live-exercise"))
  assert_true(routes.any(route => route.path == "/api/moonrobo/live-closure"))
  assert_true(routes.any(route => route.path == "/api/moonrobo/live-exercises"))
  assert_true(
    routes.any(route => {
      route.path == "/api/moonrobo/live-exercises/{exercise_id}"
    }),
  )
  assert_true(routes.any(route => route.path == "/api/health"))
  assert_true(routes.any(route => route.path == "/api/cockpit/snapshot"))
  assert_true(routes.any(route => route.path == "/api/moondata/status"))
  assert_true(routes.any(route => route.path == "/api/bridge/sidecar"))
  assert_true(routes.any(route => route.path == "/api/runtime/supervisor"))
  assert_true(
    routes.any(route => route.path == "/api/runtime/supervisor/script"),
  )
  assert_true(
    routes.any(route => route.path == "/api/runtime/supervisor/launch"),
  )
  assert_true(routes.any(route => route.path == "/api/runtime/supervisor/run"))
  assert_true(routes.any(route => route.path == "/api/runtime/health"))
  assert_true(routes.any(route => route.path == "/api/runtime/validation"))
  assert_true(
    routes.any(route => route.path == "/api/runtime/validation/session"),
  )
  assert_true(
    routes.any(route => route.path == "/api/runtime/supervisor/start"),
  )
  assert_true(routes.any(route => route.path == "/api/runtime/supervisor/stop"))
  assert_true(routes.any(route => route.path == "/api/runtime/emergency-stop"))
  assert_true(routes.any(route => route.path == "/api/moontown/resident"))
  assert_true(
    routes.any(route => route.path == "/api/datasets/episodes/{session_id}"),
  )
  assert_true(
    routes.any(route => {
      route.path == "/api/datasets/episodes/{session_id}/quality"
    }),
  )
  assert_true(routes.any(route => route.path == "/api/moongate/status"))
  assert_true(routes.any(route => route.path == "/api/moonrobo/gateway-status"))
  assert_true(routes.any(route => route.path == "/api/moonbook/memory"))
  assert_true(routes.any(route => route.path == "/api/moonbook/remember"))
  assert_true(routes.any(route => route.path == "/api/moonbook/task-messages"))
  assert_true(routes.any(route => route.path == "/api/moonbook/conversation"))
  assert_true(
    routes.any(route => {
      route.path == "/api/moonbook/task-messages/{task_id}/status"
    }),
  )
  assert_true(
    routes.any(route => {
      route.path == "/api/moonbook/task-messages/{task_id}/execute-sidecar"
    }),
  )
  assert_true(routes.any(route => route.path == "/api/moonrobo/platform-queue"))
  assert_true(
    routes.any(route => route.path == "/api/moonclaw/runtime-calibration/latest"),
  )
  assert_true(routes.any(route => route.path == "/api/tools/registry"))
  assert_true(routes.any(route => route.path == "/api/tools/register"))
  assert_true(routes.any(route => route.path == "/api/intents/evaluate"))
  assert_true(routes.any(route => route.path == "/api/intents/dry-run"))
  assert_true(routes.any(route => route.path == "/api/intents/approve"))
  assert_true(routes.any(route => route.path == "/api/intents/execute"))
  assert_true(routes.any(route => route.path == "/api/sessions/observe"))
  assert_true(routes.any(route => route.path == "/api/sessions/{id}/stop"))
  assert_true(routes.any(route => route.path == "/api/moontown/tasks/observe"))
  let project = @desktop_host.lepus_project_json(config).stringify(indent=2)
  assert_true(project.contains("\"path\": \"/\""))
  assert_true(project.contains("\"readinessPath\": \"/__moonrobo_health\""))
  assert_true(project.contains("\"serve\""))
  let manifest = @desktop_host.service_manifest_json(config).stringify(indent=2)
  assert_true(
    manifest.contains(
      "\"bridge_sidecar_manifest_path\": \"/api/bridge/sidecar\"",
    ),
  )
  assert_true(
    manifest.contains(
      "\"physical_runtime_manifest_path\": \"/api/bridge/sidecar\"",
    ),
  )
  assert_true(
    manifest.contains("\"bridge_base_url\": \"http://127.0.0.1:5391\""),
  )
  assert_true(
    manifest.contains(
      "\"bridge_contract_url\": \"http://127.0.0.1:5391/contract\"",
    ),
  )
}
