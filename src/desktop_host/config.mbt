///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct DesktopRoute {
  http_method : String
  path : String
  body : String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct DesktopHostConfig {
  robobook_root : String
  ui_root : String
  host : String
  port : Int32
  sidecar_path : String
  bridge_host : String
  bridge_port : Int32
}

///|
pub fn default_host() -> String {
  "127.0.0.1"
}

///|
pub fn default_port() -> Int32 {
  5290
}

///|
pub fn default_ui_root() -> String {
  "ui/rabbita-cockpit"
}

///|
pub fn default_sidecar_path() -> String {
  "moonrobo-sidecar"
}

///|
pub fn default_bridge_host() -> String {
  "127.0.0.1"
}

///|
pub fn default_bridge_port() -> Int32 {
  5391
}

///|
pub fn readiness_path() -> String {
  "/__moonrobo_health"
}

///|
pub fn default_config(robobook_root : String) -> DesktopHostConfig {
  {
    robobook_root,
    ui_root: default_ui_root(),
    host: default_host(),
    port: default_port(),
    sidecar_path: default_sidecar_path(),
    bridge_host: default_bridge_host(),
    bridge_port: default_bridge_port(),
  }
}

///|
pub fn config(
  robobook_root : String,
  ui_root~ : String = default_ui_root(),
  host~ : String = default_host(),
  port~ : Int32 = default_port(),
  sidecar_path~ : String = default_sidecar_path(),
  bridge_host~ : String = default_bridge_host(),
  bridge_port~ : Int32 = default_bridge_port(),
) -> DesktopHostConfig {
  {
    robobook_root,
    ui_root,
    host,
    port,
    sidecar_path,
    bridge_host,
    bridge_port,
  }
}

///|
pub fn base_url(config : DesktopHostConfig) -> String {
  "http://\{config.host}:\{config.port}"
}

///|
pub fn bridge_base_url(config : DesktopHostConfig) -> String {
  "http://\{config.bridge_host}:\{config.bridge_port}"
}

///|
pub fn bridge_contract_url(config : DesktopHostConfig) -> String {
  "\{bridge_base_url(config)}\{@bridge_protocol.route_for_operation(Contract).path}"
}

///|
pub fn route_catalog() -> Array[DesktopRoute] {
  [
    {
      http_method: "GET",
      path: readiness_path(),
      body: "desktop host readiness",
    },
    {
      http_method: "GET",
      path: @host_api.platform_readiness_path(),
      body: "moonrobo first-milestone readiness report",
    },
    {
      http_method: "GET",
      path: @host_api.moonrobo_gateway_status_path(),
      body: "compact standalone MoonRobo gateway status",
    },
    {
      http_method: "GET",
      path: @host_api.robo_session_path(),
      body: "one-to-one Robo session over MoonBook conversation and RoboBook evidence",
    },
    {
      http_method: "GET",
      path: "/api/robobook/assets/{path}",
      body: "read-only RoboBook asset bytes for cockpit mesh rendering",
    },
    {
      http_method: "GET",
      path: @host_api.robo_handoff_path(),
      body: "handoff state for the current Robo session",
    },
    {
      http_method: "POST",
      path: @host_api.robo_ask_path(),
      body: "submit one user task message and return MoonBook conversation, memory, loop proof, live readiness, and the current Robo handoff",
    },
    {
      http_method: "POST",
      path: @host_api.robo_loop_path(),
      body: "submit or restore a MoonRobo product loop and persist one loop artifact",
    },
    {
      http_method: "POST",
      path: @host_api.robo_turn_path(),
      body: "submit one user task message and optionally run bounded MoonClaw work",
    },
    {
      http_method: "GET",
      path: @host_api.robo_turns_path(),
      body: "list persisted Robo session turns",
    },
    {
      http_method: "GET",
      path: @host_api.robo_loops_path(),
      body: "list persisted canonical Robo loops",
    },
    {
      http_method: "GET",
      path: @host_api.robo_turn_detail_path("{turn_id}"),
      body: "read one persisted Robo session turn",
    },
    {
      http_method: "GET",
      path: @host_api.robo_loop_detail_path("{loop_id}"),
      body: "read one persisted canonical Robo loop",
    },
    {
      http_method: "GET",
      path: @host_api.console_checks_path(),
      body: "read saved handset checks and timed panel observations without opening USB",
    },
    {
      http_method: "GET",
      path: @host_api.job_observations_path(),
      body: "read observed pick, carry and place attempts from this RoboBook",
    },
    {
      http_method: "POST",
      path: @host_api.job_observations_path(),
      body: "save operator observations without submitting a robot task",
    },
    {
      http_method: "GET",
      path: @host_api.task_executions_path(),
      body: "task execution proof report from persisted RoboBook snapshots",
    },
    {
      http_method: "POST",
      path: @host_api.task_execution_feedback_path(),
      body: "bind verified telemetry feedback to an existing task execution snapshot",
    },
    {
      http_method: "POST",
      path: @host_api.platform_bootstrap_path(),
      body: "non-physical platform bootstrap for tool registry, MoonBook memory, and first task message",
    },
    {
      http_method: "POST",
      path: @host_api.platform_runtime_proof_path(),
      body: "persist one-to-one runtime telemetry proof for the selected RoboBook and active supervisor",
    },
    {
      http_method: "POST",
      path: @host_api.platform_proof_session_path(),
      body: "run bounded repeated MoonRobo prove-loop attempts and persist one proof-session artifact",
    },
    {
      http_method: "GET",
      path: @host_api.moonrobo_live_exercise_closure_path(),
      body: "read the latest compact live-exercise closure and missing physical-world gates",
    },
    {
      http_method: "GET",
      path: @host_api.moonrobo_live_exercises_path(),
      body: "list persisted live exercise artifacts for repeated physical-world hardening comparison",
    },
    {
      http_method: "GET",
      path: @host_api.moonrobo_live_exercise_detail_path("{exercise_id}"),
      body: "read one persisted live exercise artifact without starting another run",
    },
    {
      http_method: "POST",
      path: @host_api.moonrobo_gateway_command_path(),
      body: "accept a MoonClaw-authored robot command as durable MoonRobo gateway task input",
    },
    {
      http_method: "GET",
      path: @host_api.health_path(),
      body: "robot runtime health",
    },
    {
      http_method: "GET",
      path: @host_api.snapshot_path(),
      body: "cockpit snapshot projection",
    },
    {
      http_method: "GET",
      path: @host_api.moondata_status_path(),
      body: "bounded MoonData status and canonical artifact inventory projection",
    },
    {
      http_method: "GET",
      path: @host_api.learning_experiments_path(),
      body: "registered learning experiments, simulator outcomes and checkpoint references",
    },
    {
      http_method: "GET",
      path: @host_api.learning_experiments_path() + "/{experiment}/replay",
      body: "sealed full-body 3D recording with reference tracks and complete world poses",
    },
    {
      http_method: "GET",
      path: @host_api.learning_experiments_path() +
      "/{experiment}/replay-assets/{sha256}",
      body: "experiment-bound immutable OBJ mesh bytes, checked against their SHA-256 digest",
    },
    {
      http_method: "GET",
      path: @host_api.learning_experiments_path() +
      "/{experiment}/physics/{seed}",
      body: "registered baseline and candidate physics replay evidence",
    },
    {
      http_method: "GET",
      path: @host_api.learning_experiments_path() +
      "/{experiment}/physics/{seed}/{mode}",
      body: "registered repeat, fresh and extended candidate evaluations",
    },
    {
      http_method: "GET",
      path: @host_api.bridge_sidecar_path(),
      body: "bridge sidecar and physical runtime manifest",
    },
    {
      http_method: "GET",
      path: @host_api.runtime_supervisor_path(),
      body: "physical runtime supervisor plan",
    },
    {
      http_method: "GET",
      path: @host_api.runtime_supervisor_script_path(),
      body: "physical runtime supervisor shell script",
    },
    {
      http_method: "POST",
      path: @host_api.runtime_supervisor_launch_path(),
      body: "prepare physical runtime supervisor launch receipt",
    },
    {
      http_method: "GET",
      path: @host_api.runtime_supervisor_run_path(),
      body: "physical runtime supervisor active process receipt",
    },
    {
      http_method: "GET",
      path: @host_api.runtime_health_path(),
      body: "physical runtime health and telemetry probe",
    },
    {
      http_method: "GET",
      path: @host_api.runtime_log_path(),
      body: "bounded physical runtime supervisor log tail",
    },
    {
      http_method: "GET",
      path: @host_api.runtime_validation_path(),
      body: "physical runtime validation report",
    },
    {
      http_method: "POST",
      path: @host_api.runtime_validation_session_path(),
      body: "repeat runtime validation samples and persist session plus calibration evidence",
    },
    {
      http_method: "POST",
      path: @host_api.runtime_supervisor_start_path(),
      body: "start physical runtime supervisor process",
    },
    {
      http_method: "POST",
      path: @host_api.runtime_supervisor_stop_path(),
      body: "stop physical runtime supervisor process",
    },
    {
      http_method: "POST",
      path: @host_api.runtime_emergency_stop_path(),
      body: "send emergency stop through active physical runtime",
    },
    {
      http_method: "GET",
      path: @host_api.resident_path(),
      body: "moontown resident robot projection",
    },
    {
      http_method: "GET",
      path: @host_api.replay_path("{session_id}"),
      body: "observation replay timeline",
    },
    {
      http_method: "GET",
      path: @host_api.dataset_episode_path("{session_id}"),
      body: "dataset episode export",
    },
    {
      http_method: "GET",
      path: @host_api.dataset_episode_quality_path("{session_id}"),
      body: "dataset episode quality report",
    },
    {
      http_method: "GET",
      path: @host_api.moongate_status_path(),
      body: "moongate status projection",
    },
    {
      http_method: "GET",
      path: @host_api.moonbook_memory_path(),
      body: "moonbook memory projection",
    },
    {
      http_method: "POST",
      path: @host_api.moonbook_remember_path(),
      body: "persist moonbook memory projection",
    },
    {
      http_method: "GET",
      path: @host_api.moonbook_task_messages_path(),
      body: "moonbook task-message plan ledger",
    },
    {
      http_method: "GET",
      path: @host_api.moonbook_conversation_path(),
      body: "moonbook task-message conversation projection",
    },
    {
      http_method: "GET",
      path: @host_api.moonbook_task_message_status_path("{task_id}"),
      body: "moonbook task-message execution status",
    },
    {
      http_method: "POST",
      path: @host_api.moonbook_task_message_execute_sidecar_path("{task_id}"),
      body: "native sidecar execution for a reviewed task message",
    },
    {
      http_method: "GET",
      path: @host_api.robot_platform_queue_path(),
      body: "MoonClaw platform queue projection",
    },
    {
      http_method: "GET",
      path: @host_api.moonclaw_runtime_calibration_path(),
      body: "latest runtime calibration plan",
    },
    {
      http_method: "POST",
      path: @host_api.moonclaw_runtime_calibration_resolve_path(),
      body: "persist runtime calibration action resolution evidence",
    },
    {
      http_method: "GET",
      path: @host_api.tool_registry_path(),
      body: "bounded tool registry projection",
    },
    {
      http_method: "POST",
      path: @host_api.tool_register_path(),
      body: "persist bounded tool provider metadata",
    },
    {
      http_method: "POST",
      path: @host_api.intent_evaluate_path(),
      body: "safety-gated command intent evaluation",
    },
    {
      http_method: "POST",
      path: @host_api.intent_dry_run_path(),
      body: "dry-run evidence capture",
    },
    {
      http_method: "POST",
      path: @host_api.intent_approve_path(),
      body: "operator approval capture",
    },
    {
      http_method: "POST",
      path: @host_api.intent_execute_path(),
      body: "safety-gated bridge execution",
    },
    {
      http_method: "POST",
      path: @host_api.observation_start_path(),
      body: "read-only observation session start",
    },
    {
      http_method: "POST",
      path: @host_api.observation_frame_path("{id}"),
      body: "read-only observation telemetry frame ingest",
    },
    {
      http_method: "POST",
      path: @host_api.observation_stop_path("{id}"),
      body: "read-only observation session stop",
    },
    {
      http_method: "POST",
      path: @host_api.moontown_observe_task_path(),
      body: "moontown observation task request",
    },
    {
      http_method: "POST",
      path: @host_api.moontown_observe_run_path(),
      body: "moontown observation run pipeline",
    },
  ]
}

///|
pub fn health_json(config : DesktopHostConfig) -> Json {
  {
    "ok": true,
    "service": "moonrobo",
    "robobook_root": config.robobook_root,
    "ui_root": config.ui_root,
    "readiness_path": readiness_path(),
    "snapshot_path": @host_api.snapshot_path(),
    "read_only": true,
  }
}

///|
fn route_catalog_json() -> Array[Json] {
  [
    for route in route_catalog() => Json(route)
  ]
}

///|
pub fn service_manifest_json(config : DesktopHostConfig) -> Json {
  {
    "kind": "moonrobo-desktop-host",
    "service": "moonrobo",
    "base_url": base_url(config),
    "robobook_root": config.robobook_root,
    "ui_root": config.ui_root,
    "readiness_path": readiness_path(),
    "routes": route_catalog_json(),
    "bridge_sidecar_manifest_path": @host_api.bridge_sidecar_path(),
    "physical_runtime_manifest_path": @host_api.bridge_sidecar_path(),
    "bridge_base_url": bridge_base_url(config),
    "bridge_contract_url": bridge_contract_url(config),
    "read_only": true,
  }
}

///|
pub fn lepus_project_json(config : DesktopHostConfig) -> Json {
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
          "readinessPath": readiness_path(),
          "command": [
            config.sidecar_path,
            "serve",
            config.robobook_root,
            config.ui_root,
            config.host,
            config.port.to_string(),
            config.bridge_host,
            config.bridge_port.to_string(),
          ],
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
